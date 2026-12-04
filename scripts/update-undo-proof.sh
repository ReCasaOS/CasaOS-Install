#!/usr/bin/env bash
#
# Proof, on a real machine under systemd, that an update which fails puts the
# installed release back, and that the same update goes through when nothing
# fails. It runs on a throwaway machine (a GitHub runner): it installs
# ReCasaOS on the machine it runs on.
#
#   1. the published release before the latest one is installed, and an
#      account is made;
#   2. the installer of this checkout, given the pins of the latest release,
#      is run as an update in a unit of its own, with one service masked so
#      that it cannot start: the update has to fail, and the programs, the
#      settings, the release marker and the account have to be as they were;
#   3. with rclone.service made unable to start, the update has to fail at
#      the services' check, after its wait, and the box has to be as it was;
#   3b. the update is killed outright after its copy onto /, as a power cut
#      would stop it; the start that follows (played by hand: services down,
#      casaos-update-undo.service, services up) has to put the release back;
#   4. with rclone.service made slow to start (its first two starts fail,
#      systemd starts it again 15 seconds later), the same update has to
#      wait for it and succeed.
#
#   bash scripts/update-undo-proof.sh
#
# scripts/test-install-undo.sh checks the same functions against stand-ins;
# this is the only place where they meet systemd and real releases.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPO="${GITHUB_REPOSITORY:-ReCasaOS/CasaOS-Install}"
WORK="$(mktemp -d)"
MASKED=casaos-message-bus.service
SERVICES=(casaos-gateway casaos-message-bus casaos-user-service casaos-local-storage casaos-app-management rclone casaos)

fail() {
    echo "FAIL: $*" >&2
    exit 1
}

pass() { echo "ok: $*"; }

api() {
    if [[ -n "${GH_TOKEN:-}" ]]; then
        curl -fsSL -H "Authorization: Bearer ${GH_TOKEN}" "$1"
    else
        curl -fsSL "$1"
    fi
}

# the two newest releases that are neither drafts nor pre-releases
mapfile -t tags < <(api "https://api.github.com/repos/${REPO}/releases?per_page=30" |
    jq -r '[.[] | select(.draft == false and .prerelease == false)] | sort_by(.published_at) | reverse | .[0:2][].tag_name')
[[ "${#tags[@]}" == 2 ]] || fail "two published releases are needed, found: ${tags[*]:-none}"
NEW="${tags[0]}"
OLD="${tags[1]}"
echo "from ${OLD} to ${NEW}"

fetch() { # <tag> <file>
    curl -fsSL -o "$2" "https://github.com/${REPO}/releases/download/$1/install.sh"
    curl -fsSL "https://github.com/${REPO}/releases/download/$1/install.sh.sha256" |
        awk '{ print $1 }' >"$2.sum"
    [[ "$(sha256sum "$2" | awk '{ print $1 }')" == "$(cat "$2.sum")" ]] || fail "the installer of $1 is not the one its release names"
}
fetch "${OLD}" "${WORK}/old.sh"
fetch "${NEW}" "${WORK}/new.sh"

# The installer of this checkout with the pins of ${NEW}: each placeholder takes
# the value the published installer has on the line of the same variable. A pull
# request that adds a pin has no published line yet: that variable is new in this
# checkout and takes its value from release/components.env, or a fixed word when
# it is not there either (the proof runs on Debian and never uses such a pin);
# the log says so, the candidate is then not purely the published pins.
tr -d '\r' <"${ROOT}/install.sh" >"${WORK}/candidate.sh"
while IFS='=' read -r var placeholder; do
    if grep -q "^readonly ${var}=\"" "${WORK}/new.sh"; then
        value="$(sed -n "s/^readonly ${var}=\"\\(.*\\)\"\$/\\1/p" "${WORK}/new.sh")"
    else
        value="$(sed -n "s/^${var}=//p" "${ROOT}/release/components.env" | tr -d '\r' | head -n 1)"
        value="${value:-not-in-the-published-release}"
        echo "new in this checkout, not in ${NEW}: ${var}=${value}"
    fi
    sed -i "s|${placeholder}|${value}|g" "${WORK}/candidate.sh"
done < <(sed -n 's/^readonly \([A-Z0-9_]*\)="\(__[A-Z0-9_]*__\)"$/\1=\2/p' "${WORK}/candidate.sh")
if grep -n '__[A-Z][A-Z0-9_]*__' "${WORK}/candidate.sh"; then
    fail "a placeholder of the installer has no value"
