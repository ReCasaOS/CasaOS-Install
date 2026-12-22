#!/usr/bin/env python3
"""Runner side of the ifupdown measure (ReCasaOS/CasaOS#387). Usage: run.py <leg>. The guest is driven through
the QEMU guest agent, which does not use the network that is measured. Results: out/results.json, out/log.txt."""
import base64
import json
import os
import signal
import socket
import subprocess
import sys
import threading
import time
import traceback

LEG = sys.argv[1]
HERE = os.path.dirname(os.path.abspath(__file__))
GW, NEW = "192.168.77.1", "192.168.77.50"
MAC = "52:54:00:12:34:56"
os.makedirs("out", exist_ok=True)
T0 = time.time()
logf = open("out/log.txt", "a", buffering=1)
results = []


def log(*a):
    line = f"{time.time() - T0:7.1f} " + " ".join(str(x) for x in a)
    print(line, flush=True)
    logf.write(line + "\n")


def save():
    with open("out/results.json", "w") as f:
        json.dump(results, f, indent=1)


def check(m, what, ok, detail=""):
    results.append({"m": m, "what": what, "ok": bool(ok), "detail": str(detail)[:3000]})
    log(f"{'PASS' if ok else 'FAIL'} [{m}] {what} | {detail}")
    save()


def note(m, what, detail):
    results.append({"m": m, "what": what, "ok": None, "detail": str(detail)[:6000]})
    log(f"NOTE [{m}] {what}\n{detail}")
    save()


def sh(cmd):
    return subprocess.run(cmd, shell=True, capture_output=True, text=True)


class VM:
    def __init__(self, extra=()):
        self.extra, self.p, self.boot = list(extra), None, None

    def start(self):
        if os.path.exists("qga.sock"):
            os.remove("qga.sock")
        self.p = subprocess.Popen(
            ["qemu-system-x86_64", "-enable-kvm", "-cpu", "host", "-m", "2048", "-smp", "2", "-display", "none",
             "-drive", "file=disk.img,if=none,id=d0,format=qcow2", "-device", "virtio-blk-pci,drive=d0,addr=0x4",
             "-netdev", "tap,id=n0,ifname=tap387,script=no,downscript=no",
             "-device", f"virtio-net-pci,netdev=n0,mac={MAC},addr=0x3",
             "-device", "virtio-serial-pci,addr=0x6", "-chardev", "socket,path=qga.sock,server=on,wait=off,id=q0",
             "-device", "virtserialport,chardev=q0,name=org.qemu.guest_agent.0",
             "-serial", f"file:out/serial-{int(time.time())}.log", *self.extra])
        self.wait_agent()

    def cut(self):
        log("power cut")
        self.p.send_signal(signal.SIGKILL)
        self.p.wait()

    def _talk(self, msg, timeout=10):
        s = socket.socket(socket.AF_UNIX)
        s.settimeout(timeout)
        try:
            s.connect("qga.sock")
            f = s.makefile("rwb")
            sid = int(time.time() * 1000) % 10**9
            f.write(json.dumps({"execute": "guest-sync", "arguments": {"id": sid}}).encode() + b"\n")
            f.flush()
            while True:
                line = f.readline()
                if not line:
                    raise OSError("agent closed")
                try:
                    if json.loads(line.lstrip(b"\xff")).get("return") == sid:
                        break
                except (ValueError, AttributeError):
                    pass
            f.write(json.dumps(msg).encode() + b"\n")
            f.flush()
            return json.loads(f.readline())
        finally:
            s.close()

    def call(self, name, **a):
        r = self._talk({"execute": name, "arguments": a})
        if "error" in r:
            raise RuntimeError(r["error"])
        return r["return"]

    def wait_agent(self, seconds=900, other_than=None):
        end = time.time() + seconds
        while time.time() < end:
            try:
                b = self.sh("cat /proc/sys/kernel/random/boot_id", timeout=8, quiet=True)[1].strip()
                if b and b != other_than:
                    self.boot = b
                    return
            except (OSError, RuntimeError, ValueError):  # TimeoutError is an OSError
                pass
            time.sleep(1)
        raise TimeoutError("the guest agent does not answer")

    def sh(self, cmd, timeout=120, quiet=False):
        """runs cmd as root in the guest; its output goes to a file, so a daemon it leaves behind holds nothing"""
        f = f"/run/q{int(time.time() * 1000)}"
        full = ("export PATH=/usr/sbin:/usr/bin:/sbin:/bin LC_ALL=C DEBIAN_FRONTEND=noninteractive; "
                f"(\n{cmd}\n) >{f} 2>&1 </dev/null; r=$?; cat {f}; exit $r")
        pid = self.call("guest-exec", path="/bin/bash", arg=["-c", full], **{"capture-output": True})["pid"]
        end = time.time() + timeout
        while time.time() < end:
            st = self.call("guest-exec-status", pid=pid)
            if st["exited"]:
                out = base64.b64decode(st.get("out-data", "")).decode(errors="replace")
                rc = st.get("exitcode", -1)
                if not quiet:
                    log(f"$ {cmd[:300]}\n   rc={rc}\n{out[-6000:]}")
                return rc, out
            time.sleep(0.25)
        raise TimeoutError(cmd[:200])

    def q(self, cmd, timeout=120):
        return self.sh(cmd, timeout=timeout, quiet=True)[1]

    def put(self, path, text, mode="644"):
        b = base64.b64encode(text.encode()).decode()
        rc, o = self.sh(f"mkdir -p $(dirname {path}); echo {b} | base64 -d >{path} && chmod {mode} {path}", quiet=True)
        assert rc == 0, o

    def cat(self, path):
        return self.q(f"cat {path}")

    def net(self, arg, env="", timeout=400):
        return self.sh(f"{env} /root/net.sh {arg}", timeout=timeout)

    def state(self):
        return self.q("/root/net.sh state")

    def no_client(self):
        return not self.q("/root/net.sh clients").strip()

    def booted(self, trial=True, seconds=900):
        """after a restart or a cut: the end of the boot, then no trial left"""
        self.sh("timeout 700 systemctl is-system-running --wait", timeout=720, quiet=True)
        end = time.time() + seconds
        while trial and time.time() < end and self.sh("test -d /var/lib/fj", quiet=True)[0] == 0:
            time.sleep(2)
        note("boot", "recover log", self.q("cat /var/log/recover.log 2>/dev/null; : >/var/log/recover.log; systemctl --failed --no-legend"))

    def reboot(self, trial=True):
        old, t = self.boot, time.time()
        try:
            self.sh("systemctl reboot", timeout=5, quiet=True)
        except (OSError, RuntimeError, ValueError):
            pass
        self.wait_agent(other_than=old)
        self.booted(trial)
        return t


