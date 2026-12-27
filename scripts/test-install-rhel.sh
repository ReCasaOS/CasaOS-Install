#!/usr/bin/env bash
# shellcheck disable=SC2016 # install.sh's text is grepped literally
#
# Checks what install.sh does with packages on Rocky Linux and AlmaLinux (and
# Fedora, for what is shared), without installing anything: the functions are
# copied out of install.sh as it stands and run for a few systems with the
# package manager, rpm, wget and uname replaced by recorders on a PATH this
# test owns.
#
#   bash scripts/test-install-rhel.sh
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

for f in Is_RHEL_Family Is_Rocky_Or_Alma Update_Package_Resource Apt_Logged Wait_For_Package_Manager Install_Depends Check_Dependency_Installation Verify_Fork_Package Enable_EPEL Install_Mergerfs_Rpm; do
    eval "$(sed -n "/^${f}() {\$/,/^}\$/p" "${INSTALL_SH}")"
    declare -F "${f}" >/dev/null || fail "install.sh defines no ${f}()"
done
# the real lists, without their readonly
eval "$(grep '^readonly CASA_DEPANDS_' "${INSTALL_SH}" | sed 's/^readonly //')"
# the main sequence, from the refresh to the installation of the dependencies
MAIN="$(sed -n '/^Update_Package_Resource$/,/^Install_Depends$/p' "${INSTALL_SH}")"
[[ -n "${MAIN}" ]] || fail "install.sh's main sequence has no Update_Package_Resource then Install_Depends"

# What those functions take from install.sh.
sudo_cmd=""
WGET_PROGRESS=''
eval "$(grep -E '^readonly (WGET|CURL)_OPTS=' "${INSTALL_SH}")"
APT_UPDATE_TIMEOUT=1
CASA_DOWNLOAD_DOMAIN="https://github.com/"
MERGERFS_TAG="2.42.0"
MERGERFS_SHA256_EL9_X86_64="" MERGERFS_SHA256_EL9_AARCH64="" MERGERFS_SHA256_EL10_X86_64="" MERGERFS_SHA256_EL10_AARCH64=""
GreyStart() { :; }
ColorReset() { :; }
Show() {
    echo "[$1] $2"
    if (($1 == 1)); then exit 1; fi
}

# Every command the functions call outside bash is a script on BIN that records
# its line in CALLS and then runs STUBS/<name>.hook if there is one (it prints
# what the command prints and exits with what it answers).
BIN="${WORK}/bin"
STUBS="${WORK}/stubs"
CALLS="${WORK}/calls.log"
mkdir -p "${BIN}" "${STUBS}"
for tool in sort tail mktemp sha256sum rm; do ln -s "$(command -v "${tool}")" "${BIN}/${tool}"; done
cat >"${BIN}/stub" <<'EOF'
#!/bin/bash
echo "${0##*/} $*" >>"${CALLS}"
if [[ -f "${STUBS}/${0##*/}.hook" ]]; then source "${STUBS}/${0##*/}.hook"; fi
exit 0
EOF
chmod +x "${BIN}/stub"
for tool in dnf rpm wget uname which pgrep; do ln -s stub "${BIN}/${tool}"; done
export CALLS STUBS

