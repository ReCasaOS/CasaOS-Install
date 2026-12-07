#!/usr/bin/env bash
# shellcheck disable=SC2016,SC2034 # install.sh's text is grepped literally; the globals are read by the functions copied out of it
#
# Checks the anonymous-statistics parts of install.sh without installing
# anything, and the fork-release marker they read: each function is copied out
# of install.sh as it stands and run against a temporary directory standing in
# for /var/lib/casaos, and the lines that call them are checked to be where the
# install needs them.
#
#   bash scripts/test-install-telemetry.sh
#
# Some checks need Linux and are skipped elsewhere: file modes (a Windows
# checkout holds none), and install.sh's own startup (it reads
# /etc/os-release). The release workflow runs this on Linux before anything
# is built.

set -euo pipefail
unset RECASAOS_TELEMETRY # the checks below set it themselves

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "${WORK}"' EXIT

fail() {
    echo "FAIL: $*" >&2
    exit 1
}

[[ "$(uname -s)" == Linux ]] || echo "note: not Linux, the Linux-only checks are skipped"

# install.sh as bash reads it: a Windows checkout has CRLF line endings.
INSTALL_SH="${WORK}/install.sh"
tr -d '\r' <"${ROOT}/install.sh" >"${INSTALL_SH}"
bash -n "${INSTALL_SH}" || fail "install.sh does not parse"

# The functions under test, as install.sh defines them.
FUNCTIONS=(Previous_Release Write_Telemetry_Markers Write_Update_Failed_Marker Telemetry_Notice onExit)
for f in "${FUNCTIONS[@]}"; do
    eval "$(sed -n "/^${f}() {\$/,/^}\$/p" "${INSTALL_SH}")"
    declare -F "${f}" >/dev/null || fail "install.sh defines no ${f}()"
done

# line_of <grep options> <text>: the number of the one line of install.sh that
# matches; fails when there is none, or more than one.
line_of() {
    local found
    found="$(grep -n "$@" "${INSTALL_SH}" | cut -d: -f1)" || true
    [[ -n "${found}" && "${found}" != *$'\n'* ]] ||
        fail "install.sh has no single line matching '${*: -1}' (lines: ${found:-none})"
    echo "${found}"
}

# What those functions take from install.sh's globals.
sudo_cmd=""
NO_TELEMETRY=0
POLICY_RC_D_ADDED=""
CASAOS_INSTALL_RELEASE_TAG=v0.5.300
PREVIOUS_RELEASE=""
INSTALL_STAGE=install
GREEN_LINE="-----"
COLOUR_RESET=""
aCOLOUR=('' '' '' '' '')
Show() { echo "$2"; }

# reset <case>: a state directory that does not exist yet, and an empty
# directory to put first on PATH, for a fake casaos binary
reset() {
    CASA_STATE_DIR="${WORK}/$1/var/lib/casaos"
    BIN_DIR="${WORK}/$1/bin"
    mkdir -p "${BIN_DIR}"
}

fake_casaos() {
    printf '#!/bin/sh\necho v0.4.2\n' >"${BIN_DIR}/casaos"
    chmod +x "${BIN_DIR}/casaos"
}

# expect_mode <file> <mode>
expect_mode() {
    [[ "$(uname -s)" == Linux ]] || return 0
    local mode
    mode="$(stat -c '%a' "$1")"
    [[ "${mode}" == "$2" ]] || fail "$1 is ${mode}, expected $2"
}

# Previous_Release: the tag in fork-release, else upstream when a casaos binary
# is on PATH, else new. PATH holds BIN_DIR alone: it uses builtins only.
reset tag
mkdir -p "${CASA_STATE_DIR}"
printf 'v0.4.99\r\n' >"${CASA_STATE_DIR}/fork-release"
fake_casaos
got="$(PATH="${BIN_DIR}" Previous_Release)"
[[ "${got}" == v0.4.99 ]] || fail "fork-release v0.4.99 gave '${got}'"

