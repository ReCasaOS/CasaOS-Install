#!/usr/bin/bash
#
#       ReCasaOS Installer __CASAOS_RELEASE_TAG__
#   GitHub: https://github.com/ReCasaOS/CasaOS-Install
#   Issues: https://github.com/ReCasaOS/CasaOS-Install/issues
#   Upstream: https://github.com/IceWhaleTech/CasaOS
#   Requires: bash, mv, rm, tr, grep, sed, curl/wget, tar, smartmontools, parted, ntfs-3g, net-tools
#
#   This script installs CasaOS to your system.
#   Usage:
#
#   	$ curl -fsSL https://github.com/ReCasaOS/CasaOS-Install/releases/latest/download/install.sh | sudo bash
#
#   In automated environments, you may want to run as root.
#   If using curl, we recommend using the -fsSL flags.
#
#   This only work on  Linux systems. Please
#   open an issue if you notice any bugs.
#
clear
echo -e "\e[0m\c"

# shellcheck disable=SC2016
echo '
  _____       _____                 ____   _____
 |  __ \     / ____|               / __ \ / ____|
 | |__) |___| |     __ _ ___  __ _| |  | | (___
 |  _  // _ \ |    / _` / __|/ _` | |  | |\___ \
 | | \ \  __/ |___| (_| \__ \ (_| | |__| |____) |
 |_|  \_\___|\_____\__,_|___/\__,_|\____/|_____/

   --- built on CasaOS by IceWhale ---
'
export PATH=/usr/sbin:$PATH
export DEBIAN_FRONTEND=noninteractive

set -e

###############################################################################
# GOLBALS                                                                     #
###############################################################################

((EUID)) && sudo_cmd="sudo"

# shellcheck source=/dev/null
source /etc/os-release

# SYSTEM REQUIREMENTS
readonly MINIMUM_DISK_SIZE_GB="5"
readonly MINIMUM_MEMORY="400"
readonly MINIMUM_DOCKER_VERSION="20"
readonly CASA_DEPANDS_PACKAGE=('wget' 'curl' 'smartmontools' 'parted' 'ntfs-3g' 'net-tools' 'udevil' 'samba' 'cifs-utils' 'mergerfs' 'unzip' 'bzip2' 'git')
readonly CASA_DEPANDS_COMMAND=('wget' 'curl' 'smartctl' 'parted' 'ntfs-3g' 'netstat' 'udevil' 'smbd' 'mount.cifs' 'mount.mergerfs' 'unzip' 'bzip2' 'git')

# SYSTEM INFO
PHYSICAL_MEMORY=$(LC_ALL=C free -m | awk '/Mem:/ { print $2 }')
readonly PHYSICAL_MEMORY

FREE_DISK_BYTES=$(LC_ALL=C df -P / | tail -n 1 | awk '{print $4}')
readonly FREE_DISK_BYTES

readonly FREE_DISK_GB=$((FREE_DISK_BYTES / 1024 / 1024))

LSB_DIST=$( ([ -n "${ID_LIKE}" ] && echo "${ID_LIKE}") || ([ -n "${ID}" ] && echo "${ID}"))
readonly LSB_DIST

DIST=$(echo "${ID}")
readonly DIST

UNAME_M="$(uname -m)"
readonly UNAME_M

UNAME_U="$(uname -s)"
readonly UNAME_U

readonly CASA_CONF_PATH=/etc/casaos/gateway.ini
readonly CASA_UNINSTALL_PATH=/usr/bin/casaos-uninstall
# The core's state: the overlay's fork-release marker, and the markers of the
# anonymous statistics (see Write_Telemetry_Markers).
readonly CASA_STATE_DIR=/var/lib/casaos
readonly CASAOS_APP_MANAGEMENT_TAG="__CASAOS_APP_MANAGEMENT_TAG__"
readonly CASAOS_INSTALL_RELEASE_TAG="__CASAOS_RELEASE_TAG__"
readonly CASAOS_RELEASE_BASE_URL="https://github.com/ReCasaOS/CasaOS-Install/releases/download/${CASAOS_INSTALL_RELEASE_TAG}"
readonly CASA_UNINSTALL_URL="${CASAOS_RELEASE_BASE_URL}/casaos-uninstall"
# Component releases this installer was cut against. Every double-underscore
# marker below is
# written by scripts/build-release-bundle.sh from release/components.env and
# from the checksums.txt each component publishes, or, for the dashboard and
# the App Store seed, whose releases publish none, from the package itself;
# nothing here is typed by hand. The script as committed will refuse to run
# until it has been filled.
readonly CASAOS_TAG="__CASAOS_TAG__"
readonly CASAOS_GATEWAY_TAG="__CASAOS_GATEWAY_TAG__"
readonly CASAOS_USER_SERVICE_TAG="__CASAOS_USER_SERVICE_TAG__"
readonly CASAOS_MESSAGE_BUS_TAG="__CASAOS_MESSAGE_BUS_TAG__"
readonly CASAOS_LOCAL_STORAGE_TAG="__CASAOS_LOCAL_STORAGE_TAG__"
readonly CASAOS_UI_TAG="__CASAOS_UI_TAG__"
readonly CASAOS_APPSTORE_TAG="__CASAOS_APPSTORE_TAG__"
readonly RCLONE_TAG="__RCLONE_TAG__"
readonly RESTIC_TAG="__RESTIC_TAG__"
readonly MERGERFS_TAG="__MERGERFS_TAG__"
readonly CASAOS_UPDATE_LOG="/var/log/casaos/upgrade.log"
# wget and curl otherwise wait on a stalled download for 15 minutes a try, or for ever. These are
# idle limits, not a limit on the whole download: a slow one that still moves is not cut.
readonly WGET_OPTS='-t 10 --waitretry=10 --retry-on-http-error=429,500,502,503,504 --connect-timeout=15 --read-timeout=60 -q'
readonly CURL_OPTS='--connect-timeout 15 --speed-limit 1 --speed-time 60'
# The root-only copy of this file that an update started inside casaos.service goes on from.
readonly CASAOS_DETACHED_INSTALLER="/var/lib/casaos/update/install-detached.sh"
readonly CASAOS_COMPAT_OVERLAY_FILE="linux-zz-casaos-compat-overlay-${CASAOS_INSTALL_RELEASE_TAG}.tar.gz"
readonly CASAOS_CORE_PACKAGE_FILE_PREFIX="casaos-${CASAOS_TAG}"
readonly CASAOS_APP_MANAGEMENT_SHA256_AMD64="__CASAOS_APP_MANAGEMENT_SHA256_AMD64__"
readonly CASAOS_APP_MANAGEMENT_SHA256_ARM64="__CASAOS_APP_MANAGEMENT_SHA256_ARM64__"
readonly CASAOS_APP_MANAGEMENT_SHA256_ARM7="__CASAOS_APP_MANAGEMENT_SHA256_ARM7__"
readonly CASAOS_CORE_SHA256_AMD64="__CASAOS_CORE_SHA256_AMD64__"
readonly CASAOS_CORE_SHA256_ARM64="__CASAOS_CORE_SHA256_ARM64__"
readonly CASAOS_CORE_SHA256_ARM7="__CASAOS_CORE_SHA256_ARM7__"
readonly CASAOS_GATEWAY_SHA256_AMD64="__CASAOS_GATEWAY_SHA256_AMD64__"
readonly CASAOS_GATEWAY_SHA256_ARM64="__CASAOS_GATEWAY_SHA256_ARM64__"
readonly CASAOS_GATEWAY_SHA256_ARM7="__CASAOS_GATEWAY_SHA256_ARM7__"
readonly CASAOS_MESSAGE_BUS_SHA256_AMD64="__CASAOS_MESSAGE_BUS_SHA256_AMD64__"
readonly CASAOS_MESSAGE_BUS_SHA256_ARM64="__CASAOS_MESSAGE_BUS_SHA256_ARM64__"
readonly CASAOS_MESSAGE_BUS_SHA256_ARM7="__CASAOS_MESSAGE_BUS_SHA256_ARM7__"
readonly CASAOS_USER_SERVICE_SHA256_AMD64="__CASAOS_USER_SERVICE_SHA256_AMD64__"
readonly CASAOS_USER_SERVICE_SHA256_ARM64="__CASAOS_USER_SERVICE_SHA256_ARM64__"
readonly CASAOS_USER_SERVICE_SHA256_ARM7="__CASAOS_USER_SERVICE_SHA256_ARM7__"
readonly CASAOS_LOCAL_STORAGE_SHA256_AMD64="__CASAOS_LOCAL_STORAGE_SHA256_AMD64__"
readonly CASAOS_LOCAL_STORAGE_SHA256_ARM64="__CASAOS_LOCAL_STORAGE_SHA256_ARM64__"
readonly CASAOS_LOCAL_STORAGE_SHA256_ARM7="__CASAOS_LOCAL_STORAGE_SHA256_ARM7__"
readonly CASAOS_UI_SHA256="__CASAOS_UI_SHA256__"
readonly RCLONE_SHA256_AMD64="__RCLONE_SHA256_AMD64__"
readonly RCLONE_SHA256_ARM64="__RCLONE_SHA256_ARM64__"
readonly RCLONE_SHA256_ARM7="__RCLONE_SHA256_ARM7__"
readonly RESTIC_SHA256_AMD64="__RESTIC_SHA256_AMD64__"
readonly RESTIC_SHA256_ARM64="__RESTIC_SHA256_ARM64__"
readonly RESTIC_SHA256_ARM7="__RESTIC_SHA256_ARM7__"
# mergerfs publishes no checksum file: these are the digests of its rpms the day of the release
readonly MERGERFS_SHA256_EL9_X86_64="__MERGERFS_SHA256_EL9_X86_64__"
readonly MERGERFS_SHA256_EL9_AARCH64="__MERGERFS_SHA256_EL9_AARCH64__"
readonly MERGERFS_SHA256_EL10_X86_64="__MERGERFS_SHA256_EL10_X86_64__"
readonly MERGERFS_SHA256_EL10_AARCH64="__MERGERFS_SHA256_EL10_AARCH64__"
readonly CASAOS_APPSTORE_SHA256="__CASAOS_APPSTORE_SHA256__"
readonly CASAOS_COMPAT_OVERLAY_SHA256="__CASAOS_COMPAT_OVERLAY_SHA256__"
readonly CASAOS_UNINSTALL_SHA256="__CASAOS_UNINSTALL_SHA256__"
# empty when this release carries no module catalogue
readonly CASAOS_MODULE_CATALOGUE_SHA256="__CASAOS_MODULE_CATALOGUE_SHA256__"
# the oldest core that has `casaos module`, written by the release build, which also
# refuses a catalogue for a release whose pinned core is older: an older core given
# `module` does not know it and starts as a server
readonly CASAOS_MODULES_MIN_CORE_TAG="__CASAOS_MODULES_MIN_CORE_TAG__"
# Not a marker: the oldest core that has `casaos module update`, and the `update` field of
# each installed module in `casaos module list`. It is a tag of the core that exists and
# will not change (both came in v0.4.78), so it is written here; a core that reports an
# older version is never asked to update a module.
readonly CASAOS_MODULE_UPDATE_MIN_CORE_TAG="v0.4.78"
# Not a marker: the oldest core whose `casaos module list` and `casaos module update` take
# --shipped, which reads the catalogue of the release alone and not the one the box fetched
# online. A tag of the core that exists and will not change (both came in v0.4.126, with the
# online catalogue), so it is written here; an older core is not given it (it refuses an option
# it does not know) and has no other catalogue to read.
readonly CASAOS_MODULE_SHIPPED_MIN_CORE_TAG="v0.4.126"

# REQUIREMENTS CONF PATH
# Udevil
readonly UDEVIL_CONF_PATH=/etc/udevil/udevil.conf
readonly DEVMON_CONF_PATH=/etc/conf.d/devmon

# COLORS - none when the output is not a terminal, such as the in-app update log
if [[ -t 1 ]]; then
    readonly COLOUR_RESET='\e[0m'
    readonly aCOLOUR=(
        '\e[38;5;154m' # green  	| Lines, bullets and separators
        '\e[1m'        # Bold white	| Main descriptions
        '\e[90m'       # Grey		| Credits
        '\e[91m'       # Red		| Update notifications Alert
        '\e[33m'       # Yellow		| Emphasis
    )
    readonly WGET_PROGRESS='--show-progress'
    readonly LINE_BREAK=''
else
    readonly COLOUR_RESET=''
    readonly aCOLOUR=('' '' '' '' '')
    readonly WGET_PROGRESS=''
    # Two trailing spaces are a Markdown hard line break: dashboards before
    # v0.4.34 render this log as Markdown and would run the lines together.
    readonly LINE_BREAK='  '
fi

readonly GREEN_LINE=" ${aCOLOUR[0]}─────────────────────────────────────────────────────$COLOUR_RESET"
readonly GREEN_BULLET=" ${aCOLOUR[0]}-$COLOUR_RESET"
readonly GREEN_SEPARATOR="${aCOLOUR[0]}:$COLOUR_RESET"

# CASAOS VARIABLES
TARGET_ARCH=""
CASAOS_APP_MANAGEMENT_SHA256=""
CASAOS_CORE_SHA256=""
TMP_ROOT=/tmp/casaos-installer
# Where the App Store catalogue is fetched from. Set it on the install line to use a
# mirror -- curl <install.sh> | sudo CASA_DOWNLOAD_DOMAIN=https://mirror/ bash -- rather
# than being geo-located: this script used to curl a geo-IP service to guess it.
CASA_DOWNLOAD_DOMAIN="${CASA_DOWNLOAD_DOMAIN:-https://github.com/}"
# Anonymous statistics are turned off by --no-telemetry, or by
# RECASAOS_TELEMETRY=0 on the install line -- curl <install.sh> | sudo
# RECASAOS_TELEMETRY=0 bash. Without either, the owner's earlier choice stands.
NO_TELEMETRY=0
if [[ "${RECASAOS_TELEMETRY:-}" == "0" ]]; then
    NO_TELEMETRY=1
fi
# The optional modules that are installed are updated to the versions of this release's
# catalogue at the end of every run (Update_Installed_Modules). --no-module-update, or
# RECASAOS_MODULE_UPDATE=0 on the install line, leaves them at the versions they have.
NO_MODULE_UPDATE=0
if [[ "${RECASAOS_MODULE_UPDATE:-}" == "0" ]]; then
    NO_MODULE_UPDATE=1
fi
# --podman adds Podman beside Docker once ReCasaOS runs (Install_Podman).
WITH_PODMAN=0
# Debian 11 is out of support and its security repository lists packages it no
# longer serves. --use-debian-archive, or RECASAOS_DEBIAN_ARCHIVE=1 on the install
# line, lets the installer point apt at archive.debian.org for that repository
# without asking; without either it asks, when it has a terminal to ask on, and
# otherwise only says what to run (see Package_Install_Failed).
DEBIAN_ARCHIVE=0
if [[ "${RECASAOS_DEBIAN_ARCHIVE:-}" == "1" ]]; then
    DEBIAN_ARCHIVE=1
fi
APT_SOURCES_LIST=/etc/apt/sources.list
# Optional modules (docs/modules.md). The catalogue of this release is placed in
# CASA_MODULE_CATALOGUE_DIR; --module adds a name to MODULES_REQUESTED (names
# separated by a space, each one checked by Valid_Module_Name); the modules are
# installed with the core's own assistant once ReCasaOS runs.
CASA_MODULE_CATALOGUE_DIR=/usr/share/casaos/modules
CASA_BIN=/usr/bin/casaos
# where the hand-off of the module updates puts its script (Hand_Off_Module_Updates)
CASA_RUN_DIR=/run
MODULES_REQUESTED=""
MODULE_CATALOGUE_READY=0
# 1 once this run has put the core of this release in place: only that core is given `module`
CORE_INSTALLED_NOW=0
# How long refreshing apt's package lists may take. A mirror that accepts the
# connection and then says nothing used to hold the whole install for as long as
# whoever ran it was willing to wait (a CI job's limit was forty minutes, twice).
APT_UPDATE_TIMEOUT=300
STOPPED_CASA_SERVICES=()
INSTALL_COMPLETED=0
# fork-release as it was before the copy onto / replaced it (see onExit)
PREVIOUS_FORK_RELEASE=""
FORK_RELEASE_REPLACED=0
# what this run replaces, as Write_Telemetry_Markers found it
PREVIOUS_RELEASE=""
# the step the run is at, for update-failed (Write_Update_Failed_Marker): empty
# until the install begins, so that a mistyped option leaves nothing
INSTALL_STAGE=""
# why the step failed, when the installer can tell: a word of the README's list, never
# the text of an error, which update-failed carries as cause
INSTALL_CAUSE=""
# what apt, curl and get.docker.com said during the Docker step (Run_Logged), for
# Docker_Failure_Cause; removed by onExit
DOCKER_STEP_LOG=""
# What an update is about to change is kept here until the services' check has
# passed (Save_For_Undo), and put back if the update fails (Undo_Update). Under
# the folder of the checked installers, which a box backup leaves out.
CASA_UNDO_DIR="${CASA_STATE_DIR}/update/undo"
# the root those two work on: empty but in scripts/test-install-undo.sh
CASA_UNDO_ROOT=""
# 1 once Save_For_Undo has run: from there a failure calls Undo_Update
UNDO_SAVED=0
# 1 when Undo_Update had a copy and put nothing of it back: the new programs stay
UNDO_NOTHING_BACK=0
# 1 in the script that puts the copy back at start (Write_Undo_At_Boot)
UNDO_AT_BOOT=0
# seconds the services have to be running, and to stay so (Check_Service_status)
SERVICE_WAIT=60
SERVICE_SETTLE=5
# the folders kept whole, and put back as they were: the settings and the databases
UNDO_FOLDERS=(etc/casaos var/lib/casaos/db)
# the policy-rc.d this run put in place while tailscale installs, if any (see onExit)
POLICY_RC_D_ADDED=""

trap 'onCtrlC' INT
trap 'onExit $?' EXIT
onCtrlC() {
    echo -e "${COLOUR_RESET}"
    exit 130
}

# What an update is about to change, kept until the services' check has passed:
# the files this release writes over, the settings and the databases, in
# archives under CASA_UNDO_DIR. Called with the services stopped, so that no
# database is copied while it is written. A first install has nothing to keep.
Save_For_Undo() {
    # $1: the sysroot of the new release
    # A copy an earlier run left is of another release: it is never put back by
    # this one. A whole one is there because it could not be put back, or the
    # power went: the oldest of those is the last state known to be good, and
    # is kept aside for whoever repairs the box.
    if ${sudo_cmd} test -f "${CASA_UNDO_DIR}/complete" && ! ${sudo_cmd} test -e "${CASA_UNDO_DIR}.kept"; then
        # not kept aside, it is not dropped either: no update without it
        if ! ${sudo_cmd} mv "${CASA_UNDO_DIR}" "${CASA_UNDO_DIR}.kept"; then
            Show 3 "An earlier run left a copy of the release it replaced in ${CASA_UNDO_DIR}, and it could not be kept aside."
            return 1
        fi
        Show 3 "An earlier run left a copy of the release it replaced: it is kept in ${CASA_UNDO_DIR}.kept."
    fi
    ${sudo_cmd} rm -rf "${CASA_UNDO_DIR}"
    [[ -d "${CASA_UNDO_ROOT}/etc/casaos" ]] || return 0
    if ! Write_Undo_Copy "$1"; then
        # half a copy on a disk that is full would only leave less room
        ${sudo_cmd} rm -rf "${CASA_UNDO_DIR}"
        return 1
    fi
}

# The copy of Save_For_Undo: files/ for the files this release writes over,
# put back with cp -f as the installer writes them, and one archive for each of
# UNDO_FOLDERS, taken from inside the folder and put back from inside it. tar
# does not write through a folder that is a link to another disk; cp does,
# and tar does go into one.
Write_Undo_Copy() {
    local sysroot="$1" root="${CASA_UNDO_ROOT}/" file dir
    ${sudo_cmd} mkdir -p "${CASA_UNDO_DIR}" || return 1
    ${sudo_cmd} chmod 700 "${CASA_UNDO_DIR}" || return 1
    (
        # a list cut short by a find that failed would pass for the whole of it
        set -o pipefail
        {
            # only what is there today: a file this release adds has nothing to put back
            (cd "${sysroot}" && find . \( -type f -o -type l \) -printf '%P\0') |
                while IFS= read -r -d '' file; do
                    [[ ! -e "${root}${file}" && ! -L "${root}${file}" ]] || printf '%s\0' "${file}"
                done || exit 1
            # the uninstaller's list of this release's files, the databases beside the folders,
            # and the uninstaller: downloaded beside the release, it is in no sysroot
            cd "${root}" || exit 1
            for file in var/lib/casaos/manifest var/lib/casaos/*.db* usr/bin/casaos-uninstall ${DINIT_UNDO[@]+"${DINIT_UNDO[@]}"}; do
                [[ ! -f "${file}" ]] || printf '%s\0' "${file}"
            done
        } | ${sudo_cmd} tee "${CASA_UNDO_DIR}/files.list" >/dev/null
    ) || return 1
    ${sudo_cmd} mkdir -p "${CASA_UNDO_DIR}/files" || return 1
    (cd "${root}" && ${sudo_cmd} xargs -0 -r -a "${CASA_UNDO_DIR}/files.list" cp -a --parents -t "${CASA_UNDO_DIR}/files") || return 1
    for dir in "${UNDO_FOLDERS[@]}"; do
        [[ -d "${root}${dir}" ]] || continue
        # what a way back that did not finish left there is no part of the folder
        ${sudo_cmd} tar -C "${root}${dir}/" --exclude=./.undo-restore -cpf "${CASA_UNDO_DIR}/${dir##*/}.tar" . || return 1
    done
    Write_Undo_At_Boot || return 1
    # The copy is on the disk before its marks: after a power cut, a mark over
    # a copy that was still in memory would put back empty archives.
    ${sudo_cmd} sync || return 1
    # the mark of a whole copy: Undo_Update puts nothing back without it
    ${sudo_cmd} touch "${CASA_UNDO_DIR}/complete" || return 1
    # an update under way: only a power cut, or a kill, leaves it behind
    ${sudo_cmd} touch "${CASA_UNDO_DIR}/running" || return 1
    ${sudo_cmd} sync
}

# What puts the copy back when the update died before onExit could: a script
# kept in the copy, with Undo_Update and what it reads, so that nothing of a
# release half copied onto / runs it. A unit runs it at the next start, before
# the services, when the power went; the unit of a detached update runs it
# with --now when the update was killed and the box kept running. Without the
# mark it does nothing. The start's unit stays; casaos-uninstall removes it.
Write_Undo_At_Boot() {
    local unit="${CASA_UNDO_ROOT}/etc/systemd/system/casaos-update-undo.service" service before="" tagged=0
    # a box that came from upstream CasaOS has no fork-release to put back
    [[ ! -f "${CASA_STATE_DIR}/fork-release" ]] || tagged=1
    {
        echo "#!/bin/bash"
        echo "# Written by the CasaOS installer: puts back the release an update cut short was replacing."
        echo 'sudo_cmd=""'
        declare -p CASA_UNDO_ROOT CASA_UNDO_DIR CASA_STATE_DIR CASA_SERVICES UNDO_FOLDERS CASAOS_UPDATE_LOG CASAOS_INSTALL_RELEASE_TAG PREVIOUS_RELEASE
        echo "UNDO_TAGGED=${tagged}"
        echo "UNDO_NOTHING_BACK=0"
        declare -f Undo_Update Previous_Release Write_Update_Failed_Marker
        cat <<'EOF'
[[ -f "${CASA_UNDO_DIR}/running" ]] || exit 0
# at start the services wait for this one, and a stop would cancel their start
UNDO_AT_BOOT=1
[[ "${1:-}" != --now ]] || UNDO_AT_BOOT=0
mkdir -p "$(dirname "${CASAOS_UPDATE_LOG}")"
{
    if ((UNDO_AT_BOOT)); then
        echo "$(date '+%F %T') An update was cut short (a power cut?): putting back the release it was replacing."
    else
        echo "$(date '+%F %T') The update was killed: putting back the release it was replacing."
    fi
    if Undo_Update; then
        ((UNDO_TAGGED)) || rm -f "${CASA_STATE_DIR}/fork-release"
        undo=put_back
    elif ((UNDO_NOTHING_BACK)); then
        echo "Nothing could be put back: the release that was being installed stays."
        undo=nothing_back
    else
        echo "Not all of it could be put back."
        undo=partly
    fi
    # for the anonymous statistics, as onExit would have said it
    Write_Update_Failed_Marker interrupted "${undo}"
    if ((!UNDO_AT_BOOT)); then
        for service in "${CASA_SERVICES[@]}"; do
            systemctl start "${service}" || true
        done
    fi
} >>"${CASAOS_UPDATE_LOG}" 2>&1
sync
# once only: a copy that could not be put back is not tried at every start
rm -f "${CASA_UNDO_DIR}/running"
EOF
    } | ${sudo_cmd} tee "${CASA_UNDO_DIR}/undo-at-boot.sh" >/dev/null || return 1
    for service in "${CASA_SERVICES[@]}"; do
        before+=" ${service}"
    done
    if Is_Artix_Dinit; then
        unit="${CASA_UNDO_ROOT}/etc/dinit.d/casaos-update-undo"
        {
            echo "# ReCasaOS (written by install.sh)"
            echo "type = scripted"
            echo "depends-on = local.target"
            # the copy and its script are gone after an update that ended well: this stays (ConditionPathExists)
            echo "command = /bin/sh -c \"[ ! -f ${CASA_UNDO_DIR}/running ] || exec /bin/bash ${CASA_UNDO_DIR}/undo-at-boot.sh\""
            echo "restart = false"
            echo "start-timeout = 3600"
            echo "after = casaos-local-storage-first"
            for service in ${before}; do
                echo "before = ${service%.service}"
            done
        } | ${sudo_cmd} tee "${unit}" >/dev/null || return 1
        ${sudo_cmd} systemctl enable casaos-update-undo.service >/dev/null 2>&1 ||
            Show 3 "casaos-update-undo could not be enabled: a power cut during this update would not be undone at the next start."
        return 0
    fi
    ${sudo_cmd} mkdir -p "${unit%/*}" || return 1
    ${sudo_cmd} tee "${unit}" >/dev/null <<EOF || return 1
[Unit]
Description=Put back the CasaOS release an update cut short was replacing
ConditionPathExists=${CASA_UNDO_DIR}/running
# its -init runs the new local storage on the settings and the databases, and mounts the merges
After=casaos-local-storage-first.service
RequiresMountsFor=${CASA_UNDO_ROOT}/etc/casaos ${CASA_UNDO_ROOT}/var/lib/casaos/db
Before=${before# }

[Service]
Type=oneshot
# a database is copied back whole, but a dead disk must not hold the start for ever
TimeoutStartSec=1h
ExecStart=/bin/bash ${CASA_UNDO_DIR}/undo-at-boot.sh

[Install]
WantedBy=multi-user.target
EOF
    ${sudo_cmd} systemctl daemon-reload >/dev/null 2>&1
    ${sudo_cmd} systemctl enable casaos-update-undo.service >/dev/null 2>&1 ||
        Show 3 "casaos-update-undo.service could not be enabled: a power cut during this update would not be undone at the next start."
}

# Puts back what Save_For_Undo kept, when an update failed after it. Every
# service is stopped first (some may run the new release; at start none runs
# yet), then the files, the settings and the databases return as they were.
# What the new release left beside them goes too: a journal next to a database
# it was not written for would be read as that database's. It runs alone in
# undo-at-boot.sh too: it calls no other function of this file.
Undo_Update() {
    local root="${CASA_UNDO_ROOT}/" service dir archive fresh file name kept failed=0
    # through sudo: the copy is root's alone
    ${sudo_cmd} test -f "${CASA_UNDO_DIR}/complete" || return 0
    echo "Putting back the release that was installed before."
    # Every archive is read out first, beside what is there and inside its
    # folder (the same disk when the folder is a link). All of them or nothing:
    # old programs on databases the new ones changed is the worst of the two,
    # so when one cannot be read out, the programs are not put back either.
    for dir in "${UNDO_FOLDERS[@]}"; do
        archive="${CASA_UNDO_DIR}/${dir##*/}.tar"
        ${sudo_cmd} test -f "${archive}" || continue
        fresh="${root}${dir}/.undo-restore"
        ${sudo_cmd} rm -rf "${fresh}"
        if ! ${sudo_cmd} mkdir -p "${fresh}" || ! ${sudo_cmd} tar -C "${fresh}" -xpf "${archive}"; then
            for dir in "${UNDO_FOLDERS[@]}"; do
                ${sudo_cmd} rm -rf "${root}${dir}/.undo-restore"
            done
            echo "${archive} could not be read out: nothing is put back. The copy stays in ${CASA_UNDO_DIR}."
            UNDO_NOTHING_BACK=1
            return 1
        fi
    done
    # only now, so that a release that is not put back keeps every one of its
    # services running, the ones it added too (onExit starts only the others).
    # At start none runs yet, and a stop would cancel the start they wait for.
    if ((!UNDO_AT_BOOT)); then
        for service in "${CASA_SERVICES[@]}"; do
            ${sudo_cmd} systemctl stop "${service}" >/dev/null 2>&1 || true
        done
    fi
    # From here one part that cannot be put back does not keep the others from
    # it. What files/ holds is copied, not files/ itself, whose mode is not the
    # one of /; -f as the installer has it, for a program that is running.
    if ! ${sudo_cmd} find "${CASA_UNDO_DIR}/files" -mindepth 1 -maxdepth 1 -exec cp -af -t "${root}" {} +; then
        echo "Its files could not all be put back. They are in ${CASA_UNDO_DIR}/files."
        failed=1
    fi
    # What the new release left beside the databases: a journal next to a
    # database it was not written for would be read as that database's. A
    # journal goes only when its database is the one that came back: one that
    # could not be put back keeps its own, and a database the new release made
    # keeps its own too.
    kept="${CASA_UNDO_DIR}/files/var/lib/casaos"
    for file in "${root}"var/lib/casaos/*.db*; do
        [[ -f "${file}" ]] || continue
        name="${file##*/}"
        ${sudo_cmd} test -e "${kept}/${name}" && continue
        ${sudo_cmd} cmp -s "${root}var/lib/casaos/${name%%.db*}.db" "${kept}/${name%%.db*}.db" && ${sudo_cmd} rm -f "${file}"
    done
    for dir in "${UNDO_FOLDERS[@]}"; do
        fresh="${root}${dir}/.undo-restore"
        if ! ${sudo_cmd} test -d "${fresh}"; then
            # a folder the update made
            [[ ! -d "${root}${dir}" ]] || ${sudo_cmd} find "${root}${dir}/" -mindepth 1 -delete
            continue
        fi
        # what is there goes, what was read out takes its place, with the folder's own mode and owner
        ${sudo_cmd} find "${root}${dir}/" -mindepth 1 -maxdepth 1 ! -name .undo-restore -exec rm -rf {} + || failed=1
        ${sudo_cmd} find "${fresh}" -mindepth 1 -maxdepth 1 -exec mv -t "${root}${dir}/" {} + || failed=1
        ${sudo_cmd} chown --reference="${fresh}" "${root}${dir}/" || failed=1
        ${sudo_cmd} chmod --reference="${fresh}" "${root}${dir}/" || failed=1
        if ! ${sudo_cmd} rmdir "${fresh}"; then
            echo "/${dir} could not all be put back. What is left of it is in ${fresh}."
            failed=1
        fi
    done
    ${sudo_cmd} systemctl daemon-reload >/dev/null 2>&1 || true
    # what was put back is on the disk before the copy goes
    ${sudo_cmd} sync
    # the copy stays when something of it could not be put back
    if ((failed)); then
        echo "The copy stays in ${CASA_UNDO_DIR}."
        return 1
    fi
    ${sudo_cmd} rm -rf "${CASA_UNDO_DIR}"
}

onExit() {
    local exit_code="$1"
    local service undo=none had_copy=0

    # left in place, it would keep every later package from starting its service
    if [[ -n "${POLICY_RC_D_ADDED}" ]]; then
        ${sudo_cmd} rm -f "${POLICY_RC_D_ADDED}"
    fi
    # what the Docker step said was only for Docker_Failure_Cause
    if [[ -n "${DOCKER_STEP_LOG:-}" ]]; then
        rm -f "${DOCKER_STEP_LOG}"
    fi

    if ((exit_code == 0)); then
        return
    fi

    set +e
    # before any service restarts: they restart on what was there before the update
    if ((INSTALL_COMPLETED == 0 && UNDO_SAVED)); then
        # (a first install keeps no copy: nothing to put back)
        ${sudo_cmd} test -f "${CASA_UNDO_DIR}/complete" && had_copy=1
        if Undo_Update; then
            ((!had_copy)) || undo=put_back
        elif ((UNDO_NOTHING_BACK)); then
            undo=nothing_back
        else
            undo=partly
        fi
        # done here: nothing is left for the next start
        ${sudo_cmd} rm -f "${CASA_UNDO_DIR}/running"
    fi

    # The copy onto / wrote this release's tag into fork-release, but the run
    # did not get through the services' check: the previous tag goes back, or
    # none when there was none, before any service restarts. The update is
    # still offered, and the core counts an automatic one as failed. Not when
    # the way back put nothing back: the new programs run, and the tag says so.
    if ((INSTALL_COMPLETED == 0 && FORK_RELEASE_REPLACED && ! UNDO_NOTHING_BACK)); then
        if [[ -n "${PREVIOUS_FORK_RELEASE}" ]]; then
            printf '%s\n' "${PREVIOUS_FORK_RELEASE}" | ${sudo_cmd} tee "${CASA_STATE_DIR}/fork-release" >/dev/null
        else
            ${sudo_cmd} rm -f "${CASA_STATE_DIR}/fork-release"
        fi
    fi

    # for the anonymous statistics: where the run stopped and what came back;
    # not after Ctrl-C (130), the person's choice and not a failure of the release
    if ((INSTALL_COMPLETED == 0 && exit_code != 130)); then
        Write_Update_Failed_Marker "${INSTALL_STAGE}" "${undo}"
    fi

    if ((INSTALL_COMPLETED == 0 && ${#STOPPED_CASA_SERVICES[@]} > 0)); then
        echo "CasaOS installation failed; restarting services that were stopped."
        for service in "${STOPPED_CASA_SERVICES[@]}"; do
            ${sudo_cmd} systemctl start "${service}" >/dev/null 2>&1 || true
        done
    fi

    if ((INSTALL_COMPLETED == 0)) && [[ -n "${DINIT_FRESH:-}" ]]; then
        Remove_Dinit_Support
    fi

    # The dashboard's update dialog waits for this line in its log.
    if ! [[ -t 1 ]]; then
        echo "CasaOS upgrade failed"
    fi
}

###############################################################################
# Helpers                                                                     #
###############################################################################

#######################################
# Custom printing function
# Globals:
#   None
# Arguments:
#   $1 0:OK   1:FAILED  2:INFO  3:NOTICE
#   message
# Returns:
#   None
#######################################

Show() {
    # OK
    if (($1 == 0)); then
        echo -e "${aCOLOUR[2]}[$COLOUR_RESET${aCOLOUR[0]}  OK  $COLOUR_RESET${aCOLOUR[2]}]$COLOUR_RESET $2${LINE_BREAK}"
    # FAILED
    elif (($1 == 1)); then
        echo -e "${aCOLOUR[2]}[$COLOUR_RESET${aCOLOUR[3]}FAILED$COLOUR_RESET${aCOLOUR[2]}]$COLOUR_RESET $2${LINE_BREAK}"
        exit 1
    # INFO
    elif (($1 == 2)); then
        echo -e "${aCOLOUR[2]}[$COLOUR_RESET${aCOLOUR[0]} INFO $COLOUR_RESET${aCOLOUR[2]}]$COLOUR_RESET $2${LINE_BREAK}"
    # NOTICE
    elif (($1 == 3)); then
        echo -e "${aCOLOUR[2]}[$COLOUR_RESET${aCOLOUR[4]}NOTICE$COLOUR_RESET${aCOLOUR[2]}]$COLOUR_RESET $2${LINE_BREAK}"
    fi
}

# An update started from the dashboard never installs Docker: it stops before it
# changes anything. An install typed by hand installs it as before.
Refuse_Docker_Install_On_Update() {
    if [[ "${CASAOS_INSTALLER_DETACHED:-0}" == "1" && ! -x "$(command -v docker)" ]]; then
        Show 1 "Docker is missing on this box: install Docker, then update ReCasaOS from a terminal."
    fi
}

Running_Under_CasaOS_Service() {
    [[ -r /proc/$$/cgroup ]] && grep -Eq '(^|/)casaos\.service($|/)' /proc/$$/cgroup
}

Detach_From_CasaOS_Service() {
    local detached_command
    local release_unit
    local update_unit

    if [[ "${CASAOS_INSTALLER_DETACHED:-0}" == "1" ]]; then
        return 0
    fi
    Running_Under_CasaOS_Service || return 0

    # Read from a pipe, there is no file to hand over, and the update would stop
    # with casaos.service: it stops here, before it changes anything, rather than
    # fetch an installer again. A file sourced by `bash -c 'source …'` has $0 bash
    # and is taken as a pipe too.
    if [[ "${BASH_SOURCE[0]}" != "$0" || ! -f "$0" ]]; then
        Show 1 "This box's ReCasaOS is too old to update itself from the dashboard: update it from a terminal with the install command."
    fi

    command -v systemd-run >/dev/null 2>&1 || Show 1 "systemd-run is required for in-app updates"
    ${sudo_cmd} install -d -m 0755 "$(dirname "${CASAOS_UPDATE_LOG}")" || Show 1 "Failed to prepare CasaOS update log directory"
    ${sudo_cmd} touch "${CASAOS_UPDATE_LOG}" || Show 1 "Failed to prepare CasaOS update log"

    # Whoever started this file may remove it once it is handed over: the unit
    # runs a copy that only root can read or change.
    ${sudo_cmd} install -d -m 0700 "$(dirname "${CASAOS_DETACHED_INSTALLER}")" || Show 1 "Failed to prepare the directory of the detached update"
    ${sudo_cmd} install -m 0700 "$0" "${CASAOS_DETACHED_INSTALLER}" || Show 1 "Failed to copy the installer for the detached update"

    release_unit=${CASAOS_INSTALL_RELEASE_TAG//./-}
    update_unit="casaos-update-${release_unit}-$(date +%s)-$$"
    printf -v detached_command 'exec >> %q 2>&1; exec /bin/bash %q' \
        "${CASAOS_UPDATE_LOG}" \
        "${CASAOS_DETACHED_INSTALLER}"

    # The detached run gets no arguments: an opt-out goes through the environment.
    local opt_out_env=()
    if ((NO_TELEMETRY)); then opt_out_env+=(--setenv=RECASAOS_TELEMETRY=0); fi
    if ((NO_MODULE_UPDATE)); then opt_out_env+=(--setenv=RECASAOS_MODULE_UPDATE=0); fi

    # ... and so it takes no --module either: say so rather than drop the modules in silence.
    if [[ -n "${MODULES_REQUESTED}" ]]; then
        local module_name module_commands=""
        for module_name in ${MODULES_REQUESTED}; do
            module_commands+=" sudo casaos module install ${module_name};"
        done
        Show 3 "The update runs detached and takes no options, so it will NOT install the modules asked for with --module (${MODULES_REQUESTED}). Once it has finished, install them from the Modules page of the dashboard, or run:${module_commands%;}"
    fi

    Show 2 "Handing the update to ${update_unit}.service..."
    if ! ${sudo_cmd} systemd-run \
        --quiet \
        --collect \
        --unit="${update_unit}" \
        --property=Type=exec \
        --setenv=CASAOS_INSTALLER_DETACHED=1 \
        --property="ExecStopPost=-/bin/bash ${CASA_UNDO_DIR}/undo-at-boot.sh --now" \
        "${opt_out_env[@]}" \
        /bin/bash -c "${detached_command}"; then
        Show 1 "Failed to detach the in-app update from casaos.service"
    fi

    exit 0
}

Warn() {
    echo -e "${aCOLOUR[3]}$1$COLOUR_RESET"
}

GreyStart() {
    echo -e "${aCOLOUR[2]}\c"
}

ColorReset() {
    echo -e "$COLOUR_RESET\c"
}

# Clear Terminal
Clear_Term() {

    # Without an input terminal, there is no point in doing this.
    [[ -t 0 ]] || return

    # Printing terminal height - 1 newlines seems to be the fastest method that is compatible with all terminal types.
    lines=$(tput lines) i newlines
    local lines

    for ((i = 1; i < ${lines% *}; i++)); do newlines+='\n'; done
    echo -ne "\e[0m$newlines\e[H"

}

# Check file exists
exist_file() {
    if [ -e "$1" ]; then
        return 1
    else
        return 2
    fi
}

###############################################################################
# FUNCTIONS                                                                   #
###############################################################################



# 1 Check Arch
Check_Arch() {
    case $UNAME_M in
    *aarch64*)
        TARGET_ARCH="arm64"
        RCLONE_ARCH="arm64"
        RCLONE_SHA256="${RCLONE_SHA256_ARM64}"
        RESTIC_ARCH="arm64"
        RESTIC_SHA256="${RESTIC_SHA256_ARM64}"
        CASAOS_APP_MANAGEMENT_SHA256="${CASAOS_APP_MANAGEMENT_SHA256_ARM64}"
        CASAOS_CORE_SHA256="${CASAOS_CORE_SHA256_ARM64}"
        CASAOS_GATEWAY_SHA256="${CASAOS_GATEWAY_SHA256_ARM64}"
        CASAOS_MESSAGE_BUS_SHA256="${CASAOS_MESSAGE_BUS_SHA256_ARM64}"
        CASAOS_USER_SERVICE_SHA256="${CASAOS_USER_SERVICE_SHA256_ARM64}"
        CASAOS_LOCAL_STORAGE_SHA256="${CASAOS_LOCAL_STORAGE_SHA256_ARM64}"
        ;;
    *64*)
        TARGET_ARCH="amd64"
        RCLONE_ARCH="amd64"
        RCLONE_SHA256="${RCLONE_SHA256_AMD64}"
        RESTIC_ARCH="amd64"
        RESTIC_SHA256="${RESTIC_SHA256_AMD64}"
        CASAOS_APP_MANAGEMENT_SHA256="${CASAOS_APP_MANAGEMENT_SHA256_AMD64}"
        CASAOS_CORE_SHA256="${CASAOS_CORE_SHA256_AMD64}"
        CASAOS_GATEWAY_SHA256="${CASAOS_GATEWAY_SHA256_AMD64}"
        CASAOS_MESSAGE_BUS_SHA256="${CASAOS_MESSAGE_BUS_SHA256_AMD64}"
        CASAOS_USER_SERVICE_SHA256="${CASAOS_USER_SERVICE_SHA256_AMD64}"
        CASAOS_LOCAL_STORAGE_SHA256="${CASAOS_LOCAL_STORAGE_SHA256_AMD64}"
        ;;
    *armv7*)
        TARGET_ARCH="arm-7"
        RCLONE_ARCH="arm-v7"
        RCLONE_SHA256="${RCLONE_SHA256_ARM7}"
        RESTIC_ARCH="arm"
        RESTIC_SHA256="${RESTIC_SHA256_ARM7}"
        CASAOS_APP_MANAGEMENT_SHA256="${CASAOS_APP_MANAGEMENT_SHA256_ARM7}"
        CASAOS_CORE_SHA256="${CASAOS_CORE_SHA256_ARM7}"
        CASAOS_GATEWAY_SHA256="${CASAOS_GATEWAY_SHA256_ARM7}"
        CASAOS_MESSAGE_BUS_SHA256="${CASAOS_MESSAGE_BUS_SHA256_ARM7}"
        CASAOS_USER_SERVICE_SHA256="${CASAOS_USER_SERVICE_SHA256_ARM7}"
        CASAOS_LOCAL_STORAGE_SHA256="${CASAOS_LOCAL_STORAGE_SHA256_ARM7}"
        ;;
    *)
        Show 1 "Aborted, unsupported or unknown architecture: $UNAME_M"
        exit 1
        ;;
    esac
    Show 0 "Your hardware architecture is : $UNAME_M"
    CASA_PACKAGES=(
        "https://github.com/ReCasaOS/CasaOS-Gateway/releases/download/${CASAOS_GATEWAY_TAG}/linux-${TARGET_ARCH}-casaos-gateway-${CASAOS_GATEWAY_TAG}.tar.gz"
"https://github.com/ReCasaOS/CasaOS-MessageBus/releases/download/${CASAOS_MESSAGE_BUS_TAG}/linux-${TARGET_ARCH}-casaos-message-bus-${CASAOS_MESSAGE_BUS_TAG}.tar.gz"
"https://github.com/ReCasaOS/CasaOS-UserService/releases/download/${CASAOS_USER_SERVICE_TAG}/linux-${TARGET_ARCH}-casaos-user-service-${CASAOS_USER_SERVICE_TAG}.tar.gz"
"https://github.com/ReCasaOS/CasaOS-LocalStorage/releases/download/${CASAOS_LOCAL_STORAGE_TAG}/linux-${TARGET_ARCH}-casaos-local-storage-${CASAOS_LOCAL_STORAGE_TAG}.tar.gz"
"https://github.com/ReCasaOS/CasaOS-AppManagement/releases/download/${CASAOS_APP_MANAGEMENT_TAG}/linux-${TARGET_ARCH}-casaos-app-management-${CASAOS_APP_MANAGEMENT_TAG}.tar.gz"
"https://github.com/ReCasaOS/CasaOS/releases/download/${CASAOS_TAG}/linux-${TARGET_ARCH}-${CASAOS_CORE_PACKAGE_FILE_PREFIX}.tar.gz"
"https://github.com/ReCasaOS/CasaOS-UI/releases/download/${CASAOS_UI_TAG}/linux-all-casaos-${CASAOS_UI_TAG}.tar.gz"
"${CASAOS_RELEASE_BASE_URL}/linux-all-appstore-${CASAOS_APPSTORE_TAG}.tar.gz"
"${CASAOS_RELEASE_BASE_URL}/${CASAOS_COMPAT_OVERLAY_FILE}"
    )
}

# PACKAGE LIST OF CASAOS (make sure the services are in the right order)
CASA_SERVICES=(
    "casaos-gateway.service"
"casaos-message-bus.service"
"casaos-user-service.service"
"casaos-local-storage.service"
"casaos-app-management.service"
"rclone.service"
"casaos.service"  # must be the last one so update from UI can work
)

# The host products and NAS appliances ossupport.go (the core) names, among the
# ones this installer treats: the first whose marker exists, or nothing.
# Raspberry Pi OS, Armbian and DietPi are not looked for here.
Distribution_Variant() {
    local v p
    for v in         "proxmox /usr/bin/pveversion /etc/pve"         "openmediavault /etc/openmediavault /usr/sbin/omv-confdbadm"         "proxmox_backup /usr/sbin/proxmox-backup-manager"         "proxmox_mail /usr/bin/pmgversion"         "truenas /usr/bin/middlewared /usr/lib/python3/dist-packages/middlewared"; do
        for p in ${v#* }; do
            if [[ -e "${PREFIX}${p}" ]]; then
                echo "${v%% *}"
                return 0
            fi
        done
    done
}

# Red Hat family with dnf (Rocky, AlmaLinux, Fedora, CentOS, RHEL).
Is_RHEL_Family() {
    command -v dnf >/dev/null 2>&1 && [[ " ${ID:-} ${ID_LIKE:-} " == *" rhel "* || " ${ID:-} ${ID_LIKE:-} " == *" fedora "* ]]
}

Is_Rocky_Or_Alma() {
    [[ "${ID:-}" == rocky || "${ID:-}" == almalinux ]]
}

###############################################################################
# Artix with dinit                                                           #
###############################################################################

# The one system without systemd that ReCasaOS installs on. What it asks of systemd goes to two
# scripts over dinitctl, and each of its services has a dinit description written here.
Is_Artix_Dinit() {
    [[ "${ID:-}" == artix ]] && [[ "$(cat "${PREFIX}/proc/1/comm" 2>/dev/null)" == dinit ]]
}

readonly DINIT_SERVICES=(casaos-gateway casaos-message-bus casaos-user-service casaos-local-storage casaos-local-storage-first casaos-app-management casaos rclone casaos-wsdd casaos-update-undo)

# Only what carries one of these lines is ever written over or removed.
Is_Our_Dinit_File() {
    grep -qE '^# ReCasaOS|over dinitctl|transient dinit service' "$1" 2>/dev/null
}

# Writes stdin to $1 with mode $2, whole or not at all.
Put_Dinit_File() {
    ${sudo_cmd} tee "$1.new" >/dev/null && ${sudo_cmd} chmod "$2" "$1.new" && ${sudo_cmd} mv -f "$1.new" "$1"
}

# The dinit descriptions of the services, in the folder $1.
Write_Dinit_Services() {
    local dir="$1" failed=0
    Write_Dinit_Service() {
        local name="$1"
        if [[ -e "${dir}/${name}" ]] && ! Is_Our_Dinit_File "${dir}/${name}"; then
            Show 3 "${dir}/${name} is not ReCasaOS's: it is left as it is."
            return 0
        fi
        {
            echo "# ReCasaOS (written by install.sh)"
            printf '%s\n' "${@:2}"
            echo "logfile = /var/log/dinit/${name}.log"
        } | Put_Dinit_File "${dir}/${name}" 0644 || failed=1
    }
    local keep=("restart = true" "restart-delay = 5" "restart-limit-count = 0")
    Write_Dinit_Service casaos-gateway "type = process" "command = /usr/bin/casaos-gateway" "${keep[@]}" "after = network.target"
    Write_Dinit_Service casaos-message-bus "type = process" "command = /usr/bin/casaos-message-bus -c /etc/casaos/message-bus.conf" "${keep[@]}" "after = casaos-gateway"
    Write_Dinit_Service casaos-user-service "type = process" "command = /usr/bin/casaos-user-service -c /etc/casaos/user-service.conf" "${keep[@]}" "after = casaos-message-bus"
    # signal-process-only (KillMode=process): the mergerfs process of /DATA is started from here
    Write_Dinit_Service casaos-local-storage "type = process" "command = /usr/bin/casaos-local-storage -c /etc/casaos/local-storage.conf" "options = signal-process-only" "${keep[@]}" "after = casaos-gateway" "after = casaos-message-bus"
    Write_Dinit_Service casaos-local-storage-first "type = scripted" "command = /bin/sh -c \"/usr/bin/casaos-local-storage -init && exit 0; dinitctl is-started dockerd || dinitctl stop --pin --no-wait dockerd; echo 'ReCasaOS: the storage could not be mounted, so Docker is not started. Once it is repaired, restart the box, or: dinitctl unpin dockerd && dinitctl start casaos-local-storage-first && dinitctl start dockerd'; exit 1\"" "options = signal-process-only" "restart = false" "start-timeout = 300" "depends-on = local.target" "before = dockerd"
    Write_Dinit_Service casaos-app-management "type = process" "command = /usr/bin/casaos-app-management -c /etc/casaos/app-management.conf" "${keep[@]}" "after = dockerd" "after = casaos-message-bus"
    Write_Dinit_Service casaos "type = process" "command = /usr/bin/casaos -c /etc/casaos/casaos.conf" "${keep[@]}" "after = casaos-gateway" "after = casaos-message-bus" "after = rclone"
    Write_Dinit_Service rclone "type = process" "command = /bin/sh -c \"mkdir -p /var/run/rclone && rm -f /var/run/rclone/rclone.sock && exec /usr/bin/rclone rcd --rc-addr unix:///var/run/rclone/rclone.sock --rc-no-auth --rc-allow-origin '*'\"" "${keep[@]}" "depends-on = local.target"
    Write_Dinit_Service casaos-wsdd "type = process" "command = /bin/bash /usr/share/casaos/shell/smb-discovery.sh" "run-as = nobody" "${keep[@]}" "depends-on = smbd"
    ((failed == 0))
}

# systemctl and systemd-run, into the folder $1.
Write_Dinit_Compat() {
    local dir="$1"
    Put_Dinit_File "${dir}/systemctl" 0755 <<'DINIT_SYSTEMCTL'
#!/bin/bash
# The part of systemctl that ReCasaOS calls, over dinitctl. For Artix with dinit only, where no
# systemctl exists: never install it over systemd's. Anything not listed below fails, so a
# feature that needs real systemd reports an error instead of believing it worked.

dirs=(/etc/dinit.d /run/dinit.d /usr/local/lib/dinit.d /usr/lib/dinit.d)
boot=/etc/dinit.d/boot.d

die() { echo "systemctl: $1" >&2; exit "${2:-1}"; }

# systemd unit name -> dinit service name. A socket has no dinit counterpart: empty.
name() {
    case "$1" in
    *.socket) echo ;;
    *.timer | *.mount | *.target | *.path | *.slice | *.scope) return 1 ;;
    docker | docker.service) echo dockerd ;;
    smb | smb.service) echo smbd ;;
    nmb | nmb.service) echo nmbd ;;
    *) basename "${1%.service}" ;;
    esac
}

