#!/usr/bin/env python3
"""Turn what os-upgrade-measure.sh wrote into facts and the go/no-go table of the design, or say the run is invalid.

    os-upgrade-measure-report.py <out dir> <d11-12|d12-13|u22-24|u24-26>

Prints a markdown report (and writes it to <out dir>/report.md).

Exit status: 0 for a run that was measured, whatever the numbers say (a hop that fails is a finding, not a broken harness), and
for an Ubuntu hop that Canonical has not opened (NOT_OFFERED: neutral, visible, and never a pass); 1 for an INVALID RUN (the
harness could not do what it set out to: a phase did not run, the evidence is missing or contradicts itself, the box was not what
the leg needs, the poller left holes). An invalid run proves nothing and says no GO: a step that did not run is INVALID, not a
quiet pass.

The answers of the go/no-go table (os-upgrade-design.md, section 8) are GO, NO-GO, OPEN (what was measured cannot decide it, and
the row says why) and NOT_OFFERED. Nothing is judged in the guest: it writes what it saw, and this file decides.

Every leg also asks the core what it says about the system it runs on (GET /v1/sys/os, `sysos-before.*` and `sysos-after.*`: the guest asked once on the old release
before the hop and once after the reboot) and judges two verdicts from it, PASS, FAIL, OPEN, NOT_OFFERED or INVALID: before the hop the identity of the answer is the
guest's os-release (id, version_id, codename, known, no variant) and its support state is the one the end-of-support table (OS_SUPPORT_TABLE below, the core's own,
mirrored) implies for the leg's release on the day of the call; after the reboot the same against the TARGET release. A call that did not run, a file that is missing, an
answer that is not JSON or that the route did not give (no connection, 401, 403, 404, 502, 503, 504) is INVALID, never a quiet pass, and the run is invalid with it; a hop
that did not run to its end (hop_ran) makes the after verdict OPEN, and an Ubuntu hop that was not offered NOT_OFFERED; a core that did not come back after the reboot is
OPEN there (the row about the core coming back has the finding) and not an invalid run. A FAIL is a finding, like a NO-GO: the exit status stays 0.

The legs, each one hop from a cloud image of the OLD release with Docker and ReCasaOS installed:
    d11-12  Debian 11 (the archive's security line, Docker 28.0.4) to 12      apt 2.2.4 in the sandbox against bookworm's InRelease
    d12-13  Debian 12 to 13                                                    apt 2.6.1 against trixie's
    u22-24  Ubuntu 22.04 to 24.04, do-release-upgrade -f DistUpgradeViewNonInteractive, guarded by `do-release-upgrade -c`
    u24-26  Ubuntu 24.04 to 26.04, the same
"""
import difflib
import json
import os
import re
import sys
from datetime import date, datetime, timedelta, timezone

out_dir, leg = sys.argv[1], sys.argv[2]

# what each leg is, from its own table: the report does not take that from the guest
LEGS = {
    "d11-12": dict(family="debian", old="11", new="12", old_code="bullseye", new_code="bookworm", apt="2.2.4"),
    "d12-13": dict(family="debian", old="12", new="13", old_code="bookworm", new_code="trixie", apt="2.6.1"),
    "u22-24": dict(family="ubuntu", old="22.04", new="24.04", old_code="jammy", new_code="noble"),
    "u24-26": dict(family="ubuntu", old="24.04", new="26.04", old_code="noble", new_code="resolute"),
}
if leg not in LEGS:
    print("usage: os-upgrade-measure-report.py <out dir> d11-12|d12-13|u22-24|u24-26", file=sys.stderr)
    sys.exit(2)
L = LEGS[leg]
DEBIAN = L["family"] == "debian"

# what the guest starts, with the restart policy it gives each
CONTAINERS = {"p-always": "always", "p-unless-stopped": "unless-stopped", "p-no": "no", "p-on-failure": "on-failure",
              "p-db": "unless-stopped", "p-web": "unless-stopped", "p-host": "unless-stopped"}
COMES_BACK = [n for n, p in CONTAINERS.items() if p in ("always", "unless-stopped")]
ENGINE = ["docker-ce", "docker-ce-cli", "containerd.io", "docker-ce-rootless-extras", "docker-buildx-plugin", "docker-compose-plugin", "docker-model-plugin"]
ENGINE_CORE = ["docker-ce", "docker-ce-cli", "containerd.io"]
# the names whose removal the design's guard forbids (os-upgrade-design.md, section 6, "Garde-fou de retrait"), as far as the legs install them
PROTECTED = ENGINE + ["docker.io"]
CASA_UNITS_RE = re.compile(r"^casaos[A-Za-z0-9@._-]*\.service$")
RESTART_WATCH = {"ssh.service": "ssh", "sshd.service": "ssh", "smbd.service": "samba", "nmbd.service": "samba", "docker.service": "docker",
                 "containerd.service": "containerd", "cron.service": "cron", "dbus.service": "dbus", "systemd-logind.service": "logind"}
HOLE = 60.0       # seconds without a sample of the poller, outside a reboot: the poller is dead or the box is not answering at all
REBOOT_GRACE = 120.0   # a gap that begins within this long of a request to reboot is the box going down
CURL_NONE = "000"
ALLOW_FIELDS = ("suite", "version", "label", "codename", "origin")
# apt's own table (apt-pkg/acquire-item.cc, pkgAcqMetaBase::VerifyVendor, at the tags 2.2.4 and 2.6.1): a change of the Suite or of the Version of a repository is allowed by default (a notice, and
# the update goes on; the Suite since apt 2.1.10), a change of the Label, the Origin or the Codename is an error until it is accepted
ALLOWED_BY_DEFAULT = ("suite", "version")


# ---- the core's table of the end of free security updates, mirrored --------------------------------------------------------------

# This is the ONE place of this script that says a date of support. It mirrors pkg/ossupport/ossupport.go of the core (the `AsOf` var, the `table`, and `Evaluate`): when that
# file changes this one changes with it. "ends" is the last day of the vendor's free security updates and "precision" says whether the vendor gives the day or only the month.
# Evaluate: security_ended from the day AFTER "ends"; ending_soon from 180 days before it, up to and including the day itself; supported before that; a day before AsOf is a clock
# that is wrong; more than 18 months after AsOf what is still to come (supported, ending_soon) is unknown, and what has ended stays ended. test-os-upgrade-measure.py reads this
# literal (it stays plain strings and numbers), holds it to the boundary days of the spec, and to the core's own file when that sits next to this repository.
OS_SUPPORT_ASOF = "2026-10-09"
OS_SUPPORT_SOON_DAYS = 180
OS_SUPPORT_STALE_MONTHS = 18
OS_SUPPORT_TABLE = {
    ("debian", "11"): {"ends": "2026-08-31", "precision": "day"},
    ("debian", "12"): {"ends": "2028-06-30", "precision": "day"},
    ("debian", "13"): {"ends": "2030-06-30", "precision": "day"},
    ("ubuntu", "22.04"): {"ends": "2027-05-31", "precision": "month"},
    ("ubuntu", "24.04"): {"ends": "2029-05-31", "precision": "month"},
    ("ubuntu", "26.04"): {"ends": "2031-05-29", "precision": "month"},
}


def add_months(d, n):
    """Go's AddDate(0, n, 0), which the core uses for its 18 months: the month moves, and a day that the new month does not have rolls into the one after"""
    y, m = divmod(d.year * 12 + d.month - 1 + n, 12)
    return date(y, m + 1, 1) + timedelta(days=d.day - 1)


def os_support_state(family, version, day):
    """(state, what the table says of it) that the core's table implies for a release on a day; the state is None when the table cannot say (the release is not in it, or
    the day is before AsOf): that is the harness's problem and not the core's"""
    row = OS_SUPPORT_TABLE.get((family, version))
    asof = date.fromisoformat(OS_SUPPORT_ASOF)
    if row is None:
        return None, "%s %s is not in the table mirrored from the core: a leg's release has to be" % (family, version)
    if day < asof:
        return None, "the guest's clock says %s, before the table's AsOf %s: the clock is wrong, and the core answers unknown for such a day" % (day, asof)
    end = date.fromisoformat(row["ends"])
    if day > end:
        state = "security_ended"
    elif (end - day).days <= OS_SUPPORT_SOON_DAYS:
        state = "ending_soon"
    else:
        state = "supported"
    said = "the free security updates end %s%s" % (row["ends"], " (month precision)" if row["precision"] == "month" else "")
    if state != "security_ended" and day > add_months(asof, OS_SUPPORT_STALE_MONTHS):
        return "unknown", "%s; the table is stale on %s (more than %d months after %s): the core says unknown instead of a state that may be false" % (said, day, OS_SUPPORT_STALE_MONTHS, asof)
    return state, said


lines = []
P = lines.append
problems = []
rows_out = []      # (question, answer, evidence): the go/no-go table
facts = []         # (what, value): the other measurements
undecided = []     # what could not be decided, said plainly


def read(name, default=""):
    try:
        with open(os.path.join(out_dir, name), encoding="utf-8", errors="replace") as f:
            return f.read()
    except OSError:
        return default


def has(name):
    return os.path.exists(os.path.join(out_dir, name))


def invalid(reason):
    if reason not in problems:
        problems.append(reason)


def need(name, why):
    """evidence that has to be there: a missing or empty file is an invalid run, with the step that was to write it"""
    if not read(name).strip():
        invalid("%s is missing or empty: %s" % (name, why))
        return False
    return True


def rc_of(name):
    s = read(name + ".rc").strip()
    return int(s) if s.isdigit() else None


def need_rc(name, why):
    if rc_of(name) is None:
        invalid("%s.rc is missing: %s" % (name, why))
        return None
    return rc_of(name)


def answer(question, ans, evidence):
    rows_out.append((question, ans, evidence))


def fact(what, value):
    facts.append((what, value))


def open_q(why):
    undecided.append(why)


hop_ran = False
hop_why = ""


def hop_answer(question, ans, evidence):
    """a row about what the hop did to something (Docker, a hold, the core, a token): answered only when the hop ran to its end and the box is on the target release; otherwise OPEN,
    with the reason, and what was seen all the same. A hop that did nothing leaves everything as it was, and 'nothing was removed' is not an answer about the hop."""
    if hop_ran:
        answer(question, ans, evidence)
    else:
        answer(question, "OPEN", "the hop did not run to its end (%s); what was seen all the same: %s" % (hop_why, evidence))
        open_q("%s: the hop did not run to its end (%s)" % (question.split(" (")[0], hop_why))


def kv(name):
    """'key value' lines -> {key: value}"""
    out = {}
    for ln in read(name).splitlines():
        k, _, v = ln.partition(" ")
        if k:
            out[k] = v.strip()
    return out


def first_error(text):
    for ln in text.splitlines():
        if ln.startswith(("E:", "Err:")) or "No space left" in ln:
            return ln.strip()[:200]
    return ""


# what a log says when the runner could not reach the mirror: a failure of the network, not an answer of apt about a release
NET_FAILURE = re.compile(r"Temporary failure resolving|Temporary failure in name resolution|Could not resolve|Connection timed out|Connection failed|Connection refused|Could not connect|"
                         r"Unable to connect|Network is unreachable|Bad Gateway|Service Unavailable|Gateway Time-?out")


def net_failure(text):
    for ln in text.splitlines():
        if NET_FAILURE.search(ln):
            return ln.strip()[:160]
    return ""


def fmt_s(x):
    return "n/a" if x is None else "%.0f s" % x


def fmt_bytes(b):
    if b is None:
        return "n/a"
    for unit, size in (("GB", 1e9), ("MB", 1e6), ("kB", 1e3)):
        if abs(b) >= size:
            return "%.1f %s" % (b / size, unit)
    return "%d B" % b


def to_bytes(num, unit):
    mult = {"B": 1, "kB": 1e3, "MB": 1e6, "GB": 1e9, "TB": 1e12}[unit]
    return int(float(num.replace(",", "")) * mult)


# ---- the timeline ----------------------------------------------------------------------------------------

markers = {}      # name -> [(time, rest of the line)]
rows = []         # one dict per sample of the poller
for ln in read("timeline.tsv").splitlines():
    f = ln.split("\t")
    try:
        if f[0] == "#" and len(f) >= 3:
            name, _, rest = f[2].partition(" ")
            markers.setdefault(name, []).append((float(f[1]), rest))
        elif len(f) == 11:
            rows.append(dict(t=float(f[0]), docker=f[1], ssh=f[2], smb=f[3], gw=f[4], core=f[5], am=f[6], ami=f[7], web=f[8], host=f[9],
                             names=set(f[10].split(",")) if f[10] != "-" else set()))
    except ValueError:
        pass
rows.sort(key=lambda r: r["t"])


def mt(name, nth=0):
    m = markers.get(name, [])
    return m[nth][0] if len(m) > nth else None


def span(a, b):
    ta, tb = mt(a), mt(b)
    return None if ta is None or tb is None else tb - ta


def window(a, b):
    ta, tb = mt(a), mt(b)
    if ta is None or tb is None:
        return []
    return [r for r in rows if ta <= r["t"] <= tb]


def episodes(win, is_down, need_down=2, need_up=3):
    """runs of at least need_down consecutive down samples (or a run that never ends), each ended by the first of need_up consecutive
    up samples; [(start, end or None)]"""
    eps, i, n = [], 0, len(win)
    while i < n:
        if is_down(win[i]):
            j = i
            while j < n and is_down(win[j]):
                j += 1
            if j - i >= need_down or j == n:
                k, end = j, None
                while k < n:
                    if len(win[k:k + need_up]) == need_up and all(not is_down(w) for w in win[k:k + need_up]):
                        end = win[k]["t"]
                        break
                    k += 1
                eps.append((win[i]["t"], end))
                i = next((idx for idx in range(j, n) if win[idx]["t"] >= (end if end is not None else 1e18)), n)
                continue
            i = j
        else:
            i += 1
    return eps


def total_down(eps, until):
    return sum(((e if e is not None else until) - s) for s, e in eps)


def am_up(r):
    return r["am"] == "200" or r["ami"] == "200"


