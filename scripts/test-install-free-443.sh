#!/usr/bin/env bash
# shellcheck disable=SC2034,SC2329 # the globals and the stubs are used by the function copied out of install.sh
#
# Checks when the install turns the gateway's own HTTPS off: Free_443_For_A_Proxy
# is copied out of install.sh as it stands and run with a stubbed ss and docker.
#
#   bash scripts/test-install-free-443.sh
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

INSTALL_SH="${WORK}/install.sh"
tr -d '\r' <"${ROOT}/install.sh" >"${INSTALL_SH}"
bash -n "${INSTALL_SH}" || fail "install.sh does not parse"

eval "$(sed -n '/^Free_443_For_A_Proxy() {$/,/^}$/p' "${INSTALL_SH}")"
declare -F Free_443_For_A_Proxy >/dev/null || fail "install.sh defines no Free_443_For_A_Proxy()"
grep -qE '^    Free_443_For_A_Proxy$' "${INSTALL_SH}" || fail "install.sh never calls Free_443_For_A_Proxy"

sudo_cmd=""
CASA_CONF_PATH="${WORK}/gateway.ini"
CASA_STATE_DIR="${WORK}/state"
mkdir -p "${CASA_STATE_DIR}/gateway"

LISTENER="" CONTAINERS=""
Show() { :; }
ss() { printf '%s' "${LISTENER}"; }
# one line per container, as the inspect format of the function writes them
docker() {
    case "$1" in
    ps) [[ -z "${CONTAINERS}" ]] || echo abc ;;
    inspect) printf '%b' "${CONTAINERS}" ;;
    esac
}

DEFAULT='[gateway]\nport=80\nhttpsport=\ntlscert=\ntlskey=\n'
NPM_FAILED='/npm|false|false|unless-stopped|80>80/tcp,443>443/tcp,|listen tcp4 0.0.0.0:443: bind: address already in use\n'

check() { # <what> <off|kept> <gateway.ini> [containers] [listener]
    local what="$1" want="$2" got=kept
    printf '%b' "$3" >"${CASA_CONF_PATH}"
    CONTAINERS="${4:-}" LISTENER="${5:-}"
    Free_443_For_A_Proxy
    if tr -d '\r ' <"${CASA_CONF_PATH}" | grep -qix 'httpsport=0' && [[ "$(printf '%b' "$3")" != *httpsport=0* ]]; then got=off; fi
    [[ "${got}" == "${want}" ]] || fail "${what}: wanted '${want}', got '${got}'"
    echo "ok: ${what}"
}

check "nobody claims 443" kept "${DEFAULT}"
check "a program listens on 443" off "${DEFAULT}" "" "LISTEN 0 511 0.0.0.0:443 0.0.0.0:*"
check "a proxy that lost the port at boot" off "${DEFAULT}" "${NPM_FAILED}"
check "a running proxy" off "${DEFAULT}" '/npm|true|false|no|443>443/tcp,|\n'
check "a restart-always proxy, stopped" off "${DEFAULT}" '/caddy|false|false|always|443>8443/tcp,|\n'
check "a container the owner stopped" kept "${DEFAULT}" '/old|false|false|unless-stopped|443>443/tcp,|\n'
check "a container that never restarts and failed" kept "${DEFAULT}" '/one|false|false|no|443>443/tcp,|boom\n'
check "443 over UDP, another port, and 443 inside only" kept "${DEFAULT}" '/a|true|false|always|443>443/udp,8443>443/tcp,4430>80/tcp,|\n'
check "no httpsport key, as on a box that came from CasaOS" off '[gateway]\nport=80\n' "${NPM_FAILED}"
check "an indented section" off '  [gateway]\nport=80\n' "${NPM_FAILED}"
check "spaces and Windows line endings" off '[gateway]\r\nport = 80\r\nhttpsport = \r\n' "${NPM_FAILED}"
check "a port already chosen" kept '[gateway]\nport=80\nhttpsport=443\n' "${NPM_FAILED}"
check "already off" kept '[gateway]\nport=80\nhttpsport=0\n' "${NPM_FAILED}"
check "a certificate in gateway.ini" kept '[gateway]\nport=80\nhttpsport=\ntlscert=/etc/c.pem\n' "${NPM_FAILED}"
check "the gateway itself holds 443" kept "${DEFAULT}" "" 'LISTEN 0 4096 *:443 *:* users:(("casaos-gateway",pid=7,fd=8))'
check "another program beside it" off "${DEFAULT}" "" 'LISTEN 0 511 10.0.0.2:443 0.0.0.0:* users:(("nginx",pid=9,fd=6))'
mkdir -p "${CASA_STATE_DIR}/tls/imported"
echo pem >"${CASA_STATE_DIR}/tls/imported/default.pem"
check "an imported certificate" kept "${DEFAULT}" "${NPM_FAILED}"
rm "${CASA_STATE_DIR}/tls/imported/default.pem"
echo '{"domains": [ {"name": "box.example.org"} ]}' >"${CASA_STATE_DIR}/gateway/domains.json"
check "a domain is served on 443" kept "${DEFAULT}" "${NPM_FAILED}"
echo '{"domains": []}' >"${CASA_STATE_DIR}/gateway/domains.json"
check "no domain left" off "${DEFAULT}" "${NPM_FAILED}"