file() {
    local d
    for d in "${dirs[@]}"; do
        # name@arg is read from the file "name"
        [[ -f "$d/$1" ]] && { echo "$d/$1"; return; }
        [[ -f "$d/${1%%@*}" ]] && { echo "$d/${1%%@*}"; return; }
    done
    return 1
}

state() {
    local out
    out=$(dinitctl status "$1" 2>/dev/null) || { echo inactive; return; }
    case "$out" in
    *"State: STARTED"*) echo active ;;
    *"State: STARTING"*) echo activating ;;
    *"State: STOPPING"*) echo deactivating ;;
    *"could not be launched"* | *"exited - status "[1-9]* | *"signal "* | *"start failed"*) echo failed ;;
    *) echo inactive ;;
    esac
}

now='' nowait='' property='' value='' units=() verb=''
while (($#)); do
    case "$1" in
    --now) now=1 ;;
    --no-block) nowait=--no-wait ;;
    --value) value=1 ;;
    --property=*) property=${1#*=} ;;
    -p) property=$2 && shift ;;
    --quiet | -q) quiet=1 ;;
    --force | --no-ask-password | --no-pager | --no-legend | --plain | --full) ;;
    -*) die "option $1 is not supported without systemd" ;;
    *) if [[ -z $verb ]]; then verb=$1; else units+=("$1"); fi ;;
    esac
    shift
