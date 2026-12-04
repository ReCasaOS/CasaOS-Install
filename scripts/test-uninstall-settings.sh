#!/bin/bash
#
# Checks what casaos-uninstall does with the changes the installer made to the machine on
# Rocky Linux and AlmaLinux (firewalld ports, SELinux booleans), without touching a
# firewall or a policy: Undo_Machine_Settings is copied out of casaos-uninstall as it
# stands and run, as a process of its own under bash -e, against recording stand-ins for
# firewall-cmd, setsebool, dnf, rpm and systemctl and a state folder made here.
#
#   bash scripts/test-uninstall-settings.sh
#
# UNINSTALL_SH_UNDER_TEST=<path> checks another copy of casaos-uninstall (a mutant, to
# see that each check below can say no). The release workflow runs this before anything
# is built.

set -eu

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "${WORK}"' EXIT

fail() {
    echo "FAIL: $*" >&2
    exit 1
}

pass() { echo "ok: $*"; }

# the script as the shell reads it: a Windows checkout has CRLF line endings
UNINSTALL_SH="${WORK}/casaos-uninstall"
tr -d '\r' <"${UNINSTALL_SH_UNDER_TEST:-${ROOT}/casaos-uninstall}" >"${UNINSTALL_SH}"
bash -n "${UNINSTALL_SH}" || fail "casaos-uninstall does not parse"

FUNCTION="${WORK}/undo.sh"
sed -n '/^Undo_Machine_Settings() {$/,/^}$/p' "${UNINSTALL_SH}" >"${FUNCTION}"
[ -s "${FUNCTION}" ] || fail "casaos-uninstall has no Undo_Machine_Settings"

STATE="${WORK}/state"
BIN="${WORK}/bin"
CALLS="${WORK}/calls"
SCRIPT="${WORK}/run.sh"
mkdir -p "${BIN}"

make_stub() { # <name>: records "name args"; FW_STATE, FW_FAIL (both sides), FW_RUNFAIL (running side) and SE_FAIL steer the answers
    cat >"${BIN}/$1" <<'STUB'
#!/bin/sh
name="${0##*/}"
echo "${name} $*" >>"${CALLS}"
case "${name}" in
firewall-cmd)
    if [ "$1" = --state ]; then
        [ "${FW_STATE:-running}" = running ] && echo running || echo "not running"
        [ "${FW_STATE:-running}" = running ]
        exit
    fi
    if [ "$1" != --permanent ]; then
        case "$*" in *"${FW_RUNFAIL:-@@none@@}"*) exit 1 ;; esac
    fi
    case "$*" in *"${FW_FAIL:-@@none@@}"*) exit 1 ;; esac
    ;;
setsebool)
    case "$*" in *" ${SE_FAIL:-@@none@@} "*) exit 1 ;; esac
    ;;
esac
exit 0
STUB
    chmod +x "${BIN}/$1"
}

setup() { # a fresh state folder, every stand-in in place, nothing recorded
    rm -rf "${STATE}" "${BIN}"
    mkdir -p "${STATE}" "${BIN}"
    for c in firewall-cmd setsebool dnf rpm systemctl; do make_stub "${c}"; done
    : >"${CALLS}"
    unset FW_STATE FW_FAIL FW_RUNFAIL SE_FAIL
}

# the function as a process of its own under errexit: a command that fails must not end it
run() {
    {
        echo 'set -e'
        echo 'Show() { echo "[$1] $2"; }'
        printf 'sudo_cmd=""\nCASA_USER_FILES=%q\nPATH=%q\nexport CALLS=%q\n' "${STATE}" "${BIN}:${PATH}" "${CALLS}"
        cat "${FUNCTION}"
        echo 'Undo_Machine_Settings'
        echo 'echo reached-the-end'
    } >"${SCRIPT}"
    set +e
    { bash -e "${SCRIPT}" >"${WORK}/out" 2>&1; } 2>/dev/null
    status=$?
    set -e
    out="$(<"${WORK}/out")"
    ! grep -q -- '--reload' "${CALLS}" || fail "the firewall was reloaded: $(calls)"
}

calls() { tr '\n' '|' <"${CALLS}"; }

