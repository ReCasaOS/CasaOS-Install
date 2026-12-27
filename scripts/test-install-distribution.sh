#!/usr/bin/env bash
# shellcheck disable=SC2016 # install.sh's text is grepped literally
#
# Checks what install.sh does on Debian and Ubuntu derivatives (Linux Mint, LMDE,
# Pop!_OS, Zorin, elementary), without installing anything: the functions that
# answer are copied out of install.sh as it stands and run for a few os-release
# files against a temporary directory as PREFIX, with apt-get, curl and dpkg
# replaced by recorders.
#
#   bash scripts/test-install-distribution.sh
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

for f in Docker_Base_Repo Install_Docker_From_Repo Docker_Blocked_By_Podman Install_Docker Distribution_Variant Is_RHEL_Family Is_Rocky_Or_Alma Check_Distribution Previous_Release \
    Wait_For_Package_Manager Run_Logged Run_Get_Docker Docker_Failure_Cause Docker_Install_Failed Check_Docker_Running Check_Docker_Install; do
    eval "$(sed -n "/^${f}() {\$/,/^}\$/p" "${INSTALL_SH}")"
    declare -F "${f}" >/dev/null || fail "install.sh defines no ${f}()"
done

# What those functions take from install.sh: its Show, which ends the install on 1,
# and its globals; apt-get, curl and dpkg are recorders whose answers can be set.
sudo_cmd=""
CALLS="${WORK}/calls.log"
curl_status=0
dpkg_arch=""
ColorReset() { :; }
GreyStart() { :; }
Show() {
    echo "[$1] $2"
    if (($1 == 1)); then exit 1; fi
}
Check_Docker_Install_Final() { echo "Check_Docker_Install_Final" >>"${CALLS}"; }
# apt-get answers what apt_update_answer / apt_install_answer say: "status|message on stderr"
apt-get() {
    echo "apt-get $*" >>"${CALLS}"
    local answer=""
    case " $* " in
    *" update "*) answer="${apt_update_answer:-}" ;;
    *" install "*) answer="${apt_install_answer:-}" ;;
    esac
    [[ -n "${answer}" ]] || return 0
    echo "${answer#*|}" >&2
    return "${answer%%|*}"
}
dpkg() { echo "${dpkg_arch:-amd64}"; }
# no other package manager runs, and no wait takes time
pgrep() { return 1; }
sleep() { echo "sleep $*" >>"${CALLS}"; }
curl() {
    echo "curl $*" >>"${CALLS}"
    case "$*" in
    *get.docker.com*)
        printf '%s\n' "${get_docker_script:-}"
        return "${get_docker_status:-0}"
        ;;
    esac
    if ((curl_status != 0)); then return "${curl_status}"; fi
    case "$*" in
    */gpg*) echo KEY >"${!#}" ;;
    esac
}

# A case runs in a subshell with a bare os-release and a fresh PREFIX.
fresh() {
    unset ID ID_LIKE UBUNTU_CODENAME DEBIAN_CODENAME VERSION_CODENAME VERSION_ID PRETTY_NAME ALLOW_PROXMOX_HOST
    PREFIX="$(mktemp -d -p "${WORK}")"
    CASA_STATE_DIR="${PREFIX}/var/lib/casaos"
    curl_status=0
    get_docker_status=0
    get_docker_script=""
    apt_update_answer=""
    apt_install_answer=""
    dpkg_arch=""
    INSTALL_CAUSE=""
    DOCKER_STEP_LOG=""
    : >"${CALLS}"
}

expect_base() { # <case> <expected output>; os-release variables already set
    local got
    got="$(Docker_Base_Repo)" || fail "$1: Docker_Base_Repo returned $?"
    [[ "${got}" == "$2" ]] || fail "$1: Docker_Base_Repo printed '${got}', expected '$2'"
}

