#!/usr/bin/env bash
# Posts the notes of release <tag> to the Discord webhook, only when <tag> is the
# latest release: GitHub never makes a draft or a pre-release the latest one, and
# an older release published again is not news. Without the secret it does nothing.
#
#   GH_TOKEN, GITHUB_REPOSITORY, DISCORD_RELEASES_WEBHOOK
#   bash scripts/announce-release.sh <tag>
set -euo pipefail

tag="$1"
if [ -z "${DISCORD_RELEASES_WEBHOOK:-}" ]; then
    echo "DISCORD_RELEASES_WEBHOOK is not set: nothing is announced."
    exit 0
fi
latest="$(gh release view -R "${GITHUB_REPOSITORY}" --json tagName -q .tagName)"
if [ "${latest}" != "${tag}" ]; then
    echo "${tag} is not the latest release (${latest} is): nothing is announced."
    exit 0
fi
tmp="$(mktemp -d)"
gh release view "${tag}" -R "${GITHUB_REPOSITORY}" --json body,url >"${tmp}/release.json"
# Discord refuses an embed description over 4096 characters; the notes
# can name anybody, so no mention in them reaches a member
jq --arg tag "${tag}" '{
  allowed_mentions: { parse: [] },
  embeds: [{
    title: ("ReCasaOS " + $tag),
    url: .url,
    color: 12514560,
    description: (if (.body | length) > 3500 then .body[0:3500] + "\n..." else .body end)
  }]
}' "${tmp}/release.json" >"${tmp}/payload.json"
curl -fsS -H 'Content-Type: application/json' --data-binary @"${tmp}/payload.json" "${DISCORD_RELEASES_WEBHOOK}"
