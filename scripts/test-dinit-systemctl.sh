#!/bin/bash
# The systemctl and systemd-run that install.sh writes on Artix, against a real dinit. Needs a throwaway Artix dinit container:
#   docker run --rm -v "$PWD:/src:ro" artixlinux/artixlinux:base-dinit bash /src/scripts/test-dinit-systemctl.sh
set -u

[[ -e /.dockerenv && -x /usr/bin/dinit ]] || { echo "run this inside a throwaway Artix dinit container"; exit 2; }

# the two scripts, as install.sh writes them
bin=$(mktemp -d)
installer=$(dirname "$0")/../install.sh
sed -n "/<<'DINIT_SYSTEMCTL'/,/^DINIT_SYSTEMCTL$/{//!p}" "$installer" >"$bin/systemctl"
sed -n "/<<'DINIT_SYSTEMD_RUN'/,/^DINIT_SYSTEMD_RUN$/{//!p}" "$installer" >"$bin/systemd-run"
[[ -s $bin/systemctl && -s $bin/systemd-run ]] || { echo "FAIL install.sh no longer holds the two scripts"; exit 1; }
chmod +x "$bin/systemctl" "$bin/systemd-run"
sc="$bin/systemctl"
run="$bin/systemd-run"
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
mkdir -p /run/dinit.d
dinit -o -s -p /run/dinitctl t-boot >/tmp/dinit.log 2>&1 &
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

check 'restart smbd' 0 '' $sc restart smbd
sleep 1
check 'reload samba' 0 '' $sc reload smb
# a service started by hand is reloaded too
service byhand '/usr/bin/sleep 901'
check 'start by hand' 0 '' $sc start byhand
service byhand '/usr/bin/sleep 902'
check 'daemon-reload' 0 '' $sc daemon-reload
check 'restart after it' 0 '' $sc restart byhand
sleep 1
grep -qsa 'sleep.902' /proc/[0-9]*/cmdline || { echo "FAIL daemon-reload left the old description of a service started by hand"; failed=1; }
check 'stop it' 0 '' $sc stop byhand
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
check 'list-unit-files smbd' 0 'smbd.service disabled' $sc list-unit-files smbd.service
check 'another reload is refused' 1 '' $sc reload casaos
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

# systemd-run: a job asked from inside a service that is restarted while the job runs
cat >/tmp/job.sh <<'EOF'
sleep 3
printf '%s|%s|%s\n' "$CASAOS_INSTALLER_DETACHED" "$PWD" "$1" >/tmp/job.out
EOF
rm -f /tmp/job.out /tmp/started
cat >/tmp/caller.sh <<EOF
$run --quiet --collect --unit=casaos-update --property=Type=exec --setenv=CASAOS_INSTALLER_DETACHED=1 "--description=CasaOS update v9.9.9" /bin/bash /tmp/job.sh "it's \\\$HOME; a b" && echo started >/tmp/started
exec sleep 1000
EOF
service caller '/usr/bin/bash /tmp/caller.sh'
$sc start caller
sleep 1
check 'the job is active' 0 active $sc is-active casaos-update
check 'the job shows active' 0 active $sc show casaos-update.service --property=ActiveState --value
[[ -f /tmp/started ]] || { echo "FAIL systemd-run did not return while the job runs"; failed=1; }
check 'a second job of the same name is refused' 1 '' $run --collect --unit=casaos-update /usr/bin/true
check 'restart the caller' 0 '' $sc restart caller
check 'stop the caller' 0 '' $sc stop caller
check 'daemon-reload during the job' 0 '' $sc daemon-reload
check 'the job survived' 0 active $sc is-active casaos-update
[[ $($sc list-unit-files 'casaos*') != *casaos-update* ]] || { echo "FAIL a transient unit is listed as a unit file"; failed=1; }
sleep 3
[[ $(cat /tmp/job.out 2>/dev/null) == "1|/|it's \$HOME; a b" ]] || { echo "FAIL the job wrote '$(cat /tmp/job.out 2>/dev/null)'"; failed=1; }
check 'the job ended' 3 inactive $sc is-active casaos-update
check 'the job is collected' 0 not-found $sc show casaos-update.service --property=LoadState --value
check 'the same name runs again' 0 '' $run --unit=casaos-update --no-block /usr/bin/sleep 30
sleep 1
check 'and is active' 0 active $sc is-active casaos-update
check 'and stops' 0 '' $sc stop casaos-update
check 'stopped' 3 inactive $sc is-active casaos-update
grep -qsa 'sleep.30' /proc/[0-9]*/cmdline && { echo "FAIL the stopped job still runs"; failed=1; }
# enabling a service that has no description must fail, so that the installer says so
check 'a unit with no dinit description cannot be enabled' 1 '' $sc enable casaos-update-undo.service
echo "LoadState of a stopped job: $($sc show casaos-update --property=LoadState --value)"

check 'a limit is refused' 1 '' $run --unit=x --property=RuntimeMaxSec=60 /usr/bin/true
check 'a wait is refused' 1 '' $run --wait --pipe --unit=x /usr/bin/true
check 'a service of the box is not overwritten' 1 '' $run --unit=dockerd /usr/bin/true
check 'a path as a unit is refused' 1 '' $run --unit=../x /usr/bin/true
check 'a missing command is refused' 1 '' $run --unit=x /nonexistent
[[ ! -e /run/dinit.d/x && ! -e /run/casaos-transient/x.sh ]] || { echo "FAIL a refused job left files"; failed=1; }

dinitctl shutdown >/dev/null 2>&1
((failed)) && exit 1
echo "dinit systemctl: ok"
