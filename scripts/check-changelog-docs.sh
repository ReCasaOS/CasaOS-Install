#!/usr/bin/env bash
# The newest release of the changelog says what it did to the documentation at
# docs.recasaos.org (ReCasaOS/docs): a line "Docs: ReCasaOS/docs#N" for the pages it
# changed, or "Docs: none, …" when no reader sees a difference.
#
#   bash scripts/check-changelog-docs.sh [CHANGELOG.md]
set -euo pipefail

file="${1:-CHANGELOG.md}"
section="$(tr -d '\r' <"${file}" | awk '/^## \[/{n++} n==1')"
release="$(printf '%s\n' "${section}" | head -n 1 | sed -E 's/^## \[([^]]+)\].*/\1/')"
[ -n "${section}" ] || { echo "${file} has no release section (## [x.y.z])." >&2; exit 1; }

if printf '%s\n' "${section}" | grep -qE '^Docs: [^[:space:]]'; then
    echo "Release ${release}: $(printf '%s\n' "${section}" | grep -m1 -E '^Docs: ')"
    exit 0
fi
echo "Release ${release} in ${file} has no Docs line. Add one under its Components line:" >&2
echo "  Docs: ReCasaOS/docs#N            (the docs pull request for what changed)" >&2
echo "  Docs: none, <why no reader sees a difference>" >&2
exit 1
