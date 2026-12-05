#!/usr/bin/env bash
#
# Assemble a CasaOS-Install release from components that have already been
# released by their own repositories.
#
# Nothing is compiled here for the release, but for one thing: when the release
# carries a module catalogue the pinned core is built for the machine that runs
# the build, and run, to prove that it has `casaos module` (see
# prove_modules_core). Each Go service publishes its own tarballs and a
# checksums.txt from its own release workflow; this script fetches those
# checksums and writes them into install.sh, so the digests the installer
# verifies against are never typed by hand. Two consecutive releases once
# existed only to fix a mistyped digest - that is the failure this removes.
# The dashboard's release and IceWhale's App Store release publish none; those
# two digests are computed here from the tarball as published (see
# compute_checksum).
#
# The App Store seed is the one asset still fetched from IceWhale, and only at
# release time: it is the snapshot the installer needs for a new box to come up
# with a populated store. It is mirrored into OUTPUT_DIR, published as an asset
# of our own release, and pinned by the digest of the copy we publish, so a new
# install no longer depends on IceWhale's release still existing. This changes
# nothing about who curates the catalogue: AppManagement keeps polling
# IceWhale's live store feed at run time.
#
# What it produces, in OUTPUT_DIR:
#   install.sh            the installer with every tag and digest filled in
#   casaos-uninstall      the uninstaller, served from our release rather than
#                         from a third party's web server; the oldest core that
#                         has `casaos module` (MODULES_MIN_CORE_TAG) is written
#                         into it, and its digest into install.sh like the
#                         packages'
#   linux-all-appstore-<tag>.tar.gz
#                         IceWhale's App Store seed as published, mirrored so a
#                         new install does not depend on their release
#   linux-zz-casaos-compat-overlay-<tag>.tar.gz
#                         the setup scripts of the six components, plus the
#                         release marker read by the in-app updater
#   version.json          what the in-app updater polls: the tag, when this
#                         bundle was built, and the CHANGELOG.md section of
#                         this release
#   release-notes.md      that same section, the body of the GitHub release
#   components.lock       the exact commits and tags this release was cut from
#   modules-catalogue-<tag>.json
#                         the modules this release can install, only when
#                         release/modules.env lists any; install.sh carries the
#                         digest of it, and carries none when there is no file.
#                         It is built only for a core that has been shown to
#                         read it: see prove_modules_core
#   checksums.txt         digests of everything above
#
# Inputs:
#   release/components.env   tags and commits of every component
#   release/modules.env      tag, commit, repository and tier of every module
#                            (comments only while no module is offered)
#   WORKSPACE_ROOT           directory holding the six component checkouts,
#                            each at the commit pinned in components.env
#                            (default: the parent of this repository)
#   GITHUB_OWNER             account the component releases live under
#                            (default: ReCasaOS)
#   CHECKSUMS_BASE_URL       where to fetch <repo>/releases/download/<tag>/checksums.txt
#                            of the six Go services, and the dashboard tarball,
#                            from; defaults to GitHub under GITHUB_OWNER. A
#                            file:// URL pointing at a local tree lets the whole
#                            thing be exercised before any release exists.
#   UPSTREAM_BASE_URL        where to fetch the App Store seed tarball from
#                            (default: https://github.com/IceWhaleTech)
#   MODULES_GIT_BASE_URL     where the repositories of the modules are, to read
#                            the commit a module's tag names (default:
#                            CHECKSUMS_BASE_URL)
#   PYTHON                   the interpreter of scripts/build-modules-catalogue.py,
#                            which is the one reader of release/modules.env
#                            (python3; 3.12, the Unicode tables of the Go that
#                            builds the core)
#   MODULES_PROBE_TIMEOUT    seconds the pinned core is given to answer
#                            `casaos module list` before it is killed (30);
#                            only for a release that lists modules, which also
#                            needs Go in PATH

set -euo pipefail

readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly INSTALLER_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
readonly WORKSPACE_ROOT="${WORKSPACE_ROOT:-$(cd "${INSTALLER_ROOT}/.." && pwd)}"
readonly COMPONENT_LOCK="${INSTALLER_ROOT}/release/components.env"
readonly MODULES_LOCK="${INSTALLER_ROOT}/release/modules.env"
readonly GITHUB_OWNER="${GITHUB_OWNER:-ReCasaOS}"
readonly CHECKSUMS_BASE_URL="${CHECKSUMS_BASE_URL:-https://github.com/${GITHUB_OWNER}}"
readonly UPSTREAM_BASE_URL="${UPSTREAM_BASE_URL:-https://github.com/IceWhaleTech}"
readonly RCLONE_BASE_URL="${RCLONE_BASE_URL:-https://github.com/rclone}"
readonly RESTIC_BASE_URL="${RESTIC_BASE_URL:-https://github.com/restic}"
readonly MERGERFS_BASE_URL="${MERGERFS_BASE_URL:-https://github.com/trapexit}"
readonly MODULES_GIT_BASE_URL="${MODULES_GIT_BASE_URL:-${CHECKSUMS_BASE_URL}}"
readonly PYTHON="${PYTHON:-python3}"

# The oldest core that has `casaos module`. A core older than this, given "module",
# does not know it and starts as a server, a second one beside the running one; so a
# release that carries a module catalogue has to pin a core of this version or later
# (build_modules_catalogue refuses to build one otherwise), and install.sh and
# casaos-uninstall are given the same value here, to check the core they find on the
# box before they run `module`. It is the tag of the core release that brought
# `casaos module`, and it must match that tag. This is the only place it is written.
# It is a number that nothing proves: the check against CASAOS_TAG is the early, cheap
# one, and what counts is prove_modules_core, which builds the pinned core and runs its
# `module list` on the catalogue.
readonly MODULES_MIN_CORE_TAG="v0.4.75"

# shellcheck source=../release/components.env
source "${COMPONENT_LOCK}"

readonly RELEASE_TAG="${CASAOS_RELEASE_TAG}"
readonly OUTPUT_DIR="${1:-${INSTALLER_ROOT}/dist}"
readonly OVERLAY_FILE="linux-zz-casaos-compat-overlay-${RELEASE_TAG}.tar.gz"
readonly APPSTORE_SEED_FILE="linux-all-appstore-${CASAOS_APPSTORE_TAG}.tar.gz"

readonly COMPONENT_DIRS=(
    "CasaOS-Gateway:${CASAOS_GATEWAY_COMMIT}"
    "CasaOS-UserService:${CASAOS_USER_SERVICE_COMMIT}"
    "CasaOS:${CASAOS_COMMIT}"
    "CasaOS-LocalStorage:${CASAOS_LOCAL_STORAGE_COMMIT}"
    "CasaOS-MessageBus:${CASAOS_MESSAGE_BUS_COMMIT}"
    "CasaOS-AppManagement:${CASAOS_APP_MANAGEMENT_COMMIT}"
)

fail() {
    echo "$*" >&2
    exit 1
}

# shellcheck source=lib-fetch.sh
source "${SCRIPT_DIR}/lib-fetch.sh"

verify_repo_commit() {
    local repo_name="$1"
    local expected_commit="$2"
    local repo_path="${WORKSPACE_ROOT}/${repo_name}"
    local actual_commit

    [[ -d "${repo_path}/.git" ]] || fail "${repo_name} is not checked out at ${repo_path}."

    actual_commit="$(git -C "${repo_path}" rev-parse HEAD)"
    if [[ "${actual_commit}" != "${expected_commit}"* ]]; then
        fail "${repo_name} is at ${actual_commit}; expected ${expected_commit}."
    fi

    if ! git -C "${repo_path}" diff --quiet -- || ! git -C "${repo_path}" diff --cached --quiet --; then
        fail "${repo_name} has uncommitted tracked changes; refusing to package it."
    fi
}

for entry in "${COMPONENT_DIRS[@]}"; do
    verify_repo_commit "${entry%%:*}" "${entry#*:}"
done

readonly STAGING_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/casaos-release-bundle.XXXXXX")"
trap 'rm -rf "${STAGING_ROOT}"' EXIT

mkdir -p "${OUTPUT_DIR}"