done

start() {
    file "$1" >/dev/null || { echo "systemctl: unit $1 not found" >&2; return 5; }
    dinitctl --quiet start $nowait "$1"
}

stop() {
    file "$1" >/dev/null || { echo "systemctl: unit $1 not found" >&2; return 5; }
    # --force: like systemd, stopping a service stops the ones that depend on it
    dinitctl --quiet stop --force $nowait "$1"
}

# Enabling is the link alone: dinitctl's own enable would also start the service.
enable() {
    local f
    f=$(file "$1") || { echo "systemctl: unit $1 not found" >&2; return 1; }
    mkdir -p "$boot" && ln -sfn "$f" "$boot/$1"
}

status=0
each() {
    local u n
    ((${#units[@]})) || die "$verb needs a unit"
    for u in "${units[@]}"; do
        n=$(name "$u") || die "$u is not supported without systemd"
        [[ -z $n ]] && continue
        "$@" "$n" || status=$?
    done
}

case "$verb" in
start) each start ;;
stop) each stop ;;
restart)
    restart() {
        if [[ $(state "$1") == active ]]; then
            dinitctl --quiet restart --force $nowait "$1"
        else
            start "$1"
        fi
    }
    each restart
    ;;
enable)
    on() { enable "$1" && { [[ -z $now ]] || start "$1"; }; }
    each on
    ;;
disable)
    off() {
        rm -f "$boot/$1" || return
        [[ -z $now ]] || ! file "$1" >/dev/null || stop "$1"
    }
    each off
    ;;
is-active)
    status=3
    for u in "${units[@]}"; do
        n=$(name "$u") || n=
        s=inactive
        [[ -z $n ]] || s=$(state "$n")
        [[ $s == active ]] && status=0
        [[ -n ${quiet:-} ]] || echo "$s"
    done
    ;;
is-enabled)
    n=$(name "${units[0]:-}") || n=
    if [[ -n $n && -L "$boot/$n" ]]; then
        s=enabled
    elif [[ -n $n ]] && file "$n" >/dev/null; then
        s=disabled status=1
    else
        s=not-found status=1
    fi
    [[ -n ${quiet:-} ]] || echo "$s"
    ;;
show)
    u=${units[0]:-}
    n=$(name "$u") || n=
    load=not-found active=inactive
    if [[ -n $n ]] && file "$n" >/dev/null; then
        load=loaded active=$(state "$n")
    fi
    case "$property" in
    LoadState) out=$load ;;
    ActiveState) out=$active ;;
    *) die "show: property '$property' is not supported without systemd" ;;
    esac
    [[ -n $value ]] && echo "$out" || echo "$property=$out"
    ;;
list-unit-files)
    status=1
    declare -A seen
    ((${#units[@]})) || units=('*')
    for d in "${dirs[@]}"; do
        # the transient units of systemd-run are not unit files of the box
        [[ $d != /run/dinit.d ]] || continue
        for f in "$d"/*; do
            [[ -f $f ]] || continue
            n=${f##*/}
            case "$n" in
            dockerd) u=docker.service ;;
            *) u=$n.service ;;
            esac
            [[ -z ${seen[$u]:-} ]] || continue
            for pattern in "${units[@]}"; do
                # shellcheck disable=SC2053 # the pattern is meant to glob
                if [[ $u == $pattern ]]; then
                    seen[$u]=1 status=0
                    [[ -L "$boot/$n" ]] && echo "$u enabled" || echo "$u disabled"
                    break
                fi
            done
        done
    done
    ;;
daemon-reload)
    # dinit keeps a loaded description until told otherwise, so a changed file needs this.
    while read -r n; do
        dinitctl reload "$n" >/dev/null 2>&1
    done < <(dinitctl list 2>/dev/null | sed -E 's/^\[.*\] ([^ ]+).*/\1/')
    ;;
reload)
    # only Samba reads its files again on a signal; systemd reloads what says how to
    hup() {
        [[ $1 == smbd || $1 == nmbd ]] || die "reload of $1 is not supported without systemd"
        dinitctl --quiet signal HUP "$1"
    }
    each hup
    ;;
reset-failed) ;;
reboot | poweroff | halt) exec "$verb" ;;
*) die "'$verb' is not supported without systemd" ;;
esac
exit "$status"
DINIT_SYSTEMCTL
    Put_Dinit_File "${dir}/systemd-run" 0755 <<'DINIT_SYSTEMD_RUN'
#!/bin/bash
# The part of systemd-run that ReCasaOS uses to hand a job (the update of the dashboard) to a
# process of its own, over a transient dinit service. For Artix with dinit only: never install it
# over systemd's. An option or a property it does not know is refused before anything is made, so
# a job that needs a real systemd limit or hook never runs without it.

dir=/run/dinit.d
scripts=/run/casaos-transient

die() { echo "systemd-run: $1" >&2; exit 1; }

unit='' nowait='' env=()
while (($#)); do
    case "$1" in
    --unit=*) unit=${1#*=} ;;
    --setenv=*=*) env+=("${1#*=}") ;;
    --no-block) nowait=--no-wait ;;
    --quiet | --collect | --description=* | --property=Type=exec) ;;
    --) shift && break ;;
    -*) die "option $1 is not supported without systemd" ;;
    *) break ;;
    esac
    shift
done