# is_ok: the run ended its way to the end with status 0, and the state files are gone
finished() { [ "${status}" -eq 0 ] && [[ "${out}" == *reached-the-end ]] || fail "$1: the run did not reach its end (status ${status}): ${out}"; }
files_gone() { [ ! -e "${STATE}/machine-settings" ] && [ ! -e "${STATE}/machine-settings.partial" ] || fail "$1: a state file is still there"; }
never_touched() { # nothing but firewall-cmd and setsebool was run
    ! grep -Eq '^(dnf|rpm|systemctl) ' "${CALLS}" || fail "$1: something else was run: $(calls)"
    ! grep -Eq 'setenforce|--remove-service=(smb|ssh)|stop|disable|erase|remove [a-z]' "${CALLS}" || fail "$1: a thing was undone that is not the installer's: $(calls)"
}

INSTALLED='firewall-port=public 80/tcp
firewall-port=public 443/tcp
firewall-service=public samba
firewall-port=internal 80/tcp
firewall-port=internal 443/tcp
firewall-service=internal samba
sebool=samba_export_all_rw
sebool=samba_share_fusefs'
P='firewall-cmd --permanent --zone'
R='firewall-cmd --zone'

# ---- the file the installer wrote: everything is undone, once, in order ------------

setup
printf '%s\n' "${INSTALLED}" >"${STATE}/machine-settings"
run
finished "full file"
[ "$(calls)" = "firewall-cmd --state|${P}=public --remove-port=80/tcp|${R}=public --remove-port=80/tcp|${P}=public --remove-port=443/tcp|${R}=public --remove-port=443/tcp|${P}=public --remove-service=samba|${R}=public --remove-service=samba|${P}=internal --remove-port=80/tcp|${R}=internal --remove-port=80/tcp|${P}=internal --remove-port=443/tcp|${R}=internal --remove-port=443/tcp|${P}=internal --remove-service=samba|${R}=internal --remove-service=samba|setsebool -P samba_export_all_rw off|setsebool -P samba_share_fusefs off|" ] ||
    fail "full file: calls: $(calls)"