def apt_parse(text):
    """what apt prints of a transaction (LC_ALL=C): the summary line, the sizes, the lists, the lines of a simulation"""
    d = {"counts": None, "need": None, "disk": None, "lists": {}, "inst": [], "remv": [], "purg": []}
    m = re.search(r"^(\d+) upgraded, (\d+) newly installed, (\d+) to remove and (\d+) not upgraded\.$", text, re.M)
    if m:
        d["counts"] = tuple(int(x) for x in m.groups())
    m = re.search(r"^Need to get ([0-9.,]+) ([kMGT]?B)(?:/([0-9.,]+) ([kMGT]?B))? of archives\.$", text, re.M)
    if m:
        d["need"] = to_bytes(m.group(3), m.group(4)) if m.group(3) else to_bytes(m.group(1), m.group(2))
    # apt (private-install.cc) prints "%sB of additional disk space will be used." and "%sB disk space will be freed.": the second has no "of"
    m = re.search(r"^After this operation, ([0-9.,]+) ([kMGT]?B) (of additional disk space will be used|disk space will be freed)\.$", text, re.M)
    if m:
        d["disk"] = to_bytes(m.group(1), m.group(2)) * (1 if m.group(3).startswith("of additional") else -1)
    cur = None
    for ln in text.splitlines():
        h = re.match(r"^The following (.*?):$", ln)
        if h:
            cur = h.group(1)
            d["lists"][cur] = []
        elif cur and ln.startswith("  "):
            d["lists"][cur] += ln.split()
        else:
            cur = None
    for ln in text.splitlines():
        m = re.match(r"^(Inst|Remv|Purg) (\S+)", ln)
        if m:
            d[{"Inst": "inst", "Remv": "remv", "Purg": "purg"}[m.group(1)]].append(m.group(2))
    return d


def listed(d, word):
    """the packages of the list whose title has the word (REMOVED, NEW, upgraded), for a real run"""
    return [n for k, v in d["lists"].items() if word in k for n in v]


# ---- units, packages, containers -------------------------------------------------------------------------------

def load_units(tag):
    out = {}
    for ln in read("units-%s.tsv" % tag).splitlines():
        f = ln.split("\t")
        if len(f) == 5:
            out[f[0]] = dict(active=f[1], sub=f[2], pid=f[3], inv=f[4])
    return out


def load_dpkg(tag):
    """{package: version} of what dpkg had installed (its second state letter is `i`)"""
    out = {}
    for ln in read("dpkg-%s.tsv" % tag).splitlines():
        f = ln.split("\t")
        if len(f) == 3 and f[1] and f[2].strip()[1:2] == "i":
            out[f[0]] = f[1]
    return out


def load_containers(tag):
    out = {}
    for ln in read("containers-%s.txt" % tag).splitlines():
        m = re.match(r"^/(\S+) policy=(\S*) state=(\S+) started=(\S+) restarts=(\d+)", ln)
        if m:
            out[m.group(1)] = dict(policy=m.group(2), state=m.group(3), started=m.group(4), restarts=int(m.group(5)))
    return out


def load_boot(tag):
    d = {"files": {}, "images": "", "uname": "", "reboot": ""}
    for ln in read("kernel-%s.txt" % tag).splitlines():
        f = ln.split(" ")
        if f[0] == "uname" and len(f) > 1:
            d["uname"] = f[1]
        elif f[0] == "boot-file" and len(f) == 3 and f[2].isdigit():
            d["files"][f[1]] = int(f[2])
        elif f[0] == "boot-total" and len(f) > 1 and f[1].isdigit():
            d["total"] = int(f[1])
        elif f[0] == "df-boot" and len(f) >= 5:
            d["df"] = f[1:5]
        elif f[0] == "images":
            d["images"] = " ".join(f[1:])
        elif f[0] == "reboot-required":
            d["reboot"] = f[1] if len(f) > 1 else ""
    return d


def osrel(name):
    return {k: v.strip('"') for k, _, v in (ln.partition("=") for ln in read(name).splitlines()) if k}


def audit_clean(tag):
    rc = need_rc("audit-%s" % tag, "dpkg --audit of the %s state was not run" % tag)
    if rc is None:
        return None
    return rc == 0 and not read("audit-%s.txt" % tag).strip()


def aptcheck_ok(tag):
    rc = need_rc("aptcheck-%s" % tag, "apt-get check of the %s state was not run" % tag)
    return None if rc is None else rc == 0


def failed_units(tag):
    need_rc("failed-%s" % tag, "systemctl --failed of the %s state was not run" % tag)
    return {ln.split()[0] for ln in read("failed-%s.txt" % tag).splitlines() if ln.split()}


# ---- is this run to be trusted ----------------------------------------------------------------------------------

aborted = read("aborted").strip()
if aborted:
    invalid("the guest stopped on its own account: %s" % aborted.replace("\n", " / "))
if read("leg").strip() != leg:
    invalid("the evidence is of leg %r, not %r" % (read("leg").strip() or "none", leg))
if not rows:
    invalid("the timeline has no samples of the poller")

skipped = has("hop-skipped")
ran_hop = mt("hop_start") is not None
base_markers = ["prepare_start", "prepare_done", "inhibit_reboot_start", "inhibit_force_start", "reboot_pre_start", "refresh_start", "refresh_update_done", "refresh_done",
                "baseline_start", "baseline_done", "probe_start", "probe_done"]
for m in base_markers:
    if mt(m) is None:
        invalid("marker %s is missing: the run did not get that far (a phase of the guest did not run)" % m)
if not skipped and not ran_hop:
    invalid("neither hop_start nor hop_skipped is in the timeline: the hop phase did not run")
if skipped and ran_hop:
    invalid("the hop was skipped and started in the same run")
if ran_hop:
    for m in ("hop_unit_end", "hop_done", "reboot_post_start", "after_start", "after_settled", "after_done"):
        if mt(m) is None:
            invalid("marker %s is missing: the run did not get that far (a phase of the guest did not run)" % m)
    if mt("reboot_post_start") is not None and mt("after_start") is not None and not [b for b in markers.get("boot_changed", []) if mt("reboot_post_start") < b[0] <= mt("after_start")]:
        invalid("the guest did not reboot after the hop (no boot_changed between reboot_post_start and after_start)")
if mt("reboot_pre_start") is not None and mt("refresh_start") is not None and not [b for b in markers.get("boot_changed", []) if mt("reboot_pre_start") < b[0] <= mt("refresh_start")]:
    invalid("the guest did not reboot before the hop (no boot_changed between reboot_pre_start and refresh_start)")
# the refresh says whether it needs a reboot (a new kernel, a reboot-required file), and the runner makes it before the baseline
refresh_reboot = read("refresh-reboot.txt").strip()
if refresh_reboot.startswith("yes") and mt("refresh_done") is not None:
    t_rr = mt("reboot_refresh_start")
    if t_rr is None:
        invalid("the refresh asked for a reboot (%s) and the guest did not make it (no reboot_refresh_start)" % refresh_reboot)
    elif mt("baseline_start") is not None and not [b for b in markers.get("boot_changed", []) if t_rr < b[0] <= mt("baseline_start")]:
        invalid("the guest did not reboot after the refresh asked for it (no boot_changed between reboot_refresh_start and baseline_start)")
if "hop_timeout" in markers:
    invalid("the guest stopped waiting for the unit of the hop (hop_timeout)")

# the box is what the leg needs
ob = osrel("os-before")
if not ob:
    invalid("os-before is missing")
elif ob.get("ID") != L["family"] or ob.get("VERSION_ID") != L["old"] or ob.get("VERSION_CODENAME") != L["old_code"]:
    invalid("the box before the hop was %s %s (%s), not %s %s (%s)" % (ob.get("ID"), ob.get("VERSION_ID"), ob.get("VERSION_CODENAME"), L["family"], L["old"], L["old_code"]))
before_containers = load_containers("before")
not_running = [n for n in CONTAINERS if before_containers.get(n, {}).get("state") != "running"]
if not before_containers or not_running:
    invalid("these witnesses were not running before the hop: %s" % (", ".join(not_running) or "none were listed"))
for n, pol in CONTAINERS.items():
    if n in before_containers and before_containers[n]["policy"] != pol:
        invalid("the witness %s has restart policy %r, not %r" % (n, before_containers[n]["policy"], pol))
# the baseline waits (180 s at the most) for the gateway, the core and AppManagement to answer 200 after the reboot that came before it, and says how long it took: a box on which
# they never answered is said so, with what was asked last, and not as three codes that were 000 at the moment the baseline happened to ask
baseline_wait = kv("baseline-wait")
wait_gave_up = baseline_wait.get("result") == "gave_up"
if has("baseline-wait") and baseline_wait.get("result") not in ("ok", "gave_up"):
    invalid("baseline-wait says %r, not ok or gave_up: the baseline's wait for the gateway, the core and AppManagement left no usable record" % baseline_wait.get("result"))
if wait_gave_up and "did not all answer 200 within" not in aborted:
    invalid("the gateway, the core and AppManagement did not all answer 200 within %s s of the baseline's start (the last answers: gateway %s, core %s, AppManagement %s): the box was not ready "
            "after its reboot, and nothing about the hop can be measured from it" % (baseline_wait.get("limit", "?"), baseline_wait.get("gateway", "?"), baseline_wait.get("core", "?"), baseline_wait.get("am", "?")))
# the after phase waits the same way after the reboot of the hop (180 s at the most) before it asks the services anything, and writes it down the same way (after-wait). Unlike the baseline's, a wait that
# gave up does not make the run invalid: a service that never answered within 180 s is the finding (NO-GO of the row about the core coming back), and what the phase collected after it is still read
after_wait = kv("after-wait")
if has("after-wait") and after_wait.get("result") not in ("ok", "gave_up"):
    invalid("after-wait says %r, not ok or gave_up: the wait after the reboot left no usable record" % after_wait.get("result"))
if after_wait.get("result") == "ok":
    for key, name in (("gateway", "the gateway"), ("core", "the core"), ("am", "AppManagement")):
        if after_wait.get(key) != "200":
            invalid("after-wait says ok while %s's last answer was %s: the record contradicts itself" % (name, after_wait.get(key) or "missing"))
for code in ("gateway-before", "core-before", "am-before", "jwt-before", "internal-before"):
    got = read(code + ".code").strip()
    if wait_gave_up:
        continue
    if code == "internal-before":
        if not got:
            invalid("%s.code is missing: the baseline did not ask" % code)
    elif got != "200":
        invalid("%s answered %s before the hop (it has to answer 200 for the hop to be measured, and the baseline had waited for it: %s)" % (
            code.replace("-before", ""), got or "nothing", ("it waited %s s and saw 200 from all three" % baseline_wait.get("waited", "?")) if baseline_wait.get("result") == "ok" else "no record of the wait"))
if read("settle-baseline").strip() in ("", "never"):
    invalid("the witnesses that start by themselves were not running at the baseline (settle-baseline: %s)" % (read("settle-baseline").strip() or "missing"))
dpkg_before = load_dpkg("before")
if not dpkg_before:
    invalid("dpkg-before.tsv is missing or empty")
elif "docker-ce" not in dpkg_before:
    invalid("docker-ce was not installed before the hop")
for c in ("osm-orphan", "osm-orphan-held"):
    if dpkg_before and c not in dpkg_before:
        invalid("the control package %s was not installed before the hop" % c)
docker_b = kv("docker-before.txt").get("server", "")
if has("docker-before.txt") and (not docker_b or docker_b == "unavailable" or docker_b.startswith(("Cannot", "error", "Error", "command"))):
    invalid("Docker did not answer before the hop (docker-before.txt says %r)" % docker_b)
if audit_clean("before") is False:
    invalid("dpkg --audit was not clean before the hop: the box was not a clean start")
if aptcheck_ok("before") is False:
    invalid("apt-get check failed before the hop: the box was not a clean start")
if DEBIAN and leg == "d11-12":
    start_v = read("start-version").strip()
    if start_v != "28.0.4":
        invalid("Docker did not start at 28.0.4 on Debian 11 (it was %r)" % start_v)
if has("df-start.txt") and not read("df-start.txt").strip():
    invalid("df-start.txt is empty")

# disk: said plainly, and a guest that ran out of it is not a measurement of the hop
no_space = [n for n in sorted(os.listdir(out_dir)) if (n.startswith(("step-", "refresh")) or n.endswith(".log")) and
            re.search(r"No space left on device|You don't have enough free space", read(n))]
if no_space:
    invalid("the guest ran out of disk space (%s): the hop was measured on a disk that was too small" % ", ".join(no_space[:4]))

# the poller: no holes but the reboots
reboot_marks = [t for n in ("reboot_pre_start", "reboot_refresh_start", "reboot_post_start", "inhibit_reboot_start", "inhibit_force_start") for t, _ in markers.get(n, [])]
holes = []
for a, b in zip(rows, rows[1:]):
    if b["t"] - a["t"] > HOLE and not any(t - 5 <= a["t"] <= t + REBOOT_GRACE for t in reboot_marks):
        holes.append((a["t"], b["t"] - a["t"]))
if holes:
    invalid("the poller left %d hole(s) of more than %.0f s that no reboot explains, the longest %.0f s" % (len(holes), HOLE, max(h for _, h in holes)))


# ---- what the guest recorded of the tools -----------------------------------------------------------------------------

BOX = kv("box-facts")
for key in ("apt", "dpkg", "systemd", "libc6", "kernel"):
    if not BOX.get(key):
        invalid("box-facts has no %s line" % key)
APT_NOW = (re.search(r"apt (\d+\.\d+\.\d+)", BOX.get("apt", "")) or [None, None])[1]

# ---- the hop's own evidence: what the unit did -------------------------------------------------------------------------

unit_log = []
for ln in read("hop-unit.log").splitlines():
    f = ln.split(" ", 2)
    try:
        unit_log.append((float(f[0]), f[1] if len(f) > 1 else "", f[2] if len(f) > 2 else ""))
    except ValueError:
        pass


def unit_time(word, nth=0):
    m = [t for t, w, _ in unit_log if w == word]
    return m[nth] if len(m) > nth else None


steps = {}   # name -> dict(start, end, rc)
for t, w, rest in unit_log:
    if w == "STEP_START":
        steps[rest.strip()] = dict(start=t, end=None, rc=None)
    elif w == "STEP_END":
        parts = rest.split()
        if parts and parts[0] in steps:
            steps[parts[0]]["end"] = t
            steps[parts[0]]["rc"] = int(parts[1]) if len(parts) > 1 and parts[1].isdigit() else None