fi
bash -n "${WORK}/candidate.sh" || fail "the installer of this checkout does not parse"

###############################################################################
# 1. The release before                                                       #
###############################################################################

sudo -E bash "${WORK}/old.sh" --no-telemetry >"${WORK}/install-old.log" 2>&1 ||
    { tail -n 40 "${WORK}/install-old.log"; fail "${OLD} could not be installed"; }
[[ "$(cat /var/lib/casaos/fork-release)" == "${OLD}" ]] || fail "the box says $(cat /var/lib/casaos/fork-release), not ${OLD}"

port="$(sudo sed -n 's/^[[:space:]]*port[[:space:]]*=[[:space:]]*//p' /etc/casaos/gateway.ini | head -n 1)"
URL="http://127.0.0.1:${port:-80}"

up() {
    local unit
    for unit in "${SERVICES[@]}"; do
        [[ "$(systemctl is-active "${unit}.service" || true)" == active ]] || fail "$1: ${unit} is $(systemctl is-active "${unit}.service" || true)"
    done
}

# the gateway answers some seconds after its unit says active
login() {
    local n token=""
    for n in $(seq 30); do
        token="$(curl -fsS -X POST "${URL}/v1/users/login" -H 'content-type: application/json' \
            -d '{"username":"proof","password":"Proof-undo-1"}' 2>/dev/null | jq -r '.data.token.access_token // empty' || true)"
        [[ -z "${token}" ]] || return 0
        sleep 2
    done
    return 1
}

key=""
for _ in $(seq 30); do
    key="$(curl -fsS "${URL}/v1/users/status" 2>/dev/null | jq -r '.data.key // empty' || true)"
    [[ -z "${key}" ]] || break
    sleep 2
done
[[ -n "${key}" ]] || fail "the box gives no key to make its first account"
curl -fsS -X POST "${URL}/v1/users/register" -H 'content-type: application/json' \
    -d "{\"username\":\"proof\",\"password\":\"Proof-undo-1\",\"key\":\"${key}\"}" >/dev/null
login || fail "the account just made cannot sign in"
up "after the install of ${OLD}"
pass "${OLD} is installed, with an account"

# what must come back: the programs, the units, the settings, the marker
state() {
    {
        sudo find /usr/bin -maxdepth 1 -name 'casaos*' -type f -exec sha256sum {} +
        sudo find /usr/lib/systemd/system -maxdepth 1 \( -name 'casaos*' -o -name 'rclone.service' \) -type f -exec sha256sum {} +
        sudo find /etc/casaos -type f -exec sha256sum {} +
        sudo sha256sum /var/lib/casaos/fork-release /var/lib/casaos/manifest
        stat -c 'mode of /: %a' /
    } | sort
}
state >"${WORK}/before"
[[ "$(grep -c . "${WORK}/before")" -ge 10 ]] || fail "too little was found to compare: $(cat "${WORK}/before")"

# the update as the dashboard starts it: in a unit of its own, with no
# terminal; each line of its output is written with the second it came at
update() { # <log>
    sudo systemd-run --quiet --wait --collect --pipe --unit="undo-proof-$$-${RANDOM}" \
        /bin/bash "${WORK}/candidate.sh" --no-telemetry 2>&1 |
        while IFS= read -r line; do printf '%(%s)T %s\n' -1 "${line}"; done >"$1"
    return "${PIPESTATUS[0]}"
}
# the second of the first line of <log> that holds <text>
at() { # <log> <text>
    grep -F -m1 -- "$2" "$1" | cut -d' ' -f1
}

###############################################################################
# 2. An update that fails                                                     #
###############################################################################

sudo systemctl mask "${MASKED}" >/dev/null 2>&1 || fail "${MASKED} cannot be masked"
if update "${WORK}/update-failed.log"; then
    tail -n 40 "${WORK}/update-failed.log"
    fail "the update succeeded with ${MASKED} masked"
fi
tail -n 25 "${WORK}/update-failed.log"
grep -q "Keeping a copy of the installed release" "${WORK}/update-failed.log" || fail "the update failed before it made its copy"
grep -q "Putting back the release that was installed before" "${WORK}/update-failed.log" || fail "the update did not put the release back"
grep -q "could not" "${WORK}/update-failed.log" && fail "part of the release could not be put back"
grep -q "CasaOS upgrade failed" "${WORK}/update-failed.log" || fail "the dashboard's line is missing"

