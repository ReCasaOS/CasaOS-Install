#!/bin/bash
# Guest side of the ifupdown measure (ReCasaOS/CasaOS#387): the order of operations the plan proposes, by hand.
# A trial is a folder J on disk: list (one path a line), old/<n>, new/<n>. STOP=<n> hangs at a step, for a power cut.
export PATH=/usr/sbin:/usr/bin:/sbin:/bin LC_ALL=C
IF=ens3
J=/var/lib/fj
L() { echo "$(date +%s.%N | cut -c1-14) $*"; }
v6() { for k in accept_ra autoconf addr_gen_mode disable_ipv6 use_tempaddr; do printf '%s=%s ' $k "$(cat /proc/sys/net/ipv6/conf/${1:-$IF}/$k)"; done; echo; }
# dhcpcd turns the kernel's own IPv6 off for the card and leaves it so: back to what a new card gets
fix6() {
	[ -n "${FIX6:-}" ] || return 0
	L "before: $(v6)"
	for k in addr_gen_mode accept_ra autoconf; do cat /proc/sys/net/ipv6/conf/default/$k >/proc/sys/net/ipv6/conf/$IF/$k; done
	L "after: $(v6)"
}
hold() { [ "${STOP:-}" = "$1" ] && { L "hold at $1"; touch "/run/hold-$1"; sleep infinity; }; true; }
put() { # source, destination: atomic, synced, with the owner and mode of the destination
	local t
	t="$(dirname "$2")/.recasaos-$$"
	cp "$1" "$t" && { [ ! -e "$2" ] || { chown --reference="$2" "$t"; chmod --reference="$2" "$t"; }; } && sync "$t" && mv "$t" "$2" && sync "$(dirname "$2")"
}
clients() {
	pgrep -f "dhclient|dhcpcd|udhcpc" | while read -r p; do
		c="$(tr '\0' ' ' 2>/dev/null <"/proc/$p/cmdline")"
		case "$c" in *bash* | "") ;; *) echo "pid $p cgroup $(cut -d: -f3 "/proc/$p/cgroup" 2>/dev/null | tail -1) :: $c" ;; esac
	done
}
addr4() { ip -4 -o addr show dev "$IF" scope global | awk '$4 !~ /^169\.254\./ {print $4}'; } # not the one dhcpcd gives itself
up() {
	local r
	L "ifup $* $IF"
	timeout "${UPT:-90}" systemd-run --scope --quiet ifup "$@" "$IF"
	r=$?
	L "ifup rc=$r addr=$(addr4 | tr '\n' ' ')"
	# dhcpcd is done as soon as IPv6 is: the IPv4 address may come later, or never
	[ $r = 0 ] && for _ in $(seq 1 $((${WAITA:-45} * 5))); do [ -n "$(addr4)" ] && break; sleep 0.2; done
	L "address: $(addr4 | tr '\n' ' ')"
	return $r
}
down() {
	L "ifdown $IF"
	timeout 120 ifdown "$IF"
	L "ifdown rc=$? clients=$(clients | wc -l) addr=$(addr4 | tr '\n' ' ')"
}
settle() { # networking.service and ifup@ may still be waiting for a lease at boot
	local i u busy
	for i in $(seq 1 700); do
		busy=
		for u in networking.service "ifup@$IF.service"; do [ "$(systemctl show -p ActiveState --value "$u")" = activating ] && busy="$u"; done
		[ -z "$busy" ] && break
		[ $((i % 20)) = 1 ] && L "waiting for $busy"
		sleep 1
	done
}
each() {
	local n=0 p
	while IFS= read -r p; do
		put "$J/$1/$n" "$p"
		n=$((n + 1))
	done <"$J/list"
}
revert() {
	[ -d "$J" ] || { L "no trial"; return; }
	local force=
	if grep -q "^$IF=" /run/network/ifstate 2>/dev/null; then
		down
	else
		L "not in ifstate: the fallback"
		dhcpcd -k "$IF" 2>&1 | tail -2
		pkill -f "dhclient.*$IF"
		ip -4 addr flush dev "$IF"
		force=--force
	fi
	hold r1
	fix6
	each old
	hold r2
	up $force
	if [ -n "$(addr4)" ]; then
		rm -rf "$J"
		sync
		L "reverted $(addr4 | tr '\n' ' ')"
	else
		L "no address after the revert, the trial stays"
		return 1
	fi
}
case "$1" in
begin) # path new-content-file ...
	shift
	rm -rf "$J" "$J.t"
	mkdir -p "$J.t/old" "$J.t/new"
	n=0
	while [ $# -gt 0 ]; do
		echo "$1" >>"$J.t/list"
		cp -pL "$1" "$J.t/old/$n"
		cp "$2" "$J.t/new/$n"
		n=$((n + 1))
		shift 2
	done
	sync
	mv "$J.t" "$J"
	sync
	L begun
	;;
apply)
	down
	hold a1
	fix6
	each new
	hold a2
	up
	r=$?
	hold a3
	exit $r
	;;
revert) revert ;;
keep)
	rm -rf "$J"
	sync
	L kept
	;;
recover)
	[ -d "$J" ] || exit 0
	L "boot: a trial is open, uptime $(cut -d' ' -f1 /proc/uptime)"
	settle
	L "settled, address $(addr4 | tr '\n' ' ')"
	for _ in $(seq 1 10); do
		revert && break
		sleep 10
	done
	L "done, uptime $(cut -d' ' -f1 /proc/uptime)"
	;;
clients) clients ;;
v6)
	echo "$IF: $(v6)"
	echo "default: $(v6 default)"
	;;
state)
	echo "addr4: $(addr4 | tr '\n' ' ')"
	echo "link-local: $(ip -4 -o addr show dev $IF | grep -o '169\.254[0-9./]*' | head -1)"
	echo "addr6: $(ip -6 -o addr show dev $IF scope global | awk '{print $4}' | tr '\n' ' ')"
	echo "route: $(ip -4 route show default | tr '\n' ';')"
	echo "ifstate: $(tr '\n' ' ' 2>/dev/null </run/network/ifstate)"
	echo "resolv: $(readlink /etc/resolv.conf || echo 'a file') :: $(grep -v '^#' /etc/resolv.conf | tr '\n' ';')"
	echo "clients:"
	clients
	;;
esac