unit_done = unit_time("DONE") is not None
# the unit's own code ends it (ABORTED ..., ENDED n) when it could not do what it was started for; the upgrader's own status is its UPGRADER_EXIT line
unit_ended = [(w, rest.strip()) for _, w, rest in unit_log if w in ("ABORTED", "ENDED")]
up_exit = next((int(rest.split()[0]) for _, w, rest in reversed(unit_log) if w == "UPGRADER_EXIT" and rest.split()[:1] and rest.split()[0].isdigit()), None)
after_os = osrel("os-after")
version_ok = after_os.get("VERSION_ID") == L["new"] and after_os.get("VERSION_CODENAME") == L["new_code"]
# the tool's own log (dist-upgrade/main.log) exists when the tool got as far as opening it: a launcher that refuses leaves none
tool_log = read("dist-upgrade-main.log").strip()
if ran_hop:
    if unit_time("START") is None:
        invalid("hop-unit.log has no START line: the unit of the hop did not start")
    if unit_ended:
        invalid("the unit of the hop ended on its own account (%s): it stopped before it could do what it was started for, and nothing of the hop was measured" % "; ".join(("%s %s" % x).strip() for x in unit_ended))
    if not DEBIAN and steps.get("upgrader", {}).get("end") is not None and not tool_log:
        first = " / ".join(ln.strip() for ln in read("step-upgrader.log").splitlines() if ln.strip())[:200] or "no output"
        waiting = len([ln for ln in read("upgradable-unit.txt").splitlines() if "[upgradable from" in ln])
        if steps["upgrader"]["rc"] not in (0, None):
            invalid("the upgrader refused to start (exit %s, and it left no main.log): %s%s" % (
                steps["upgrader"]["rc"], first, (" (%d package(s) were upgradable when the unit started: something became upgradable between the refresh and the hop, so dispatch the leg again)" % waiting) if waiting else ""))
        else:
            invalid("the upgrader exited 0 and left no main.log (/var/log/dist-upgrade/main.log): nothing says that it ran")
    for name, s in steps.items():
        if s["end"] is None:
            continue
        if not has("step-%s.log" % name) or rc_of("step-%s" % name) is None:
            invalid("step %s of the unit has no log or no status" % name)


# the hop RAN when the unit wrote DONE (it did not end itself), the Ubuntu tool went to its end (its exit is recorded, and it left its own log), and the box is on the target release
hop_ran = bool(ran_hop and unit_done and not unit_ended and (DEBIAN or (up_exit is not None and tool_log)) and version_ok)
hop_why = "; ".join(w for w in (
    ("the unit ended on its own account (%s)" % "; ".join(("%s %s" % x).strip() for x in unit_ended)) if unit_ended else "",
    "the unit wrote neither DONE nor ENDED" if not unit_done and not unit_ended else "",
    "the upgrader's exit was not recorded" if not DEBIAN and up_exit is None else "",
    "the upgrader left no main.log" if not DEBIAN and not tool_log else "",
    ("the box is %s %s after the reboot, not %s %s" % (after_os.get("VERSION_ID"), after_os.get("VERSION_CODENAME"), L["new"], L["new_code"])) if not version_ok else "") if w)


def step_text(name):
    return read("step-%s.log" % name)


def step_rc(name):
    return steps.get(name, {}).get("rc")


# ---- the Ubuntu offer ---------------------------------------------------------------------------------------------------

NO_RELEASE = re.compile(r"No new release found\.|There is no development version of an LTS available\.|Release upgrade not possible right now")
TOOL_BROKEN = re.compile(r"Failed to connect|Check your Internet connection|Traceback|parse failed")
offered = None
if not DEBIAN:
    chk = read("ubuntu-check.txt")
    chk_rc = need_rc("ubuntu-check", "do-release-upgrade -c was not run in the probe")
    vre = re.escape(L["new"])
    offered = chk_rc == 0 and re.search(r"New release '%s(\.[0-9]+)? LTS' available" % vre, chk) is not None if chk_rc is not None else None
    if offered is False and not skipped:
        invalid("do-release-upgrade -c did not offer %s and the hop was started all the same" % L["new"])
    if offered is True and skipped:
        invalid("do-release-upgrade -c offered %s and the hop was skipped all the same" % L["new"])
    if skipped and read("hop-skipped").strip() != "not_offered":
        invalid("hop-skipped says %r, not not_offered" % read("hop-skipped").strip())
    # NOT_OFFERED says that Canonical has not opened this upgrade: only the tool's own answer proves it (exit 1 and one of its phrases for "no new release": the first is what a box on
    # Prompt=normal prints, the second is what the stock Prompt=lts prints, the third is what Canonical's UpgradeBroken prints), made with Canonical's metadata read (the probe's own fetch
    # of it worked, and the tool did not complain of its network). A network failure, a tool that is not there (127), a crash, Prompt=never or another release on offer proves nothing
    # about Canonical: an invalid run, never a neutral one
    if (skipped or offered is False) and chk_rc is not None:
        say = " ".join(chk.split())[:160] or "no output"
        why = []
        if chk_rc != 1:
            why.append("exit %s, not 1" % chk_rc)
        elif TOOL_BROKEN.search(chk):
            why.append("it could not read Canonical's metadata")
        elif not NO_RELEASE.search(chk):
            why.append("it did not say that there is no new release")
        if rc_of("meta-release") != 0:
            why.append("the probe's own fetch of meta-release-lts failed (exit %s)" % rc_of("meta-release"))
        if why:
            invalid("do-release-upgrade -c did not answer that there is no new release (%s), so that Canonical has not opened %s is not proven; it said: %s" % ("; ".join(why), L["new"], say))

# ---- the hop's facts (need the after-reboot evidence) -------------------------------------------------------------------------

if ran_hop:
    for name, why in (("unit-start.txt", "the unit's first facts"), ("dpkg-hop.tsv", "the packages after the unit"),
                      ("dpkg-after.tsv", "the packages after the reboot"), ("units-before.tsv", "the services before"), ("units-hop.tsv", "the services after the unit"),
                      ("units-boot.tsv", "the services at the first look after the reboot"), ("units-after.tsv", "the services once settled"),
                      ("containers-hop.txt", "the containers after the unit"), ("containers-boot.txt", "the containers at the first look"), ("containers-after.txt", "the containers once settled"),
                      ("os-after", "the release after the reboot"), ("reboot-pre.txt", "the reboot before the hop"), ("reboot-post.txt", "the reboot after it"),
                      ("kernel-before.txt", "the kernel before"), ("kernel-after.txt", "the kernel after"), ("docker-before.txt", "Docker before"), ("docker-after.txt", "Docker after"),
                      ("deps-before.txt", "the installer's dependencies before"), ("deps-after.txt", "the installer's dependencies after"),
                      ("after-wait", "how long the after phase waited for the gateway, the core and AppManagement to answer 200 after the reboot of the hop: without it nothing says that they were given the time to come up"),
                      ("jwt-claims-jwt-before.json", "the claims of the token of the baseline"), ("hop-journal.txt", "the journal of the hop"), ("dpkg-hop.log", "dpkg's own log of the hop")):
        if name == "dpkg-hop.log" and unit_ended:
            continue    # a unit that ended itself before its first apt had nothing for dpkg to log: the reason it ended is the finding, and not the empty log that follows from it
        need(name, why)
    if unit_done:
        need("unit-end.txt", "the unit's last facts")
    for tag in ("hop", "after"):
        audit_clean(tag)
        aptcheck_ok(tag)
        failed_units(tag)
    for name in ("gateway-after", "core-after", "internal-after", "am-after", "jwt-after", "jwt-fresh"):
        if not read(name + ".code").strip():
            invalid("%s.code is missing: the after phase did not ask" % name)
    for tag in ("before", "hop", "after"):
        for part in ("logs", "file"):
            if read("db-%s-%s.exit" % (tag, part)).strip() != "0":
                invalid("the database's %s could not be read (%s, exit %s): what it proves of the writes cannot be said" % (part, tag, read("db-%s-%s.exit" % (tag, part)).strip() or "missing"))
    if DEBIAN:
        for name in ("update", "minimal_dl", "minimal", "full_dl", "full", "converge1"):
            if name not in steps:
                if unit_done:
                    invalid("step %s is not in the unit's log although the unit ended" % name)
        for name in ("sources-before.txt", "sources-after.txt"):
            need(name, "the sources before and after the unit's rewrite")
    else:
        if "upgrader" not in steps and unit_done:
            invalid("the unit ended without running the upgrader")
        for name in ("controls.txt", "sources-dir-after.txt", "release-upgrades-before.txt", "release-upgrades-after.txt"):
            need(name, "what the Ubuntu tool and the controls were set up with")
        for name in ("ubuntu-check-unit.rc",):
            if not has(name):
                invalid("%s is missing: the unit did not ask Canonical's tool again" % name)

for name, why in (("refresh-update.log", "apt-get update of the refresh"), ("refresh-upgrade.log", "the full upgrade of the refresh"), ("dpkg-refresh-before.tsv", "the packages before the refresh"),
                  ("dpkg-refresh-after.tsv", "the packages after the refresh"), ("kernel-refresh-before.txt", "the kernel before the refresh"), ("kernel-refresh-after.txt", "the kernel after the refresh"),
                  ("refresh-reboot.txt", "what the refresh decided about a reboot"),
                  ("inhibit-reboot.txt", "the first probe of the inhibitor"), ("inhibit-force.txt", "the second probe of the inhibitor"), ("box-facts", "the tools of the box"),
                  ("df-start.txt", "the disk at the start"), ("df-before.txt", "the disk before the hop"), ("units-before.tsv", "the services before"),
                  ("jwt-claims-jwt-before.json", "the claims of the token of the baseline"), ("dpkg-before.tsv", "the packages before"), ("docker-before.txt", "Docker before"),
                  ("baseline-wait", "how long the baseline waited for the gateway, the core and AppManagement to answer 200 after the last reboot")):
    need(name, why)

if DEBIAN:
    for v in ("paused", "kept"):
        for part in ("update", "upgrade", "dist-upgrade"):
            need_rc("sandbox-%s-%s" % (v, part), "the %s sandbox's %s was not run in the probe" % (v, part))
        need("sandbox-%s-sources.txt" % v, "the sources of the %s sandbox" % v)
    need_rc("without-new-pkgs", "the notes' spelling of the minimal upgrade was not tried in the probe")
    for h in ("etc-apt-before.sha", "etc-apt-after-sandbox.sha", "lists-before.sha", "lists-after-sandbox.sha"):
        need(h, "the check that the sandbox left apt as it was")
    if not has("allow-skipped"):
        for f in ALLOW_FIELDS:
            for mode in ("plain", "field", "all"):
                need_rc("allow-%s-%s" % (f, mode), "the --allow-releaseinfo-change experiment was not run")
else:
    for name in ("meta-release.rc", "upgrader-tarball.rc", "pro-status.rc", "release-upgrades-before.rc"):
        if not has(name):
            invalid("%s is missing: the Ubuntu probe did not run" % name)

# ---- the report -----------------------------------------------------------------------------------------------------------

head_name = "%s %s to %s %s" % (L["family"].title(), L["old"], L["family"].title(), L["new"])


def show_row(label, *cells):
    P("| %s | %s |" % (label, " | ".join(str(c) for c in cells)))


P("## The box")
P("")
P("| | |")
P("|---|---|")
show_row("before", ob.get("PRETTY_NAME", "?"))
if ran_hop:
    show_row("after the reboot", after_os.get("PRETTY_NAME", "?") or "?")
for key in ("apt", "dpkg", "systemd", "libc6", "kernel", "bash", "python3", "sh", "tz", "cpus", "memory_mb", "needrestart", "upgrader", "cloud-init"):
    if BOX.get(key):
        show_row(key, BOX[key])
if DEBIAN and APT_NOW and APT_NOW != L["apt"]:
    show_row("note", "the apt of this leg is meant to be %s: it is %s" % (L["apt"], APT_NOW))
show_row("Docker the box started on", read("start-version").strip() or "?")
started = read("baseline-started").split()
if started:
    show_row("witnesses started again at the baseline (their policy does not start them after a reboot)", ", ".join(started))
notes = read("prepare-notes").strip()
if notes:
    show_row("what the old release needed to be refreshed", notes.replace("\n", "; "))
P("")


# ---- what the core says about this system (GET /v1/sys/os) -----------------------------------------------------------------------------------------------------

SYSOS_NO_ANSWER = ("000", "401", "403", "404", "502", "503", "504")     # the route gave no answer: the harness could not ask, or the release has no such route, or the core is not up


def load_sysos(tag):
    """what the guest kept of one call of GET /v1/sys/os (tag before or after): kind '' for an answer that was read, 'missing' for a call that left no usable record of itself,
    'unreadable' for a 200 whose body is not a JSON object, 'noanswer' for a call that got no answer of the route, 'error' for any other status; problem says why"""
    n = "sysos-%s" % tag
    r = dict(tag=tag, kind="", problem="", code="", rc=None, day=None, osrel={}, json=None, data=None)
    if rc_of(n) is None:
        r.update(kind="missing", problem="%s.rc is missing: the call of GET /v1/sys/os (%s) did not run" % (n, tag))
        return r
    r["rc"] = rc_of(n)
    r["code"] = read(n + ".code").strip()
    r["osrel"] = osrel(n + ".os-release")
    try:
        r["day"] = datetime.fromtimestamp(float(read(n + ".time").strip()), timezone.utc).date()
    except (ValueError, OverflowError, OSError):
        pass
    gaps = [n + ext for ext, ok in ((".code", re.fullmatch(r"[0-9]{3}", r["code"])), (".os-release", r["osrel"].get("ID")), (".time", r["day"])) if not ok]
    if gaps:
        r.update(kind="missing", problem="%s is missing, empty or unreadable: the call of GET /v1/sys/os (%s) left no usable record of itself" % (", ".join(gaps), tag))
        return r
    if r["rc"] != 0 or r["code"] in SYSOS_NO_ANSWER:
        err = " ".join(read(n + ".err").split())[:120]
        r.update(kind="noanswer", problem="GET /v1/sys/os (%s) got no answer of the route: curl exit %s, HTTP %s%s" % (tag, r["rc"], r["code"], (" (%s)" % err) if err else ""))
        return r
    if r["code"] != "200":
        r.update(kind="error", problem="GET /v1/sys/os (%s) answered HTTP %s" % (tag, r["code"]))
        return r
    if not read(n + ".json").strip():
        r.update(kind="missing", problem="%s.json is missing or empty: the call of GET /v1/sys/os (%s) answered 200 and nothing was kept" % (n, tag))
        return r
    try:
        r["json"] = json.loads(read(n + ".json"))
    except ValueError:
        r["json"] = None
    if not isinstance(r["json"], dict):
        r.update(kind="unreadable", problem="%s.json is not a JSON object: the answer of GET /v1/sys/os (%s) cannot be read" % (n, tag))
        return r
    r["data"] = r["json"].get("data") if isinstance(r["json"].get("data"), dict) else None
    return r


def sysos_text(x, n=90):
    """a value of the box's own answer, for a cell of a table: printable ASCII, no bar"""
    return re.sub(r"[^\x20-\x7e]", "?", str(x)).replace("|", "/")[:n]


def sysos_get(r, *path):
    v = r["data"]
    for k in path:
        v = v.get(k) if isinstance(v, dict) else None
    return v