(
    fresh
    ID=linuxmint ID_LIKE="ubuntu debian" VERSION_ID=22.3 UBUNTU_CODENAME=noble VERSION_CODENAME=zena
    expect_base mint "ubuntu noble" # the derivative's own codename (zena) is not the answer
)
(
    fresh
    ID=elementary ID_LIKE=ubuntu VERSION_ID=8 UBUNTU_CODENAME=noble
    expect_base elementary "ubuntu noble"
)
(
    fresh
    ID=linuxmint ID_LIKE=debian VERSION_ID=7 DEBIAN_CODENAME=trixie
    expect_base lmde-codename "debian trixie"
)
(
    fresh
    ID=linuxmint ID_LIKE=debian VERSION_ID=6
    expect_base lmde-table "debian bookworm"
)
(
    fresh
    ID=devuan ID_LIKE=debian VERSION_ID=6
    out="$(Docker_Base_Repo)" && fail "devuan: Docker_Base_Repo returned 0"
    [[ -z "${out}" ]] || fail "devuan: Docker_Base_Repo printed '${out}'"
)
(
    fresh
    ID=kali ID_LIKE=debian VERSION_ID=2024.1
    out="$(Docker_Base_Repo)" && fail "kali: Docker_Base_Repo returned 0"
    [[ -z "${out}" ]] || fail "kali: Docker_Base_Repo printed '${out}'"
)

(
    fresh
    dpkg_arch=arm64
    Install_Docker_From_Repo ubuntu noble || fail "source-written: status $?"
    expected="$(printf '%s\n' "Types: deb" "URIs: https://download.docker.com/linux/ubuntu" "Suites: noble" "Components: stable" "Architectures: arm64" "Signed-By: /etc/apt/keyrings/docker.asc")"
    [[ "$(cat "${PREFIX}/etc/apt/sources.list.d/docker.sources")" == "${expected}" ]] || fail "source-written: docker.sources is not the expected text"
    [[ "$(cat "${PREFIX}/etc/apt/keyrings/docker.asc")" == "KEY" ]] || fail "source-written: key not written"
    [[ "$(grep -n apt-get "${CALLS}" | cut -d: -f2- | tr '\n' '|')" == "apt-get update|apt-get -y -qq -o DPkg::Lock::Timeout=300 install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin|" ]] || fail "source-written: apt-get calls are not update then install"
    ! grep -q zena "${CALLS}" || fail "source-written: a derivative codename reached apt"
)
(
    fresh
    mkdir -p "${PREFIX}/etc/apt/sources.list.d"
    echo "deb [signed-by=/x] https://download.docker.com/linux/ubuntu noble stable" >"${PREFIX}/etc/apt/sources.list.d/docker.list"
    Install_Docker_From_Repo ubuntu noble || fail "source-exists: status $?"
    [[ ! -e "${PREFIX}/etc/apt/sources.list.d/docker.sources" ]] || fail "source-exists: a second source was written"
    ! grep -q '^curl' "${CALLS}" || fail "source-exists: curl was called"
    grep -q 'apt-get -y -qq -o DPkg::Lock::Timeout=300 install docker-ce' "${CALLS}" || fail "source-exists: the install did not run"
)
(
    fresh
    curl_status=22
    ! Install_Docker_From_Repo ubuntu noble || fail "key-fails: returned 0"
    [[ ! -e "${PREFIX}/etc/apt/sources.list.d/docker.sources" ]] || fail "key-fails: a source was written"
)

(
    set +o pipefail # install.sh sets only -e: Install_Docker has to bring its own pipefail
    fresh
    ID=ubuntu get_docker_status=22
    out="$(Install_Docker)" && fail "get-docker-fails: Install_Docker returned 0"
    [[ "${out}" == *"[1] Docker could not be installed"* ]] || fail "get-docker-fails: output is '${out}'"
    ! grep -q Check_Docker_Install_Final "${CALLS}" || fail "get-docker-fails: the final check ran"
)
(
    set +o pipefail
    fresh
    ID=linuxmint ID_LIKE="ubuntu debian" UBUNTU_CODENAME=noble VERSION_CODENAME=zena
    Install_Docker >/dev/null || fail "derivative-path: status $?"
    grep -q '^Suites: noble$' "${PREFIX}/etc/apt/sources.list.d/docker.sources" || fail "derivative-path: Suites is not noble"
    ! grep -q zena "${PREFIX}/etc/apt/sources.list.d/docker.sources" "${CALLS}" || fail "derivative-path: zena reached docker.sources or apt"
    ! grep -q 'get.docker.com' "${CALLS}" || fail "derivative-path: get.docker.com was used"
    [[ -e "${PREFIX}/etc/apt/sources.list.d/docker.sources" ]] || fail "derivative-path: no docker.sources"
)
(
    set +o pipefail
    fresh
    ID=zorin ID_LIKE="ubuntu debian" VERSION_ID=17
    out="$(Install_Docker)" && fail "no-base: Install_Docker returned 0"
    [[ "${out}" == *"[1] This system is based on Debian or Ubuntu but its os-release names no base release (UBUNTU_CODENAME or DEBIAN_CODENAME): install Docker by hand, then run this installer again." ]] || fail "no-base: output is '${out}'"
    ! grep -q '^curl' "${CALLS}" || fail "no-base: curl was called"
    [[ -z "$(find "${PREFIX}/etc/apt" -type f)" ]] || fail "no-base: a file was written under etc/apt"
)
(
    set +o pipefail
    fresh
    ID=kali ID_LIKE=debian VERSION_ID=2024.1
    out="$(Install_Docker)" || fail "debian-like-no-base: status $?"
    [[ "${out}" != *"names no base release"* ]] || fail "debian-like-no-base: stopped with the no-base sentence"
    grep -q 'curl -fsSL https://get.docker.com' "${CALLS}" || fail "debian-like-no-base: get.docker.com was not used"
    [[ ! -e "${PREFIX}/etc/apt/sources.list.d/docker.sources" ]] || fail "debian-like-no-base: a docker.sources was written"
)