reset upstream
fake_casaos
got="$(PATH="${BIN_DIR}" Previous_Release)"
[[ "${got}" == upstream ]] || fail "a casaos binary without fork-release gave '${got}'"

reset empty-marker
mkdir -p "${CASA_STATE_DIR}"
: >"${CASA_STATE_DIR}/fork-release"
fake_casaos
got="$(PATH="${BIN_DIR}" Previous_Release)"
[[ "${got}" == upstream ]] || fail "an empty fork-release beside a casaos binary gave '${got}'"

reset new
got="$(PATH="${BIN_DIR}" Previous_Release)"
[[ "${got}" == new ]] || fail "nothing installed gave '${got}'"
echo "ok: Previous_Release names the tag, upstream or new"

# Write_Telemetry_Markers: upgraded-from on every run, root's alone, and the
# line the install check looks for.
reset first-install
fake_casaos
out="$(PATH="${BIN_DIR}:${PATH}" Write_Telemetry_Markers)"
[[ "${out}" == *"Previous release: upstream"* ]] || fail "no 'Previous release: upstream' line in: ${out}"
[[ "$(cat "${CASA_STATE_DIR}/upgraded-from")" == upstream ]] || fail "upgraded-from is not 'upstream'"
expect_mode "${CASA_STATE_DIR}/upgraded-from" 600

reset rerun
mkdir -p "${CASA_STATE_DIR}"
printf 'v0.5.0\n' >"${CASA_STATE_DIR}/fork-release"
printf 'stale\n' >"${CASA_STATE_DIR}/upgraded-from"
chmod 644 "${CASA_STATE_DIR}/upgraded-from"
out="$(Write_Telemetry_Markers)"
[[ "${out}" == *"Previous release: v0.5.0"* ]] || fail "no 'Previous release: v0.5.0' line in: ${out}"
[[ "$(cat "${CASA_STATE_DIR}/upgraded-from")" == v0.5.0 ]] || fail "upgraded-from was not rewritten"
expect_mode "${CASA_STATE_DIR}/upgraded-from" 600
echo "ok: Write_Telemetry_Markers writes upgraded-from, 600, and logs it"

# Where install.sh calls it: after the loop that stops the services, before the
# release tree, the overlay's fork-release with it, is copied onto / (the loop
# that starts the services comes after that copy).
stop="$(line_of -F 'systemctl stop "${SERVICE}"')"
call="$(line_of -xF '    Write_Telemetry_Markers')"
copy="$(line_of -F 'cp -rf "${SYSROOT_DIR}"/* /')"
((stop < call && call < copy)) ||
    fail "Write_Telemetry_Markers is called at line ${call}, not between the services' stop (line ${stop}) and the copy onto / (line ${copy})"
echo "ok: install.sh writes the markers with the services stopped, before the copy onto /"

