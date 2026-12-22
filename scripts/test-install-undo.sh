#!/usr/bin/env bash
#
# Checks that an update which fails after its services were stopped leaves the
# box as it was: the files the new release wrote over, the settings and the
# databases all come back, and the services that were running restart on them.
#
# The functions are copied out of install.sh as they stand and run against a
# root made for the check (CASA_UNDO_ROOT): nothing is installed or stopped.
#
#   bash scripts/test-install-undo.sh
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

# a function as the script has it
take() { # <function>
    sed -n "/^$1() {\$/,/^}\$/p" "${INSTALL_SH}"
}

for fn in Save_For_Undo Write_Undo_Copy Undo_Update Previous_Release Write_Update_Failed_Marker onExit; do
    [[ -n "$(take "${fn}")" ]] || fail "install.sh has no ${fn}"
done

# a box with a release installed, and the sysroot of the next one
new_box() { # <dir>
    local box="$1"
    rm -rf "${box}"
    mkdir -p "${box}/root/usr/bin" "${box}/root/etc/casaos" "${box}/root/var/lib/casaos/db" \
        "${box}/sysroot/usr/bin" "${box}/sysroot/etc/casaos" "${box}/sysroot/var/lib/casaos"
    echo "old core" >"${box}/root/usr/bin/casaos"
    echo "old gateway" >"${box}/root/usr/bin/casaos-gateway"
    echo "old uninstaller" >"${box}/root/usr/bin/casaos-uninstall"
    echo "port=80" >"${box}/root/etc/casaos/gateway.ini"
    echo "old sample" >"${box}/root/etc/casaos/gateway.ini.sample"
    echo "old users" >"${box}/root/var/lib/casaos/db/user.db"
    chmod 750 "${box}/root/var/lib/casaos/db"
    echo "old core db" >"${box}/root/var/lib/casaos/casaOS.db"
    echo "v0.5.1" >"${box}/root/var/lib/casaos/fork-release"
    echo "the files of v0.5.1" >"${box}/root/var/lib/casaos/manifest"
    echo "an app's own data" >"${box}/root/var/lib/casaos/kept"

    echo "new core" >"${box}/sysroot/usr/bin/casaos"
    echo "new gateway" >"${box}/sysroot/usr/bin/casaos-gateway"
    echo "a tool this release adds" >"${box}/sysroot/usr/bin/casaos-new-tool"
    echo "sample" >"${box}/sysroot/etc/casaos/gateway.ini.sample"
    echo "v0.5.2" >"${box}/sysroot/var/lib/casaos/fork-release"
}

# what the installer has around these functions
prelude() { # <box>
    cat <<EOF
set -e
sudo_cmd=""
CASA_UNDO_ROOT="$1/root"
CASA_STATE_DIR="$1/root/var/lib/casaos"
CASA_UNDO_DIR="$1/root/var/lib/casaos/update/undo"
CASA_SERVICES=(casaos-gateway.service casaos.service)
STOPPED_CASA_SERVICES=(casaos-gateway.service casaos.service)
INSTALL_COMPLETED=0
PREVIOUS_FORK_RELEASE=""
FORK_RELEASE_REPLACED=0
POLICY_RC_D_ADDED=""
UNDO_SAVED=0
UNDO_NOTHING_BACK=0
UNDO_AT_BOOT=0
UNDO_FOLDERS=(etc/casaos var/lib/casaos/db)
CASAOS_UPDATE_LOG="$1/upgrade.log"
CASAOS_INSTALL_RELEASE_TAG=v0.5.2
PREVIOUS_RELEASE=v0.5.1
INSTALL_STAGE=install
systemctl() { echo "systemctl \$*" >>"$1/calls"; }
sync() { echo "sync" >>"$1/calls"; }
Show() { echo "Show \$*"; [[ "\$1" != 1 ]] || exit 1; }
EOF
    take Save_For_Undo
    take Write_Undo_Copy
    take Write_Undo_At_Boot
    take Undo_Update
    take Previous_Release
    take Write_Update_Failed_Marker
    take onExit
}

