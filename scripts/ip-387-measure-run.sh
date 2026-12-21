#!/bin/bash
# Runner side of the lot 0 measure of ReCasaOS/CasaOS#387: starts each step of scripts/ip-387-measure.sh in the
# guest through systemd-run, then watches the guest from outside every 3 s while the step runs: SSH and the web
# app on the old address (10.0.2.15, ports 2222 and 8081) and on the new one (10.0.2.50, ports 2223 and 8091).
# Usage: ip-387-measure-run.sh <sequence>; needs ./ssh_config with a "vm" host, and writes ./out.
set -uo pipefail

SEQ="${1:?sequence}"
mkdir -p out
printf 'time\tstep\tssh_old\tssh_new\tweb_old\tweb_new\n' >out/timeline.tsv

alive() { ssh -F ssh_config -p "$1" -o ConnectTimeout=3 vm true 2>/dev/null; }
pick() { for p in 2222 2223; do alive "${p}" && { echo "${p}"; return 0; }; done; return 1; }
code() { curl -s -o /dev/null -m 3 -w '%{http_code}' "http://127.0.0.1:$1/" 2>/dev/null || true; }
probe() {
	local o n
	alive 2222 && o=y || o=n
	alive 2223 && n=y || n=n
	printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$(date -u +%T)" "$1" "${o}" "${n}" "$(code 8081)" "$(code 8091)" | tee -a out/timeline.tsv
}
on() { local p; p="$(pick)" || return 1; ssh -F ssh_config -p "${p}" vm "$@"; }

wait_boot() {
	sleep 20
	for _ in $(seq 1 60); do pick >/dev/null && break; probe "$1"; sleep 5; done
	on 'timeout 300 systemctl is-system-running --wait; true' >/dev/null 2>&1
	probe "$1:booted"
}

step() { # name [timeout seconds] [reboot]
	local s="$1" tmo="${2:-240}"
	echo "::group::step ${s}"
	on "sudo systemd-run --unit=m-${s} --collect /bin/bash /var/tmp/m/m.sh ${s}" || echo "could not start ${s}"
	local end=$((SECONDS + tmo))
	while [ "${SECONDS}" -lt "${end}" ]; do
		probe "${s}"
		on "test -e /var/tmp/m/${s}.done" 2>/dev/null && break
		sleep 3
	done
	[ "${3:-}" = reboot ] && wait_boot "${s}"
	probe "${s}:end"
	on "cat /var/tmp/m/${s}.log; echo rc=\$(cat /var/tmp/m/${s}.done 2>/dev/null || echo none)" || echo "the guest does not answer after ${s}"
	echo "::endgroup::"
}

on 'sudo mkdir -p /var/tmp/m'
scp -F ssh_config -P 2222 scripts/ip-387-measure.sh vm:/tmp/m.sh
on 'sudo install -m 0755 /tmp/m.sh /var/tmp/m/m.sh'

case "${SEQ}" in
detect)
	step info
	;;
netplan)
	step info
	if [ "$(on cat /var/tmp/m/manager)" != netplan ]; then
		echo "::warning::the card is not managed by netplan here: $(on cat /var/tmp/m/manager); detection only"
	else
		step docker 600
		step np-merge
		step np-apply
		step np-revert
		step np-try-notty
		step np-try-kill 300
		step np-reboot-keep 120 reboot
		step np-after-reboot
		step np-reboot-revert 120 reboot
		step np-after-revert
	fi
	;;
nm-debian | nm-ubuntu-desktop)
	step info
	step "nm-setup-${SEQ#nm-}" 600 reboot
	step info
	if [ "$(on cat /var/tmp/m/manager)" != nm ]; then
		echo "::error::NetworkManager did not take the card: $(on cat /var/tmp/m/manager)"
	else
		step docker 600
		step nm-info
		if [ "${NM_ROUND:-1}" = 3 ]; then
			# the third round: a reboot in the middle, with the full revert at boot
			step nm-modify
			step nm-reboot-mid 120 reboot
			step nm-after-boot-revert
			NM_DONE=1
		fi
		if [ "${NM_ROUND:-1}" = 2 ]; then
			# the second round: a true byte revert of an in-memory profile, then a reboot in the middle
			step nm-modify
			step nm-revert-run
			step nm-modify
			step nm-reboot-mid 120 reboot
			step nm-after-boot-revert
			NM_DONE=1
		fi
		[ -n "${NM_DONE:-}" ] || step nm-modify
		[ -n "${NM_DONE:-}" ] || step nm-restore-up
		[ -n "${NM_DONE:-}" ] || step nm-restore-load
		[ -n "${NM_DONE:-}" ] || step nm-ckpt 400
		[ -n "${NM_DONE:-}" ] || step nm-persist 240
		[ -n "${NM_DONE:-}" ] || step nm-ckpt-reboot 120 reboot
		[ -n "${NM_DONE:-}" ] || step nm-after-reboot 300
	fi
	;;
proof-netplan | proof-nm-debian | proof-nm-ubuntu-desktop)
	# lot 2 of #387: the core's "casaos network", built from the branch, on a real card
	scp -F ssh_config -P 2222 casaos vm:/var/tmp/casaos
	step info
	if [ "${SEQ}" != proof-netplan ]; then
		step "nm-setup-${SEQ#proof-nm-}" 600 reboot
		step info
	fi
	step docker 600
	step p-install
	# A: a new address nobody keeps: the backup timer brings the old one back
	step p-apply-static 120
	step p-wait-a 360
	# B: the new address, kept on the new address; nothing goes back afterwards
	step p-apply-static-b 120
	step p-keep
	step p-stay 300
	# C: a second change on top of the kept one (same address, other DNS), not kept: the kept files come back
	step p-apply-dns 120
	step p-wait-c 360
	# D: back to DHCP, then a restart in the middle of the trial: the kept static address comes back at boot
	step p-dhcp-reboot 120 reboot
	step p-after-boot
	;;
*)
	echo "unknown sequence ${SEQ}"
	exit 2
	;;
esac

on 'sudo tar -C /var/tmp/m --exclude "*.tar" -cf - .' | tar -xf - -C out || echo "could not fetch the guest's logs"
echo "## ${SEQ}" >>"${GITHUB_STEP_SUMMARY:-/dev/null}"
{ echo '```'; cat out/timeline.tsv; echo '```'; } >>"${GITHUB_STEP_SUMMARY:-/dev/null}"
