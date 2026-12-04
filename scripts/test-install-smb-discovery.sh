#!/usr/bin/env bash
#
# Checks which optional SMB discovery packages install.sh installs, without
# installing anything: its two functions are copied out of install.sh as it
# stands and run under `set -e`, in a box where apt-get is a recorder that
# "installs" a package by putting a stand-in for its command on the PATH.
# Windows discovery wants wsdd, and wsdd2 only where wsdd cannot be installed
# (Debian 13 has no wsdd; Debian 14 has wsdd and no wsdd2).
#
#   bash scripts/test-install-smb-discovery.sh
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

# install.sh as bash reads it: a Windows checkout has CRLF line endings.
INSTALL_SH="${WORK}/install.sh"
tr -d '\r' <"${ROOT}/install.sh" >"${INSTALL_SH}"
bash -n "${INSTALL_SH}" || fail "install.sh does not parse"

FUNCS="${WORK}/funcs.sh"
for f in Install_Optional_SMB_Discovery_Package Install_SMB_Discovery_Depends; do
    sed -n "/^${f}() {\$/,/^}\$/p" "${INSTALL_SH}" >>"${FUNCS}"
    grep -q "^${f}() {\$" "${FUNCS}" || fail "install.sh defines no ${f}()"
done

# The install's call, with its Show (1 ends the install) and set -e.
cat >"${WORK}/case.sh" <<EOF
set -e
sudo_cmd=""
Show() { echo "[\$1] \$2"; if ((\$1 == 1)); then exit 1; fi; }
GreyStart() { :; }
ColorReset() { :; }
. "${FUNCS}"
Install_SMB_Discovery_Depends
echo reached-end
EOF

# apt-get installs the packages named in INSTALLABLE and refuses the others as
# apt does on Debian 13 for wsdd.
cat >"${WORK}/apt-get" <<'EOF'
#!/bin/bash
echo "$*" >>"${APT_LOG}"
for arg in "$@"; do
    case "${arg}" in -* | install) continue ;; esac
    pkg="${arg}"
    break
done
case " ${INSTALLABLE} " in
*" ${pkg} "*) ;;
*)
    echo "E: Package '${pkg}' has no installation candidate" >&2
    exit 100
    ;;
esac
command_name="${pkg}"
[[ "${pkg}" == avahi* ]] && command_name=avahi-daemon
printf '#!/bin/sh\n' >"${STUB_DIR}/${command_name}"
chmod +x "${STUB_DIR}/${command_name}"
EOF
chmod +x "${WORK}/apt-get"

APT_LOG="${WORK}/apt.log"
STUB_DIR="${WORK}/bin"
out=""

# run_case <installable packages> <commands already there>
run_case() {
    rm -rf "${STUB_DIR}" "${APT_LOG}"
    mkdir -p "${STUB_DIR}"
    : >"${APT_LOG}"
    cp "${WORK}/apt-get" "${STUB_DIR}/apt-get"
    local c
    for c in $2; do
        printf '#!/bin/sh\n' >"${STUB_DIR}/${c}"
        chmod +x "${STUB_DIR}/${c}"
    done
    # no /usr/sbin: a wsdd of the machine running the test must not count
    out="$(PATH="${STUB_DIR}:/usr/bin:/bin" INSTALLABLE="$1" APT_LOG="${APT_LOG}" STUB_DIR="${STUB_DIR}" bash "${WORK}/case.sh" 2>&1)" ||
        fail "installable '$1', present '$2': the install stopped: ${out}"
    grep -qx 'reached-end' <<<"${out}" || fail "installable '$1', present '$2': the install did not go on: ${out}"
}
apt_installed() { grep -c " install $1 " "${APT_LOG}" || true; }
notices() { grep -c '^\[3\]' <<<"${out}" || true; }

# wsdd can be installed: wsdd, and never wsdd2 beside it
run_case "avahi-daemon wsdd wsdd2" ""
[[ "$(apt_installed wsdd)" -eq 1 ]] || fail "wsdd installable: wsdd was not asked for once ($(tr '\n' '|' <"${APT_LOG}"))"
[[ "$(apt_installed wsdd2)" -eq 0 ]] || fail "wsdd installable: wsdd2 was asked for too"
[[ "$(notices)" -eq 0 ]] || fail "wsdd installable: a notice: ${out}"