# Existing Docker sources: only active lines count, in sources.list and sources.list.d/*.list|*.sources.
(
    fresh
    mkdir -p "${PREFIX}/etc/apt/sources.list.d"
    echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/debian trixie stable" >"${PREFIX}/etc/apt/sources.list.d/docker.list"
    out="$(Install_Docker_From_Repo ubuntu noble)" && fail "stale-docker-list: returned 0"
    [[ "${out}" == "[1] ${PREFIX}/etc/apt/sources.list.d/docker.list points apt at another Docker repository; this system needs ubuntu noble: remove that line and run this installer again." ]] || fail "stale-docker-list: output is '${out}'"
    [[ ! -e "${PREFIX}/etc/apt/sources.list.d/docker.sources" ]] || fail "stale-docker-list: docker.sources written"
    ! grep -q 'apt-get' "${CALLS}" || fail "stale-docker-list: apt-get ran"
    grep -q trixie "${PREFIX}/etc/apt/sources.list.d/docker.list" || fail "stale-docker-list: the user's file was edited"
)
(
    fresh
    mkdir -p "${PREFIX}/etc/apt/sources.list.d"
    echo "# deb https://download.docker.com/linux/ubuntu noble stable # disabled on upgrade to noble" >"${PREFIX}/etc/apt/sources.list.d/docker.list"
    Install_Docker_From_Repo ubuntu noble || fail "commented-docker-line: status $?"
    [[ -e "${PREFIX}/etc/apt/sources.list.d/docker.sources" ]] || fail "commented-docker-line: no docker.sources"
    grep -q 'apt-get -y -qq -o DPkg::Lock::Timeout=300 install docker-ce' "${CALLS}" || fail "commented-docker-line: the install did not run"
)
(
    fresh
    mkdir -p "${PREFIX}/etc/apt/sources.list.d"
    echo "deb https://download.docker.com/linux/ubuntu noble stable" >"${PREFIX}/etc/apt/sources.list.d/docker.list.save"
    Install_Docker_From_Repo ubuntu noble || fail "backup-file: status $?"
    [[ -e "${PREFIX}/etc/apt/sources.list.d/docker.sources" ]] || fail "backup-file: no docker.sources"
)
(
    fresh
    mkdir -p "${PREFIX}/etc/apt"
    printf '%s
' "deb http://archive.ubuntu.com/ubuntu noble main" "deb https://download.docker.com/linux/ubuntu noble stable" >"${PREFIX}/etc/apt/sources.list"
    Install_Docker_From_Repo ubuntu noble || fail "main-sources-list: status $?"
    [[ ! -e "${PREFIX}/etc/apt/sources.list.d/docker.sources" ]] || fail "main-sources-list: a second source was written"
    ! grep -q '^curl' "${CALLS}" || fail "main-sources-list: curl was called"
    grep -q 'apt-get -y -qq -o DPkg::Lock::Timeout=300 install docker-ce' "${CALLS}" || fail "main-sources-list: the install did not run"
)
(
    fresh
    mkdir -p "${PREFIX}/etc/apt/sources.list.d"
    printf '%s
' "Types: deb" "URIs: https://download.docker.com/linux/ubuntu" "Suites: noble" "Components: stable" >"${PREFIX}/etc/apt/sources.list.d/other.sources"
    Install_Docker_From_Repo ubuntu noble || fail "deb822-reuse: status $?"
    [[ ! -e "${PREFIX}/etc/apt/sources.list.d/docker.sources" ]] || fail "deb822-reuse: a second source was written"
)
(
    fresh
    mkdir -p "${PREFIX}/etc/apt/sources.list.d"
    printf '%s
' "Types: deb" "URIs: https://download.docker.com/linux/debian" "Suites: trixie" "Components: stable" >"${PREFIX}/etc/apt/sources.list.d/docker.sources"
    out="$(Install_Docker_From_Repo ubuntu noble)" && fail "deb822-stale: returned 0"
    [[ "${out}" == *"docker.sources points apt at another Docker repository"* ]] || fail "deb822-stale: output is '${out}'"
)

