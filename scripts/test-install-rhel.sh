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

for f in Is_RHEL_Family Is_Rocky_Or_Alma Update_Package_Resource Install_Depends Check_Dependency_Installation Verify_Fork_Package Enable_EPEL Install_Mergerfs_Rpm; do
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
for tool in dnf rpm wget uname which; do ln -s stub "${BIN}/${tool}"; done
export CALLS STUBS

hook() { printf '%s\n' "$2" >"${STUBS}/$1.hook"; }
fresh() {
    rm -f "${CALLS}" "${STUBS}"/*.hook
    : >"${CALLS}"
    hook uname 'echo x86_64'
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
[[ ! -f "${INSTALL_SH}" ]] || ! grep -nE 'dnf install [^-]' "${INSTALL_SH}" || fail "install.sh still has a dnf install without -y"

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
# Rocky and AlmaLinux get EPEL and mergerfs's rpm before the dependencies; Fedora has no EPEL and changes nothing
for pair in "rocky 9.5" "almalinux 10.0"; do
    fresh
    hook rpm 'exit 1'
    hook wget 'while [[ $# -gt 0 ]]; do if [[ "$1" == -O ]]; then printf "a package" >"$2"; fi; shift; done'
    set -- ${pair}
    MERGERFS_SHA256_EL9_X86_64="${GOOD}" MERGERFS_SHA256_EL10_X86_64="${GOOD}"
    run "$1" "$2" eval "${MAIN}"
    [[ "${status}" -eq 0 ]] || fail "main sequence on $1: status ${status}: ${out}"
    order="$(grep -oE '^(dnf check-update|rpm -q epel-release|dnf install -y epel-release|rpm -q --qf|wget|dnf install -y /.*mergerfs.*rpm|which wget)' "${CALLS}" | tr '
' '|')"
    [[ "${order}" == "dnf check-update|rpm -q epel-release|dnf install -y epel-release|rpm -q --qf|wget|dnf install -y /"*"|which wget|" ]] ||
        fail "main sequence on $1: not EPEL, mergerfs, dependencies in that order: ${order}"
done
fresh
run fedora 43 eval "${MAIN}"
[[ "${status}" -eq 0 ]] || fail "main sequence on fedora: status ${status}: ${out}"
! grep -qE 'epel-release|^wget|mergerfs-2' "${CALLS}" || fail "fedora got EPEL or the mergerfs rpm: $(calls)"

echo "test-install-rhel.sh: all cases passed"