# Debian 13: wsdd refused, then wsdd2, and nothing to warn about
run_case "avahi-daemon wsdd2" ""
[[ "$(apt_installed wsdd)" -eq 1 && "$(apt_installed wsdd2)" -eq 1 ]] || fail "no wsdd: not wsdd then wsdd2 ($(tr '\n' '|' <"${APT_LOG}"))"
[[ "$(grep -n ' install wsdd ' "${APT_LOG}" | cut -d: -f1)" -lt "$(grep -n ' install wsdd2 ' "${APT_LOG}" | cut -d: -f1)" ]] || fail "no wsdd: wsdd2 was asked for first"
[[ "$(notices)" -eq 0 ]] || fail "no wsdd: a notice although wsdd2 came: ${out}"
grep -qx '\[0\] Optional SMB discovery dependency wsdd2 installed.' <<<"${out}" || fail "no wsdd: wsdd2's install is not said: ${out}"

# neither: one notice, and the install goes on
run_case "avahi-daemon" ""
[[ "$(notices)" -eq 1 ]] || fail "neither: not exactly one notice: ${out}"
grep -q 'wsdd (or wsdd2) is unavailable; continuing without Windows discovery' <<<"${out}" || fail "neither: the notice does not say so: ${out}"

# a box already on wsdd2 (every night's update on Debian 13): apt is not asked for wsdd again
run_case "avahi-daemon wsdd wsdd2" "avahi-daemon wsdd2"
[[ ! -s "${APT_LOG}" ]] || fail "wsdd2 already there: apt was asked ($(tr '\n' '|' <"${APT_LOG}"))"
[[ "$(notices)" -eq 0 ]] || fail "wsdd2 already there: a notice: ${out}"

# a box already on wsdd
run_case "avahi-daemon wsdd wsdd2" "avahi-daemon wsdd"
[[ ! -s "${APT_LOG}" ]] || fail "wsdd already there: apt was asked ($(tr '\n' '|' <"${APT_LOG}"))"

# Avahi refused: said, and Windows discovery is still installed
run_case "wsdd" ""
[[ "$(notices)" -eq 1 ]] || fail "no avahi: not exactly one notice: ${out}"
grep -q 'avahi-daemon is unavailable; continuing without avahi-daemon' <<<"${out}" || fail "no avahi: the notice does not name it: ${out}"
[[ "$(apt_installed wsdd)" -eq 1 ]] || fail "no avahi: wsdd was not installed"

# the install calls it once its required dependencies are checked
call=$(grep -n '^Install_SMB_Discovery_Depends$' "${INSTALL_SH}" | cut -d: -f1)
check=$(grep -n '^Check_Dependency_Installation$' "${INSTALL_SH}" | cut -d: -f1)
[[ -n "${call}" && -n "${check}" && "${call}" -gt "${check}" ]] || fail "Install_SMB_Discovery_Depends is not called after Check_Dependency_Installation"

# acl (setfacl) for shares is optional too: without it a shared folder goes to its account, so neither an
# install nor an update may stop for it
acl=$(grep -n '^Install_Optional_SMB_Discovery_Package acl setfacl share ||$' "${INSTALL_SH}" | cut -d: -f1)
[[ -n "${acl}" && "${acl}" -gt "${check}" ]] || fail "install.sh does not install acl as an optional dependency after the required ones"
! grep -Eq "^readonly CASA_DEPANDS_(PACKAGE|COMMAND)=.*'(acl|setfacl)'" "${INSTALL_SH}" || fail "acl is a required dependency"
# a command no machine has (a build machine may have setfacl): the package that cannot be installed lets the install go on
run_case "avahi-daemon wsdd" ""
out="$(PATH="${STUB_DIR}:/usr/bin:/bin" APT_LOG="${APT_LOG}" STUB_DIR="${STUB_DIR}" INSTALLABLE="" bash -c 'set -e; sudo_cmd=""; Show() { echo "[$1] $2"; }; GreyStart() { :; }; ColorReset() { :; }; . "'"${FUNCS}"'"; Install_Optional_SMB_Discovery_Package acl no-such-setfacl share || echo unavailable' 2>&1)"
grep -q '^\[2\] Install optional share dependency: ' <<<"${out}" && grep -qx unavailable <<<"${out}" || fail "acl not installable: ${out}"

echo "ok: the installer installs wsdd, or wsdd2 where wsdd cannot be installed"