unit=${unit%.service}
[[ $unit =~ ^[A-Za-z0-9_][A-Za-z0-9:_.-]*$ ]] || die "--unit=$unit is not a name of a unit"
(($#)) || die "no command"
command -v "$1" >/dev/null || die "failed to find executable $1"

# never over a service of the box, never beside a run of the same name
for d in /etc/dinit.d /usr/local/lib/dinit.d /usr/lib/dinit.d; do
    [[ ! -e "$d/$unit" ]] || die "unit $unit.service already exists"
done
if status=$(dinitctl status "$unit" 2>/dev/null); then
    [[ $status == *"State: STOPPED"* ]] || die "unit $unit.service was already loaded"
    dinitctl --quiet unload "$unit" || die "the last run of $unit.service could not be unloaded"
fi

mkdir -p "$dir" "$scripts" && chmod 700 "$scripts" || die "cannot write in /run"

script="$scripts/$unit.sh"
(
    umask 077
    {
        echo 'cd /'
        for pair in "${env[@]}"; do
            printf 'export %q\n' "$pair"
        done
        printf '%q ' "$@"
        echo
        # --collect: the unit is gone once its command has ended
        echo 'status=$?'
        printf 'rm -f -- %q %q\n' "$dir/$unit" "$script"
        echo 'exit $status'
    } >"$script"
) || die "cannot write $script"

{
    echo 'type = process'
    echo "command = /bin/bash $script"
    echo 'restart = false'
    [[ ! -d /var/log/dinit ]] || echo "logfile = /var/log/dinit/$unit.log"
} >"$dir/$unit" || die "cannot write $dir/$unit"

exec dinitctl --quiet start $nowait "$unit"
DINIT_SYSTEMD_RUN
    [[ -x "${dir}/systemctl" && -x "${dir}/systemd-run" ]]
}

Install_Dinit_Support() {
    local bin="${PREFIX}/usr/bin" tool name
    # never over a systemctl or a systemd-run that is not one of these two
    for tool in systemctl systemd-run; do
        if [[ -e "${bin}/${tool}" ]] && ! Is_Our_Dinit_File "${bin}/${tool}"; then
            Show 1 "${bin}/${tool} is already there and is not ReCasaOS's: nothing was changed."
        fi
    done
    ${sudo_cmd} mkdir -p "${bin}" "${PREFIX}/etc/dinit.d/boot.d" "${PREFIX}/var/log/dinit"
    if [[ "$(Previous_Release)" == new ]]; then DINIT_FRESH=1; fi
    # on an update what is there stays until Save_For_Undo has copied it
    DINIT_UNDO=(usr/bin/systemctl usr/bin/systemd-run)
    for name in "${DINIT_SERVICES[@]}"; do
        if Is_Our_Dinit_File "${PREFIX}/etc/dinit.d/${name}"; then DINIT_UNDO+=("etc/dinit.d/${name}"); fi
    done
    if [[ ! -x "${bin}/systemctl" || ! -x "${bin}/systemd-run" ]]; then
        Write_Dinit_Compat "${bin}" || Show 1 "Failed to install systemctl and systemd-run for dinit"
    fi
    Show 3 "Artix with dinit: merged storage and USB auto-mount are not available (mergerfs and udevil are not packaged), and neither are the updates of system packages, of Docker, the optional modules and the upgrade of the system."
}

# This release's scripts and descriptions, once the copy of the old ones is taken.
Write_Dinit_Files() {
    Write_Dinit_Compat "${PREFIX}/usr/bin" || Show 1 "Failed to install systemctl and systemd-run for dinit"
    Write_Dinit_Services "${PREFIX}/etc/dinit.d" || Show 1 "Failed to write the dinit services"
}

# A first install that failed leaves nothing of the above behind.
Remove_Dinit_Support() {
    local name file
    echo "Removing what was written for dinit."
    for name in "${DINIT_SERVICES[@]}"; do
        file="${PREFIX}/etc/dinit.d/${name}"
        Is_Our_Dinit_File "${file}" || continue
        ${sudo_cmd} systemctl disable --now "${name}" >/dev/null 2>&1
        ${sudo_cmd} rm -f "${file}" "${PREFIX}/etc/dinit.d/boot.d/${name}"
    done
    for file in "${PREFIX}/usr/bin/systemctl" "${PREFIX}/usr/bin/systemd-run"; do
        if Is_Our_Dinit_File "${file}"; then ${sudo_cmd} rm -f "${file}"; fi
    done
}

# The services of Samba, Avahi and Docker that Artix packages apart.
Install_Dinit_Packages() {
    Install_Artix_Packages samba samba-dinit avahi avahi-dinit
    # Artix ships no smb.conf, and smbd does not start without one; CasaOS writes its own over it
    [[ -e "${PREFIX}/etc/samba/smb.conf" ]] || echo '[global]' | ${sudo_cmd} tee "${PREFIX}/etc/samba/smb.conf" >/dev/null
}

# Only what is missing, so that an update asks nothing of the mirrors.
Install_Artix_Packages() {
    pacman -Q "$@" >/dev/null 2>&1 && return 0
    ${sudo_cmd} pacman --noconfirm --needed -S "$@" ||
        Show 1 "pacman could not install $*: its message is above. Run 'sudo pacman -Syu', then this installer again."
}

# get.docker.com does not know Artix. dinit answers as soon as dockerd is launched.
Install_Docker_Dinit() {
    local i
    Install_Artix_Packages docker docker-dinit
    ${sudo_cmd} systemctl enable --now docker || Show 1 "Docker could not be started: see /var/log/dinit/dockerd.log."
    for ((i = 0; i < 30; i++)); do
        ${sudo_cmd} docker version >/dev/null 2>&1 && return 0
        sleep 1
    done
}

# The services ship their setup, migration and cleanup scripts for Arch; os-release of Artix names
# no ID_LIKE, so each needs a folder of its own name.
Link_Artix_Scripts() {
    local dir
    for dir in "$1"/scripts/*/service.d/* "$1"/sysroot/usr/share/casaos/cleanup/service.d/*; do
        if [[ -d "${dir}/arch" && ! -e "${dir}/artix" ]]; then
            ${sudo_cmd} ln -s arch "${dir}/artix"
        fi
    done
}

# 2 Check Distribution
Check_Distribution() {
    sType=0
    notice=""
    local variant refusal="" name="${DIST}" base="" rhel_major="" rhel_known=0
    variant="$(Distribution_Variant)"
    case "${variant}" in
    proxmox)
        if [[ "${ALLOW_PROXMOX_HOST:-0}" != 1 ]]; then
            refusal="This is a Proxmox VE host: Docker on the host cuts the network of its virtual machines and containers. Install ReCasaOS in a Debian or Ubuntu virtual machine on it, or pass --allow-proxmox-host."
        else
            Show 3 "This is a Proxmox VE host: Docker on the host cuts the network of its virtual machines and containers. Going on because of --allow-proxmox-host."
        fi
        ;;
    proxmox_backup | proxmox_mail)
        refusal="This is a Proxmox appliance (Backup Server or Mail Gateway). Install ReCasaOS on a separate Debian or Ubuntu machine."
        ;;
    truenas)
        refusal="This is TrueNAS SCALE, which locks apt and runs its own apps. Install ReCasaOS on a separate Debian or Ubuntu machine."
        ;;
    openmediavault)
        Show 3 "This is OpenMediaVault, which manages samba itself: its shares and those of ReCasaOS may conflict."
        ;;
    esac
    if [[ "${ID:-}" == devuan ]]; then
        refusal="Devuan runs without systemd, which every ReCasaOS service needs."
    fi
    if [[ "${ID:-}" == artix ]] && ! Is_Artix_Dinit; then
        refusal="ReCasaOS installs on Artix with dinit only: this one runs another init."
    fi
    if Is_Rocky_Or_Alma; then
        rhel_major="${VERSION_ID:-}"
        rhel_major="${rhel_major%%.*}"
        case "${rhel_major}" in
        9 | 10) rhel_known=1 ;;
        [0-8]) refusal="Rocky Linux and AlmaLinux 8 and older are not supported: ReCasaOS needs release 9 or 10." ;;
        esac
    fi
    if [[ -n "${refusal}" ]]; then
        if [[ "$(Previous_Release)" == new ]]; then
            Show 1 "${refusal}"
            exit 1
        fi
        Show 3 "${refusal} Updating the existing installation anyway."
    fi
    if [[ "${ID:-}" == raspbian ]]; then
        Show 3 "Docker 28 is the last Docker for Raspberry Pi OS 32-bit: this box will not get Docker 29. Raspberry Pi OS 64-bit keeps it updated."
    fi
    case "${ID:-}" in
    debian | ubuntu | raspbian) ;;
    *)
        if [[ -n "${UBUNTU_CODENAME:-}" ]]; then
            base="Ubuntu ${UBUNTU_CODENAME}"
        elif [[ -n "${DEBIAN_CODENAME:-}" ]]; then
            base="Debian ${DEBIAN_CODENAME}"
        fi
        if [[ -n "${base}" ]]; then name="${PRETTY_NAME:-${ID}} (based on ${base})"; fi
        ;;
    esac
    case $LSB_DIST in
    *debian*) ;;

    *ubuntu*) ;;

    *raspbian*) ;;

    *openwrt*)
        Show 1 "Aborted, OpenWrt cannot be installed using this script."
        exit 1
        ;;
    *alpine*)
        Show 1 "Aborted, Alpine installation is not yet supported."
        exit 1
        ;;
    *trisquel*) ;;

    *)
        # An 8 or older Rocky/Alma was refused above (an existing install goes on): no second notice.
        if ! Is_Rocky_Or_Alma || [[ ${rhel_known} == 0 && -z "${refusal}" ]]; then
            sType=3
            notice="We have not tested it on this system and it may fail to install."
        fi
        ;;
    esac
    Show ${sType} "Your Linux Distribution is : ${name} ${notice}"
    if [[ ${rhel_known} == 1 ]]; then
        Show 2 "On Rocky Linux and AlmaLinux, ReCasaOS runs without modules, without Docker and system updates from the dashboard, without system upgrades and without USB auto-mount: see the README."
    fi

    if [[ ${sType} == 1 ]]; then
        select yn in "Yes" "No"; do
            case $yn in
            [yY][eE][sS] | [yY])
                Show 0 "Distribution check has been ignored."
                break
                ;;
            [nN][oO] | [nN])
                Show 1 "Already exited the installation."
                exit 1
                ;;
            esac
        done < /dev/tty # < /dev/tty is used to read the input from the terminal
    fi
}

# 3 Check OS
Check_OS() {
    if [[ $UNAME_U == *Linux* ]]; then
        Show 0 "Your System is : $UNAME_U"
    else
        Show 1 "This script is only for Linux."
        exit 1
    fi
}

# 4 Check Memory
Check_Memory() {
    if [[ "${PHYSICAL_MEMORY}" -lt "${MINIMUM_MEMORY}" ]]; then
        Show 1 "requires atleast 400MB physical memory."
        exit 1
    fi
    Show 0 "Memory capacity check passed."
}

# Whether there is a terminal to ask on: a run started by the dashboard's update has none.
Can_Ask() {
    { : </dev/tty; } 2>/dev/null
}

# 5 Check Disk
Check_Disk() {
    if [[ "${FREE_DISK_GB}" -lt "${MINIMUM_DISK_SIZE_GB}" ]]; then
        # the question below reads the terminal: with none, the script stopped there without a word
        if ! Can_Ask; then
            # nobody to ask, and nothing is changed yet: under 1GB an update would stop halfway, its services down
            if [[ "${FREE_DISK_GB}" -lt 1 ]]; then
                Show 1 "Less than 1GB of free disk space. Free some room, then run this again."
            fi
            Show 3 "Recommended free disk space is greater than ${MINIMUM_DISK_SIZE_GB}GB, current free disk space is ${FREE_DISK_GB}GB. There is no terminal to ask on: going on."
            return
        fi
        echo -e "${aCOLOUR[4]}Recommended free disk space is greater than ${MINIMUM_DISK_SIZE_GB}GB, Current free disk space is ${aCOLOUR[3]}${FREE_DISK_GB}GB${COLOUR_RESET}${aCOLOUR[4]}.\nContinue installation?${COLOUR_RESET}"
        select yn in "Yes" "No"; do
            case $yn in
            [yY][eE][sS] | [yY])
                Show 0 "Disk capacity check has been ignored."
                break
                ;;
            [nN][oO] | [nN])
                Show 1 "Already exited the installation."
                exit 1
                ;;
            esac
        done < /dev/tty  # < /dev/tty is used to read the input from the terminal
    else
        Show 0 "Disk capacity check passed."
    fi
}

# Check Port Use
Check_Port() {
    TCPListeningnum=$(${sudo_cmd} netstat -an | grep ":$1 " | awk '$1 == "tcp" && $NF == "LISTEN" {print $0}' | wc -l)
    UDPListeningnum=$(${sudo_cmd} netstat -an | grep ":$1 " | awk '$1 == "udp" && $NF == "0.0.0.0:*" {print $0}' | wc -l)
    ((Listeningnum = TCPListeningnum + UDPListeningnum))
    if [[ $Listeningnum == 0 ]]; then
        echo "0"
    else
        echo "1"
    fi
}

# Get an available port
Get_Port() {
    CurrentPort=$(${sudo_cmd} cat ${CASA_CONF_PATH} | grep HttpPort | awk '{print $3}')
    if [[ $CurrentPort == "$Port" ]]; then
        for PORT in {80..65536}; do
            if [[ $(Check_Port "$PORT") == 0 ]]; then
                Port=$PORT
                break
            fi
        done
    else
        Port=$CurrentPort
    fi
}

# Update package

# Refreshing the package lists is best effort.
#
# Every repository this host happens to have configured gets a vote here, and this
# script runs under `set -e`: one of them being unreachable, or serving a Release
# file whose Valid-Until has passed because the mirror stopped updating, used to end
# the whole upgrade with `CasaOS upgrade failed` and nothing else touched. None of
# those repositories belong to CasaOS. The packages needed below are already present
# on any host that is upgrading rather than installing, and Install_Depends says so
# plainly, naming the package, if one really is missing.
Update_Package_Resource() {
    Show 2 "Updating package manager..."
    GreyStart
    # no database at all (never synced): without one pacman installs nothing. A synced one is left
    # as it is, since a refresh without an upgrade is not supported
    if Is_Artix_Dinit && ! pacman -Si docker >/dev/null 2>&1; then
        ${sudo_cmd} pacman -Sy --noconfirm || Show 3 "Could not fetch the package databases."
    fi
    local refreshed=0
    if [ -x "$(command -v apk)" ]; then
        ${sudo_cmd} apk update || refreshed=$?
    elif [ -x "$(command -v apt-get)" ]; then
        # bounded where timeout exists; apt-get answers its TERM and leaves its lists
        # as they were, and what follows is the same as for any refresh that failed
        if [ -x "$(command -v timeout)" ]; then
            ${sudo_cmd} timeout "${APT_UPDATE_TIMEOUT}" apt-get update -qq || refreshed=$?
        else
            ${sudo_cmd} apt-get update -qq || refreshed=$?
        fi
    elif [ -x "$(command -v dnf)" ]; then
        ${sudo_cmd} dnf check-update || refreshed=$?
        # 100 is "updates are available", not a failure
        if ((refreshed == 100)); then refreshed=0; fi
    elif [ -x "$(command -v zypper)" ]; then
        ${sudo_cmd} zypper update || refreshed=$?
    elif [ -x "$(command -v yum)" ]; then
        ${sudo_cmd} yum update || refreshed=$?
    fi
    ColorReset

    if ((refreshed == 124)); then
        Show 3 "apt did not finish refreshing the package lists in ${APT_UPDATE_TIMEOUT} seconds (a mirror that does not answer). Continuing with the lists this host already has."
        return 0
    fi
    if ((refreshed != 0)); then
        Show 3 "Could not refresh the package lists (exit ${refreshed}). Continuing with the lists this host already has; a repository of its own being stale is not a reason to stop upgrading CasaOS."
        return 0
    fi

    Show 0 "Update package manager complete."
}

# A dependency apt could not install. One cause is not the host's to mend by
# retrying: a repository that still publishes its index but no longer serves the
# files it lists, which apt reports as "404 Not Found" and which is what a release
# out of support looks like. Debian 11 is that today (its security repository
# lists ntfs-3g 2017.3.23AR.3-4+deb11u5 and has deleted it), and the fix is known:
# take that repository from archive.debian.org. It is the owner's sources, so the
# installer changes them only for that cause, seen in apt's own words, and only
# when told to or when the owner says yes on the terminal. Any other failure, on
# any system, gets the explanation and no change.

# Whether an answer typed at the prompt is a yes.
Answer_Is_Yes() {
    [[ "$1" == [yY] || "$1" == [yY][eE][sS] ]]
}

# Whether the owner agrees to that change: the option or the variable said so in
# advance, or they answer yes. A run with no terminal to ask on (the in-app update,
# output going to a log) never asks, and so never changes the sources.
Debian_Archive_Agreed() {
    local package="$1" answer=""
    if ((DEBIAN_ARCHIVE)); then return 0; fi
    # a terminal that can be written to and read from, not only a stdout that is one
    [[ -t 1 ]] && { : </dev/tty; } 2>/dev/null || return 1
    {
        echo -e "Debian 11 is out of support: its security repository lists packages it no longer serves, so \e[33m$package \e[0mcannot be downloaded (apt said 404 Not Found)."
        echo "Point apt at Debian's archive for that repository now? The first copy of ${APT_SOURCES_LIST} is kept as ${APT_SOURCES_LIST}.recasaos.bak."
        printf 'Change it? [y/N] '
    } >/dev/tty
    read -r -t 120 answer </dev/tty || return 1
    Answer_Is_Yes "${answer}"
}

# Take the security repository from the archive, keeping the first copy of the
# file. False when the file has no such repository line to move, or a step fails;
# true when the sources were moved, whether or not every repository then refreshed:
# the retry of the install is what decides.
Use_Debian_Archive() {
    grep -Eq '^[[:space:]]*deb(-src)?[[:space:]].*//(deb|security)\.debian\.org/debian-security' "${APT_SOURCES_LIST}" 2>/dev/null || return 1
    [[ -e "${APT_SOURCES_LIST}.recasaos.bak" ]] || ${sudo_cmd} cp -p "${APT_SOURCES_LIST}" "${APT_SOURCES_LIST}.recasaos.bak" || return 1
    ${sudo_cmd} sed -i -E 's#//(deb|security)\.debian\.org/debian-security#//archive.debian.org/debian-security#' "${APT_SOURCES_LIST}" || return 1
    Show 2 "apt now takes Debian's security updates from archive.debian.org; the first copy of the file is ${APT_SOURCES_LIST}.recasaos.bak."
    ${sudo_cmd} apt-get update -qq || Show 3 "Some repositories could not be refreshed; trying the install anyway."
    return 0
}

Package_Install_Failed() {
    local package="$1" why="" cause_is_404=0 tried=0
    ColorReset
    if [[ "${ID:-}" == debian && "${VERSION_ID:-}" == 11 ]]; then
        # look at what apt says for this package, not at the system's age: a lock,
        # a full disk or a network failure is not this and must not move the sources
        why="$(${sudo_cmd} apt-get -y -qq --download-only install "$package" --no-upgrade 2>&1)" || true
        if grep -Eq '404 +Not Found' <<<"${why}"; then cause_is_404=1; fi
    fi
    if ((cause_is_404)); then
        if Debian_Archive_Agreed "$package" && Use_Debian_Archive; then
            if ${sudo_cmd} apt-get -y -qq install "$package" --no-upgrade; then
                return 0
            fi
            tried=1
        fi
        if ((tried)); then
            Show 3 "apt now takes Debian's security updates from archive.debian.org, but \e[33m$package \e[0mstill could not be installed: its message is above."
        else
            Show 3 "Debian 11 is out of support. Its security repository still lists packages it no longer serves, so apt cannot download \e[33m$package \e[0m(the 404 Not Found above)."
            Show 3 "Point apt at Debian's archive for that repository, keeping a copy of the file, then run this installer again:"
            echo "           sudo sed -i.recasaos.bak -E 's#//(deb|security)\.debian\.org/debian-security#//archive.debian.org/debian-security#' /etc/apt/sources.list${LINE_BREAK}"
            echo "           sudo apt-get update${LINE_BREAK}"
            Show 3 "Or run it again with the option and it does that for you: curl -fsSL https://github.com/ReCasaOS/CasaOS-Install/releases/latest/download/install.sh | sudo bash -s -- --use-debian-archive. Or move this machine to Debian 12 or newer, which is still supported."
        fi
    else
        Show 3 "apt could not install \e[33m$package \e[0m: its message is above. If it says 404 Not Found, a repository of this system lists packages it no longer serves, which is what a release out of support looks like. Move to a supported release, or point apt at the distribution's archive, then run this installer again."
    fi
    Show 1 "Dependency \e[33m$package \e[0mcould not be installed."
}

# EPEL, the extra repository of Rocky Linux and AlmaLinux: ntfs-3g comes from it.
Enable_EPEL() {
    if rpm -q epel-release >/dev/null 2>&1; then
        return 0
    fi
    GreyStart
    ${sudo_cmd} dnf install -y epel-release || Show 1 "Could not enable EPEL, the extra repository of this family (ntfs-3g comes from it)."
    ColorReset
    Show 0 "EPEL, the extra repository of this family, is now enabled: ntfs-3g, snapraid and wsdd come from it."
}

# mergerfs on Rocky Linux and AlmaLinux: neither the system nor EPEL has it, so
# the rpm of its own project, pinned to a digest. One already there that is the
# same or newer is left alone.
Install_Mergerfs_Rpm() {
    local el="${VERSION_ID%%.*}" machine arch sum installed file url unpack
    installed="$(rpm -q --qf '%{VERSION}' mergerfs 2>/dev/null)" || installed=""
    if [[ -n "${installed}" && "$(printf '%s\n%s\n' "${installed}" "${MERGERFS_TAG}" | sort -V | tail -n 1)" == "${installed}" ]]; then
        return 0
    fi

    machine="$(uname -m)"
    case "${machine}" in
    x86_64) arch="x86_64" ;;
    aarch64) arch="aarch64" ;;
    *) Show 1 "mergerfs has no package for this architecture (${machine}) on this system." ;;
    esac
    case "${el}-${arch}" in
    9-x86_64) sum="${MERGERFS_SHA256_EL9_X86_64}" ;;
    9-aarch64) sum="${MERGERFS_SHA256_EL9_AARCH64}" ;;
    10-x86_64) sum="${MERGERFS_SHA256_EL10_X86_64}" ;;
    10-aarch64) sum="${MERGERFS_SHA256_EL10_AARCH64}" ;;
    *) Show 1 "mergerfs has no package for this system (version ${VERSION_ID:-unknown})." ;;
    esac

    # this runs before the dependencies: wget, the first of them, may not be here yet
    command -v curl >/dev/null 2>&1 || command -v wget >/dev/null 2>&1 ||
        Show 1 "Neither curl nor wget is here to download mergerfs: install one of them and run this installer again."

    file="mergerfs-${MERGERFS_TAG}-1.el${el}.${arch}.rpm"
    url="${CASA_DOWNLOAD_DOMAIN}trapexit/mergerfs/releases/download/${MERGERFS_TAG}/${file}"
    unpack="$(mktemp -d)" || Show 1 "Failed to create a temporary directory for mergerfs"

    Show 2 "Downloading mergerfs ${MERGERFS_TAG}..."
    GreyStart
    if command -v curl >/dev/null 2>&1; then
        ${sudo_cmd} curl -fsSL ${CURL_OPTS} --retry 5 --retry-delay 10 -o "${unpack}/${file}" "${url}" || Show 1 "Failed to download mergerfs"
    else
        ${sudo_cmd} wget ${WGET_OPTS} ${WGET_PROGRESS} -O "${unpack}/${file}" "${url}" || Show 1 "Failed to download mergerfs"
    fi
    ColorReset

    pushd "${unpack}" >/dev/null
    Verify_Fork_Package "${file}" "${sum}"
    GreyStart
    ${sudo_cmd} dnf install -y "${unpack}/${file}" || Show 1 "Failed to install mergerfs"
    ColorReset
    popd >/dev/null
    ${sudo_cmd} rm -rf "${unpack}"

    Show 0 "mergerfs ${MERGERFS_TAG} installed."
}

# Install depends package
Install_Depends() {
    # udevil has no package on the Red Hat family
    if Is_RHEL_Family; then
        Show 3 "USB drives are not mounted by themselves on this system: udevil is not packaged for it."
    fi
    for ((i = 0; i < ${#CASA_DEPANDS_COMMAND[@]}; i++)); do
        cmd=${CASA_DEPANDS_COMMAND[i]}
        if [[ "$cmd" == udevil ]] && Is_RHEL_Family; then continue; fi
        if [[ "$cmd" == udevil || "$cmd" == mount.mergerfs ]] && Is_Artix_Dinit; then continue; fi
        if [[ ! -x $(${sudo_cmd} which "$cmd") ]]; then
            packagesNeeded=${CASA_DEPANDS_PACKAGE[i]}
            Show 2 "Install the necessary dependencies: \e[33m$packagesNeeded \e[0m"
            GreyStart
            if [ -x "$(command -v apk)" ]; then
                ${sudo_cmd} apk add --no-cache "$packagesNeeded"
            elif [ -x "$(command -v apt-get)" ]; then
                ${sudo_cmd} apt-get -y -qq install "$packagesNeeded" --no-upgrade || Package_Install_Failed "$packagesNeeded"
            elif [ -x "$(command -v dnf)" ]; then
                ${sudo_cmd} dnf install -y "$packagesNeeded" || Show 1 "dnf could not install ${packagesNeeded}: its message is above. On Rocky Linux and AlmaLinux, ntfs-3g comes from EPEL (sudo dnf install epel-release)."
            elif [ -x "$(command -v zypper)" ]; then
                ${sudo_cmd} zypper install "$packagesNeeded"
            elif [ -x "$(command -v yum)" ]; then
                ${sudo_cmd} yum install -y "$packagesNeeded"
            elif [ -x "$(command -v pacman)" ]; then
                if Is_Artix_Dinit; then
                    ${sudo_cmd} pacman --noconfirm --needed -S "$packagesNeeded"
                else
                    ${sudo_cmd} pacman -S "$packagesNeeded"
                fi
            elif [ -x "$(command -v paru)" ]; then
                ${sudo_cmd} paru -S "$packagesNeeded"
            else
                Show 1 "Package manager not found. You must manually install: \e[33m$packagesNeeded \e[0m"
            fi
            ColorReset
        fi
    done
}

Check_Dependency_Installation() {
    for ((i = 0; i < ${#CASA_DEPANDS_COMMAND[@]}; i++)); do
        cmd=${CASA_DEPANDS_COMMAND[i]}
        if [[ "$cmd" == udevil ]] && Is_RHEL_Family; then continue; fi
        if [[ "$cmd" == udevil || "$cmd" == mount.mergerfs ]] && Is_Artix_Dinit; then continue; fi
        if [[ ! -x $(${sudo_cmd} which "$cmd") ]]; then
            packagesNeeded=${CASA_DEPANDS_PACKAGE[i]}
            Show 1 "Dependency \e[33m$packagesNeeded \e[0m installation failed, please try again manually!"
            exit 1
        fi
    done
}

Install_Optional_SMB_Discovery_Package() {
    local package_name="$1"
    local command_name="$2"
    local label="${3:-SMB discovery}"
    local install_status=0

    if [[ -x "$(command -v "${command_name}" 2>/dev/null)" ]]; then
        return 0
    fi

    Show 2 "Install optional ${label} dependency: \e[33m${package_name}\e[0m"
    GreyStart
    if command -v apk >/dev/null 2>&1; then
        ${sudo_cmd} apk add --no-cache "${package_name}" || install_status=$?
    elif command -v apt-get >/dev/null 2>&1; then
        ${sudo_cmd} apt-get -y -qq install "${package_name}" --no-upgrade || install_status=$?
    elif command -v dnf >/dev/null 2>&1; then
        ${sudo_cmd} dnf install -y "${package_name}" || install_status=$?
    elif command -v zypper >/dev/null 2>&1; then
        ${sudo_cmd} zypper --non-interactive install "${package_name}" || install_status=$?
    elif command -v yum >/dev/null 2>&1; then
        ${sudo_cmd} yum install -y "${package_name}" || install_status=$?
    elif command -v pacman >/dev/null 2>&1; then
        ${sudo_cmd} pacman --noconfirm --needed -S "${package_name}" || install_status=$?
    elif command -v paru >/dev/null 2>&1; then
        ${sudo_cmd} paru --noconfirm --needed -S "${package_name}" || install_status=$?
    else
        install_status=1
    fi
    ColorReset

    if ((install_status != 0)) || [[ ! -x "$(command -v "${command_name}" 2>/dev/null)" ]]; then
        return 1
    fi
    Show 0 "Optional ${label} dependency ${package_name} installed."
}

Install_SMB_Discovery_Depends() {
    local avahi_package

    if command -v apt-get >/dev/null 2>&1; then
        avahi_package="avahi-daemon"
    elif command -v apk >/dev/null 2>&1 || command -v dnf >/dev/null 2>&1 || \
        command -v zypper >/dev/null 2>&1 || command -v yum >/dev/null 2>&1 || \
        command -v pacman >/dev/null 2>&1 || command -v paru >/dev/null 2>&1; then
        avahi_package="avahi"
    else
        Show 3 "No supported package manager found for optional SMB discovery dependencies."
        return 0
    fi

    Install_Optional_SMB_Discovery_Package "${avahi_package}" "avahi-daemon" ||
        Show 3 "Optional SMB discovery dependency ${avahi_package} is unavailable; continuing without avahi-daemon."

    # Windows discovery: wsdd, or wsdd2 where wsdd cannot be installed (Debian 13).
    # Never wsdd2 first: Debian 14 has wsdd again and no wsdd2.
    [[ -x "$(command -v wsdd2 2>/dev/null)" ]] ||
        Install_Optional_SMB_Discovery_Package wsdd wsdd ||
        Install_Optional_SMB_Discovery_Package wsdd2 wsdd2 ||
        Show 3 "Optional SMB discovery dependency wsdd (or wsdd2) is unavailable; continuing without Windows discovery."
}

# Check Docker running
# Docker is running, or is started: three starts at most, then the install stops.
Check_Docker_Running() {
    local i
    for ((i = 1; i <= 3; i++)); do
        sleep 3
        if [[ "$(${sudo_cmd} systemctl is-active docker)" == active ]]; then
            return 0
        fi
        Show 2 "Docker is not running: starting it..."
        ${sudo_cmd} systemctl start docker || true
    done
    sleep 3
    if [[ "$(${sudo_cmd} systemctl is-active docker)" == active ]]; then
        return 0
    fi
    INSTALL_CAUSE=docker_not_running
    Show 1 "Docker does not stay running. See 'sudo systemctl status docker', then run this installer again."
}

# Waits, ten minutes at most, while another package manager runs: on a machine just
# started, unattended-upgrades holds dpkg's lock, and Docker's install would fail on it
# at once. Without pgrep nothing is waited for.
Wait_For_Package_Manager() {
    local waited=0
    # unattended-upgrade by its command line: unattended-upgrade-shutdown, which Ubuntu
    # keeps running at all times, has the same process name, cut to 15 characters
    while pgrep -x 'apt|apt-get|dpkg' >/dev/null 2>&1 || pgrep -f 'bin/unattended-upgrade( |$)' >/dev/null 2>&1; do
        if ((waited == 0)); then
            Show 2 "Waiting for another package manager to finish (apt, dpkg or unattended-upgrades)..."
        fi
        if ((waited >= 600)); then
            Show 3 "Another package manager is still running after 10 minutes: going on."
            return 0
        fi
        sleep 5
        waited=$((waited + 5))
    done
}

# Runs a command of the Docker step with its output shown and kept in DOCKER_STEP_LOG.
Run_Logged() {
    (
        set -o pipefail
        "$@" 2>&1 | tee -a "${DOCKER_STEP_LOG:-/dev/null}"
    )
}

# The cause of a failed package download, a word, from wget's exit status ($1): wget
# names its failures by status, so no message is read. Else download_other.
Download_Failure_Cause() {
    case "$1" in
    3) echo download_disk ;;
    4) echo download_network ;;
    5) echo download_tls ;;
    8) echo download_http ;;
    *) echo download_other ;;
    esac
}

# The cause of a failed Docker install, a word, from what apt, curl or get.docker.com
# said ($1, a log): the first that matches, in this order, else other.
Docker_Failure_Cause() {
    local log="$1"
    [[ -r "${log}" ]] || { echo other; return 0; }
    if grep -qiE 'Could not get lock|Unable to acquire the dpkg frontend lock|Unable to lock the administration directory' "${log}"; then
        echo dpkg_locked
    elif grep -qiE 'dpkg was interrupted' "${log}"; then
        echo dpkg_interrupted
    elif grep -qiE 'Unsupported distribution' "${log}"; then
        echo distribution_refused
    elif grep -qiE "Unable to locate package docker-ce|Package 'docker-ce' has no installation candidate" "${log}"; then
        echo docker_not_packaged
    elif grep -qiE 'download\.docker\.com.*(Could not connect|Failed to connect|timed out|Connection refused|unreachable)|(Could not connect|Failed to connect)[^:]* to download\.docker\.com' "${log}"; then
        echo docker_repo_unreachable
    elif grep -qiE 'Could not resolve|Temporary failure resolving|Name or service not known' "${log}"; then
        echo no_network
    elif grep -qiE 'does not have a Release file|NO_PUBKEY|is not signed|404 +Not Found|Release file .* is not valid' "${log}"; then
        echo apt_source_error
    elif grep -qiE 'held broken packages|Unmet dependencies' "${log}"; then
        echo apt_dependencies
    else
        echo other
    fi
}

# Ends the install on a Docker install that failed, with the cause named (INSTALL_CAUSE)
# and what to do about it.
Docker_Install_Failed() {
    [[ -n "${INSTALL_CAUSE:-}" ]] || INSTALL_CAUSE="$(Docker_Failure_Cause "${DOCKER_STEP_LOG:-}")"
    local why
    case "${INSTALL_CAUSE}" in
    dpkg_locked) why="another package manager holds dpkg's lock (apt, unattended-upgrades). Wait for it to finish, or restart the machine" ;;
    dpkg_interrupted) why="an earlier package installation was interrupted. Run 'sudo dpkg --configure -a'" ;;
    distribution_refused) why="get.docker.com does not support this distribution. Install Docker by hand (docs.docker.com/engine/install)" ;;
    docker_not_packaged) why="Docker's repository has no package for this release of the system. Install Docker by hand, or use a release Docker supports" ;;
    docker_repo_unreachable) why="download.docker.com could not be reached. Check this machine's network (a proxy, a firewall)" ;;
    no_network) why="names could not be resolved (no network, or no DNS). Check this machine's network" ;;
    apt_source_error) why="a package repository of this machine answered an error (above). Fix or remove it in /etc/apt/sources.list.d" ;;
    apt_dependencies) why="apt could not satisfy Docker's dependencies (above). Fix the packages it holds back" ;;
    *) why="the messages above say why. Fix that" ;;
    esac
    Show 1 "Docker could not be installed: ${why}, then run this installer again."
}

