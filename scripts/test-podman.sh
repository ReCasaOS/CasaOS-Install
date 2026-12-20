#!/bin/bash
#
# Checks Install_Podman (install.sh) and Remove_Podman (casaos-uninstall) against a
# stand-in for the core's `casaos podman add|remove`. Nothing is installed.
#
#   bash scripts/test-podman.sh

set -eu

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "${WORK}"' EXIT

fail() { echo "FAIL: $*" >&2; exit 1; }
pass() { echo "ok: $*"; }

# the functions as the scripts have them (a Windows checkout has CRLF line endings)
eval "$(tr -d '\r' <"${ROOT}/install.sh" | sed -n '/^Install_Podman() {$/,/^}$/p')"
eval "$(tr -d '\r' <"${ROOT}/casaos-uninstall" | sed -n '/^Remove_Podman() {$/,/^}$/p')"

sudo_cmd=""
CASA_BIN="${WORK}/casaos"
CASA_MODULE_BIN="${CASA_BIN}"
CASA_PODMAN_STATE="${WORK}/podman.json"
Show() { echo "[$1] $2"; }
core() { # <exit status> <what the program holds>
    rm -f "${WORK}/calls"
    printf '#!/bin/sh\n# %s\necho "$*" >>%s\nexit %s\n' "$2" "${WORK}/calls" "$1" >"${CASA_BIN}"
    chmod +x "${CASA_BIN}"
}
calls() { cat "${WORK}/calls" 2>/dev/null || true; }

core 0 CASAOS_PODMAN_RESULT
WITH_PODMAN=0
[ -z "$(Install_Podman)" ] && [ -z "$(calls)" ] || fail "Podman is added without being asked"
WITH_PODMAN=1
out="$(Install_Podman)"
[ "$(calls)" = "podman add" ] && [[ ${out} == *"[0] Podman is added"* ]] || fail "--podman: $(calls): ${out}"
core 1 CASAOS_PODMAN_RESULT
out="$(Install_Podman)" || fail "an add that fails ends the install"
[[ ${out} == *"[3] Podman was not added, see above"* ]] || fail "an add that fails is not said: ${out}"
core 0 "an older core"
out="$(Install_Podman)"
[ -z "$(calls)" ] && [[ ${out} == *"does not have"* ]] || fail "a core without the command was run: $(calls)"
pass "--podman adds it, only when asked, only with a core that has the command, and never fails the install"

core 0 CASAOS_PODMAN_RESULT
[ -z "$(Remove_Podman)" ] && [ -z "$(calls)" ] || fail "Podman is removed from a box it was not added to"
touch "${CASA_PODMAN_STATE}"
out="$(Remove_Podman)"
[ "$(calls)" = "podman remove" ] && [ -z "${out}" ] || fail "remove: $(calls): ${out}"
for c in "1 CASAOS_PODMAN_RESULT" "0 old"; do
    # shellcheck disable=SC2086 # (two words, split on purpose)
    core ${c}
    out="$(Remove_Podman)" || fail "a remove that fails ends the uninstall"
    [[ ${out} == *"casaos-podman-firewall.service"* ]] || fail "what stays is not said: ${out}"
done
[ -z "$(calls)" ] || fail "a core without the command was run by the uninstaller"
pass "the uninstaller takes Podman away only where it was added, and says what stays"

tr -d '\r' <"${ROOT}/install.sh" | grep -q '^Install_Podman$' || fail "Install_Podman is not called"
[ "$(tr -d '\r' <"${ROOT}/casaos-uninstall" | grep -nE '^(Remove_Podman|Uninstall_Casaos)$' | cut -d: -f2 | tr '\n' ' ')" = "Remove_Podman Uninstall_Casaos " ] ||
    fail "Podman is not taken away before ReCasaOS"
pass "both are called, the removal before ReCasaOS goes"
