#!/usr/bin/env bash
# release.yml must not offer a release to boxes before the install check has
# passed, and must not hand its write token to code it does not name:
#   - what it publishes is always a pre-release, and only a job that waits for
#     the install check makes it the latest release;
#   - every action is named by its commit, not by a tag its owner can move;
#   - no checkout leaves the token behind for the steps that follow;
#   - install.sh is signed in a job of its own, in the release-signing
#     environment, after the tests and before anything is published, and its
#     signature is published next to it.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
workflow="${1:-${here}/../.github/workflows/release.yml}"

fail() {
    echo "FAIL: $1" >&2
    exit 1
}

# job <name>: the lines of that job
job() {
    awk -v name="$1" '
        /^  [A-Za-z0-9_-]+:/ { inside = ($1 == name ":") }
        inside' "${workflow}"
}

grep -qE '^ +prerelease: true$' "${workflow}" ||
    fail "the release is not always published as a pre-release"
if grep -E '^ +(draft|make_latest): ' "${workflow}" | grep -vqE ': false$'; then
    fail "the publishing step can make the release a draft or the latest one"
fi

promote="$(job promote)"
[ -n "${promote}" ] || fail "no job promotes the release"
needs="$(printf '%s\n' "${promote}" | grep -E '^    needs:')" || fail "the promotion waits for nothing"
case "${needs}" in
*install-check*) ;;
*) fail "the promotion does not wait for the install check" ;;
esac
if printf '%s\n' "${promote}" | grep -E '^    if:' | grep -qE 'always\(\)|failure\(\)|cancelled\(\)'; then
    fail "the promotion runs even when the install check did not pass"
fi
if job publish | grep -vE '^ *#' | grep -qE 'gh release edit|--latest'; then
    fail "the job that publishes also promotes"
fi

# needs_of <job>: the needs line of that job
needs_of() { job "$1" | grep -E '^    needs:' || true; }

for name in assemble sign publish; do
    [ -n "$(job "${name}")" ] || fail "no ${name} job"
done
[ -z "$(job release)" ] || fail "the old release job is still there"
job sign | grep -qE '^    environment: release-signing$' || fail "the sign job is not in the release-signing environment"
case "$(needs_of sign)" in *assemble*) ;; *) fail "the sign job does not wait for the assembly and its tests" ;; esac
needs_of publish | grep -qE '[[:space:][,]sign([],[:space:]]|$)' || fail "the publish job does not wait for the signature"
if job publish | grep -E '^    if:' | grep -qE 'always\(\)|failure\(\)|cancelled\(\)'; then
    fail "the publication runs even when the signature did not pass"
fi
# publish checks that it publishes the install.sh that was signed, and that the
# build is recent: the automatic update counts its one-day wait from published_at
job sign | grep -qE '^      install_sha256: \$\{\{ steps\.[a-z_-]+\.outputs\.sha256 \}\}$' || fail "the sign job gives no digest of what it signed"
job publish | grep -qE 'needs\.sign\.outputs\.install_sha256' || fail "the publish job does not compare install.sh with what was signed"
job publish | grep -qF 'now - 21600' || fail "the publish job does not refuse a build older than 6 hours"
job publish | grep -qF 'the build is older than 6 hours: use Re-run all jobs to rebuild and sign again' || fail "the publish job does not say how to rebuild an old build"
job assemble | grep -qE '^          retention-days: 30$' || fail "dist is not kept for 30 days, as long as an approval can wait"
case "$(needs_of install-check)" in *publish*) ;; *) fail "the install check does not wait for the publication" ;; esac
job publish | grep -qE '^ +dist/install\.sh\.sig$' || fail "install.sh.sig is not among the published files"
job sign | grep -qE 'verify --pub release/installer-signing\.pub' || fail "the sign job does not check its signature with release/installer-signing.pub"
# the private key is given to the sign job only
others="$(grep -nE 'secrets\.INSTALLER_SIGNING_KEY' "${workflow}" | wc -l)"
in_sign="$(job sign | grep -cE 'secrets\.INSTALLER_SIGNING_KEY' || true)"
[ "${in_sign}" -ge 1 ] && [ "${others}" = "${in_sign}" ] || fail "the signing key is given to a job other than sign, or to none"
# only what publishes or promotes can write to the repository
grep -qE '^  contents: read$' "${workflow}" || fail "the workflow's own permissions are not read only"
for name in assemble sign install-check; do
    if job "${name}" | grep -qE '^ +contents: write$'; then fail "the ${name} job can write to the repository"; fi
done

# the announcement comes after the promotion, cannot write to the repository,
# cannot fail the release, and alone gets the Discord webhook
case "$(needs_of announce)" in *promote*) ;; *) fail "the announcement does not wait for the promotion" ;; esac
job announce | grep -qxF "    if: needs.promote.outputs.promoted == 'true'" || fail "a release that was not promoted is announced"
job announce | grep -qxF '    continue-on-error: true' || fail "a failed announcement fails the release"
if job announce | grep -qE '^ +(contents|id-token|attestations): write$'; then fail "the announce job can write"; fi
if job announce | grep -E 'uses: ' | grep -vqE 'uses: actions/checkout@'; then fail "the announce job runs an action other than the checkout"; fi
[ "$(grep -cE 'secrets\.DISCORD_RELEASES_WEBHOOK' "${workflow}")" = "$(job announce | grep -cE 'secrets\.DISCORD_RELEASES_WEBHOOK')" ] ||
    fail "the Discord webhook is given to a job other than announce"