# what the new release and its services do to the box before the failure
replace() { # <box>
    cat <<EOF
PREVIOUS_FORK_RELEASE="\$(cat "$1/root/var/lib/casaos/fork-release" 2>/dev/null || true)"
FORK_RELEASE_REPLACED=1
cp -rf "$1/sysroot"/* "$1/root/"
echo "port=8080" >"$1/root/etc/casaos/gateway.ini"
echo "added by the new release" >"$1/root/etc/casaos/new.conf"
echo "migrated users" >"$1/root/var/lib/casaos/db/user.db"
chmod 700 "$1/root/var/lib/casaos/db"
echo "left by the new service" >"$1/root/var/lib/casaos/db/user.db-wal"
echo "migrated core db" >"$1/root/var/lib/casaos/casaOS.db"
echo "left by the new core" >"$1/root/var/lib/casaos/casaOS.db-wal"
echo "the files of v0.5.2" >"$1/root/var/lib/casaos/manifest"
# downloaded beside the release, not part of its sysroot
echo "new uninstaller" >"$1/root/usr/bin/casaos-uninstall"
EOF
}

is() { # <file> <content> <what>
    [[ -f "$1" ]] || fail "$3: $1 is missing"
    [[ "$(cat "$1")" == "$2" ]] || fail "$3: $1 holds '$(cat "$1")', not '$2'"
}

###############################################################################
# An update that fails after the copy                                         #
###############################################################################

BOX="${WORK}/failed"
new_box "${BOX}"
{
    prelude "${BOX}"
    echo "trap 'onExit \$?' EXIT"
    echo "Save_For_Undo \"${BOX}/sysroot\""
    echo "UNDO_SAVED=1"
    replace "${BOX}"
    echo "exit 1"
} >"${BOX}/run.sh"

# under a tight umask, as a hardened box has it: the copy's own folders take it, / must not
root_mode="$(stat -c %a "${BOX}/root")"
# the new release gives the databases' folder another mode (see replace)
db_mode="$(stat -c %a "${BOX}/root/var/lib/casaos/db")"
if (umask 027 && bash "${BOX}/run.sh" >"${BOX}/out" 2>&1); then
    fail "a failed update ended with status 0"
fi
[[ "$(stat -c %a "${BOX}/root")" == "${root_mode}" ]] ||
    fail "putting the release back changed the mode of / from ${root_mode} to $(stat -c %a "${BOX}/root")"

is "${BOX}/root/usr/bin/casaos" "old core" "after a failed update"
is "${BOX}/root/usr/bin/casaos-gateway" "old gateway" "after a failed update"
is "${BOX}/root/usr/bin/casaos-uninstall" "old uninstaller" "after a failed update"
is "${BOX}/root/etc/casaos/gateway.ini" "port=80" "after a failed update"
is "${BOX}/root/etc/casaos/gateway.ini.sample" "old sample" "after a failed update"
is "${BOX}/root/var/lib/casaos/db/user.db" "old users" "after a failed update"
is "${BOX}/root/var/lib/casaos/casaOS.db" "old core db" "after a failed update"
is "${BOX}/root/var/lib/casaos/fork-release" "v0.5.1" "after a failed update"
is "${BOX}/root/var/lib/casaos/kept" "an app's own data" "after a failed update"
is "${BOX}/root/var/lib/casaos/manifest" "the files of v0.5.1" "after a failed update"
[[ "$(stat -c %a "${BOX}/root/var/lib/casaos/db")" == "${db_mode}" ]] ||
    fail "the databases' folder has mode $(stat -c %a "${BOX}/root/var/lib/casaos/db"), not the ${db_mode} it had"
[[ ! -e "${BOX}/root/etc/casaos/new.conf" ]] || fail "a setting the new release added is still there"
[[ ! -e "${BOX}/root/var/lib/casaos/db/user.db-wal" ]] || fail "a journal the new service left beside an old database is still there"
[[ ! -e "${BOX}/root/var/lib/casaos/casaOS.db-wal" ]] || fail "a journal the new core left beside its old database is still there"
[[ ! -e "${BOX}/root/var/lib/casaos/update/undo" ]] || fail "the copy is still there after it was put back"
grep -q "CasaOS upgrade failed" "${BOX}/out" || fail "the dashboard's line is missing: $(cat "${BOX}/out")"
is "${BOX}/root/var/lib/casaos/update-failed" $'target=v0.5.2\nprevious=v0.5.1\nstage=install\nundo=put_back' "after a failed update"
pass "a failed update puts the files, the settings and the databases back, and says so to the statistics"

# every service is stopped before anything is put back, and only then do the
# ones that were running start again
last_stop="$(grep -n "^systemctl stop" "${BOX}/calls" | tail -n 1 | cut -d: -f1)"
first_start="$(grep -n "^systemctl start" "${BOX}/calls" | head -n 1 | cut -d: -f1)"
[[ "$(grep -c "^systemctl stop" "${BOX}/calls")" == 2 ]] || fail "not every service was stopped: $(cat "${BOX}/calls")"
[[ "$(grep -c "^systemctl start" "${BOX}/calls")" == 2 ]] || fail "not every stopped service was started: $(cat "${BOX}/calls")"
((last_stop < first_start)) || fail "a service started before the last one stopped: $(cat "${BOX}/calls")"
grep -q "daemon-reload" "${BOX}/calls" || fail "systemd was not told the unit files changed back"
# what was put back is on the disk before the copy goes
reload_line="$(grep -n "daemon-reload" "${BOX}/calls" | tail -n 1 | cut -d: -f1)"
sync_line="$(grep -n "^sync$" "${BOX}/calls" | tail -n 1 | cut -d: -f1)"
((${sync_line:-0} > reload_line)) || fail "the copy is dropped before what was put back is on the disk: $(cat "${BOX}/calls")"
pass "the services stop, then restart on what was put back"

[[ ! -e "${BOX}/root/var/lib/casaos/update/undo/running" ]] || fail "a failed update leaves its mark for the next start"
pass "a failed update leaves nothing for the next start to do"

###############################################################################
# An update cut short by a power cut                                          #
###############################################################################

# the update dies with no onExit: the copy and its mark are left, and the
# start that follows runs undo-at-boot.sh before any service
cut_run() { # <box> [a line run before the update]
    new_box "$1"
    {
        prelude "$1"
        echo "${2:-}"
        echo "Save_For_Undo \"$1/sysroot\""
        echo "UNDO_SAVED=1"
        replace "$1"
        echo 'kill -9 $$'
    } >"$1/run.sh"
    bash "$1/run.sh" >"$1/out" 2>&1 && fail "the update was not cut short"
    return 0
}
BOX="${WORK}/cut"
cut_run "${BOX}"
UNDO="${BOX}/root/var/lib/casaos/update/undo"
UNIT="${BOX}/root/etc/systemd/system/casaos-update-undo.service"
[[ -f "${UNDO}/running" && -f "${UNDO}/undo-at-boot.sh" ]] || fail "a power cut leaves no mark or no script for the next start: $(ls -A "${UNDO}")"
[[ -f "${UNIT}" ]] || fail "the service of the next start is missing"
grep -qx "ConditionPathExists=${UNDO}/running" "${UNIT}" || fail "the service runs without the mark: $(cat "${UNIT}")"
for service in casaos-gateway.service casaos.service; do
    grep -q "^Before=.*\b${service}\b" "${UNIT}" || fail "the service does not run before ${service}: $(cat "${UNIT}")"
done
grep -qx "ExecStart=/bin/bash ${UNDO}/undo-at-boot.sh" "${UNIT}" || fail "the service does not run the script: $(cat "${UNIT}")"
# the new local storage's -init would read the settings and the databases while they are put back
grep -qx "After=casaos-local-storage-first.service" "${UNIT}" || fail "the service runs beside casaos-local-storage-first: $(cat "${UNIT}")"
grep -qx "RequiresMountsFor=${BOX}/root/etc/casaos ${BOX}/root/var/lib/casaos/db" "${UNIT}" || fail "the service may run before the disks of the folders: $(cat "${UNIT}")"
grep -qx "TimeoutStartSec=1h" "${UNIT}" || fail "a way back stuck on a dead disk would hold the start for ever: $(cat "${UNIT}")"
grep -q "^systemctl enable casaos-update-undo.service" "${BOX}/calls" || fail "the service is not enabled: $(cat "${BOX}/calls")"
# the copy is on the disk before its marks: a power cut must never find a mark over a copy still in memory
complete_sync="$(grep -c "^sync$" "${BOX}/calls")"
((complete_sync >= 2)) || fail "the copy and its marks are not written to the disk: $(cat "${BOX}/calls")"
sync_at="$(grep -n "^sync$" "${UNDO}/undo-at-boot.sh" | head -n 1 | cut -d: -f1)"
rm_at="$(grep -n 'rm -f "${CASA_UNDO_DIR}/running"' "${UNDO}/undo-at-boot.sh" | cut -d: -f1)"
((${sync_at:-99999} < ${rm_at:-0})) || fail "the start drops its mark before what it put back is on the disk"
is "${BOX}/root/usr/bin/casaos" "new core" "after the power cut"
# the next start: systemd runs the script with nothing of the installer around it
: >"${BOX}/calls"
env -i PATH="${PATH}" bash -c "systemctl() { echo \"systemctl \$*\" >>\"${BOX}/calls\"; }; export -f systemctl; bash \"${UNDO}/undo-at-boot.sh\"" >"${BOX}/boot.out" 2>&1 ||
    fail "the script of the next start failed: $(cat "${BOX}/boot.out")"
is "${BOX}/root/usr/bin/casaos" "old core" "after the start that followed a power cut"
is "${BOX}/root/etc/casaos/gateway.ini" "port=80" "after the start that followed a power cut"
is "${BOX}/root/var/lib/casaos/db/user.db" "old users" "after the start that followed a power cut"
is "${BOX}/root/var/lib/casaos/fork-release" "v0.5.1" "after the start that followed a power cut"
[[ ! -e "${UNDO}" ]] || fail "the copy is still there after the start put it back"
if grep -q "^systemctl stop" "${BOX}/calls"; then
    fail "the start stopped services, whose start then never comes: $(cat "${BOX}/calls")"
fi
grep -q "power cut" "${BOX}/upgrade.log" || fail "the update log does not say what the start did: $(cat "${BOX}/upgrade.log" 2>/dev/null)"
is "${BOX}/root/var/lib/casaos/update-failed" $'target=v0.5.2\nprevious=v0.5.1\nstage=interrupted\nundo=put_back\ncause=machine_restarted' "after the start that followed a power cut"
pass "after a power cut, the next start puts the release back before the services"

# the start cannot put the copy back: the mark goes, so the next start does not try again, and the copy stays
BOX="${WORK}/cutfail"
cut_run "${BOX}"
UNDO="${BOX}/root/var/lib/casaos/update/undo"
env -i PATH="${PATH}" bash -c "tar() { case \" \$* \" in *\" -xpf \"*) return 2 ;; *) command tar \"\$@\" ;; esac; }; export -f tar; systemctl() { :; }; export -f systemctl; bash \"${UNDO}/undo-at-boot.sh\"" >"${BOX}/boot.out" 2>&1
[[ ! -e "${UNDO}/running" ]] || fail "a start that could not put the copy back leaves its mark: it would try at every start"
[[ -f "${UNDO}/complete" ]] || fail "a copy the start could not put back is gone"
grep -q "Nothing could be put back" "${BOX}/upgrade.log" || fail "the log does not say nothing was put back: $(cat "${BOX}/upgrade.log")"
is "${BOX}/root/var/lib/casaos/update-failed" $'target=v0.5.2\nprevious=v0.5.1\nstage=interrupted\nundo=nothing_back\ncause=machine_restarted' "after a start that could not put the copy back"
pass "a start that cannot put the copy back tries once, and keeps the copy"

# A box that came from upstream CasaOS had no fork-release: put back, it has none again
BOX="${WORK}/cutupstream"
cut_run "${BOX}" "rm -f \"${BOX}/root/var/lib/casaos/fork-release\""
UNDO="${BOX}/root/var/lib/casaos/update/undo"
is "${BOX}/root/var/lib/casaos/fork-release" "v0.5.2" "after the power cut, on a box from upstream"
env -i PATH="${PATH}" bash -c "systemctl() { :; }; export -f systemctl; bash \"${UNDO}/undo-at-boot.sh\"" >"${BOX}/boot.out" 2>&1
is "${BOX}/root/usr/bin/casaos" "old core" "after the start that followed a power cut, on a box from upstream"
[[ ! -e "${BOX}/root/var/lib/casaos/fork-release" ]] || fail "a box from upstream says it runs $(cat "${BOX}/root/var/lib/casaos/fork-release") once put back"
pass "a box from upstream CasaOS has no release tag once put back"

# The update is killed while the box keeps running (the kernel out of memory,
# a stop that timed out): the unit it runs in puts the copy back at once
# (ExecStopPost, see Detach_From_CasaOS_Service), stopping then starting the services.
BOX="${WORK}/killed"
cut_run "${BOX}"
UNDO="${BOX}/root/var/lib/casaos/update/undo"
: >"${BOX}/calls"
env -i PATH="${PATH}" bash -c "systemctl() { echo \"systemctl \$*\" >>\"${BOX}/calls\"; }; export -f systemctl; bash \"${UNDO}/undo-at-boot.sh\" --now" >"${BOX}/boot.out" 2>&1 ||
    fail "the way back after a kill failed: $(cat "${BOX}/boot.out")"
is "${BOX}/root/usr/bin/casaos" "old core" "after a kill"
is "${BOX}/root/var/lib/casaos/db/user.db" "old users" "after a kill"
[[ ! -e "${UNDO}" ]] || fail "the copy is still there after a kill put it back"
last_stop="$(grep -n "^systemctl stop" "${BOX}/calls" | tail -n 1 | cut -d: -f1)"
first_start="$(grep -n "^systemctl start" "${BOX}/calls" | head -n 1 | cut -d: -f1)"
[[ -n "${last_stop}" && -n "${first_start}" ]] && ((last_stop < first_start)) ||
    fail "after a kill the services are not stopped, then started again: $(cat "${BOX}/calls")"
[[ "$(grep -c "^systemctl start" "${BOX}/calls")" == 2 ]] || fail "not every service starts again after a kill: $(cat "${BOX}/calls")"
is "${BOX}/root/var/lib/casaos/update-failed" $'target=v0.5.2\nprevious=v0.5.1\nstage=interrupted\nundo=put_back\ncause=update_killed' "after a kill"
pass "an update killed while the box runs is put back at once, and its services start again"

# the same, after an update that ended by itself: no mark, nothing to do
BOX="${WORK}/nomark"
cut_run "${BOX}"
UNDO="${BOX}/root/var/lib/casaos/update/undo"
rm -f "${UNDO}/running"
: >"${BOX}/calls"
env -i PATH="${PATH}" bash -c "systemctl() { echo \"systemctl \$*\" >>\"${BOX}/calls\"; }; export -f systemctl; bash \"${UNDO}/undo-at-boot.sh\" --now" >"${BOX}/boot.out" 2>&1 ||
    fail "the way back without a mark failed: $(cat "${BOX}/boot.out")"
is "${BOX}/root/usr/bin/casaos" "new core" "after the way back found no mark"
[[ ! -s "${BOX}/calls" ]] || fail "the way back without a mark touched services: $(cat "${BOX}/calls")"
pass "without its mark, the way back does nothing"

# the uninstaller takes the unit away with the others
UNINSTALL_SH="${WORK}/casaos-uninstall"
tr -d '\r' <"${ROOT}/casaos-uninstall" >"${UNINSTALL_SH}"
sed -n '/^readonly CASA_SERVICES=(/,/^)/p' "${UNINSTALL_SH}" | grep -q '"casaos-update-undo.service"' ||
    fail "the uninstaller does not stop and disable casaos-update-undo.service"
grep -q 'rm -f /etc/systemd/system/casaos-update-undo.service' "${UNINSTALL_SH}" ||
    fail "the uninstaller leaves the unit file of casaos-update-undo.service"
pass "the uninstaller removes the service of the next start"

###############################################################################
# An update that fails before anything was saved                              #
###############################################################################

BOX="${WORK}/early"
new_box "${BOX}"
{
    prelude "${BOX}"
    echo 'PREVIOUS_RELEASE=""'
    echo "INSTALL_STAGE=docker"
    echo "trap 'onExit \$?' EXIT"
    echo "exit 1"
} >"${BOX}/run.sh"
bash "${BOX}/run.sh" >"${BOX}/out" 2>&1 && fail "a failed update ended with status 0"
is "${BOX}/root/usr/bin/casaos" "old core" "after an early failure"
is "${BOX}/root/var/lib/casaos/update-failed" $'target=v0.5.2\nprevious=v0.5.1\nstage=docker\nundo=none' "after an early failure"
is "${BOX}/root/etc/casaos/gateway.ini" "port=80" "after an early failure"
if grep -q "^systemctl stop" "${BOX}/calls" 2>/dev/null; then
    fail "an early failure stopped services: $(cat "${BOX}/calls")"
fi
pass "a failure before the copy changes nothing"

###############################################################################
# A copy that cannot be made                                                  #
###############################################################################

BOX="${WORK}/full"
new_box "${BOX}"
{
    prelude "${BOX}"
    # a disk with no room left
    echo 'tar() { echo "tar: write error: No space left on device" >&2; return 2; }'
    echo "Save_For_Undo \"${BOX}/sysroot\" && echo SAVED || echo REFUSED"
} >"${BOX}/run.sh"
out="$(bash "${BOX}/run.sh" 2>&1)" || fail "the check itself stopped: ${out}"
grep -q "^REFUSED$" <<<"${out}" || fail "a copy that could not be written was taken for made: ${out}"
is "${BOX}/root/usr/bin/casaos" "old core" "after a copy that could not be made"
[[ ! -e "${BOX}/root/var/lib/casaos/update/undo" ]] || fail "half a copy is left on a disk that is full"
pass "a copy that cannot be made is reported, and leaves nothing"

# files that cannot be copied are no copy either
BOX="${WORK}/nocp"
new_box "${BOX}"
{
    prelude "${BOX}"
    # xargs is what runs cp over the list of files
    echo 'xargs() { echo "cp: error writing: No space left on device" >&2; return 1; }'
    echo "Save_For_Undo \"${BOX}/sysroot\" && echo SAVED || echo REFUSED"
} >"${BOX}/run.sh"
out="$(bash "${BOX}/run.sh" 2>&1)" || fail "the check itself stopped: ${out}"
grep -q "^REFUSED$" <<<"${out}" || fail "a copy whose files could not be written was taken for made: ${out}"
[[ ! -e "${BOX}/root/var/lib/casaos/update/undo" ]] || fail "half a copy is left when its files cannot be written"
pass "files that cannot be copied are reported, and leave nothing"

# a list of files that could not be made whole is no copy either
BOX="${WORK}/nolist"
new_box "${BOX}"
{
    prelude "${BOX}"
    echo 'find() { echo "find: cannot read" >&2; return 1; }'
    echo "Save_For_Undo \"${BOX}/sysroot\" && echo SAVED || echo REFUSED"
} >"${BOX}/run.sh"
out="$(bash "${BOX}/run.sh" 2>&1)" || fail "the check itself stopped: ${out}"
grep -q "^REFUSED$" <<<"${out}" || fail "a copy with no list of files was taken for made: ${out}"
pass "a list of files that cannot be made is reported"

# ... and the installer stops on it before it replaces anything
body="$(take DownloadAndInstallCasaOS)"
line_of() { grep -n -m1 -- "$1" <<<"${body}" | cut -d: -f1; }
stop_line="$(line_of 'systemctl stop "\${SERVICE}"')"
save_line="$(line_of 'Save_For_Undo .* || {$')"
save_end="$(awk -v from="${save_line:-0}" 'NR > from && /^    }$/ { print NR; exit }' <<<"${body}")"
flag_line="$(line_of '^    UNDO_SAVED=1$')"
migrate_line="$(line_of 'bash "\${MIGRATION_SCRIPT}"')"
copy_line="$(line_of 'cp -rf "\${SYSROOT_DIR}"/\* /')"
[[ -n "${stop_line}" && -n "${save_line}" && -n "${migrate_line}" && -n "${copy_line}" ]] ||
    fail "the installer does not stop, save, migrate and copy (${stop_line:-?} ${save_line:-?} ${migrate_line:-?} ${copy_line:-?})"
((stop_line < save_line && flag_line == save_end + 1 && save_line < migrate_line && migrate_line < copy_line)) ||
    fail "the copy for the way back is not made between the stop and the migrations"
pass "the installer saves after the stop and before it changes anything"

###############################################################################
# A first install                                                             #
###############################################################################

BOX="${WORK}/fresh"
new_box "${BOX}"
rm -rf "${BOX}/root/etc/casaos" "${BOX}/root/var/lib/casaos" "${BOX}/root/usr/bin"/*
{
    prelude "${BOX}"
    echo "Save_For_Undo \"${BOX}/sysroot\""
} >"${BOX}/run.sh"
bash "${BOX}/run.sh" >"${BOX}/out" 2>&1 || fail "a first install stopped on the copy: $(cat "${BOX}/out")"
[[ ! -e "${BOX}/root/var/lib/casaos/update/undo" ]] || fail "a first install kept a copy of nothing"
[[ ! -e "${BOX}/root/etc/systemd/system/casaos-update-undo.service" ]] || fail "a first install set up the way back at start"
pass "a first install has nothing to save"

# ... and the copy an earlier update left is not put back over it when it fails
BOX="${WORK}/stale"
new_box "${BOX}"
{
    prelude "${BOX}"
    echo "Save_For_Undo \"${BOX}/sysroot\""
} >"${BOX}/run.sh"
bash "${BOX}/run.sh" >"${BOX}/out" 2>&1 || fail "the copy could not be made: $(cat "${BOX}/out")"
[[ -f "${BOX}/root/var/lib/casaos/update/undo/complete" ]] || fail "the copy is not there to be left behind"
# the box is uninstalled (the uninstaller leaves update/), then installed again, and that install fails
rm -rf "${BOX}/root/etc/casaos" "${BOX}/root/var/lib/casaos/db" "${BOX}/root/var/lib/casaos"/*.db "${BOX}/root/usr/bin"/*
{
    prelude "${BOX}"
    echo "STOPPED_CASA_SERVICES=()"
    echo "trap 'onExit \$?' EXIT"
    echo "Save_For_Undo \"${BOX}/sysroot\""
    echo "UNDO_SAVED=1"
    echo "cp -rf \"${BOX}/sysroot\"/* \"${BOX}/root/\""
    echo "mkdir -p \"${BOX}/root/var/lib/casaos/db\""
    echo "echo 'new users' >\"${BOX}/root/var/lib/casaos/db/user.db\""
    echo "exit 1"
} >"${BOX}/run.sh"
bash "${BOX}/run.sh" >"${BOX}/out" 2>&1 && fail "a failed install ended with status 0"
is "${BOX}/root/usr/bin/casaos" "new core" "after a first install that failed"
is "${BOX}/root/var/lib/casaos/db/user.db" "new users" "after a first install that failed"
pass "a copy left by an earlier update is not put back over a new install"

###############################################################################
# A copy that cannot be put back                                              #
###############################################################################

# An archive cannot be read out. The settings and the databases must stay as
# the update left them, never empty: an empty database is a box that has lost
# its accounts. And the programs stay the new ones: old programs on databases
# the new ones changed is the one state to keep out of.
BOX="${WORK}/noundo"
new_box "${BOX}"
{
    prelude "${BOX}"
    echo 'tar() { case " $* " in *" -xpf "*) echo "tar: write error" >&2; return 2 ;; *) command tar "$@" ;; esac; }'
    echo "trap 'onExit \$?' EXIT"
    echo "Save_For_Undo \"${BOX}/sysroot\""
    echo "UNDO_SAVED=1"
    replace "${BOX}"
    echo "exit 1"
} >"${BOX}/run.sh"
bash "${BOX}/run.sh" >"${BOX}/out" 2>&1 && fail "a failed update ended with status 0"
is "${BOX}/root/etc/casaos/gateway.ini" "port=8080" "after a copy that could not be put back"
is "${BOX}/root/var/lib/casaos/db/user.db" "migrated users" "after a copy that could not be put back"
[[ ! -e "${BOX}/root/etc/casaos/.undo-restore" && ! -e "${BOX}/root/var/lib/casaos/db/.undo-restore" ]] ||
    fail "half of what was read out of an archive is left in a folder"
[[ -f "${BOX}/root/var/lib/casaos/update/undo/casaos.tar" && -f "${BOX}/root/var/lib/casaos/update/undo/db.tar" ]] ||
    fail "the copy that could not be put back is gone: $(cat "${BOX}/out")"
grep -q "nothing is put back" "${BOX}/out" || fail "nothing says the release was not put back: $(cat "${BOX}/out")"
[[ ! -e "${BOX}/root/var/lib/casaos/update/undo/running" ]] || fail "a copy onExit could not put back is left for the next start to try again"
is "${BOX}/root/usr/bin/casaos" "new core" "after a copy whose archives could not be put back"
is "${BOX}/root/var/lib/casaos/casaOS.db" "migrated core db" "after a copy whose archives could not be put back"
# the tag follows the programs that run: the new ones
is "${BOX}/root/var/lib/casaos/fork-release" "v0.5.2" "after a copy whose archives could not be put back"
# the release that stays keeps all its services: onExit starts again only the ones that ran before
if grep -q "^systemctl stop" "${BOX}/calls" 2>/dev/null; then
    fail "services were stopped though nothing was put back: $(cat "${BOX}/calls")"
fi
is "${BOX}/root/var/lib/casaos/update-failed" $'target=v0.5.2\nprevious=v0.5.1\nstage=install\nundo=nothing_back' "after a copy whose archives could not be put back"
pass "an archive that cannot be read out puts nothing back, and leaves the copy in place"

# The second archive cannot be read out, after the first one was: nothing of
# the first is left in its folder, and nothing is put back.
BOX="${WORK}/seconddb"
new_box "${BOX}"
{
    prelude "${BOX}"
    echo 'tar() { case " $* " in *" -xpf "*db.tar*) echo "tar: write error" >&2; return 2 ;; *) command tar "$@" ;; esac; }'
    echo "trap 'onExit \$?' EXIT"
    echo "Save_For_Undo \"${BOX}/sysroot\""
    echo "UNDO_SAVED=1"
    replace "${BOX}"
    echo "exit 1"
} >"${BOX}/run.sh"
bash "${BOX}/run.sh" >"${BOX}/out" 2>&1 && fail "a failed update ended with status 0"
[[ ! -e "${BOX}/root/etc/casaos/.undo-restore" ]] || fail "what was read out of the first archive is left in its folder"
is "${BOX}/root/etc/casaos/gateway.ini" "port=8080" "after a second archive that could not be read out"
is "${BOX}/root/usr/bin/casaos" "new core" "after a second archive that could not be read out"
pass "a second archive that cannot be read out puts nothing back, the first one neither"

# A database that cannot be put back keeps its journal: without it, what the
# new release had written to it and not yet into the file is lost.
BOX="${WORK}/keepwal"
new_box "${BOX}"
{
    prelude "${BOX}"
    echo "trap 'onExit \$?' EXIT"
    echo "Save_For_Undo \"${BOX}/sysroot\""
    echo "UNDO_SAVED=1"
    replace "${BOX}"
    # a folder sits where the core's database was: it cannot be copied back
    echo "rm -f \"${BOX}/root/var/lib/casaos/casaOS.db\""
    echo "mkdir -p \"${BOX}/root/var/lib/casaos/casaOS.db/in-the-way\""
    echo "echo 'a database the new release made' >\"${BOX}/root/var/lib/casaos/added.db\""
    echo "echo 'its journal' >\"${BOX}/root/var/lib/casaos/added.db-wal\""
    echo "exit 1"
} >"${BOX}/run.sh"
bash "${BOX}/run.sh" >"${BOX}/out" 2>&1 && fail "a failed update ended with status 0"
is "${BOX}/root/var/lib/casaos/casaOS.db-wal" "left by the new core" "beside a database that could not be put back"
is "${BOX}/root/var/lib/casaos/added.db-wal" "its journal" "beside a database the new release made"
[[ ! -e "${BOX}/root/var/lib/casaos/db/user.db-wal" ]] || fail "the journal beside a database that came back is still there"
pass "a journal goes only with a database that came back"

# A way back that did not finish left a .undo-restore in a folder: the next
# copy does not take it in, and the next way back goes through.
BOX="${WORK}/leftover"
new_box "${BOX}"
mkdir -p "${BOX}/root/etc/casaos/.undo-restore"
echo "left by an earlier way back" >"${BOX}/root/etc/casaos/.undo-restore/gateway.ini"
{
    prelude "${BOX}"
    echo "trap 'onExit \$?' EXIT"
    echo "Save_For_Undo \"${BOX}/sysroot\""
    echo "UNDO_SAVED=1"
    replace "${BOX}"
    echo "exit 1"
} >"${BOX}/run.sh"
bash "${BOX}/run.sh" >"${BOX}/out" 2>&1 && fail "a failed update ended with status 0"
grep -q "could not" "${BOX}/out" && fail "a .undo-restore left by an earlier run made the way back fail: $(cat "${BOX}/out")"
[[ ! -e "${BOX}/root/etc/casaos/.undo-restore" ]] || fail "a .undo-restore is left in the settings' folder"
is "${BOX}/root/etc/casaos/gateway.ini" "port=80" "after a way back with a .undo-restore left before"
[[ ! -e "${BOX}/root/var/lib/casaos/update/undo" ]] || fail "the copy is still there: $(cat "${BOX}/out")"
pass "a .undo-restore an earlier run left does not get into the copy"

# A copy left by an earlier run that cannot be kept aside: no update, and the copy stays
BOX="${WORK}/nokeep"
new_box "${BOX}"
mkdir -p "${BOX}/root/var/lib/casaos/update/undo"
touch "${BOX}/root/var/lib/casaos/update/undo/complete"
{
    prelude "${BOX}"
    echo 'mv() { echo "mv: Read-only file system" >&2; return 1; }'
    echo "Save_For_Undo \"${BOX}/sysroot\" && echo SAVED || echo REFUSED"
} >"${BOX}/run.sh"
out="$(bash "${BOX}/run.sh" 2>&1)" || fail "the check itself stopped: ${out}"
grep -q "^REFUSED$" <<<"${out}" || fail "an update went on though the copy before it could not be kept aside: ${out}"
grep -q "could not be kept aside" <<<"${out}" || fail "nothing says why: ${out}"
[[ -f "${BOX}/root/var/lib/casaos/update/undo/complete" ]] || fail "the copy that could not be kept aside is gone"
pass "a copy that cannot be kept aside stops the update and stays"

# One program cannot be copied back (a folder sits where it was). The rest
# comes back, the new release's journals go all the same, and the copy stays.
BOX="${WORK}/onefile"
new_box "${BOX}"
{
    prelude "${BOX}"
    echo "trap 'onExit \$?' EXIT"
    echo "Save_For_Undo \"${BOX}/sysroot\""
    echo "UNDO_SAVED=1"
    replace "${BOX}"
    echo "rm -f \"${BOX}/root/usr/bin/casaos-gateway\""
    echo "mkdir -p \"${BOX}/root/usr/bin/casaos-gateway/in-the-way\""
    echo "exit 1"
} >"${BOX}/run.sh"
bash "${BOX}/run.sh" >"${BOX}/out" 2>&1 && fail "a failed update ended with status 0"
grep -q "could not all be put back" "${BOX}/out" || fail "nothing says a program was not put back: $(cat "${BOX}/out")"
is "${BOX}/root/var/lib/casaos/casaOS.db" "old core db" "after one program that could not be put back"
is "${BOX}/root/var/lib/casaos/db/user.db" "old users" "after one program that could not be put back"
[[ ! -e "${BOX}/root/var/lib/casaos/casaOS.db-wal" ]] || fail "the new core's journal is left beside the old database when one program could not be put back"
[[ -f "${BOX}/root/var/lib/casaos/update/undo/complete" ]] || fail "the copy is gone though a program was not put back"
is "${BOX}/root/var/lib/casaos/update-failed" $'target=v0.5.2\nprevious=v0.5.1\nstage=install\nundo=partly' "after one program that could not be put back"
pass "one program that cannot be put back keeps the copy, and the journals go all the same"

# update-failed cannot be written (a folder sits where it goes): the release is
# put back and the services start all the same, and the run still fails.
BOX="${WORK}/nomarker"
new_box "${BOX}"
mkdir -p "${BOX}/root/var/lib/casaos/update-failed/in-the-way"
{
    prelude "${BOX}"
    echo "trap 'onExit \$?' EXIT"
    echo "Save_For_Undo \"${BOX}/sysroot\""
    echo "UNDO_SAVED=1"
    replace "${BOX}"
    echo "exit 1"
} >"${BOX}/run.sh"
bash "${BOX}/run.sh" >"${BOX}/out" 2>&1 && fail "a failed update whose update-failed cannot be written ended with status 0"
is "${BOX}/root/usr/bin/casaos" "old core" "after a failed update whose update-failed cannot be written"
[[ "$(grep -c "^systemctl start" "${BOX}/calls")" == 2 ]] || fail "an update-failed that cannot be written kept a service from starting: $(cat "${BOX}/calls")"
grep -q "CasaOS upgrade failed" "${BOX}/out" || fail "the dashboard's line is missing: $(cat "${BOX}/out")"
pass "an update-failed that cannot be written changes nothing of the way back"

# The swap of a folder does not finish: the copy stays
BOX="${WORK}/noswap"
new_box "${BOX}"
{
    prelude "${BOX}"
    echo 'rmdir() { echo "rmdir: Directory not empty" >&2; return 1; }'
    echo "trap 'onExit \$?' EXIT"
    echo "Save_For_Undo \"${BOX}/sysroot\""
    echo "UNDO_SAVED=1"
    replace "${BOX}"
    echo "exit 1"
} >"${BOX}/run.sh"
bash "${BOX}/run.sh" >"${BOX}/out" 2>&1 && fail "a failed update ended with status 0"
[[ -f "${BOX}/root/var/lib/casaos/update/undo/complete" ]] || fail "the copy is gone though a folder was not put back whole"
grep -q "The copy stays" "${BOX}/out" || fail "nothing says the copy stays: $(cat "${BOX}/out")"
pass "a folder that is not put back whole keeps the copy"

# the next update keeps that copy aside, and the one after does not replace it
{
    prelude "${BOX}"
    echo "Save_For_Undo \"${BOX}/sysroot\""
} >"${BOX}/run.sh"
bash "${BOX}/run.sh" >"${BOX}/out" 2>&1 || fail "the next update could not make its copy: $(cat "${BOX}/out")"
kept="${BOX}/root/var/lib/casaos/update/undo.kept"
[[ -f "${kept}/complete" ]] || fail "the copy that was never put back was not kept aside: $(cat "${BOX}/out")"
tar -xOf "${kept}/db.tar" ./user.db | grep -q "^old users$" || fail "the copy kept aside does not hold the old database"
echo "emptied" >"${BOX}/root/var/lib/casaos/db/user.db"
bash "${BOX}/run.sh" >"${BOX}/out" 2>&1 || fail "the update after that could not make its copy: $(cat "${BOX}/out")"
tar -xOf "${kept}/db.tar" ./user.db | grep -q "^old users$" || fail "the copy kept aside was replaced by a later one"
pass "a copy that was never put back is kept aside, the oldest one"

###############################################################################
# A failure once the install is complete                                      #
###############################################################################

BOX="${WORK}/late"
new_box "${BOX}"
{
    prelude "${BOX}"
    echo "trap 'onExit \$?' EXIT"
    echo "Save_For_Undo \"${BOX}/sysroot\""
    echo "UNDO_SAVED=1"
    replace "${BOX}"
    echo "INSTALL_COMPLETED=1"
    echo "exit 1"
} >"${BOX}/run.sh"
bash "${BOX}/run.sh" >"${BOX}/out" 2>&1 && fail "a run that exits 1 ended with status 0"
is "${BOX}/root/usr/bin/casaos" "new core" "after a failure past the services' check"
is "${BOX}/root/var/lib/casaos/db/user.db" "migrated users" "after a failure past the services' check"
[[ ! -e "${BOX}/root/var/lib/casaos/update-failed" ]] || fail "a failure after the services' check left update-failed: the install went through"
pass "a failure after the services' check undoes nothing"

###############################################################################
# Databases on another disk, behind a link                                    #
###############################################################################

BOX="${WORK}/linked"
new_box "${BOX}"
mkdir -p "${BOX}/disk"
mv "${BOX}/root/var/lib/casaos/db" "${BOX}/disk/db"
# the databases' folder alone: the installer's own copy onto / stops on a
# /etc/casaos or a /var/lib/casaos that is a link, so no update gets that far
if ln -s "${BOX}/disk/db" "${BOX}/root/var/lib/casaos/db" 2>/dev/null && [[ -L "${BOX}/root/var/lib/casaos/db" ]]; then
    {
        prelude "${BOX}"
        echo "trap 'onExit \$?' EXIT"
        echo "Save_For_Undo \"${BOX}/sysroot\""
        echo "UNDO_SAVED=1"
        replace "${BOX}"
        echo "exit 1"
    } >"${BOX}/run.sh"
    bash "${BOX}/run.sh" >"${BOX}/out" 2>&1 && fail "a failed update ended with status 0"
    [[ -L "${BOX}/root/var/lib/casaos/db" ]] || fail "the link to the databases' disk was replaced by a folder"
    is "${BOX}/disk/db/user.db" "old users" "behind a link, after a failed update"
    is "${BOX}/root/usr/bin/casaos" "old core" "behind a link, after a failed update"
    is "${BOX}/root/var/lib/casaos/casaOS.db" "old core db" "behind a link, after a failed update"
    [[ ! -e "${BOX}/root/var/lib/casaos/update/undo" ]] || fail "behind a link, the copy is still there: $(cat "${BOX}/out")"
    [[ ! -e "${BOX}/disk/db/user.db-wal" ]] || fail "behind a link, the new service's journal is still there"
    pass "databases behind a link are put back through it"
else
    # no real symbolic link here (Windows without the right to make one): the release workflow runs on Linux
    echo "skipped: no symbolic link can be made here"
fi

###############################################################################
# The services' check                                                         #
###############################################################################

# Since a failed check puts the whole release back, a service that is only
# slow to start must not fail it. systemctl answers from a script of states,
# one line per call and the last one for ever; sleep only counts.
check_run() { # <name> <states, one per call>
    BOX="${WORK}/check-$1"
    mkdir -p "${BOX}"
    printf '%s\n' "${@:2}" >"${BOX}/states"
    {
        cat <<EOF
set -e
sudo_cmd=""
CASA_SERVICES=(casaos-gateway.service casaos.service)
SERVICE_WAIT=20
SERVICE_SETTLE=5
systemctl() {
    local n state
    n=\$(cat "${BOX}/n" 2>/dev/null || echo 0)
    n=\$((n + 1))
    echo "\${n}" >"${BOX}/n"
    # a check with no end to its wait must fail this test, not hold it
    ((n < 200)) || { echo "systemctl was asked 200 times" >&2; kill \$\$; exit 1; }
    state=\$(sed -n "\${n}p" "${BOX}/states")
    [[ -n "\${state}" ]] || state=\$(tail -n 1 "${BOX}/states")
    echo "\${state}"
}
sleep() { echo "\$1" >>"${BOX}/slept"; }
Show() { echo "Show \$*"; [[ "\$1" != 1 ]] || { echo "cause=\${INSTALL_CAUSE}"; exit 1; }; }
EOF
        take Service_Failure_Cause
        take Check_Service_status
        echo "Check_Service_status"
        echo "echo PASSED"
    } >"${BOX}/run.sh"
    bash "${BOX}/run.sh" >"${BOX}/out" 2>&1 && grep -q "^PASSED$" "${BOX}/out"
}
slept() { awk '{ s += $1 } END { print s + 0 }' "${BOX}/slept"; }

check_run slow activating activating activating active ||
    fail "a service that takes three looks to start fails the check: $(cat "${BOX}/out")"
[[ "$(tail -n 1 "${BOX}/slept")" == 5 ]] || fail "the services are not looked at again 5 seconds later: $(tr '
' ' ' <"${BOX}/slept")"
pass "a service that is slow to start passes the check, and is looked at again"

# the wait is one for all the services: 16 seconds for the first leave 4 for the next
check_run shared activating activating activating activating activating activating activating activating active activating &&
    fail "a second service that never starts passes the check"
(($(slept) <= 24)) || fail "each service had its own wait: $(slept) seconds in all, not about 20"
pass "the services share one wait"

check_run never activating && fail "a service that never starts passes the check"
grep -q "casaos-gateway.service is not running" "${BOX}/out" || fail "the service that did not start is not named: $(cat "${BOX}/out")"
grep -qx "cause=gateway_not_running" "${BOX}/out" || fail "the cause does not name the gateway: $(cat "${BOX}/out")"
(($(slept) >= 20 && $(slept) <= 30)) || fail "the check waited $(slept) seconds for a service that never starts, not about 20"
pass "a service that never starts fails the check, after a bounded wait"

# both services are running at the first look, and the second is down at the next
check_run dies active active active failed && fail "a service that stops right after it started passes the check"
grep -q "casaos.service" "${BOX}/out" || fail "the service that stopped is not named: $(cat "${BOX}/out")"
grep -qx "cause=casaos_not_running" "${BOX}/out" || fail "the cause does not name casaos: $(cat "${BOX}/out")"
pass "a service that stops right after it started fails the check"

###############################################################################
# An update that succeeds                                                     #
###############################################################################

grep -q '^INSTALL_COMPLETED=1$' "${INSTALL_SH}" || fail "install.sh no longer marks the install as complete"
# the mark goes before the install counts as complete: a power cut in between puts back, the safe way
sed -n '/^Check_Service_status$/,/^INSTALL_COMPLETED=1$/p' "${INSTALL_SH}" | grep -q 'rm -f "${CASA_UNDO_DIR}/running"' ||
    fail "an update that succeeded leaves its mark for the next start"
sed -n '/^INSTALL_COMPLETED=1$/,/^Install_Modules$/p' "${INSTALL_SH}" | grep -q 'rm -rf "${CASA_UNDO_DIR}" "${CASA_UNDO_DIR}.kept"' ||
    fail "an update that succeeded keeps its copy, or the one kept aside"
pass "an update that succeeds drops the copy, and the one kept aside"

echo "all good"