# A root that is itself an overlay (FriendlyElec images, some live systems): Docker
# cannot make its own overlay layers on it, and a pull ends at "failed to convert
# whiteout file ... operation not permitted". Said before Docker is installed or used;
# the install goes on, as Docker's folder may be put elsewhere afterwards.
Warn_Docker_On_Overlay() {
    local dir=/var/lib/docker
    [[ -d "${dir}" ]] || dir=/var/lib
    if [[ "$(stat -f -c %T "${dir}" 2>/dev/null)" == overlay* ]]; then
        Show 3 "${dir} is on an overlay file system: Docker cannot unpack images there, and apps will fail to install.
Put /var/lib/docker on a real disk (ext4, a partition of its own), or turn the overlay root off as this system's maker documents, then run this installer again."
    fi
}

#Check Docker Installed and version
Check_Docker_Install() {
    if Is_Artix_Dinit; then Install_Docker_Dinit; fi
    if [[ -x "$(command -v docker)" ]]; then
        # Under set -e a failing command substitution ends the script on its own line,
        # so the question is asked in an if: a docker on the PATH whose daemon does not
        # answer is said plainly, and nothing is reinstalled over it. On the RHEL family
        # the kernel modules of the running kernel are tried first, as at the final check.
        if ! Docker_Version=$(${sudo_cmd} docker version --format '{{.Server.Version}}' 2>/dev/null) &&
            ! { Is_RHEL_Family && Fix_Kernel_Modules_Extra && Docker_Version=$(${sudo_cmd} docker version --format '{{.Server.Version}}' 2>/dev/null); }; then
            INSTALL_CAUSE=docker_not_answering
            Show 1 "Docker is installed but does not answer. Start it (sudo systemctl start docker) and run this installer again."
        elif [[ ${Docker_Version%%.*} -lt "${MINIMUM_DOCKER_VERSION}" ]]; then
            INSTALL_CAUSE=docker_too_old
            Show 1 "Recommended minimum Docker version is \e[33m${MINIMUM_DOCKER_VERSION}.xx.xx\e[0m,\nCurrent Docker version is \e[33m${Docker_Version}\e[0m,\nPlease uninstall current Docker and rerun the CasaOS installation script."
            exit 1
        else
            Show 0 "Current Docker version is ${Docker_Version}."
        fi
    else
        Install_Docker
    fi
}

# Docker's packages conflict with podman and runc on the RHEL family: said, and
# nothing is removed. Returns when there is no such conflict.
Docker_Blocked_By_Podman() {
    if Is_RHEL_Family && { rpm -q podman >/dev/null 2>&1 || rpm -q runc >/dev/null 2>&1; }; then
        INSTALL_CAUSE=podman_conflict
        Show 1 "Docker could not be installed. If podman or runc is what stands in its way, remove them (sudo dnf remove podman runc), then run this installer again."
    fi
    return 0
}

# Docker pulled in kernel-modules-extra of the newest kernel of the repository, not
# of the running one: netfilter is missing until a restart. Installs the modules of
# the running kernel and restarts Docker. Returns 1, changing nothing, when that is
# not the situation; the machine itself is never restarted here.
Fix_Kernel_Modules_Extra() {
    local kernel
    kernel="$(uname -r)"
    if rpm -q "kernel-modules-extra-${kernel}" >/dev/null 2>&1 || ! rpm -q kernel-modules-extra >/dev/null 2>&1; then
        return 1
    fi
    if ! ${sudo_cmd} dnf install -y "kernel-modules-extra-${kernel}"; then
        Show 1 "Docker cannot start: the kernel modules it needs are installed for another kernel than the one running, and those of the running kernel could not be installed. Restart the machine, then run this installer again."
    fi
    ${sudo_cmd} systemctl restart docker
}

# Check Docker installed
Check_Docker_Install_Final() {
    INSTALL_STAGE=docker_answer
    if [[ -x "$(command -v docker)" ]]; then
        # asked in an if for the reason given at Check_Docker_Install; and a Docker
        # that does not answer straight after it was installed is said, not installed
        # again by the function that installs it
        if ! Docker_Version=$(${sudo_cmd} docker version --format '{{.Server.Version}}' 2>/dev/null) &&
            ! { Is_RHEL_Family && Fix_Kernel_Modules_Extra && Docker_Version=$(${sudo_cmd} docker version --format '{{.Server.Version}}' 2>/dev/null); }; then
            INSTALL_CAUSE=docker_not_answering
            Show 1 "Docker was installed but does not answer. See 'sudo systemctl status docker', then run this installer again."
        elif [[ ${Docker_Version%%.*} -lt "${MINIMUM_DOCKER_VERSION}" ]]; then
            INSTALL_CAUSE=docker_too_old
            Show 1 "Recommended minimum Docker version is \e[33m${MINIMUM_DOCKER_VERSION}.xx.xx\e[0m,\nCurrent Docker version is \e[33m${Docker_Version}\e[0m,\nPlease uninstall current Docker and rerun the CasaOS installation script."
            exit 1
        else
            Show 0 "Current Docker version is ${Docker_Version}."
            Check_Docker_Running
        fi
    else
        Docker_Blocked_By_Podman
        INSTALL_CAUSE=docker_missing_after_install
        Show 1 "Installation failed, please run 'curl -fsSL https://get.docker.com | bash' and rerun the CasaOS installation script."
        exit 1
    fi
}

# The Debian or Ubuntu release a derivative is built on, as "<distro> <codename>",
# for Docker's apt source: the derivative's own codename is not in Docker's repository.
Docker_Base_Repo() {
    if [[ " ${ID_LIKE:-} " == *" ubuntu "* && -n "${UBUNTU_CODENAME:-}" ]]; then
        echo "ubuntu ${UBUNTU_CODENAME}"
    elif [[ " ${ID_LIKE:-} " == *" debian "* ]]; then
        local codename="${DEBIAN_CODENAME:-}"
        if [[ -z "${codename}" && "${ID:-}" == linuxmint ]]; then
            case "${VERSION_ID:-}" in
            6) codename=bookworm ;;
            7) codename=trixie ;;
            esac
        fi
        [[ -n "${codename}" ]] || return 1
        echo "debian ${codename}"
    else
        return 1
    fi
}

# Docker's repository is added by hand on derivatives: get.docker.com guesses the base from lsb_release -u,
# else from /etc/debian_version, and on an Ubuntu base that second guess installs Debian packages.
Install_Docker_From_Repo() {
    local distro="$1" codename="$2" f active reuse="" stale=""
    ${sudo_cmd} install -d -m 0755 "${PREFIX}/etc/apt/keyrings" "${PREFIX}/etc/apt/sources.list.d" || return $?
    # Only active lines of sources.list, *.list and *.sources count (not comments, not *.save backups).
    # shortcut: a .sources file is judged as a whole, not stanza by stanza; split it if one file ever mixes repositories.
    for f in "${PREFIX}/etc/apt/sources.list" "${PREFIX}/etc/apt/sources.list.d/"*.list "${PREFIX}/etc/apt/sources.list.d/"*.sources; do
        [[ -f "${f}" ]] || continue
        active="$(sed 's/#.*//' "${f}")"
        grep -q 'download\.docker\.com' <<<"${active}" || continue
        if [[ "${f}" == *.sources ]]; then
            grep -Eq "^[[:space:]]*URIs:.*download\.docker\.com/linux/${distro}([/[:space:]]|$)" <<<"${active}" &&
                grep -Eq "^[[:space:]]*Suites:.*[[:space:]]${codename}([[:space:]]|$)" <<<"${active}" && reuse=1
        else
            grep -Eq "download\.docker\.com/linux/${distro}[[:space:]]+${codename}([[:space:]]|$)" <<<"${active}" && reuse=1
        fi
        stale="${stale:-${f}}"
    done
    if [[ -z "${reuse}" && -n "${stale}" ]]; then
        INSTALL_CAUSE=docker_source_conflict
        Show 1 "${stale} points apt at another Docker repository; this system needs ${distro} ${codename}: remove that line and run this installer again."
        return 1
    fi
    if [[ -z "${reuse}" ]]; then
        Run_Logged ${sudo_cmd} curl -fsSL "https://download.docker.com/linux/${distro}/gpg" -o "${PREFIX}/etc/apt/keyrings/docker.asc" || return $?
        ${sudo_cmd} chmod a+r "${PREFIX}/etc/apt/keyrings/docker.asc" || return $?
        ${sudo_cmd} tee "${PREFIX}/etc/apt/sources.list.d/docker.sources" >/dev/null <<EOT || return $?
Types: deb
URIs: https://download.docker.com/linux/${distro}
Suites: ${codename}
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOT
    fi
    # as at the refresh of the package lists: one source of the box's own that answers an
    # error does not stop the install, only Docker's packages missing does
    if ! Run_Logged ${sudo_cmd} apt-get update; then
        Show 3 "apt could not refresh every package list (see above): installing Docker with the lists it has."
    fi
    Run_Logged ${sudo_cmd} apt-get -y -qq -o DPkg::Lock::Timeout=300 install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
}

#Install Docker
Install_Docker() {
    INSTALL_STAGE=docker_install
    Show 2 "Install the necessary dependencies: \e[33mDocker \e[0m"
    if ! Is_RHEL_Family && [[ ! -d "${PREFIX}/etc/apt/sources.list.d" ]]; then
        ${sudo_cmd} mkdir -p "${PREFIX}/etc/apt/sources.list.d"
    fi
    local docker_status=0 base
    DOCKER_STEP_LOG="$(mktemp)"
    Is_RHEL_Family || Wait_For_Package_Manager
    GreyStart
    if [[ " ubuntu debian " == *" ${ID:-} "* && -n "${VERSION_CODENAME:-}" ]]; then
        # Docker's repository, as below for the derivatives: get.docker.com runs apt
        # strictly, and one source of the box's own that answers an error stops it
        Install_Docker_From_Repo "${ID}" "${VERSION_CODENAME}" || docker_status=$?
    elif [[ ! " ubuntu debian raspbian " == *" ${ID:-} "* && ( " ${ID_LIKE:-} " == *" ubuntu "* || " ${ID_LIKE:-} " == *" debian "* ) ]]; then
        if base="$(Docker_Base_Repo)"; then
            Show 2 "Docker from Docker's repository for ${base% *} ${base#* } (this system is based on it)"
            Install_Docker_From_Repo ${base} || docker_status=$?
        elif [[ " ${ID_LIKE:-} " == *" ubuntu "* ]]; then
            ColorReset
            INSTALL_CAUSE=no_base_release
            Show 1 "This system is based on Debian or Ubuntu but its os-release names no base release (UBUNTU_CODENAME or DEBIAN_CODENAME): install Docker by hand, then run this installer again."
            exit 1
        else
            # Debian only: get.docker.com's fallback to /etc/debian_version gives the right repository
            Run_Get_Docker || docker_status=$?
        fi
    else
        Run_Get_Docker || docker_status=$?
    fi
    ColorReset
    if [[ ${docker_status} -ne 0 ]]; then
        Docker_Blocked_By_Podman
        Docker_Install_Failed
    else
        Check_Docker_Install_Final
    fi
}