state >"${WORK}/after"
diff "${WORK}/before" "${WORK}/after" || fail "the box is not as it was before the update"
sudo test ! -e /var/lib/casaos/update/undo || fail "the copy is still there"
sudo test ! -e /var/lib/casaos/update/undo.kept || fail "a copy was kept aside though it was put back"
pass "the programs, the units, the settings and the marker of ${OLD} are back, and / kept its mode"

sudo systemctl unmask "${MASKED}" >/dev/null 2>&1
sudo systemctl start "${MASKED}"
back_up() { # <when>
    # the others were started again by the installer; the ones that need the bus may take a moment
    for _ in $(seq 30); do
        systemctl is-active --quiet "${SERVICES[@]/%/.service}" && break
        sleep 2
    done
    up "$1"
    login || fail "the account cannot sign in $1"
}
back_up "after the update that failed"
pass "${OLD} runs again, and its account signs in"

# A unit made to start in another way for the next update: a drop-in, which
# the update does not touch (it writes /usr/lib/systemd/system, not /etc).
FLAKY=rclone.service
DROPIN="/etc/systemd/system/${FLAKY}.d/undo-proof.conf"
COUNT=/run/undo-proof-starts
flaky() { # <drop-in body>
    sudo mkdir -p "${DROPIN%/*}"
    printf '%s\n' "[Service]" "$@" | sudo tee "${DROPIN}" >/dev/null
    sudo rm -f "${COUNT}"
    sudo systemctl daemon-reload
}
steady() {
    sudo rm -f "${DROPIN}" "${COUNT}"
    sudo systemctl daemon-reload
    sudo systemctl reset-failed "${FLAKY}" >/dev/null 2>&1 || true
    sudo systemctl start "${FLAKY}"
}
# counts its starts in COUNT and lets the third one through
sudo tee /usr/local/sbin/undo-proof-start >/dev/null <<'EOF'
#!/bin/sh
n=$(cat /run/undo-proof-starts 2>/dev/null || echo 0)
echo $((n + 1)) >/run/undo-proof-starts
[ "${n}" -ge 2 ]
EOF
sudo chmod 755 /usr/local/sbin/undo-proof-start

###############################################################################
# 3. A service that never starts: the services' check fails, after its wait   #
###############################################################################

flaky "ExecStartPre=/bin/false" "Restart=no"
if update "${WORK}/update-check.log"; then
    tail -n 40 "${WORK}/update-check.log"
    fail "the update succeeded with ${FLAKY} unable to start"
fi
tail -n 25 "${WORK}/update-check.log"
grep -q "${FLAKY} is not running" "${WORK}/update-check.log" || fail "the update did not fail at the services' check"
grep -q "Putting back the release that was installed before" "${WORK}/update-check.log" || fail "the update did not put the release back"
grep -q "could not" "${WORK}/update-check.log" && fail "part of the release could not be put back"
# the check gives the services 60 seconds between them
checked="$(at "${WORK}/update-check.log" "Checking ${FLAKY}")"
failed="$(at "${WORK}/update-check.log" "${FLAKY} is not running")"
[[ -n "${checked}" && -n "${failed}" ]] || fail "the check of ${FLAKY} is not in the log"
took=$((failed - checked))
((took >= 55)) || fail "the check gave up on ${FLAKY} after ${took} seconds, not about 60"
state >"${WORK}/after-check"
diff "${WORK}/before" "${WORK}/after-check" || fail "the box is not as it was before the update"
sudo test ! -e /var/lib/casaos/update/undo || fail "the copy is still there"
steady
back_up "after the update that failed at the services' check"
pass "a service that never starts fails the check after ${took} s of waiting, and ${OLD} is back"

###############################################################################
# 3b. An update cut short: the next start puts the release back               #
###############################################################################

# rclone.service hangs in its start, so the update sits after its copy onto /;
# it is then killed outright, as a power cut would stop it: no onExit runs.
flaky "ExecStartPre=/bin/sleep 600" "Restart=no"
CUT="undo-proof-cut-$$"
sudo systemd-run --quiet --unit="${CUT}" --property=StandardOutput="file:${WORK}/update-cut.log" \
    --property=StandardError=inherit /bin/bash "${WORK}/candidate.sh" --no-telemetry
for _ in $(seq 150); do
    if sudo test -f /var/lib/casaos/update/undo/running && [[ "$(cat /var/lib/casaos/fork-release)" == "${NEW}" ]]; then
        break
    fi
    sleep 2