hook() { printf '%s\n' "$2" >"${STUBS}/$1.hook"; }
fresh() {
    rm -f "${CALLS}" "${STUBS}"/*.hook
    : >"${CALLS}"
    hook uname 'echo x86_64'
    hook pgrep 'exit 1' # no other package manager runs
    PRESENT=""
}
calls() { tr '\n' '|' <"${CALLS}"; }

# run <id> <version_id> <command...>: the output in $out and the status in
# $status, with the PATH of the stubs, under set -e as the install runs.
run() {
    local id="$1" version="$2"
    shift 2
    status=0
    out="$(
        exec 2>&1
        set -e
        PATH="${BIN}"
        export PRESENT
        ID="${id}"
        VERSION_ID="${version}"
        case "${id}" in rocky | almalinux) ID_LIKE="rhel centos fedora" ;; *) ID_LIKE="" ;; esac
        "$@"
    )" || status=$?
}

# --- dnf install always says yes ---------------------------------------------
fresh
run rocky 9.5 Install_Depends
[[ "${status}" -eq 0 ]] || fail "Install_Depends on rocky 9: status ${status}: ${out}"
grep -q '^dnf install ' "${CALLS}" || fail "Install_Depends on rocky 9 installed nothing"
while read -r line; do
    [[ "${line}" == "dnf install -y "* ]] || fail "a dnf install without -y: ${line}"
done < <(grep '^dnf install' "${CALLS}")
# the advice "(sudo dnf install epel-release)" in a message is not a command
[[ ! -f "${INSTALL_SH}" ]] || ! sed 's/(sudo dnf install epel-release)//' "${INSTALL_SH}" | grep -nE 'dnf install [^-]' || fail "install.sh still has a dnf install without -y"

# --- a dependency dnf cannot install: said, status 1 ----------------------------
fresh
hook dnf 'exit 1'
run rocky 9.5 Install_Depends
[[ "${status}" -eq 1 ]] || fail "dnf fails: status ${status}: ${out}"
grep -qxF "[1] dnf could not install wget: its message is above. On Rocky Linux and AlmaLinux, ntfs-3g comes from EPEL (sudo dnf install epel-release)." <<<"${out}" || fail "dnf fails: not said: ${out}"
[[ "$(grep -c '^dnf install' "${CALLS}")" -eq 1 ]] || fail "dnf fails: it went on: $(calls)"

# --- dnf check-update: 100 means updates exist --------------------------------
fresh
hook dnf '[[ "$1" == check-update ]] && exit 100'
run rocky 9.5 Update_Package_Resource
[[ "${status}" -eq 0 ]] || fail "check-update 100: status ${status}: ${out}"
[[ "${out}" == *"[0] Update package manager complete."* ]] || fail "check-update 100: ${out}"
! grep -q 'Could not refresh' <<<"${out}" || fail "check-update 100 is reported as a failure: ${out}"
hook dnf '[[ "$1" == check-update ]] && exit 1'
run rocky 9.5 Update_Package_Resource
grep -q 'Could not refresh the package lists (exit 1)' <<<"${out}" || fail "check-update 1 is not reported: ${out}"

# --- Enable_EPEL -------------------------------------------------------------
fresh
hook rpm 'exit 1'
run rocky 9.5 Enable_EPEL
[[ "${status}" -eq 0 ]] || fail "Enable_EPEL: status ${status}: ${out}"
[[ "$(calls)" == "rpm -q epel-release|dnf install -y epel-release|" ]] || fail "Enable_EPEL without epel-release: $(calls)"
grep -qF 'EPEL, the extra repository of this family, is now enabled: ntfs-3g, snapraid and wsdd come from it.' <<<"${out}" || fail "Enable_EPEL: no line about EPEL: ${out}"
fresh
run rocky 9.5 Enable_EPEL
[[ "$(calls)" == "rpm -q epel-release|" ]] || fail "Enable_EPEL with epel-release there: $(calls)"

# --- udevil: never on the family, still on Debian ------------------------------
fresh
run almalinux 10.0 Install_Depends
! grep -q 'udevil' "${CALLS}" || fail "Install_Depends on almalinux asked for udevil: $(calls)"
! grep -q '^pgrep ' "${CALLS}" || fail "Install_Depends on almalinux waited for apt: $(calls)"
[[ "$(grep -cF 'USB drives are not mounted by themselves on this system: udevil is not packaged for it.' <<<"${out}")" -eq 1 ]] || fail "the USB line is not said once: ${out}"
PRESENT="${CASA_DEPANDS_COMMAND[*]}"
PRESENT="${PRESENT/udevil/}"
hook which 'case " ${PRESENT} " in *" $1 "*) echo /bin/sh ;; esac'
run almalinux 10.0 Check_Dependency_Installation
[[ "${status}" -eq 0 ]] || fail "Check_Dependency_Installation on almalinux demands udevil: ${out}"
fresh
rm -f "${BIN}/dnf"
ln -s stub "${BIN}/apt-get"
run debian 12 Install_Depends
grep -q '^apt-get -y -qq install udevil ' "${CALLS}" || fail "Install_Depends on debian does not ask for udevil: $(calls)"
# apt waits for another package manager before the first install, once for them all
[[ "$(grep -m1 -oE '^(pgrep|apt-get)' "${CALLS}")" == pgrep ]] || fail "Install_Depends on debian does not wait before apt: $(calls)"
[[ "$(grep -c '^pgrep -x ' "${CALLS}")" -eq 1 && "$(grep -c '^apt-get ' "${CALLS}")" -gt 1 ]] ||
    fail "Install_Depends on debian does not wait exactly once: $(calls)"
! grep -q 'USB drives are not mounted' <<<"${out}" || fail "the USB line is said on debian"
PRESENT="${CASA_DEPANDS_COMMAND[*]}"
PRESENT="${PRESENT/udevil/}"
hook which 'case " ${PRESENT} " in *" $1 "*) echo /bin/sh ;; esac'
run debian 12 Check_Dependency_Installation
[[ "${status}" -eq 1 ]] || fail "Check_Dependency_Installation on debian does not demand udevil (status ${status}): ${out}"
rm -f "${BIN}/apt-get"
ln -s stub "${BIN}/dnf"

# --- Install_Mergerfs_Rpm ----------------------------------------------------
RPM9="mergerfs-2.42.0-1.el9.x86_64.rpm"
URL9="https://github.com/trapexit/mergerfs/releases/download/2.42.0/${RPM9}"
# wget writes what the real one would have downloaded
hook wget 'while [[ $# -gt 0 ]]; do if [[ "$1" == -O ]]; then printf "a package" >"$2"; fi; shift; done'
GOOD="$(printf 'a package' | sha256sum | awk '{ print $1 }')"

fresh
hook rpm 'exit 1'
hook wget 'while [[ $# -gt 0 ]]; do if [[ "$1" == -O ]]; then printf "a package" >"$2"; fi; shift; done'
MERGERFS_SHA256_EL9_X86_64="0000000000000000000000000000000000000000000000000000000000000000"
run rocky 9.5 Install_Mergerfs_Rpm
[[ "${status}" -eq 1 ]] || fail "wrong digest: status ${status}: ${out}"
grep -q 'Checksum verification failed' <<<"${out}" || fail "wrong digest: no message: ${out}"
grep -qF -- "${URL9}" "${CALLS}" || fail "the rpm was not fetched from ${URL9}: $(calls)"
! grep -q '^dnf' "${CALLS}" || fail "wrong digest and dnf was called: $(calls)"

fresh
hook rpm 'exit 1'
hook wget 'while [[ $# -gt 0 ]]; do if [[ "$1" == -O ]]; then printf "a package" >"$2"; fi; shift; done'
MERGERFS_SHA256_EL9_X86_64="${GOOD}"
run rocky 9.5 Install_Mergerfs_Rpm
[[ "${status}" -eq 0 ]] || fail "right digest: status ${status}: ${out}"
grep -qE "^dnf install -y .*/${RPM9}\$" "${CALLS}" || fail "right digest: no dnf install -y of the rpm: $(calls)"
[[ "$(grep -c '^dnf' "${CALLS}")" -eq 1 ]] || fail "right digest: more than one dnf call: $(calls)"
grep -qF -- "-O /" "${CALLS}" && grep -q '^wget ' "${CALLS}" || fail "wget alone: wget was not the one used: $(calls)"

# curl, when it is here, downloads and wget is not called (wget may be absent on a fresh system)
ln -s stub "${BIN}/curl"
fresh
hook rpm 'exit 1'
hook curl 'while [[ $# -gt 0 ]]; do if [[ "$1" == -o ]]; then printf "a package" >"$2"; fi; shift; done'
run rocky 9.5 Install_Mergerfs_Rpm
rm -f "${BIN}/curl"
[[ "${status}" -eq 0 ]] || fail "curl here: status ${status}: ${out}"
grep -qE "^curl -fsSL --connect-timeout 15 --speed-limit 1 --speed-time 60 --retry 5 --retry-delay 10 -o /[^ ]*/${RPM9} ${URL9}\$" "${CALLS}" || fail "curl here: not the curl download: $(calls)"
! grep -q '^wget' "${CALLS}" || fail "curl here: wget was called: $(calls)"
grep -qE "^dnf install -y .*/${RPM9}\$" "${CALLS}" || fail "curl here: no dnf install -y of the rpm: $(calls)"

# neither curl nor wget: said, status 1, nothing installed
fresh
hook rpm 'exit 1'
rm -f "${BIN}/wget"
run rocky 9.5 Install_Mergerfs_Rpm
ln -s stub "${BIN}/wget"
[[ "${status}" -eq 1 ]] || fail "neither curl nor wget: status ${status}: ${out}"
grep -qxF "[1] Neither curl nor wget is here to download mergerfs: install one of them and run this installer again." <<<"${out}" || fail "neither curl nor wget: ${out}"
! grep -q '^dnf' "${CALLS}" || fail "neither curl nor wget: dnf was called: $(calls)"

# the el number and the architecture come from the system
fresh
hook rpm 'exit 1'
hook uname 'echo aarch64'
hook wget 'while [[ $# -gt 0 ]]; do if [[ "$1" == -O ]]; then printf "a package" >"$2"; fi; shift; done'
MERGERFS_SHA256_EL10_AARCH64="${GOOD}"
run almalinux 10.1 Install_Mergerfs_Rpm
[[ "${status}" -eq 0 ]] || fail "el10 aarch64: status ${status}: ${out}"
grep -qF -- "mergerfs-2.42.0-1.el10.aarch64.rpm" "${CALLS}" || fail "el10 aarch64: wrong file: $(calls)"
fresh
hook rpm 'exit 1'
hook uname 'echo riscv64'
run rocky 9.5 Install_Mergerfs_Rpm
[[ "${status}" -eq 1 ]] || fail "riscv64: status ${status}"
grep -qF 'mergerfs has no package for this architecture (riscv64) on this system.' <<<"${out}" || fail "riscv64: ${out}"
! grep -qE '^(wget|dnf)' "${CALLS}" || fail "riscv64: something was fetched or installed"

# already there: the same or a newer one stays, an older one is replaced
for have in 2.42.0 2.43.0 2.41.0; do
    fresh
    hook rpm 'if [[ "$*" == *--qf* ]]; then printf "%s" "'"${have}"'"; fi'
    hook wget 'while [[ $# -gt 0 ]]; do if [[ "$1" == -O ]]; then printf "a package" >"$2"; fi; shift; done'
    run rocky 9.5 Install_Mergerfs_Rpm
    [[ "${status}" -eq 0 ]] || fail "mergerfs ${have} there: status ${status}: ${out}"
    grep -qF "rpm -q --qf %{VERSION} mergerfs" "${CALLS}" || fail "mergerfs ${have}: the version was not asked with rpm -q --qf: $(calls)"
    if [[ "${have}" == 2.41.0 ]]; then
        grep -q '^dnf install -y ' "${CALLS}" || fail "mergerfs ${have} was not replaced: $(calls)"
    else
        ! grep -qE '^(wget|dnf)' "${CALLS}" || fail "mergerfs ${have} was touched: $(calls)"
    fi
done

# --- the main sequence -------------------------------------------------------
# Rocky and AlmaLinux get EPEL and mergerfs's rpm before the dependencies; Fedora has no EPEL and changes nothing.
# As on a cloud image: curl is here, wget is not yet (it is the first dependency).
ln -s stub "${BIN}/curl"
rm -f "${BIN}/wget"
for pair in "rocky 9.5" "almalinux 10.0"; do
    fresh
    hook rpm 'exit 1'
    hook curl 'while [[ $# -gt 0 ]]; do if [[ "$1" == -o ]]; then printf "a package" >"$2"; fi; shift; done'
    set -- ${pair}
    MERGERFS_SHA256_EL9_X86_64="${GOOD}" MERGERFS_SHA256_EL10_X86_64="${GOOD}"
    run "$1" "$2" eval "${MAIN}"
    [[ "${status}" -eq 0 ]] || fail "main sequence on $1: status ${status}: ${out}"
    order="$(grep -oE '^(dnf check-update|rpm -q epel-release|dnf install -y epel-release|rpm -q --qf|curl|wget|dnf install -y /.*mergerfs.*rpm|which wget)' "${CALLS}" | tr '\n' '|')"
    [[ "${order}" == "dnf check-update|rpm -q epel-release|dnf install -y epel-release|rpm -q --qf|curl|dnf install -y /"*"|which wget|" ]] ||
        fail "main sequence on $1: not EPEL, mergerfs, dependencies in that order: ${order}"
done
# ntfs-3g already here (EPEL set at the first install, or removed since): EPEL is neither asked about nor installed
fresh
hook rpm 'exit 1'
hook curl 'while [[ $# -gt 0 ]]; do if [[ "$1" == -o ]]; then printf "a package" >"$2"; fi; shift; done'
ln -s stub "${BIN}/ntfs-3g"
run rocky 9.5 eval "${MAIN}"
rm -f "${BIN}/ntfs-3g"
[[ "${status}" -eq 0 ]] || fail "main sequence, ntfs-3g here: status ${status}: ${out}"
! grep -q 'epel-release' "${CALLS}" || fail "main sequence, ntfs-3g here: EPEL was asked about or installed: $(calls)"
grep -q '^curl ' "${CALLS}" || fail "main sequence, ntfs-3g here: mergerfs was not fetched: $(calls)"
rm -f "${BIN}/curl"
ln -s stub "${BIN}/wget"
fresh
run fedora 43 eval "${MAIN}"
[[ "${status}" -eq 0 ]] || fail "main sequence on fedora: status ${status}: ${out}"
! grep -qE 'epel-release|^wget|mergerfs-2' "${CALLS}" || fail "fedora got EPEL or the mergerfs rpm: $(calls)"

# --- Docker -------------------------------------------------------------------
for f in Docker_Blocked_By_Podman Fix_Kernel_Modules_Extra Check_Docker_Running Check_Docker_Install Check_Docker_Install_Final Install_Docker \
    Wait_For_Package_Manager Run_Logged Run_Get_Docker Docker_Failure_Cause Docker_Install_Failed; do
    eval "$(sed -n "/^${f}() {\$/,/^}\$/p" "${INSTALL_SH}")"
    declare -F "${f}" >/dev/null || fail "install.sh defines no ${f}()"
done
MINIMUM_DOCKER_VERSION=20
PREFIX="${WORK}/prefix"
for tool in mkdir grep tee; do ln -s "$(command -v "${tool}")" "${BIN}/${tool}"; done
for tool in docker systemctl sleep curl; do ln -s stub "${BIN}/${tool}"; done
no_reboot() { ! grep -qE "^(reboot|shutdown|init|systemctl reboot)" "${CALLS}"; }

# Docker is there but silent until restarted; kernel-modules-extra is for another kernel
docker_setup() {
    fresh
    hook uname 'if [[ "$1" == -r ]]; then echo 6.12.0-1.el10.x86_64; else echo x86_64; fi'
    hook rpm "$1"
    hook docker 'if [[ "$1" == version ]]; then grep -q "^systemctl restart docker" "${CALLS}" && echo 27.3.1 || exit 1; fi'
    hook systemctl '[[ "$1" == is-active ]] && echo active || true'
}
OTHER='[[ "$2" == kernel-modules-extra-6.12.0-1.el10.x86_64 ]] && exit 1; exit 0'

docker_setup "${OTHER}"
run almalinux 10.0 Check_Docker_Install_Final
[[ "${status}" -eq 0 ]] || fail "modules of another kernel: status ${status}: ${out}"
grep -qF "dnf install -y kernel-modules-extra-6.12.0-1.el10.x86_64" "${CALLS}" || fail "modules of another kernel: the running kernel's modules were not installed: $(calls)"
grep -qF "systemctl restart docker" "${CALLS}" || fail "modules of another kernel: docker was not restarted: $(calls)"
no_reboot || fail "modules of another kernel: a restart of the machine was run: $(calls)"

docker_setup "${OTHER}"
hook dnf 'exit 1'
run almalinux 10.0 Check_Docker_Install_Final
[[ "${status}" -eq 1 ]] || fail "dnf fails: status ${status}: ${out}"
grep -qF "[1] Docker cannot start: the kernel modules it needs are installed for another kernel than the one running, and those of the running kernel could not be installed. Restart the machine, then run this installer again." <<<"${out}" || fail "dnf fails: ${out}"
no_reboot || fail "dnf fails: a restart of the machine was run: $(calls)"

# the modules of the running kernel are there, or the package is not: nothing is touched
for answer in 'exit 0' '[[ "$2" == kernel-modules-extra ]] && exit 1; exit 1'; do
    docker_setup "${answer}"
    run almalinux 10.0 Check_Docker_Install_Final
    [[ "${status}" -eq 1 ]] || fail "nothing to fix: status ${status}: ${out}"
    grep -qF "[1] Docker was installed but does not answer. See 'sudo systemctl status docker', then run this installer again." <<<"${out}" || fail "nothing to fix: ${out}"
    ! grep -qE '^(dnf|systemctl restart)' "${CALLS}" || fail "nothing to fix: something was changed: $(calls)"
done

# not on the family: the message is the one of today
docker_setup "${OTHER}"
rm -f "${BIN}/dnf"
run debian 12 Check_Docker_Install_Final
ln -s stub "${BIN}/dnf"
grep -qF "[1] Docker was installed but does not answer." <<<"${out}" || fail "debian: ${out}"
! grep -q '^rpm' "${CALLS}" || fail "debian: rpm was asked: $(calls)"

# the same on a re-run that finds Docker already there and silent (the restart advice was not followed)
docker_setup "${OTHER}"
run almalinux 10.0 Check_Docker_Install
[[ "${status}" -eq 0 ]] || fail "re-run, modules of another kernel: status ${status}: ${out}"
grep -qF "dnf install -y kernel-modules-extra-6.12.0-1.el10.x86_64" "${CALLS}" || fail "re-run: the running kernel's modules were not installed: $(calls)"
grep -qF "[0] Current Docker version is 27.3.1." <<<"${out}" || fail "re-run: Docker is not said to answer: ${out}"
no_reboot || fail "re-run: a restart of the machine was run: $(calls)"
docker_setup "${OTHER}"
hook dnf 'exit 1'
run almalinux 10.0 Check_Docker_Install
[[ "${status}" -eq 1 ]] || fail "re-run, dnf fails: status ${status}: ${out}"
grep -qxF "[1] Docker cannot start: the kernel modules it needs are installed for another kernel than the one running, and those of the running kernel could not be installed. Restart the machine, then run this installer again." <<<"${out}" || fail "re-run, dnf fails: ${out}"
! grep -q 'Start it' <<<"${out}" || fail "re-run, dnf fails: the start advice was given: ${out}"
for answer in 'exit 0' '[[ "$2" == kernel-modules-extra ]] && exit 1; exit 1'; do
    docker_setup "${answer}"
    run almalinux 10.0 Check_Docker_Install
    [[ "${status}" -eq 1 ]] || fail "re-run, nothing to fix: status ${status}: ${out}"
    grep -qxF "[1] Docker is installed but does not answer. Start it (sudo systemctl start docker) and run this installer again." <<<"${out}" || fail "re-run, nothing to fix: ${out}"
    ! grep -qE '^(dnf|systemctl restart)' "${CALLS}" || fail "re-run, nothing to fix: something was changed: $(calls)"
done
docker_setup "${OTHER}"
rm -f "${BIN}/dnf"
run debian 12 Check_Docker_Install
ln -s stub "${BIN}/dnf"
[[ "${status}" -eq 1 ]] || fail "re-run on debian: status ${status}: ${out}"
grep -qxF "[1] Docker is installed but does not answer. Start it (sudo systemctl start docker) and run this installer again." <<<"${out}" || fail "re-run on debian: ${out}"
! grep -q '^rpm' "${CALLS}" || fail "re-run on debian: rpm was asked: $(calls)"

# get.docker.com fails with podman or runc installed: said, nothing removed
PODMAN='[[ "$2" == podman ]] && exit 0; exit 1'
for what in podman runc; do
    fresh
    hook rpm "[[ \"\$2\" == ${what} ]] && exit 0; exit 1"
    hook curl 'exit 1'
    run rocky 9.5 Install_Docker
    [[ "${status}" -eq 1 ]] || fail "${what}: status ${status}: ${out}"
    grep -qxF "[1] Docker could not be installed. If podman or runc is what stands in its way, remove them (sudo dnf remove podman runc), then run this installer again." <<<"${out}" || fail "${what}: ${out}"
    ! grep -q '^dnf remove' "${CALLS}" || fail "${what}: something was removed: $(calls)"
    no_reboot || fail "${what}: a restart of the machine was run"
done
fresh
hook rpm "${PODMAN}"
rm -f "${BIN}/docker"
run rocky 9.5 Check_Docker_Install_Final
ln -s stub "${BIN}/docker"
grep -qxF "[1] Docker could not be installed. If podman or runc is what stands in its way, remove them (sudo dnf remove podman runc), then run this installer again." <<<"${out}" || fail "podman, docker absent at the end: ${out}"
# no podman: the generic message
fresh
hook rpm 'exit 1'
hook curl 'exit 1'
run rocky 9.5 Install_Docker
grep -qF "[1] Docker could not be installed: the messages above say why. Fix that, then run this installer again." <<<"${out}" || fail "no podman: ${out}"

# /etc/apt is made on Debian, not on the family
for pair in "rocky 9.5 absent" "debian 12 present"; do
    set -- ${pair}
    fresh
    hook curl 'exit 1'
    rm -rf "${PREFIX}"
    run "$1" "$2" Install_Docker
    if [[ "$3" == absent ]]; then
        [[ ! -e "${PREFIX}/etc/apt" ]] || fail "$1: ${PREFIX}/etc/apt was created"
    else
        [[ -d "${PREFIX}/etc/apt/sources.list.d" ]] || fail "$1: ${PREFIX}/etc/apt/sources.list.d was not created"
    fi
done

# --- Apply_Machine_Settings: firewall, SELinux, Samba, once ---------------------
for f in Open_Firewall_For_Dashboard_And_Samba Let_Samba_Share_Data_Under_SELinux Start_Samba_If_Installed Apply_Machine_Settings; do
    eval "$(sed -n "/^${f}() {\$/,/^}\$/p" "${INSTALL_SH}")"
    declare -F "${f}" >/dev/null || fail "install.sh defines no ${f}()"
done
eval "$(sed -n "/^Record_Machine_Setting() {$/,/^}$/p" "${INSTALL_SH}")"
! grep -n "printf '%s\$" "${INSTALL_SH}" || fail "install.sh has a printf whose newline is a line break inside the quotes, not \\n"
CASA_STATE_DIR="${WORK}/state"
STATE_FILE="${CASA_STATE_DIR}/machine-settings"
Get_Gateway_Port() { echo "${GW_PORT:-80}"; }
for tool in install tee mv; do ln -sf "$(command -v "${tool}")" "${BIN}/${tool}"; done
ln -sf "$(command -v mkdir)" "${BIN}/mkdir"
for tool in firewall-cmd getenforce getsebool setsebool ip; do ln -sf stub "${BIN}/${tool}"; done

# What the machine answers: firewalld running (default zone public, the card of the default
# route in internal), SELinux off, no smb.service; each case changes what it needs.
msetup() {
    fresh
    unset FW_STATE FW_DEFAULT FW_IFZONE FW_IFFAIL FW_OPEN FW_FAIL FW_RUNFAIL FW_KILL IP_ROUTE SE_MODE SE_ON SE_FAIL SE_GETFAIL SMB_ABSENT SMB_FAIL GW_PORT
    export FW_STATE FW_DEFAULT FW_IFZONE FW_IFFAIL FW_OPEN FW_FAIL FW_RUNFAIL FW_KILL IP_ROUTE SE_MODE SE_ON SE_FAIL SE_GETFAIL SMB_ABSENT SMB_FAIL GW_PORT
    SE_MODE=Disabled SMB_ABSENT=1
    rm -rf "${CASA_STATE_DIR}"
    for tool in firewall-cmd getenforce getsebool setsebool ip; do ln -sf stub "${BIN}/${tool}"; done
    hook firewall-cmd 'case "$*" in
  --state) echo "${FW_STATE-running}"; [[ "${FW_STATE-running}" == running ]] || exit 1 ;;
  --get-default-zone) echo "${FW_DEFAULT-public}" ;;
  --get-zone-of-interface=*) [[ -z "${FW_IFFAIL-}" ]] || exit 1; echo "${FW_IFZONE-internal}" ;;
  *--query-*) case "$*" in *"${FW_OPEN:-NOTHING}"*) echo yes ;; *) echo no; exit 1 ;; esac ;;
  *--add-*)
    if [[ "$1" != --permanent && "$*" == *"${FW_KILL:-NOTHING}"* ]]; then kill -9 $PPID; fi
    if [[ "$1" != --permanent && "$*" == *"${FW_RUNFAIL:-NOTHING}"* ]]; then exit 1; fi
    case "$*" in *"${FW_FAIL:-NOTHING}"*) exit 1 ;; esac ;;