# get.docker.com, with what it says kept for Docker_Failure_Cause (Raspberry Pi OS 32-bit,
# the RHEL family, a Debian derivative with no base release named).
Run_Get_Docker() {
    (
        set -o pipefail
        { ${sudo_cmd} curl -fsSL https://get.docker.com | bash; } 2>&1 | tee -a "${DOCKER_STEP_LOG:-/dev/null}"
    )
}

###############################################################################
# Rclone & other components                                                  #
###############################################################################

# Install rclone at the pinned version, from its own release, verified.
#
# This used to run rclone.org's install script, which installs whatever is
# current that day, while Install_Rclone below compared the installed version
# against a fixed "v1.61.1" that the script never installed. So a fresh box got
# the current release, and every upgrade after that found a version other than
# the one it named, deleted the binary out from under the running daemon, and
# downloaded the current one again. The pin is real now, and the archive is
# checked against a digest written in at release time like every other package.
Install_rclone_from_source() {
  local archive="rclone-${RCLONE_TAG}-linux-${RCLONE_ARCH}.zip"
  local url="${CASA_DOWNLOAD_DOMAIN}rclone/rclone/releases/download/${RCLONE_TAG}/${archive}"
  local unpack
  unpack="$(mktemp -d)" || Show 1 "Failed to create a temporary directory for rclone"

  Show 2 "Downloading rclone ${RCLONE_TAG}..."
  GreyStart
  ${sudo_cmd} wget ${WGET_OPTS} ${WGET_PROGRESS} -O "${unpack}/${archive}" "${url}" || Show 1 "Failed to download rclone"
  ColorReset

  pushd "${unpack}" >/dev/null
  Verify_Fork_Package "${archive}" "${RCLONE_SHA256}"
  ${sudo_cmd} unzip -q -o -j "${archive}" "rclone-${RCLONE_TAG}-linux-${RCLONE_ARCH}/rclone" -d . || Show 1 "Failed to extract rclone"
  ${sudo_cmd} install -m 0755 -o root -g root rclone "${PREFIX}/usr/bin/rclone" || Show 1 "Failed to install rclone"
  popd >/dev/null
  ${sudo_cmd} rm -rf "${unpack}"

  Show 0 "rclone ${RCLONE_TAG} installed."
}

Install_Rclone() {
  Show 2 "Install the necessary dependencies: Rclone"
  if [[ -x "$(command -v rclone)" ]]; then
    version=$(rclone --version 2>>errors | head -n 1)
    target_version="rclone ${RCLONE_TAG}"
    rclone1="${PREFIX}/usr/share/man/man1/rclone.1.gz"
    if [[ -e "${PREFIX}/etc/casaos/keep-rclone" ]]; then
      # the box's owner runs their own build (a fork): never swapped for the pinned one
      Show 2 "Keeping your rclone (${PREFIX}/etc/casaos/keep-rclone exists): $version."
    elif [ "$version" != "$target_version" ]; then
      Show 3 "Will change rclone from $version to $target_version."
      rclone_path=$(command -v rclone)
      # the new one first: a download that fails ends the install with the old rclone still there
      Install_rclone_from_source
      # then the old one, when it is another file than the new (-ef: /bin may be a link to /usr/bin)
      if [[ ! "${rclone_path}" -ef "${PREFIX}/usr/bin/rclone" ]]; then
        ${sudo_cmd} rm -rf "${rclone_path}"
      fi
      if [[ -f "$rclone1" ]]; then
        ${sudo_cmd} rm -rf "$rclone1"
      fi
    else
      Show 2 "Target version already installed."
    fi
  else
    Install_rclone_from_source
  fi
  ${sudo_cmd} systemctl enable rclone || Show 3 "Service rclone does not exist."
}

# Install restic at the pinned version, from its own release, verified.
#
# restic is what a backup destination is switched to when it should keep a
# repository instead of stamped copies. It is optional: a box that cannot get it
# still installs, and the switch answers that restic is not installed. A digest
# that does not match is not optional, and ends the install like any package's.
Install_restic_from_source() {
  local version="${RESTIC_TAG#v}"
  local archive="restic_${version}_linux_${RESTIC_ARCH}.bz2"
  local url="${CASA_DOWNLOAD_DOMAIN}restic/restic/releases/download/${RESTIC_TAG}/${archive}"
  local unpack
  unpack="$(mktemp -d)" || {
    Show 3 "Failed to create a temporary directory for restic; skipping it."
    return 0
  }

  Show 2 "Downloading restic ${RESTIC_TAG}..."
  GreyStart
  if ! ${sudo_cmd} wget ${WGET_OPTS} ${WGET_PROGRESS} -O "${unpack}/${archive}" "${url}"; then
    ColorReset
    ${sudo_cmd} rm -rf "${unpack}"
    Show 3 "Failed to download restic; skipping it."
    return 0
  fi
  ColorReset

  pushd "${unpack}" >/dev/null
  Verify_Fork_Package "${archive}" "${RESTIC_SHA256}"
  if ${sudo_cmd} bunzip2 -f "${archive}" && ${sudo_cmd} install -m 0755 -o root -g root "restic_${version}_linux_${RESTIC_ARCH}" "${PREFIX}/usr/bin/restic"; then
    Show 0 "restic ${RESTIC_TAG} installed."
  else
    Show 3 "Failed to install restic; skipping it."
  fi
  popd >/dev/null
  ${sudo_cmd} rm -rf "${unpack}"
}

Install_Restic() {
  Show 2 "Install the optional backup tool: restic"
  if [[ -x "$(command -v restic)" ]] && [[ "$(restic version 2>>errors | head -n 1)" == "restic ${RESTIC_TAG#v} "* ]]; then
    Show 2 "Target version already installed."
    return 0
  fi

  Install_restic_from_source
}

# Install tailscale, which the Fleet runs over when it goes through a relay: the
# core starts tailscaled when this box joins a fleet and stops it when it leaves.
# It is optional: a box that cannot get it still installs, and the Fleet answers
# that tailscale is not installed. Most systems do not ship it, so Tailscale's own
# repository is added then, signed by its key, and taken away again if it does not
# answer: a source that fails would fail every later apt-get update of the host.
# tailscaled is never started: on apt a policy-rc.d keeps the package from starting
# it, and it is left stopped and disabled. A tailscale or a tailnet that is already
# here (the host's CLI, a snap, a container on the host's network) is left exactly
# as it is: it may be the owner's own network, or this box's fleet.
Install_Tailscale() {
    local status=0 pm=yum os="${ID:-}" codename="${VERSION_CODENAME:-}" added=() p key=""
    local keyring=/usr/share/keyrings/tailscale-archive-keyring.gpg
    local list="${PREFIX}/etc/apt/sources.list.d/tailscale.list"
    local repo="${PREFIX}/etc/yum.repos.d/tailscale.repo"
    local url="https://pkgs.tailscale.com/stable/fedora/tailscale.repo"
    local rcd="${PREFIX}/usr/sbin/policy-rc.d"
    local fetch=(curl -fsSL --proto '=https' --tlsv1.2 --connect-timeout 15 --max-time 60)
    local paused="${list}.casaos-paused" line="" now="${UBUNTU_CODENAME:-${VERSION_CODENAME:-}}"
    local ours='^(deb( \[[^]]*\])? https://pkgs\.tailscale\.com/stable/([a-z]+)) ([a-z]+) main$'

    # An upgrade of the system by a core before v0.4.144 put Tailscale's source aside and never
    # put it back: it is written again for the release the box is on now. A file that names that
    # release is aside on purpose (an upgrade that has not turned the system yet), and one that
    # is not the line this installer writes is the owner's: both stay. So does everything while
    # an upgrade is open (the core's flag), for an installer run by hand in the middle of one.
    if [[ -n "${now}" && -e "${paused}" && ! -e "${list}" && ! -e "${PREFIX}/var/lib/casaos/os-upgrade/busy" ]]; then
        line="$(cat "${paused}" 2>/dev/null)" || line=""
        if [[ "${line}" =~ ${ours} && "${BASH_REMATCH[4]}" != "${now}" ]] &&
            "${fetch[@]}" -o /dev/null "https://pkgs.tailscale.com/stable/${BASH_REMATCH[3]}/dists/${now}/InRelease"; then
            if echo "${BASH_REMATCH[1]} ${now} main" | ${sudo_cmd} tee "${list}" >/dev/null && ${sudo_cmd} rm -f "${paused}"; then
                Show 0 "tailscale's package source, put aside by an upgrade of the system, is back for ${now}."
            fi
        fi
    fi

    if [[ -x "$(command -v tailscale)" ]]; then
        return 0
    fi
    for p in /run/tailscale /var/lib/tailscale /snap/bin/tailscale; do
        if [[ -e "${PREFIX}${p}" ]]; then return 0; fi
    done
    if command -v ip >/dev/null 2>&1 && ip link show tailscale0 >/dev/null 2>&1; then
        return 0
    fi
    if command -v systemctl >/dev/null 2>&1 &&
        systemctl list-unit-files --no-legend tailscaled.service 'snap.tailscale.*' 2>/dev/null | grep -q tailscale; then
        return 0
    fi
    Show 2 "Install the optional private network of the Fleet: tailscale"
    GreyStart
    if command -v apt-get >/dev/null 2>&1; then
        if ! apt-cache show tailscale >/dev/null 2>&1; then
            [[ -z "${UBUNTU_CODENAME:-}" ]] || os=ubuntu codename="${UBUNTU_CODENAME}"
            for p in "${PREFIX}${keyring}" "${list}"; do
                [[ -e "${p}" ]] || added+=("${p}")
            done
            # through a file of its own and install: the umask must not keep _apt from reading it
            {
                key="$(mktemp)" &&
                    ${sudo_cmd} "${fetch[@]}" -o "${key}" "https://pkgs.tailscale.com/stable/${os}/${codename}.noarmor.gpg" &&
                    ${sudo_cmd} install -m 0644 -o root -g root "${key}" "${PREFIX}${keyring}" &&
                    echo "deb [signed-by=${keyring}] https://pkgs.tailscale.com/stable/${os} ${codename} main" | ${sudo_cmd} tee "${list}" >/dev/null &&
                    ${sudo_cmd} timeout "${APT_UPDATE_TIMEOUT}" apt-get update -qq -o Dir::Etc::sourcelist="${list}" -o Dir::Etc::sourceparts=- -o APT::Get::List-Cleanup=0
            } || status=$?
            if [[ -n "${key}" ]]; then ${sudo_cmd} rm -f "${key}"; fi
        fi
        if ((status == 0)); then
            # the package's postinst would start tailscaled; 101 is "not allowed" (invoke-rc.d)
            if [[ ! -e "${rcd}" ]]; then
                POLICY_RC_D_ADDED="${rcd}"
                { printf '#!/bin/sh\nexit 101\n' | ${sudo_cmd} tee "${rcd}" >/dev/null && ${sudo_cmd} chmod 0755 "${rcd}"; } || true
            fi
            ${sudo_cmd} apt-get -y -qq install tailscale --no-upgrade || status=$?
            if [[ -n "${POLICY_RC_D_ADDED}" ]]; then
                ${sudo_cmd} rm -f "${POLICY_RC_D_ADDED}"
                POLICY_RC_D_ADDED=""
            fi
        fi
    elif command -v dnf >/dev/null 2>&1 || command -v yum >/dev/null 2>&1; then
        # the rpm does not start tailscaled (its %post only applies the presets)
        if command -v dnf >/dev/null 2>&1; then pm=dnf; fi
        if ! ${sudo_cmd} "${pm}" install -y tailscale; then
            # the RHEL one for the systems built from it (CentOS, Rocky, AlmaLinux...)
            [[ "${os}" == fedora ]] || url="https://pkgs.tailscale.com/stable/rhel/${VERSION_ID%%.*}/tailscale.repo"
            [[ -e "${repo}" ]] || added=("${repo}")
            { ${sudo_cmd} "${fetch[@]}" -o "${repo}" "${url}" && ${sudo_cmd} "${pm}" install -y tailscale; } || status=$?
        fi
    elif command -v zypper >/dev/null 2>&1; then
        ${sudo_cmd} zypper --non-interactive install tailscale || status=$?
    elif command -v pacman >/dev/null 2>&1; then
        ${sudo_cmd} pacman --noconfirm --needed -S tailscale || status=$?
        if ((status == 0)) && Is_Artix_Dinit; then
            ${sudo_cmd} pacman --noconfirm --needed -S tailscale-dinit || status=$?
        fi
    else
        status=1
    fi
    ColorReset

    if ((status != 0)) || [[ ! -x "$(command -v tailscale)" ]]; then
        if ((${#added[@]})); then ${sudo_cmd} rm -f "${added[@]}"; fi
        Show 3 "tailscale could not be installed; continuing without it. The Fleet cannot run over a relay on this box until it is (https://tailscale.com/download/linux)."
        return 0
    fi
    # no systemd (a container) has no tailscaled to stop
    ${sudo_cmd} systemctl disable --now tailscaled >/dev/null 2>&1 || true
    Show 0 "tailscale installed; tailscaled is stopped and disabled until this box joins a fleet."
}

#Configuration Addons
Configuration_Addons() {
    Show 2 "Configuration CasaOS Addons"
    #Remove old udev rules
    if [[ -f "${PREFIX}/etc/udev/rules.d/11-usb-mount.rules" ]]; then
        ${sudo_cmd} rm -rf "${PREFIX}/etc/udev/rules.d/11-usb-mount.rules"
    fi

    if [[ -f "${PREFIX}/etc/systemd/system/usb-mount@.service" ]]; then
        ${sudo_cmd} rm -rf "${PREFIX}/etc/systemd/system/usb-mount@.service"
    fi

    #Udevil
    if [[ -f $PREFIX${UDEVIL_CONF_PATH} ]]; then

        # GreyStart
        # Add a devmon user
        USERNAME=devmon
        id ${USERNAME} &>/dev/null || {
            ${sudo_cmd} useradd -M -u 300 ${USERNAME}
            ${sudo_cmd} usermod -L ${USERNAME}
        }

        ${sudo_cmd} sed -i '/exfat/s/, nonempty//g' "$PREFIX"${UDEVIL_CONF_PATH}
        ${sudo_cmd} sed -i '/default_options/s/, noexec//g' "$PREFIX"${UDEVIL_CONF_PATH}
        ${sudo_cmd} sed -i '/^ARGS/cARGS="--mount-options nosuid,nodev,noatime --ignore-label EFI"' "$PREFIX"${DEVMON_CONF_PATH}

        # Add and start Devmon service
        GreyStart
        ${sudo_cmd} systemctl enable devmon@devmon
        ${sudo_cmd} systemctl start devmon@devmon
        ColorReset
        # ColorReset
    fi
}

# Verify a downloaded package before extracting it.
Verify_Fork_Package() {
    local package_file="$1"
    local expected_sha256="$2"

    command -v sha256sum >/dev/null 2>&1 || Show 1 "sha256sum is required to verify CasaOS fork packages"

    if ! printf '%s  %s\n' "${expected_sha256}" "${package_file}" | ${sudo_cmd} sha256sum --check --status -; then
        INSTALL_CAUSE=checksum_mismatch
        Show 1 "Checksum verification failed for ${package_file}"
    fi

    Show 0 "Verified ${package_file}"
}

# What this run replaces, for the core's version_changed statistic: the tag the
# previous ReCasaOS release left in fork-release, "upstream" when a casaos
# binary is there without one (a box coming from IceWhale's CasaOS), "new"
# otherwise. Builtins only.
Previous_Release() {
    local previous=""

    if [[ -f "${CASA_STATE_DIR}/fork-release" ]]; then
        read -r previous <"${CASA_STATE_DIR}/fork-release" || true
        previous="${previous//[[:space:]]/}"
    fi

    if [[ -n "${previous}" ]]; then
        echo "${previous}"
    elif command -v casaos >/dev/null 2>&1; then
        echo upstream
    else
        echo new
    fi
}

# The markers of the anonymous statistics (README.md, "Anonymous statistics"),
# written with the services stopped and before the release overlay replaces
# fork-release. upgraded-from, on every run, names what this run replaces: the
# core sends it once as version_changed, or deletes it unsent when statistics
# are off. The dashboard's update button runs this same path.
Write_Telemetry_Markers() {
    local previous
    previous="$(Previous_Release)"
    Show 2 "Previous release: ${previous}"
    PREVIOUS_RELEASE="${previous}"

    ${sudo_cmd} mkdir -p "${CASA_STATE_DIR}" || Show 1 "Failed to create ${CASA_STATE_DIR}"
    ${sudo_cmd} install -m 0600 /dev/null "${CASA_STATE_DIR}/upgraded-from" || Show 1 "Failed to write ${CASA_STATE_DIR}/upgraded-from"
    printf '%s\n' "${previous}" | ${sudo_cmd} tee "${CASA_STATE_DIR}/upgraded-from" >/dev/null || Show 1 "Failed to write ${CASA_STATE_DIR}/upgraded-from"

    # telemetry-off only when asked; the core folds it into telemetry.json at
    # its next start. Without the flag nothing here touches the owner's choice.
    if ((NO_TELEMETRY)); then
        ${sudo_cmd} install -m 0600 /dev/null "${CASA_STATE_DIR}/telemetry-off" || Show 1 "Failed to turn anonymous statistics off"
        Show 0 "Anonymous statistics turned off."
    fi
}

# Leaves update-failed, which the core sends once as update_failed: the release
# this run was installing, the one before it (Write_Telemetry_Markers', or what
# fork-release still names when the run stopped before it), the step it stopped
# at ($1, INSTALL_STAGE or interrupted), what was put back ($2: none,
# put_back, partly or nothing_back) and, when known, why (INSTALL_CAUSE). The
# last failure wins. Written even with
# --no-telemetry, as upgraded-from is: the core deletes it unsent when the
# statistics are off. One that cannot be written changes nothing of the run.
Write_Update_Failed_Marker() {
    local previous="${PREVIOUS_RELEASE:-}" marker="${CASA_STATE_DIR}/update-failed"
    # not for a run that said --no-telemetry (it may stop before telemetry-off
    # is written), nor for one that ended before the install began
    if ((${NO_TELEMETRY:-0})) || [[ -z "$1" ]]; then
        return 0
    fi
    # the checks of the machine refuse systems ReCasaOS is never installed on:
    # nothing is made there, only a box's own update leaves its marker
    case "$1" in
    start | arch | os | distribution | requirements)
        [[ -d "${CASA_STATE_DIR}" ]] || return 0
        ;;
    esac
    [[ -n "${previous}" ]] || previous="$(Previous_Release)"
    local lines=("target=${CASAOS_INSTALL_RELEASE_TAG}" "previous=${previous}" "stage=$1" "undo=$2")
    # the cause, a word, when the failed step could tell it
    [[ -z "${INSTALL_CAUSE:-}" ]] || lines+=("cause=${INSTALL_CAUSE}")
    {
        ${sudo_cmd} mkdir -p "${CASA_STATE_DIR}" &&
            ${sudo_cmd} install -T -m 0600 /dev/null "${marker}" &&
            printf '%s\n' "${lines[@]}" |
            ${sudo_cmd} tee "${marker}" >/dev/null
    } 2>/dev/null || true
}

# Download And Install CasaOS
# The gateway serves an HTTPS of its own on 443 unless `httpsport` says otherwise,
# and at boot it takes the port before Docker can: a reverse proxy then does not
# start (CasaOS never listened there). When somebody else claims 443 and nobody
# ever chose the port, the gateway's HTTPS is turned off.
Free_443_For_A_Proxy() {
    local ini who="" ids
    ini=$(${sudo_cmd} cat "${CASA_CONF_PATH}" 2>/dev/null | tr -d '\r') || return 0
    # a port (or 0) already chosen, or a certificate of the owner's: theirs
    if grep -qiE '^[[:space:]]*(httpsport|tlscert)[[:space:]]*=[[:space:]]*[^[:space:]]' <<<"${ini}"; then return 0; fi
    # a certificate imported from the dashboard is served on that port
    if ${sudo_cmd} test -s "${CASA_STATE_DIR}/tls/imported/default.pem"; then return 0; fi
    # a domain is served on 443 and nowhere else
    if ${sudo_cmd} cat "${CASA_STATE_DIR}/gateway/domains.json" 2>/dev/null | tr -d '[:space:]' | grep -q '"domains":\[{'; then return 0; fi

    if [[ -n "$(${sudo_cmd} ss -H -ltnp 'sport = :443' 2>/dev/null | grep -v '"casaos-gateway"')" ]]; then
        who="another program"
    elif command -v docker >/dev/null 2>&1; then
        ids=$(${sudo_cmd} docker ps -aq 2>/dev/null) || ids=""
        if [[ -n "${ids}" ]]; then
            # running, or one Docker means to start: restart=always, or one whose start failed
            # shellcheck disable=SC2086 # the ids are one word each
            who=$(${sudo_cmd} docker inspect -f '{{.Name}}|{{.State.Running}}|{{.State.Restarting}}|{{.HostConfig.RestartPolicy.Name}}|{{range $p, $b := .HostConfig.PortBindings}}{{range $b}}{{.HostPort}}>{{$p}},{{end}}{{end}}|{{.State.Error}}' ${ids} 2>/dev/null |
                awk -F'|' '$5 ~ /(^|,)443>[0-9]+\/tcp,/ && ($2 == "true" || $3 == "true" || $4 == "always" || ($4 != "" && $4 != "no" && $6 != "")) { sub("^/", "", $1); print "the container " $1; exit }') || who=""
        fi
    fi
    [[ -n "${who}" ]] || return 0

    if grep -qiE '^[[:space:]]*httpsport[[:space:]]*=' <<<"${ini}"; then
        ${sudo_cmd} sed -i -E 's/^([[:space:]]*httpsport[[:space:]]*=).*/\10/I' "${CASA_CONF_PATH}" || return 0
    else
        ${sudo_cmd} sed -i '/^[[:space:]]*\[gateway\]/a httpsport=0' "${CASA_CONF_PATH}" || return 0
    fi
    # said only once it is written
    ${sudo_cmd} grep -qiE '^[[:space:]]*httpsport[[:space:]]*=[[:space:]]*0' "${CASA_CONF_PATH}" || return 0
    Show 3 "Port 443 belongs to ${who}: the HTTPS that ReCasaOS served there is turned off. To turn it back on: Settings, Web UI port, HTTPS port. A proxy that could not start has to be started again."
}

# Reads what wget says while it downloads $1, and says in the log which try is
# starting and why: otherwise the update just looks stuck. Returns wget's status.
Say_Retries() {
    local what="$1" line host="The download server" why="" status=1
    local tries="${WGET_OPTS#-t }"
    while IFS= read -r line; do
        case "${line}" in
        "--"*"://"*)
            host="${line#*://}"
            host="${host%%/*}"
            if [[ "${line}" =~ \(try:\ *([0-9]+)\) ]]; then
                if [[ "${why}" == "answered "* ]]; then
                    Show 3 "${host} ${why} (try ${BASH_REMATCH[1]} of ${tries%% *}, ${what})"
                else
                    Show 3 "${host} does not answer (try ${BASH_REMATCH[1]} of ${tries%% *}, ${what})${why:+: ${why%.}}"
                fi
            fi
            ;;
        *"Read error"*"("*")"*)
            why="${line##*\(}"
            why="${why%%\)*}"
            ;;
        *"Connection closed at byte"*) why="connection closed" ;;
        *"failed: "*) why="${line##*failed: }"
            why="${why%.}" ;;
        *"No data received"*) why="no data received" ;;
        *"Unable to establish SSL connection"*) why="TLS connection failed" ;;
        "ERROR: "*certificate*) why="${line#ERROR: }" ;;
        *"awaiting response... "[45][0-9][0-9]*) why="answered ${line##*awaiting response... }" ;;
        *"Cannot write to "*) why="${line}" ;;
        "wget-status "*) status="${line#wget-status }" ;;
        esac
    done
    ((status == 0)) || Show 3 "${what} could not be downloaded from ${host}: ${why:-wget status ${status}}"
    return "${status}"
}

# wget on $2... for the download called $1. Its tries, waits and resume are those
# of WGET_OPTS: only -q goes, so that Say_Retries can read it. A terminal keeps
# its progress bar instead.
Explained_Download() {
    local what="$1" status=0
    shift
    if [[ -n "${WGET_PROGRESS}" ]]; then
        ${sudo_cmd} wget ${WGET_OPTS} ${WGET_PROGRESS} "$@"
        return
    fi
    {
        ${sudo_cmd} env LC_ALL=C wget ${WGET_OPTS% -q} --progress=dot:giga "$@" || status=$?
        printf '\nwget-status %s\n' "${status}"
    } 2>&1 | Say_Retries "${what}"
}

DownloadAndInstallCasaOS() {
    INSTALL_STAGE=download
    # With -p <build_dir> the packages are neither downloaded nor verified:
    # this block is skipped and the preset directory is used as is; the
    # uninstall script below is still downloaded and verified.
    if [ -z "${BUILD_DIR}" ]; then
        ${sudo_cmd} rm -rf ${TMP_ROOT}
        mkdir -p ${TMP_ROOT} || Show 1 "Failed to create temporary directory"
        TMP_DIR=$(${sudo_cmd} mktemp -d -p ${TMP_ROOT} || Show 1 "Failed to create temporary directory")

        pushd "${TMP_DIR}"

        for PACKAGE in "${CASA_PACKAGES[@]}"; do
            Show 2 "Downloading ${PACKAGE}..."
            GreyStart
            # GitHub's release downloads answer 5xx in bursts (2026-11-08): wget retries those, never a 404
            Explained_Download "${PACKAGE##*/}" -c "${PACKAGE}" || {
                INSTALL_CAUSE="$(Download_Failure_Cause "$?")"
                Show 1 "Failed to download package"
            }
            ColorReset
        done

        Verify_Fork_Package \
            "linux-${TARGET_ARCH}-casaos-gateway-${CASAOS_GATEWAY_TAG}.tar.gz" \
            "${CASAOS_GATEWAY_SHA256}"
        Verify_Fork_Package \
            "linux-${TARGET_ARCH}-casaos-message-bus-${CASAOS_MESSAGE_BUS_TAG}.tar.gz" \
            "${CASAOS_MESSAGE_BUS_SHA256}"
        Verify_Fork_Package \
            "linux-${TARGET_ARCH}-casaos-user-service-${CASAOS_USER_SERVICE_TAG}.tar.gz" \
            "${CASAOS_USER_SERVICE_SHA256}"
        Verify_Fork_Package \
            "linux-${TARGET_ARCH}-casaos-local-storage-${CASAOS_LOCAL_STORAGE_TAG}.tar.gz" \
            "${CASAOS_LOCAL_STORAGE_SHA256}"
        Verify_Fork_Package \
            "linux-${TARGET_ARCH}-casaos-app-management-${CASAOS_APP_MANAGEMENT_TAG}.tar.gz" \
            "${CASAOS_APP_MANAGEMENT_SHA256}"
        Verify_Fork_Package \
            "linux-${TARGET_ARCH}-${CASAOS_CORE_PACKAGE_FILE_PREFIX}.tar.gz" \
            "${CASAOS_CORE_SHA256}"
        Verify_Fork_Package \
            "linux-all-casaos-${CASAOS_UI_TAG}.tar.gz" \
            "${CASAOS_UI_SHA256}"
        Verify_Fork_Package \
            "linux-all-appstore-${CASAOS_APPSTORE_TAG}.tar.gz" \
            "${CASAOS_APPSTORE_SHA256}"
        Verify_Fork_Package \
            "${CASAOS_COMPAT_OVERLAY_FILE}" \
            "${CASAOS_COMPAT_OVERLAY_SHA256}"

        for PACKAGE_FILE in linux-*.tar.gz; do
            Show 2 "Extracting ${PACKAGE_FILE}..."
            GreyStart
            ${sudo_cmd} tar zxf "${PACKAGE_FILE}" || {
                INSTALL_CAUSE=extract_failed
                Show 1 "Failed to extract package"
            }
            ColorReset
        done

        BUILD_DIR=$(${sudo_cmd} realpath -e "${TMP_DIR}"/build || Show 1 "Failed to find build directory")

        popd
    fi

    if Is_Artix_Dinit; then Link_Artix_Scripts "${BUILD_DIR}"; fi

    INSTALL_STAGE=stop_services
    for SERVICE in "${CASA_SERVICES[@]}"; do
        if ${sudo_cmd} systemctl --quiet is-active "${SERVICE}"; then
            Show 2 "Stopping ${SERVICE}..."
            GreyStart
            ${sudo_cmd} systemctl stop "${SERVICE}" || Show 3 "Service ${SERVICE} does not exist."
            STOPPED_CASA_SERVICES+=("${SERVICE}")
            ColorReset
        fi
    done

    # the message bus listened on /tmp/message-bus.sock until v0.4.99; its socket
    # is in the runtime path now, and the old one would only linger
    ${sudo_cmd} rm -f /tmp/message-bus.sock

    Write_Telemetry_Markers

    # The services are stopped and nothing is changed yet: from here on, a
    # failure puts this copy back (onExit). No copy, no update.
    INSTALL_STAGE=keep_copy
    Show 2 "Keeping a copy of the installed release..."
    Save_For_Undo "${BUILD_DIR}/sysroot" || Show 1 "Failed to keep a copy of the installed release: the lines above say why (is the disk full?)"
    UNDO_SAVED=1

    INSTALL_STAGE=migrations
    MIGRATION_SCRIPT_DIR=$(realpath -e "${BUILD_DIR}"/scripts/migration/script.d || Show 1 "Failed to find migration script directory")

    for MIGRATION_SCRIPT in "${MIGRATION_SCRIPT_DIR}"/*.sh; do
        Show 2 "Running ${MIGRATION_SCRIPT}..."

        ${sudo_cmd} bash "${MIGRATION_SCRIPT}" || Show 1 "Failed to run migration script"

    done


    INSTALL_STAGE=install
    Show 2 "Installing CasaOS..."
    SYSROOT_DIR=$(realpath -e "${BUILD_DIR}"/sysroot || Show 1 "Failed to find sysroot directory")

    # Generate manifest for uninstallation
    MANIFEST_FILE=${BUILD_DIR}/sysroot/var/lib/casaos/manifest
    ${sudo_cmd} touch "${MANIFEST_FILE}" || Show 1 "Failed to create manifest file"

    GreyStart
    find "${SYSROOT_DIR}" -type f | ${sudo_cmd} cut -c ${#SYSROOT_DIR}- | ${sudo_cmd} cut -c 2- | ${sudo_cmd} tee "${MANIFEST_FILE}" >/dev/null || Show 1 "Failed to create manifest file"

    # The copy carries the overlay's fork-release: from here on, a failure
    # puts the previous one back (onExit)
    PREVIOUS_FORK_RELEASE="$(cat "${CASA_STATE_DIR}/fork-release" 2>/dev/null || true)"
    FORK_RELEASE_REPLACED=1
    ${sudo_cmd} cp -rf "${SYSROOT_DIR}"/* / || Show 1 "Failed to install CasaOS"
    CORE_INSTALLED_NOW=1
    if Is_Artix_Dinit; then Write_Dinit_Files; fi
    ColorReset

    SETUP_SCRIPT_DIR=$(realpath -e "${BUILD_DIR}"/scripts/setup/script.d || Show 1 "Failed to find setup script directory")

    for SETUP_SCRIPT in "${SETUP_SCRIPT_DIR}"/*.sh; do
        Show 2 "Running ${SETUP_SCRIPT}..."
        GreyStart
        ${sudo_cmd} bash "${SETUP_SCRIPT}" || Show 1 "Failed to run setup script"
        ColorReset
    done

    UI_EVENTS_REG_SCRIPT=/etc/casaos/start.d/register-ui-events.sh
    if [[ -f ${UI_EVENTS_REG_SCRIPT} ]]; then
        ${sudo_cmd} chmod +x $UI_EVENTS_REG_SCRIPT
    fi

    # Modify app store configuration
    sed -i "s#https://github.com/IceWhaleTech/_appstore/#${CASA_DOWNLOAD_DOMAIN}IceWhaleTech/_appstore/#g" "$PREFIX/etc/casaos/app-management.conf"

    #Download Uninstall Script
    if [[ -f $PREFIX/tmp/casaos-uninstall ]]; then
        ${sudo_cmd} rm -rf "$PREFIX/tmp/casaos-uninstall"
    fi
    ${sudo_cmd} curl -fsSL ${CURL_OPTS} --retry 5 --retry-delay 10 -o "$PREFIX/tmp/casaos-uninstall" "$CASA_UNINSTALL_URL" || Show 1 "Failed to download the uninstall script"
    Verify_Fork_Package "$PREFIX/tmp/casaos-uninstall" "${CASAOS_UNINSTALL_SHA256}"
    ${sudo_cmd} cp -rf "$PREFIX/tmp/casaos-uninstall" $CASA_UNINSTALL_PATH || {
        Show 1 "Download uninstall script failed, Please check if your internet connection is working and retry."
        exit 1
    }

    ${sudo_cmd} chmod +x $CASA_UNINSTALL_PATH

    Install_Rclone

    Install_Restic

    Install_Tailscale

    Install_Module_Catalogue

    Free_443_For_A_Proxy

    for SERVICE in "${CASA_SERVICES[@]}"; do
        Show 2 "Starting ${SERVICE}..."
        GreyStart
        # A first start can fail once with everything else starting in the same
        # second (seen on the amd64 leg of the v0.4.83 install check: exit 127 from
        # app-management, clean on the next run). The unit restarts it on its own;
        # give it that chance before calling the install failed.
        if ! ${sudo_cmd} systemctl start "${SERVICE}"; then
            Show 3 "Service ${SERVICE} did not start the first time, trying again in 5 seconds..."
            sleep 5
            ${sudo_cmd} systemctl start "${SERVICE}" || Show 3 "Service ${SERVICE} does not exist."
        fi
        ColorReset
    done
}

# CasaMOD, a community app that injects mods into the dashboard, keeps
# index.html.bak from its first start and copies it back over index.html at
# every start: after an update it would bring the old dashboard back. The new
# page becomes its backup, and CasaMOD is restarted so its mods land on it.
# Only once the update is kept for good: an undo puts the old page back.
Refresh_CasaMOD_Backup() {
    local www="${CASA_WWW_DIR:-/var/lib/casaos/www}"
    [[ -f "${www}/index.html.bak" && -f "${www}/index.html" ]] || return 0
    if ! ${sudo_cmd} cp -f "${www}/index.html" "${www}/index.html.bak"; then
        Show 3 "Could not refresh the dashboard copy CasaMOD keeps: restart CasaMOD after the next update."
        return 0
    fi
    command -v docker >/dev/null 2>&1 || return 0
    local name
    # by its name or its image: a container someone renamed is still CasaMOD
    for name in $(${sudo_cmd} docker ps --format '{{.Names}} {{.Image}}' 2>/dev/null | awk 'tolower($0) ~ /casamod/ {print $1}'); do
        Show 2 "Restarting ${name}, so that its mods come back on the new dashboard..."
        ${sudo_cmd} docker restart "${name}" >/dev/null || Show 3 "Could not restart ${name}: restart it to see its mods again."
    done
}

Clean_Temp_Files() {
    Show 2 "Clean temporary files..."
    ${sudo_cmd} rm -rf "${TMP_DIR}" || Show 1 "Failed to clean temporary files"
}

# A check that fails puts the installed release back (onExit), so a service
# that is only slow to start must not fail it: the services have SERVICE_WAIT
# seconds between them to be running, and must still be SERVICE_SETTLE seconds
# later, which is where one that starts and stops at once is caught.
# shortcut: nothing is asked of the gateway over the network (its port may be
# HTTPS alone, or bound off the loopback); upgrade to that if a release ever
# ships services that run and do not answer.
# The cause update-failed carries when a service fails the check: the service, as
# a word of the README's list; other for one this list does not know.
Service_Failure_Cause() {
    case "$1" in
    casaos-gateway.service) INSTALL_CAUSE=gateway_not_running ;;
    casaos-message-bus.service) INSTALL_CAUSE=message_bus_not_running ;;
    casaos-user-service.service) INSTALL_CAUSE=user_service_not_running ;;
    casaos-local-storage.service) INSTALL_CAUSE=local_storage_not_running ;;
    casaos-app-management.service) INSTALL_CAUSE=app_management_not_running ;;
    rclone.service) INSTALL_CAUSE=rclone_not_running ;;
    casaos.service) INSTALL_CAUSE=casaos_not_running ;;
    *) INSTALL_CAUSE=other ;;
    esac
}

Check_Service_status() {
    local waited=0
    for SERVICE in "${CASA_SERVICES[@]}"; do
        Show 2 "Checking ${SERVICE}..."
        until [[ $(${sudo_cmd} systemctl is-active "${SERVICE}") == "active" ]]; do
            if ((waited >= SERVICE_WAIT)); then
                Service_Failure_Cause "${SERVICE}"
                Show 1 "${SERVICE} is not running, Please reinstall."
                exit 1
            fi
            sleep 2
            waited=$((waited + 2))
        done
        Show 0 "${SERVICE} is running."
    done
    sleep "${SERVICE_SETTLE}"
    for SERVICE in "${CASA_SERVICES[@]}"; do
        if [[ $(${sudo_cmd} systemctl is-active "${SERVICE}") != "active" ]]; then
            Service_Failure_Cause "${SERVICE}"
            Show 1 "${SERVICE} stopped right after it started, Please reinstall."
            exit 1
        fi
    done
}

# The port the gateway listens on, from its ini file: the key `port` alone. The
# file also has `httpsport` and may have other keys that end in "port", which a
# plain grep for "port" picks up too (and which made the address shown at the
# end of an install read "http://192.168.1.15:https 80"). 80 when the file does
# not say a number.
Get_Gateway_Port() {
    local lines port
    lines=$(${sudo_cmd} cat "${CASA_CONF_PATH}" 2>/dev/null | sed -n 's/^[[:space:]]*port[[:space:]]*=[[:space:]]*//p') || lines=""
    port="${lines%%$'\n'*}"
    port="${port//[[:space:]]/}"
    if [[ ! "${port}" =~ ^[0-9]+$ ]]; then
        port=80
    fi
    echo "${port}"
}