class Watch:
    """pings the old and the new address twice a second"""

    def __init__(self, old, new):
        self.ips, self.rows, self.on = {"old": old, "new": new}, [], True
        self.t = [threading.Thread(target=self._one, args=(n, ip), daemon=True) for n, ip in self.ips.items()]
        for t in self.t:
            t.start()

    def _one(self, n, ip):
        while self.on:
            t = time.time()
            ok = subprocess.run(["ping", "-n", "-c1", "-W1", ip], capture_output=True).returncode == 0
            self.rows.append((t, n, ok))
            time.sleep(max(0, 0.5 - (time.time() - t)))

    def gap(self):
        end = time.time() + 40
        while time.time() < end and not any(n == "new" and ok for t, n, ok in self.rows):
            time.sleep(0.5)
        self.on = False
        for t in self.t:
            t.join()
        last = max([t for t, n, ok in self.rows if n == "old" and ok], default=None)
        first = min([t for t, n, ok in self.rows if n == "new" and ok], default=None)
        return f"{first - last:.1f} s without an answer" if last and first else f"last old {last}, first new {first}"


def ping(ip, seconds=30):
    end = time.time() + seconds
    while ip and time.time() < end:
        if subprocess.run(["ping", "-n", "-c1", "-W1", ip], capture_output=True).returncode == 0:
            return True
        time.sleep(0.5)
    return False


def dhcp(on=True):
    sh("sudo pkill -F /tmp/dnsmasq387.pid; sleep 1")
    if on:
        r = sh("sudo dnsmasq --interface=br387 --bind-interfaces --except-interface=lo "
               "--dhcp-range=192.168.77.100,192.168.77.150,2m --enable-ra --dhcp-range=fd77::,ra-only --dhcp-authoritative "
               "--dhcp-leasefile=/opt/dm387/leases --log-dhcp --log-facility=/opt/dm387/dnsmasq.log --pid-file=/tmp/dnsmasq387.pid")
        assert r.returncode == 0, r.stderr
    log("DHCP server", "on" if on else "off")


def dpos():
    return int(sh("sudo stat -c %s /opt/dm387/dnsmasq.log").stdout or 0)


def dlog(since):
    return sh(f"sudo tail -c +{since + 1} /opt/dm387/dnsmasq.log | grep -oE 'DHCP(DISCOVER|OFFER|REQUEST|ACK|NAK|RELEASE|DECLINE)\\(.*'").stdout


# ---- the text of a stanza
DROP = ("address", "netmask", "broadcast", "network", "gateway", "dns-nameservers")


def edit(text, method, addr=NEW, dns=None):
    out, inside = [], False
    for line in text.splitlines():
        w = line.split()
        if w and (w[0] in ("iface", "auto", "mapping", "source", "source-directory") or w[0].startswith("allow-")):
            inside = w[:3] == ["iface", "ens3", "inet"]
            if inside:
                out.append(f"iface ens3 inet {method}")
                if method == "static":
                    out += [f"    address {addr}/24", f"    gateway {GW}"] + ([f"    dns-nameservers {dns}"] if dns else [])
                continue
        if inside and w and w[0] in DROP:
            continue
        out.append(line)
    return "\n".join(out) + "\n"


RESOLV = f"nameserver {GW}\nnameserver 9.9.9.9\n"
UP = "systemd-run --scope --quiet ifup"


def stanza_file(vm):
    return vm.q("grep -lE '^iface ens3 inet ' /etc/network/interfaces /etc/network/interfaces.d/* 2>/dev/null | head -1").strip()


def begin(vm, f, text, resolv=None):
    """resolv.conf is always in the trial: a DHCP client that stops empties it"""
    vm.put("/root/n0", text)
    args = f"{f} /root/n0"
    if vm.sh("test -f /etc/resolv.conf -a ! -L /etc/resolv.conf", quiet=True)[0] == 0:
        vm.put("/root/n1", resolv or vm.cat("/etc/resolv.conf"))
        args += " /etc/resolv.conf /root/n1"
    rc, o = vm.net(f"begin {args}")
    assert rc == 0, o


def sums(vm, f):
    return vm.q(f"sha256sum {f}; stat -c '%a %U:%G' {f}")


def lease(vm):
    """the card's address, waiting up to 30 s for one"""
    return vm.q("for i in $(seq 1 150); do a=$(ip -4 -o addr show dev ens3 scope global | awk '$4 !~ /^169/ {print $4}' | cut -d/ -f1 | head -1); "
                "[ -n \"$a\" ] && break; sleep 0.2; done; echo $a").strip()


def resolved(vm):
    return "9.9.9.9" in vm.cat("/etc/resolv.conf")


def setup(vm):
    with open(f"{HERE}/net.sh") as fh:
        vm.put("/root/net.sh", fh.read(), "755")
    vm.put("/etc/systemd/system/fakerecover.service",
           "[Unit]\nDescription=goes back at boot, ordered as casaos.service\n[Service]\n"
           "ExecStart=/bin/bash -c '/root/net.sh recover >>/var/log/recover.log 2>&1'\n[Install]\nWantedBy=multi-user.target\n")
    vm.put("/usr/local/sbin/fc.sh",
           "#!/bin/bash\nmkdir -p /run/fc\nwhile :; do\n\tfor f in /run/fc/*.job; do\n\t\t[ -e \"$f\" ] || continue\n"
           "\t\tbash \"$f\" >\"$f.out\" 2>&1 </dev/null\n\t\tmv \"$f\" \"$f.done\"\n\tdone\n\tsleep 0.5\ndone\n", "755")
    vm.put("/etc/systemd/system/fakecasaos.service",
           "[Unit]\nDescription=stands for casaos.service: no KillMode\n[Service]\nExecStart=/usr/local/sbin/fc.sh\nRestart=always\n"
           "[Install]\nWantedBy=multi-user.target\n")
    vm.sh("systemctl daemon-reload; systemctl enable fakerecover fakecasaos; systemctl start fakecasaos")