# Check_Distribution: LSB_DIST and DIST are computed as install.sh does at its top.
# check <case> <expected status> <expected text> <forbidden text>: output kept in ${out}.
check() {
    local want="$2" status=0
    LSB_DIST="${ID_LIKE:-${ID}}" DIST="${ID}"
    out="$(Check_Distribution 2>&1)" || status=$?
    [[ "${status}" == "${want}" ]] || fail "$1: status ${status}, expected ${want}: ${out}"
    [[ -z "${3:-}" || "${out}" == *"$3"* ]] || fail "$1: output lacks '$3': ${out}"
    [[ -z "${4:-}" || "${out}" != *"$4"* ]] || fail "$1: output has '$4': ${out}"
}
marker() { mkdir -p "$(dirname "${PREFIX}$1")" && : >"${PREFIX}$1"; }

(
    fresh
    ID=debian
    marker /usr/bin/pveversion
    check proxmox-new 1 "--allow-proxmox-host" ""
    [[ "${out}" == *"Proxmox VE host"* ]] || fail "proxmox-new: no Proxmox VE host text"
)
(
    fresh
    ID=debian ALLOW_PROXMOX_HOST=1
    marker /usr/bin/pveversion
    check proxmox-allowed 0 "[3]"
)
(
    fresh
    ID=debian
    marker /usr/bin/pveversion
    mkdir -p "${CASA_STATE_DIR}" && echo v0.5.98 >"${CASA_STATE_DIR}/fork-release"
    check proxmox-upgrade 0 "[3]"
)
(
    fresh
    ID=debian
    marker /usr/bin/pveversion
    casaos() { :; }
    check proxmox-upstream 0 "[3]"
)
for m in /usr/bin/middlewared /usr/sbin/proxmox-backup-manager /usr/bin/pmgversion; do
    (
        fresh
        ID=debian ALLOW_PROXMOX_HOST=1
        marker "${m}"
        check "appliance ${m}" 1 "separate Debian or Ubuntu machine"
    )
done
(
    fresh
    ID=debian
    marker /etc/openmediavault
    check omv 0 "OpenMediaVault" ""
    [[ "${out}" == *"[3]"* ]] || fail "omv: no warning"
)
(
    fresh
    ID=devuan ID_LIKE=debian
    check devuan-new 1 "systemd"
)
(
    fresh
    ID=raspbian ID_LIKE=debian
    check raspbian 0 "Docker 28" ""
    [[ "${out}" == *"64-bit"* ]] || fail "raspbian: no 64-bit text"
)
for pair in "pi-os:/etc/rpi-issue" "armbian:/etc/armbian-release" "dietpi:/boot/dietpi.txt"; do
    (
        fresh
        ID=debian
        marker "${pair#*:}"
        check "${pair%%:*}" 0 "[0] Your Linux Distribution is" "[3]"
    )
done
(
    fresh
    ID=linuxmint ID_LIKE="ubuntu debian" PRETTY_NAME="Linux Mint 22.3" UBUNTU_CODENAME=noble
    check mint-name 0 "Linux Mint 22.3 (based on Ubuntu noble)"
)
# Rocky Linux and AlmaLinux: 9 and 10 are known, 8 and older are not, the rest of the family is untested.
RHEL_LINE="On Rocky Linux and AlmaLinux, ReCasaOS runs without modules, without Docker and system updates from the dashboard, without system upgrades and without USB auto-mount: see the README."
OLD_LINE="Rocky Linux and AlmaLinux 8 and older are not supported: ReCasaOS needs release 9 or 10."
for pair in "rocky:9.5" "almalinux:10.0" "almalinux:9"; do
    (
        fresh
        ID="${pair%%:*}" VERSION_ID="${pair#*:}" ID_LIKE="rhel centos fedora"
        check "rhel-${pair}" 0 "${RHEL_LINE}" "We have not tested it"
        [[ "${out}" == *"[0] Your Linux Distribution is"* ]] || fail "rhel-${pair}: not printed as OK: ${out}"
    )