# The machine settings the installer changed, one line each, as the uninstaller
# reads them back (see Apply_Machine_Settings). Each line goes to this file the
# moment its command has succeeded, so a run that is killed half way has not
# lost what it made.
MACHINE_SETTINGS_PARTIAL=""

Record_Machine_Setting() {
    if ! printf '%s\n' "$1" | ${sudo_cmd} tee -a "${MACHINE_SETTINGS_PARTIAL}" >/dev/null; then
        Show 3 "Could not write down '$1' in ${MACHINE_SETTINGS_PARTIAL}: the change was made, but the uninstaller will not know about it."
    fi
}

# On Rocky Linux and AlmaLinux with firewalld running: the dashboard's port, 443
# and Samba are let in, in the default zone and in the zone of the interface that
# holds the default route (never docker), on the permanent and then the running
# firewall. An item already permanent is not noted, and its running side is opened
# if it is not; an item that could not be made permanent is left closed on both. A
# command that fails is said with its manual form, and the install goes on.
Open_Firewall_For_Dashboard_And_Samba() {
    command -v firewall-cmd >/dev/null 2>&1 || return 0
    local state
    state=$(${sudo_cmd} firewall-cmd --state 2>/dev/null) || state=""
    [[ "${state}" == running ]] || return 0

    local port zone first iface other i answer item query add line
    local -a zones=() words=() items=()
    local added_ports="" added_zones="" samba_added=0 added=0 what ports_said="" zones_said="" zone_word=zone n

    port=$(Get_Gateway_Port)
    zone=$(${sudo_cmd} firewall-cmd --get-default-zone 2>/dev/null) || zone=""
    if [[ -n "${zone}" ]]; then zones+=("${zone}"); fi

    first=$(ip route show default 2>/dev/null) || first=""
    first="${first%%$'\n'*}"
    read -ra words <<<"${first}" || true
    iface=""
    for ((i = 0; i < ${#words[@]} - 1; i++)); do
        if [[ "${words[i]}" == dev ]]; then
            iface="${words[i + 1]}"
            break
        fi
    done
    if [[ -n "${iface}" ]]; then
        other=$(${sudo_cmd} firewall-cmd --get-zone-of-interface="${iface}" 2>/dev/null) || other=""
        if [[ -n "${other}" && "${other}" != "no zone" && "${other}" != "${zone}" ]]; then zones+=("${other}"); fi
    fi

    items=("${port}/tcp")
    if [[ "${port}" != 443 ]]; then items+=("443/tcp"); fi
    items+=(samba)

    for zone in "${zones[@]}"; do
        if [[ "${zone}" == docker ]]; then continue; fi
        for item in "${items[@]}"; do
            if [[ "${item}" == samba ]]; then
                query="--query-service=samba" add="--add-service=samba" line="firewall-service=${zone} samba"
            else
                query="--query-port=${item}" add="--add-port=${item}" line="firewall-port=${zone} ${item}"
            fi
            answer=$(${sudo_cmd} firewall-cmd --permanent --zone="${zone}" "${query}" 2>/dev/null) || answer=""
            if [[ "${answer}" != yes ]]; then
                if ${sudo_cmd} firewall-cmd --permanent --zone="${zone}" "${add}" >/dev/null 2>&1; then
                    Record_Machine_Setting "${line}"
                    added=1
                    if [[ "${item}" == samba ]]; then
                        samba_added=1
                    else
                        n="${item%/tcp}"
                        if [[ " ${added_ports} " != *" ${n} "* ]]; then added_ports+="${n} "; fi
                    fi
                    if [[ " ${added_zones} " != *" ${zone} "* ]]; then added_zones+="${zone} "; fi
                else
                    Show 3 "Could not open ${item} in the firewall zone ${zone}. To do it yourself: sudo firewall-cmd --permanent --zone=${zone} ${add}"
                    # not opened on the running firewall either: it could not be recorded
                    continue
                fi
            fi
            # the running firewall too, instead of a reload, which would drop the running
            # rules of the admin and of other software (Docker's among them)
            answer=$(${sudo_cmd} firewall-cmd --zone="${zone}" "${query}" 2>/dev/null) || answer=""
            if [[ "${answer}" != yes ]] && ! ${sudo_cmd} firewall-cmd --zone="${zone}" "${add}" >/dev/null 2>&1; then
                Show 3 "Could not open ${item} in the running firewall, zone ${zone}, until firewalld next starts. To open it now: sudo firewall-cmd --zone=${zone} ${add}"
            fi
        done
    done

    if ((added == 0)); then return 0; fi

    for n in ${added_ports}; do
        if [[ -n "${ports_said}" ]]; then ports_said+=" and "; fi
        ports_said+="${n}"
    done
    for n in ${added_zones}; do
        if [[ -n "${zones_said}" ]]; then zones_said+=" and " zone_word=zones; fi
        zones_said+="${n}"
    done
    what=""
    if [[ -n "${added_ports}" ]]; then
        if [[ "${added_ports% }" == *" "* ]]; then
            what="the dashboard (ports ${ports_said})"
        else
            what="the dashboard (port ${ports_said})"
        fi
    fi
    if ((samba_added == 1)); then
        if [[ -n "${what}" ]]; then what+=" and "; fi
        what+="Samba"
    fi
    Show 2 "The firewall now lets in ${what}, in the ${zone_word} ${zones_said}."
}

# With SELinux on (enforcing or permissive): Samba may share /DATA through two
# booleans, set when they are off. SELinux itself is never switched.
Let_Samba_Share_Data_Under_SELinux() {
    command -v getenforce >/dev/null 2>&1 || return 0
    local mode name current set_names=""
    mode=$(${sudo_cmd} getenforce 2>/dev/null) || mode=""
    [[ "${mode}" == Enforcing || "${mode}" == Permissive ]] || return 0

    for name in samba_export_all_rw samba_share_fusefs; do
        current=$(${sudo_cmd} getsebool "${name}" 2>/dev/null) || current=""
        [[ "${current}" == *"--> off" ]] || continue
        if ${sudo_cmd} setsebool -P "${name}" on >/dev/null 2>&1; then
            Record_Machine_Setting "sebool=${name}"
            set_names+="${set_names:+, }${name}"
        else
            Show 3 "Could not turn on the SELinux boolean ${name}. To do it by hand: sudo setsebool -P ${name} on"
        fi
    done
    if [[ -n "${set_names}" ]]; then
        Show 2 "SELinux stays as it is; Samba may now share /DATA (${set_names})."
    fi
}

# Rocky Linux and AlmaLinux ship Samba's unit disabled; the shares need it running.
# Not noted: the uninstaller leaves Samba as it is.
Start_Samba_If_Installed() {
    if ! ${sudo_cmd} systemctl list-unit-files smb.service >/dev/null 2>&1; then return 0; fi
    if ! ${sudo_cmd} systemctl enable --now smb >/dev/null 2>&1; then
        Show 3 "Could not start Samba. To do it yourself: sudo systemctl enable --now smb"
    fi
}

# Once, on Rocky Linux and AlmaLinux: firewall, SELinux and Samba, then the state
# file ${CASA_STATE_DIR}/machine-settings with one line per change the installer
# made (firewall-port=<zone> <port>/tcp, firewall-service=<zone> samba,
# sebool=<name>). It is written even when empty: its presence means "done", and
# the uninstaller undoes exactly what it lists. The box already works at this
# point, so nothing here may stop the install.
Apply_Machine_Settings() {
    Is_Rocky_Or_Alma || return 0
    local state_file="${CASA_STATE_DIR}/machine-settings"
    if [[ -e "${state_file}" ]]; then return 0; fi
    MACHINE_SETTINGS_PARTIAL="${state_file}.partial"
    # a .partial left by an interrupted run is kept: what it lists was made and stays noted
    if ! { ${sudo_cmd} mkdir -p "${CASA_STATE_DIR}" && { [[ -e "${MACHINE_SETTINGS_PARTIAL}" ]] || ${sudo_cmd} install -m 0644 /dev/null "${MACHINE_SETTINGS_PARTIAL}"; }; }; then
        Show 3 "Could not create ${MACHINE_SETTINGS_PARTIAL}: the settings made now will not be written down for the uninstaller."
    fi

    Open_Firewall_For_Dashboard_And_Samba
    Let_Samba_Share_Data_Under_SELinux
    Start_Samba_If_Installed

    if ! ${sudo_cmd} mv -f "${MACHINE_SETTINGS_PARTIAL}" "${state_file}"; then
        Show 3 "Could not write ${state_file}: the settings above were made, but the uninstaller may not know about them."
    fi
    return 0
}

# Get the physical NIC IP
Get_IPs() {
    PORT=$(Get_Gateway_Port)
    # every card but the virtual ones, each name taken whole: wlo1 holds "lo" and is not lo.
    # A box with no hardware card has nothing to show, and still ends its install.
    ALL_NIC=$($sudo_cmd ls /sys/class/net/ | grep -vxF -e "$(ls /sys/devices/virtual/net/)" || true)
    for NIC in ${ALL_NIC}; do
        IP=$($sudo_cmd ifconfig "${NIC}" | grep inet | grep -v 127.0.0.1 | grep -v inet6 | awk '{print $2}' | sed -e 's/addr://g')
        if [[ -n $IP ]]; then
            if [[ "$PORT" -eq "80" ]]; then
                echo -e "${GREEN_BULLET} http://$IP (${NIC})"
            else
                echo -e "${GREEN_BULLET} http://$IP:$PORT (${NIC})"
            fi
        fi
    done
}

# Show Welcome Banner
Welcome_Banner() {
    CASA_TAG="$(casaos -v), distribution ${CASAOS_INSTALL_RELEASE_TAG}"

    echo -e "${GREEN_LINE}${aCOLOUR[1]}"
    echo -e " ReCasaOS ${CASA_TAG}${COLOUR_RESET} is running at${COLOUR_RESET}${GREEN_SEPARATOR}"
    echo -e "${GREEN_LINE}"
    Get_IPs
    echo -e " Open your browser and visit the above address."
    echo -e "${GREEN_LINE}"
    echo -e ""
    echo -e " ${aCOLOUR[2]}Distribution    : https://github.com/ReCasaOS/CasaOS-Install"
    echo -e " ${aCOLOUR[2]}Upstream        : https://github.com/IceWhaleTech/CasaOS"
    echo -e " ${aCOLOUR[2]}Special Thanks  : Sabitech  Cp0204"
    # Asked once, on the first contact: a new box, or one coming from IceWhale's CasaOS.
    if [[ "${PREVIOUS_RELEASE:-}" == new || "${PREVIOUS_RELEASE:-}" == upstream ]]; then
        echo -e " ${aCOLOUR[2]}Star            : https://github.com/ReCasaOS/CasaOS  (a star helps others find it)"
    fi
    echo -e ""
    echo -e " ${COLOUR_RESET}${aCOLOUR[1]}Uninstall       ${COLOUR_RESET}: casaos-uninstall"
    echo -e "${COLOUR_RESET}"
}

###############################################################################
# Modules                                                                     #
###############################################################################

# Whether a text is the name of a module: a lower case letter, then lower case
# letters, digits or hyphens, 32 characters at most. The letters are listed, not
# written as ranges, so that no locale reads more into them than they say.
Valid_Module_Name() {
    case "$1" in
    "" | [!abcdefghijklmnopqrstuvwxyz]* | *[!abcdefghijklmnopqrstuvwxyz0123456789-]*) return 1 ;;
    esac
    [ "${#1}" -le 32 ]
}

# The three numbers of a version tag, "v<major>.<minor>.<patch>" and nothing else (each
# of up to six digits and without a leading zero), on one line; status 1 and nothing
# printed for any other text.
Version_Parts() {
    local rest="${1#v}" a b c part
    [ "${rest}" != "$1" ] || return 1
    case "${rest}" in
    *[!0123456789.]* | .* | *. | *..* | *.*.*.*) return 1 ;;
    *.*.*) ;;
    *) return 1 ;;
    esac
    a="${rest%%.*}"
    b="${rest#*.}"
    c="${b#*.}"
    b="${b%%.*}"
    for part in "${a}" "${b}" "${c}"; do
        case "${part}" in
        0 | [123456789]*) [ "${#part}" -le 6 ] || return 1 ;;
        *) return 1 ;;
        esac
    done
    echo "${a} ${b} ${c}"
}

# Whether the version tag $1 is $2 or later: no for a text that is not a version tag,
# in either place.
Version_At_Least() {
    local got min
    got="$(Version_Parts "$1")" || return 1
    min="$(Version_Parts "$2")" || return 1
    # shellcheck disable=SC2086 # (six numbers, split on purpose)
    set -- ${got} ${min}
    [ "$1" -gt "$4" ] && return 0
    [ "$1" -lt "$4" ] && return 1
    [ "$2" -gt "$5" ] && return 0
    [ "$2" -lt "$5" ] && return 1
    [ "$3" -ge "$6" ]
}

# Runs the core's module assistant (the program and what it is asked, as the arguments)
# with none of the CASAOS_MODULE variables of this environment. The assistant has test
# hooks that it reads from there: a catalogue and an archive of the caller's own, read in
# place of the pinned ones, and the nonce of the core's own jobs. This script runs as root,
# and a root shell that has such variables (a direct run, sudo -E, a CI job) must not hand
# them on. Every variable that starts with CASAOS_MODULE is taken out, not only the ones the
# assistant reads today; the rest of the environment is left as it is.
Run_Module_Assistant() {
    local var
    for var in $(env | sed -n 's/^\(CASAOS_MODULE[A-Za-z0-9_]*\)=.*/\1/p'); do
        set -- -u "${var}" "$@"
    done
    ${sudo_cmd} env "$@"
}

# A name given to --module, added once to the list. A text that is not the name
# of a module ends the install here, before anything on this machine is touched.
Add_Requested_Module() {
    local name="$1" shown
    if ! Valid_Module_Name "${name}"; then
        shown="$(printf '%.40s' "${name}" | tr -c 'A-Za-z0-9._-' '?')"
        Show 1 "--module needs the name of a module: a lower case letter, then lower case letters, digits or hyphens, 32 characters at most (got '${shown}'). Nothing on this machine was changed."
        return 1
    fi
    case " ${MODULES_REQUESTED} " in
    *" ${name} "*) ;;
    *) MODULES_REQUESTED="${MODULES_REQUESTED:+${MODULES_REQUESTED} }${name}" ;;
    esac
}

# Checked once the options are read, still before anything is changed: a release
# that carries no module catalogue offers no module, so --module is refused.
Validate_Module_Request() {
    [ -n "${MODULES_REQUESTED}" ] || return 0
    if Is_Rocky_Or_Alma; then
        Show 1 "Modules are not available on Rocky Linux and AlmaLinux yet."
    fi
    if [ -z "${CASAOS_MODULE_CATALOGUE_SHA256}" ]; then
        Show 1 "--module cannot be used with this release: it carries no module catalogue, so it offers no module. Nothing on this machine was changed."
    fi
}

# Takes away the catalogue file that is in place. The status says whether there was one to
# take away. Nothing is touched behind a directory that is a link.
Remove_Module_Catalogue() {
    local file="${CASA_MODULE_CATALOGUE_DIR}/catalogue.json"

    [ ! -L "${CASA_MODULE_CATALOGUE_DIR}" ] || return 1
    [ -e "${file}" ] || [ -L "${file}" ] || return 1
    ${sudo_cmd} rm -f "${file}"
}

# Puts the catalogue $1, a file whose SHA-256 digest has been checked, at its place, whole or
# not at all: copied under a name of its own beside the place, and renamed onto it. Status 2
# when something is in the way that is not a plain file (a directory or a link where the file
# goes, a link where its directory is), 1 when a command failed.
Place_Module_Catalogue() {
    local dir="${CASA_MODULE_CATALOGUE_DIR}" staged
    local file="${CASA_MODULE_CATALOGUE_DIR}/catalogue.json"

    [ ! -L "${dir}" ] || return 2
    { [ ! -d "${file}" ] && [ ! -L "${file}" ]; } || return 2
    ${sudo_cmd} install -d -m 0755 "${dir}" || return 1
    staged="$(${sudo_cmd} mktemp "${dir}/.catalogue.json.XXXXXX")" || return 1
    if ! ${sudo_cmd} install -m 0644 "$1" "${staged}" || ! ${sudo_cmd} mv -f "${staged}" "${file}"; then
        ${sudo_cmd} rm -f "${staged}"
        return 1
    fi
    { [ -f "${file}" ] && [ ! -L "${file}" ]; } || return 2
}

# Places the module catalogue of this release at CASA_MODULE_CATALOGUE_DIR/catalogue.json:
# downloaded from the release, compared with the digest this script carries, and only then
# put in place. Whatever is wrong with it stops the catalogue and nothing else: it is said,
# ReCasaOS goes on, and MODULE_CATALOGUE_READY tells Install_Modules whether this run may
# install any module. The file that is in place is the catalogue of an earlier release, which
# says nothing of the release it is for, so one rule covers a release that has no catalogue
# and a refresh that failed: the earlier file is removed (a module that is installed still
# shows as installed, no longer offered by a catalogue).
Install_Module_Catalogue() {
    local sum="${CASAOS_MODULE_CATALOGUE_SHA256}"
    local work reason="" placed

    MODULE_CATALOGUE_READY=0
    if [ -z "${sum}" ]; then
        if Remove_Module_Catalogue; then
            Show 2 "This release carries no module catalogue; the one of an earlier release was removed."
        fi
        return 0
    fi
    if [ "${#sum}" -ne 64 ] || [ -n "$(printf '%s' "${sum}" | tr -d '0123456789abcdef')" ]; then
        reason="was not installed: the digest this installer carries for it is not a SHA-256 digest"
    elif ! work="$(mktemp -d)"; then
        reason="was not installed: no temporary directory could be made"
    else
        Show 2 "Downloading the module catalogue..."
        GreyStart
        if ! ${sudo_cmd} wget ${WGET_OPTS} -O "${work}/catalogue.json" "${CASAOS_RELEASE_BASE_URL}/modules-catalogue-${CASAOS_INSTALL_RELEASE_TAG}.json"; then
            reason="could not be downloaded"
        elif ! printf '%s  %s\n' "${sum}" "${work}/catalogue.json" | ${sudo_cmd} sha256sum --check --status -; then
            reason="is not the file this installer expects (its SHA-256 digest differs)"
        else
            placed=0
            Place_Module_Catalogue "${work}/catalogue.json" || placed=$?
            case "${placed}" in
            0) ;;
            2) reason="could not be put in place: something that is not a plain file is where it goes" ;;
            *) reason="could not be put in place" ;;
            esac
        fi
        ColorReset
        ${sudo_cmd} rm -rf "${work}"
    fi

    if [ -n "${reason}" ]; then
        Show 3 "The module catalogue ${reason}. ReCasaOS itself is installed and is not affected; no module can be installed by this run. Run the installer again to try again."
        if Remove_Module_Catalogue; then
            Show 3 "The catalogue of an earlier release was removed, so that no module is offered from it; a module that is installed still shows as installed."
        fi
        return 0
    fi
    MODULE_CATALOGUE_READY=1
    Show 0 "Module catalogue installed."
}

# `casaos module <install|update> <name> --yes`, then what follows the name ($3...: the
# update's --shipped), with the core's assistant: its lines as they come (the steps and the
# sentences), then what its result line says
# (CASAOS_MODULE_RESULT <nonce> <name> <ok|refused|failed> <step> <code> <undo> <time>) in
# MODULE_KIND, MODULE_STEP, MODULE_CODE and MODULE_UNDO, and its exit status in
# MODULE_STATUS. Status 1, and nothing run, when no temporary directory could be made.
Run_Module_Job() {
    local verb="$1" name="$2" work line rname=""

    shift 2
    MODULE_STATUS=0 MODULE_KIND="" MODULE_STEP="" MODULE_CODE="" MODULE_UNDO=""
    work="$(mktemp -d)" || return 1
    GreyStart
    # no input, so that it cannot read the rest of a script piped into bash; the
    # status of the assistant is kept in a file, the pipe's being tee's
    { Run_Module_Assistant "${CASA_BIN}" module "${verb}" "${name}" --yes "$@" </dev/null 2>&1 || echo "$?" >"${work}/status"; } | tee "${work}/out" || true
    ColorReset
    if [ -s "${work}/status" ]; then
        read -r MODULE_STATUS <"${work}/status" || MODULE_STATUS=1
    fi
    # a run has one result line; were there more, the first would be final, as it is for the core
    line="$(grep '^CASAOS_MODULE_RESULT ' "${work}/out" 2>/dev/null | head -n 1)" || line=""
    ${sudo_cmd} rm -rf "${work}" || true
    if [ -n "${line}" ]; then
        read -r _ _ rname MODULE_KIND MODULE_STEP MODULE_CODE MODULE_UNDO _ <<RESULT_LINE
${line}
RESULT_LINE
        [ "${rname}" = "${name}" ] || MODULE_KIND=""
        MODULE_STEP="$(printf '%.40s' "${MODULE_STEP}" | tr -c 'a-z0-9_-' '?')"
        MODULE_CODE="$(printf '%.60s' "${MODULE_CODE}" | tr -c 'a-z0-9_-' '?')"
    fi
    return 0
}