def to_ifupdown(vm, pkgs):
    """a cloud image made to look like what Debian's installer writes"""
    vm.sh("cloud-init status --wait; apt-get update -qq", timeout=400)
    rc, o = vm.sh(f"apt-get install -y -qq {pkgs}", timeout=600)
    assert rc == 0, o[-800:]
    vm.put("/etc/network/interfaces",
           "# This file describes the network interfaces available on your system\n# and how to activate them. "
           "For more information, see interfaces(5).\n\nsource /etc/network/interfaces.d/*\n\n# The loopback network interface\n"
           "auto lo\niface lo inet loopback\n\n# The primary network interface\nallow-hotplug ens3\niface ens3 inet dhcp\n")
    vm.sh("echo 'network: {config: disabled}' >/etc/cloud/cloud.cfg.d/99-disable-network-config.cfg; "
          "rm -f /etc/netplan/*.yaml /etc/network/interfaces.d/*; netplan generate; "
          "systemctl disable --now systemd-resolved; rm -f /etc/resolv.conf; echo 'nameserver 192.168.77.1' >/etc/resolv.conf; "
          "systemctl disable systemd-networkd.service systemd-networkd.socket systemd-networkd-wait-online.service; systemctl enable networking")


# ---- the measures
def m1(vm):
    f = stanza_file(vm)
    note("M1", "what is on disk and running", vm.q(
        "head -2 /etc/os-release; dpkg-query -W ifupdown ifupdown2 ifupdown-ng dhcpcd-base isc-dhcp-client udhcpc resolvconf openresolv "
        "network-manager netplan.io systemd-resolved 2>/dev/null; for f in /etc/network/interfaces /etc/network/interfaces.d/*; do "
        "echo \"--- $f\"; cat $f; done; echo '--- resolv'; ls -l /etc/resolv.conf; cat /etc/resolv.conf; echo '--- state'; ls -l /run/network; "
        "cat /run/network/ifstate; systemctl list-units --all --no-legend 'ifup@*' networking.service; ls /etc/network/if-*.d; /root/net.sh state"))
    check("M1", "one file holds the stanza", f, f)
    return f


def m2(vm, f):
    note("M2", "ifquery on the current setting", vm.q("ifquery ens3; echo rc=$?; ifquery --state; echo auto; ifquery --list; echo hotplug; ifquery --list --allow=hotplug"))
    text = vm.cat(f)
    vm.put("/root/q", edit(text, "static", dns="192.168.77.1 9.9.9.9"))
    rc, o = vm.sh("ifquery --interfaces=/root/q ens3", quiet=True)
    got = dict(line.split(": ", 1) for line in o.splitlines() if ": " in line)
    check("M2", "ifquery reads our address, gateway and DNS back",
          rc == 0 and got.get("address", "").startswith(NEW) and got.get("gateway") == GW and got.get("dns-nameservers") == "192.168.77.1 9.9.9.9", o)
    vm.put("/root/q2", "iface ens3 inet static\n  address 10.1.1.1/24\n" + edit(text, "static"))
    note("M2", "ifquery with two inet stanzas for the card", vm.q("ifquery --interfaces=/root/q2 ens3; echo rc=$?"))


def m3_m5(vm, f):
    text = vm.cat(f)
    # the wrong order, as a witness
    vm.put("/root/w", edit(text, "static"))
    vm.sh(f"cp -p {f} /root/orig; cat /root/w >{f}; ifdown ens3; ifup ens3; sleep 2; /root/net.sh state", timeout=300)
    note("M3", "the wrong order (file first, then ifdown): the DHCP clients left", vm.q("/root/net.sh clients") or "none")
    vm.q("sleep 130", timeout=200)
    note("M3", "the wrong order, one lease later", vm.state())
    vm.sh(f"cat /root/orig >{f}; dhcpcd -k ens3; pkill dhclient; ip -4 addr flush dev ens3; ifdown --force ens3; {UP} --force ens3", timeout=300)
    old, before = lease(vm), sums(vm, f)
    # the right order
    begin(vm, f, edit(text, "static"), RESOLV)
    w = Watch(old, NEW)
    vm.net("apply")
    check("M3", "DHCP to fixed: answers at the new address", ping(NEW), w.gap())
    st = vm.state()
    check("M3", "DHCP to fixed: one address, one default route, no DHCP client left, our DNS",
          f"addr4: {NEW}/24 \n" in st and st.split("route: ")[1].split("\n")[0].count("default") == 1 and vm.no_client() and "9.9.9.9" in st, st)
    w, pos = Watch(NEW, old), dpos()
    vm.net("revert")
    back = lease(vm)
    ok = ping(back)
    check("M5", "revert of DHCP to fixed: file identical, with its owner and mode", sums(vm, f) == before, before)
    check("M5", "revert of DHCP to fixed: the same address, by DHCP", back == old and ok, f"{old} then {back}; {w.gap()}\n{dlog(pos)}\n{vm.state()}")
    # kept, then back to DHCP
    begin(vm, f, edit(text, "static"), RESOLV)
    vm.net("apply")
    vm.net("keep")
    fixed, fixedsum = vm.cat(f), sums(vm, f)
    begin(vm, f, edit(fixed, "dhcp"))
    w = Watch(NEW, old)
    vm.net("apply")
    st = vm.state()
    ping(old, 10)
    check("M3", "fixed to DHCP: a lease, a client, one default route",
          lease(vm).startswith("192.168.77.1") and not vm.no_client() and st.split("route: ")[1].split("\n")[0].count("default") == 1, f"{w.gap()}\n{st}")
    note("M3", "the DNS file once DHCP is back", vm.cat("/etc/resolv.conf"))
    vm.net("revert")
    check("M5", "revert of fixed to DHCP: file identical, the fixed address back, no client",
          sums(vm, f) == fixedsum and lease(vm) == NEW and vm.no_client() and resolved(vm), vm.state())
    begin(vm, f, text)
    vm.net("apply")
    vm.net("keep")