done
[[ "$(cat /var/lib/casaos/fork-release)" == "${NEW}" ]] || { tail -n 40 "${WORK}/update-cut.log"; fail "the update never got to its copy onto /"; }
sleep 3
sudo systemctl kill --signal=SIGKILL "${CUT}.service"
for _ in $(seq 30); do
    systemctl is-active --quiet "${CUT}.service" || break
    sleep 1
done
tail -n 15 "${WORK}/update-cut.log"
grep -q "Putting back" "${WORK}/update-cut.log" && fail "the update was not cut short: onExit ran"
sudo test -f /var/lib/casaos/update/undo/running || fail "an update cut short leaves no mark for the next start"
[[ "$(systemctl is-enabled casaos-update-undo.service 2>/dev/null)" == enabled ]] || fail "casaos-update-undo.service is not enabled"
before_units="$(systemctl show -p Before --value casaos-update-undo.service)"
for unit in "${SERVICES[@]}"; do
    [[ " ${before_units} " == *" ${unit}.service "* ]] || fail "casaos-update-undo.service does not run before ${unit}: ${before_units}"
done

# The next start, as systemd runs it: the services are down, the unit runs
# first, then they start. A real reboot is not done here.
sudo rm -f "${DROPIN}" "${COUNT}"
sudo systemctl daemon-reload
for unit in "${SERVICES[@]}"; do
    sudo systemctl stop "${unit}.service" >/dev/null 2>&1 || true
done
sudo systemctl reset-failed "${FLAKY}" >/dev/null 2>&1 || true
# one transaction, as at start: systemd orders the services after the unit
sudo systemctl start casaos-update-undo.service "${SERVICES[@]/%/.service}" ||
    fail "the start after the cut failed: $(sudo journalctl -u casaos-update-undo.service --no-pager | tail -n 20)"
undo_done="$(systemctl show -p ExecMainExitTimestampMonotonic --value casaos-update-undo.service)"
for unit in "${SERVICES[@]}"; do
    started="$(systemctl show -p ExecMainStartTimestampMonotonic --value "${unit}.service")"
    ((started >= undo_done)) || fail "${unit} started before casaos-update-undo.service had put the release back"
done
sudo tail -n 5 /var/log/casaos/upgrade.log
sudo grep -q "An update was cut short" /var/log/casaos/upgrade.log || fail "the update log does not say what the start did"
sudo grep -q "Not all of it could be put back" /var/log/casaos/upgrade.log && fail "part of the release could not be put back at start"
state >"${WORK}/after-cut"
diff "${WORK}/before" "${WORK}/after-cut" || fail "the box is not as it was before the update cut short"
sudo test ! -e /var/lib/casaos/update/undo || fail "the copy is still there after the start put it back"
back_up "after the start that followed an update cut short"
pass "an update cut short is undone by the next start: ${OLD} runs again, and its account signs in"

###############################################################################
# 4. The update, with a service that is slow to start                         #
###############################################################################

# Its first two starts fail; systemd starts it again 15 seconds after the
# installer's second try has given up. The check used to fail it at once.
flaky "ExecStartPre=/usr/local/sbin/undo-proof-start" "Restart=always" "RestartSec=15"
update "${WORK}/update.log" || { tail -n 40 "${WORK}/update.log"; fail "the update to ${NEW} failed"; }
grep -q "Service ${FLAKY} did not start the first time" "${WORK}/update.log" ||
    fail "${FLAKY} started the first time: the slow start was not exercised"
checked="$(at "${WORK}/update.log" "Checking ${FLAKY}")"
running="$(at "${WORK}/update.log" "${FLAKY} is running")"
[[ -n "${checked}" && -n "${running}" ]] || fail "the check of ${FLAKY} is not in the log"
waited=$((running - checked))
((waited >= 5)) || fail "the check found ${FLAKY} running after ${waited} seconds: it did not have to wait"
starts="$(cat "${COUNT}" 2>/dev/null || echo 0)"
((starts >= 3)) || fail "${FLAKY} was started ${starts} times, not 3: it was never slow"
[[ "$(cat /var/lib/casaos/fork-release)" == "${NEW}" ]] || fail "the box says $(cat /var/lib/casaos/fork-release), not ${NEW}"
sudo test ! -e /var/lib/casaos/update/undo || fail "an update that succeeded kept its copy"
steady
back_up "after the update to ${NEW}"
[[ "$(stat -c %a /)" == "$(sed -n 's/^mode of \/: //p' "${WORK}/before")" ]] || fail "the update changed the mode of /"
pass "the update to ${NEW} waits ${waited} s for a service slow to start, goes through, and the account signs in"

echo "all good"