esac'
    hook ip 'echo "${IP_ROUTE-default via 10.0.0.1 dev eth0 proto dhcp metric 100}"'
    hook getenforce 'echo "${SE_MODE}"'
    hook getsebool '[[ "$1" == "${SE_GETFAIL:-NOTHING}" ]] && exit 1; case " ${SE_ON-} " in *" $1 "*) echo "$1 --> on" ;; *) echo "$1 --> off" ;; esac'
    hook setsebool '[[ "$2" == "${SE_FAIL:-NOTHING}" ]] && exit 1 || true'
    hook systemctl 'if [[ "$1" == list-unit-files && -n "${SMB_ABSENT-}" ]]; then exit 1; fi; if [[ "$1" == enable && -n "${SMB_FAIL-}" ]]; then exit 1; fi'
}
adds() { grep -E '^(firewall-cmd .*--add-|setsebool|systemctl enable)' "${CALLS}" | tr '\n' '|'; }
state() { tr '\n' '|' <"${STATE_FILE}"; }
no_reload() { ! grep -q -- '--reload' "${CALLS}" || fail "$1: the firewall was reloaded: $(calls)"; }
apply() {
    run "${1:-rocky}" "${2:-9.5}" Apply_Machine_Settings
    no_reload "Apply_Machine_Settings on ${1:-rocky}"
}
P=firewall-cmd\ --permanent\ --zone
R=firewall-cmd\ --zone
# both <zone> <item...>: the permanent add, then the running one, of each item
both() {
    local z="$1" it
    shift
    for it in "$@"; do printf '%s|%s|' "${P}=${z} --add-${it}" "${R}=${z} --add-${it}"; done
}
ALL="port=80/tcp port=443/tcp service=samba"
[[ ! -f "${INSTALL_SH}" ]] || ! grep -n 'firewall-cmd --reload' "${INSTALL_SH}" || fail "install.sh still reloads the firewall"