def m4(vm):
    def turn(cmd):
        vm.sh("rm -rf /run/fc/*")
        vm.put("/run/fc/a.t", cmd)
        vm.sh("mv /run/fc/a.t /run/fc/a.job; for i in $(seq 1 150); do [ -e /run/fc/a.job.done ] && break; sleep 1; done; cat /run/fc/a.job.out", timeout=200)
        c0 = vm.q("/root/net.sh clients")
        vm.sh("systemctl restart fakecasaos; sleep 3")
        c1, pos = vm.q("/root/net.sh clients"), dpos()
        time.sleep(200)
        a, d = lease(vm), dlog(pos)
        return c1, a, d, f"before:\n{c0}\nafter the restart:\n{c1 or 'NONE'}\naddress 200 s later (2 min lease): {a or 'NONE'}\nDHCP since:\n{d or 'nothing'}"
    note("M4", "witness: ifup from the service itself, service restarted", turn("ifdown ens3; ifup ens3")[3])
    vm.sh(f"ifdown --force ens3; {UP} --force ens3", timeout=200)
    c1, a, d, text = turn(f"ifdown ens3; {UP} ens3; echo rc=$?")
    check("M4", "ifup in a scope: the client outlives a restart of the service and renews", c1.strip() and a and "DHCPACK" in d, text)
    vm.sh(f"systemd-run --unit=fct --collect --wait bash -c 'ifdown ens3; {UP} ens3'", timeout=200)
    lease(vm)
    c = vm.q("sleep 3; /root/net.sh clients")
    check("M4", "same from a timer's unit that ends", c.strip() and lease(vm), c)
    _, o = vm.sh(f"ifdown ens3; s=$(date +%s); timeout 60 bash -c '{UP} ens3 | cat'; echo \"rc=$? after $(( $(date +%s) - s )) s\"", timeout=200)
    note("M4", "does the client keep the output pipe open? (60 s = yes)", o[-400:])
    vm.sh(f"test -n \"$(ip -4 -o addr show dev ens3 scope global)\" || {{ ifdown --force ens3; {UP} --force ens3; }}", timeout=200)


def m6(vm, f):
    text, old, pos = vm.cat(f), lease(vm), dpos()
    begin(vm, f, edit(text, "static"), RESOLV)
    vm.net("apply")
    d = dlog(pos)
    note("M6", "does ifdown give the lease back?", ("YES\n" if "DHCPRELEASE" in d else "NO\n") + d)
    r = sh("sudo ip netns add o; sudo ip link add vo type veth peer name vb; sudo ip link set vo netns o; sudo ip link set vb master br387 up; "
           f"sudo ip netns exec o ip link set vo up; sleep 3; sudo ip netns exec o busybox udhcpc -i vo -r {old} -n -q -f -s /bin/true; "
           f"sudo ip netns exec o ip addr add {old}/24 dev vo")
    note("M6", "another machine asks for the old address", r.stdout + r.stderr)
    vm.net("revert")
    back = lease(vm)
    check("M6", "the old address was taken meanwhile: the box still gets a working one", back and ping(back), f"{old} then {back or 'NONE'}\n{dlog(pos)}")
    sh("sudo ip netns del o; sleep 1")
    vm.sh(f"ifdown ens3; {UP} ens3", timeout=200)


def m7(vm, f):
    text, old, before = vm.cat(f), lease(vm), sums(vm, f)
    link = vm.sh("test -L /etc/resolv.conf", quiet=True)[0] == 0
    dns = "192.168.77.1 9.9.9.9" if link else None
    begin(vm, f, edit(text, "static", dns=dns), RESOLV)
    vm.net("apply")
    t = vm.reboot()
    back = lease(vm)
    ok = back and back != NEW and ping(back)
    check("M7", "restart in a trial to fixed: DHCP is back, file identical", ok and sums(vm, f) == before, f"{old} then {back}, {time.time() - t:.0f} s after the restart\n{vm.state()}")
    begin(vm, f, edit(text, "static", dns=dns), RESOLV)
    vm.net("apply")
    vm.net("keep")
    vm.reboot(False)
    check("M7", "a kept fixed address after a restart", lease(vm) == NEW and ping(NEW) and "9.9.9.9" in vm.cat("/etc/resolv.conf"), vm.state())
    fixed, b2 = vm.cat(f), sums(vm, f)
    begin(vm, f, edit(fixed, "dhcp"))
    vm.net("apply")
    t = vm.reboot()
    check("M7", "restart in a trial to DHCP: the fixed address is back, file identical, no client",
          lease(vm) == NEW and ping(NEW) and sums(vm, f) == b2 and vm.no_client() and resolved(vm), f"{time.time() - t:.0f} s after the restart\n{vm.state()}")
    return fixed


def m9(vm, f, fixed):
    """from a fixed address, to a DHCP server that does not answer"""
    dhcp(False)
    begin(vm, f, edit(fixed, "dhcp"))
    t = time.time()
    vm.net("apply", "UPT=400", timeout=600)
    note("M9", "ifup with a silent DHCP server", f"{time.time() - t:.0f} s\n{vm.state()}")
    vm.net("revert")
    check("M9", "revert from it", lease(vm) == NEW and ping(NEW) and vm.no_client(), vm.state())
    begin(vm, f, edit(fixed, "dhcp"))
    vm.net("apply", "UPT=45", timeout=200)
    note("M9", "ifup stopped after 45 s", vm.state())
    vm.net("revert")
    check("M9", "revert after ifup was stopped at 45 s", lease(vm) == NEW and ping(NEW) and vm.no_client(), vm.state())
    begin(vm, f, edit(fixed, "dhcp"))
    vm.net("apply", "UPT=45", timeout=200)
    t = vm.reboot()
    check("M9", "restart in that trial, the DHCP server still silent", lease(vm) == NEW and ping(NEW), f"all back {time.time() - t:.0f} s after the restart\n{vm.state()}")
    dhcp(True)


def m10(vm, f, fixed):
    begin(vm, f, edit(fixed, "static").replace(f"gateway {GW}", "gateway 999.1.1.1"))
    vm.net("apply")
    note("M10", "after an ifup that fails", vm.state())
    vm.net("revert")
    check("M10", "the fallback brings the card back", lease(vm) == NEW and ping(NEW) and "ens3=ens3" in vm.state(), vm.state())


