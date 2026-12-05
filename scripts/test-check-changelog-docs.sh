#!/usr/bin/env bash
# scripts/check-changelog-docs.sh: the newest release of CHANGELOG.md says what it did to the docs.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
check="${here}/check-changelog-docs.sh"
work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT
fail() { echo "FAIL: $*" >&2; exit 1; }

cat >"${work}/with.md" <<'EOF'
# Changelog

## [0.5.300] - 2026-12-10

Components: CasaOS-UI `v0.4.300` (was `v0.4.299`).

Docs: ReCasaOS/docs#12

### Fixed

- Something.

## [0.5.299] - 2026-12-09
EOF
bash "${check}" "${work}/with.md" >/dev/null || fail "a release with a Docs line is refused"

sed 's/^Docs: ReCasaOS\/docs#12$/Docs: none, no change a reader sees/' "${work}/with.md" >"${work}/none.md"
bash "${check}" "${work}/none.md" >/dev/null || fail "a release that says the docs need nothing is refused"

grep -v '^Docs:' "${work}/with.md" >"${work}/without.md"
if out="$(bash "${check}" "${work}/without.md" 2>&1)"; then fail "a release without a Docs line passes"; fi
case "${out}" in *"0.5.300"*) ;; *) fail "the refusal does not name the release: ${out}" ;; esac

# a Docs line of an older release does not count for the newest one
{ sed -n '1,/^## \[0.5.299\]/p' "${work}/without.md"; printf '\nDocs: ReCasaOS/docs#11\n'; } >"${work}/older.md"
if bash "${check}" "${work}/older.md" >/dev/null 2>&1; then fail "a Docs line of an older release counts"; fi

printf 'Docs:\n' | sed 's/^/## [0.5.301] - 2026-12-11\n\n/' >"${work}/empty.md"
if bash "${check}" "${work}/empty.md" >/dev/null 2>&1; then fail "an empty Docs line passes"; fi

# the notes a box shows in its update window (version.json, the body of the GitHub
# release) leave the Docs line out: it is for whoever makes the release
mkdir "${work}/root"
cp "${work}/with.md" "${work}/root/CHANGELOG.md"
notes="$(
    INSTALLER_ROOT="${work}/root" RELEASE_TAG=v0.5.300
    eval "$(tr -d '\r' <"${here}/build-release-bundle.sh" | sed -n '/^release_notes() {$/,/^}$/p')"
    declare -F release_notes >/dev/null || { echo "build-release-bundle.sh defines no release_notes()" >&2; exit 97; }
    release_notes
)" || fail "release_notes() failed"
expected='## [0.5.300] - 2026-12-10

Components: CasaOS-UI `v0.4.300` (was `v0.4.299`).

### Fixed

- Something.'
[ "${notes}" = "${expected}" ] || fail "the release notes are not the section without its Docs line:
${notes}"

echo "PASS: the newest release of the changelog has to say what it did to the docs, and its notes leave that line out"
