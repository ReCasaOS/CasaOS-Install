#!/usr/bin/env bash
# shellcheck disable=SC2034 # the globals are read by the functions copied out of install.sh
#
# Checks what the update log says while a package download retries: Say_Retries
# and Explained_Download are copied out of install.sh and run with the real wget
# against a local server. The retries themselves are wget's and must not change.
#
#   bash scripts/test-install-retry-lines.sh      (needs wget and python3)
#
# The release workflow runs this before anything is built.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$(mktemp -d)"
server=""
trap '[[ -z "${server}" ]] || kill "${server}" 2>/dev/null; rm -rf "${WORK}"' EXIT

fail() {
    echo "FAIL: $*" >&2
    cat "${WORK}/out" >&2 2>/dev/null || true
    exit 1
}

INSTALL_SH="${WORK}/install.sh"
tr -d '\r' <"${ROOT}/install.sh" >"${INSTALL_SH}"
for fn in Say_Retries Explained_Download; do
    eval "$(sed -n "/^${fn}() {\$/,/^}\$/p" "${INSTALL_SH}")"
    declare -F "${fn}" >/dev/null || fail "install.sh defines no ${fn}()"
done
eval "$(grep -E '^readonly WGET_OPTS=' "${INSTALL_SH}")"
sudo_cmd=""
WGET_PROGRESS=""
Show() { echo "[$1] $2"; }

# /503/<n>/x fails n times then serves; /cut/x sends half then closes once; /404/x is missing
cat >"${WORK}/server.py" <<'PY'
import collections, http.server, sys
hits = collections.Counter()
BODY = b"a package\n" * 100
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        hits[self.path] += 1
        with open(sys.argv[2], "a") as log:
            log.write(self.path + " " + self.headers.get("Range", "-") + "\n")
        kind, arg = self.path.split("/")[1:3]
        if kind == "404":
            return self.send_error(404)
        if kind == "503" and hits[self.path] <= int(arg):
            return self.send_error(503)
        start = 0
        if self.headers.get("Range"):
            start = int(self.headers["Range"].split("=")[1].split("-")[0])
        self.send_response(206 if start else 200)
        if start:
            self.send_header("Content-Range", "bytes %d-%d/%d" % (start, len(BODY) - 1, len(BODY)))
        self.send_header("Content-Length", str(len(BODY) - start))
        self.end_headers()
        if kind == "cut" and hits[self.path] == 1:
            self.wfile.write(BODY[:500])
            self.close_connection = True
            return
        self.wfile.write(BODY[start:])
    def log_message(self, *args):
        pass
s = http.server.HTTPServer(("127.0.0.1", 0), H)
with open(sys.argv[1], "w") as f:
    f.write(str(s.server_address[1]))
s.serve_forever()
PY
python3 "${WORK}/server.py" "${WORK}/port" "${WORK}/hits" &
server=$!
for _ in $(seq 50); do
    [[ -s "${WORK}/port" ]] && break
    sleep 0.1
done
URL="http://127.0.0.1:$(cat "${WORK}/port")"
mkdir "${WORK}/dl"
cd "${WORK}/dl"
unset http_proxy HTTP_PROXY

# download <path> -> status, out, requests
download() {
    rm -f "${WORK}/dl"/* "${WORK}/hits"
    status=0
    Explained_Download pkg.tar.gz -c "${URL}$1" >"${WORK}/out" 2>&1 || status=$?
    requests="$(wc -l <"${WORK}/hits")"
}
said() { grep -qF -- "$1" "${WORK}/out" || fail "not said: $1"; }
whole() { [[ "$(wc -c <"$1")" -eq 1000 ]] || fail "$1 is not whole"; }
host="${URL#http://}"

download /503/2/pkg
[[ "${status}" -eq 0 && "${requests}" -eq 3 ]] || fail "503 twice: status ${status}, ${requests} requests"
said "[3] ${host} answered 503 Service Unavailable (try 2 of 10, pkg.tar.gz)"
said "(try 3 of 10, pkg.tar.gz)"
! grep -q 'could not be downloaded' "${WORK}/out" || fail "a download that worked is called failed"
whole pkg
echo "ok: each retry after a 503 is said"

download /cut/pkg
[[ "${status}" -eq 0 && "${requests}" -eq 2 ]] || fail "cut: status ${status}, ${requests} requests"
grep -qxF -- "/cut/pkg bytes=500-" "${WORK}/hits" || fail "cut: the retry did not resume at byte 500"
said "${host} does not answer (try 2 of 10, pkg.tar.gz)"
whole pkg
echo "ok: a transfer cut midway is resumed and said"

download /404/x
[[ "${status}" -eq 8 && "${requests}" -eq 1 ]] || fail "404: status ${status}, ${requests} requests"
said "pkg.tar.gz could not be downloaded from ${host}: answered 404"
! grep -q '(try ' "${WORK}/out" || fail "a 404 was retried"
echo "ok: a 404 is not retried, its reason and wget's status are kept"

download /503/99/pkg
[[ "${status}" -eq 4 && "${requests}" -eq 10 ]] || fail "503 for ever: status ${status}, ${requests} requests"
said "(try 10 of 10, pkg.tar.gz)"
said "pkg.tar.gz could not be downloaded from ${host}: answered 503"
echo "ok: ten tries, then the reason"

status=0
Explained_Download pkg.tar.gz "https://${host}/x" >"${WORK}/out" 2>&1 || status=$?
[[ "${status}" -ne 0 ]] || fail "TLS against a plain server: status 0"
said "pkg.tar.gz could not be downloaded from ${host}: TLS connection failed"
echo "ok: a TLS failure is said"
