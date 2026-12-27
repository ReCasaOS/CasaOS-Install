<p align="center"><img src="https://raw.githubusercontent.com/ReCasaOS/.github/main/assets/recasaos-banner.svg" alt="ReCasaOS" width="640"></p>

[![ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/recasaos)

[Support ReCasaOS](https://github.com/ReCasaOS/.github/blob/main/FUNDING.md)

# ReCasaOS

[![Latest release](https://img.shields.io/github/v/release/ReCasaOS/CasaOS-Install?label=release)](https://github.com/ReCasaOS/CasaOS-Install/releases/latest)

> **Not affiliated with IceWhale.**
> This is an independent, community-maintained distribution of CasaOS. It is not produced, endorsed, sponsored, certified or supported by Shanghai IceWhale Technology Limited or by any of the upstream CasaOS maintainers.
>
> CASAOS is a trademark of Shanghai IceWhale Technology Limited. The name is used here only to identify the upstream project that this software is a distribution of, as permitted for referential use; no rights in the CasaOS name or logo are claimed, and no affiliation is implied.
>
> The original project is [IceWhaleTech/CasaOS](https://github.com/IceWhaleTech/CasaOS). Please do not report problems with this distribution to IceWhale — open them at [ReCasaOS/CasaOS/issues](https://github.com/ReCasaOS/CasaOS/issues).

**ReCasaOS** is a maintained release of CasaOS, the personal-cloud OS, after upstream [IceWhaleTech/CasaOS](https://github.com/IceWhaleTech/CasaOS) stopped shipping in 2025. It builds on [alvins82's fork](https://github.com/alvins82/CasaOS-Install), which kept CasaOS installable on Docker 29 and Ubuntu 26, and goes on from there: backups, alerts, apps from git, RAID, virtual machines, statistics, a safer account and network model, and a release pipeline that installs every release from scratch in CI before anyone else does.

This repository holds the installer, the release pipeline and the reference documents; how to install, use and fix ReCasaOS is at **[docs.recasaos.org](https://docs.recasaos.org)**. Questions, ideas or just a hello: join us on [Discord](https://discord.gg/DfPBChsQJs). The parts of CasaOS live in their own repositories ([Components](#components)). Every change since the fork is in the [changelog](CHANGELOG.md).

<p align="center">
  <img src="docs/screenshots/settings.png" alt="The settings panel, grouped under Display, System and Updates" width="300">
  &nbsp;
  <img src="docs/screenshots/backups.png" alt="Backups: destinations, schedules and history" width="520">
</p>

<sub>The screenshots are the dashboard rendered with sample data.</sub>

## Install

```bash
curl -fsSL https://github.com/ReCasaOS/CasaOS-Install/releases/latest/download/install.sh | sudo bash
```

Architectures: amd64, arm64 and arm/v7, detected at run time. Running the same command on an existing install upgrades it; installs made from alvins82's or IceWhale's installers are migrated the same way, and the in-app updater then follows this distribution's releases. Do not use `get.casaos.io/update` afterwards: it installs IceWhale's frozen component bundle.

**What is tested.** Each release is installed from scratch by CI right after it is published, and exercised end to end (apps, backup and restore, storage, alerts):

- Ubuntu 22.04 on amd64 and arm64, with Docker 28 and with the current Docker that get.docker.com gives a machine that has none;
- Ubuntu 24.04 and 26.04, Debian 12 and Debian 13, in virtual machines (amd64);
- Debian 11 (amd64) is out of support and its security repository still lists packages it no longer serves, so a fresh install would stop at the first one it needs from there. The installer says so and offers to take that repository from archive.debian.org (`--use-debian-archive` answers yes in advance); CI installs it that way.

The Fleet over a relay is checked on the Ubuntu runners too (the *Fleet relay* step: a `recasaos-relay` started on the runner, the master turned on over it, the box seen online, then a second box in a container joined with a code, read through its tunnel and cut when removed, which only warns for now), once the relay is published. To turn it on, set the repository variable `RELAY_REPO` (Settings, Secrets and variables, Actions, Variables) to the relay's `owner/name` on GitHub, and `RELAY_REF` to a branch or tag if not `main`; until then the step says it did not run. The release checked must have a core with the relay.

The installer accepts Docker 20 or later and leaves a Docker that is already there as it is. Other versions are not tested on every release.

The installer also installs tailscale and never starts tailscaled: it is **stopped and disabled after install**, and only the Fleet turns it on, when the box joins a fleet or becomes its master over a relay, and turns it off when the box leaves. A tailscale or a tailnet already present (the host's CLI, a container, a snap) is left untouched: nothing is installed or stopped. On apt systems whose distribution has no tailscale package, the installer adds Tailscale's package source (`/etc/apt/sources.list.d/tailscale.list` and its keyring); the installer also runs for an update from the dashboard, so an existing box gets that source on its next update too. It is optional: an install that cannot get it goes on without it, and the Fleet then works only with a master address typed by hand.

**What is verified.** Every package the installer downloads comes from a ReCasaOS release and is checked against a SHA-256 digest before extraction. The digests are written into `install.sh` at release time from the checksums each component publishes, or, for the dashboard and the App Store seed whose releases publish none, computed from the package as published; none is typed by hand. The uninstall script is checked the same way. Docker is the exception: when the box has none, the installer installs it with get.docker.com, apt verifies its packages against Docker's own key, and ReCasaOS neither pins nor checksums them. On a derivative of Ubuntu or Debian the installer adds Docker's own repository and key itself (downloaded over HTTPS from download.docker.com, with no fingerprint check: the same trust as get.docker.com), and apt verifies the packages against that key. tailscale is the same: from the system's repositories, or from Tailscale's (added with Tailscale's key when the system has none), verified by the package manager.

### Supported systems

| Tested at every release | Not tested yet | Seen in service | Not supported |
|---|---|---|---|
| Debian 11, 12, 13; Ubuntu 22.04 (amd64, arm64), 24.04, 26.04; Armbian x86 and arm64 (Trixie); DietPi x86 (Trixie); Raspberry Pi OS 64-bit and 32-bit (Trixie, their system on Debian's 64-bit kernel; Docker 28 at most on 32-bit); Linux Mint 22.3 (its os-release on Ubuntu 24.04); Rocky Linux and AlmaLinux 9 and 10 (x86_64; a reduced box, see below) | Raspberry Pi OS 32-bit on a 32-bit kernel (Pi 2, Zero); LMDE, Pop!_OS, Zorin, elementary | none yet | Alpine, OpenWrt, Devuan (no systemd), TrueNAS SCALE (apt is locked, it runs its own apps), Proxmox VE host, Proxmox Backup Server, Proxmox Mail Gateway |

- The Armbian and DietPi legs install the newest image of their project. The Armbian arm64 leg is Armbian's generic UEFI image in an emulated machine: it proves the installer and the box on Armbian's arm64 system, not on the kernel a board maker ships (Rockchip, MediaTek), and it is checked from the first release that carries it. The Raspberry Pi OS leg is the Lite 64-bit image people write to a card, booted in an emulated machine on Debian's arm64 kernel, since its own kernels only run on a Pi: it proves the installer and the box on Raspberry Pi OS's packages, repositories and settings, not on a Pi's kernel, firmware or hardware. The 32-bit leg does the same with the Lite 32-bit image (Raspbian), on the 64-bit kernel a Pi 4 runs it on: the kernel says `aarch64`, the packages are `armhf`, and the box's services are the arm64 ones. The Linux Mint leg is an Ubuntu 24.04 with Linux Mint 22.3's `os-release`: it proves how the installer handles a derivative, not Mint itself, and it is green from the first release that carries this change.
- **Rocky Linux and AlmaLinux run a reduced box**: the install, the dashboard, apps, files, shares and backups. Not there: the modules, the updates of Docker and of the system's packages from the dashboard, the upgrade to the next release of the system, the mounting of a USB drive by itself (udevil has no package for this family), and a Btrfs mirror where the kernel has no Btrfs; each of those says so where it is asked for. On these systems the installer changes three things on the machine, once, and says each one: it enables EPEL when `ntfs-3g` is missing; with SELinux on, it turns on the booleans `samba_export_all_rw` and `samba_share_fusefs`, and leaves SELinux as it is; with firewalld running, it opens the dashboard's port, 443 and Samba in the default zone and in the zone of the interface that carries the default route, on the permanent configuration and on the running firewall, without reloading it. The uninstaller puts the booleans and the firewall back as they were, and leaves EPEL. The ports an app publishes pass the firewall through Docker's own rules and do not show in the zone. After a change of the dashboard's port the old port stays open and the new one is to be opened by hand (`sudo firewall-cmd --permanent --add-port=<port>/tcp && sudo firewall-cmd --reload`). mergerfs comes as the rpm of its own project, checked against a digest like the other downloads. The four legs install the systems' cloud images in virtual machines, with firewalld on and SELinux enforcing; they do not prove a machine installed from the ISO, and they are checked from the first release that carries them. Until they have been green in several releases a red one does not hold a release back.
- *Seen in service* will list systems whose installs complete and whose boxes keep reporting, read from `os` and `os_variant` below. It does not mean every feature was checked.
- On a derivative of Ubuntu or Debian (Linux Mint, LMDE, Pop!_OS, Zorin, elementary), the installer adds Docker's own apt repository for the base release instead of running get.docker.com. If the `os-release` of an Ubuntu derivative names no base release, it stops at the Docker step and says to install Docker by hand.
- The refusals apply to a first install only; an existing installation is updated anyway, with a warning. On a Proxmox VE host, Docker cuts the network of its virtual machines and containers: install ReCasaOS in a Debian or Ubuntu VM on it, or pass `--allow-proxmox-host` to install on the host anyway.
- OpenMediaVault gets a warning, not a stop: it manages samba itself, so shares may conflict.

## What ReCasaOS adds to CasaOS

### Apps

- **A Compose editor and a `.env` for every app.** Write or paste a compose file and edit it, and its `.env`, in the dashboard. An app whose start fails after a `.env` change goes back to the previous one. `${VAR:-default}` works in a pasted file, and an app installed with its `.env` gets the profiles that `COMPOSE_PROFILES` names.
- **Your own stacks are apps.** A compose file you wrote by hand, or a stack started with `docker compose up` (built from a Dockerfile, with an override file or a relative `env_file`), is listed as an app whose settings and `.env` can be saved.
- **Apps from git.** Deploy an app from a repository, or adopt a folder that already is one. It follows a branch or the highest release tag (optionally within a pattern such as `v2.*`), rebuilds new commits without stopping the running version, and rolls back a version that does not start. A webhook (GitHub, Gitea, Forgejo, GitLab) makes the box check at once instead of waiting for the poll. The compose file and the profiles named by `COMPOSE_FILE` and `COMPOSE_PROFILES` in the app's `.env` are honoured.
- **Updates that say what they will do.** The status dot and the update badge mean what the button will do. *Update every app* lists, image by image, what an update would change and then updates the apps you ticked one after the other. Opt-in automatic updates run at night, one day after a release and never during a backup.

### Backups and restore

- **Apps and the box itself**, to S3 (in a bucket you name), SFTP, FTP, WebDAV, OneDrive, Google Drive, Dropbox or anything else rclone speaks, optionally encrypted, on a schedule with a retention, with a history and a restore. An app that is no longer installed is put back from the compose file its backup holds. The box's own backup carries its users, shares and their accounts, schedules and destinations.
- **A backup that is a consistent copy.** The app is held still for the copy and started again whatever happened; a DNS server such as AdGuard Home or Pi-hole is copied running instead, so the network keeps resolving. A backup asked for while the app is busy waits for its turn, and one that failed in the night is said at the next open of the dashboard.
- **restic, if you want it.** A destination can be switched to a [restic](https://restic.net) repository (*Keep with restic...* in the destinations). Each backup then costs only what changed since the last one, and files keep their owners and permissions, which a plain copy loses. The password is made on the box and shown once: write it down, without it the repository cannot be read. The repository is checked once a week and an alert says when it does not check out. Opt-in per destination; the runs, schedules, retention and restores are the same. A destination can go back to rclone (*Switch back to rclone...*) with nothing deleted, and a restore can put back only the files you tick (*Choose files...*).

### Alerts

A notification on your phone or an e-mail when a backup fails, a disk fails or fills up, a RAID array loses a disk, an app crashes, a container, a virtual machine or the machine stays above a threshold, or an update pauses (ntfy, Telegram, e-mail, Discord, Gotify, Matrix and more). Nothing is sent until you add a channel.

<p align="center">
  <img src="docs/screenshots/alerts.png" alt="Alerts: ntfy, Telegram and e-mail channels" width="480">
</p>

### Storage and files

- **Software RAID from the Storage manager.** See the state of an array and be alerted when it loses a disk; repair it (add a blank disk, take a failed one out); create one (RAID 0, 1, 5, 6 or 10, after you type the storage's name again, and with a consent for RAID 0); delete one (after you type its name again; everything on it is erased and its disks come back blank); change a RAID 1 of two or three drives to a RAID 5, then grow its filesystem. `mdadm` is installed for you when it is missing. The commands are proven on real `mdadm` arrays in CI.
- **Protection against the loss of a disk, with SnapRAID.** Create one in a single dialog from the Storage manager (tick the drives to merge, the biggest drive left is suggested to hold the protection, and the merged storage appears in a folder of your choice, `/media/Pool` by default), or, on the Merged Storage tab of a merge you already have, pick one or two storages of their own as parity: if a merged disk dies, a new one is rebuilt from the parity, while every disk stays an ordinary disk. The box syncs every night and checks the disks on Sundays; a sync that finds many files removed is held back instead of overwriting the parity, and nothing runs while a disk is not mounted. `snapraid` is installed for you the first time. A repaired file comes back owned by root and readable by root only. The commands are proven on loop-backed disks in CI.
- **A trash in Files.** What you delete stays thirty days and can be put back where it was.
- **Shared folders that ask.** Sharing a folder asks who can open it, a guest or an account, and the list tells which, with the shares open to everyone in warning colours. Share accounts are managed from the dashboard, and Time Machine shares are supported.
- **Merged storage** (mergerfs) restored across restarts, SMB discovery over mDNS and Windows Web Service Discovery, renaming a storage volume, accurate usage of nested filesystems. Encrypted disks (a locked LUKS container, a BitLocker volume) are not offered for formatting.
- **Opt-in settings**, mostly contributed by [@ppenguin](https://github.com/ppenguin): a file manager confined to the folders you choose, a first administrator created on the machine, Samba configuration owned by the host, and a mode for hosts whose system image owns updates.

### Virtual machines and statistics

- **Virtual machines**, as the optional `virt` module: create and run machines from the dashboard, upload an ISO or a disk image, console in the browser. Each machine has a tile in the app grid, with its state and the mark of its system, that opens its console.
- **A *Statistics* app.** Processor, memory, network, disk and health of every container (including the ones you started by hand), every virtual machine and the machine itself, live and over the last 7 days, with a common cursor, zoom and a table for every chart. The history is kept in fixed-size files (about 3 MB per item) and survives restarts.
- **Resource alerts.** Each container, virtual machine and the machine has its own rules (processor above 90 % for 10 minutes and memory above 90 % for 5 minutes by default, editable from the app), and a virtual machine that crashes raises one too. They show as a banner, a count on the Statistics icon and a pop-up, and reach your phone under the *resources* category.

### System and updates

- **The in-app updater**, and the *System packages* update in the dashboard. Docker is left out of it and shown on a line of its own: updating Docker restarts it and stops every container until it is back, so it is done only when you confirm, with a list of what will happen. See [Updating Docker](#updating-docker).
- **Modules.** Optional components are installed, updated (with a plan to read first, a backup, and the old version put back on failure) and removed from the Modules window or with `casaos module`. See [Optional modules](#optional-modules).
- **Support of the operating system.** The dashboard says when your Debian or Ubuntu release has run out of security support, checks about 55 points to tell whether the machine could move to the next release, and a wizard moves a Debian 11 machine to Debian 12 (beta, off by default): readiness report, rehearsal, upgrade, restart, check.

### Accounts, network and security

- Passwords are stored with argon2id (each account is upgraded the first time it signs in), and two-factor authentication is available. A session survives a restart.
- Nothing on the message bus without signing in; a refresh token does not open any route; the loopback address is no longer an identity.
- HTTPS on 443 without configuring anything (a self-signed certificate: the browser warns once, and `httpsport=0` turns it off; an install or an update does so itself when a reverse proxy or another program already claims 443).
- Nothing this distribution installs asks a third party where you are, and the dashboard takes no package from IceWhale.
- Moving files can no longer delete them, a leaked download link no longer gives write access, and cloud tokens stay out of the logs.
- Every service is built with a supported Go and the dependencies with known vulnerabilities are updated or removed.

### The dashboard

Moved to Vue 3, with a dark theme, a complete French translation, a settings panel that is grouped and compact, dialogs that share one layout, and a home page that fits a phone. System apps (App Store, Files, Virtual Machines, Statistics) carry a small gear mark so they are not taken for apps you installed. A new dashboard is offered as a beta in Settings: a health strip across the top and the system apps in a row of their own; the classic one stays the default and comes back with one button. An API widget turns any address that answers JSON into a card of the home page, without code: [docs/widgets.md](docs/widgets.md).

An app can use the box's GPU with one switch in its settings; an NVIDIA card needs its driver first, and the container toolkit, which a button on the dashboard installs: [docs/gpu.md](docs/gpu.md).

## Optional modules

Some components are optional: they live in a repository of their own, ship their own releases and are installed only when you ask. A box that does not ask downloads and runs none of it. [docs/modules.md](docs/modules.md) is the contract for a module's author and says what is checked before anything is written to your box.

```bash
curl -fsSL https://github.com/ReCasaOS/CasaOS-Install/releases/latest/download/install.sh | sudo bash -s -- --module <name>
```

- **One module is offered: `virt`** (virtual machines, from [CasaOS-VirtManagement](https://github.com/ReCasaOS/CasaOS-VirtManagement)). It is in the *core* tier: maintained here and installed, run, updated and removed in CI on real guests (Debian 12, Ubuntu 22.04 and Ubuntu 24.04, with libvirt's test driver) before a release carries it. Install it from the Modules window, with `casaos module install virt`, or with `--module virt`.
- **The catalogue is pinned.** Every release carries a catalogue of the modules it can install, pinned by a SHA-256 written into `install.sh` like the packages. A module that is not in it cannot be installed, and one that cannot be installed is reported with the step that failed and why, without failing the install of ReCasaOS. `sudo casaos module remove <name>` cleans up what a failed install left.
- **Installed modules follow the release.** When ReCasaOS is updated, every installed module that the new release's catalogue has at a later version is updated too, so a new dashboard never runs beside a module built for the old one. Nothing is installed that was not, and no module goes back to an earlier version. A module whose update fails is put back at its old version, keeps running, and can be retried from the Modules window. Run the installer by hand with `--no-module-update`, or with `RECASAOS_MODULE_UPDATE=0` on the install line, to leave the modules where they are; the dashboard's update and the automatic updates have no such opt-out. They hand the module updates to `casaos-update-modules.service`, which waits up to 10 minutes for the update to finish and adds its lines to `/var/log/casaos/upgrade.log`.

## Updating Docker

ReCasaOS does not update Docker for you, and the installer never changes a Docker that is already there. Updating it restarts the Docker daemon, and that stops every container until it is back: apps with a restart policy of `always` or `unless-stopped` start again on their own, the others stay stopped. Do it when that suits you, and keep the output of `docker ps` first.

If your Docker came from Docker's own repository, which is what the installer sets up on Debian and Ubuntu, this updates it within its major version:

```bash
sudo apt-get update && sudo apt-get install --only-upgrade docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

A new major version (28 to 29) is a bigger step: read Docker's release notes first. A Docker from your distribution's own packages (`docker.io`) or from snap is updated with the tools of that system.

Since v0.5.19 the dashboard's *System packages* update leaves Docker out and shows it on a line of its own, with the command above for the packages it lists. Before, it ran a plain `apt-get upgrade`, which included Docker's packages when Docker's repository was configured, and so could restart Docker and move it to a newer version.

## Anonymous statistics

A ReCasaOS box sends anonymous statistics, so that the maintainers know how many boxes are running, which release they run, how fast they update after a release, whether updates fail, which modules run, and on what hardware: what GitHub's download counters cannot tell. They are **on by default**, and they say so: at the end of every install and upgrade, in a notice the dashboard shows once, and here. Any one of the three ways below turns them off.

**Who receives them.** [PostHog](https://posthog.com) Cloud, in its EU region. The CasaOS core posts them to `https://eu.i.posthog.com/i/v0/e/`; the dashboard sends nothing.

**When.** Four events: `heartbeat`, at most once every three hours, which counts the boxes running; `version_changed`, once after an install or an upgrade, which measures how fast boxes update; `update_failed`, once after a run of the installer that failed; and `module_failed`, once after a module's install, update or removal that failed. A failed send waits for the next hourly check; nothing is queued.

**Which box.** A random UUID, made on first use and kept in `/var/lib/casaos/telemetry.json` (root only). It derives from nothing on the machine; a reinstall that removes `/var/lib/casaos` makes a new one.

**What is sent.** These properties, on every event, `previous_distribution` on `version_changed` and `update_failed` only, and the few of their own that the two events of a failure add (below). *See what is sent*, in the dashboard's settings, shows the values this box would send, built by the code that sends them.

<details>
<summary>The properties, one by one</summary>

| Property | Example | Source |
|---|---|---|
| `distribution` | `v0.5.0` | `/var/lib/casaos/fork-release`, trimmed; `unknown` if absent |
| `previous_distribution` | `v0.4.99`, `new`, `upstream` | `/var/lib/casaos/upgraded-from`, written by the installer: the release it replaced, `new` on a machine without CasaOS, `upstream` on a box coming from IceWhale's CasaOS |
| `core` | `v0.4.59` | `"v" + common.VERSION` |
| `arch` | `amd64`, `arm64`, `arm-7` | `runtime.GOARCH`, plus `GOARM` from the build info for `arm` |
| `os` | `ubuntu 24.04`, `debian 12`, `arch` | `/etc/os-release`: `ID` and `VERSION_ID` (ID alone when there is no VERSION_ID); `unknown` if unreadable |
| `os_variant` | `raspberrypi`, `armbian`, `dietpi`, `proxmox`, `openmediavault`, `truenas`, `proxmox_backup`, `proxmox_mail`, `none` | What a box that says `ID=debian` or `ubuntu` really is, from fixed marker files (`/etc/rpi-issue`, `/etc/armbian-release`, `/boot/dietpi.txt`, `/usr/bin/pveversion`, `/etc/openmediavault`, `/usr/sbin/proxmox-backup-manager`, `/usr/bin/pmgversion`, `/usr/bin/middlewared`); `none` for plain Debian or Ubuntu and for any other ID (Raspberry Pi OS 32-bit too: its ID, `raspbian`, shows in `os`); `unknown` if `os-release` is unreadable |
| `kernel` | `6.8` | `uname` release, major.minor |
| `virtualization` | `none`, `kvm`, `lxc`, `wsl`, `unknown` | `systemd-detect-virt` output; `unknown` if it cannot run |
| `model` | `Raspberry Pi 5 Model B Rev 1.0`, `ZimaBoard` | `/proc/device-tree/model`, else `/sys/class/dmi/id/product_name`; NUL and spaces trimmed, 64 characters max; `unknown` if empty or a known placeholder (`To Be Filled By O.E.M.`, `System Product Name`, `Default string`, `Not Specified`) |
| `docker` | `28.3.1` | `GET /version` on `/var/run/docker.sock`, field `Version`; `unknown` if unavailable |
| `cpu_cores` | `4` | `runtime.NumCPU()` |
| `ram_gb` | `"8"` (a string, because of `128+`) | `MemTotal` from `/proc/meminfo`, rounded to the nearest of 1, 2, 4, 8, 16, 32, 64, then `128+` |
| `disks` | `3` | entries of `/sys/block` whose resolved path is not under `/sys/devices/virtual/`, excluding `sr*` and `mmcblk*boot*` |
| `storage_tb` | `4-8` | sum of those disks' sizes (`/sys/block/<d>/size` × 512 bytes), bucketed: `<0.5`, `0.5-1`, `1-2`, `2-4`, `4-8`, `8-16`, `16-32`, `32+` (TB, 10^12 bytes) |
| `raid` | `true` | `/proc/mdstat` lists an active `md` array |
| `update_channel` | `release`, `prerelease` | `/var/lib/casaos/update-channel`: `prerelease` when it says so, `release` otherwise |
| `auto_update` | `true` | the switch of the night's automatic update, in `/var/lib/casaos/autoupdate.json`; `false` when the file is absent, `unknown` if unreadable |
| `module_<name>` | `module_virt: "v0.2.5"` | one per installed module that a catalogue lists, with its version (`unknown` if unreadable); no such property when none is installed |
| `modules_catalogue` | `17`, `off`, `none`, `image` | the serial of the online catalogue of the modules the box read, or why it read none (`off`, `none`, `unreadable`, `invalid`; `image` on a box built as an image); `unknown` if the list cannot be read |
| `data_fs` | `ext4`, `btrfs`, `zfs`, `mergerfs` | the type of the filesystem that holds `/DATA` (through a link if it is one), from `/proc/mounts`; `fuse` for any other FUSE filesystem; `unknown` if unreadable |
| `zfs` | `true` | a ZFS pool is imported (`/proc/spl/kstat/zfs/<pool>/state`) |
| `btrfs_mirror` | `true` | a mounted Btrfs filesystem keeps its data as `raid1`, `raid1c3`, `raid1c4` or `raid10` (`/sys/fs/btrfs/<fsid>/allocation/data/`) |
| `mergerfs` | `true` | a `fuse.mergerfs` mount is in `/proc/mounts` |
| `lvm` | `true` | a device-mapper device is an LVM volume (`/sys/block/dm-*/dm/uuid` starts with `LVM-`) |
| `cpu_model` | `Intel(R) N100`, `brcm,bcm2712` | an ARM board's SoC, the last entry of `/proc/device-tree/compatible`; else the first `model name` of `/proc/cpuinfo`; printable ASCII, 64 characters max; `unknown` otherwise |
| `gpu` | `8086:46d1`, `10de:2504+8086:46d1`, `brcm,2712-v3d`, `none` | each PCI device of class `0x03` as `vendor:device`, and a board's own graphics device by the first entry of its device-tree node; sorted, joined by `+` |
| `gpu_name` | `Alder Lake-N [UHD Graphics]` | the names of the PCI ones in `pci.ids` (pciutils or hwdata), in the order of `gpu`; absent when the box has no `pci.ids` or no PCI graphics device |

</details>

<details>
<summary>The two events of a failure</summary>

`update_failed` comes from `/var/lib/casaos/update-failed`, which the installer writes when a run fails (the last failure wins) and the core deletes once sent, or unsent when the statistics are off. A run with `--no-telemetry`, a run stopped with Ctrl-C and a mistyped option leave none, nor does a machine without ReCasaOS that the installer's first checks refuse (a box's own update that they stop does leave one):

| Property | Example | Source |
|---|---|---|
| `target_distribution` | `v0.5.267` | the release the run was installing |
| `previous_distribution` | `v0.5.266`, `new`, `upstream` | the release it was replacing, as in `version_changed` |
| `stage` | `migrations` | the step it stopped at: `start`, `arch`, `os`, `distribution`, `requirements`, `depends`, `docker` (a Docker already there), `docker_install` (installing Docker), `docker_answer` (Docker just installed and not answering or not running), `addons`, `download`, `stop_services`, `keep_copy`, `migrations`, `install`, `services`; `interrupted` when the run was cut short (a power cut) and the next start put the release back |
| `undo` | `put_back` | what came back: `none` (nothing had been changed yet, or a first install), `put_back`, `partly`, `nothing_back` |
| `cause` | `dpkg_locked` | why the step failed, when the installer can tell, as a word, never the text of an error: at the start of an update from the dashboard `docker_missing`, `core_too_old`, `detach_failed`, at the machine's checks `arch_unsupported`, `os_unsupported`, `distribution_unsupported`, `memory_low`, `disk_full` (also wherever a copy or an unpacking fails with under 100 MB left), `disk_low_declined` (the person answered No to the disk warning), at the dependencies `package_not_found`, `package_install_failed`, `dependency_missing`, `no_package_manager`, `epel_unavailable`, `mergerfs_not_packaged`, `mergerfs_download_failed`, `no_downloader`, `dpkg_locked` (another package manager held dpkg's lock), `dpkg_interrupted`, `apt_source_error` (a repository of the machine answered an error), `apt_dependencies`, `dpkg_error` (a package's install script failed), `hash_mismatch` (a downloaded package does not match the repository's lists), `mirror_unreachable` (a repository did not answer or served an error), `no_network` (names could not be resolved), `docker_repo_unreachable`, `docker_not_packaged` (Docker's repository has no package for that release), `docker_source_conflict`, `distribution_refused` (by get.docker.com), `no_base_release`, `podman_conflict`, `docker_not_answering`, `docker_too_old`, `docker_not_running`, `docker_missing_after_install`, `kernel_modules_mismatch`, at the download step `download_network` (wget could not reach the server, or timed out), `download_http` (the server answered an error), `download_tls`, `download_disk` (wget could not write the file), `download_other`, `checksum_mismatch`, `extract_failed`, `checksum_tool_missing`, `temp_dir_failed`, `bundle_incomplete` (a package lacks a folder the install needs), at the addons `devmon_user_failed`, `usb_mount_config_failed`, `devmon_not_started`, while installing `state_dir_failed`, `undo_copy_failed`, `migration_failed`, `manifest_failed`, `copy_failed`, `setup_failed`, `app_config_failed`, `uninstall_download_failed`, for a run cut short (stage `interrupted`) `machine_restarted` or `update_killed`, at the services' check the service that did not run (`gateway_not_running`, `message_bus_not_running`, `user_service_not_running`, `local_storage_not_running`, `app_management_not_running`, `rclone_not_running`, `casaos_not_running`), `other`; absent when the step names none |

`module_failed` comes from `/var/lib/casaos/module-failed/<name>`, which a module's job writes when it fails; it is deleted unsent when no catalogue lists that module:

| Property | Example | Source |
|---|---|---|
| `module` | `mcp` | the module's name |
| `kind` | `install`, `update`, `remove` | what the job was |
| `from_version`, `to_version` | `v0.4.0`, `v0.5.0`, `none` | the version before the job and the one it was installing (`unknown` on a box built as an image) |
| `step` | `rollback_units` | the step the job failed at |
| `undo` | `rolled_back` | what the job undid: `rolled_back`, `rolled_back_with_left`, `rollback_incomplete`, `none` |

Any value that is not of the shape these tables give is sent as `unknown`.

</details>

Every event also carries `$process_person_profile: false`, so PostHog makes no person profile, and `$lib: "recasaos-core"`. PostHog derives the **country** from the address the event comes from: the project discards that address, and keeps the country and the continent only, every finer location being dropped before anything is stored.

**Never sent:** IP address (discarded by the project setting), hostname, MAC address, serial numbers, disk names, labels or paths, installed apps, user accounts, anything about the local network, error messages or logs.

### Turning them off

Any one of these; an upgrade never turns them back on.

- **With the installer**: `--no-telemetry`, or `RECASAOS_TELEMETRY=0`, on an install or on an upgrade.

  ```bash
  curl -fsSL https://github.com/ReCasaOS/CasaOS-Install/releases/latest/download/install.sh | sudo bash -s -- --no-telemetry
  curl -fsSL https://github.com/ReCasaOS/CasaOS-Install/releases/latest/download/install.sh | sudo RECASAOS_TELEMETRY=0 bash
  ```

- **In the dashboard**: the *Anonymous usage statistics* switch in the settings. It takes effect at once.
- **By hand**: stop the core (`sudo systemctl stop casaos`), set `"enabled": false` in `/var/lib/casaos/telemetry.json` (or create the file holding `{"enabled": false}` if it is not there yet), and start it again (`sudo systemctl start casaos`).

## Components

Each component is released from its own repository. The versions a release pins are in [`release/components.env`](release/components.env) and in the `components.lock` asset of that release.

| Component | What it is |
|---|---|
| [CasaOS](https://github.com/ReCasaOS/CasaOS) | The core: files, storage, shares, the system |
| [CasaOS-UI](https://github.com/ReCasaOS/CasaOS-UI) | The dashboard |
| [CasaOS-AppManagement](https://github.com/ReCasaOS/CasaOS-AppManagement) | Apps, Compose, git deployments, backups, statistics |
| [CasaOS-Gateway](https://github.com/ReCasaOS/CasaOS-Gateway) | The front door: routing, HTTPS |
| [CasaOS-UserService](https://github.com/ReCasaOS/CasaOS-UserService) | Accounts and sessions |
| [CasaOS-MessageBus](https://github.com/ReCasaOS/CasaOS-MessageBus) | Events between the services |
| [CasaOS-LocalStorage](https://github.com/ReCasaOS/CasaOS-LocalStorage) | Disks, storage volumes, RAID |
| [CasaOS-VirtManagement](https://github.com/ReCasaOS/CasaOS-VirtManagement) | The optional `virt` module |
| [rclone](https://github.com/rclone/rclone) | The transport of backups and cloud drives |
| [restic](https://github.com/restic/restic) | The repositories of backups kept with restic |

The installer downloads every package from a ReCasaOS release. The App Store seed, the snapshot a new box needs for its store to be populated before the first refresh, is IceWhale's, mirrored into our release at release time and pinned by the digest of the copy we serve; nothing about the catalogue changes, AppManagement keeps polling IceWhale's live store feed and IceWhale keeps curating it. IceWhale's CasaOS-CLI is no longer installed: nothing in the distribution ever called it.

## How a release is made

Nothing is built on a workstation.

1. Each component is tagged and its own workflow publishes tarballs and, except the dashboard, a `checksums.txt`.
2. Those tags and commits are pinned in [`release/components.env`](release/components.env).
3. This repository is tagged. Its workflow checks out the six components at the pinned commits, packages their setup scripts as the compatibility overlay, fetches the published digest of every package that has one, mirrors the App Store seed, computes the digest of the dashboard and of the mirrored seed from the packages themselves and of the uninstall script it ships, writes every tag and digest into `install.sh`, and publishes the result. It refuses to produce an installer with a placeholder left unfilled, and to build a module catalogue for a release whose core is older than the first one that has `casaos module`, or that does not read the catalogue it is built with when it is built and run.
4. The [documentation](https://docs.recasaos.org) follows: a feature that ships or changes updates its page in [ReCasaOS/docs](https://github.com/ReCasaOS/docs), and the release named in its banner moves to the new one. The release's CHANGELOG section says what it did to the docs in a line `Docs: ReCasaOS/docs#N` (or `Docs: none, …` when no reader sees a difference); the pull request of a release branch is refused without it (`scripts/check-changelog-docs.sh`).

`scripts/build-release-bundle.sh` is step 3. It can be run locally: `WORKSPACE_ROOT` names the directory holding the six component checkouts at the pinned commits, `CHECKSUMS_BASE_URL` is where the six components' `checksums.txt` and the dashboard tarball are downloaded from, and `UPSTREAM_BASE_URL` is where the App Store seed tarball is downloaded from. Both default to GitHub; a `file://` URL pointing at a local tree laid out as `<repo>/releases/download/<tag>/` exercises the whole chain before any release exists.

## How it is developed

A large part of the code, the tests and the documentation of this distribution is written with an AI coding assistant. The maintainer runs the result on their own machines, decides what is merged and tags every release; nothing is published automatically.

Who or what wrote a line says little about whether it works, so what stands between a change and your machine does not depend on it:

- each release is installed from its published bundle and used end to end by CI, on amd64 and arm64;
- every package is verified against a SHA-256 digest before extraction, and the release workflow refuses to produce an installer with a placeholder left in it;
- the components' CI builds them and runs their tests.

If something in the code looks wrong, please [open an issue](https://github.com/ReCasaOS/CasaOS/issues): reading it is the review this project most needs.

## Uninstall

```bash
sudo casaos-uninstall
```

If optional modules are installed, the uninstaller first removes each one with `casaos module remove <name> --yes` and shows what it says; a module that cannot be removed is reported with the step and the reason, and the uninstall goes on. **What stays on purpose:** the packages the module needed and its data (for the virtual machines module, `/DATA/VM`). The uninstaller prints, at its end, the commands that purge them by hand, and does not run them.

## History

This distribution started from alvins82's v0.4.39. His release notes are kept here because his work is what made CasaOS installable again on current systems:

<details>
<summary>alvins82's fork changelog (v0.4.26 – v0.4.39)</summary>

- **2026-08-20 — [v0.4.39](https://github.com/alvins82/CasaOS-Install/releases/tag/v0.4.39):** No functional code changes; re-pins components to the commits merged into fork `main`: CasaOS LocalStorage `v0.4.28` (republish after [PR #10](https://github.com/alvins82/CasaOS-LocalStorage/pull/10) merge, byte-identical sources to v0.4.27) and CasaOS AppManagement `v0.4.19` at the merge commit (first tagged release of the AppManagement fork). Core packages and the v0.4.39 overlay are republished.
- **2026-08-20 — [v0.4.38](https://github.com/alvins82/CasaOS-Install/releases/tag/v0.4.38):** Supersedes v0.4.37 by fixing a crash loop found in the first reboot test: the AppManagement recovery sweep called `SetStatus` with a cron context carrying no event properties, panicking on a nil map. Bumps CasaOS AppManagement to `v0.4.19` (commit `bd428f9`), which attaches event properties in the sweep and adds a defensive guard in `SetStatus`. Core packages are republished unchanged.
- **2026-08-20 — [v0.4.37](https://github.com/alvins82/CasaOS-Install/releases/tag/v0.4.37):** Published the full fork bundle with CasaOS LocalStorage `v0.4.27`, which restores all persisted merge mounts during the before-docker init step, and AppManagement `v0.4.18`, which starts apps that were abandoned because storage was not ready at boot while respecting apps the user stopped. Core packages are republished unchanged from v0.4.36.
- **2026-08-20 — [v0.4.36](https://github.com/alvins82/CasaOS-Install/releases/tag/v0.4.36):** Published the full fork bundle with CasaOS LocalStorage `v0.4.26`, which keeps restoring merge mounts until their source disks appear, fails loudly with the offending entries when a merge mount point is not empty, and surfaces the last restore failure in the merge status endpoint. Core and AppManagement packages are republished unchanged from v0.4.35.
- **2026-08-15 — [v0.4.35](https://github.com/alvins82/CasaOS-Install/releases/tag/v0.4.35):** Supersedes v0.4.34 with exact 64-character SHA-256 values for every architecture, including the amd64 and arm/v7 AppManagement packages.
- **2026-08-15 — [v0.4.34](https://github.com/alvins82/CasaOS-Install/releases/tag/v0.4.34):** Corrected the SHA-256 values used to verify the fork packages and republished the compatibility overlay with the matching release marker. This fixes upgrades that stopped during package verification after v0.4.33.
- **2026-08-15 — [v0.4.33](https://github.com/alvins82/CasaOS-Install/releases/tag/v0.4.33):** Published the full fork bundle with CasaOS core `v0.4.28` and CasaOS UI `v0.4.30`. It fixes shutdown and restart handling by using explicit systemd power actions, keeping the UI from reloading after shutdown, and surfacing power-command failures. PRs: [CasaOS #26](https://github.com/alvins82/CasaOS/pull/26), [CasaOS-UI #15](https://github.com/alvins82/CasaOS-UI/pull/15).
- **2026-08-14 — [v0.4.32](https://github.com/alvins82/CasaOS-Install/releases/tag/v0.4.32):** Published the full fork bundle with CasaOS LocalStorage `v0.4.25`, which restores persisted mergerfs mounts before creating default `/DATA` directories so updates and restarts retain the configured merged storage. PR: [CasaOS-LocalStorage #9](https://github.com/alvins82/CasaOS-LocalStorage/pull/9).
- **2026-08-14 — [v0.4.31](https://github.com/alvins82/CasaOS-Install/releases/tag/v0.4.31):** Published the full fork bundle with CasaOS core `v0.4.27`, CasaOS UI `v0.4.29`, and CasaOS LocalStorage `v0.4.24`. It adds host-level SMB zeroconf discovery through mDNS/DNS-SD and Windows Web Service Discovery, with optional Avahi/wsdd dependencies handled without blocking installation or upgrades.
- **2026-08-13 — [v0.4.30](https://github.com/alvins82/CasaOS-Install/releases/tag/v0.4.30):** Published the full fork bundle with CasaOS core `v0.4.26`, CasaOS UI `v0.4.29`, and CasaOS LocalStorage `v0.4.24`. It creates missing `Documents`, `Downloads`, `Gallery`, and `Media` directories in external merged storage while preserving system `AppData` behavior. PR: [CasaOS-LocalStorage #7](https://github.com/alvins82/CasaOS-LocalStorage/pull/7).
- **2026-08-13 — [v0.4.29](https://github.com/alvins82/CasaOS-Install/releases/tag/v0.4.29):** Published the full fork bundle with CasaOS core `v0.4.26`, CasaOS UI `v0.4.29`, and CasaOS LocalStorage `v0.4.23`. It includes the Files App Store-style dialog, one-surface dashboard scrolling, corrected hidden-files icons, storage-volume rename controls, and the matching LocalStorage rename API. PRs: [CasaOS #21](https://github.com/alvins82/CasaOS/pull/21), [CasaOS-UI #11](https://github.com/alvins82/CasaOS-UI/pull/11), [CasaOS-UI #12](https://github.com/alvins82/CasaOS-UI/pull/12), [CasaOS-UI #13](https://github.com/alvins82/CasaOS-UI/pull/13), [CasaOS-UI #14](https://github.com/alvins82/CasaOS-UI/pull/14), [CasaOS-LocalStorage #6](https://github.com/alvins82/CasaOS-LocalStorage/pull/6).
- **2026-08-13 — [v0.4.26](https://github.com/alvins82/CasaOS-Install/releases/tag/v0.4.26):** Added in-dashboard system package updates, accurate nested filesystem usage and disk ownership, and the persistent widget search setting. This bundle pins CasaOS core `v0.4.25`, CasaOS UI `v0.4.28`, and CasaOS LocalStorage `v0.4.22`. PRs: [CasaOS #16](https://github.com/alvins82/CasaOS/pull/16), [CasaOS #17](https://github.com/alvins82/CasaOS/pull/17), [CasaOS #18](https://github.com/alvins82/CasaOS/pull/18), [CasaOS #19](https://github.com/alvins82/CasaOS/pull/19), [CasaOS #20](https://github.com/alvins82/CasaOS/pull/20), [CasaOS-UI #8](https://github.com/alvins82/CasaOS-UI/pull/8), [CasaOS-UI #9](https://github.com/alvins82/CasaOS-UI/pull/9), [CasaOS-UI #10](https://github.com/alvins82/CasaOS-UI/pull/10), [CasaOS-LocalStorage #5](https://github.com/alvins82/CasaOS-LocalStorage/pull/5).

</details>

## Licence

The CasaOS components are published under the Apache License 2.0 and keep their upstream copyright notices. The dashboard repository has never carried a licence file of its own; it is distributed here as part of CasaOS releases, as upstream distributed it.