job announce | grep -qF 'bash scripts/announce-release.sh "${GITHUB_REF_NAME}"' || fail "the announcement is not announce-release.sh's"

# build provenance and an SBOM: attested by the job that publishes, which alone
# gets the OIDC token
for p in id-token attestations; do
    job publish | grep -qE "^      ${p}: write$" || fail "the publish job cannot write ${p}"
    for name in assemble sign install-check promote; do
        if job "${name}" | grep -qE "^ +${p}: write$"; then fail "the ${name} job can write ${p}"; fi
    done
done
for a in attest-build-provenance attest-sbom sbom-action; do
    job publish | grep -qE "uses: [^ ]*${a}@" || fail "the publish job does not use ${a}"
done
job publish | grep -qE '^ +dist/install\.sh\.sig$' &&
    job publish | grep -qE '^ +subject-path: \|$' || fail "the publish job attests no archive"
job publish | grep -qE '^ +installer-.*\.spdx\.json$' || fail "the SBOM is not among the published files"

# a release ships only from a pushed tag: a workflow_dispatch, even on a tag, is
# a dry run of assemble
for name in sign publish; do
    job "${name}" | grep -qxF "    if: github.event_name == 'push' && github.ref_type == 'tag'" || fail "the ${name} job runs on more than a pushed tag"
done

# step_names <job>: the names of that job's steps, in order
step_names() { job "$1" | sed -n 's/^      - name: //p'; }

# right after the bundle is assembled, the pinned core has to trust the key of
# release/installer-signing.pub, and a tagged install.sh has to announce its tag
gate="Check that the pinned core trusts the signing key"
# held in a variable: grep -q would stop reading a long job and fail its pipe under pipefail
assemble="$(job assemble)"
[ "$(step_names assemble | grep -A1 -xF 'Assemble the release bundle' | tail -n 1)" = "${gate}" ] ||
    fail "the check of the core's keys does not come right after the assembly"
# the keys are those the pinned core really trusts: tools/core-keys built against it
grep -qxF '          bash scripts/check-core-keys.sh work/CasaOS release/installer-signing.pub' <<<"${assemble}" ||
    fail "assemble does not check the keys the pinned core trusts with scripts/check-core-keys.sh"
if grep -qF 'keys.go' <<<"${assemble}"; then fail "assemble reads keys.go as text instead of building against the core"; fi
root="${here}/.."
grep -qF 'go -C "${core}" run "${here}/tools/core-keys/main.go"' "${root}/scripts/check-core-keys.sh" ||
    fail "check-core-keys.sh does not build tools/core-keys against the core"
grep -qF 'installersig.Keys' "${root}/tools/core-keys/main.go" || fail "tools/core-keys does not print installersig.Keys"
grep -qF '! grep -qx "readonly CASAOS_INSTALL_RELEASE_TAG=\"${GITHUB_REF_NAME}\"" dist/install.sh' <<<"${assemble}" ||
    fail "assemble does not check that a tagged install.sh announces its tag"

# what is published is compared with what was signed right after the SBOM, before
# anything is attested or published
[ "$(step_names publish | grep -A4 -xF 'Generate the SBOM' | paste -sd'|')" = "Generate the SBOM|Check that what is published is what was signed, and recent|Attest build provenance|Attest the SBOM|Publish release assets" ] ||
    fail "the digest check does not come right after the SBOM, before the attestations and the publication"
files="$(job publish | sed -n '/^          files: |$/,/^          [a-z_]*:/p')"
[ "$(printf '%s\n' "${files}" | grep -xE ' +dist/install\.sh(\.sig)?' | tr -d ' ' | paste -sd' ')" = "dist/install.sh.sig dist/install.sh" ] ||
    fail "install.sh.sig is not published before install.sh"

# release.yml and the install check it calls, which runs with the same token
install_check="${2:-$(dirname "${workflow}")/install-check.yml}"

# the install check fails closed on the published signature: the asset list is
# read once (no gh ... | grep -q), and a release without install.sh.sig fails
# unless the check was started by hand
sig_step="$(sed -n "/- name: Check the published installer's signature$/,/- name: /p" "${install_check}")"
[ -n "${sig_step}" ] || fail "the install check does not check the published signature"
grep -qF 'assets="$(gh release view "${TAG}"' <<<"${sig_step}" || fail "the install check does not read the asset list first"
if grep -qE 'gh release view[^|]*\|[[:space:]]*grep' <<<"${sig_step}"; then fail "the install check pipes gh into grep"; fi
grep -qF 'EVENT: ${{ github.event_name }}' <<<"${sig_step}" &&
    grep -qF 'if [ "${EVENT}" != "workflow_dispatch" ]; then' <<<"${sig_step}" ||
    fail "a release checked by the release workflow may go without install.sh.sig"