def judge_sysos(r, want, against, family, version):
    """(verdict, reason) for an answer that was read: its identity against `want` (what `against` says it is), its support state against the table for the release the box is on"""
    d = r["data"]
    if d is None:
        return "FAIL", "the answer has no data object: it is not the envelope of the other routes (success, message, data)"
    bad = ["%s is %r, %s says %r" % (k, d.get(k), against, want[k]) for k in ("id", "version_id", "codename") if (d.get(k) or "") != want[k]]
    if d.get("known") is not True:
        bad.append("known is %r, not true" % (d.get("known"),))
    if d.get("variant"):
        bad.append("variant is %r (a plain %s has none)" % (d.get("variant"), family.title()))
    expected, why = os_support_state(family, version, r["day"])
    if expected is None:
        return "INVALID", why
    if sysos_get(r, "support", "state") != expected:
        bad.append("support.state is %r, the table says %s for %s %s on %s (%s)" % (sysos_get(r, "support", "state"), expected, family, version, r["day"], why))
    if bad:
        return "FAIL", "; ".join(bad)
    return "PASS", "identity %s %s %s as %s says, known, no variant; support.state %s as the table says for %s %s on %s (%s)" % (
        want["id"], want["version_id"], want["codename"], against, expected, family, version, r["day"], why)


def seen_sysos(r):
    """what the answer said, in a few words, for a verdict that is not made of it"""
    return "%s %s %s, support.state %s" % (sysos_get(r, "id"), sysos_get(r, "version_id"), sysos_get(r, "codename"), sysos_get(r, "support", "state"))


SYSOS = {"before": load_sysos("before")}
if ran_hop:
    SYSOS["after"] = load_sysos("after")
Q_SYSOS_BEFORE = "GET /v1/sys/os before the hop: the system and its support are the box's"
Q_SYSOS_AFTER = "GET /v1/sys/os after the reboot: the system and its support are the target release's"
sysos_verdicts = []

sysos_b = SYSOS["before"]
if sysos_b["kind"] in ("missing", "unreadable", "noanswer"):
    sysos_verdicts.append((Q_SYSOS_BEFORE, "INVALID", sysos_b["problem"]))
    invalid(sysos_b["problem"])
elif sysos_b["kind"] == "error":
    sysos_verdicts.append((Q_SYSOS_BEFORE, "FAIL", sysos_b["problem"]))
else:
    sysos_v, sysos_why = judge_sysos(sysos_b, {"id": sysos_b["osrel"].get("ID", ""), "version_id": sysos_b["osrel"].get("VERSION_ID", ""), "codename": sysos_b["osrel"].get("VERSION_CODENAME", "")},
                                     "the guest's os-release", L["family"], L["old"])
    sysos_verdicts.append((Q_SYSOS_BEFORE, sysos_v, sysos_why))
    if sysos_v == "INVALID":
        invalid(sysos_why)

if skipped:
    sysos_verdicts.append((Q_SYSOS_AFTER, "NOT_OFFERED", "the hop was not offered, so nothing was upgraded and nothing was asked after it: neutral, and not a pass"))
elif not ran_hop:
    sysos_verdicts.append((Q_SYSOS_AFTER, "INVALID", "the hop phase did not run, so nothing was asked after it"))
else:
    sysos_a = SYSOS["after"]
    if sysos_a["kind"] in ("missing", "unreadable"):
        sysos_verdicts.append((Q_SYSOS_AFTER, "INVALID", sysos_a["problem"]))
        invalid(sysos_a["problem"])
    elif not hop_ran:
        sysos_verdicts.append((Q_SYSOS_AFTER, "OPEN", "the hop did not run to its end (%s); what the core said all the same: %s" % (hop_why, seen_sysos(sysos_a) if not sysos_a["kind"] else sysos_a["problem"])))
        open_q("what the core says after the hop: the hop did not run to its end (%s)" % hop_why)
    elif sysos_a["kind"] == "noanswer" and read("core-after.code").strip() != "200":
        sysos_verdicts.append((Q_SYSOS_AFTER, "OPEN", "the core did not answer after the reboot (version/current: HTTP %s), so the route could not be asked; %s" % (read("core-after.code").strip() or "none", sysos_a["problem"])))
        open_q("what the core says after the hop: the core did not answer after the reboot (the row about the core coming back has the finding)")
    elif sysos_a["kind"] == "noanswer":
        sysos_verdicts.append((Q_SYSOS_AFTER, "INVALID", sysos_a["problem"]))
        invalid(sysos_a["problem"])
    elif sysos_a["kind"] == "error":
        sysos_verdicts.append((Q_SYSOS_AFTER, "FAIL", sysos_a["problem"]))
    else:
        sysos_v, sysos_why = judge_sysos(sysos_a, {"id": L["family"], "version_id": L["new"], "codename": L["new_code"]}, "the target release", L["family"], L["new"])
        sysos_verdicts.append((Q_SYSOS_AFTER, sysos_v, sysos_why))
        if sysos_v == "INVALID":
            invalid(sysos_why)

P("## What the core says about this system")
P("")
P("`GET /v1/sys/os`, through the gateway with the loopback secret, asked by the guest twice: on the old release before the hop, and after the reboot of the hop (the core reads "
  "/etc/os-release at each call, so the second answer shows whether it follows the new release). Each answer is set against the guest's own os-release (before) or the target release "
  "(after), and its support state against the core's end-of-support table (pkg/ossupport, mirrored in this script, checked on %s) for the day of the call." % OS_SUPPORT_ASOF)
P("")


def sysos_cell(r, fn):
    if r is None:
        return "not asked"
    try:
        v = fn(r)
    except (AttributeError, KeyError, TypeError):
        v = None
    return sysos_text(v if v not in (None, "") else "n/a")


def sysos_extended(r):
    e = sysos_get(r, "support", "extended")
    return "%s until %s (%s)" % (e.get("name"), e.get("ends"), e.get("precision")) if isinstance(e, dict) else "none"


def sysos_next(r):
    n = sysos_get(r, "next")
    return "%s %s %s (%s)" % (n.get("id"), n.get("version_id"), n.get("codename"), n.get("state")) if isinstance(n, dict) else "none"


def sysos_table(r, family, version):
    if r is None or not r["day"]:
        return "n/a"
    state, why = os_support_state(family, version, r["day"])
    return ("%s: %s" % (state, why)) if state else why


P("| | before the hop | after the reboot |")
P("|---|---|---|")
for sysos_label, sysos_fn in (
        ("asked (UTC day of the guest's clock)", lambda r: r["day"]),
        ("HTTP status, curl's exit", lambda r: "%s, %s" % (r["code"], r["rc"])),
        ("what the guest's os-release says", lambda r: "%s %s %s (%s)" % (r["osrel"].get("ID"), r["osrel"].get("VERSION_ID"), r["osrel"].get("VERSION_CODENAME"), r["osrel"].get("PRETTY_NAME"))),
        ("id, version_id, codename", lambda r: "%s %s %s" % (sysos_get(r, "id"), sysos_get(r, "version_id"), sysos_get(r, "codename"))),
        ("pretty_name", lambda r: sysos_get(r, "pretty_name")),
        ("arch", lambda r: sysos_get(r, "arch")),
        ("known, variant", lambda r: "%s, %s" % (sysos_get(r, "known"), sysos_get(r, "variant") or "none")),
        ("support.state", lambda r: sysos_get(r, "support", "state")),
        ("support.ends (precision)", lambda r: "%s (%s)" % (sysos_get(r, "support", "ends"), sysos_get(r, "support", "precision"))),
        ("support.extended", sysos_extended),
        ("support.source", lambda r: sysos_get(r, "support", "source")),
        ("next", sysos_next)):
    show_row(sysos_label, sysos_cell(SYSOS["before"], sysos_fn), sysos_cell(SYSOS.get("after"), sysos_fn))
show_row("what the table says for the release it is judged against", sysos_text(sysos_table(SYSOS["before"], L["family"], L["old"]), 200),
         sysos_text(sysos_table(SYSOS["after"], L["family"], L["new"]), 200) if "after" in SYSOS else "not asked")
P("")
P("| verdict | result | what was compared |")
P("|---|---|---|")
for sysos_q, sysos_v, sysos_why in sysos_verdicts:
    P("| %s | **%s** | %s |" % (sysos_q, sysos_v, sysos_text(sysos_why, 700)))
P("")


def df_row(tag):
    out = []
    for ln in read("df-%s.txt" % tag).splitlines():
        f = ln.split()
        if len(f) == 6 and f[1].isdigit():
            out.append((f[5], int(f[3])))
    return out


P("## Disk")
P("")
P("A hosted runner has about 14 GB; the guest's disk is a sparse 30 GB. Free space of the guest, in MB, as `df` said at each point (the runner's own `df` is in host-df-*.txt when the workflow wrote it):")
P("")
P("| point | mount: free MB |")
P("|---|---|")
low = None
mount_low = {}      # the least free space seen on each mount
for tag in ("start", "prepared", "before", "probed", "hop", "after"):
    cells = df_row(tag)
    if cells:
        show_row(tag, ", ".join("%s: %d" % c for c in cells[:3]))
        low = min([c[1] for c in cells] + ([low] if low is not None else []))
        for mnt, avail in cells:
            mount_low[mnt] = min(avail, mount_low.get(mnt, avail))
steps_df = [ln.split() for ln in read("df-steps.txt").splitlines() if len(ln.split()) == 3]
if steps_df:
    mn = min(int(x[2]) for x in steps_df if x[2].isdigit())
    low = mn if low is None else min(low, mn)
    for x in steps_df:
        if x[2].isdigit():
            mount_low[x[1]] = min(int(x[2]), mount_low.get(x[1], int(x[2])))
    P("")
    P("Lowest free space on a mount, after any step of the hop: %d MB." % mn)
P("")
FLOOR_MB = {"/boot": 300}     # a kernel with its initramfs; 1000 MB elsewhere
short = sorted((m, v) for m, v in mount_low.items() if v < FLOOR_MB.get(m, 1000))
if short:
    P("**The guest's disk was SHORT**: %s (the floors are 300 MB on /boot and 1000 MB elsewhere)." % ", ".join("%s %d MB free" % x for x in short))
elif low is not None:
    P("The lowest free space seen in the guest is %d MB, and no mount fell below 300 MB (on /boot) or 1000 MB (elsewhere)." % low)
else:
    P("No free space figure was read.")
for hf in ("host-df-start.txt", "host-df-end.txt"):
    if has(hf):
        P("")
        P("The runner's disk, %s:" % hf)
        P("")
        for ln in read(hf).splitlines()[:6]:
            P("    " + ln)
P("")

# ---- timings -----------------------------------------------------------------------------------------------------------------

P("## Durations")
P("")
P("| phase | duration |")
P("|---|---|")
show_row("prepare (Docker, ReCasaOS and the witnesses on the old release)", fmt_s(span("prepare_start", "prepare_done")))
show_row("refresh of the old release (the dashboard's step 'update the current release': apt update, a full upgrade, Docker's source paused)", fmt_s(span("refresh_start", "refresh_done")))
show_row("  of which apt update", fmt_s(span("refresh_start", "refresh_update_done")))
show_row("  of which the full upgrade", fmt_s(span("refresh_update_done", "refresh_done")))
if mt("reboot_refresh_start") is not None:
    back = next((b[0] for b in markers.get("boot_changed", []) if b[0] > mt("reboot_refresh_start")), None)
    show_row("  the reboot the refresh asked for (the request to the next phase seeing the new boot)", fmt_s(None if back is None else back - mt("reboot_refresh_start")))
show_row("baseline: waiting for the gateway, the core and AppManagement to answer 200 after the last reboot (the longest it will wait: %s s)" % baseline_wait.get("limit", "?"),
         "%s s (%s)" % (baseline_wait.get("waited", "n/a"), baseline_wait.get("result", "not recorded").replace("_", " ")))
show_row("probes of the old release (sandbox, releaseinfo-change, or Canonical's metadata)", fmt_s(span("probe_start", "probe_done")))
if ran_hop:
    show_row("the unit (the hop, without the reboot)", fmt_s(span("hop_start", "hop_unit_end")))
    for name, s in steps.items():
        if s["end"] is not None:
            show_row("  step %s (exit %s)" % (name, s["rc"]), fmt_s(s["end"] - s["start"]))
    show_row("after the reboot: waiting for the gateway, the core and AppManagement to answer 200 (the longest it will wait: %s s)" % after_wait.get("limit", "?"),
             "%s s (%s)" % (after_wait.get("waited", "n/a"), after_wait.get("result", "not recorded").replace("_", " ")))
P("")

# ---- the refresh of the old release -------------------------------------------------------------------------------------------

P("## The refresh of the old release")
P("")
P("As the product's refresh step will do it before any hop (the release notes of the next release and the Ubuntu launcher want the box up to date): `apt-get update`, then a full upgrade of the "
  "CURRENT release with Docker's source paused, after the rehearsal reboot and just before the baseline.")
P("")
rf_before, rf_after = load_dpkg("refresh-before"), load_dpkg("refresh-after")
if rf_before and rf_after:
    rf_added = sorted(set(rf_after) - set(rf_before))
    rf_removed = sorted(set(rf_before) - set(rf_after))
    rf_up = sorted(n for n in set(rf_before) & set(rf_after) if rf_before[n] != rf_after[n])
    rf_apt = apt_parse(read("refresh-upgrade.log"))
    P("dpkg's own count, before and after the refresh: %d upgraded, %d added, %d removed (of %d installed before, %d after). apt's own summary: %s; need to get %s; after this operation %s." % (
        len(rf_up), len(rf_added), len(rf_removed), len(rf_before), len(rf_after), ("%d upgraded, %d new, %d to remove, %d not upgraded" % rf_apt["counts"]) if rf_apt["counts"] else "no summary line",
        fmt_bytes(rf_apt["need"]), fmt_bytes(rf_apt["disk"])))
    P("")
    for label, names_ in (("Upgraded", rf_up), ("Added", rf_added), ("Removed", rf_removed)):
        P("%s: %s." % (label, (", ".join(names_[:40]) + (" ... (%d more)" % (len(names_) - 40) if len(names_) > 40 else "")) or "none"))
        P("")
    fact("the refresh of the old release", "%d upgraded, %d added, %d removed, in %s; a reboot is %s" % (len(rf_up), len(rf_added), len(rf_removed), fmt_s(span("refresh_start", "refresh_done")),
                                                                                                         "needed: " + refresh_reboot[4:].strip() if refresh_reboot.startswith("yes") else "not needed"))
