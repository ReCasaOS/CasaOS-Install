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

for fn in Save_For_Undo Undo_Update onExit; do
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
    echo "port=80" >"${box}/root/etc/casaos/gateway.ini"
    echo "old users" >"${box}/root/var/lib/casaos/db/user.db"
    echo "old core db" >"${box}/root/var/lib/casaos/casaOS.db"
    echo "v0.5.1" >"${box}/root/var/lib/casaos/fork-release"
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
systemctl() { echo "systemctl \$*" >>"$1/calls"; }
Show() { echo "Show \$*"; [[ "\$1" != 1 ]] || exit 1; }
EOF
    take Save_For_Undo
    take Undo_Update
    take onExit
}

# what the new release and its services do to the box before the failure
replace() { # <box>
    cat <<EOF
PREVIOUS_FORK_RELEASE="\$(cat "$1/root/var/lib/casaos/fork-release")"
FORK_RELEASE_REPLACED=1
cp -rf "$1/sysroot"/* "$1/root/"
echo "port=8080" >"$1/root/etc/casaos/gateway.ini"
echo "added by the new release" >"$1/root/etc/casaos/new.conf"
echo "migrated users" >"$1/root/var/lib/casaos/db/user.db"
echo "left by the new service" >"$1/root/var/lib/casaos/db/user.db-wal"
echo "migrated core db" >"$1/root/var/lib/casaos/casaOS.db"
echo "left by the new core" >"$1/root/var/lib/casaos/casaOS.db-wal"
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

if bash "${BOX}/run.sh" >"${BOX}/out" 2>&1; then
    fail "a failed update ended with status 0"
fi

is "${BOX}/root/usr/bin/casaos" "old core" "after a failed update"
is "${BOX}/root/usr/bin/casaos-gateway" "old gateway" "after a failed update"
is "${BOX}/root/etc/casaos/gateway.ini" "port=80" "after a failed update"
is "${BOX}/root/var/lib/casaos/db/user.db" "old users" "after a failed update"
is "${BOX}/root/var/lib/casaos/casaOS.db" "old core db" "after a failed update"
is "${BOX}/root/var/lib/casaos/fork-release" "v0.5.1" "after a failed update"
is "${BOX}/root/var/lib/casaos/kept" "an app's own data" "after a failed update"
[[ ! -e "${BOX}/root/etc/casaos/new.conf" ]] || fail "a setting the new release added is still there"
[[ ! -e "${BOX}/root/var/lib/casaos/db/user.db-wal" ]] || fail "a journal the new service left beside an old database is still there"
[[ ! -e "${BOX}/root/var/lib/casaos/casaOS.db-wal" ]] || fail "a journal the new core left beside its old database is still there"
[[ ! -e "${BOX}/root/var/lib/casaos/update/undo" ]] || fail "the copy is still there after it was put back"
grep -q "CasaOS upgrade failed" "${BOX}/out" || fail "the dashboard's line is missing: $(cat "${BOX}/out")"
pass "a failed update puts the files, the settings and the databases back"

# every service is stopped before anything is put back, and only then do the
# ones that were running start again
last_stop="$(grep -n "^systemctl stop" "${BOX}/calls" | tail -n 1 | cut -d: -f1)"
first_start="$(grep -n "^systemctl start" "${BOX}/calls" | head -n 1 | cut -d: -f1)"
[[ "$(grep -c "^systemctl stop" "${BOX}/calls")" == 2 ]] || fail "not every service was stopped: $(cat "${BOX}/calls")"
[[ "$(grep -c "^systemctl start" "${BOX}/calls")" == 2 ]] || fail "not every stopped service was started: $(cat "${BOX}/calls")"
((last_stop < first_start)) || fail "a service started before the last one stopped: $(cat "${BOX}/calls")"
grep -q "daemon-reload" "${BOX}/calls" || fail "systemd was not told the unit files changed back"
pass "the services stop, then restart on what was put back"

###############################################################################
# An update that fails before anything was saved                              #
###############################################################################

BOX="${WORK}/early"
new_box "${BOX}"
{
    prelude "${BOX}"
    echo "trap 'onExit \$?' EXIT"
    echo "exit 1"
} >"${BOX}/run.sh"
bash "${BOX}/run.sh" >"${BOX}/out" 2>&1 && fail "a failed update ended with status 0"
is "${BOX}/root/usr/bin/casaos" "old core" "after an early failure"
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
pass "a copy that cannot be made is reported"

# ... and the installer stops on it before it replaces anything
body="$(take DownloadAndInstallCasaOS)"
line_of() { grep -n -m1 -- "$1" <<<"${body}" | cut -d: -f1; }
stop_line="$(line_of 'systemctl stop "\${SERVICE}"')"
save_line="$(line_of 'Save_For_Undo .* || Show 1 ')"
migrate_line="$(line_of 'bash "\${MIGRATION_SCRIPT}"')"
copy_line="$(line_of 'cp -rf "\${SYSROOT_DIR}"/\* /')"
[[ -n "${stop_line}" && -n "${save_line}" && -n "${migrate_line}" && -n "${copy_line}" ]] ||
    fail "the installer does not stop, save, migrate and copy (${stop_line:-?} ${save_line:-?} ${migrate_line:-?} ${copy_line:-?})"
((stop_line < save_line && save_line < migrate_line && migrate_line < copy_line)) ||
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
pass "a first install has nothing to save"

###############################################################################
# An update that succeeds                                                     #
###############################################################################

grep -q '^INSTALL_COMPLETED=1$' "${INSTALL_SH}" || fail "install.sh no longer marks the install as complete"
sed -n '/^INSTALL_COMPLETED=1$/,/^Install_Modules$/p' "${INSTALL_SH}" | grep -q 'rm -rf "${CASA_UNDO_DIR}"' ||
    fail "an update that succeeded keeps its copy"
pass "an update that succeeds drops the copy"

echo "all good"