# fetch_checksum <base url> <repo> <tag> <asset> [checksum file]
# Prints the SHA-256 of one asset as published by that repository's release.
# The file is checksums.txt, as GoReleaser names it, unless the release names
# it otherwise (rclone publishes SHA256SUMS).
fetch_checksum() {
    local base="$1" repo="$2" tag="$3" asset="$4" file="${5:-checksums.txt}"
    local url="${base}/${repo}/releases/download/${tag}/${file}"
    local sum

    sum="$(curl -fsSL --retry 5 --retry-delay 10 "${url}" | awk -v a="${asset}" '($2 == a || $2 == "*" a) { print $1; exit }')"
    [[ -n "${sum}" ]] || fail "No digest for ${asset} in ${url}."
    [[ "${sum}" =~ ^[0-9a-f]{64}$ ]] || fail "Malformed digest for ${asset}: ${sum}"

    echo "${sum}"
}

# compute_checksum <base url> <repo> <tag> <asset> [keep dir]
# Prints the SHA-256 of one asset computed from the asset itself, for the two
# releases that publish no checksums.txt (the dashboard, the App Store). This
# pins the asset as it is at bundle time: an asset replaced after the bundle is
# refused by every later install; an asset already replaced when the bundle is
# made is pinned as found. An empty body or one that is not a gzip tarball is
# refused rather than pinned. A keep directory leaves the download there to be
# republished, so the digest pinned is the digest of the copy we serve.
compute_checksum() {
    local base="$1" repo="$2" tag="$3" asset="$4" keep_dir="${5:-${STAGING_ROOT}}"
    local url="${base}/${repo}/releases/download/${tag}/${asset}"
    local file="${keep_dir}/${asset}"

    fetch_tarball "${url}" "${file}"
    sha256sum "${file}" | awk '{ print $1 }'
}

# create_archive <stage dir> <output file>
# The overlay's digest is written into install.sh, so the same tree must give
# the same bytes wherever it is packaged: entries are sorted by name, owner and
# group are 0 with no names, and every mtime is a fixed instant in UTC rather
# than the local clock; gzip -n leaves the name and time out of the header.
# The format is gnu, not ustar, because ustar is not stable across tar
# releases: for a regular file tar 1.34 writes devmajor and devminor as octal
# zeros where tar 1.35 leaves them null, which is 259 differing bytes and a
# different digest for the same tree. Both versions leave them null in gnu
# format, so the release runner and a local rebuild agree.
create_archive() {
    local stage_dir="$1"
    local output_file="$2"

    COPYFILE_DISABLE=1 tar --format=gnu --sort=name --owner=0 --group=0 --numeric-owner \
        --mtime='2020-01-01 00:00:00 UTC' -C "${stage_dir}" -cf - build | gzip -n >"${output_file}"
}

package_overlay() {
    local stage_dir="${STAGING_ROOT}/overlay"
    local setup_dir="${stage_dir}/build/scripts/setup/script.d"

    mkdir -p "${setup_dir}"
    install -m 0755 "${WORKSPACE_ROOT}/CasaOS-Gateway/build/scripts/setup/script.d/01-setup-gateway.sh" "${setup_dir}/"
    install -m 0755 "${WORKSPACE_ROOT}/CasaOS-UserService/build/scripts/setup/script.d/02-setup-user-service.sh" "${setup_dir}/"
    install -m 0755 "${WORKSPACE_ROOT}/CasaOS/build/scripts/setup/script.d/03-setup-casaos.sh" "${setup_dir}/"
    install -m 0755 "${WORKSPACE_ROOT}/CasaOS-LocalStorage/build/scripts/setup/script.d/04-setup-local-storage.sh" "${setup_dir}/"
    install -m 0755 "${WORKSPACE_ROOT}/CasaOS-MessageBus/build/scripts/setup/script.d/05-setup-message-bus.sh" "${setup_dir}/"
    install -m 0755 "${WORKSPACE_ROOT}/CasaOS-AppManagement/build/scripts/setup/script.d/06-setup-app-management.sh" "${setup_dir}/"

    mkdir -p "${stage_dir}/build/sysroot/var/lib/casaos"
    printf '%s\n' "${RELEASE_TAG}" >"${stage_dir}/build/sysroot/var/lib/casaos/fork-release"

    create_archive "${stage_dir}" "${OUTPUT_DIR}/${OVERLAY_FILE}"
    echo "Packaged compatibility overlay as ${OVERLAY_FILE}"
}