rk_before, rk_after = load_boot("refresh-before"), load_boot("refresh-after")
P("Kernel images before the refresh `%s`, after it `%s`; the system asks for a reboot after it: %s. The refresh's own answer about a reboot: `%s`." % (
    rk_before["images"], rk_after["images"], rk_after["reboot"] or "?", refresh_reboot or "none"))
P("")
still = [ln.split("/")[0] for ln in read("upgradable-refresh.txt").splitlines() if "[upgradable from" in ln]
P("Still upgradable after the refresh: %s." % (("%d (%s)" % (len(still), ", ".join(still[:20]))) if still else "nothing"))
fact("packages still upgradable after the refresh", ", ".join(still[:20]) or "none")
P("")

# ---- the sandbox (Debian) -----------------------------------------------------------------------------------------------------

sandbox_ok = None
if DEBIAN:
    P("## The sandbox plan (read-only, /etc/apt untouched)")
    P("")
    P("`apt-get -o Dir::Etc::sourcelist=<tmp> -o Dir::Etc::sourceparts=<tmp> -o Dir::State::lists=<tmp> -o Dir::Cache=<tmp> -o Debug::NoLocking=true update --error-on=any`, then `-s upgrade` and `-s dist-upgrade`, "
      "on %s's own apt (%s) against %s's InRelease. `paused`: Debian's sources only, as the hop leaves them. `kept`: Docker's source as it stands on the box.\n" % (L["old_code"], APT_NOW or "?", L["new_code"]))
    P("| | update | -s upgrade | -s dist-upgrade | Docker lines in the simulation | size |")
    P("|---|---|---|---|---|---|")
    sims = {}
    for v in ("paused", "kept"):
        rcs = [rc_of("sandbox-%s-%s" % (v, p)) for p in ("update", "upgrade", "dist-upgrade")]
        sim = read("sandbox-%s-dist-upgrade.txt" % v)
        sims[v] = apt_parse(sim)
        sims[v]["rcs"] = rcs
        sims[v]["upgrade"] = apt_parse(read("sandbox-%s-upgrade.txt" % v))
        dock = ["%s %s" % (m.group(1), m.group(2)) for m in re.finditer(r"^(Inst|Remv|Purg) (docker\S*|containerd\S*)", sim, re.M)]
        show_row(v, *rcs, "; ".join(dock) or "none", read("sandbox-%s-size.txt" % v).split("\t")[0].strip() + " MB" if read("sandbox-%s-size.txt" % v).strip() else "n/a")
    P("")
    same_etc = read("etc-apt-before.sha").strip() == read("etc-apt-after-sandbox.sha").strip() and bool(read("etc-apt-before.sha").strip())
    same_lists = read("lists-before.sha").strip() == read("lists-after-sandbox.sha").strip() and bool(read("lists-before.sha").strip())
    P("/etc/apt before and after the sandbox: %s. /var/lib/apt/lists: %s." % ("identical" if same_etc else "DIFFERENT", "identical" if same_lists else "DIFFERENT"))
    P("")
    pr = sims["paused"]["rcs"]
    # a mirror that could not be reached is the runner's network, not an answer of apt about the release
    for nm in ("sandbox-paused-update", "sandbox-kept-update"):
        lost = net_failure(read(nm + ".txt")) if rc_of(nm) not in (None, 0) else ""
        if lost:
            invalid("the mirror could not be reached while the sandbox updated (%s: %s): that is not an answer of apt about the release; dispatch the leg again" % (nm, lost))
    if None not in pr:
        sandbox_ok = pr == [0, 0, 0] and same_etc and same_lists
        # ... and a sandbox that never saw the target release says nothing about it: its sources have to name it (a mirror in a form the rewriter does not read leaves the old suite), and its plan
        # has to be a real one
        names_target = re.search(r"^(?!\s*#).*\b%s\b" % re.escape(L["new_code"]), read("sandbox-paused-sources.txt"), re.M) is not None
        plan0 = sims["paused"]["counts"]
        saw_target = names_target and bool(plan0) and plan0[0] + plan0[1] > 0
        why = []
        for part, text in (("update", read("sandbox-paused-update.txt")), ("-s upgrade", read("sandbox-paused-upgrade.txt")), ("-s dist-upgrade", read("sandbox-paused-dist-upgrade.txt"))):
            e = first_error(text)
            if e:
                why.append("%s: %s" % (part, e))
        if sandbox_ok and not saw_target:
            sandbox_ok = None
            answer("The sandbox plan works (else one-phase confirmation, the guards staying in the unit)", "OPEN", "the sandbox did not see %s: %s" % (
                L["new_code"], "its sources do not name it" if not names_target else "its plan has nothing to do (0 upgraded, 0 newly installed)"))
            open_q("the sandbox plan: it never saw %s, so it says nothing about the real transaction" % L["new_code"])
        else:
            answer("The sandbox plan works (else one-phase confirmation, the guards staying in the unit)", "GO" if sandbox_ok else "NO-GO",
                   ("update, -s upgrade and -s dist-upgrade exit %s, /etc/apt and the lists untouched, and the sandbox saw %s" % ("/".join(str(x) for x in pr), L["new_code"])) if sandbox_ok else
                   "exits %s; /etc/apt %s, lists %s%s" % ("/".join(str(x) for x in pr), "untouched" if same_etc else "CHANGED", "untouched" if same_lists else "CHANGED", ("; " + "; ".join(why)) if why else ""))
        # how close is it to the real transaction
        if ran_hop and "minimal" in steps and "full" in steps:
            real = {k: apt_parse(step_text(k)) for k in ("minimal", "full")}
            P("### How close the plan is to the transaction that was done")
            P("")
            P("The plan is made on the old release, before the minimal upgrade (the notes say `dist-upgrade` may even fail there); the real transaction is the minimal upgrade followed by the full one.")
            P("")
            P("| | upgraded | newly installed | to remove | need to get | disk |")
            P("|---|---|---|---|---|---|")

            def crow(label, d):
                c = d["counts"] or (None,) * 4
                show_row(label, c[0], c[1], c[2], fmt_bytes(d["need"]), fmt_bytes(d["disk"]))
            crow("sandbox -s upgrade", sims["paused"]["upgrade"])
            crow("real minimal upgrade", real["minimal"])
            crow("sandbox -s dist-upgrade", sims["paused"])
            crow("real full upgrade", real["full"])
            tot = [sum((real[k]["counts"] or (0, 0, 0, 0))[i] for k in real) for i in range(3)]
            sd = sims["paused"]["counts"] or (None, None, None, None)
            show_row("real, both together", tot[0], tot[1], tot[2], fmt_bytes(sum(real[k]["need"] or 0 for k in real)), fmt_bytes(sum(real[k]["disk"] or 0 for k in real)))
            if None not in sd and sd[0] + sd[1]:
                diff = [abs(a - b) for a, b in zip(sd[:3], tot)]
                P("")
                P("Counts of the sandbox's dist-upgrade against the two real steps together: upgraded %+d, newly installed %+d, to remove %+d." % (sd[0] - tot[0], sd[1] - tot[1], sd[2] - tot[2]))
                fact("the sandbox's counts against the real transaction (upgraded, new, removed)", "%s against %s: differences %s" % (tuple(sd[:3]), tuple(tot), tuple(diff)))
            P("")
    else:
        sandbox_ok = None
    wnp = rc_of("without-new-pkgs")
    fact("`apt-get --without-new-pkgs upgrade` (the notes' spelling, for apt) on apt %s" % (APT_NOW or "?"), "accepted" if wnp == 0 else "NOT accepted (exit %s): %s" % (wnp, first_error(read("without-new-pkgs.txt")) or "no message"))
    # the documented switches
    P("### --allow-releaseinfo-change-{suite,version,label,codename,origin} on apt %s" % (APT_NOW or "?"))
    P("")
    if has("allow-skipped"):
        P("Not run: %s." % read("allow-skipped").strip())
        open_q("--allow-releaseinfo-change-* was not measured: %s" % read("allow-skipped").strip())
    else:
        P("A stored InRelease of %s gets one field changed (and a time of 0, so that apt asks for the file again), then `apt-get update --error-on=any` runs without the option, with the option of that field, and, after another change, with `--allow-releaseinfo-change`.\n" % L["new_code"])
        P("| field | without | with the field's option | with the general option | what apt does | as apt's own table says |")
        P("|---|---|---|---|---|---|")
        odd = []
        for f in ALLOW_FIELDS:
            plain, one, allv = (rc_of("allow-%s-%s" % (f, m)) for m in ("plain", "field", "all"))
            said = re.search(r"changed its '%s' value" % f.capitalize(), read("allow-%s-plain.txt" % f)) is not None
            for m in ("plain", "field", "all"):
                lost = net_failure(read("allow-%s-%s.txt" % (f, m))) if rc_of("allow-%s-%s" % (f, m)) not in (None, 0) else ""
                if lost:
                    invalid("the mirror could not be reached during the releaseinfo experiment (allow-%s-%s: %s): that is not an answer of apt about the option; dispatch the leg again" % (f, m, lost))
            if plain == 0:
                does = "tolerated by default (%s)" % ("a notice, and the update goes on" if said else "no notice")
            elif plain is not None and said:
                does = "an error until it is accepted"
            else:
                does = "?"
            want = "tolerated by default" if f in ALLOWED_BY_DEFAULT else "an error until it is accepted"
            good = does.startswith(want) and one == 0 and allv == 0
            if not good:
                odd.append(f)
            show_row(f, "exit %s" % plain, "exit %s" % one, "exit %s" % allv, does, "yes" if good else "NO (apt's table: %s)" % want)
        P("")
        fact("--allow-releaseinfo-change-{suite,version,label,codename,origin} on apt %s" % APT_NOW,
             "as apt's own table says: suite and version are tolerated by default, label, codename and origin are errors until they are accepted, and the field's option and the general switch both accept the change" if not odd else
             "NOT as apt's own table says for: %s (see the table)" % ", ".join(odd))
    P("")

# ---- what changed in the packages ----------------------------------------------------------------------------------------------

P("## The packages")
P("")
d_before, d_hop, d_after = load_dpkg("before"), load_dpkg("hop"), load_dpkg("after")
if ran_hop and d_hop:
    added = sorted(set(d_hop) - set(d_before))
    removed = sorted(set(d_before) - set(d_hop))
    upgraded = sorted(n for n in set(d_before) & set(d_hop) if d_before[n] != d_hop[n])
    P("dpkg's own count, before and after the unit (before the reboot): %d upgraded, %d added, %d removed (of %d installed before, %d after)." % (len(upgraded), len(added), len(removed), len(d_before), len(d_hop)))
    P("")
    P("Removed: %s." % (", ".join(removed[:80]) or "none"))
    if len(removed) > 80:
        P("(%d more)" % (len(removed) - 80))
    P("")
    P("Added: %s." % ((", ".join(added[:60]) + (" ... (%d more)" % (len(added) - 60) if len(added) > 60 else "")) or "none"))
    P("")
    P("Installed by hand (the controls and Docker's engine) and what became of them:")
    P("")
    P("| package | before | after the unit | after the reboot |")
    P("|---|---|---|---|")
    for n in ["osm-orphan", "osm-orphan-held"] + ENGINE:
        if n in d_before or n in d_hop:
            show_row(n, d_before.get(n, "-"), d_hop.get(n, "REMOVED" if n in d_before else "-"), d_after.get(n, "REMOVED" if n in d_before else "-"))
    P("")
    gone_prot = [n for n in removed if n in PROTECTED]
    fact("protected names of the design's guard that the hop removed", ", ".join(gone_prot) or "none")
    for n in ("full", "minimal", "full_dl", "minimal_dl") if DEBIAN else ("upgrader",):
        if n in steps and steps[n]["end"] is not None:
            txt = step_text(n)
            ap = apt_parse(txt)
            if ap["counts"] or ap["need"]:
                P("- step `%s` (exit %s): %s; need to get %s; after this operation %s." % (n, step_rc(n), ("%d upgraded, %d new, %d to remove, %d not upgraded" % ap["counts"]) if ap["counts"] else "no summary line", fmt_bytes(ap["need"]), fmt_bytes(ap["disk"])))
    P("")
    if DEBIAN and "full" in steps:
        rem = listed(apt_parse(step_text("full")), "REMOVED")
        P("apt's list of packages it was going to REMOVE in the full upgrade: %s." % (", ".join(rem[:60]) or "none"))
        P("")

# ---- services that bounced -------------------------------------------------------------------------------------------------------

P("## Which services were restarted while dpkg ran")
P("")
u_before, u_hop = load_units("before"), load_units("hop")
restarted = {}
if ran_hop and u_before and u_hop:
    for name, u in u_before.items():
        h = u_hop.get(name)
        if h and u["inv"] and h["inv"] and u["inv"] != h["inv"] and name not in ("osm-poller.service",) and not name.startswith("osm-reboot"):
            restarted[name] = (u["active"], h["active"])
    P("A service whose InvocationID is not the same before and after the unit was started again in between (%d of %d services present at both ends)." % (len(restarted), len(set(u_before) & set(u_hop))))
    P("")
    P("| unit | state before | state after |")
    P("|---|---|---|")
    for name in sorted(restarted):
        show_row(name, *restarted[name])
    P("")
    bounced = sorted({RESTART_WATCH[n] for n in restarted if n in RESTART_WATCH})
    fact("ssh, samba and Docker/containerd restarted during the hop", "yes: %s" % ", ".join(bounced) if bounced else "none of ssh, samba, docker, containerd, cron, dbus, logind was restarted")
    for k, label in (("ssh", "ssh"), ("samba", "samba"), ("docker", "docker"), ("containerd", "containerd")):
        fact("  %s bounced during the hop" % label, "yes" if k in bounced else "no")
    jr = [ln for ln in read("hop-journal.txt").splitlines()]
    P("systemd's journal of the hop has %d lines of Stopping/Starting; the first ones:" % len(jr))
    P("")
    for ln in jr[:12]:
        P("    " + ln[:170])
    P("")
    # libc6: the window of dpkg's own log, and what was said in it
    cfg = {}
    for ln in read("dpkg-hop.log").splitlines():
        f = ln.split()
        if len(f) >= 5 and f[2] == "status" and f[4].split(":")[0] == "libc6":
            cfg.setdefault(f[3], f[0] + " " + f[1])
    ver_from, ver_to = d_before.get("libc6"), d_hop.get("libc6")
    P("### libc6 %s to %s" % (ver_from, ver_to))
    P("")
    if ver_from == ver_to:
        P("libc6 was not upgraded by the unit.")
        open_q("which services libc6 restarts: libc6 was not upgraded in this leg")
    else:
        t0s, t1s = cfg.get("half-configured"), cfg.get("installed")
        P("dpkg's log: libc6 half-configured at %s, installed at %s." % (t0s or "n/a", t1s or "n/a"))
        lib = []
        for step in ("full", "minimal", "recover_full") if DEBIAN else ("upgrader",):
            txt = step_text(step)
            m = re.search(r"Setting up libc6[^\n]*\n((?:(?!Setting up |Processing triggers|Preparing to unpack)[^\n]*\n)*)", txt)
            if m:
                lib += [ln.rstrip() for ln in m.group(0).splitlines()]
        names = sorted({re.sub(r"[:.].*", "", ln.strip().split()[0]) for ln in lib if re.match(r"^\s+[a-z0-9._@-]+: (restarting|stopping|starting|\.\.\.)", ln)})
        inline = re.findall(r"Restarting services possibly affected by the upgrade:\n((?:\s+\S.*\n)+)", "\n".join(lib) + "\n")
        for blk in inline:
            names += [ln.split(":")[0].strip() for ln in blk.splitlines() if ":" in ln]
        names = sorted(set(names))
        said_nothing = re.search(r"^Nothing to restart\.", "\n".join(lib), re.M) is not None
        P("Services named by libc6's postinst in %s: %s." % ("apt's output" if DEBIAN else "the output of the Ubuntu tool (step-upgrader.log)", ", ".join(names) or (
            "none (its postinst said 'Nothing to restart.')" if said_nothing else "none (the output has no such line)")))
        P("")
        for ln in lib[:14]:
            P("    " + ln[:150])
        P("")
        fact("services libc6 %s -> %s restarted (its postinst, non-interactive)" % (ver_from, ver_to), ", ".join(names) or ("none: its postinst said 'Nothing to restart.'" if said_nothing else "none named"))
        if not t0s or not t1s:
            open_q("when libc6 was configured: dpkg's log of the hop has no half-configured/installed pair for it")