# One module, installed, then, when the install did not end well, the step and the
# reason from its result line. Nothing here changes the exit status of this script.
Install_One_Module() {
    local name="$1"

    Show 2 "Installing the module ${name}..."
    if ! Run_Module_Job install "${name}"; then
        Show 3 "The module ${name} was not installed: no temporary directory could be made."
        return 0
    fi
    if [ "${MODULE_KIND}" = ok ] && [ "${MODULE_STATUS}" = 0 ]; then
        Show 0 "The module ${name} is installed."
    elif [ "${MODULE_KIND}" = refused ]; then
        Show 3 "The module ${name} was not installed: the assistant refused it (${MODULE_CODE}). Nothing was changed."
    else
        if [ "${MODULE_KIND}" = failed ]; then
            Show 3 "The module ${name} was not installed: it failed at the step ${MODULE_STEP} (${MODULE_CODE})."
            [ "${MODULE_UNDO}" != rollback_incomplete ] || Show 3 "What the install had done could not all be undone."
        else
            Show 3 "The module ${name} was not installed: the assistant did not report a success (exit status ${MODULE_STATUS})."
        fi
        Show 3 "To clean up what a failed install left, run: sudo casaos module remove ${name}   (the packages it installed stay)"
    fi
    return 0
}

# The modules asked for with --module, one after the other, once ReCasaOS is
# installed and its services run. A module that fails is said and the next one is
# tried: the exit status of this installer is the one ReCasaOS earned.
Install_Modules() {
    local name found shown

    [ -n "${MODULES_REQUESTED}" ] || return 0
    # (a catalogue digest that is not empty is what says this release was built with the
    # check of the core it pins against CASAOS_MODULES_MIN_CORE_TAG)
    if [ "${MODULE_CATALOGUE_READY}" != 1 ] || [ -z "${CASAOS_MODULE_CATALOGUE_SHA256}" ]; then
        Show 3 "No module was installed: the module catalogue could not be installed by this run (see above). ReCasaOS itself is installed and is not affected."
        return 0
    fi
    # `module` is run only by the core this run has put in place, and only once that core
    # says a version that has it: a core without it would start as a second server
    if [ "${CORE_INSTALLED_NOW}" != 1 ]; then
        Show 3 "No module was installed: this run did not put the core of this release in place, so ${CASA_BIN} is not known to have the module assistant. ReCasaOS itself is installed and is not affected."
        return 0
    fi
    if [ ! -x "${CASA_BIN}" ]; then
        Show 3 "No module was installed: ${CASA_BIN} is not there. ReCasaOS itself is installed and is not affected."
        return 0
    fi
    found="$("${CASA_BIN}" -v </dev/null 2>/dev/null)" || found=""
    if ! Version_At_Least "${found}" "${CASAOS_MODULES_MIN_CORE_TAG}"; then
        shown="$(printf '%.40s' "${found}" | tr -c 'A-Za-z0-9._-' '?')"
        Show 3 "No module was installed: ${CASA_BIN} did not report a version of ${CASAOS_MODULES_MIN_CORE_TAG} or later, the first that has the module assistant (it reported '${shown}'); an older one would start as a second server. ReCasaOS itself is installed and is not affected."
        return 0
    fi
    for name in ${MODULES_REQUESTED}; do
        Install_One_Module "${name}"
    done
}

# One installed module, updated to the version of the catalogue, and said: updated, nothing
# to update (the assistant refuses an update to the same version or an older one), or not
# updated, with the step that failed and whether the old version was put back. Adds the name
# to MODULES_UPDATED or MODULES_NOT_UPDATED. Nothing here changes the exit status of this script.
# What follows the name ($2: --shipped) is given to the update.
Update_One_Module() {
    local name="$1" retry

    shift
    retry="Retry from the Modules window of the dashboard, or with: sudo casaos module update ${name}"
    Show 2 "Updating the module ${name}..."
    if ! Run_Module_Job update "${name}" "$@"; then
        Show 3 "The module ${name} was not updated: no temporary directory could be made. It keeps its old version. ${retry}"
    elif [ "${MODULE_KIND}" = ok ] && [ "${MODULE_STATUS}" = 0 ]; then
        Show 0 "The module ${name} is updated."
        MODULES_UPDATED="${MODULES_UPDATED:+${MODULES_UPDATED} }${name}"
        return 0
    else
        case "${MODULE_KIND}:${MODULE_CODE}" in
        refused:up_to_date | refused:downgrade)
            Show 2 "The module ${name} has nothing to update (${MODULE_CODE})."
            return 0
            ;;
        refused:withdrawn)
            # (the list offers no withdrawn version: the catalogue withdrew it between the list and the update)
            Show 2 "The module ${name} keeps its version: the one of this release was withdrawn from the catalogue (${MODULE_CODE})."
            return 0
            ;;
        refused:*)
            Show 3 "The module ${name} was not updated: the assistant refused it (${MODULE_CODE}). Nothing was changed: it keeps its old version. ${retry}"
            ;;
        failed:backup_not_dropped)
            # (the new version is installed; only the backup of the old one is still there)
            Show 3 "The module ${name} is updated, but the backup of its old version could not be dropped: delete it by hand as the lines above say, or the next install, update or remove of the module puts the old version back."
            MODULES_UPDATED="${MODULES_UPDATED:+${MODULES_UPDATED} }${name}"
            return 0
            ;;
        failed:*)
            Show 3 "The module ${name} was not updated: it failed at the step ${MODULE_STEP} (${MODULE_CODE})."
            case "${MODULE_UNDO}" in
            rolled_back) Show 3 "Its old version was put back and keeps running." ;;
            rolled_back_with_left) Show 3 "Its old version was put back, except files that were found changed and left as they were: the lines above name them." ;;
            rollback_incomplete) Show 3 "Its old version could not all be put back: the lines above say what is left and how to finish." ;;
            esac
            Show 3 "${retry}"
            ;;
        *)
            Show 3 "The module ${name} was not updated: the assistant did not report a success (exit status ${MODULE_STATUS}). ${retry}"
            ;;
        esac
    fi
    MODULES_NOT_UPDATED="${MODULES_NOT_UPDATED:+${MODULES_NOT_UPDATED} }${name}"
    return 0
}

# Whether this run is the update that the core started in casaos-update.service: the
# dashboard's update button and the automatic updates (see Hand_Off_Module_Updates).
Running_Under_Update_Unit() {
    [ -r "/proc/$$/cgroup" ] && grep -Eq '(^|/)casaos-update\.service($|/)' "/proc/$$/cgroup"
}

# While casaos-update.service runs, the assistant refuses to change a module (busy: an update
# of ReCasaOS is at work), and this run is that unit. The updates go to a unit of their own,
# casaos-update-modules.service, which waits for casaos-update.service to end (10 minutes at
# most), then updates each module in a unit of its own, casaos-update-modules-<name>-<time>,
# with systemd-run --wait --pipe: a stop of that unit (a shutdown) asks the assistant alone to
# stop (KillMode=mixed, as the core's own module units), and gives it the 420 seconds of its
# rollback; apt and dpkg are left for the assistant to stop. Each line goes to the log of the
# update. The units have none of this environment, so none of the CASAOS_MODULE variables.
# systemd reads ${NAME}, $$ and % in the words of a unit's command as its own, so the script
# is a file in a root-only directory of CASA_RUN_DIR, which it removes, and no word given to
# systemd-run holds a $ or a %. The arguments are --shipped, when the updates are to read the
# release's catalogue alone, then the names, each one that Valid_Module_Name passed (none starts
# with "-"); the script is given them in that order, after the log and the core.
Hand_Off_Module_Updates() {
    local dir="" plain=0 shipped=""
    # shellcheck disable=SC2016 # the unit's own script, given its values as arguments
    local script='trap '\''rm -f -- "$0"; rmdir -- "${0%/*}" 2>/dev/null'\'' EXIT
        trap '\''exit 143'\'' HUP INT TERM
        exec >>"$1" 2>&1
        bin="$2"
        shift 2
        shipped=""
        if [ "${1:-}" = --shipped ]; then
            shipped=1
            shift
        fi
        n=0
        while [ "${n}" -lt 300 ]; do
            case "$(systemctl show casaos-update.service --property=ActiveState --value 2>/dev/null)" in
            active | activating | deactivating | reloading) n="$(expr "${n}" + 1)"; sleep 2 ;;
            *) break ;;
            esac
        done
        for name in "$@"; do
            echo "Updating the module ${name}..."
            systemd-run --wait --pipe --collect --unit="casaos-update-modules-${name}-$(date +%s)" --property=Type=exec --property=KillMode=mixed --property=TimeoutStopSec=420 -- "${bin}" module update "${name}" --yes ${shipped:+--shipped} </dev/null ||
                echo "The update of the module ${name} ended with exit status $?: the lines above say whether it is updated, and if not whether its old version was put back. To try again: the Modules window of the dashboard, or sudo casaos module update ${name}"
        done'

    if [ "${1:-}" = --shipped ]; then
        shipped=1
        shift
    fi
    case "${CASA_RUN_DIR}${CASAOS_UPDATE_LOG}${CASA_BIN}$*" in
    *'$'* | *'%'*) ;;
    *) plain=1 ;;
    esac
    if [ "${plain}" = 1 ] && command -v systemd-run >/dev/null 2>&1 &&
        dir="$(${sudo_cmd} mktemp -d "${CASA_RUN_DIR}/casaos-update-modules.XXXXXX")" &&
        printf '%s\n' "${script}" | ${sudo_cmd} tee "${dir}/run.sh" >/dev/null &&
        ${sudo_cmd} systemd-run --quiet --collect --unit=casaos-update-modules --property=Type=exec --property=KillMode=mixed --property=TimeoutStopSec=420 \
            /bin/sh "${dir}/run.sh" "${CASAOS_UPDATE_LOG}" "${CASA_BIN}" ${shipped:+--shipped} "$@"; then
        Show 2 "The modules $* will be updated once this update has finished, by casaos-update-modules.service: what they say is added to ${CASAOS_UPDATE_LOG}, and the Modules window shows the version each one has."
    else
        if [ -n "${dir}" ]; then ${sudo_cmd} rm -rf "${dir}" || true; fi
        Show 3 "The modules $* were not updated: their update could not be handed to a unit of its own, and the assistant refuses one while this update runs. Each keeps its old version. Once this update has finished, update them from the Modules window of the dashboard, or with: sudo casaos module update <name>"
    fi
    return 0
}

# The optional modules that are installed, each updated to the version of this release's
# catalogue, once ReCasaOS runs: the dashboard's update button, the automatic updates and a
# run of the installer by hand all end here, and a module left behind is one built for the
# core and the dashboard of an earlier release. The modules are those that the assistant's own
# list says have a later version in the catalogue (it says so only of a module that is
# installed); nothing is installed and nothing goes back to an earlier version (the assistant
# refuses that). A module whose update fails is said, the assistant puts its old version back,
# and the next one is tried: the exit status of this installer is the one ReCasaOS earned. Off
# with --no-module-update or RECASAOS_MODULE_UPDATE=0. The time of each update is bounded by the
# assistant's own limits on each of its steps (the download, apt, systemctl, the route, the
# rollback); no timeout is put around it, which would stop apt beside it.
Update_Installed_Modules() {
    local found shown work status=0 name names="" shipped=""

    MODULES_UPDATED="" MODULES_NOT_UPDATED=""
    # no module can be installed there (Validate_Module_Request), so there is none to update
    if Is_Rocky_Or_Alma; then
        return 0
    fi
    if [ "${NO_MODULE_UPDATE}" = 1 ]; then
        Show 2 "The installed modules were not updated (--no-module-update or RECASAOS_MODULE_UPDATE=0): each keeps the version it has, and the Modules window offers the update."
        return 0
    fi
    if [ -z "${CASAOS_MODULE_CATALOGUE_SHA256}" ]; then
        Show 2 "No module was updated: this release carries no module catalogue, so it has no version to update one to."
        return 0
    fi
    if [ "${MODULE_CATALOGUE_READY}" != 1 ]; then
        Show 3 "No module was updated: the module catalogue could not be installed by this run (see above), so each module keeps the version it has. ReCasaOS itself is installed and is not affected."
        return 0
    fi
    if [ "${CORE_INSTALLED_NOW}" != 1 ]; then
        Show 3 "No module was updated: this run did not put the core of this release in place, so ${CASA_BIN} is not known to have 'casaos module update'. ReCasaOS itself is installed and is not affected."
        return 0
    fi
    if [ ! -x "${CASA_BIN}" ]; then
        Show 3 "No module was updated: ${CASA_BIN} is not there. ReCasaOS itself is installed and is not affected."
        return 0
    fi
    found="$("${CASA_BIN}" -v </dev/null 2>/dev/null)" || found=""
    if ! Version_At_Least "${found}" "${CASAOS_MODULES_MIN_CORE_TAG}" || ! Version_At_Least "${found}" "${CASAOS_MODULE_UPDATE_MIN_CORE_TAG}"; then
        shown="$(printf '%.40s' "${found}" | tr -c 'A-Za-z0-9._-' '?')"
        Show 3 "No module was updated: ${CASA_BIN} did not report a version of ${CASAOS_MODULE_UPDATE_MIN_CORE_TAG} or later, the first that has 'casaos module update' (it reported '${shown}'). ReCasaOS itself is installed and is not affected."
        return 0
    fi
    # A core that also reads the catalogue the box fetched online lists and updates from the
    # release's catalogue alone here: a release installed at night must not bring a module
    # version that the box has seen for less than a day (the core's own night waits 24 hours),
    # and a module already at a later version than the release's has no update in that list.
    if Version_At_Least "${found}" "${CASAOS_MODULE_SHIPPED_MIN_CORE_TAG}"; then
        shipped=1
    fi

    work="$(mktemp -d)" || {
        Show 3 "No module was updated: no temporary directory could be made. Each module keeps the version it has."
        return 0
    }
    # The list is one JSON object on one line (docs/os-modules.md of the core): each module is
    # an object whose first key is "name" and whose last, for one installed at a version older
    # than the catalogue's, is "update":{"available":true,...}. Cut before each "{", a module
    # starts a line with its "name" and its update a line with "available" after a line that
    # ends with "update":. A quote inside a string is escaped, so no string can make such a
    # line; the name of an "available" is the "name" before it, and one that is not a module
    # name is dropped. (A line, not the whole list, is what grep and awk are given: a long line
    # makes grep -o slow beyond use.)
    Run_Module_Assistant "${CASA_BIN}" module list ${shipped:+--shipped} </dev/null >"${work}/list" 2>/dev/null || status=$?
    tr '{' '\n' <"${work}/list" >"${work}/lines" 2>/dev/null || true
    if [ "${status}" != 0 ] || ! grep -Eq '"modules": *\[' "${work}/lines" 2>/dev/null; then
        ${sudo_cmd} rm -rf "${work}" || true
        Show 3 "No module was updated: 'casaos module list' did not give the list of the modules (exit status ${status}). Each module keeps the version it has, and the Modules window offers the update."
        return 0
    fi
    # (a pipe and not a file of names: nothing here can end the install under set -e)
    names="$(awk '/^ *"name": *"/ { name = $0; sub(/^ *"name": *"/, "", name); i = index(name, "\""); name = i ? substr(name, 1, i - 1) : "" }
        /^ *"available": *true *[,}]/ && prev ~ /"update": *$/ { print name; name = "" }
        { prev = $0 }' "${work}/lines" 2>/dev/null | while IFS= read -r name; do
        if Valid_Module_Name "${name}"; then echo "${name}"; fi
    done | awk '!seen[$0]++' | tr '\n' ' ')" || names=""
    ${sudo_cmd} rm -rf "${work}" || true

    if [ -z "${names}" ]; then
        Show 2 "No installed module has a later version in the catalogue of this release."
        return 0
    fi
    if Running_Under_Update_Unit; then
        # shellcheck disable=SC2086 # (names, split on purpose)
        Hand_Off_Module_Updates ${shipped:+--shipped} ${names}
        return 0
    fi
    for name in ${names}; do
        Update_One_Module "${name}" ${shipped:+--shipped}
    done
    if [ -n "${MODULES_UPDATED}" ]; then
        Show 0 "Modules updated to the versions of this release: ${MODULES_UPDATED}."
    fi
    if [ -n "${MODULES_NOT_UPDATED}" ]; then
        Show 3 "Modules NOT updated, each at its old version unless its lines above say otherwise: ${MODULES_NOT_UPDATED}. Retry from the Modules window of the dashboard, or with: sudo casaos module update <name>"
    fi
}

# Podman beside Docker (--podman): the core's own command adds it, and casaos-uninstall takes
# it away with the same one. Best effort, as the modules: the exit status of this installer is
# the one ReCasaOS earned.
Install_Podman() {
    ((WITH_PODMAN)) || return 0
    # a core that does not have the command would start as a second server: its program is
    # asked for the command's own word first
    if ! grep -q CASAOS_PODMAN_RESULT "${CASA_BIN}" 2>/dev/null; then
        Show 3 "Podman was not added: ${CASA_BIN} does not have 'casaos podman'. ReCasaOS itself is installed and is not affected."
        return 0
    fi
    Show 2 "Adding Podman beside Docker (experimental)..."
    if ${sudo_cmd} "${CASA_BIN}" podman add </dev/null; then
        Show 0 "Podman is added beside Docker."
    else
        Show 3 "Podman was not added, see above. ReCasaOS itself is installed and is not affected. To try again: sudo casaos podman add"
    fi
}

###############################################################################
# Main                                                                        #
###############################################################################

#Usage
usage() {
    cat <<EOF
Usage: install.sh [options]
Valid options are:
    -p <build_dir>          Specify build directory (Local install)
    --allow-proxmox-host    Install on a Proxmox VE host anyway (Docker there cuts the network of
                            its virtual machines and containers)
    --no-telemetry          Turn anonymous statistics off (same as RECASAOS_TELEMETRY=0)
    --use-debian-archive    On Debian 11, when apt answers 404 Not Found for a package, take the
                            security repository from archive.debian.org and go on (same as
                            RECASAOS_DEBIAN_ARCHIVE=1); the first copy of sources.list is kept
    --module <name>         Once ReCasaOS runs, install this optional module (repeat the option
                            for more than one); the module catalogue of the release lists them
    --no-module-update      Do not update the installed optional modules to the versions of this
                            release's catalogue (same as RECASAOS_MODULE_UPDATE=0). Without it, a
                            module whose update fails keeps running at its old version
    --podman                Once ReCasaOS runs, add Podman beside Docker (experimental; Debian 13
                            or later, Ubuntu 24.04, Ubuntu 26.04 or later)
    -h                      Show this help message and exit
EOF
    exit "$1"
}

# "-:" makes getopts hand over a long option: --no-telemetry arrives as "-",
# with OPTARG=no-telemetry.
while getopts ":p:h-:" arg; do
    case "$arg" in
    p)
        BUILD_DIR=$OPTARG
        ;;
    h)
        usage 0
        ;;
    -)
        case "$OPTARG" in
        no-telemetry)
            NO_TELEMETRY=1
            ;;
        use-debian-archive)
            DEBIAN_ARCHIVE=1
            ;;
        allow-proxmox-host)
            ALLOW_PROXMOX_HOST=1
            ;;
        no-module-update)
            NO_MODULE_UPDATE=1
            ;;
        podman)
            WITH_PODMAN=1
            ;;
        module)
            # "--module name": getopts leaves the name as the next argument
            eval "module_name=\${${OPTIND}:-}"
            OPTIND=$((OPTIND + 1))
            Add_Requested_Module "${module_name}"
            ;;
        module=*)
            Add_Requested_Module "${OPTARG#module=}"
            ;;
        *)
            usage 1
            ;;
        esac
        ;;
    *)
        usage 1
        ;;
    esac
done
Validate_Module_Request
INSTALL_STAGE=start

# Existing CasaOS releases start this installer inside casaos.service. Move the
# real update into its own systemd unit before the installer stops CasaOS.
Detach_From_CasaOS_Service
Refuse_Docker_Install_On_Update

# Step 0 : Get Download Url Domain
# Step 1: Check ARCH
INSTALL_STAGE=arch
Check_Arch

# Step 2: Check OS
INSTALL_STAGE=os
Check_OS

# Step 3: Check Distribution
INSTALL_STAGE=distribution
Check_Distribution

# Step 4: Check System Required
INSTALL_STAGE=requirements
Check_Memory
Check_Disk
if Is_Artix_Dinit; then Install_Dinit_Support; fi

# Step 5: Install Depends
INSTALL_STAGE=depends
Update_Package_Resource
# the checks below use which, which the base system of Artix does not have
if Is_Artix_Dinit; then Install_Artix_Packages which; fi
if Is_Rocky_Or_Alma; then
    # EPEL only while a package it brings is missing: an update never sets it again
    command -v ntfs-3g >/dev/null 2>&1 || Enable_EPEL
    Install_Mergerfs_Rpm
fi
Install_Depends
Check_Dependency_Installation
if Is_Artix_Dinit; then Install_Dinit_Packages; fi
Install_SMB_Discovery_Depends
# a share lets its account into a folder another owner keeps by a POSIX ACL; without setfacl it hands the
# folder to the account, as before, so neither an install nor an update stops for it
Install_Optional_SMB_Discovery_Package acl setfacl share ||
    Show 3 "Optional share dependency acl is unavailable; a shared folder goes to its share account."

# Step 6: Check And Install Docker
INSTALL_STAGE=docker
Warn_Docker_On_Overlay
Check_Docker_Install

# Step 7: Configuration Addon
INSTALL_STAGE=addons
Configuration_Addons

# Step 8: Download And Install CasaOS
DownloadAndInstallCasaOS

# Step 9: Check Service Status
INSTALL_STAGE=services
Check_Service_status
Apply_Machine_Settings
if Is_Artix_Dinit; then
    # the storage comes back before Docker at the next start
    ${sudo_cmd} systemctl enable casaos-local-storage-first >/dev/null 2>&1 || Show 3 "Could not enable casaos-local-storage-first."
    ${sudo_cmd} systemctl enable --now smb >/dev/null 2>&1 || Show 3 "Could not start Samba: see /var/log/dinit/smbd.log."
    # enabled by the discovery setup while Samba did not run yet
    ! ${sudo_cmd} systemctl is-enabled --quiet casaos-wsdd ||
        ${sudo_cmd} systemctl start casaos-wsdd >/dev/null 2>&1 || Show 3 "Could not start casaos-wsdd: see /var/log/dinit/casaos-wsdd.log."
fi
${sudo_cmd} rm -f "${CASA_UNDO_DIR}/running"
INSTALL_COMPLETED=1
# a release that runs and passed its check: a copy kept aside is no longer needed
${sudo_cmd} rm -rf "${CASA_UNDO_DIR}" "${CASA_UNDO_DIR}.kept"
Refresh_CasaMOD_Backup

# The dashboard's update dialog waits for this line in its log.
if ! [[ -t 1 ]]; then
    Show 0 "CasaOS upgrade successfully"
fi

# The modules asked for with --module, then the installed modules updated to this
# release's catalogue; whatever happens to them, the exit status of this script
# stays the one of the install above
Install_Modules
Update_Installed_Modules
Install_Podman

# Step 10: Clear Term and Show Welcome Banner
Welcome_Banner

# Step 11: Anonymous statistics, on or off, and how to turn them off