# check_core_for_modules
# A release that lists modules has to pin a core that has `casaos module` (see
# MODULES_MIN_CORE_TAG): the pinned tag is compared as three numbers, so v0.4.9 is
# older than v0.4.75, and a tag that is not v<number>.<number>.<number> is refused.
check_core_for_modules() {
    [[ "${CASAOS_TAG}" =~ ^v[0-9]{1,6}\.[0-9]{1,6}\.[0-9]{1,6}$ ]] ||
        fail "release/modules.env lists modules, but the core this release pins (CASAOS_TAG=${CASAOS_TAG}) is not a tag of the form v<number>.<number>.<number>, so it cannot be checked against ${MODULES_MIN_CORE_TAG}, the first core that has 'casaos module'."
    [[ "$(printf '%s\n' "${MODULES_MIN_CORE_TAG}" "${CASAOS_TAG}" | sort -V | head -n 1)" == "${MODULES_MIN_CORE_TAG}" ]] ||
        fail "release/modules.env lists modules, but the core this release pins (CASAOS_TAG=${CASAOS_TAG}) is older than ${MODULES_MIN_CORE_TAG}, the first core that has 'casaos module': an older core given 'module' would start as a second server. Pin a core of ${MODULES_MIN_CORE_TAG} or later in release/components.env, or list no module."
    [[ -d "${WORKSPACE_ROOT}/CasaOS/pkg/modulecmd" ]] ||
        fail "release/modules.env lists modules, but the core checkout at ${WORKSPACE_ROOT}/CasaOS (CASAOS_COMMIT=${CASAOS_COMMIT}) has no pkg/modulecmd: it does not have 'casaos module'. Pin a core that has it in release/components.env, or list no module."
}

# fill_modules_min_core_tag <file>
# Writes MODULES_MIN_CORE_TAG into install.sh and casaos-uninstall, which check the core they
# find on the box against it before they run `casaos module`.
fill_modules_min_core_tag() {
    local target="$1"

    [[ "${MODULES_MIN_CORE_TAG}" =~ ^v[0-9]{1,6}\.[0-9]{1,6}\.[0-9]{1,6}$ ]] || fail "MODULES_MIN_CORE_TAG is not a tag: ${MODULES_MIN_CORE_TAG}"
    sed -i "s|__CASAOS_MODULES_MIN_CORE_TAG__|${MODULES_MIN_CORE_TAG}|g" "${target}"
}

# refuse_catalogue <sentence>
# Stops the build, and takes the catalogue that was written with it: a catalogue that has not
# been proved is neither published nor named in install.sh.
refuse_catalogue() {
    [[ -z "${MODULES_CATALOGUE_FILE:-}" ]] || rm -f "${MODULES_CATALOGUE_FILE}"
    MODULES_CATALOGUE_FILE=""
    fail "$@"
}

# build_probe_core <output file>
# Builds the core that this release pins, for the machine that runs the build, from the checkout
# at CASAOS_COMMIT that verify_repo_commit has checked has no change to a tracked file; the way
# build-casaos-binaries.sh builds it, for the host alone. Nothing else is run on a binary that
# was not built here, from that commit.
build_probe_core() {
    local out="$1"

    command -v go >/dev/null 2>&1 ||
        refuse_catalogue "Go is needed to build the core that this release pins, to prove that it has 'casaos module', and there is none in PATH."
    (
        cd "${WORKSPACE_ROOT}/CasaOS" &&
            # The API code of the core is generated, and git does not hold it.
            env -u GOOS -u GOARCH -u GOARM go generate &&
            env -u GOOS -u GOARCH -u GOARM CGO_ENABLED=0 \
                go build -buildvcs=false -trimpath -tags "musl netgo osusergo" -o "${out}" .
    ) || refuse_catalogue "The core that this release pins (CasaOS at ${CASAOS_COMMIT}) could not be built, so it could not be proved to have 'casaos module'."
}