# ---- the witnesses ------------------------------------------------------------------------------------------------------------------

P("## The witnesses")
P("")


def db_report(tag):
    logs, filed = read("db-%s-logs.txt" % tag), set(read("db-%s-file.txt" % tag).split())
    acked = re.findall(r"^(\S+) ack (\S+)$", logs, re.M)
    return acked, filed


def ts(s):
    m = re.match(r"^(\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d)(?:\.(\d+))?Z$", s)
    if not m:
        return None
    try:
        return datetime.fromisoformat(m.group(1) + "+00:00").timestamp() + (float("0." + m.group(2)) if m.group(2) else 0.0)
    except ValueError:
        return None


db_lost = db_gap = None
if ran_hop:
    acked, filed = db_report("after")
    if not acked or not filed:
        invalid("the database's log or file is empty after the reboot (%d acknowledged, %d in the file)" % (len(acked), len(filed)))
    else:
        stamps = [ts(a) for a, _ in acked]
        if None in stamps:
            invalid("a timestamp of the database's log could not be read")
        else:
            lost = [i for _, i in acked if i not in filed]
            gaps = sorted(((b - a, a) for a, b in zip(stamps, stamps[1:])), reverse=True)
            db_lost = lost
            db_gap = gaps[0] if gaps else (0.0, 0.0)
            P("The database acknowledged %d writes; %d are in its file; **%d missing** (this finds a lost or rolled-back volume, not a power cut)." % (len(acked), len(filed), len(lost)))
            P("")
            P("Longest silence between two acknowledged writes: %.1f s (at %s)." % (db_gap[0], datetime.utcfromtimestamp(db_gap[1]).strftime("%H:%M:%S")))
            hop_w = (mt("hop_start"), mt("hop_unit_end"))
            reb_w = (mt("reboot_post_start"), mt("after_settled"))
            for label, (a, b) in (("during the hop", hop_w), ("from the reboot to the containers being back", reb_w)):
                if a is not None and b is not None:
                    inside = [(y - x) for x, y in zip(stamps, stamps[1:]) if a - 5 <= x <= b]
                    P("Longest silence %s: %s." % (label, ("%.1f s" % max(inside)) if inside else "no write was acknowledged then"))
                    fact("database: longest silence %s" % label, ("%.1f s" % max(inside)) if inside else "no write was acknowledged")
    P("")

if ran_hop:
    P("### The published ports, Docker and the gateway, in the samples of the poller (about one a second)")
    P("")
    P("| window | docker | published port 18081 | host-network port 18082 | ssh | samba | gateway | core | AppManagement |")
    P("|---|---|---|---|---|---|---|---|---|")
    hop_win = window("hop_start", "hop_unit_end")
    for label, win in (("the hop", hop_win),):
        cols = (lambda r: r["docker"] == "-", lambda r: r["web"] != "200", lambda r: r["host"] != "200", lambda r: r["ssh"] != "up", lambda r: r["smb"] != "up",
                lambda r: r["gw"] != "200", lambda r: r["core"] != "200", lambda r: not am_up(r))
        cells = []
        end_t = mt("hop_unit_end") or 0
        for fn in cols:
            eps = episodes(win, fn)
            cells.append("%d episode(s), %s" % (len(eps), fmt_s(total_down(eps, end_t))) if eps else "never down for two samples")
        show_row(label, *cells)
    P("")
    # the reboot: how long each answer was away, counted from the request
    t_req = mt("reboot_post_start")
    after_rows = [r for r in rows if t_req is not None and r["t"] > t_req]
    # the first sample after the box came back is the first one after the poller's gap
    boot_row = None
    for a, b in zip(rows, rows[1:]):
        if t_req is not None and a["t"] >= t_req - 1 and b["t"] - a["t"] > 5:
            boot_row = b
            break
    reboot_times = {}
    if boot_row is not None:
        last_before = max((r for r in rows if r["t"] < boot_row["t"]), key=lambda r: r["t"])
        reboot_times["the box was away (last sample before, first after)"] = boot_row["t"] - last_before["t"]
        later = [r for r in rows if r["t"] >= boot_row["t"]]
        for label, fn in (("ssh answers", lambda r: r["ssh"] == "up"), ("samba accepts", lambda r: r["smb"] == "up"), ("Docker answers", lambda r: r["docker"] != "-"),
                          ("the gateway answers 200", lambda r: r["gw"] == "200"), ("the core answers 200", lambda r: r["core"] == "200"),
                          ("AppManagement answers 200", am_up), ("the published port answers 200", lambda r: r["web"] == "200"),
                          ("every container that starts by itself is running", lambda r: all(n in r["names"] for n in COMES_BACK))):
            hit = next((r for r in later if fn(r)), None)
            reboot_times[label] = None if hit is None else hit["t"] - boot_row["t"]
        P("### After the reboot, seconds from the first sample of the box (%s)" % datetime.utcfromtimestamp(boot_row["t"]).strftime("%H:%M:%S"))
        P("")
        P("| | seconds |")
        P("|---|---|")
        for k, v in reboot_times.items():
            show_row(k, "never" if v is None else "%.0f s" % v)
        P("")
        P("From the request to reboot to the first sample of the poller: %s." % fmt_s(boot_row["t"] - t_req))
        fact("reboot after the hop, request to the box answering", fmt_s(boot_row["t"] - t_req))
    else:
        invalid("no gap of the poller after reboot_post_start: the box did not go down, or the poller did not come back")
    P("")
    P("### Containers, by restart policy")
    P("")
    P("| container | policy | before | after the unit | first look after the reboot | once settled | restarts |")
    P("|---|---|---|---|---|---|---|")
    cb, ch, cbt, ca = before_containers, load_containers("hop"), load_containers("boot"), load_containers("after")
    for n in CONTAINERS:
        show_row(n, CONTAINERS[n], cb.get(n, {}).get("state", "?"), ch.get(n, {}).get("state", "?"), cbt.get(n, {}).get("state", "?"), ca.get(n, {}).get("state", "?"), ca.get(n, {}).get("restarts", "?"))
    P("")
    not_back = [n for n in COMES_BACK if ca.get(n, {}).get("state") != "running"]
    stayed = [n for n in CONTAINERS if CONTAINERS[n] in ("no", "on-failure") and ca.get(n, {}).get("state") != "running"]
    P("The containers whose policy starts them again by themselves: %s." % ("ALL running again" if not not_back else "NOT running again: " + ", ".join(not_back)))
    P("The others (`no`, `on-failure`) that were not running again: %s (the same list the Docker update calls not_returned)." % (", ".join(stayed) or "none"))
    P("")
    settle_s = read("settle-after").strip()
    fact("containers that start by themselves, back after", settle_s + " s" if settle_s.isdigit() else settle_s or "n/a")

# ---- health, kernel, /boot -------------------------------------------------------------------------------------------------------------

if ran_hop:
    P("## Health and the kernel")
    P("")
    P("| | before | after the unit | after the reboot |")
    P("|---|---|---|---|")
    for label, fn in (("dpkg --audit is empty", lambda t: audit_clean(t)), ("apt-get check passes", lambda t: aptcheck_ok(t))):
        show_row(label, *("?" if fn(t) is None else ("yes" if fn(t) else "NO") for t in ("before", "hop", "after")))
    fb, fh, fa = failed_units("before"), failed_units("hop"), failed_units("after")
    show_row("systemctl --failed", len(fb), len(fh), len(fa))
    P("")
    new_failed = sorted(fa - fb)
    P("Failed units that were not failed before: %s." % (", ".join(new_failed) or "none"))
    P("")
    kb, kh, ka = load_boot("before"), load_boot("hop"), load_boot("after")
    P("| | before | after the unit | after the reboot |")
    P("|---|---|---|---|")
    show_row("running kernel", kb["uname"] or "?", kh["uname"] or "?", ka["uname"] or "?")
    show_row("/boot, bytes in files", kb.get("total", "?"), kh.get("total", "?"), ka.get("total", "?"))
    show_row("/boot: size, used, free (MB)", *(" ".join(k.get("df", ["?"])[:3]) for k in (kb, kh, ka)))
    show_row("a reboot is asked for", kb["reboot"] or "?", kh["reboot"] or "?", ka["reboot"] or "?")
    P("")
    P("Kernel images: before `%s`; after `%s`." % (kb["images"], ka["images"]))
    P("")
    seq = read("sysstate-wait.txt").strip()
    P("`systemctl is-system-running --wait` after the reboot said: %s (exit %s). systemd-analyze: %s" % (seq or "?", read("sysstate-wait.rc").strip() or "?", " ".join(read("analyze.txt").split())[:200] or "n/a"))
    P("")
    miss_after = [ln.split()[0] for ln in read("deps-after.txt").splitlines() if ln.split() and ln.split()[1:] and ln.split()[1] not in ("ii", "hi")]
    miss_before = [ln.split()[0] for ln in read("deps-before.txt").splitlines() if ln.split() and ln.split()[1:] and ln.split()[1] not in ("ii", "hi")]
    gone_deps = sorted(set(miss_after) - set(miss_before))
    P("The installer's dependencies (and wsdd or wsdd2, its optional ones) that were installed and are not any more: %s." % (", ".join(gone_deps) or "none"))
    fact("the installer's dependencies that the hop removed", ", ".join(gone_deps) or "none")
    P("")

# ---- the inhibitor ------------------------------------------------------------------------------------------------------------------------


def inhibit(variant):
    """what the attempt did: the guest writes the attempt before it makes it, `rc` when the command returned, `survived yes` after 40 s of the box still being there;
    a box that went down under it has neither, and a reboot that came after the start is the evidence that it went down"""
    kvs = kv("inhibit-%s.txt" % variant)
    start = mt("inhibit_%s_start" % variant)
    survived = kvs.get("survived") == "yes"
    # the next phase says the box is on another boot before it writes its own start: the attempt owns the boot changes between its start and that one
    nxt = mt("inhibit_force_start") if variant == "reboot" else mt("reboot_pre_start")
    changed = [b for b in markers.get("boot_changed", []) if start is not None and nxt is not None and start < b[0] <= nxt]
    rc = kvs.get("rc")
    out_txt = " ".join(read("inhibit-%s.out" % variant).split())
    if not kvs or start is None or "boot_id" not in kvs:
        invalid("inhibit-%s.txt does not record the attempt" % variant)
        return None, out_txt
    if not survived and not changed:
        invalid("the %s attempt of the inhibitor ended without the box going down and without the line that says it stayed up (the phase was cut short)" % variant)
        return None, out_txt
    if changed:
        return "NOT REFUSED (the box went down and came back with another boot)", out_txt
    if rc is not None and rc.isdigit() and int(rc) != 0:
        # logind's refusal says "Operation inhibited by ...": a timeout (124), a command that is not there (127) or a bus that does not answer is not a refusal
        if re.search(r"Operation inhibited|inhibited by", out_txt):
            return "REFUSED", out_txt
        return "UNCLEAR (exit %s, and no refusal of logind in it: %s)" % (rc, out_txt[:100] or "no output"), out_txt
    return "UNCLEAR (exit 0, and the box did not go down within 40 s)", out_txt


inh = {v: inhibit(v) for v in ("reboot", "force")}
for v, (res, txt) in inh.items():
    fact("root's `systemctl reboot%s` under systemd-inhibit --what=shutdown --mode=block" % (" --force" if v == "force" else ""), "%s%s" % (res, (": " + txt[:200]) if txt and res == "REFUSED" else ""))
if all(res for res, _ in inh.values()):
    r1, r2 = inh["reboot"][0], inh["force"][0]
    # GO only when neither root's reboot nor its --force goes round the lock: a lock that --force passes keeps out an accident, not root, and that is a question left open
    answer("The product can rely on the block inhibitor to keep root's reboot out (the design does not count it as a guard)", "NO-GO" if r1.startswith("NOT") else "GO" if r1 == "REFUSED" and r2 == "REFUSED" else "OPEN",
           "reboot: %s; --force: %s" % (r1, r2))
    if r1 == "REFUSED" and not r2.startswith("REFUSED"):
        open_q("--force goes round the lock, as documented: only a refusal of the plain reboot is a guard against an accident")
    if "UNCLEAR" in r1 + r2:
        open_q("the inhibitor: an attempt that is not logind's refusal and did not take the box down (exit 0, a timeout, a missing command, a bus error) cannot be classified")

# ---- the unit's survival --------------------------------------------------------------------------------------------------------------------