def m8(vm, f, fixed):
    for stop, what in (("a1", "after ifdown"), ("a2", "after the new file, before ifup"), ("a3", "once applied"), ("r2", "in the revert, before ifup")):
        before = sums(vm, f)
        begin(vm, f, edit(fixed, "dhcp"))
        if stop == "r2":
            vm.net("apply")
        vm.sh(f"rm -f /run/hold-*; STOP={stop} setsid /root/net.sh {'revert' if stop == 'r2' else 'apply'} >/root/hold.log 2>&1 &\n"
              f"for i in $(seq 1 90); do [ -e /run/hold-{stop} ] && break; sleep 1; done; cat /root/hold.log", timeout=150)
        vm.cut()
        vm.start()
        vm.booted()
        check("M8", f"power cut {what}: the fixed address is back, file identical", lease(vm) == NEW and ping(NEW) and sums(vm, f) == before and resolved(vm), vm.state())


def to(vm, f, text):
    begin(vm, f, text)
    vm.net("apply")
    vm.net("keep")


def m12(vm, f, text):
    s0 = vm.q("sleep 5; /root/net.sh state")
    begin(vm, f, edit(text, "static"), RESOLV)
    vm.net("apply")
    note("M12", "IPv6 by router advertisement, no inet6 stanza: DHCP, then fixed", s0 + "\n---\n" + vm.q("sleep 20; /root/net.sh state"))
    vm.net("revert")
    t6 = text.rstrip("\n") + "\niface ens3 inet6 auto\n"
    to(vm, f, t6)
    s0 = vm.q("sleep 5; /root/net.sh state")
    begin(vm, f, edit(t6, "static"), RESOLV)
    vm.net("apply")
    st = vm.q("sleep 5; /root/net.sh state")
    check("M12", "with an inet6 auto stanza beside it: IPv6 is there again after the change", "fd77" in st, s0 + "\n---\n" + st)
    vm.net("revert")
    st = vm.q("sleep 5; /root/net.sh state")
    check("M12", "and after the revert", "fd77" in st, st)
    to(vm, f, text)


def m13(vm, f, text):
    img = "mirror.gcr.io/library/nginx:alpine"
    rc, o = vm.sh("apt-get install -y -qq docker.io && docker network create n1 && "
                  f"docker run -d --name web --network n1 -p 8081:80 {img} && docker run -d --name other --network n1 {img} && sleep 5", timeout=600)
    if rc:
        note("M13", "Docker could not be set up", o[-1500:])
        return

    def web(ip):
        return sh(f"curl -s -o /dev/null -m 5 -w '%{{http_code}}' http://{ip}:8081/").stdout
    a = web(lease(vm))
    begin(vm, f, edit(text, "static"), RESOLV)
    vm.net("apply")
    b = web(NEW)
    inner = vm.q("docker exec other wget -qO- -T 5 http://web/ | grep -c 'Welcome to nginx'; docker exec other nslookup deb.debian.org 2>&1 | tail -4")
    vm.net("revert")
    c = web(lease(vm))
    check("M13", "Docker: the published port follows, containers find each other", (a, b, c) == ("200", "200", "200") and inner[0] != "0", f"{a} {b} {c}\n{inner}")


def m11(vm, f, text):
    for pkg, first in (("resolvconf", ""), ("systemd-resolved", "apt-get purge -y -qq resolvconf; ")):
        rc, o = vm.sh(f"{first}rm -f /etc/resolv.conf; echo nameserver {GW} >/etc/resolv.conf; apt-get install -y -qq {pkg}", timeout=300)
        if rc:
            note("M11", f"{pkg} not installed", o[-800:])
            continue
        vm.sh(f"ls -l /etc/resolv.conf /etc/network/if-up.d; ifdown ens3; {UP} ens3", timeout=200)
        note("M11", f"{pkg}: with DHCP", vm.state() + vm.q("resolvectl dns 2>/dev/null"))
        begin(vm, f, edit(text, "static", dns="192.168.77.1 9.9.9.9"))
        vm.net("apply")
        s = vm.state() + vm.q("resolvectl dns 2>/dev/null; getent hosts deb.debian.org")
        check("M11", f"{pkg}: dns-nameservers of a fixed address is used", "9.9.9.9" in s, s)
        vm.net("revert")
        note("M11", f"{pkg}: after the revert", vm.state())


def detect(vm):
    return vm.q(
        "echo \"NM: $(systemctl is-active NetworkManager) $(nmcli -t -f DEVICE,STATE,CONNECTION device 2>/dev/null | grep ^ens3)\"; "
        "echo \"NM active: $(nmcli -t -f UUID,DEVICE,FILENAME connection show --active 2>/dev/null | grep ens3)\"; "
        "echo \"networkd: $(systemctl is-active systemd-networkd) $(networkctl status ens3 2>/dev/null | grep -E 'Network File|State:' | tr -s ' ' | tr '\\n' ' ')\"; "
        "echo \"ifstate: $(cat /run/network/ifstate 2>&1 | tr '\\n' ' ')\"; "
        "ls -d /run/ifstate /run/network/* /usr/share/ifupdown2 /usr/libexec/ifupdown-ng /var/tmp/network 2>/dev/null | tr '\\n' ' '; echo; "
        "cat /run/ifstate 2>/dev/null; readlink -f $(command -v ifup); "
        "dpkg-query -W -f '${Package} ${Status}\\n' ifupdown ifupdown2 ifupdown-ng ifupdown-ng-compat 2>/dev/null; ip -4 -br addr show ens3")