# prove_modules_core <catalogue>
# The tag number that check_core_for_modules compares is a belief about which core release
# brought `casaos module`, and nothing proves it: a core that does not have the subcommand,
# given `module`, starts as a second server and never ends. So the core that is shipped is
# built here and run on the catalogue that was built: its `module list` has to print one JSON
# object that says the catalogue is fine and lists every module of modules.env (see
# `build-modules-catalogue.py proof`). That is the real reader of the real core reading the real
# catalogue, which also leaves no room for the python copy of its rules to drift.
# The run is a probe and is kept small: only a binary built here from the pinned commit, and
# only when the string that the assistant has and an old core has not is in it, so an old core
# is never started; with nothing on its input, a time limit and a limit on what it may write,
# an environment of its own with nothing of this job's, and as nobody when this runs as root.
prove_modules_core() {
    local catalogue="$1"
    local dir="${STAGING_ROOT}/proof" limit="${MODULES_PROBE_TIMEOUT:-30}"
    local core="${STAGING_ROOT}/proof/casaos" as=() status=0 said

    mkdir -p "${dir}"
    chmod 0755 "${dir}"
    build_probe_core "${core}"

    [[ "$(grep -ac 'CASAOS_MODULE_RESULT' "${core}" || true)" -ge 1 ]] ||
        refuse_catalogue "The core that this release pins (CasaOS at ${CASAOS_COMMIT}) has no module assistant: the string CASAOS_MODULE_RESULT is not in the binary built from it. It was not run: an old core given 'module' starts as a second server."

    cp "${catalogue}" "${dir}/catalogue.json"
    chmod 0644 "${dir}/catalogue.json"
    if [[ "$(id -u)" == 0 ]] && command -v setpriv >/dev/null 2>&1; then
        chmod 0711 "${STAGING_ROOT}"
        as=(setpriv --reuid=65534 --regid=65534 --clear-groups)
    fi
    (
        ulimit -f 2048 2>/dev/null || true
        cd "${dir}"
        exec timeout -k 5 "${limit}" ${as[@]+"${as[@]}"} \
            env -i PATH="${PATH}" HOME="${dir}" CASAOS_MODULE_TEST=1 CASAOS_MODULE_CATALOGUE="${dir}/catalogue.json" \
            "${core}" module list </dev/null >"${dir}/out" 2>"${dir}/err"
    ) || status=$?
    case "${status}" in
    0) ;;
    124 | 137)
        refuse_catalogue "The core that this release pins (CasaOS at ${CASAOS_COMMIT}) did not answer 'casaos module list' within ${limit} seconds and was killed."
        ;;
    *)
        said="$(head -c 300 "${dir}/err" | tr -c '[:print:]\n' '?')"
        refuse_catalogue "The core that this release pins (CasaOS at ${CASAOS_COMMIT}) failed 'casaos module list' with status ${status}: ${said}"
        ;;
    esac
    "${PYTHON}" "${SCRIPT_DIR}/build-modules-catalogue.py" proof "${MODULES_LOCK}" "${dir}/out" ||
        refuse_catalogue "The core that this release pins (CasaOS at ${CASAOS_COMMIT}) does not read the module catalogue that was built, or does not list its modules (see above)."
    echo "Proved: the core at ${CASAOS_COMMIT} reads the module catalogue and lists its modules."
}