unpinned="$(grep -HE '^ +(- )?uses: ' "${workflow}" "${install_check}" | grep -vE 'uses: (\./|[^@ ]+@[0-9a-f]{40}( |$))' || true)"
[ -z "${unpinned}" ] || fail "actions that are not named by their commit:
${unpinned}"

# ten legs, and no other, may fail without holding the release back: Debian 13 and Ubuntu 24.04 with Podman (experimental), Armbian's two (x86, arm64), whose images come
# from a server that was down for hours; Raspberry Pi OS's two (64-bit, 32-bit) and AlmaLinux's and Rocky Linux's four
# (9 and 10), on the owner's word (new legs, optional first, their links follow the newest image; the release-9 ones
# become blocking once seen green several times)
grep -qxF '    continue-on-error: ${{ matrix.optional == true }}' "${install_check}" ||
    fail "the legs of the install check do not read which of them is optional"
[ "$(grep -cE '^ +continue-on-error:' "${install_check}")" = 1 ] || fail "more than one place of the install check lets a failure pass"
optional="$(awk '/^          - name: /{name=$0} /^            optional: true$/{print name}' "${install_check}" | sed 's/^ *- name: //' | paste -sd'|')"
[ "${optional}" = "Debian 13 with Podman|Ubuntu 24.04 with Podman|AlmaLinux 9|AlmaLinux 10|Rocky Linux 9|Rocky Linux 10|Armbian (x86, Trixie)|Armbian (arm64, Trixie)|Raspberry Pi OS (arm64, Trixie)|Raspberry Pi OS 32-bit (arm64 kernel, Trixie)" ] ||
    fail "the optional legs of the install check are not Podman's two, AlmaLinux's two, Rocky Linux's two, Armbian's two and Raspberry Pi OS's two alone: ${optional}"
# a leg its job's timeout cuts is cancelled, not failed, and a cancelled leg cancels the run even when it is optional: the two
# steps of a leg that wait on the network end by themselves first, as failures
vm_job="$(awk '/^  vm:$/{on=1} on' "${install_check}")"
grep -qF 'timeout-minutes: ${{ matrix.timeout || 45 }}' <<<"${vm_job}" || fail "the legs of the install check have another timeout than the one their steps are bounded for"
grep -A1 -xF "      - name: The distribution's cloud image" <<<"${vm_job}" | grep -qE '^        # ' &&
    grep -A2 -xF "      - name: The distribution's cloud image" <<<"${vm_job}" | grep -qxF '        timeout-minutes: 12' ||
    fail "the download of a leg's image has no bound of its own"
grep -A2 -xF '      - name: Boot it' <<<"${vm_job}" | grep -qxF '        timeout-minutes: ${{ matrix.timeout && 45 || 20 }}' ||
    fail "the boot of a leg has no bound of its own"
[ "$(grep -cE 'curl -fsSI?L --max-time (600|60) ' <<<"${vm_job}")" = 5 ] && ! grep -qE 'curl -fsSI?L (-o |"\$\{(SUMS_URL|URL)\}")' <<<"${vm_job}" ||
    fail "a download of a leg's image may wait for ever"
# an Armbian image comes from the cache when vm-image-cache.yml has put it there: that workflow keeps the images of
# the same links, saves one only after its sum is checked, and names its actions by their commit
image_cache="${3:-$(dirname "${workflow}")/vm-image-cache.yml}"
links() { grep -oE 'url: https://dl\.armbian\.com/[^ ]+' "$1" | tr -d '\r' | sort; }
[ -n "$(links "${install_check}")" ] && [ "$(links "${install_check}")" = "$(links "${image_cache}")" ] ||
    fail "vm-image-cache.yml does not keep the images of the Armbian links the install check boots"
[ "$(grep -cF 'key: vm-image-${{ steps.image.outputs.file }}' "${install_check}" "${image_cache}" | awk -F: '{print $NF}' | paste -sd' ')" = "1 2" ] ||
    fail "the install check and vm-image-cache.yml do not name a cached image the same way"
awk '/sha256sum --check/{sum=NR} /uses: actions\/cache\/save@/{save=NR} END{exit !(sum && save && sum < save)}' "${image_cache}" ||
    fail "vm-image-cache.yml may save an image whose sum it has not checked"
unpinned="$(grep -HE '^ +(- )?uses: ' "${image_cache}" | grep -vE 'uses: (\./|[^@ ]+@[0-9a-f]{40}( |$))' || true)"
[ -z "${unpinned}" ] || fail "actions that are not named by their commit:
${unpinned}"

checkouts="$(grep -cE 'uses: actions/checkout@' "${workflow}" || true)"
without_token="$(grep -cE '^ +persist-credentials: false$' "${workflow}" || true)"
[ "${checkouts}" -gt 0 ] && [ "${checkouts}" = "${without_token}" ] ||
    fail "${checkouts} checkouts, ${without_token} of them leave no token behind"

echo "ok: release.yml signs install.sh in release-signing, publishes a pre-release with its signature, promotes it after the install check, which Armbian, Raspberry Pi OS, AlmaLinux and Rocky Linux alone may fail, and names its actions by commit"