def ipv6(vm):
    """what dhcpcd leaves behind, and what gives IPv6 back"""
    f = stanza_file(vm)
    text = vm.cat(f)

    def st():
        return vm.q("sleep 15; /root/net.sh v6; ip -6 -br addr show ens3; ip -6 route show default; /root/net.sh state | head -4")
    lease(vm)
    note("M12", "DHCP by dhcpcd", st())
    begin(vm, f, edit(text, "static"), RESOLV)
    vm.net("apply")
    note("M12", "fixed after it, nothing done", st())
    vm.net("keep")
    vm.reboot(False)
    base = st()
    note("M12", "that fixed address after a restart: what it should be", base)
    fixed = vm.cat(f)
    begin(vm, f, edit(fixed, "dhcp"))
    vm.net("apply")
    vm.net("revert")
    s = st()
    check("M12", "witness, fixed to DHCP and back, nothing done: IPv6 is as before", "fd77" in s, s)
    vm.reboot(False)
    begin(vm, f, edit(fixed, "dhcp"))
    vm.net("apply", "FIX6=1")
    s = st()
    check("M12", "with the fix, the DHCP step still has IPv4 and IPv6", "fd77" in s and lease(vm).startswith("192.168.77.1"), s)
    vm.net("revert", "FIX6=1")
    s = st()
    check("M12", "with the fix, back to fixed: IPv4 and IPv6 as before the trial", "fd77" in s and lease(vm) == NEW, s + "\n--- before\n" + base)
    to(vm, f, text)
    begin(vm, f, edit(text, "static"), RESOLV)
    vm.net("apply", "FIX6=1")
    s = st()
    check("M12", "with the fix, DHCP to fixed: IPv6 stays", "fd77" in s and lease(vm) == NEW, s)
    vm.net("revert", "FIX6=1")
    s = st()
    check("M12", "with the fix, the revert to DHCP: IPv4 and IPv6", "fd77" in s and lease(vm).startswith("192.168.77.1"), s)
    t6 = text.rstrip("\n") + "\niface ens3 inet6 auto\n"
    to(vm, f, t6)
    begin(vm, f, edit(t6, "static"), RESOLV)
    vm.net("apply", "FIX6=1")
    s = st()
    check("M12", "with the fix and an inet6 auto stanza: IPv6 stays", "fd77" in s and lease(vm) == NEW, s)


# ---- the proof: the core and the dashboard built from the branches, on a box the published installer made
USER, PASS = "smoke", "Smoke-test-1"
SMOKE = '{"username":"smoke","password":"Smoke-test-1"}'


def web(vm, method, path, body=None, auth=True):
    """the dashboard's own way, from inside the box so that a change of address does not cut it"""
    vm.put("/root/body", json.dumps(body or {}))
    token = vm.q(f"curl -s -m 20 -X POST http://127.0.0.1/v1/users/login -H 'content-type: application/json' -d '{SMOKE}'") if auth else ""
    head = f"-H 'Authorization: {json.loads(token)['data']['token']['access_token']}'" if auth else ""
    out = vm.q(f"curl -s -m 60 -X {method} http://127.0.0.1{path} {head} -H 'content-type: application/json' " + ("-d @/root/body " if method == "POST" else "") + "-w '\\n%{http_code}'")
    text, code = out.rsplit("\n", 1)
    try:
        return int(code), json.loads(text).get("data")
    except ValueError:
        return int(code or 0), text


def cards(vm):
    d = json.loads(vm.q("casaos network list"))
    return next((i for i in d["interfaces"] or [] if i["name"] == "ens3"), None), d


def idle(vm, seconds=300):
    """until no trial is open; how the last one ended"""
    end = time.time() + seconds
    while time.time() < end:
        try:
            _, d = cards(vm)
            if d["trial"] is None:
                return d["last"] or {}
        except ValueError:
            pass
        time.sleep(2)
    return {}


def six(vm):
    return vm.q("for i in $(seq 1 40); do ip -6 -o addr show dev ens3 scope global | grep -q fd77 && break; sleep 0.5; done; ip -6 -o addr show dev ens3 scope global | awk '{print $4}'").strip()


STATIC = {"method": "static", "address": NEW, "prefix": 24, "gateway": GW, "dns": [GW, "9.9.9.9"]}


def both(vm, f):
    return vm.q(f"sha256sum {f} /etc/resolv.conf; stat -c '%a %U:%G' {f} /etc/resolv.conf")


def install(vm):
    lease(vm)
    rc, o = vm.sh("command -v curl >/dev/null || apt-get install -y -qq curl; curl -fsSL https://github.com/ReCasaOS/CasaOS-Install/releases/download/v0.5.342/install.sh -o /root/install.sh && bash /root/install.sh --no-telemetry", timeout=1500)
    assert rc == 0, o[-1500:]
    before, _ = cards(vm)
    check("P0", "v0.5.342 as published refuses the card", before["manager"] == "ifupdown" and not before["editable"], before)
    rc, o = vm.sh(f"curl -fsS http://{GW}:8001/casaos -o /root/casaos && curl -fsS http://{GW}:8001/www.tgz -o /root/www.tgz && systemctl stop casaos && install -m 755 /root/casaos /usr/bin/casaos && "
                  "rm -rf /var/lib/casaos/www && mkdir -p /var/lib/casaos/www && tar -C /var/lib/casaos/www -xzf /root/www.tgz && systemctl start casaos && systemctl restart casaos-gateway && sleep 5 && systemctl is-active casaos", timeout=200)
    assert rc == 0, o
    key = json.loads(vm.q("curl -s http://127.0.0.1/v1/users/status"))["data"]["key"]
    vm.q(f"curl -s -X POST http://127.0.0.1/v1/users/register -H 'content-type: application/json' -d '{{\"username\":\"{USER}\",\"password\":\"{PASS}\",\"key\":\"{key}\"}}'")