if ran_hop:
    us, ue = kv("unit-start.txt"), kv("unit-end.txt")
    up = {n: (d_before.get(n), d_hop.get(n)) for n in ("systemd", "dbus", "libc6") if d_before.get(n) != d_hop.get(n)}
    same_pid = bool(us.get("pid")) and us.get("pid") == ue.get("pid")
    if unit_ended:
        pass    # an invalid run (above): the unit stopped on its own account before it did anything, and nothing can be said of its survival
    elif not unit_done:
        where = ", ".join(n for n, st in steps.items() if st["end"] is None) or "between two steps"
        answer("The transient unit survives the upgrade of systemd, dbus and libc6", "NO-GO", "the unit was cut: it wrote neither DONE nor ENDED, and it was in %s when it stopped" % where)
    elif not up:
        answer("The transient unit survives the upgrade of systemd, dbus and libc6", "OPEN", "none of systemd, dbus, libc6 was upgraded in this leg")
        open_q("the unit's survival: systemd, dbus and libc6 were not upgraded by this hop")
    else:
        answer("The transient unit survives the upgrade of systemd, dbus and libc6", "GO" if same_pid else "NO-GO",
               "%s the same process (pid %s) from START to DONE; upgraded meanwhile: %s; the manager was %s, is %s" % ("it was" if same_pid else "it was NOT", us.get("pid"), ", ".join("%s %s -> %s" % (n, a, b) for n, (a, b) in up.items()), us.get("manager") or "?", ue.get("manager") or "?"))

# ---- Docker, the sandbox's 'kept' and 'frozen' ------------------------------------------------------------------------------------------------

if DEBIAN and sandbox_ok is not None:
    paused = sims["paused"]
    kept = sims["kept"]
    pr_rem = [n for n in paused["remv"] + paused["purg"] + paused["upgrade"]["remv"] + paused["upgrade"]["purg"] if n.split(":")[0] in PROTECTED]
    kp_rem = [n for n in kept["remv"] + kept["purg"] + kept["upgrade"]["remv"] + kept["upgrade"]["purg"] if n.split(":")[0] in PROTECTED]
    kp_inst = [n for n in kept["inst"] + kept["upgrade"]["inst"] if n.split(":")[0] in PROTECTED]
    pa_inst = [n for n in paused["inst"] + paused["upgrade"]["inst"] if n.split(":")[0] in PROTECTED]
    fact("the paused-source simulation removes an engine package", ", ".join(sorted(set(pr_rem))) or "no Remv or Purg of docker-ce, docker-ce-cli, containerd.io or a docker plugin")
    fact("the kept-source simulation removes an engine package", ", ".join(sorted(set(kp_rem))) or "no Remv or Purg of an engine package")
    fact("the frozen Docker repository (%s's) with the source kept: the plan includes Docker" % L["old_code"], ("yes: " + ", ".join(sorted(set(kp_inst)))) if kp_inst else "no (nothing of Docker's is upgraded or installed)")
    fact("the same with the source paused", ("yes: " + ", ".join(sorted(set(pa_inst)))) if pa_inst else "no")

if ran_hop:
    dock_kept = all(d_hop.get(n) == d_before.get(n) and n in d_hop for n in ENGINE_CORE if n in d_before)
    dock_kept_after = all(d_after.get(n) == d_before.get(n) and n in d_after for n in ENGINE_CORE if n in d_before)
    dsv = {k: kv("docker-%s.txt" % k).get("server") for k in ("before", "after")}
    answers_after = dsv["after"] and dsv["after"] != "unavailable" and not dsv["after"].startswith(("Cannot", "error", "Error", "command"))
    if DEBIAN and sandbox_ok is not None:
        no_remv = not pr_rem
        okay = no_remv and dock_kept_after and dsv["before"] == dsv["after"]
        hop_answer("The docker-ce built for %s survives the hop (its source paused)" % L["old_code"], "GO" if okay else "NO-GO",
               "the paused simulation removes %s; after the reboot docker-ce/-cli/containerd.io are %s; the engine answers %s (before %s)" % (
                   ("an engine package: " + ", ".join(sorted(set(pr_rem)))) if pr_rem else "no engine package", "the same installed versions" if dock_kept_after else "NOT all the same installed versions", dsv["after"] or "nothing", dsv["before"]))
    elif DEBIAN:
        answer("The docker-ce built for %s survives the hop (its source paused)" % L["old_code"], "OPEN", "the sandbox plan could not be read, or did not see %s" % L["new_code"])
    # the box after the reboot answers for itself
    fact("Docker after the reboot", "answers %s (before %s); packages: %s" % (dsv["after"], dsv["before"], kv("docker-after.txt").get("packages", "")[:200]))

# ---- core, gateway, AppManagement, a token -------------------------------------------------------------------------------------------------------

if ran_hop:
    ub, uh, ub2, ua = load_units("before"), load_units("hop"), load_units("boot"), load_units("after")
    casa = sorted(n for n in ub if CASA_UNITS_RE.match(n) and ub[n]["active"] == "active")
    P("## ReCasaOS after the reboot")
    P("")
    P("The after phase starts nothing: it reads the units first (`units-boot`), waits for the gateway, the core and AppManagement to answer 200 (the baseline's own wait, at most %s s: AppManagement "
      "needs 11 to 13 s on Debian and 4 to 7 s on Ubuntu after a boot), and only then asks them. (The harness's own test checks that the phase has no start, restart or enable of a unit.)" % after_wait.get("limit", "180"))
    P("")
    P("| unit | before | first look | settled | restarted by systemd after the first look |")
    P("|---|---|---|---|---|")
    down_after, moved = [], []
    for n in casa:
        a, b = ub2.get(n, {}), ua.get(n, {})
        again = bool(a.get("inv")) and bool(b.get("inv")) and a["inv"] != b["inv"]
        if b.get("active") != "active":
            down_after.append(n)
        if again:
            moved.append(n)
        show_row(n, ub[n]["active"], a.get("active", "?"), b.get("active", "?"), "yes" if again else "no")
    P("")
    codes = {k: read("%s-after.code" % k).strip() for k in ("gateway", "core", "internal", "am", "jwt")}
    P("The wait after the reboot: %s s of the %s s it allows, result %s (the last answers: gateway %s, core %s, AppManagement %s). Asked again once the wait ended: gateway %s, core %s, core with the loopback secret %s, "
      "AppManagement with the token of the baseline's login %s." % (after_wait.get("waited", "n/a"), after_wait.get("limit", "?"), after_wait.get("result", "not recorded").replace("_", " "),
                                                                     after_wait.get("gateway", "?"), after_wait.get("core", "?"), after_wait.get("am", "?"), codes["gateway"], codes["core"], codes["internal"], codes["am"]))
    P("")
    answered = {k: reboot_times.get(lbl) for k, lbl in (("gateway", "the gateway answers 200"), ("core", "the core answers 200"), ("am", "AppManagement answers 200"))} if boot_row is not None else {}
    # the wait is the record of whether they answered, and the poller's samples say when each did: a wait that says they all answered while the poller never saw one of them answer cannot both be true
    services = (("gateway", "the gateway"), ("core", "the core"), ("am", "AppManagement"))
    if after_wait.get("result") == "ok" and boot_row is not None:
        for key, name in services:
            if answered.get(key) is None:
                invalid("after-wait says %s answered 200 and the poller never saw it answer after the reboot: the evidence contradicts itself" % name)
    never = [name for key, name in services if after_wait.get(key) != "200"] or ["one of the three"]
    took = "seconds after the first sample of the box: gateway %s, core %s, AppManagement %s" % (fmt_s(answered.get("gateway")), fmt_s(answered.get("core")), fmt_s(answered.get("am")))
    # What decides: all three answered 200 within the wait (it ends as soon as they do: a service that is slow to come up is not a service that does not), and no casaos unit that is not active, nor that systemd
    # had to restart after the first look (the harness starts nothing in this phase: a unit with another InvocationID crashed and was brought back by its Restart=, which is not coming up by itself)
    unaided = bool(casa) and after_wait.get("result") == "ok" and not down_after and not moved
    if not casa:
        answer("The core, the gateway and AppManagement come back by themselves", "OPEN", "no active casaos service in units-before")
        open_q("the core coming back: units-before lists no casaos service")
    else:
        said = [("the gateway, the core and AppManagement all answered 200 within the wait (it took %s s of the %s s it allows)" % (after_wait.get("waited", "?"), after_wait.get("limit", "?")))
                if after_wait.get("result") == "ok" else
                ("%s never answered 200 within %s s of the wait (the last answers: gateway %s, core %s, AppManagement %s)" % (
                    never[0] if len(never) == 1 else ", ".join(never[:-1]) + " and " + never[-1], after_wait.get("limit", "?"), after_wait.get("gateway", "?"), after_wait.get("core", "?"), after_wait.get("am", "?")))]
        if down_after:
            said.append("not active after the reboot: %s" % ", ".join(down_after))
        if moved:
            said.append("restarted by systemd after the first look, so it did not come up by itself (its Restart= brought %s back): %s" % ("it" if len(moved) == 1 else "them", ", ".join(moved)))
        elif not down_after:
            said.append("all %d casaos units active, none restarted by systemd after the first look" % len(casa))
        said += [took, "asked again once the wait ended: gateway %s, core %s, AppManagement %s" % (codes["gateway"], codes["core"], codes["am"])]
        hop_answer("The core, the gateway and AppManagement come back by themselves", "GO" if unaided else "NO-GO", "; ".join(said))
    # a token issued before the hop
    claims = {}
    try:
        claims = json.loads(read("jwt-claims-jwt-before.json") or "{}")
    except ValueError:
        invalid("jwt-claims-jwt-before.json is not JSON")
    exp = (claims.get("claims") or {}).get("exp")
    t_check = mt("after_settled") or mt("after_start")
    if codes["jwt"] == "200":
        tok = "accepted"
    elif codes["jwt"] in ("401", "403") and isinstance(exp, (int, float)) and t_check is not None and exp < t_check:
        tok = "expired"
    elif codes["jwt"] in ("401", "403"):
        tok = "rejected"
    else:
        tok = "unknown (%s)" % (codes["jwt"] or "no answer")
    fresh = read("jwt-fresh.code").strip()
    hop_answer("A token issued before the hop is still accepted afterwards (the browser session survives the reboot)", {"accepted": "GO", "rejected": "NO-GO"}.get(tok, "OPEN"),
           "the token of the baseline: %s%s; a new login afterwards: %s" % (tok, (" (it expired at %s)" % datetime.utcfromtimestamp(exp).strftime("%H:%M:%S")) if tok == "expired" and exp else "", "accepted" if fresh == "200" else "NOT accepted (%s)" % fresh))
    if tok.startswith(("expired", "unknown")):
        open_q("the browser session surviving the reboot: the token of the baseline %s" % tok)

# ---- the hop's own result ---------------------------------------------------------------------------------------------------------------------------

if ran_hop:
    conv = None
    ladder = "recover_full" in steps and steps["recover_full"]["rc"] == 0
    if DEBIAN:
        conv_steps = sorted(n for n in steps if n.startswith("converge"))
        conv = bool(conv_steps) and bool(re.search(r"^0 upgraded, 0 newly installed, 0 to remove and 0 not upgraded\.$", step_text(conv_steps[-1]), re.M))
    bad_steps = [n for n, s in steps.items() if s["rc"] not in (0, None) and not n.startswith(("recover", "converge", "catchup"))]
    if ladder:
        bad_steps = [n for n in bad_steps if n != "full"]
    clean = audit_clean("after") is True and aptcheck_ok("after") is True
    ev = ["os-release says %s %s (%s)" % (after_os.get("ID"), after_os.get("VERSION_ID"), after_os.get("VERSION_CODENAME")), "dpkg --audit and apt-get check %s" % ("clean" if clean else "NOT clean")]
    if DEBIAN:
        ev.append("the simulation converged to 0/0/0/0: %s" % ("yes" if conv else "NO"))
    if bad_steps:
        ev.append("steps that did not exit 0: %s" % ", ".join("%s (%s)" % (n, steps[n]["rc"]) for n in bad_steps))
    if ladder:
        ev.append("the full upgrade failed once and the notes' failure ladder (dpkg --configure -a, apt-get -f install, dist-upgrade) completed it")
    if not unit_done:
        ev.append("the unit did not reach DONE")
    ok = version_ok and clean and (conv if DEBIAN else True) and unit_done and not bad_steps
    answer("The hop did what it set out to (%s)" % head_name, "GO" if ok else "NO-GO", "; ".join(ev))
    if DEBIAN:
        P("")
        P("### The sources, before and after the unit's rewrite")
        P("")
        diff = list(difflib.unified_diff(read("sources-before.txt").splitlines(), read("sources-after.txt").splitlines(), "before", "after", lineterm="", n=0))
        for ln in diff[:40]:
            P("    " + ln[:160])
        P("")
        paused_list = read("sources-paused.txt").split()
        P("Sources paused (renamed .casaos-paused) for the hop: %s." % (", ".join(paused_list) or "none"))
        P("")

# ---- the Ubuntu tool ------------------------------------------------------------------------------------------------------------------------------

