#!/usr/bin/env bash
#
# Checks what the installer does for CasaMOD, a community app that injects mods
# into the dashboard: it keeps index.html.bak from its first start and copies it
# back over index.html at every start, so after an update it would bring the old
# dashboard back. The installer makes the backup the new page and restarts
# CasaMOD, so that its mods land on that page.
#
# The function is copied out of install.sh as it stands and run against a
# stand-in www folder and a stand-in docker: nothing is installed or restarted.
#
#   bash scripts/test-install-casamod.sh
#
# The release workflow runs this before anything is built.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "${WORK}"' EXIT

fail() {
    echo "FAIL: $*" >&2
    exit 1
}

pass() { echo "ok: $*"; }

# the script as bash reads it: a Windows checkout has CRLF line endings
INSTALL_SH="${WORK}/install.sh"
tr -d '\r' <"${ROOT}/install.sh" >"${INSTALL_SH}"
bash -n "${INSTALL_SH}" || fail "install.sh does not parse"

take() { # <script> <function>
    sed -n "/^$2() {\$/,/^}\$/p" "$1"
}
take "${INSTALL_SH}" Refresh_CasaMOD_Backup >"${WORK}/fn.sh"
[[ -s "${WORK}/fn.sh" ]] || fail "install.sh has no Refresh_CasaMOD_Backup"

# run <case> <containers docker ps lists> <restart exit code>: the www folder is ${WORK}/<case>
run() {
    cat >"${WORK}/$1.sh" <<EOF
set -e
sudo_cmd=""
CASA_WWW_DIR="${WORK}/$1"
Show() { echo "show \$*"; }
docker() {
    echo "docker \$*" >>"${WORK}/$1.calls"
    case "\$1" in
    ps) printf '%s\n' $2 ;;
    restart) return $3 ;;
    esac
}
$(cat "${WORK}/fn.sh")
Refresh_CasaMOD_Backup
echo "the script goes on"
EOF
    bash "${WORK}/$1.sh"
}

www() { # <case> <index> [bak]
    mkdir -p "${WORK}/$1"
    printf '%s' "$2" >"${WORK}/$1/index.html"
    if [[ $# -gt 2 ]]; then
        printf '%s' "$3" >"${WORK}/$1/index.html.bak"
    fi
}

# a box without CasaMOD: nothing is written, docker is not asked
www none "new"
out="$(run none "" 0)"
[[ ! -e "${WORK}/none/index.html.bak" ]] || fail "a backup was made on a box without CasaMOD"
[[ ! -e "${WORK}/none.calls" ]] || fail "docker was asked on a box without CasaMOD"
[[ "${out}" == *"the script goes on"* ]] || fail "the install stopped on a box without CasaMOD"
pass "a box without CasaMOD is left alone"

# CasaMOD running: the backup becomes the new page, CasaMOD is restarted
www running "new" "old"
out="$(run running "'casamod cp0204/casamod:latest' 'jellyfin jellyfin/jellyfin'" 0)"
[[ "$(cat "${WORK}/running/index.html.bak")" == "new" ]] || fail "the backup is not the new page"
[[ "$(cat "${WORK}/running/index.html")" == "new" ]] || fail "the page itself was changed"
grep -qx "docker restart casamod" "${WORK}/running.calls" || fail "CasaMOD was not restarted: $(cat "${WORK}/running.calls")"
! grep -q "jellyfin" "${WORK}/running.calls" || fail "another container was restarted"
pass "CasaMOD gets the new page as its backup, and is restarted"

# CasaMOD stopped (or named otherwise and not running): the backup is refreshed, nothing restarted
www stopped "new" "old"
out="$(run stopped "'jellyfin jellyfin/jellyfin'" 0)"
[[ "$(cat "${WORK}/stopped/index.html.bak")" == "new" ]] || fail "the backup is not the new page"
! grep -q "restart" "${WORK}/stopped.calls" || fail "a container was restarted"
pass "a stopped CasaMOD finds the new page at its next start"

# a container found by its image, under another name
www byimage "new" "old"
out="$(run byimage "'mods ghcr.io/someone/casamod:1.2'" 0)"
grep -qx "docker restart mods" "${WORK}/byimage.calls" || fail "CasaMOD under another name was not restarted: $(cat "${WORK}/byimage.calls")"
pass "CasaMOD is found by its image too"

# a restart that fails is said, and the install goes on
www failing "new" "old"
out="$(run failing "'casamod cp0204/casamod:latest'" 1)"
[[ "${out}" == *"the script goes on"* ]] || fail "the install stopped on a failed restart"
[[ "${out}" == *"show 3"* ]] || fail "a failed restart was not said"
pass "a failed restart does not stop the install"