[ "${out}" = "[2] The firewall and SELinux are back as the installer found them.
reached-the-end" ] || fail "full file: said: ${out}"
files_gone "full file"
never_touched "full file"
pass "every recorded port, service and boolean is undone, on the permanent then the running firewall, no reload, one sentence, the file is gone"

# ---- no file, an empty file: nothing is called, nothing is said ---------------------

setup
run
finished "no file"
[ ! -s "${CALLS}" ] && [ "${out}" = reached-the-end ] || fail "no file: calls $(calls), said: ${out}"
: >"${STATE}/machine-settings"
run
finished "empty file"
[ ! -s "${CALLS}" ] && [ "${out}" = reached-the-end ] || fail "empty file: calls $(calls), said: ${out}"
files_gone "empty file"
pass "no file and an empty file: no call, nothing said"

# ---- an installation that never ended: the .partial file is read ---------------------

setup
printf 'firewall-port=public 80/tcp\nsebool=samba_export_all_rw\n' >"${STATE}/machine-settings.partial"
run
finished "partial alone"
[ "$(calls)" = "firewall-cmd --state|${P}=public --remove-port=80/tcp|${R}=public --remove-port=80/tcp|setsebool -P samba_export_all_rw off|" ] || fail "partial alone: calls: $(calls)"
files_gone "partial alone"
pass "the lines of a .partial file alone are undone"

# a line that is in both files is undone once; the other lines of each are all done
setup
printf 'firewall-port=public 80/tcp\nsebool=samba_export_all_rw\n' >"${STATE}/machine-settings"
printf 'firewall-port=public 80/tcp\nfirewall-port=public 443/tcp\nsebool=samba_export_all_rw\n' >"${STATE}/machine-settings.partial"
run
finished "both files"
[ "$(calls)" = "firewall-cmd --state|${P}=public --remove-port=80/tcp|${R}=public --remove-port=80/tcp|setsebool -P samba_export_all_rw off|${P}=public --remove-port=443/tcp|${R}=public --remove-port=443/tcp|" ] || fail "both files: calls: $(calls)"
files_gone "both files"
pass "a line present in both files is undone once"

# ---- only what was undone is claimed ------------------------------------------------

setup
printf 'firewall-port=public 80/tcp\n' >"${STATE}/machine-settings"
run
finished "ports only"
[ "${out}" = "[2] The firewall is back as the installer found it.
reached-the-end" ] || fail "ports only: said: ${out}"
setup
printf 'sebool=samba_share_fusefs\n' >"${STATE}/machine-settings"
run
finished "booleans only"
[ "$(calls)" = "setsebool -P samba_share_fusefs off|" ] || fail "booleans only: calls: $(calls)"
[ "${out}" = "[2] SELinux is back as the installer found it.
reached-the-end" ] || fail "booleans only: said: ${out}"
pass "the sentence claims only the firewall, only SELinux, or both"

# ---- what is not the installer's, or not well formed, goes to no command -------------

setup
cat >"${STATE}/machine-settings" <<'EOF'
sebool=httpd_can_network_connect
sebool=samba_export_all_rw; touch /tmp/x
firewall-port=pub lic 80/tcp
firewall-port=pub$(id) 80/tcp
firewall-port=public 80;reboot/tcp
firewall-port=public 80/udp
firewall-port=public
firewall-service=public smb
firewall-service=public samba
something-else=whatever
# a comment

EOF
run
finished "bad lines"
[ "$(calls)" = "firewall-cmd --state|${P}=public --remove-service=samba|${R}=public --remove-service=samba|" ] || fail "bad lines: calls: $(calls)"
for needle in httpd_can_network_connect 'pub lic' 'reboot' 'touch' '80/udp' 'smb'; do
    ! grep -Fq -- "${needle}" "${CALLS}" || fail "bad lines: '${needle}' reached a command: $(calls)"
done
[ "$(printf '%s\n' "${out}" | grep -c '^\[3\] ')" -eq 8 ] || fail "bad lines: not one notice for each of the 8 refused lines: ${out}"
[[ "${out}" != *something-else* && "${out}" != *comment* ]] || fail "bad lines: a line of another form was said: ${out}"
files_gone "bad lines"
pass "an unknown boolean, a malformed zone or port go to no command and are said; a line of another form is ignored silently"

# ---- firewalld not running, or not there ---------------------------------------------

setup
printf '%s\n' "${INSTALLED}" >"${STATE}/machine-settings"
FW_STATE=off
export FW_STATE
run
finished "firewalld not running"
[ "$(calls)" = "firewall-cmd --state|setsebool -P samba_export_all_rw off|setsebool -P samba_share_fusefs off|" ] || fail "firewalld not running: calls: $(calls)"
[ "$(printf '%s\n' "${out}" | grep -c '^\[3\] ')" -eq 1 ] || fail "firewalld not running: not one notice: ${out}"
[[ "${out}" == *"To close it, run: sudo ${P}=public --remove-port=80/tcp; sudo ${P}=public --remove-port=443/tcp; sudo ${P}=public --remove-service=samba; sudo ${P}=internal --remove-port=80/tcp; sudo ${P}=internal --remove-port=443/tcp; sudo ${P}=internal --remove-service=samba"$'\n'* ]] ||
    fail "firewalld not running: the notice does not list exactly the permanent removals: ${out}"
[[ "${out}" != *reload* ]] || fail "firewalld not running: the notice speaks of a reload: ${out}"
[[ "${out}" == *"[2] SELinux is back as the installer found it."* ]] || fail "firewalld not running: SELinux is not said back: ${out}"
files_gone "firewalld not running"
unset FW_STATE
pass "firewalld not running: no removal, one notice with the commands, the booleans still turned off"

setup
rm -f "${BIN}/firewall-cmd"
printf 'firewall-port=public 80/tcp\n' >"${STATE}/machine-settings"
run
finished "no firewall-cmd"
[ ! -s "${CALLS}" ] && [ "$(printf '%s\n' "${out}" | grep -c '^\[3\] ')" -eq 1 ] && [[ "${out}" == *"--remove-port=80/tcp"* ]] || fail "no firewall-cmd: calls $(calls), said: ${out}"
files_gone "no firewall-cmd"
pass "no firewall-cmd: nothing is called, one notice"

setup
rm -f "${BIN}/setsebool"
printf 'sebool=samba_export_all_rw\nsebool=samba_share_fusefs\n' >"${STATE}/machine-settings"
run
finished "no setsebool"
[ ! -s "${CALLS}" ] && [[ "${out}" == *"[3] "*"setsebool -P samba_export_all_rw off"* ]] && [[ "${out}" != *"[2] "* ]] || fail "no setsebool: calls $(calls), said: ${out}"
files_gone "no setsebool"
pass "no setsebool: one notice with the command, nothing claimed"

# ---- a command that fails: said, and the rest is done, status 0 ---------------------

setup
printf '%s\n' "${INSTALLED}" >"${STATE}/machine-settings"
FW_FAIL='--zone=public --remove-port=80/tcp'
SE_FAIL=samba_export_all_rw
export FW_FAIL SE_FAIL
run
finished "failing commands"
[ "$(grep -c -- '--remove-' "${CALLS}")" -eq 12 ] && [ "$(grep -c '^setsebool' "${CALLS}")" -eq 2 ] || fail "failing commands: the others were not done: $(calls)"
[[ "${out}" == *"[3] Could not close 80/tcp in the firewall zone public. Run: sudo ${P}=public --remove-port=80/tcp"* && "${out}" == *"[3] Could not close 80/tcp in the running firewall, zone public, until firewalld next starts. Run: sudo ${R}=public --remove-port=80/tcp"* && "${out}" == *"[3] "*"setsebool -P samba_export_all_rw off"* ]] || fail "failing commands: not said: ${out}"
[[ "${out}" != *"[2] The firewall"* && "${out}" == *"[2] SELinux is back as the installer found it."* ]] || fail "failing commands: the firewall is claimed back, or SELinux is not: ${out}"
files_gone "failing commands"
unset FW_FAIL SE_FAIL

setup
printf 'firewall-port=public 80/tcp\n' >"${STATE}/machine-settings"
FW_FAIL='--remove-port'
export FW_FAIL
run
finished "every removal failing"
[[ "${out}" != *"[2] "* ]] || fail "every removal failing: something is claimed: ${out}"
unset FW_FAIL

setup
printf 'firewall-port=public 80/tcp\n' >"${STATE}/machine-settings"
FW_RUNFAIL='--remove-port=80/tcp'
export FW_RUNFAIL
run
finished "running removal failing"
[ "$(calls)" = "firewall-cmd --state|${P}=public --remove-port=80/tcp|${R}=public --remove-port=80/tcp|" ] || fail "running removal failing: calls: $(calls)"
[ "${out}" = "[3] Could not close 80/tcp in the running firewall, zone public, until firewalld next starts. Run: sudo ${R}=public --remove-port=80/tcp
reached-the-end" ] || fail "running removal failing: said: ${out}"
# with a boolean undone too: SELinux is claimed, the firewall is not
setup
printf 'firewall-port=public 80/tcp\nsebool=samba_share_fusefs\n' >"${STATE}/machine-settings"
FW_RUNFAIL='--remove-port=80/tcp'
export FW_RUNFAIL
run
finished "running removal failing, boolean undone"
[ "${out}" = "[3] Could not close 80/tcp in the running firewall, zone public, until firewalld next starts. Run: sudo ${R}=public --remove-port=80/tcp
[2] SELinux is back as the installer found it.
reached-the-end" ] || fail "running removal failing, boolean undone: said: ${out}"
files_gone "running removal failing"
unset FW_RUNFAIL
pass "a failing removal (permanent or running) or boolean is said with the command to run by hand; the rest is done; the status is 0"

# ---- the wiring in casaos-uninstall ---------------------------------------------------

[ "$(grep -c '^    Undo_Machine_Settings$' "${UNINSTALL_SH}")" -eq 1 ] || fail "Undo_Machine_Settings is not called exactly once, in Uninstall_Casaos"
n_undo="$(grep -n '^    Undo_Machine_Settings$' "${UNINSTALL_SH}" | cut -d: -f1)"
n_rm="$(grep -n '\${sudo_cmd} rm -rf \${CASA_USER_FILES}/\[0-9\]\*' "${UNINSTALL_SH}" | cut -d: -f1)"
n_fn="$(grep -n '^Uninstall_Casaos() {$' "${UNINSTALL_SH}" | cut -d: -f1)"
[ -n "${n_rm}" ] && [ "${n_fn}" -lt "${n_undo}" ] && [ "${n_undo}" -lt "${n_rm}" ] || fail "Undo_Machine_Settings does not run inside Uninstall_Casaos before the files under /var/lib/casaos are removed"
pass "the state is read before /var/lib/casaos is emptied"

echo "all settings checks passed"