# The copy onto / writes this release's tag into fork-release, and the run can
# still fail after it (setup scripts, downloads, the services' check). Then
# onExit puts the previous one back, or none when there was none: the update
# is still offered, and the core counts an automatic one as failed and tries
# it again. A run that got through, or failed before the copy, leaves it be.
save="$(line_of -F 'PREVIOUS_FORK_RELEASE="$(')"
flag="$(line_of -xF '    FORK_RELEASE_REPLACED=1')"
((call < save && flag == save + 1 && flag < copy)) ||
    fail "fork-release is saved at line ${save} and flagged at ${flag}, not just before the copy onto / (line ${copy})"
reset saved
mkdir -p "${CASA_STATE_DIR}"
printf 'v0.5.7\n' >"${CASA_STATE_DIR}/fork-release"
eval "$(sed -n "${save}p" "${INSTALL_SH}")"
[[ "${PREVIOUS_FORK_RELEASE}" == v0.5.7 ]] || fail "fork-release v0.5.7 was saved as '${PREVIOUS_FORK_RELEASE}'"
reset unsaved
eval "$(sed -n "${save}p" "${INSTALL_SH}")"
[[ -z "${PREVIOUS_FORK_RELEASE}" ]] || fail "no fork-release was saved as '${PREVIOUS_FORK_RELEASE}'"

# exit_after <INSTALL_COMPLETED> <FORK_RELEASE_REPLACED> <PREVIOUS_FORK_RELEASE>:
# fork-release holds v0.5.8, the copy's, and the run exits 1; in a subshell, as
# onExit turns errexit off
exit_after() {
    mkdir -p "${CASA_STATE_DIR}"
    printf 'v0.5.8\n' >"${CASA_STATE_DIR}/fork-release"
    (
        STOPPED_CASA_SERVICES=()
        # no copy of the installed release was made: scripts/test-install-undo.sh has that case
        UNDO_SAVED=0 UNDO_NOTHING_BACK=0
        INSTALL_COMPLETED="$1" FORK_RELEASE_REPLACED="$2" PREVIOUS_FORK_RELEASE="$3"
        onExit 1
    )
}
reset restored
out="$(exit_after 0 1 v0.5.7)"
[[ "$(cat "${CASA_STATE_DIR}/fork-release")" == v0.5.7 ]] || fail "a failure after the copy left fork-release $(cat "${CASA_STATE_DIR}/fork-release")"
[[ "${out}" == *"CasaOS upgrade failed"* ]] || fail "a failure after the copy did not log 'CasaOS upgrade failed': ${out}"
reset removed
exit_after 0 1 "" >/dev/null
[[ ! -e "${CASA_STATE_DIR}/fork-release" ]] || fail "a failure after the copy, with no fork-release before it, left one"
[[ -f "${CASA_STATE_DIR}/update-failed" ]] || fail "a failure after the copy left no update-failed for the statistics"
reset completed
exit_after 1 1 v0.5.7 >/dev/null
[[ "$(cat "${CASA_STATE_DIR}/fork-release")" == v0.5.8 ]] || fail "a failure after the services' check changed fork-release"
[[ ! -e "${CASA_STATE_DIR}/update-failed" ]] || fail "a failure after the services' check left update-failed: the install went through"
reset before-copy
exit_after 0 0 "" >/dev/null
[[ "$(cat "${CASA_STATE_DIR}/fork-release")" == v0.5.8 ]] || fail "a failure before the copy changed fork-release"
echo "ok: a run that fails after the copy onto / puts the previous fork-release back"

# Write_Update_Failed_Marker <stage> <undo>: update-failed, root's alone, which
# the core sends as update_failed at its next hourly check. previous is the
# release Write_Telemetry_Markers saw, or, before it ran, the one fork-release
# still names. It never stops the run that failed.
reset failed-early
fake_casaos
PREVIOUS_RELEASE="" PATH="${BIN_DIR}:${PATH}" Write_Update_Failed_Marker docker none
[[ "$(cat "${CASA_STATE_DIR}/update-failed")" == $'target=v0.5.300\nprevious=upstream\nstage=docker\nundo=none' ]] ||
    fail "update-failed of an early failure: $(cat "${CASA_STATE_DIR}/update-failed")"
expect_mode "${CASA_STATE_DIR}/update-failed" 600
reset failed-late
mkdir -p "${CASA_STATE_DIR}"
printf 'v0.5.300\n' >"${CASA_STATE_DIR}/fork-release"
PREVIOUS_RELEASE=v0.5.299 Write_Update_Failed_Marker install nothing_back
[[ "$(cat "${CASA_STATE_DIR}/update-failed")" == $'target=v0.5.300\nprevious=v0.5.299\nstage=install\nundo=nothing_back' ]] ||
    fail "update-failed of a late failure: $(cat "${CASA_STATE_DIR}/update-failed")"
reset unwritable
mkdir -p "${CASA_STATE_DIR}/update-failed/in-the-way"
err="$(Write_Update_Failed_Marker docker none 2>&1)" || fail "an update-failed that cannot be written stopped the run"
[[ -z "${err}" ]] || fail "an update-failed that cannot be written said: ${err}"
reset with-cause
mkdir -p "${CASA_STATE_DIR}"
PREVIOUS_RELEASE=v0.5.299 INSTALL_CAUSE=dpkg_locked Write_Update_Failed_Marker docker_install none
[[ "$(cat "${CASA_STATE_DIR}/update-failed")" == $'target=v0.5.300\nprevious=v0.5.299\nstage=docker_install\nundo=none\ncause=dpkg_locked' ]] ||
    fail "update-failed with a cause: $(cat "${CASA_STATE_DIR}/update-failed")"
echo "ok: Write_Update_Failed_Marker writes update-failed, 600, with the cause when one is known, and never stops the run"

# A run with --no-telemetry leaves none: it may fail before telemetry-off is
# written, while the running core still has the statistics on.
reset no-telemetry
mkdir -p "${CASA_STATE_DIR}"
NO_TELEMETRY=1 Write_Update_Failed_Marker docker none
[[ ! -e "${CASA_STATE_DIR}/update-failed" ]] || fail "a run with --no-telemetry left update-failed"
# Nor does a run that ended before the install began (a mistyped option, a
# module request refused): INSTALL_STAGE is empty until then.
reset not-begun
mkdir -p "${CASA_STATE_DIR}"
INSTALL_STAGE="" Write_Update_Failed_Marker "" none
[[ ! -e "${CASA_STATE_DIR}/update-failed" ]] || fail "a run that never began left update-failed"
# The checks of the machine (start to requirements) refuse systems ReCasaOS is
# never installed on: they write only where /var/lib/casaos already is.
for stage in start arch os distribution requirements; do
    reset "refused-${stage}"
    Write_Update_Failed_Marker "${stage}" none
    [[ ! -e "${CASA_STATE_DIR}" ]] || fail "a refusal at ${stage} made ${CASA_STATE_DIR}"
done
reset refused-on-a-box
mkdir -p "${CASA_STATE_DIR}"
Write_Update_Failed_Marker distribution none
[[ -f "${CASA_STATE_DIR}/update-failed" ]] || fail "a box's update stopped at distribution left no update-failed"
# A first install that fails further on counts: its next run's core sends it.
reset first-install-fails
# the tools it runs, and no casaos binary, whatever this machine has
for tool in mkdir install tee; do ln -s "$(command -v "${tool}")" "${BIN_DIR}/${tool}"; done
PREVIOUS_RELEASE="" PATH="${BIN_DIR}" Write_Update_Failed_Marker depends none
[[ "$(cat "${CASA_STATE_DIR}/update-failed")" == $'target=v0.5.300\nprevious=new\nstage=depends\nundo=none' ]] ||
    fail "a first install that failed at depends: $(cat "${CASA_STATE_DIR}/update-failed" 2>&1)"
# Ctrl-C is the person's choice, not a failure of the release.
reset ctrl-c
(
    STOPPED_CASA_SERVICES=() UNDO_SAVED=0 UNDO_NOTHING_BACK=0 INSTALL_COMPLETED=0 FORK_RELEASE_REPLACED=0
    mkdir -p "${CASA_STATE_DIR}"
    onExit 130
) >/dev/null
[[ ! -e "${CASA_STATE_DIR}/update-failed" ]] || fail "a run stopped with Ctrl-C left update-failed"
echo "ok: no update-failed with --no-telemetry, before the install began, on a refused system, or after Ctrl-C"

# INSTALL_STAGE names the step a run is at, for update-failed: set before the
# copy is kept, before the migrations and before the services' check; every word
# is one the core takes, and the README lists it.
keep="$(line_of -xF '    INSTALL_STAGE=keep_copy')"
((keep < "$(line_of -F 'Save_For_Undo "${BUILD_DIR}/sysroot"')")) || fail "INSTALL_STAGE=keep_copy comes after Save_For_Undo"
migrations="$(line_of -xF '    INSTALL_STAGE=migrations')"
((migrations < "$(line_of -F 'for MIGRATION_SCRIPT in')")) || fail "INSTALL_STAGE=migrations comes after the migrations"
services="$(line_of -xF 'INSTALL_STAGE=services')"
((services < "$(line_of -x 'Check_Service_status')")) || fail "INSTALL_STAGE=services comes after the services' check"
begun="$(line_of -xF 'INSTALL_STAGE=start')"
((begun > "$(line_of -x 'Validate_Module_Request')" && begun < "$(line_of -x 'Detach_From_CasaOS_Service')")) ||
    fail "INSTALL_STAGE=start is not set between the module request's check and the detach"
stages="$(grep -oE '^[[:space:]]*INSTALL_STAGE=[^[:space:]]*' "${INSTALL_SH}" | sed 's/.*=//; s/"//g' | grep -v '^$' | sort -u)"
[[ -n "${stages}" ]] || fail "install.sh sets no INSTALL_STAGE"
README="$(tr -d '\r' <"${ROOT}/README.md")"
for stage in ${stages} interrupted; do
    [[ "${stage}" =~ ^[a-z0-9_]{1,24}$ ]] || fail "the stage '${stage}' is not a word the core takes"
    [[ "${README}" == *"\`${stage}\`"* ]] || fail "the README does not list the stage '${stage}'"
done
echo "ok: INSTALL_STAGE is set before each step, in words the core takes and the README lists"

# INSTALL_CAUSE: every word install.sh can leave in update-failed, set by hand or named by
# Docker_Failure_Cause, is one the core takes and the README lists.
causes="$({
    grep -oE 'INSTALL_CAUSE=[a-z_]+' "${INSTALL_SH}" | sed 's/.*=//'
    sed -n '/^Docker_Failure_Cause() {$/,/^}$/p' "${INSTALL_SH}" | grep -oE 'echo [a-z_]+' | sed 's/echo //'
} | sort -u)"
[[ "$(wc -w <<<"${causes}")" -ge 10 ]] || fail "install.sh names too few causes: ${causes}"
for cause in ${causes}; do
    [[ "${cause}" =~ ^[a-z0-9_]{1,32}$ ]] || fail "the cause '${cause}' is not a word the core takes"
    [[ "${README}" == *"\`${cause}\`"* ]] || fail "the README does not list the cause '${cause}'"