if not DEBIAN:
    P("## Canonical's side")
    P("")
    chk = read("ubuntu-check.txt").strip()
    P("`LC_ALL=C do-release-upgrade -c`, exit %s: `%s`" % (read("ubuntu-check.rc").strip(), " ".join(chk.split())[:240]))
    P("")
    meta = read("meta-release.txt")
    stanzas = [dict(re.findall(r"^([A-Za-z-]+): (.*)$", b, re.M)) for b in meta.split("\n\n")]
    on_offer = [(z["Dist"], z.get("Version", "?"), z.get("Supported", "?")) for z in stanzas if z.get("Dist") in (L["old_code"], L["new_code"])]
    if on_offer:
        P("meta-release-lts (what Canonical says is on offer): " + "; ".join("%s %s%s" % (n, v, "" if s == "1" else " (Supported: %s)" % s) for n, v, s in on_offer))
    fact("meta-release-lts for %s and %s" % (L["old_code"], L["new_code"]), "; ".join("%s %s Supported=%s" % x for x in on_offer) or "not read, or not listed (exit %s)" % read("meta-release.rc").strip())
    if (skipped or offered is False) and any(z.get("Dist") == L["new_code"] and z.get("Supported") == "1" for z in stanzas):
        open_q("meta-release-lts lists %s as Supported=1 while `do-release-upgrade -c` offers nothing to this box: which of the two is right is not decided" % L["new_code"])
    tb = read("upgrader-tarball.txt")
    lm = re.search(r"^[Ll]ast-[Mm]odified: (.*)$", tb, re.M)
    fact("the dist-upgrader tarball of %s: Last-Modified" % L["new_code"], lm.group(1).strip() if lm else "not read (%s)" % (rc_of("upgrader-tarball"),))
    fact("ubuntu-release-upgrader-core on the box", BOX.get("upgrader", "?"))
    pro = read("pro-status.txt")
    fact("Ubuntu Pro / ESM", "attached" if re.search(r'"attached":\s*true', pro) else "not attached (a cloud image, no token): the behaviour with Pro attached was NOT measured" if re.search(r'"attached":\s*false', pro) else "not readable (%s)" % (" ".join(pro.split())[:100] or "no output"))
    open_q("Ubuntu Pro/ESM attached: not measured (no token in a CI guest)")
    fact("do-release-upgrade -c asked again inside the unit, before the upgrade", "exit %s: %s" % (read("ubuntu-check-unit.rc").strip() or "not asked", " ".join(read("ubuntu-check-unit.txt").split())[:140]))
    for tagf in ("release-upgrades-before.txt", "release-upgrades-after.txt"):
        pr = re.findall(r"^(Prompt=\S+)", read(tagf), re.M)
        fact("/etc/update-manager/%s" % tagf.replace(".txt", "").replace("release-upgrades-", "release-upgrades (") + ")", ", ".join(pr) or "no Prompt line")
    mainlog = [ln for ln in read("dist-upgrade-main.log").splitlines() if ln.strip()][:3]
    fact("the first lines of /var/log/dist-upgrade/main.log (the tool's own version is in them)", " / ".join(x[:100] for x in mainlog) or "no main.log was copied")
    P("")
    if skipped or offered is False:
        answer("The Ubuntu tool can be driven from a unit, and what it does to Docker", "NOT_OFFERED",
               "Canonical has not opened %s -> %s on this box (or has suspended it): `do-release-upgrade -c` exit %s. Neutral and visible; neither a pass nor a failure" % (L["old"], L["new"], read("ubuntu-check.rc").strip()))
        open_q("everything about the Ubuntu hop: it was not offered, so nothing was run")
    elif ran_hop:
        up_rc = steps.get("upgrader", {}).get("rc")
        kvc = kv("controls.txt")
        variant = kvc.get("variant", "?")
        samples = [ln for ln in read("hop-sample.log").splitlines() if "screen=" in ln]
        screen = [s for s in samples if "screen=1" in s]
        s1022 = [s for s in samples if "sshd1022=1" in s]
        tty = kv("unit-start.txt").get("tty", "")
        clean = audit_clean("after") is True and aptcheck_ok("after") is True
        driven = unit_done and up_rc is not None and version_ok and clean
        P("The unit's `tty`: `%s`. Samples every 20 s of `screen` and of an sshd on 1022 while the tool ran: %d samples, screen seen in %d, sshd 1022 seen in %d." % (tty, len(samples), len(screen), len(s1022)))
        P("")
        answer("The Ubuntu tool can be driven from a unit (no terminal, no screen, no sshd on 1022)", "NO-GO" if (not driven or screen or s1022) else "GO" if samples else "OPEN",
               "tool exit %s, os-release %s %s, dpkg --audit and apt-get check %s; screen %s, sshd 1022 %s over %d samples" % (
                   up_rc, after_os.get("VERSION_ID"), after_os.get("VERSION_CODENAME"), "clean" if clean else "NOT clean", "SEEN" if screen else "not seen", "SEEN" if s1022 else "not seen", len(samples)))
        if driven and not samples:
            open_q("whether the tool starts screen or an sshd on 1022: the unit's sampler wrote no sample")
        # Docker
        d_ce = d_after.get("docker-ce")
        engine_before = [n for n in ENGINE if n in d_before]
        engine_after_unit = {n: (d_hop.get(n) is not None) for n in engine_before}
        held_core = [n for n in ENGINE_CORE if n in d_before]
        survive = d_ce is not None and bool(answers_after)
        P("### What the tool did to Docker (variant `%s`, held: %s)" % (variant, kvc.get("held", "?")))
        P("")
        P("| package | before | after the unit | after the reboot | held |")
        P("|---|---|---|---|---|")
        held_set = set(kvc.get("held", "").split())
        for n in ["osm-orphan", "osm-orphan-held"] + engine_before:
            show_row(n, d_before.get(n, "-"), d_hop.get(n, "REMOVED"), d_after.get(n, "REMOVED"), "yes" if n in held_set else "no")
        P("")
        P("Docker's source files after the unit (`sources-dir-after.txt`) and after the reboot (`sources-dir-end.txt`), from the listing of sources.list.d:")
        P("")
        for tagf in ("sources-dir-after.txt", "sources-dir-end.txt"):
            names_ = sorted({m.group(1) for m in re.finditer(r"^[-l]\S*\s+\d+\s+\S+\s+\S+\s+\d+\s+\w+\s+\d+\s+\S+\s+(\S*docker\S*)$", read(tagf), re.M)})
            said = ", ".join(names_) or "no file with docker in its name"
            if names_ and all(n.endswith(".casaos-paused") for n in names_):
                said += " (still under the name this harness gave it)"
            P("- %s: %s" % (tagf, said))
            fact("Docker's apt source %s" % ("after the unit" if "after" in tagf else "after the reboot"), said)
        P("")
        P("Docker's source was renamed (`*.casaos-paused`) by this harness before the tool ran, and nothing gives it back: apt and the tool ignore a file with that extension. What is shown above is "
          "that rename and not what the tool does with a third-party source: what the tool does with a source of Docker's that it can read is NOT measured here.")
        P("")
        unheld_removed = [n for n in engine_before if n not in held_set and n not in d_hop]
        held_removed = [n for n in held_set if n in d_before and n not in d_hop]
        orphan_gone = "osm-orphan" not in d_hop
        orphan_held_gone = "osm-orphan-held" not in d_hop
        # the tool's own log says what it took for obsolete and for removal: the last "Obsolete:" line and the last "remove_candidates:" line (the cleanup after the upgrade)
        log_obsolete = re.findall(r"^\S+ \S+ DEBUG Obsolete: (.*)$", read("dist-upgrade-main.log"), re.M)
        log_cands = re.findall(r"^\S+ \S+ DEBUG remove_candidates: (.*)$", read("dist-upgrade-main.log"), re.M)
        watched = ENGINE + ["osm-orphan", "osm-orphan-held"]
        named_obsolete = sorted(n for n in (log_obsolete[-1].split() if log_obsolete else []) if n in watched)
        taken_for_removal = sorted(n for n in re.findall(r"'([A-Za-z0-9][^']*)'", log_cands[-1] if log_cands else "") if n in watched)
        removed_any = bool(orphan_gone or orphan_held_gone or unheld_removed or held_removed)
        fact("the tool removes a package that no repository carries (the control osm-orphan, put there with dpkg -i)", "yes: osm-orphan was removed" if orphan_gone else "no: osm-orphan is still installed after the unit")
        fact("what the tool's own log (dist-upgrade/main.log) says of Docker's engine and the controls", ("named Obsolete: %s; taken for removal: %s" % (", ".join(named_obsolete) or "none of them", ", ".join(taken_for_removal) or "none of them"))
             if log_obsolete or log_cands else "no Obsolete or remove_candidates line found in main.log (not copied, or another version of the tool)")
        fact("apt-mark hold on a package the tool names obsolete", ("kept: osm-orphan-held is still installed" if not orphan_held_gone else "NOT respected: osm-orphan-held was removed") + "; held engine packages removed: %s" % (", ".join(sorted(held_removed)) or "none"))
        if not removed_any:
            P("**What this means.** The tool removed none of the packages that it names Obsolete in its own log (%s). Not osm-orphan, which no repository carries, and not Docker's engine, whose source this "
              "harness paused and which is therefore in the same position as osm-orphan (in this run the tool left alone a package that no repository carries); the Docker packages that were not held stayed too. "
              "So in this setup, a cloud image with Docker installed by hand and its source paused, the tool is not what threatens Docker, and the questions of the hold and of `RemoveObsoletes=no` are moot here: there "
              "was nothing for either of them to hold back. Only a control that IS in a repository of the old release and gone from the next one could decide them, and this harness does not install one "
              "(a Docker whose source is not paused is another setup, and is not measured either)." % (", ".join(named_obsolete) or "its log was not read"))
            P("")
        if variant == "hold":
            # the tool removing what no repository has (osm-orphan, held by nothing) is the positive control of the hold: without it nothing says that the hold was ever exercised
            hold_ans = "NO-GO" if held_removed or orphan_held_gone else "GO" if orphan_gone else "OPEN"
            hop_answer("apt-mark hold keeps Docker's engine through the tool", hold_ans,
                       "held and removed: %s; the unheld Docker packages removed: %s; osm-orphan (unheld, and carried by no repository, as Docker's engine is with its source paused): %s" % (
                           ", ".join(sorted(held_removed)) or "none", ", ".join(unheld_removed) or "none",
                           "removed, so the tool does remove such a package and the hold was exercised" if orphan_gone else "NOT removed: the tool left it, and the unheld Docker packages, alone, so the hold had nothing to hold back and is neither shown to work nor to fail"))
            if hold_ans == "OPEN" and hop_ran:
                open_q("apt-mark hold on the engine: moot in this setup. The tool removed none of what it names Obsolete (osm-orphan, the unheld control that no repository carries, and the unheld Docker packages stayed), so the hold had "
                       "nothing to hold back; it is decided only by a control that is in a repository of the old release and gone from the next one, which this harness does not install")
            answer("RemoveObsoletes=no in release-upgrades.d/*.cfg is honoured", "OPEN", "not tested in this run (the hold variant): a keep run could only show the drop-in ignored (the control removed with it in place), and it cannot show it read while the tool leaves a package that no repository carries alone anyway")
            open_q("RemoveObsoletes=no and release-upgrades.d/*.cfg: not tested in this run (the `hold` variant). A run with ubuntu_variant keep could only show the drop-in ignored (the control removed with it in place); it cannot show it "
               "read while the tool leaves a package that no repository carries alone, and is not worth a leg until the harness has a control that is in a repository of the old release and gone from the next one")
        elif variant == "keep":
            # GO is not an answer this run can give: a control that stays installed is the drop-in being read only when the tool would have removed it without the drop-in, and the tool leaves a
            # package that no repository carries alone (the hold runs of the first real dispatch: osm-orphan stayed, the tool's own log names it Obsolete and does not take it for removal). Removed
            # anyway is still a NO-GO: the drop-in was not honoured
            hop_answer("RemoveObsoletes=no in release-upgrades.d/*.cfg is honoured", "NO-GO" if orphan_gone else "OPEN",
                       "osm-orphan (held by nothing) is %s; Docker's packages removed: %s%s" % ("REMOVED anyway" if orphan_gone else "still installed", ", ".join(unheld_removed) or "none",
                                                                                              "" if orphan_gone else "; but the tool leaves a package that no repository carries alone with or without the drop-in, so its staying does not show that the drop-in was read"))
            if not orphan_gone and hop_ran:
                open_q("RemoveObsoletes=no and release-upgrades.d/*.cfg: moot in this setup. osm-orphan stayed, and the tool leaves such a package alone anyway (see the hold run, and the tool's log: Obsolete, not a removal "
                       "candidate), so the drop-in is neither shown to be read nor to be ignored; only a control that is in a repository of the old release and gone from the next one could show it")
            answer("apt-mark hold keeps Docker's engine through the tool", "OPEN", "not tested in this run: run it again with ubuntu_variant hold")
            open_q("apt-mark hold on the engine: this run is the `keep` variant; run the workflow again with ubuntu_variant hold")
        hop_answer("What the tool does to Docker: the engine survives (docker-ce installed, the daemon answering after the reboot)", "GO" if survive else "NO-GO",
               "docker-ce %s -> %s; the daemon %s; removed: %s%s%s" % (d_before.get("docker-ce"), d_ce or "REMOVED", ("answers " + dsv["after"]) if answers_after else "does NOT answer", ", ".join(sorted(n for n in engine_before if n not in d_after)) or "no engine package",
                                                                      "; the unheld ones among them: " + ", ".join(unheld_removed) if unheld_removed else "",
                                                                      "; the tool removed none of what it names Obsolete, osm-orphan and the unheld Docker packages included, so this survival is what the tool does with a package no repository carries (Docker's source is paused here), "
                                                                      "and not the effect of the hold or of the drop-in" if not removed_any else ""))
        if not survive:
            open_q("Ubuntu hop: Docker did not survive in this variant; the design's stop criterion ('Docker cannot be protected') is not decided until the other variant has been run")

# ---- reboot facts ----------------------------------------------------------------------------------------------------------------------------------------

# ---- the end ---------------------------------------------------------------------------------------------------------------------------------------------

# the four rows of the design's table first, in its order, then the rest
ORDER = ("The sandbox plan works", "The docker-ce built for", "The core, the gateway", "The Ubuntu tool can be driven from a unit", "What the tool does to Docker", "apt-mark hold", "RemoveObsoletes",
         "The transient unit", "A token issued", "The product can rely", "The hop did what")


def order_key(row):
    for i, prefix in enumerate(ORDER):
        if row[0].startswith(prefix):
            return i
    return len(ORDER)


def finish():
    rows_out.sort(key=order_key)
    not_offered = bool(not DEBIAN and (skipped or offered is False)) and not problems
    head = "INVALID RUN" if problems else "NOT_OFFERED" if not_offered else "MEASURED"
    text = ["# OS upgrade measure, %s (%s): %s" % (leg, head_name, head), ""]
    if problems:
        text += ["Nothing below that depends on the missing or untrustworthy evidence can be believed, and there is no go/no-go table for an invalid run:", ""]
        text += ["- INVALID: " + p for p in problems] + [""]
    if not_offered:
        text += ["**NOT_OFFERED**: Canonical's `do-release-upgrade -c` does not offer Ubuntu %s on this box. The leg measured the old release (and said so below) and did not run the hop: neutral, and not a pass." % L["new"], ""]
    text += lines
    if not problems:
        text += ["## The go/no-go table (os-upgrade-design.md, section 8)", "", "| Question | Answer | What was measured |", "|---|---|---|"]
        text += ["| %s | **%s** | %s |" % (q, a, e.replace("|", "/")) for q, a, e in rows_out]
        text += ["", "## Other measurements", "", "| What | Result |", "|---|---|"]
        text += ["| %s | %s |" % (w, str(v).replace("|", "/")) for w, v in facts]
        text += ["", "## What could not be decided", ""]
        text += ["- " + u for u in undecided] if undecided else ["- nothing that this leg was meant to decide was left open"]
        text += ["- whatever the answers above: a cloud image in QEMU does not prove the names of real network cards, firmware, DKMS drivers, RAID/LVM/LUKS or ZFS roots, real BIOS/UEFI boot, a real power cut, slow disks, arm64 or third-party repositories (os-upgrade-design.md, section 8)"]
    out = "\n".join(text) + "\n"
    try:
        with open(os.path.join(out_dir, "report.md"), "w", encoding="utf-8") as f:
            f.write(out)
    except OSError:
        pass
    print(out)
    sys.exit(1 if problems else 0)


finish()
