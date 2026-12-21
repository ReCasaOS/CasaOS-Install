#!/bin/bash
# Lot 0 of ReCasaOS/CasaOS#387 (a fixed IPv4 address from the dashboard): what the network managers of a
# throwaway cloud VM do when the address of its card is changed and put back. Run inside the guest, as root,
# one step at a time, by scripts/ip-387-measure-run.sh through systemd-run (a step may cut the SSH link it was
# started over). Each step writes /var/tmp/m/<step>.log, then /var/tmp/m/<step>.done with its exit code.
# It changes the network of the machine it runs on: never run it anywhere but a disposable VM.
set -uo pipefail

O=/var/tmp/m
mkdir -p "${O}"
NEW=10.0.2.50
GW=10.0.2.2
DNS1=10.0.2.3
DNS2=9.9.9.9
STEP="${1:?step}"

IF="$(cat "${O}/iface" 2>/dev/null || ip -4 route show default | awk '{print $5; exit}')"

state() {
	echo "--- state $(date -u +%T) ($*)"
	ip -4 -br addr show dev "${IF}"
	ip -4 route
	if command -v resolvectl >/dev/null; then resolvectl dns "${IF}" 2>&1; fi
	grep nameserver /etc/resolv.conf
}

dstate() {
	command -v docker >/dev/null || return 0
	echo "--- docker $(date -u +%T)"
	docker ps --format '{{.Names}} {{.Status}}'
	docker network inspect u1 -f 'u1 {{json .IPAM.Config}}' 2>&1
	echo "web resolv.conf: $(docker exec web grep nameserver /etc/resolv.conf 2>&1 | tr '\n' ' ')"
	echo "host 127.0.0.1:8081 -> $(curl -s -o /dev/null -m 4 -w '%{http_code}' http://127.0.0.1:8081/)"
	echo "host ${NEW}:8081 -> $(curl -s -o /dev/null -m 4 -w '%{http_code}' "http://${NEW}:8081/")"
	echo "inner from web -> $(docker exec web wget -q -O /dev/null -T 4 http://inner/ 2>&1 && echo ok)"
}

# reboot_after: the step is marked done first, then the machine restarts a few seconds later
reboot_after() { systemd-run --on-active=4 --unit=m-reboot --collect systemctl reboot; }

netplan_id() { cat "${O}/npid"; }

write_90() { # file id
	cat >"$1" <<EOF
network:
  version: 2
  ethernets:
    $2:
      dhcp4: false
      addresses: [${NEW}/24]
      routes: [{to: default, via: ${GW}}]
      nameservers: {addresses: [${DNS1}, ${DNS2}]}
EOF
	chmod 600 "$1"
}

nm_uuid() { cat "${O}/uuid"; }

# file names here hold spaces ("Wired connection 1.nmconnection"): one per line
rm_lines() { while IFS= read -r f; do [ -n "${f}" ] && rm -v -- "${f}"; done; }

# the profile active on the card now (a profile NM made by itself comes back under a new UUID)
nm_refresh_uuid() {
	nmcli -t -f UUID,DEVICE connection show --active | awk -F: -v d="${IF}" '$2 == d {print $1; exit}' >"${O}/uuid"
	echo "active profile now $(nm_uuid)"
}

nm_file() { nmcli -g connection.filename connection show "$(nm_uuid)" 2>/dev/null || nmcli -t -f UUID,FILENAME connection show | awk -F: -v u="$(nm_uuid)" '$1 == u {sub(/^[^:]*:/, ""); print; exit}'; }

nm_modify_up() {
	nmcli connection modify "$(nm_uuid)" ipv4.method manual ipv4.addresses "${NEW}/24" ipv4.gateway "${GW}" ipv4.dns "${DNS1} ${DNS2}"
	echo "modify rc=$?"
	nmcli connection up "$(nm_uuid)"
	echo "up rc=$?"
	sleep 5
}

nm_dev() { busctl call org.freedesktop.NetworkManager /org/freedesktop/NetworkManager org.freedesktop.NetworkManager GetDeviceByIpIface s "${IF}" | awk '{print $2}' | tr -d '"'; }