done
echo "ok: every cause install.sh names is a word the core takes and the README lists"

# --no-telemetry or RECASAOS_TELEMETRY=0 (both set NO_TELEMETRY): telemetry-off,
# root's alone. Without either, an earlier choice is left exactly as it is.
reset turned-off
out="$(NO_TELEMETRY=1 Write_Telemetry_Markers)"
[[ -e "${CASA_STATE_DIR}/telemetry-off" ]] || fail "NO_TELEMETRY=1 wrote no telemetry-off"
expect_mode "${CASA_STATE_DIR}/telemetry-off" 600
[[ "${out}" == *"Anonymous statistics turned off."* ]] || fail "NO_TELEMETRY=1 did not say so: ${out}"
# upgraded-from too: turned back on from the dashboard, the box still sends its version_changed.
[[ -s "${CASA_STATE_DIR}/upgraded-from" ]] || fail "NO_TELEMETRY=1 wrote no upgraded-from"
expect_mode "${CASA_STATE_DIR}/upgraded-from" 600

reset kept
mkdir -p "${CASA_STATE_DIR}"
: >"${CASA_STATE_DIR}/telemetry-off"
printf '{"enabled":false,"id":"kept","notice_seen":true}\n' >"${CASA_STATE_DIR}/telemetry.json"
Write_Telemetry_Markers >/dev/null
[[ -e "${CASA_STATE_DIR}/telemetry-off" ]] || fail "a run without the flag removed telemetry-off"
[[ "$(cat "${CASA_STATE_DIR}/telemetry.json")" == '{"enabled":false,"id":"kept","notice_seen":true}' ]] ||
    fail "a run without the flag touched telemetry.json"