# firewalld running, two zones: everything in both, on the permanent and the running side, never docker, six lines
msetup
apply
[[ "${status}" -eq 0 ]] || fail "machine settings: status ${status}: ${out}"
expected=""
for z in public internal; do
    for it in ${ALL}; do expected+="${P}=${z} --query-${it}|${P}=${z} --add-${it}|${R}=${z} --query-${it}|${R}=${z} --add-${it}|"; done
done
[[ "$(grep -E -- '--(query|add)-' "${CALLS}" | tr '\n' '|')" == "${expected}" ]] || fail "machine settings: not query/add permanent then query/add running per item: $(calls)"
[[ "$(adds)" == "$(both public ${ALL})$(both internal ${ALL})" ]] || fail "machine settings: adds: $(adds)"
! grep -q 'zone=docker' "${CALLS}" || fail "machine settings: the docker zone was touched"
[[ "$(state)" == "firewall-port=public 80/tcp|firewall-port=public 443/tcp|firewall-service=public samba|firewall-port=internal 80/tcp|firewall-port=internal 443/tcp|firewall-service=internal samba|" ]] || fail "machine settings: state: $(state)"
[[ "$(stat -c %a "${STATE_FILE}")" == 644 ]] || fail "machine settings: state file mode $(stat -c %a "${STATE_FILE}")"
[[ "${out}" == "[2] The firewall now lets in the dashboard (ports 80 and 443) and Samba, in the zones public and internal." ]] || fail "machine settings: message: ${out}"
! grep -qE '^(systemctl enable|setsebool)' "${CALLS}" || fail "machine settings: SELinux off and no smb, yet: $(calls)"