done
(
    fresh
    ID=rocky VERSION_ID=8.10 ID_LIKE="rhel centos fedora"
    check rocky8-new 1 "${OLD_LINE}"
)
(
    fresh
    ID=rocky VERSION_ID=8.10 ID_LIKE="rhel centos fedora"
    mkdir -p "${CASA_STATE_DIR}" && echo v0.5.98 >"${CASA_STATE_DIR}/fork-release"
    check rocky8-existing 0 "[3] ${OLD_LINE} Updating the existing installation anyway." "[1]"
)
for v in "" "x"; do
    (
        fresh
        ID=rocky VERSION_ID="${v}" ID_LIKE="rhel centos fedora"
        check "rocky-version-'${v}'" 0 "We have not tested it on this system" "not supported"
    )
done
for pair in "fedora:43:" "centos:10:rhel fedora"; do
    (
        fresh
        IFS=: read -r ID VERSION_ID ID_LIKE <<<"${pair}"
        check "rhel-other-${ID}" 0 "We have not tested it on this system and it may fail to install." "On Rocky Linux"
    )
done
# Is_RHEL_Family needs dnf and a rhel or fedora word; Is_Rocky_Or_Alma only the id.
(
    fresh
    dnf() { :; }
    ID=rocky ID_LIKE="rhel centos fedora"
    Is_RHEL_Family || fail "Is_RHEL_Family: rocky with dnf"
    ID=fedora ID_LIKE=""
    Is_RHEL_Family || fail "Is_RHEL_Family: fedora with dnf"
    ID=debian ID_LIKE=""
    ! Is_RHEL_Family || fail "Is_RHEL_Family: debian with dnf"
    ID=ubuntu ID_LIKE="debian"
    ! Is_RHEL_Family || fail "Is_RHEL_Family: ubuntu"
    unset -f dnf
    ID=rocky ID_LIKE="rhel centos fedora"
    ! Is_RHEL_Family || fail "Is_RHEL_Family: rocky without dnf"
    ID=rocky; Is_Rocky_Or_Alma || fail "Is_Rocky_Or_Alma: rocky"
    ID=almalinux; Is_Rocky_Or_Alma || fail "Is_Rocky_Or_Alma: almalinux"
    ID=fedora; ! Is_Rocky_Or_Alma || fail "Is_Rocky_Or_Alma: fedora"
    ID=debian; ! Is_Rocky_Or_Alma || fail "Is_Rocky_Or_Alma: debian"
)
sed -n '/^usage() {$/,/^}$/p' "${INSTALL_SH}" | grep -q -- '--allow-proxmox-host' || fail "usage() does not mention --allow-proxmox-host"

echo "ok: install.sh handles derivatives and a failed get.docker.com"

# --- The Docker step on Debian and Ubuntu: Docker's own repository, a box's broken
# source let through, the lock of another package manager waited for, and the cause
# of a failure named (INSTALL_CAUSE, which update-failed carries as a word).