def proof(vm):
    f = stanza_file(vm)
    install(vm)
    it, _ = cards(vm)
    check("P0", "the card can be changed now", it["editable"] and it["method"] == "dhcp" and it["can_dhcp"], it)
    text, old, v6 = vm.cat(f), lease(vm), six(vm)
    # A: from the shell, kept by nobody
    s0 = both(vm, f)
    rc, o = vm.sh(f"casaos network apply ens3 '{json.dumps(STATIC)}'", timeout=200)
    ok = ping(NEW)
    check("PA", "a fixed address from the shell: applied", rc == 0 and ok and vm.no_client() and "9.9.9.9" in vm.cat("/etc/resolv.conf") and six(vm), f"{o[-300:]}\n{vm.state()}")
    last = idle(vm)
    back = lease(vm)
    check("PA", "nobody keeps it: DHCP is back, file identical, IPv6 too", last.get("state") == "reverted" and last.get("reason") == "timeout" and back == old and ping(back) and vm.cat(f) == text and six(vm) == v6 and both(vm, f).split()[0] == s0.split()[0], f"{last}\n{vm.state()}")
    # B: by the dashboard's routes, kept, then the core restarted
    code, d = web(vm, "POST", "/v1/sys/network/ipv4/ens3/apply", STATIC)
    ok = code == 202 and ping(NEW)
    time.sleep(3)
    kept = web(vm, "POST", "/v1/sys/network/ipv4/trial/keep", {"id": d["id"], "code": d["code"]}, auth=False)
    vm.sh("systemctl restart casaos; sleep 150", timeout=400)
    check("PB", "a fixed address by the dashboard's routes, kept: it stays past every timer", ok and kept[0] == 200 and lease(vm) == NEW and cards(vm)[0]["method"] == "static" and idle(vm).get("state") == "kept", f"{code} {kept}\n{vm.state()}")
    fixed, s1, v61 = vm.cat(f), both(vm, f), six(vm)
    # C: to DHCP, the core restarted in the middle
    code, d = web(vm, "POST", "/v1/sys/network/ipv4/ens3/apply", {"method": "dhcp"})
    time.sleep(20)
    during = vm.state()
    vm.sh("systemctl restart casaos")
    last = idle(vm)
    check("PC", "DHCP, the core restarted in the trial: the fixed address is back, both files identical, IPv6 too", code == 202 and "dhc" in during and last.get("reason") == "restart" and lease(vm) == NEW and ping(NEW) and both(vm, f) == s1 and six(vm) == v61 and vm.no_client(), f"{last}\n{during}\n---\n{vm.state()}")
    # D: the machine restarted in the middle; E: power cut while ifup runs
    for m, what in (("PD", "the machine restarted in the trial"), ("PE", "power cut two seconds after the change was asked"), ("PE", "power cut fifteen seconds after")):
        code, d = web(vm, "POST", "/v1/sys/network/ipv4/ens3/apply", {"method": "dhcp"})
        t = time.time()
        if m == "PD":
            time.sleep(15)
            vm.reboot(False)
        else:
            time.sleep(2 if "two" in what else 15)
            vm.cut()
            vm.start()
            vm.booted(False)
        last = idle(vm)
        check(m, f"DHCP, {what}: the fixed address is back, both files identical, IPv6 too", code == 202 and last.get("state") == "reverted" and lease(vm) == NEW and ping(NEW) and both(vm, f) == s1 and six(vm) == v61, f"{time.time() - t:.0f} s\n{last}\n{vm.state()}")
    # F: a DHCP server that does not answer
    dhcp(False)
    code, d = web(vm, "POST", "/v1/sys/network/ipv4/ens3/apply", {"method": "dhcp"})
    t = time.time()
    time.sleep(3)
    last = idle(vm)
    check("PF", "DHCP without an answer: back by itself before the two minutes", last.get("reason") == "apply_failed" and time.time() - t < 100 and lease(vm) == NEW and ping(NEW) and both(vm, f) == s1, f"{time.time() - t:.0f} s\n{last}\n{vm.state()}")
    dhcp(True)
    # G: DHCP kept by the dashboard's routes, then the core restarted: the client must outlive it
    code, d = web(vm, "POST", "/v1/sys/network/ipv4/ens3/apply", {"method": "dhcp"})
    time.sleep(20)
    kept = web(vm, "POST", "/v1/sys/network/ipv4/trial/keep", {"id": d["id"], "code": d["code"]}, auth=False)
    pos = dpos()
    vm.sh("systemctl restart casaos")
    time.sleep(240)
    check("PG", "DHCP kept: the file is the first one again, the lease is renewed after a restart of the core", kept[0] == 200 and vm.cat(f) == text and not vm.no_client() and lease(vm).startswith("192.168.77.1") and "DHCPACK" in dlog(pos), f"{kept}\n{vm.state()}\n{dlog(pos)[-600:]}")
    # H: a person in Chrome
    here = lease(vm)
    p = subprocess.run(["xvfb-run", "-a", "-s", "-screen 0 1400x1000x24", "node", "walk.mjs", here, NEW], capture_output=True, text=True)
    log(p.stdout[-9000:], p.stderr[-1500:])
    check("PH", "the whole walk in Chrome", p.returncode == 0, p.stdout[-300:])
    sh("mkdir -p out/walk; mv out/*.png out/result.json out/walk/ 2>/dev/null")
    note("PH", "the core's log of the network", vm.q("journalctl -u casaos --no-pager | grep -i 'panic\\|ipv4conf' | tail; ls /etc/network /etc/network/interfaces.d -A"))


def refusals(vm):
    """the binary alone: what it says of the cards it leaves"""
    lease(vm)
    rc, o = vm.sh(f"command -v curl >/dev/null || apt-get install -y -qq curl; curl -fsS http://{GW}:8001/casaos -o /usr/bin/casaos && chmod 755 /usr/bin/casaos", timeout=300)
    assert rc == 0, o

    def says(what, reason, manager="ifupdown"):
        it, _ = cards(vm)
        rc, o = vm.sh(f"casaos network apply ens3 '{json.dumps(STATIC)}'", quiet=True)
        check("PR", what, not it["editable"] and it["reason"] == reason and it["manager"] == manager and rc == 1 and "not_editable" in o, f"{it}\n{o}")
    if LEG == "refuse11":
        says("Debian 11 cloud image, a file of cloud-init", "interfaces_cloud_init")
        return
    it, _ = cards(vm)
    check("PR", "the plain card can be changed", it["editable"], it)
    vm.sh("cp -p /etc/network/interfaces /root/i; echo '    post-up true' >>/etc/network/interfaces")
    says("a command in the stanza", "interfaces_complex")
    vm.sh("cp -p /root/i /etc/network/interfaces; printf 'auto br9\\niface br9 inet manual\\n  bridge-ports ens3\\n' >>/etc/network/interfaces")
    says("a bridge declared on the card", "interfaces_complex")
    vm.sh("cp -p /root/i /etc/network/interfaces; apt-get install -y -qq systemd-resolved; systemctl enable --now systemd-resolved; sleep 3; systemctl is-active systemd-resolved", timeout=300)
    says("systemd-resolved", "dns_tool")
    vm.sh("systemctl disable --now systemd-resolved; apt-get purge -y -qq systemd-resolved; rm -f /etc/resolv.conf; echo nameserver 192.168.77.1 >/etc/resolv.conf; apt-get install -y -qq network-manager; sed -i 's/^plugins=.*/plugins=keyfile/' /etc/NetworkManager/NetworkManager.conf", timeout=600)
    vm.reboot(False)
    says("NetworkManager takes a card declared for ifupdown", "several_managers", "several")
    vm.sh("apt-get purge -y -qq network-manager", timeout=300)
    vm.reboot(False)
    it, _ = cards(vm)
    check("PR", "the plain card again", it["editable"], it)
    for pkg in ("ifupdown2", "ifupdown-ng ifupdown-ng-compat"):
        lease(vm)
        vm.sh("ping -c1 -W5 192.168.77.1; echo nameserver 192.168.77.1 >/etc/resolv.conf; apt-get install -y -qq " + pkg, timeout=400)
        vm.reboot(False)
        says(pkg.split()[0], "ifupdown_variant")


