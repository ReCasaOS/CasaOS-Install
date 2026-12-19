#!/usr/bin/env bash
# announce-release.sh posts the latest release only, without any mention, with
# its notes as data, cut to what Discord takes; and without the secret nothing.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "${tmp}"' EXIT
mkdir "${tmp}/bin"

# gh: the latest tag when none is named, the named release otherwise
cat >"${tmp}/bin/gh" <<'STUB'
#!/usr/bin/env bash
if [ "$3" = "-R" ]; then echo "${STUB_LATEST}"; else cat "${STUB_RELEASE}"; fi
STUB
# curl: keeps what would have been posted
cat >"${tmp}/bin/curl" <<'STUB'
#!/usr/bin/env bash
while [ $# -gt 0 ]; do
    if [ "$1" = "--data-binary" ]; then cp "${2#@}" "${STUB_POSTED}"; fi
    shift
done
STUB
chmod +x "${tmp}/bin/gh" "${tmp}/bin/curl"

export PATH="${tmp}/bin:${PATH}" GITHUB_REPOSITORY=o/r STUB_LATEST=v1.0.1
export STUB_RELEASE="${tmp}/release.json" STUB_POSTED="${tmp}/posted.json"
export DISCORD_RELEASES_WEBHOOK=https://discord.invalid/hook

fail() {
    echo "FAIL: $1" >&2
    exit 1
}

notes='@everyone $(touch pwned) `id` "quoted"'
jq -n --arg b "${notes}" '{body: $b, url: "https://example.invalid/v1.0.1"}' >"${STUB_RELEASE}"

DISCORD_RELEASES_WEBHOOK= bash "${here}/announce-release.sh" v1.0.1 >/dev/null
[ ! -e "${STUB_POSTED}" ] || fail "posted without the secret"

bash "${here}/announce-release.sh" v1.0.0 >/dev/null
[ ! -e "${STUB_POSTED}" ] || fail "posted a release that is not the latest"

bash "${here}/announce-release.sh" v1.0.1 >/dev/null
jq -e --arg b "${notes}" '.allowed_mentions == {parse: []} and .embeds[0].description == $b
    and .embeds[0].title == "ReCasaOS v1.0.1" and .embeds[0].url == "https://example.invalid/v1.0.1"' \
    "${STUB_POSTED}" >/dev/null || fail "the message is not the release's"

jq -n '{body: ("x" * 5000), url: "u"}' >"${STUB_RELEASE}"
bash "${here}/announce-release.sh" v1.0.1 >/dev/null
jq -e '.embeds[0].description == ("x" * 3500) + "\n..."' "${STUB_POSTED}" >/dev/null ||
    fail "long notes are not cut at 3500 characters"

# a promotion by hand starts this workflow, an edit of the notes does not
workflow="${here}/../.github/workflows/announce-promoted.yml"
grep -qx '    types: \[released\]' "${workflow}" || fail "the workflow runs on more than released"
grep -qx '  contents: read' "${workflow}" || fail "the workflow is not read only"
if grep -qE ': write' "${workflow}"; then fail "the workflow can write"; fi

echo "ok: announce-release.sh announces the latest release only, mentioning nobody"