# cause_of <case>: runs Install_Docker in a subshell, printing its output then the cause it left
cause_of() {
    (
        set +o pipefail
        trap 'echo "cause=${INSTALL_CAUSE:-}"' EXIT
        Install_Docker
    )
}
(
    set +o pipefail
    fresh
    ID=debian VERSION_CODENAME=trixie
    Install_Docker >/dev/null || fail "debian-repo: status $?"
    grep -q '^URIs: https://download.docker.com/linux/debian$' "${PREFIX}/etc/apt/sources.list.d/docker.sources" || fail "debian-repo: not Docker's Debian repository"
    grep -q '^Suites: trixie$' "${PREFIX}/etc/apt/sources.list.d/docker.sources" || fail "debian-repo: Suites is not trixie"
    ! grep -q 'get.docker.com' "${CALLS}" || fail "debian-repo: get.docker.com was used"
    grep -q Check_Docker_Install_Final "${CALLS}" || fail "debian-repo: the final check did not run"
)
(
    set +o pipefail
    fresh
    ID=ubuntu VERSION_CODENAME=noble
    Install_Docker >/dev/null || fail "ubuntu-repo: status $?"
    grep -q '^URIs: https://download.docker.com/linux/ubuntu$' "${PREFIX}/etc/apt/sources.list.d/docker.sources" || fail "ubuntu-repo: not Docker's Ubuntu repository"
    grep -q '^Suites: noble$' "${PREFIX}/etc/apt/sources.list.d/docker.sources" || fail "ubuntu-repo: Suites is not noble"
    ! grep -q 'get.docker.com' "${CALLS}" || fail "ubuntu-repo: get.docker.com was used"
)
(
    set +o pipefail
    fresh
    ID=raspbian VERSION_CODENAME=trixie
    Install_Docker >/dev/null || fail "raspbian: status $?"
    grep -q 'curl -fsSL https://get.docker.com' "${CALLS}" || fail "raspbian: get.docker.com was not used"
    [[ ! -e "${PREFIX}/etc/apt/sources.list.d/docker.sources" ]] || fail "raspbian: a docker.sources was written"
)
(
    set +o pipefail
    fresh
    ID=debian VERSION_CODENAME=trixie
    apt_update_answer="100|E: The repository 'https://ppa.example.org/x trixie Release' does not have a Release file."
    out="$(Install_Docker)" || fail "broken-source: status $?"
    [[ "${out}" == *"[3] apt could not refresh every package list"* ]] || fail "broken-source: no warning in '${out}'"
    grep -q 'apt-get -y -qq -o DPkg::Lock::Timeout=300 install docker-ce' "${CALLS}" || fail "broken-source: the install did not run"
)
(
    fresh
    ID=debian VERSION_CODENAME=trixie
    apt_install_answer="100|E: Could not get lock /var/lib/dpkg/lock-frontend. It is held by process 812 (unattended-upgr)"
    out="$(cause_of)" && fail "locked: returned 0"
    [[ "${out}" == *"[1] Docker could not be installed: another package manager"* ]] || fail "locked: output is '${out}'"
    [[ "${out}" == *"cause=dpkg_locked" ]] || fail "locked: cause in '${out}'"
    ! grep -q Check_Docker_Install_Final "${CALLS}" || fail "locked: the final check ran"
)
(
    fresh
    ID=astra ID_LIKE=debian VERSION_ID=1.8_x86-64
    get_docker_script="echo \"ERROR: Unsupported distribution 'astra'\"; exit 1"
    out="$(cause_of)" && fail "unsupported: returned 0"
    [[ "${out}" == *"cause=distribution_refused" ]] || fail "unsupported: cause in '${out}'"
)
(
    fresh
    ID=ubuntu VERSION_CODENAME=noble
    curl_status=6
    curl() {
        echo "curl $*" >>"${CALLS}"
        echo "curl: (6) Could not resolve host: download.docker.com" >&2
        return 6
    }
    out="$(cause_of)" && fail "no-network: returned 0"
    [[ "${out}" == *"cause=no_network" ]] || fail "no-network: cause in '${out}'"
)

# Docker_Failure_Cause: the word for what apt, curl or get.docker.com said
while IFS='=' read -r want line; do
    printf '%s\n' "E: an earlier line that means nothing" "${line}" >"${WORK}/step.log"
    got="$(Docker_Failure_Cause "${WORK}/step.log")"
    [[ "${got}" == "${want}" ]] || fail "Docker_Failure_Cause: '${line}' gives ${got}, not ${want}"