reset not-asked
Write_Telemetry_Markers >/dev/null
[[ ! -e "${CASA_STATE_DIR}/telemetry-off" ]] || fail "a run without the flag wrote telemetry-off"
echo "ok: telemetry-off only when asked, an earlier choice kept"

# no_telemetry <install.sh arguments>: the NO_TELEMETRY that install.sh's own
# lines give for those arguments and this environment. The lines are copied out
# of install.sh the way the functions are, so this runs anywhere.
no_telemetry() {
    (
        # shellcheck disable=SC2329 # called by the getopts loop copied below
        usage() { exit "$1"; }
        eval "$(sed -n '/^NO_TELEMETRY=0$/,/^fi$/p' "${INSTALL_SH}")"
        eval "$(sed -n '/^while getopts /,/^done$/p' "${INSTALL_SH}")"
        echo "${NO_TELEMETRY}"
    )
}
[[ "$(no_telemetry)" == 0 ]] || fail "no flag set NO_TELEMETRY"
[[ "$(no_telemetry --no-telemetry)" == 1 ]] || fail "--no-telemetry did not set NO_TELEMETRY"
[[ "$(RECASAOS_TELEMETRY=0 no_telemetry)" == 1 ]] || fail "RECASAOS_TELEMETRY=0 did not set NO_TELEMETRY"
[[ "$(RECASAOS_TELEMETRY=1 no_telemetry)" == 0 ]] || fail "RECASAOS_TELEMETRY=1 set NO_TELEMETRY"
echo "ok: --no-telemetry and RECASAOS_TELEMETRY=0 set NO_TELEMETRY, nothing else does"