def mixed(vm):
    note("M15", "ifupdown alone", detect(vm))
    vm.sh("apt-get install -y -qq network-manager", timeout=600)
    vm.reboot(False)
    note("M15", "NetworkManager installed, as Debian sets it", vm.cat("/etc/NetworkManager/NetworkManager.conf") + detect(vm))
    vm.sh("sed -i 's/managed=false/managed=true/' /etc/NetworkManager/NetworkManager.conf")
    vm.reboot(False)
    note("M15", "managed=true", detect(vm))
    vm.sh("systemctl stop NetworkManager; ifdown ens3; ip -4 addr flush dev ens3; systemctl start NetworkManager; sleep 20", timeout=120)
    note("M15", "managed=true, the card held by NetworkManager and not in ifstate", detect(vm))
    vm.reboot(False)
    note("M15", "the same after a restart", detect(vm))
    # NetworkManager that does not read /etc/network/interfaces at all
    vm.sh("sed -i 's/^plugins=.*/plugins=keyfile/' /etc/NetworkManager/NetworkManager.conf")
    vm.reboot(False)
    note("M15", "plugins=keyfile: NetworkManager ignores interfaces", detect(vm) + vm.q("ip -4 addr show ens3; /root/net.sh clients"))
    vm.sh("systemctl stop NetworkManager; ifdown ens3; ip -4 addr flush dev ens3; systemctl start NetworkManager; sleep 20", timeout=120)
    note("M15", "plugins=keyfile, not in ifstate", detect(vm))


def variants(vm):
    for pkg in ("ifupdown2", "ifupdown-ng ifupdown-ng-compat"):
        lease(vm)
        vm.sh("sleep 5; getent hosts deb.debian.org")
        rc, o = vm.sh(f"apt-get install -y -qq {pkg}", timeout=400)
        note("M15", f"install {pkg}", f"rc={rc}\n{o[-600:]}")
        vm.reboot(False)
        note("M15", pkg, detect(vm) + vm.q("dpkg-query -W -f '${Package}: Conflicts ${Conflicts} | Provides ${Provides}\\n' " + pkg))


def deb11(vm, f):
    b, own = sums(vm, f), vm.cat(f)
    vm.reboot(False)
    check("M14", "a restart leaves cloud-init's file as it was", sums(vm, f) == b, b)
    vm.sh(f"echo '# touched by hand' >>{f}")
    vm.reboot(False)
    check("M14", "a restart keeps a change made to it", "touched by hand" in vm.cat(f), vm.cat(f))
    vm.sh("sync")
    vm.cut()
    sh("sed -i 's/^instance-id:.*/instance-id: two/' meta-data; cloud-localds -N network-config seed.img user-data meta-data")
    vm.start()
    vm.booted(False)
    note("M14", "a new instance id", ("KEPT\n" if "touched by hand" in vm.cat(f) else "REWRITTEN\n") + vm.cat(f))
    vm.put(f, own)
    vm.sh(f"ifdown ens3; {UP} ens3", timeout=200)
    m2(vm, f)
    m7(vm, f)


def main():
    dhcp(True)
    vm = VM([] if LEG in ("iso13", "proof13") else ["-drive", "file=seed.img,if=none,id=s0,format=raw", "-device", "virtio-blk-pci,drive=s0,addr=0x5"])
    vm.start()
    vm.booted(False)
    if LEG in ("deb12", "mixed", "variants", "ipv6", "proof12", "refuse13"):
        to_ifupdown(vm, "ifupdown " + ("isc-dhcp-client" if LEG in ("deb12", "proof12") else "dhcpcd-base"))
        setup(vm)
        vm.reboot(False)
    else:
        setup(vm)
    if LEG in ("mixed", "variants", "ipv6"):
        return {"mixed": mixed, "variants": variants, "ipv6": ipv6}[LEG](vm)
    if LEG.startswith("refuse"):
        return refusals(vm)
    if LEG.startswith("proof"):
        return proof(vm)
    f = m1(vm)
    if LEG == "deb11":
        return deb11(vm, f)
    text = vm.cat(f)
    m2(vm, f)
    m3_m5(vm, f)
    m4(vm)
    m6(vm, f)
    fixed = m7(vm, f)
    m9(vm, f, fixed)
    if LEG == "iso13":
        m10(vm, f, fixed)
        m8(vm, f, fixed)
        to(vm, f, text)
        m12(vm, f, text)
        m13(vm, f, text)
        m11(vm, f, text)


try:
    main()
    check("harness", "the leg went to its end", True)
except Exception:
    check("harness", "the leg went to its end", False, traceback.format_exc()[-2500:])
finally:
    sh("sudo cp /opt/dm387/dnsmasq.log out/; sudo chmod -R a+r out")
with open(os.environ.get("GITHUB_STEP_SUMMARY", os.devnull), "a") as s:
    s.write(f"## {LEG}\n\n" + "\n".join(
        f"- {'PASS' if r['ok'] else 'FAIL' if r['ok'] is False else 'note'} [{r['m']}] {r['what']}" for r in results) + "\n")
os._exit(0 if all(r["ok"] is not False for r in results) else 1)