done <<'EOF'
dpkg_locked=E: Unable to acquire the dpkg frontend lock (/var/lib/dpkg/lock-frontend), is another process using it?
dpkg_interrupted=E: dpkg was interrupted, you must manually run 'dpkg --configure -a' to correct the problem.
distribution_refused=ERROR: Unsupported distribution 'astra'
docker_not_packaged=E: Unable to locate package docker-ce
docker_not_packaged=E: Package 'docker-ce' has no installation candidate
docker_repo_unreachable=E: Failed to fetch https://download.docker.com/linux/ubuntu/dists/noble/InRelease  Could not connect to download.docker.com:443 (2600:1f18::1). - connect (101: Network is unreachable)
docker_repo_unreachable=curl: (28) Failed to connect to download.docker.com port 443 after 130001 ms: Couldn't connect to server
no_network=curl: (6) Could not resolve host: download.docker.com
no_network=Err:1 http://deb.debian.org/debian trixie InRelease  Temporary failure resolving 'deb.debian.org'
apt_source_error=E: The repository 'https://ppa.example.org/x noble Release' does not have a Release file.
apt_source_error=W: GPG error: https://repo.example.org stable InRelease: The following signatures couldn't be verified because the public key is not available: NO_PUBKEY 1234ABCD
apt_dependencies=E: Unable to correct problems, you have held broken packages.
disk_full=E: Write error - write (28: No space left on device)
package_not_found=E: Unable to locate package udevil
package_not_found=E: Package 'ntfs-3g' has no installation candidate
dpkg_error=E: Sub-process /usr/bin/dpkg returned an error code (1)
dpkg_error=dpkg: error processing package udevil (--configure):
hash_mismatch=E: Failed to fetch http://deb.debian.org/debian/pool/main/u/udevil/udevil_0.4.4_amd64.deb  Hash Sum mismatch
hash_mismatch=E: Failed to fetch http://deb.debian.org/debian/pool/main/u/udevil/udevil_0.4.4_amd64.deb  File has unexpected size (633 != 628). Mirror sync in progress? [IP: 151.101.2.132 80]
mirror_unreachable=E: Failed to fetch http://deb.debian.org/debian/pool/main/u/udevil/udevil_0.4.4_amd64.deb  503  Service Unavailable [IP: 151.101.2.132 80]
mirror_unreachable=E: Failed to fetch http://10.255.255.1/a.deb  Could not connect to 10.255.255.1:80 (10.255.255.1), connection timed out
mirror_unreachable=W: Could not connect to archive.ubuntu.com:80 (91.189.91.81). - connect (111: Connection refused)
mirror_unreachable=Err:1 http://deb.debian.org/debian trixie InRelease  Connection timed out [IP: 151.101.2.132 80]
mirror_unreachable=E: Method http has died unexpectedly! Connection failed [IP: 151.101.2.132 80]
disk_full=E: You don't have enough free space in /var/cache/apt/archives/.
apt_dependencies=E: Unable to satisfy dependencies. Reached two conflicting assignments:
apt_source_error=E: Failed to fetch http://security.debian.org/x.deb  404  Not Found [IP: 151.101.202.132 80]
no_network=E: Failed to fetch http://deb.debian.org/x.deb  Could not resolve 'deb.debian.org'
other=E: Read-only file system
EOF
# two errors in one log: the words that were already there still win, and a package script
# that failed wins over a mirror warned about earlier in the step
printf '%s\n' "dpkg: error processing package udevil (--configure):" "E: Write error (28: No space left on device)" >"${WORK}/step.log"
[[ "$(Docker_Failure_Cause "${WORK}/step.log")" == disk_full ]] || fail "Docker_Failure_Cause: a full disk does not win over dpkg_error"
printf '%s\n' "W: Failed to fetch http://ppa.example.org/InRelease  Connection failed" "E: Sub-process /usr/bin/dpkg returned an error code (1)" >"${WORK}/step.log"
[[ "$(Docker_Failure_Cause "${WORK}/step.log")" == dpkg_error ]] || fail "Docker_Failure_Cause: an earlier fetch warning hides dpkg_error"
printf 'nothing\n' >"${WORK}/step.log"
[[ "$(Docker_Failure_Cause "${WORK}/step.log")" == other ]] || fail "Docker_Failure_Cause: an empty story is not other"
[[ "$(Docker_Failure_Cause "${WORK}/no-such-file")" == other ]] || fail "Docker_Failure_Cause: a missing log is not other"