nm_checkpoints() { busctl get-property org.freedesktop.NetworkManager /org/freedesktop/NetworkManager org.freedesktop.NetworkManager Checkpoints 2>&1; }

nm_snapshot_dirs() { for d in etc/NetworkManager/system-connections etc/netplan; do [ -d "/${d}" ] && echo "${d}"; done; }

# back to what nm-info saw: the files byte for byte, the ones made since removed, then NM told
nm_baseline() {
	find /etc/NetworkManager/system-connections /etc/netplan -type f 2>/dev/null | sort >"${O}/now.list"
	comm -13 "${O}/nmbase.list" "${O}/now.list" | rm_lines
	tar -C / -xpf "${O}/nmbase.tar"
	if [ -s "${O}/nmfile" ] && [ -e "$(cat "${O}/nmfile")" ]; then nmcli connection load "$(cat "${O}/nmfile")"; echo "load rc=$?"; fi
	nmcli connection reload; echo "reload rc=$?"
	[ -d /etc/netplan ] && ls /etc/netplan
	nmcli connection up "$(nm_uuid)" 2>&1 || nmcli device connect "${IF}" 2>&1
	sleep 5
	nm_refresh_uuid
}

info() {
	. /etc/os-release
	echo "system: ${PRETTY_NAME}"
	uname -r
	systemctl --version | head -1
	ip -4 route show default | awk '{print $5; exit}' >"${O}/iface"
	IF="$(cat "${O}/iface")"
	echo "card: ${IF}"
	for u in NetworkManager systemd-networkd networking systemd-resolved cloud-init cloud-init-local; do
		echo "unit ${u}: $(systemctl is-active "${u}" 2>&1) / $(systemctl is-enabled "${u}" 2>&1)"
	done
	dpkg-query -W -f '${Package} ${Version} ${Status}\n' netplan.io network-manager ifupdown ifupdown2 resolvconf systemd systemd-resolved cloud-init 2>&1 | grep -v 'no packages'
	for d in /etc/netplan /etc/network /etc/network/interfaces.d /etc/systemd/network /run/systemd/network /etc/NetworkManager/system-connections /run/NetworkManager/system-connections /run/NetworkManager/conf.d; do
		echo "--- ls ${d}"
		ls -la "${d}" 2>&1
	done
	for f in /etc/netplan/*.yaml /etc/network/interfaces /etc/network/interfaces.d/* /run/systemd/network/*.network; do
		[ -f "${f}" ] || continue
		echo "--- ${f}"
		cat "${f}"
	done
	echo "--- networkctl"
	networkctl list 2>&1
	networkctl status "${IF}" 2>&1 | head -30
	echo "--- nmcli"
	nmcli -f NAME,UUID,TYPE,DEVICE,FILENAME connection show 2>&1
	nmcli device 2>&1
	echo "--- cloud-init"
	cloud-init status --long 2>&1
	grep -rn network /etc/cloud/cloud.cfg.d/ 2>&1
	if command -v netplan >/dev/null; then
		echo "--- netplan get"
		netplan get 2>&1
		netplan get ethernets 2>/dev/null | awk -F: '/^[^ #]/ {print $1; exit}' >"${O}/npid"
		echo "netplan id of the card: $(cat "${O}/npid")"
	fi
	# which manager has this card now, as the plan's §4.1 would say it
	manager=none
	if [ "$(systemctl is-active NetworkManager)" = active ] && nmcli -t -f DEVICE,STATE device | grep -q "^${IF}:connected"; then
		manager=nm
		nmcli -t -f UUID,DEVICE connection show --active | awk -F: -v d="${IF}" '$2 == d {print $1; exit}' >"${O}/uuid"
		nmcli -g connection.id,connection.interface-name connection show "$(cat "${O}/uuid")"
		nmcli -t -f UUID,FILENAME connection show | awk -F: -v u="$(cat "${O}/uuid")" '$1 == u {sub(/^[^:]*:/, ""); print; exit}' >"${O}/nmfile"
		echo "nm profile file: $(cat "${O}/nmfile")"
	elif [ "$(systemctl is-active systemd-networkd)" = active ] && networkctl status "${IF}" 2>/dev/null | grep -q 'Network File: /run/systemd/network/10-netplan'; then
		manager=netplan
	elif [ "$(systemctl is-active systemd-networkd)" = active ] && networkctl status "${IF}" 2>/dev/null | grep -q 'Network File: /etc/systemd/network/'; then
		manager=networkd
	elif grep -qsE "^\s*iface\s+${IF}\s+inet" /etc/network/interfaces /etc/network/interfaces.d/*; then
		manager=ifupdown
	fi
	echo "${manager}" >"${O}/manager"
	echo "MANAGER ${manager}"
	state info
	# the byte copy every later step goes back to
	tar -C / -cpf "${O}/base.tar" $(for d in etc/netplan etc/NetworkManager/system-connections etc/network; do [ -d "/${d}" ] && echo "${d}"; done)
}

docker_setup() {
	export DEBIAN_FRONTEND=noninteractive
	apt-get update -qq && apt-get install -y -qq docker.io curl >/dev/null
	docker run -d --name web -p 8081:80 nginx:alpine
	docker network create u1
	docker run -d --name inner --network u1 nginx:alpine
	docker network connect u1 web
	sleep 3
	dstate
}

np_merge() {
	local id f
	id="$(netplan_id)"
	f=/etc/netplan/90-recasaos-${IF}.yaml
	echo "=== A: a 90- file under the same id (${id}) as the file that defines the card"
	write_90 "${f}" "${id}"
	netplan get "ethernets.${id}"
	netplan generate
	for n in /run/systemd/network/*.network; do echo "--- ${n}"; cat "${n}"; done
	ls /run/NetworkManager/system-connections 2>/dev/null
	rm -f "${f}"
	echo "=== B: a 90- file under another id, matching the card by name"
	cat >"${f}" <<EOF
network:
  version: 2
  ethernets:
    recasaos0:
      match: {name: ${IF}}
      dhcp4: false
      addresses: [${NEW}/24]
      routes: [{to: default, via: ${GW}}]
      nameservers: {addresses: [${DNS1}, ${DNS2}]}
EOF
	chmod 600 "${f}"
	netplan generate 2>&1
	echo "generate rc=$?"
	for n in /run/systemd/network/*.network; do echo "--- ${n}"; cat "${n}"; done
	rm -f "${f}"
	netplan generate
}

np_apply() {
	write_90 "/etc/netplan/90-recasaos-${IF}.yaml" "$(netplan_id)"
	state before
	netplan apply
	echo "apply rc=$?"
	sleep 8
	state after
	dstate
}

np_revert() {
	rm -v "/etc/netplan/90-recasaos-${IF}.yaml"
	netplan generate
	netplan apply
	echo "apply rc=$?"
	sleep 8
	state after-revert
	dstate
	echo "=== the same, plus networkctl reconfigure"
	networkctl reconfigure "${IF}"
	sleep 8
	state after-reconfigure
}

np_try_notty() {
	write_90 /var/tmp/90-cand.yaml "$(netplan_id)"
	touch "${O}/try.marker"
	systemd-run --unit=m-try --collect -p StandardInput=null netplan try --config-file /var/tmp/90-cand.yaml --timeout 20
	sleep 8
	ls -la /etc/netplan
	state "8 s into try"
	sleep 35
	systemctl status m-try --no-pager 2>&1 | head -5
	journalctl -u m-try --no-pager | tail -30
	ls -la /etc/netplan
	state "43 s after try (timeout 20)"
}

np_try_kill() {
	touch "${O}/try2.marker"
	systemd-run --unit=m-try2 --collect -p StandardInput=null netplan try --config-file /var/tmp/90-cand.yaml --timeout 120
	sleep 10
	ls -la /etc/netplan
	state "10 s into try"
	systemctl kill -s KILL m-try2
	sleep 3
	echo "--- after kill -9"
	ls -la /etc/netplan
	find / -xdev -newer "${O}/try2.marker" \( -path '*netplan*' -o -name '*.yaml' \) 2>/dev/null | grep -v "^${O}" | head -40
	ls -la /tmp /run | grep -i netplan
	state "after kill -9"
	journalctl -u m-try2 --no-pager | tail -20
	echo "--- cleanup to the base copy"
	rm -f /etc/netplan/90-cand.yaml
	tar -C / -xpf "${O}/base.tar" etc/netplan
	ls -la /etc/netplan
	netplan generate && netplan apply
	sleep 8
	state "after cleanup"
}

np_reboot_keep() {
	md5sum /etc/netplan/* | tee "${O}/np-md5-before"
	write_90 "/etc/netplan/90-recasaos-${IF}.yaml" "$(netplan_id)"
	netplan apply
	sleep 5
	state "applied, reboot next"
	reboot_after
}

np_after_reboot() {
	state "after reboot, the 90- file still there"
	md5sum /etc/netplan/* | tee "${O}/np-md5-after"
	cloud-init status --long 2>&1 | head -5
	journalctl -b -u cloud-init-local -u cloud-init --no-pager 2>/dev/null | grep -iE 'netplan|network' | tail -15
}

# the core's restore at its start, played by a unit ordered as casaos.service would be
np_reboot_revert() {
	cat >/etc/systemd/system/m-revert.service <<EOF
[Unit]
Description=ip-387 measure: the restore a core would do at its start
After=network.target
[Service]
Type=oneshot
ExecStart=/bin/bash ${O}/m.sh boot-revert
[Install]
WantedBy=multi-user.target
EOF
	systemctl daemon-reload
	systemctl enable m-revert.service
	state "new address on, the revert unit enabled, reboot next"
	reboot_after
}

boot_revert() {
	state "boot-revert start"
	systemctl show -p ActiveEnterTimestamp systemd-networkd NetworkManager 2>/dev/null
	rm -fv "/etc/netplan/90-recasaos-${IF}.yaml"
	if command -v netplan >/dev/null && [ "$(cat "${O}/manager")" = netplan ]; then netplan generate && netplan apply; fi
	sleep 8
	state "boot-revert end"
}

np_after_revert() {
	systemctl disable m-revert.service
	journalctl -b -u m-revert --no-pager | tail -40
	cat "${O}/boot-revert.log" 2>/dev/null
	state "after the boot revert"
	dstate
	systemd-analyze critical-chain m-revert.service 2>&1 | head -15
}

nm_setup_debian() {
	export DEBIAN_FRONTEND=noninteractive
	apt-get update -qq && apt-get install -y -qq network-manager >/dev/null
	echo 'network: {config: disabled}' >/etc/cloud/cloud.cfg.d/99-disable-network-config.cfg
	mkdir -p "${O}/moved"
	[ -d /etc/netplan ] && find /etc/netplan -name '*.yaml' -exec mv -v {} "${O}/moved/" \;
	if [ -f /etc/network/interfaces ]; then
		cp /etc/network/interfaces "${O}/moved/"
		sed -i -E "/^\s*(auto|allow-hotplug|iface)\s+(${IF}|eth[0-9]|en[a-z0-9]+)/s/^/# /" /etc/network/interfaces
		find /etc/network/interfaces.d -type f -exec mv -v {} "${O}/moved/" \; 2>/dev/null
	fi
	command -v netplan >/dev/null && netplan generate
	systemctl disable systemd-networkd.service systemd-networkd.socket networking.service 2>&1
	systemctl enable NetworkManager
	echo "NM set up; reboot next"
	reboot_after
}

nm_setup_ubuntu_desktop() {
	export DEBIAN_FRONTEND=noninteractive
	apt-get update -qq && apt-get install -y -qq network-manager >/dev/null
	echo 'network: {config: disabled}' >/etc/cloud/cloud.cfg.d/99-disable-network-config.cfg
	mkdir -p "${O}/moved"
	find /etc/netplan -name '*.yaml' -exec mv -v {} "${O}/moved/" \;
	# what Ubuntu Desktop ships: NetworkManager renders everything, and owns the profiles
	printf 'network:\n  version: 2\n  renderer: NetworkManager\n' >/etc/netplan/01-network-manager-all.yaml
	chmod 600 /etc/netplan/01-network-manager-all.yaml
	netplan generate
	systemctl disable systemd-networkd.service systemd-networkd.socket 2>&1
	systemctl enable NetworkManager
	echo "NM (netplan renderer) set up; reboot next"
	reboot_after
}

nm_info() {
	nmcli -f NAME,UUID,TYPE,DEVICE,FILENAME,ACTIVE connection show
	echo "uuid $(nm_uuid) file $(cat "${O}/nmfile")"
	nmcli -f connection.id,connection.interface-name,connection.autoconnect,ipv4.method connection show "$(nm_uuid)"
	tar -C / -cpf "${O}/nmbase.tar" $(nm_snapshot_dirs)
	[ -s "${O}/nmfile" ] && cp -p "$(cat "${O}/nmfile")" "${O}/runprofile.bak" && sha256sum "${O}/runprofile.bak"
	find /etc/NetworkManager/system-connections /etc/netplan -type f 2>/dev/null | sort >"${O}/nmbase.list"
	echo "--- files on disk before the first modify"
	cat "${O}/nmbase.list"
	ls -la /run/NetworkManager/system-connections 2>&1
	state nm-info
}

nm_modify() {
	touch "${O}/nm.marker"
	nm_modify_up
	echo "--- files changed or made by modify + up"
	find /etc/NetworkManager /etc/netplan /run/NetworkManager -newer "${O}/nm.marker" -type f 2>/dev/null
	nmcli -f NAME,UUID,FILENAME connection show
	find /etc/NetworkManager/system-connections /etc/netplan -newer "${O}/nm.marker" -type f 2>/dev/null | while IFS= read -r f; do echo "--- ${f}"; cat "${f}"; done
	find /etc/NetworkManager/system-connections /etc/netplan -type f 2>/dev/null | sort >"${O}/now.list"
	comm -13 "${O}/nmbase.list" "${O}/now.list" | tee "${O}/nm-created.list"
	state after-modify
	dstate
}

nm_restore_up() {
	find /etc/NetworkManager/system-connections /etc/netplan -type f 2>/dev/null | sort >"${O}/now.list"
	echo "--- made since the copy (removed now)"
	comm -13 "${O}/nmbase.list" "${O}/now.list" | tee "${O}/nm-created.list" | rm_lines
	tar -C / -xpf "${O}/nmbase.tar"
	echo "=== files restored byte for byte; only nmcli connection up"
	nmcli connection up "$(nm_uuid)" 2>&1
	echo "up rc=$?"
	sleep 5
	nmcli -f ipv4.method,ipv4.addresses connection show "$(nm_uuid)" 2>&1
	state "restore + up only"
}

nm_restore_load() {
	f="$(cat "${O}/nmfile")"
	echo "=== connection load of the profile file (${f}), then reload, then up"
	if [ -n "${f}" ] && [ -e "${f}" ]; then nmcli connection load "${f}"; echo "load rc=$?"; else echo "no file to load (the profile had no file before the modify)"; fi
	nmcli -f ipv4.method,ipv4.addresses connection show "$(nm_uuid)" 2>&1
	nmcli connection reload
	echo "reload rc=$?"
	nmcli -f NAME,UUID,DEVICE,FILENAME connection show
	nmcli -f ipv4.method,ipv4.addresses connection show "$(nm_uuid)" 2>&1
	nmcli connection up "$(nm_uuid)" 2>&1 || nmcli device connect "${IF}" 2>&1
	sleep 6
	nm_refresh_uuid
	state "restore + load + reload + up"
	dstate
	if ! ip -4 -br addr show dev "${IF}" | grep -q 10.0.2.15; then
		echo "=== not back yet: netplan apply"
		command -v netplan >/dev/null && netplan apply
		sleep 8
		state "after netplan apply"
	fi
}

nm_ckpt() {
	local dev cp
	nm_refresh_uuid
	state "before the checkpoints"
	dev="$(nm_dev)"
	echo "device ${dev}"
	echo "=== control: checkpoint 30 s, change, wait"
	cp="$(busctl call org.freedesktop.NetworkManager /org/freedesktop/NetworkManager org.freedesktop.NetworkManager CheckpointCreate aouu 1 "${dev}" 30 0 | awk '{print $2}' | tr -d '"')"
	echo "checkpoint ${cp}"
	nm_modify_up
	state "changed under a 30 s checkpoint"
	sleep 40
	state "45 s later"
	nmcli -f ipv4.method,ipv4.addresses connection show "$(nm_uuid)" 2>&1
	nm_checkpoints
	nm_baseline
	state "baseline"
	echo "=== checkpoint 60 s, change, restart NetworkManager, wait"
	cp="$(busctl call org.freedesktop.NetworkManager /org/freedesktop/NetworkManager org.freedesktop.NetworkManager CheckpointCreate aouu 1 "$(nm_dev)" 60 0 | awk '{print $2}' | tr -d '"')"
	echo "checkpoint ${cp}"
	nm_modify_up
	systemctl restart NetworkManager
	sleep 10
	state "10 s after the NM restart"
	nm_checkpoints
	sleep 65
	state "75 s after the NM restart (checkpoint was 60 s)"
	nm_checkpoints
	nm_baseline
	state "baseline"
}

# a profile that is already a file on disk (a box where somebody saved the profile once): the bytes back,
# then up alone, then load + up
nm_persist() {
	nm_refresh_uuid
	nmcli connection modify "$(nm_uuid)" ipv4.method auto
	nmcli connection up "$(nm_uuid)"
	sleep 5
	f="$(nm_file)"
	echo "profile file now: ${f}"
	cp -p "${f}" "${O}/persist.bak"
	sha256sum "${f}"
	state "persisted DHCP profile"
	nm_modify_up
	sha256sum "${f}"
	echo "profile file after the change: $(nm_file)"
	state "changed"
	cp -p "${O}/persist.bak" "${f}"
	echo "=== bytes back; up only"
	nmcli connection up "$(nm_uuid)" 2>&1
	sleep 5
	state "bytes back + up only"
	echo "=== bytes back; load + up"
	nmcli connection load "${f}"
	echo "load rc=$?"
	nmcli connection up "$(nm_uuid)" 2>&1
	sleep 5
	nmcli -f ipv4.method,ipv4.addresses connection show "$(nm_uuid)"
	state "bytes back + load + up"
	sha256sum "${f}"
}

# the true byte copy of a profile that lived in memory: its /run file back, the file the modify made dropped
nm_revert_run() {
	local run created
	run="$(cat "${O}/nmfile")"
	echo "uuid before $(nm_uuid)"
	while IFS= read -r created; do
		[ -n "${created}" ] || continue
		rm -v -- "${created}"
		nmcli connection load "${created}"; echo "load of the removed ${created} rc=$?"
	done <"${O}/nm-created.list"
	install -m 0600 "${O}/runprofile.bak" "${run}"
	nmcli connection load "${run}"; echo "load ${run} rc=$?"
	nmcli -f NAME,UUID,DEVICE,FILENAME connection show
	nmcli -f ipv4.method,ipv4.addresses connection show "$(nm_uuid)" 2>&1
	nmcli connection up "$(nm_uuid)" 2>&1; echo "up rc=$?"
	sleep 6
	state "run file back + load + up"
	find /etc/NetworkManager/system-connections /etc/netplan -type f 2>/dev/null | sort
	cmp "${O}/runprofile.bak" "${run}" && echo "run file identical"
	nmcli -t -f UUID,DEVICE connection show --active | grep ":${IF}$"
	dstate
}

# reboot in the middle of a trial on NetworkManager, the core's restore played by a unit at boot
nm_reboot_mid() {
	printf '%s\n' '[Unit]' 'Description=ip-387 measure: the NM restore a core would do at its start' 'After=network.target NetworkManager.service' \
		'[Service]' 'Type=oneshot' "ExecStart=/bin/bash ${O}/m.sh nm-boot-revert" '[Install]' 'WantedBy=multi-user.target' >/etc/systemd/system/m-revert.service
	systemctl daemon-reload
	systemctl enable m-revert.service
	state "changed profile on disk, the revert unit enabled, reboot next"
	reboot_after
}

nm_boot_revert() {
	# Round 2 did delete + reload only: after a reboot NM had no profile left for the card and the box answered on
	# no address at all for 25 minutes. Here the full revert: the in-memory profile's /run file back (a reboot
	# empties /run), the file the modify made removed and dropped, both loaded, the old profile up.
	local run created
	run="$(cat "${O}/nmfile")"
	state "nm-boot-revert start"
	nmcli -f NAME,UUID,DEVICE,FILENAME connection show
	while IFS= read -r created; do
		[ -n "${created}" ] || continue
		rm -v -- "${created}"
		nmcli connection load "${created}"; echo "load of the removed ${created} rc=$?"
	done <"${O}/nm-created.list"
	install -D -m 0600 "${O}/runprofile.bak" "${run}"
	nmcli connection load "${run}"; echo "load ${run} rc=$?"
	nmcli connection up "$(nm_uuid)" 2>&1; echo "up rc=$?"
	sleep 6
	state "after the full revert at boot"
	nmcli -f NAME,UUID,DEVICE,FILENAME connection show
	find /etc/NetworkManager/system-connections /etc/netplan -type f 2>/dev/null | sort
}

nm_after_boot_revert() {
	systemctl disable m-revert.service
	grep -v '^+' "${O}/nm-boot-revert.log"
	state "after the boot revert"
	nmcli -f NAME,UUID,DEVICE,FILENAME connection show
	find /etc/NetworkManager/system-connections /etc/netplan -type f 2>/dev/null | sort
}

nm_ckpt_reboot() {
	busctl call org.freedesktop.NetworkManager /org/freedesktop/NetworkManager org.freedesktop.NetworkManager CheckpointCreate aouu 1 "$(nm_dev)" 90 0
	nm_modify_up
	state "changed under a 90 s checkpoint, reboot next"
	reboot_after
}

nm_after_reboot() {
	state "just after the reboot"
	nm_checkpoints
	sleep 100
	state "100 s after the reboot (checkpoint was 90 s)"
	nmcli -f ipv4.method,ipv4.addresses connection show "$(nm_uuid)" 2>&1
	nm_baseline
	state "baseline"
}

# --- lot 2 proof: the core's own "casaos network" (built from the branch) on this card ---------------------------
P_STATIC='{"method":"static","address":"10.0.2.50","prefix":24,"gateway":"10.0.2.2","dns":["10.0.2.3","9.9.9.9"]}'
P_DNS='{"method":"static","address":"10.0.2.50","prefix":"255.255.255.0","gateway":"10.0.2.2","dns":["1.1.1.1"]}'
P_DHCP='{"method":"dhcp"}'

p_files() { # label: every file the managers keep, with its checksum
	# Docker's bridges and lo come and go with Docker: left out
	find /etc/netplan /etc/NetworkManager/system-connections /run/NetworkManager/system-connections -type f 2>/dev/null | sort |
		grep -Ev '/(docker0|br-[0-9a-f]+|lo|veth[0-9a-f]*)\.nmconnection$' |
		while IFS= read -r f; do printf '%s  %s\n' "$(sha256sum <"${f}" | cut -c1-16)" "${f}"; done >"${O}/files-$1"
	echo "--- files ($1)"
	cat "${O}/files-$1"
}

p_install() {
	install -m 0755 /var/tmp/casaos /usr/bin/casaos
	# the core reverts a trial left open when it starts; here, without the rest of the stack, a unit does the same at boot
	cat >/etc/systemd/system/casaos-network-recover.service <<'UNIT'
[Unit]
Description=ReCasaOS: go back from a trial of an IPv4 address left open (stands in for the core's start)
After=network.target NetworkManager.service systemd-networkd.service
[Service]
Type=oneshot
ExecStart=/usr/bin/casaos network recover
[Install]
WantedBy=multi-user.target
UNIT
	systemctl daemon-reload
	systemctl enable casaos-network-recover.service
	casaos network list
	casaos network list >"${O}/list-0.json"
	p_files before
	state p-install
}

p_apply() { # body
	casaos network apply "${IF}" "$1" | tee "${O}/apply.json"
	rc=${PIPESTATUS[0]}
	echo "apply rc=${rc}"
	sleep 3
	state "after apply"
	dstate
	return "${rc}"
}

p_id() { grep -o '"id": "[^"]*"' "${O}/apply.json" | head -1 | cut -d'"' -f4; }
p_code() { grep -o '"code": "[^"]*"' "${O}/apply.json" | head -1 | cut -d'"' -f4; }

p_keep() {
	casaos network keep "$(p_id)" "$(p_code)"
	echo "keep rc=$?"
	casaos network list
}

p_wait_end() { # wait for the trial to end by itself (the backup timer), at most 330 s
	local i
	for i in $(seq 1 110); do
		casaos network list | grep -q '"trial": null' && break
		sleep 3
	done
	echo "trial ended after about $((i * 3)) s of waiting"
	sleep 5 # the resolver takes the DNS a moment after networkd
	systemctl list-timers --all 'casaos-network-revert-*' 2>&1 | head -5
	journalctl -u "casaos-network-revert-$(p_id).service" --no-pager 2>&1 | tail -20
	casaos network list
	state "after the end of the trial"
	dstate
}

p_stay() { # the trial was kept: nothing goes back, even after the backup timer's time
	sleep 240
	casaos network list
	systemctl list-timers --all 'casaos-network-revert-*' 2>&1 | head -5
	state "240 s after keep"
}

p_compare() { # label-a label-b
	if diff "${O}/files-$1" "${O}/files-$2"; then echo "SAME files-$1 files-$2"; else echo "DIFFER files-$1 files-$2"; fi
}

p_dhcp_reboot() {
	p_files before-d
	p_apply "${P_DHCP}"
	casaos network list | head -40
	reboot_after
}

p_after_boot() {
	state "after the boot"
	systemctl status casaos-network-recover.service --no-pager 2>&1 | tail -15
	journalctl -b -u casaos-network-recover.service --no-pager 2>&1 | tail -20
	casaos network list
	p_files after-d
	p_compare before-c after-d
}

exec >"${O}/${STEP}.log" 2>&1
set -x
case "${STEP}" in
info) info ;;
docker) docker_setup ;;
np-merge) np_merge ;;
np-apply) np_apply ;;
np-revert) np_revert ;;
np-try-notty) np_try_notty ;;
np-try-kill) np_try_kill ;;
np-reboot-keep) np_reboot_keep ;;
np-after-reboot) np_after_reboot ;;
np-reboot-revert) np_reboot_revert ;;
boot-revert) boot_revert ;;
np-after-revert) np_after_revert ;;
nm-setup-debian) nm_setup_debian ;;
nm-setup-ubuntu-desktop) nm_setup_ubuntu_desktop ;;
nm-info) nm_info ;;
nm-modify) nm_modify ;;
nm-restore-up) nm_restore_up ;;
nm-restore-load) nm_restore_load ;;
nm-ckpt) nm_ckpt ;;
nm-persist) nm_persist ;;
nm-revert-run) nm_revert_run ;;
nm-reboot-mid) nm_reboot_mid ;;
nm-boot-revert) nm_boot_revert ;;
nm-after-boot-revert) nm_after_boot_revert ;;
nm-ckpt-reboot) nm_ckpt_reboot ;;
nm-after-reboot) nm_after_reboot ;;
p-install) p_install ;;
p-apply-static | p-apply-static-b) p_apply "${P_STATIC}" ;;
p-wait-a) p_wait_end; p_files after-a; p_compare before after-a ;;
p-keep) p_keep; p_files kept ;;
p-stay) p_stay; p_files stay; p_compare kept stay ;;
p-apply-dns) p_files before-c; p_apply "${P_DNS}" ;;
p-wait-c) p_wait_end; p_files after-c; p_compare before-c after-c ;;
p-dhcp-reboot) p_dhcp_reboot ;;
p-after-boot) p_after_boot ;;
*) echo "unknown step ${STEP}"; false ;;
esac
rc=$?
echo "${rc}" >"${O}/${STEP}.done"