# no zone for the interface, a failing question, an empty route, the same zone: the default zone alone
for variant in 'FW_IFZONE=no\ zone' 'FW_IFFAIL=1' 'IP_ROUTE=' 'FW_IFZONE=public'; do
    msetup
    eval "export ${variant}"
    apply
    [[ "${status}" -eq 0 ]] || fail "${variant}: status ${status}: ${out}"
    [[ "$(adds)" == "$(both public ${ALL})" ]] || fail "${variant}: adds: $(adds)"
    [[ "${out}" == "[2] The firewall now lets in the dashboard (ports 80 and 443) and Samba, in the zone public." ]] || fail "${variant}: message: ${out}"
done

# already open: neither opened again nor noted
msetup
FW_OPEN='--query-port=443/tcp'
apply
[[ "$(adds)" == "$(both public port=80/tcp service=samba)$(both internal port=80/tcp service=samba)" ]] || fail "443 open: adds: $(adds)"
[[ "$(state)" == "firewall-port=public 80/tcp|firewall-service=public samba|firewall-port=internal 80/tcp|firewall-service=internal samba|" ]] || fail "443 open: state: $(state)"
[[ "${out}" == "[2] The firewall now lets in the dashboard (port 80) and Samba, in the zones public and internal." ]] || fail "443 open: message: ${out}"
msetup
FW_OPEN='--query-'
apply
[[ -z "$(adds)" && "$(state)" == "" ]] || fail "all open: something was added or noted: $(adds) $(state)"
[[ -z "${out}" ]] || fail "all open: ${out}"
# open on the permanent side only (a run stopped before the running side, a reload that never came):
# the running side is opened, nothing is noted, nothing is said
msetup
FW_OPEN='--permanent'
apply
[[ "$(adds)" == "${R}=public --add-port=80/tcp|${R}=public --add-port=443/tcp|${R}=public --add-service=samba|${R}=internal --add-port=80/tcp|${R}=internal --add-port=443/tcp|${R}=internal --add-service=samba|" ]] || fail "permanent only: adds: $(adds)"
[[ "$(state)" == "" && -z "${out}" ]] || fail "permanent only: noted or said: $(state) ${out}"
# a running-side add that fails: said with its command, the permanent one is noted, status 0
msetup
FW_RUNFAIL='--add-port=80/tcp'
apply
[[ "${status}" -eq 0 ]] || fail "running add fails: status ${status}: ${out}"
[[ "$(adds)" == "$(both public ${ALL})$(both internal ${ALL})" ]] || fail "running add fails: adds: $(adds)"
[[ "$(state)" == "firewall-port=public 80/tcp|firewall-port=public 443/tcp|firewall-service=public samba|firewall-port=internal 80/tcp|firewall-port=internal 443/tcp|firewall-service=internal samba|" ]] || fail "running add fails: state: $(state)"
[[ "${out}" == "[3] Could not open 80/tcp in the running firewall, zone public, until firewalld next starts. To open it now: sudo firewall-cmd --zone=public --add-port=80/tcp
[3] Could not open 80/tcp in the running firewall, zone internal, until firewalld next starts. To open it now: sudo firewall-cmd --zone=internal --add-port=80/tcp
[2] The firewall now lets in the dashboard (ports 80 and 443) and Samba, in the zones public and internal." ]] || fail "running add fails: said: ${out}"

# firewalld absent or not running: no add, a state file with nothing in it
msetup
rm -f "${BIN}/firewall-cmd"
apply
[[ "${status}" -eq 0 && -f "${STATE_FILE}" && ! -s "${STATE_FILE}" && -z "${out}" ]] || fail "no firewalld: status ${status}, state file wrong, out ${out}"
msetup
FW_STATE=not\ running
apply
! grep -qE '^firewall-cmd .*--(add|query)' "${CALLS}" || fail "firewalld stopped: $(calls)"
[[ "${status}" -eq 0 && -f "${STATE_FILE}" && ! -s "${STATE_FILE}" ]] || fail "firewalld stopped: state file wrong"

# the docker zone is never opened, even as the default
msetup
FW_DEFAULT=docker
apply
[[ "$(adds)" == "$(both internal ${ALL})" ]] || fail "docker default: adds: $(adds)"
! grep -q 'zone=docker' "${CALLS}" || fail "docker default: the docker zone was asked"
msetup
FW_DEFAULT=docker IP_ROUTE=''
apply
[[ -z "$(adds)" && -z "$(state)" && -z "${out}" ]] || fail "docker alone: $(adds) $(state) ${out}"

# the dashboard on 443: asked and opened once per zone and side
msetup
GW_PORT=443
apply
[[ "$(grep -cx "${P}=public --query-port=443/tcp" "${CALLS}")" -eq 1 && "$(grep -cx "${R}=public --query-port=443/tcp" "${CALLS}")" -eq 1 ]] || fail "port 443: asked more than once: $(calls)"
[[ "$(adds)" == "$(both public port=443/tcp service=samba)$(both internal port=443/tcp service=samba)" ]] || fail "port 443: adds: $(adds)"
[[ "${out}" == "[2] The firewall now lets in the dashboard (port 443) and Samba, in the zones public and internal." ]] || fail "port 443: message: ${out}"

# another dashboard port
msetup
GW_PORT=8080
apply
grep -qF "${P}=public --add-port=8080/tcp" "${CALLS}" || fail "port 8080: not opened: $(adds)"
[[ "${out}" == "[2] The firewall now lets in the dashboard (ports 8080 and 443) and Samba, in the zones public and internal." ]] || fail "port 8080: message: ${out}"

# a command that fails: said with the manual command, not noted, the rest goes on, status 0
msetup
FW_FAIL='--add-port=80/tcp'
SE_MODE=Enforcing SE_FAIL=samba_export_all_rw SMB_ABSENT='' SMB_FAIL=1
apply
[[ "${status}" -eq 0 ]] || fail "failing commands: status ${status}: ${out}"
grep -qF "[3] Could not open 80/tcp in the firewall zone public. To do it yourself: sudo firewall-cmd --permanent --zone=public --add-port=80/tcp" <<<"${out}" || fail "failing add-port: no notice: ${out}"
! grep -qx "${R}=public --add-port=80/tcp" "${CALLS}" || fail "failing add-port: opened on the running firewall though not made permanent: $(calls)"
! grep -qF "in the running firewall, zone public" <<<"${out}" || fail "failing add-port: a running-side notice for an item never made permanent: ${out}"
grep -qxF "[3] Could not turn on the SELinux boolean samba_export_all_rw. To do it by hand: sudo setsebool -P samba_export_all_rw on" <<<"${out}" || fail "failing setsebool: no notice: ${out}"
grep -qxF "[2] SELinux stays as it is; Samba may now share /DATA (samba_share_fusefs)." <<<"${out}" || fail "failing setsebool: the boolean set is not the one named: ${out}"
grep -qF "[3] Could not start Samba. To do it yourself: sudo systemctl enable --now smb" <<<"${out}" || fail "failing enable: no notice: ${out}"
[[ "$(state)" == "firewall-port=public 443/tcp|firewall-service=public samba|firewall-port=internal 443/tcp|firewall-service=internal samba|sebool=samba_share_fusefs|" ]] || fail "failing commands: state: $(state)"
[[ "${out}" == *"[2] The firewall now lets in the dashboard (port 443) and Samba, in the zones public and internal."* ]] || fail "failing add-port: message: ${out}"
msetup
FW_FAIL='--add-'
apply
[[ "${status}" -eq 0 && -f "${STATE_FILE}" && ! -s "${STATE_FILE}" ]] || fail "every add fails: status ${status}, state file wrong"
! grep -q 'The firewall now lets in' <<<"${out}" || fail "every add fails: the firewall is said to be open: ${out}"

# SELinux: Enforcing and Permissive, off booleans set and noted; one on is left; Disabled is left
for mode in Enforcing Permissive; do
    msetup
    SE_MODE="${mode}"
    rm -f "${BIN}/firewall-cmd"
    apply
    [[ "$(adds)" == "setsebool -P samba_export_all_rw on|setsebool -P samba_share_fusefs on|" ]] || fail "${mode}: adds: $(adds)"
    [[ "$(state)" == "sebool=samba_export_all_rw|sebool=samba_share_fusefs|" ]] || fail "${mode}: state: $(state)"
    [[ "${out}" == "[2] SELinux stays as it is; Samba may now share /DATA (samba_export_all_rw, samba_share_fusefs)." ]] || fail "${mode}: message: ${out}"
    ! grep -qE '^setenforce' "${CALLS}" || fail "${mode}: setenforce"
done
msetup
SE_MODE=Enforcing SE_ON=samba_export_all_rw
rm -f "${BIN}/firewall-cmd"
apply
[[ "$(adds)" == "setsebool -P samba_share_fusefs on|" && "$(state)" == "sebool=samba_share_fusefs|" ]] || fail "one boolean on: $(adds) $(state)"
[[ "${out}" == "[2] SELinux stays as it is; Samba may now share /DATA (samba_share_fusefs)." ]] || fail "one boolean on: message: ${out}"
msetup
SE_MODE=Enforcing SE_ON='samba_export_all_rw samba_share_fusefs'
rm -f "${BIN}/firewall-cmd"
apply
[[ -z "$(adds)" && -z "${out}" && ! -s "${STATE_FILE}" ]] || fail "both booleans on: $(adds) ${out}"
msetup
rm -f "${BIN}/firewall-cmd"
apply
! grep -qE '^(setsebool|getsebool)' "${CALLS}" || fail "SELinux Disabled: $(calls)"
msetup
rm -f "${BIN}/firewall-cmd" "${BIN}/getenforce"
apply
[[ "${status}" -eq 0 && -f "${STATE_FILE}" ]] || fail "no SELinux tools: status ${status}"

# the lines come in the order they were made: the firewall, then SELinux; Samba is not noted
msetup
GW_PORT=443 IP_ROUTE=''
SE_MODE=Enforcing SMB_ABSENT=''
apply
[[ "$(state)" == "firewall-port=public 443/tcp|firewall-service=public samba|sebool=samba_export_all_rw|sebool=samba_share_fusefs|" ]] || fail "order: $(state)"
[[ "$(adds)" == *"|systemctl enable --now smb|" ]] || fail "smb: not enabled and started last: $(adds)"
! grep -qi 'nmb' "${CALLS}" || fail "nmb was named"
msetup
SMB_ABSENT=1
apply
! grep -q '^systemctl enable' "${CALLS}" || fail "no smb.service: enabled anyway"

# already done: no command at all, the state file as it was
msetup
mkdir -p "${CASA_STATE_DIR}"
printf 'sebool=samba_share_fusefs\n' >"${STATE_FILE}"
SE_MODE=Enforcing SMB_ABSENT=''
apply
[[ "${status}" -eq 0 && ! -s "${CALLS}" && -z "${out}" ]] || fail "state file there: a command was run or said: $(calls) ${out}"
[[ "$(state)" == "sebool=samba_share_fusefs|" ]] || fail "state file there: rewritten: $(state)"

# not Rocky or Alma: nothing done, nothing written
for pair in "debian 13" "fedora 43"; do
    msetup
    SE_MODE=Enforcing SMB_ABSENT=''
    apply ${pair}
    [[ "${status}" -eq 0 && ! -s "${CALLS}" && ! -e "${STATE_FILE}" && -z "${out}" ]] || fail "${pair}: something was done: $(calls) ${out}"
done

# --- the same functions as a process of their own, under errexit -------------------
# run() above puts the call in a command substitution followed by ||, where set -e does
# nothing. Here the extracted functions go to a script that bash -e runs as a child.
PARTIAL_FILE="${STATE_FILE}.partial"
EXERRS="${WORK}/errexit.sh"
errexit_run() {
    {
        echo 'set -e'
        declare -f Show Is_Rocky_Or_Alma Get_Gateway_Port Open_Firewall_For_Dashboard_And_Samba Let_Samba_Share_Data_Under_SELinux Start_Samba_If_Installed Apply_Machine_Settings
        declare -f Record_Machine_Setting || true
        printf 'sudo_cmd=""\nCASA_STATE_DIR=%q\nID=rocky\nVERSION_ID=9.5\nID_LIKE="rhel centos fedora"\nPATH=%q\n' "${CASA_STATE_DIR}" "${BIN}"
        echo 'Apply_Machine_Settings'
        echo 'echo reached-the-end'
    } >"${EXERRS}"
    set +e
    { bash -e "${EXERRS}" >"${WORK}/errexit.out" 2>&1; } 2>/dev/null
    status=$?
    set -e
    out="$(<"${WORK}/errexit.out")"
    no_reload "errexit run"
}

msetup
SE_MODE=Enforcing SMB_ABSENT=''
errexit_run
[[ "${status}" -eq 0 && "${out}" == *reached-the-end ]] || fail "errexit, nominal: status ${status}: ${out}"
[[ "$(adds)" == "$(both public ${ALL})$(both internal ${ALL})setsebool -P samba_export_all_rw on|setsebool -P samba_share_fusefs on|systemctl enable --now smb|" ]] || fail "errexit, nominal: adds: $(adds)"
[[ "$(state)" == "firewall-port=public 80/tcp|firewall-port=public 443/tcp|firewall-service=public samba|firewall-port=internal 80/tcp|firewall-port=internal 443/tcp|firewall-service=internal samba|sebool=samba_export_all_rw|sebool=samba_share_fusefs|" && ! -e "${PARTIAL_FILE}" ]] || fail "errexit, nominal: state: $(state)"
[[ "$(stat -c %a "${STATE_FILE}")" == 644 ]] || fail "errexit, nominal: mode"

# every kind of command failing, one after the other and all at once
for variant in 'FW_FAIL=--add-' 'FW_RUNFAIL=--add-' 'FW_FAIL=80/tcp FW_RUNFAIL=443/tcp' 'FW_IFFAIL=1' 'SE_GETFAIL=samba_export_all_rw' 'SE_FAIL=samba_share_fusefs' 'SMB_FAIL=1' 'NO_IP=1' 'FW_FAIL=80/tcp FW_RUNFAIL=443/tcp FW_IFFAIL=1 SE_GETFAIL=samba_export_all_rw SE_FAIL=samba_share_fusefs SMB_FAIL=1'; do
    msetup
    SE_MODE=Enforcing SMB_ABSENT=''
    for kv in ${variant}; do
        if [[ "${kv}" == NO_IP=1 ]]; then rm -f "${BIN}/ip"; else export "${kv}"; fi
    done
    errexit_run
    [[ "${status}" -eq 0 && "${out}" == *reached-the-end && -f "${STATE_FILE}" && ! -e "${PARTIAL_FILE}" ]] || fail "errexit, ${variant}: status ${status}, state file missing or .partial left: ${out}"
done
msetup
FW_FAIL=--add- SE_MODE=Enforcing SE_FAIL=samba_export_all_rw SE_GETFAIL=samba_share_fusefs SMB_ABSENT='' SMB_FAIL=1
errexit_run
[[ "${out}" == *"[3] Could not open 80/tcp"* && "${out}" == *"[3] Could not turn on the SELinux boolean samba_export_all_rw. To do it by hand: sudo setsebool -P samba_export_all_rw on"* && "${out}" == *"[3] Could not start Samba"* && ! -s "${STATE_FILE}" ]] || fail "errexit, all failing: notices or state: ${out}"
rm -f "${BIN}/ip"
ln -sf stub "${BIN}/ip"

# --- each change is written down as soon as it is made -----------------------------
# killed after the first boolean: no final file, the partial one holds what was made
msetup
SE_MODE=Enforcing
hook setsebool 'if [[ "$2" == samba_share_fusefs ]]; then kill -9 $PPID; fi'
errexit_run
[[ "${status}" -ne 0 && ! -e "${STATE_FILE}" ]] || fail "killed run: status ${status}, final file there"
[[ "$(tr '\n' '|' <"${PARTIAL_FILE}")" == "firewall-port=public 80/tcp|firewall-port=public 443/tcp|firewall-service=public samba|firewall-port=internal 80/tcp|firewall-port=internal 443/tcp|firewall-service=internal samba|sebool=samba_export_all_rw|" ]] || fail "killed run: partial: $(tr '\n' '|' <"${PARTIAL_FILE}")"
[[ "$(stat -c %a "${PARTIAL_FILE}")" == 644 ]] || fail "killed run: partial mode"
# the next run: what was made answers yes or on, what was not reached is made now; each line once
: >"${CALLS}"
FW_OPEN='--query-' SE_ON=samba_export_all_rw
hook setsebool '[[ "$2" == "${SE_FAIL:-NOTHING}" ]] && exit 1 || true'
errexit_run
[[ "${status}" -eq 0 && "${out}" == *reached-the-end ]] || fail "second run: status ${status}: ${out}"
[[ "$(adds)" == "setsebool -P samba_share_fusefs on|" ]] || fail "second run: repeated or missed: $(adds)"
[[ "$(state)" == "firewall-port=public 80/tcp|firewall-port=public 443/tcp|firewall-service=public samba|firewall-port=internal 80/tcp|firewall-port=internal 443/tcp|firewall-service=internal samba|sebool=samba_export_all_rw|sebool=samba_share_fusefs|" ]] || fail "second run: state: $(state)"
[[ ! -e "${PARTIAL_FILE}" && "$(stat -c %a "${STATE_FILE}")" == 644 ]] || fail "second run: .partial left or wrong mode"
# a third one finds the file and does nothing at all
: >"${CALLS}"
errexit_run
[[ "${status}" -eq 0 && ! -s "${CALLS}" ]] || fail "third run: a command was run: $(calls)"

# killed between the permanent add of a port and its running add: noted, not yet open in the running firewall
msetup
FW_KILL='--zone=public --add-port=80/tcp'
errexit_run
[[ "${status}" -ne 0 && ! -e "${STATE_FILE}" ]] || fail "killed before the running side: status ${status}, final file there"
[[ "$(tr '\n' '|' <"${PARTIAL_FILE}")" == "firewall-port=public 80/tcp|" ]] || fail "killed before the running side: partial: $(tr '\n' '|' <"${PARTIAL_FILE}")"
# the next run: the permanent side answers yes for it, the running side no; the running side is opened, the line stays once
: >"${CALLS}"
unset FW_KILL
FW_OPEN='--permanent --zone=public --query-port=80/tcp'
errexit_run
[[ "${status}" -eq 0 && "${out}" == *reached-the-end ]] || fail "resumed after the kill: status ${status}: ${out}"
[[ "$(adds)" == "${R}=public --add-port=80/tcp|$(both public port=443/tcp service=samba)$(both internal ${ALL})" ]] || fail "resumed after the kill: adds: $(adds)"
[[ "$(state)" == "firewall-port=public 80/tcp|firewall-port=public 443/tcp|firewall-service=public samba|firewall-port=internal 80/tcp|firewall-port=internal 443/tcp|firewall-service=internal samba|" && ! -e "${PARTIAL_FILE}" ]] || fail "resumed after the kill: state: $(state)"

# an append that fails: the notice, the status 0, the install goes on
msetup
SE_MODE=Enforcing
rm -f "${BIN}/firewall-cmd"
ln -sf stub "${BIN}/tee"
hook tee 'while read -r _; do :; done; exit 1'
errexit_run
ln -sf "$(command -v tee)" "${BIN}/tee"
[[ "${status}" -eq 0 && "${out}" == *reached-the-end ]] || fail "failing append: status ${status}: ${out}"
grep -qF "[3] Could not write down 'sebool=samba_export_all_rw' in ${PARTIAL_FILE}" <<<"${out}" || fail "failing append: no notice: ${out}"
[[ "$(adds)" == "setsebool -P samba_export_all_rw on|setsebool -P samba_share_fusefs on|" ]] || fail "failing append: the go-on: $(adds)"

echo "test-install-rhel.sh: all cases passed"