# Wait_For_Package_Manager: waits while apt, dpkg or unattended-upgrades runs, says so once,
# and gives up after ten minutes, going on
(
    fresh
    echo 2 >"${WORK}/busy"
    pgrep() {
        local left
        left="$(cat "${WORK}/busy")"
        ((left > 0)) || return 1
        echo $((left - 1)) >"${WORK}/busy"
    }
    out="$(Wait_For_Package_Manager)" || fail "wait: status $?"
    [[ "$(grep -c 'Waiting for another package manager' <<<"${out}")" == 1 ]] || fail "wait: output is '${out}'"
    [[ "$(grep -c '^sleep' "${CALLS}")" == 2 ]] || fail "wait: slept $(grep -c '^sleep' "${CALLS}") times, not 2"
)
(
    fresh
    pgrep() { return 0; }
    out="$(Wait_For_Package_Manager)" || fail "wait-gives-up: status $?"
    [[ "${out}" == *"[3] Another package manager is still running after 10 minutes"* ]] || fail "wait-gives-up: output is '${out}'"
    [[ "$(grep -c '^sleep 5' "${CALLS}")" == 120 ]] || fail "wait-gives-up: slept $(grep -c '^sleep' "${CALLS}") times, not 120"
)
# with the real pgrep and real processes: Ubuntu's unattended-upgrade-shutdown, always
# running, is not waited for; unattended-upgrade itself is
(
    fresh
    unset -f pgrep
    if ! command -v pgrep >/dev/null; then
        echo "skip: no pgrep here, the real processes are not tried"
        exit 0
    fi
    # the real sleep under the two names: the kernel names each process after its file, cut
    # to 15 characters (unattended-upgr for both), as it does Ubuntu's two scripts
    mkdir -p "${WORK}/uu/share/unattended-upgrades" "${WORK}/uu/bin"
    cp "$(type -P sleep)" "${WORK}/uu/share/unattended-upgrades/unattended-upgrade-shutdown"
    cp "$(type -P sleep)" "${WORK}/uu/bin/unattended-upgrade"
    "${WORK}/uu/share/unattended-upgrades/unattended-upgrade-shutdown" 30 &
    helper=$!
    out="$(Wait_For_Package_Manager)"
    kill "${helper}"
    [[ -z "${out}" ]] || fail "shutdown-helper: it was waited for: '${out}'"
    "${WORK}/uu/bin/unattended-upgrade" 30 &
    upgrade=$!
    out="$(Wait_For_Package_Manager)"
    kill "${upgrade}"
    [[ "${out}" == *"Waiting for another package manager"* ]] || fail "unattended-upgrade: it was not waited for: '${out}'"
)

# Check_Docker_Running: starts Docker when it is not running, and fails only once three
# starts did not keep it running
(
    fresh
    echo 1 >"${WORK}/inactive"
    systemctl() {
        echo "systemctl $*" >>"${CALLS}"
        if [[ "$1" == is-active ]]; then
            local left
            left="$(cat "${WORK}/inactive")"
            if ((left > 0)); then
                echo $((left - 1)) >"${WORK}/inactive"
                echo inactive
                return 3
            fi
            echo active
        fi
    }
    out="$(Check_Docker_Running)" || fail "running-after-start: status $?"
    [[ "$(grep -c 'systemctl start docker' "${CALLS}")" == 1 ]] || fail "running-after-start: $(grep -c 'systemctl start docker' "${CALLS}") starts"
)
(
    fresh
    systemctl() {
        echo "systemctl $*" >>"${CALLS}"
        [[ "$1" != is-active ]] || { echo inactive; return 3; }
    }
    out="$( (trap 'echo "cause=${INSTALL_CAUSE:-}"' EXIT; Check_Docker_Running) )" && fail "never-running: returned 0"
    [[ "${out}" == *"[1] Docker does not stay running"* ]] || fail "never-running: output is '${out}'"
    [[ "${out}" == *"cause=docker_not_running" ]] || fail "never-running: cause in '${out}'"
    [[ "$(grep -c 'systemctl start docker' "${CALLS}")" == 3 ]] || fail "never-running: $(grep -c 'systemctl start docker' "${CALLS}") starts, not 3"
)

# Check_Docker_Install: a Docker that is there and does not answer is named as such
(
    fresh
    ID=debian
    mkdir -p "${WORK}/bin"
    printf '#!/bin/sh\nexit 1\n' >"${WORK}/bin/docker"
    chmod +x "${WORK}/bin/docker"
    out="$( (PATH="${WORK}/bin:${PATH}"; trap 'echo "cause=${INSTALL_CAUSE:-}"' EXIT; Check_Docker_Install) )" && fail "not-answering: returned 0"
    [[ "${out}" == *"cause=docker_not_answering" ]] || fail "not-answering: cause in '${out}'"
)
echo "ok: the Docker step uses Docker's repository on Debian and Ubuntu, lets a broken source through, waits for the lock, and names the cause"
