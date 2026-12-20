#!/bin/bash
# compat/dinit/systemctl against a real dinit. Needs a throwaway Artix dinit container:
#   docker run --rm -v "$PWD:/src:ro" artixlinux/artixlinux:base-dinit bash /src/scripts/test-dinit-systemctl.sh
set -u

[[ -e /.dockerenv && -x /usr/bin/dinit ]] || { echo "run this inside a throwaway Artix dinit container"; exit 2; }

sc="bash $(dirname "$0")/../compat/dinit/systemctl"
failed=0
check() { # description, wanted status, wanted output, command...
    local what=$1 status=$2 want=$3 out got
    shift 3
    out=$("$@" 2>/dev/null)
    got=$?
    if [[ $got != "$status" || $out != "$want" ]]; then
        echo "FAIL $what: status $got (want $status), output '$out' (want '$want')"
        failed=1
    fi
}

rm -f /etc/dinit.d/boot.d/*
service() { printf 'type = process\ncommand = %s\n%s\n' "$2" "${3:-}" >"/etc/dinit.d/$1"; }
service casaos-gateway '/usr/bin/sleep 1000'
service casaos '/usr/bin/sleep 1000' 'depends-on = casaos-gateway'
service dockerd '/usr/bin/sleep 1000'
service smbd '/usr/bin/sleep 1000'
service broken /nonexistent 'restart = false'
service exits /usr/bin/false 'restart = false'
printf 'type = internal\nwaits-for.d = /etc/dinit.d/boot.d\n' >/etc/dinit.d/t-boot
dinit -o -s -d /etc/dinit.d -p /run/dinitctl t-boot >/tmp/dinit.log 2>&1 &
sleep 2

check 'never started' 3 inactive $sc is-active casaos.service
check 'quiet' 3 '' $sc is-active --quiet casaos
check 'enable' 0 '' $sc enable casaos.service
check 'enable does not start' 3 inactive $sc is-active casaos
check 'is-enabled' 0 enabled $sc is-enabled casaos
check 'start' 0 '' $sc start casaos.service
check 'active' 0 active $sc is-active casaos
check 'dependency started' 0 active $sc is-active casaos-gateway.service
check 'show ActiveState' 0 active $sc show casaos --property=ActiveState --value
check 'show without --value' 0 LoadState=loaded $sc show -p LoadState casaos
check 'stop takes dependents' 0 '' $sc stop casaos-gateway
check 'dependent stopped' 3 inactive $sc is-active casaos
check 'restart a stopped one' 0 '' $sc restart casaos
check 'restarted' 0 active $sc is-active casaos
check 'restart a running one with dependents' 0 '' $sc restart casaos-gateway
check 'still active' 0 active $sc is-active casaos
check 'disable keeps it running' 0 '' $sc disable casaos
check 'running after disable' 0 active $sc is-active casaos
check 'disabled' 1 disabled $sc is-enabled casaos
check 'disable twice' 0 '' $sc disable casaos
check 'disable --now' 0 '' $sc disable --now casaos
check 'stopped by it' 3 inactive $sc is-active casaos
check 'enable --now' 0 '' $sc enable --now --force casaos
check 'started by it' 0 active $sc is-active casaos

check 'docker is dockerd' 0 '' $sc enable --now docker
check 'docker active' 0 active $sc is-active docker.service
check 'docker.socket is a no-op' 0 '' $sc stop docker.socket
check 'docker.socket left docker alone' 0 active $sc is-active docker
check 'smb is smbd' 0 '' $sc --no-block start smb

check 'unknown: start' 5 '' $sc start nosuch
check 'unknown: LoadState' 0 not-found $sc show nosuch --property=LoadState --value
check 'unknown: ActiveState' 0 inactive $sc show casaos-update.service --property=ActiveState --value
$sc start broken >/dev/null 2>&1 && { echo "FAIL a service that cannot launch started"; failed=1; }
check 'cannot launch' 3 failed $sc is-active broken
$sc start exits >/dev/null 2>&1
sleep 1
check 'exited with an error' 3 failed $sc is-active exits

listed=$($sc list-unit-files --no-legend 'casaos*' | sort | tr '\n' ,)
[[ $listed == 'casaos-gateway.service disabled,casaos.service enabled,' ]] || { echo "FAIL list-unit-files: $listed"; failed=1; }
check 'list-unit-files smb' 0 'smb.service disabled' $sc list-unit-files smb.service
check 'list-unit-files of nothing' 1 '' $sc list-unit-files tailscaled.nothing

$sc stop casaos
service casaos '/usr/bin/sleep 2000'
check 'daemon-reload' 0 '' $sc daemon-reload
$sc start casaos
pid=$(dinitctl status casaos | sed -n 's/.*Process ID: //p')
[[ $(tr '\0' ' ' <"/proc/$pid/cmdline") == *2000* ]] || { echo "FAIL the changed service file was not read"; failed=1; }

check 'a timer is refused' 1 '' $sc stop apt-daily.timer
check 'an unknown verb is refused' 1 '' $sc is-system-running
check 'an unknown property is refused' 1 '' $sc show casaos --property=Result

dinitctl shutdown >/dev/null 2>&1
((failed)) && exit 1
echo "dinit systemctl: ok"