# build_modules_catalogue
# Writes OUTPUT_DIR/modules-catalogue-<release tag>.json from release/modules.env
# and sets MODULES_CATALOGUE_FILE to it. With no module in modules.env there is no
# catalogue: the variable stays empty and nothing is fetched. For each module the
# checksums.txt of its release and the two archives that file names are fetched
# by scripts/stage-modules.sh (which the repository of the online catalogue runs
# too) the way the components' are (curl -fsSL from CHECKSUMS_BASE_URL, the digest of
# an archive being the one its own release publishes), and
# build-modules-catalogue.py judges what came: one module that cannot be fetched
# or does not hold stops the whole bundle, and no half catalogue is left behind.
# The catalogue is shipped only once the pinned core has been shown to read it
# (prove_modules_core). That python script is the one reader of modules.env, and the one
# to say that it holds no module: grep and python do not end a line in the same places, and
# a file that cannot be read is not a file with no module in it.
build_modules_catalogue() {
    local list stage name owner
    local file="${OUTPUT_DIR}/modules-catalogue-${RELEASE_TAG}.json"

    MODULES_CATALOGUE_FILE=""
    rm -f "${OUTPUT_DIR}"/modules-catalogue-*.json

    list="$("${PYTHON}" "${SCRIPT_DIR}/build-modules-catalogue.py" list "${MODULES_LOCK}")" || fail "release/modules.env is not valid, or cannot be read, or ${PYTHON} could not run."

    # no module: this release offers none
    [[ -n "${list}" ]] || return 0

    # the catalogue of a release holds the modules of ReCasaOS only: said before anything is fetched
    while read -r name _ _ _ _ owner; do
        [[ "${owner}" == ReCasaOS ]] || fail "Module ${name} is of ${owner}: the catalogue of a release only holds the modules of ReCasaOS."
    done <<<"${list}"

    # before anything is fetched: no catalogue for a core that cannot run its assistant
    check_core_for_modules

    stage="${STAGING_ROOT}/modules"
    # (the two variables are readonly and not exported: env hands them to the script that fetches, which says why it stops; a prefix assignment
    # to a readonly variable would be an error of this shell)
    env CHECKSUMS_BASE_URL="${CHECKSUMS_BASE_URL}" PYTHON="${PYTHON}" bash "${SCRIPT_DIR}/stage-modules.sh" "${MODULES_LOCK}" "${stage}" || exit 1

    "${PYTHON}" "${SCRIPT_DIR}/build-modules-catalogue.py" build --git-base "${MODULES_GIT_BASE_URL}" --out "${file}" "${MODULES_LOCK}" "${stage}" ||
        fail "The module catalogue was not built."
    MODULES_CATALOGUE_FILE="${file}"
    prove_modules_core "${file}"
}

# fill_catalogue_digest <install.sh>
# The digest of the catalogue goes into install.sh like the others, and is empty
# when this release has none: install.sh then installs no catalogue and refuses
# --module before it changes anything.
fill_catalogue_digest() {
    local target="$1" sum=""

    if [[ -n "${MODULES_CATALOGUE_FILE}" ]]; then
        sum="$(sha256sum "${MODULES_CATALOGUE_FILE}" | awk '{ print $1 }')"
        [[ "${sum}" =~ ^[0-9a-f]{64}$ ]] || fail "No digest for ${MODULES_CATALOGUE_FILE}."
    fi
    sed -i "s|__CASAOS_MODULE_CATALOGUE_SHA256__|${sum}|g" "${target}"
}