# The option itself, through install.sh's own parsing.
if [[ -r /etc/os-release ]]; then
    bash "${ROOT}/install.sh" -h >"${WORK}/usage.txt" 2>/dev/null || fail "install.sh -h failed"
    grep -e '--no-telemetry' "${WORK}/usage.txt" >/dev/null || fail "usage does not name --no-telemetry"
    grep -F 'https://github.com/ReCasaOS/CasaOS-Install#anonymous-statistics' "${WORK}/usage.txt" >/dev/null ||
        fail "usage does not link the README section"
    bash "${ROOT}/install.sh" --no-telemetry -h >/dev/null 2>&1 || fail "--no-telemetry is refused"
    if bash "${ROOT}/install.sh" --no-such-option >/dev/null 2>&1; then
        fail "an unknown long option is accepted"
    fi
    echo "ok: install.sh takes --no-telemetry and refuses other long options"
fi

# Telemetry_Notice: on unless this run turned them off, that request still
# waits for the core, or the core has them off; the README section either way.
README_URL="https://github.com/ReCasaOS/CasaOS-Install#anonymous-statistics"
expect_notice() { # <on|off> <case>
    local out
    out="$(Telemetry_Notice)"
    [[ "${out}" == *"Anonymous statistics are $1."* ]] || fail "$2: the notice does not say $1: ${out}"
    [[ "${out}" == *"${README_URL}"* ]] || fail "$2: the notice does not link ${README_URL}"
}
reset notice
expect_notice on "nothing on the box yet"
NO_TELEMETRY=1 expect_notice off "--no-telemetry"
mkdir -p "${CASA_STATE_DIR}"
: >"${CASA_STATE_DIR}/telemetry-off"
expect_notice off "telemetry-off waiting for the core"
rm "${CASA_STATE_DIR}/telemetry-off"
printf '{"enabled":false,"id":"x","notice_seen":true}\n' >"${CASA_STATE_DIR}/telemetry.json"
expect_notice off "the core has them off"
printf '{\n  "enabled": false\n}\n' >"${CASA_STATE_DIR}/telemetry.json"
expect_notice off "the core has them off, indented"
printf '{"enabled":true,"id":"x","notice_seen":false}\n' >"${CASA_STATE_DIR}/telemetry.json"
expect_notice on "the core has them on"

# And it closes the run: install.sh's last line calls it.
last="$(grep -v '^[[:space:]]*$' "${INSTALL_SH}" | tail -n 1)"
[[ "${last}" == Telemetry_Notice ]] || fail "install.sh ends with '${last}', not the Telemetry_Notice call"
echo "ok: the closing notice says on or off, links the README, and ends install.sh"