# fill_installer <output install.sh>
# Every value install.sh needs at run time is a placeholder in the committed
# script and is written here from components.env and the published checksums.
# Each digest goes through an assignment, not straight into sed's argument: a
# failed command substitution inside an argument is not a failure of the
# command under set -e, and would have written an empty digest.
fill_installer() {
    local target="$1"
    local key value sum

    install -m 0755 "${INSTALLER_ROOT}/install.sh" "${target}"

    while IFS='=' read -r key value; do
        [[ -n "${key}" && "${key}" != \#* ]] || continue
        sed -i "s|__${key}__|${value}|g" "${target}"
    done <"${COMPONENT_LOCK}"

    local overlay_sum
    overlay_sum="$(sha256sum "${OUTPUT_DIR}/${OVERLAY_FILE}" | awk '{ print $1 }')"
    sed -i "s|__CASAOS_COMPAT_OVERLAY_SHA256__|${overlay_sum}|g" "${target}"

    # the uninstaller as it will be served, already copied into OUTPUT_DIR
    local uninstall_sum
    uninstall_sum="$(sha256sum "${OUTPUT_DIR}/casaos-uninstall" | awk '{ print $1 }')"
    sed -i "s|__CASAOS_UNINSTALL_SHA256__|${uninstall_sum}|g" "${target}"

    # base url, placeholder stem, repository, tag, asset name stem: one line
    # per package released per architecture with a checksums.txt
    local spec base stem repo tag name
    local arch upper
    for arch in amd64 arm64 arm-7; do
        upper="${arch//-/}"
        upper="${upper^^}"

        for spec in \
            "${CHECKSUMS_BASE_URL} CASAOS_GATEWAY_SHA256 CasaOS-Gateway ${CASAOS_GATEWAY_TAG} casaos-gateway" \
            "${CHECKSUMS_BASE_URL} CASAOS_MESSAGE_BUS_SHA256 CasaOS-MessageBus ${CASAOS_MESSAGE_BUS_TAG} casaos-message-bus" \
            "${CHECKSUMS_BASE_URL} CASAOS_USER_SERVICE_SHA256 CasaOS-UserService ${CASAOS_USER_SERVICE_TAG} casaos-user-service" \
            "${CHECKSUMS_BASE_URL} CASAOS_LOCAL_STORAGE_SHA256 CasaOS-LocalStorage ${CASAOS_LOCAL_STORAGE_TAG} casaos-local-storage" \
            "${CHECKSUMS_BASE_URL} CASAOS_APP_MANAGEMENT_SHA256 CasaOS-AppManagement ${CASAOS_APP_MANAGEMENT_TAG} casaos-app-management" \
            "${CHECKSUMS_BASE_URL} CASAOS_CORE_SHA256 CasaOS ${CASAOS_TAG} casaos"; do
            read -r base stem repo tag name <<<"${spec}"
            sum="$(fetch_checksum "${base}" "${repo}" "${tag}" "linux-${arch}-${name}-${tag}.tar.gz")"
            sed -i "s|__${stem}_${upper}__|${sum}|g" "${target}"
        done
    done

    sum="$(compute_checksum "${CHECKSUMS_BASE_URL}" CasaOS-UI "${CASAOS_UI_TAG}" "linux-all-casaos-${CASAOS_UI_TAG}.tar.gz")"
    sed -i "s|__CASAOS_UI_SHA256__|${sum}|g" "${target}"

    # rclone, from its own release. Until now the installer ran rclone.org's
    # install script, which installs whatever is current that day, while
    # claiming a target of v1.61.1 that nothing ever installed -- so every
    # upgrade found a version other than the one it named, removed it, and
    # installed the current one again. It is pinned like everything else now:
    # one version, one digest per architecture, verified before it is unpacked.
    # rclone names the 32-bit ARM build arm-v7 where the components say arm-7.
    local rclone_arch
    for arch in amd64 arm64 arm-7; do
        upper="${arch//-/}"
        upper="${upper^^}"
        rclone_arch="${arch/arm-7/arm-v7}"
        sum="$(fetch_checksum "${RCLONE_BASE_URL}" rclone "${RCLONE_TAG}" "rclone-${RCLONE_TAG}-linux-${rclone_arch}.zip" SHA256SUMS)"
        sed -i "s|__RCLONE_SHA256_${upper}__|${sum}|g" "${target}"
    done

    # restic, from its own release, for the backup destinations that are switched
    # to it. Its archives are named for the version without the v, and it calls the
    # 32-bit ARM build arm where the components say arm-7. It publishes SHA256SUMS.
    local restic_arch
    for arch in amd64 arm64 arm-7; do
        upper="${arch//-/}"
        upper="${upper^^}"
        restic_arch="${arch/arm-7/arm}"
        sum="$(fetch_checksum "${RESTIC_BASE_URL}" restic "${RESTIC_TAG}" "restic_${RESTIC_TAG#v}_linux_${restic_arch}.bz2" SHA256SUMS)"
        sed -i "s|__RESTIC_SHA256_${upper}__|${sum}|g" "${target}"
    done

    # mergerfs, from its own project, for Rocky Linux and AlmaLinux (no package
    # in the system or in EPEL). The project publishes no checksum file, so the
    # digest is that of each rpm as seen the day of the release: a weaker
    # protection than rclone's, which comes from the project's SHA256SUMS.
    local el rpm_arch rpm_file
    for el in 9 10; do
        for rpm_arch in x86_64 aarch64; do
            rpm_file="${STAGING_ROOT}/mergerfs-${MERGERFS_TAG}-1.el${el}.${rpm_arch}.rpm"
            curl -fsSL --retry 5 --retry-delay 10 -o "${rpm_file}" \
                "${MERGERFS_BASE_URL}/mergerfs/releases/download/${MERGERFS_TAG}/${rpm_file##*/}" ||
                fail "Could not download ${rpm_file##*/} from the mergerfs release ${MERGERFS_TAG}."
            sum="$(sha256sum "${rpm_file}" | awk '{ print $1 }')"
            sed -i "s|__MERGERFS_SHA256_EL${el}_${rpm_arch^^}__|${sum}|g" "${target}"
        done
    done
    sum="$(compute_checksum "${UPSTREAM_BASE_URL}" CasaOS-AppStore "${CASAOS_APPSTORE_TAG}" "${APPSTORE_SEED_FILE}" "${OUTPUT_DIR}")"
    sed -i "s|__CASAOS_APPSTORE_SHA256__|${sum}|g" "${target}"

    fill_catalogue_digest "${target}"
    fill_modules_min_core_tag "${target}"

    if grep -qE '__[A-Z][A-Z0-9_]*__' "${target}"; then
        echo "Unfilled placeholders remain in install.sh:" >&2
        grep -oE '__[A-Z][A-Z0-9_]*__' "${target}" | sort -u >&2
        exit 1
    fi

    bash -n "${target}"
}

# release_notes
# Prints the CHANGELOG.md section of this release: its "## [x.y.z]" heading
# up to the next release heading. The updater dialog renders it as Markdown.
# Its "Docs:" line (and the blank line after it) is left out: it tells whoever
# makes the release what the docs got, not the owner of a box.
release_notes() {
    local heading="## [${RELEASE_TAG#v}]"
    local notes

    notes="$(awk -v h="${heading}" '
        /^## / { p = (substr($0, 1, length(h)) == h) }
        p && /^Docs: / { skip = 1; next }
        skip && /^\r?$/ { skip = 0; next }
        { skip = 0 }
        p' "${INSTALLER_ROOT}/CHANGELOG.md")"
    [[ -n "${notes}" ]] || fail "CHANGELOG.md has no section for ${RELEASE_TAG}."

    echo "${notes}"
}

# json_string <text>
# Prints text as a JSON string literal.
# ponytail: escapes what Markdown prose contains; other control characters
# would need jq, which the local machines this runs on do not have.
json_string() {
    local s="$1"

    s="${s//\\/\\\\}"
    s="${s//\"/\\\"}"
    s="${s//$'\r'/\\r}"
    s="${s//$'\n'/\\n}"
    s="${s//$'\t'/\\t}"

    printf '"%s"' "${s}"
}

write_version_manifest() {
    local notes
    notes="$(release_notes)"
    printf '%s\n' "${notes}" >"${OUTPUT_DIR}/release-notes.md"

    # published_at is when this bundle was built, in UTC: a box that updates
    # itself installs a release only once it is 24 hours old, and never one
    # without it. Cores older than automatic updates ignore the key.
    printf '{\n  "version": "%s",\n  "published_at": "%s",\n  "change_log": %s\n}\n' \
        "${RELEASE_TAG}" \
        "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
        "$(json_string "${notes}"$'\n\n'"https://github.com/${GITHUB_OWNER}/CasaOS-Install/releases/tag/${RELEASE_TAG}")" \
        >"${OUTPUT_DIR}/version.json"
}

write_checksums() {
    (
        cd "${OUTPUT_DIR}"
        sha256sum "${OVERLAY_FILE}" "${APPSTORE_SEED_FILE}" install.sh casaos-uninstall components.lock version.json ${MODULES_CATALOGUE_FILE:+"${MODULES_CATALOGUE_FILE##*/}"} >checksums.txt
        sha256sum install.sh >install.sh.sha256
    )
}

package_overlay
install -m 0755 "${INSTALLER_ROOT}/casaos-uninstall" "${OUTPUT_DIR}/casaos-uninstall"
fill_modules_min_core_tag "${OUTPUT_DIR}/casaos-uninstall"
build_modules_catalogue
fill_installer "${OUTPUT_DIR}/install.sh"
install -m 0644 "${COMPONENT_LOCK}" "${OUTPUT_DIR}/components.lock"
write_version_manifest
write_checksums

echo "Release bundle written to ${OUTPUT_DIR}"
