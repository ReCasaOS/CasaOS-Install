# Changelog

All notable changes to the CasaOS fork installer are documented here.

## [0.5.370] - 2027-01-02

Components: CasaOS-UI `v0.4.373` (was `v0.4.372`), module `virt` `v0.2.12` (was `v0.2.11`). The others as in v0.5.369.

Docs: none, no page describes these messages.

### Changed

- **The warning before a new major version of Docker reads better** ([ReCasaOS/CasaOS-UI#551](https://github.com/ReCasaOS/CasaOS-UI/pull/551)). Thanks to BILLYBOBERTJOE for the report. Read quickly, it seemed to say that the apps would not start after the update; it is about going back to the previous version.

### Fixed

- **A virtual machine on a network card or a bridge no longer needs the VMs' own network** ([ReCasaOS/CasaOS-VirtManagement#28](https://github.com/ReCasaOS/CasaOS-VirtManagement/pull/28), from [ReCasaOS/CasaOS-VirtManagement#27](https://github.com/ReCasaOS/CasaOS-VirtManagement/issues/27)). Thanks to [@Borrower543](https://github.com/Borrower543) for the report. When another service of the box held the DHCP port, no virtual machine could be created, whatever its network. Only the NAT mode needs that port now, and it says what is wrong; once the port is free, starting the machine is enough. It comes with the update of the Virtual Machines module.
- **No more alert for the failed backup of an app you removed** ([ReCasaOS/CasaOS-UI#552](https://github.com/ReCasaOS/CasaOS-UI/pull/552), from [ReCasaOS/CasaOS#413](https://github.com/ReCasaOS/CasaOS/issues/413)). Thanks to [@NJ-MICHAEL](https://github.com/NJ-MICHAEL) for the report. "Needs attention", the Backups card and the bell of the Desktop mode leave it out; the history keeps it. An account that is not an administrator still sees it.

## [0.5.369] - 2027-01-02

Components: CasaOS-UI `v0.4.372` (was `v0.4.371`). The others as in v0.5.368.

Docs: ReCasaOS/docs#63.

Latest since 2027-01-02, install check passed (run 53269654475).

### Added

- **The apps that take the most, under the Processor and Memory cards** ([ReCasaOS/CasaOS-UI#550](https://github.com/ReCasaOS/CasaOS-UI/pull/550)). Thanks to Bound for the report. The new dashboard's cards get an "Apps" button that unfolds the eight apps using the most processor or memory, as the classic widget already did. Not on the compact tiles of a phone.

## [0.5.368] - 2027-01-02

Components: CasaOS `v0.4.189` (was `v0.4.188`), CasaOS-UI `v0.4.371` (was `v0.4.370`), CasaOS-Gateway `v0.4.56` (was `v0.4.55`). The others as in v0.5.367.

Docs: ReCasaOS/docs#62.

Latest since 2027-01-02, install check passed (run 53243496887).

### Added

- **Files plays videos the browser cannot decode** ([ReCasaOS/CasaOS#429](https://github.com/ReCasaOS/CasaOS/pull/429), [ReCasaOS/CasaOS-UI#543](https://github.com/ReCasaOS/CasaOS-UI/pull/543), [ReCasaOS/CasaOS-Gateway#47](https://github.com/ReCasaOS/CasaOS-Gateway/pull/47)). Thanks to [@Vinz2168](https://github.com/Vinz2168). An H.265 recording of a camera or a phone opened on a black picture, often with its sound. The box now converts it while it plays, on the graphics card when it can (VAAPI), else on the processor, two videos at a time and 1080p at most; nothing is written to the disk. It needs ffmpeg 6 or later on the box, which the installer does not add: without it, the player says so and offers the download. The ffmpeg of Debian 12 and Ubuntu 22.04 is older.
- **The apps of every fleet box on the master's home page** ([ReCasaOS/CasaOS-UI#541](https://github.com/ReCasaOS/CasaOS-UI/pull/541), from [ReCasaOS/CasaOS#425](https://github.com/ReCasaOS/CasaOS/issues/425)). Thanks to [@LyWilson](https://github.com/LyWilson). Settings, Display, "Show the apps of every fleet box", off by default: one section per other box, with its apps and virtual machines and their state. An app opens at its box's address. Not in Desktop mode.

### Fixed

- **A finished upload no longer stays "waiting"** ([ReCasaOS/CasaOS-UI#548](https://github.com/ReCasaOS/CasaOS-UI/pull/548), from [ReCasaOS/CasaOS#431](https://github.com/ReCasaOS/CasaOS/issues/431)). Thanks to BILLYBOBERTJOE for the report and to [@metisro](https://github.com/metisro) for confirming it. The row of a small file missed the news of its own upload.
- **"Show other Docker container app(s)" is back in Settings, Display, and works** ([ReCasaOS/CasaOS-UI#549](https://github.com/ReCasaOS/CasaOS-UI/pull/549)). The switch never showed and its saved value was not read. An account that had turned it off stops seeing these containers on its dashboard; the switch brings them back.

## [0.5.367] - 2027-01-01

Components: CasaOS-UI `v0.4.370` (was `v0.4.369`). The others as in v0.5.366.

Docs: ReCasaOS/docs#61.

Latest since 2027-01-01, install check passed (run 53205309500).

### Changed

- **The system support badge shows only in the last 12 months** ([ReCasaOS/CasaOS-UI#547](https://github.com/ReCasaOS/CasaOS-UI/pull/547)). Before that, the same window opens from Settings, System, Operating system. "Ends soon" and "ended" show as before.

## [0.5.366] - 2027-01-01

Components: CasaOS `v0.4.188` (was `v0.4.187`), CasaOS-UI `v0.4.369` (was `v0.4.368`). The others as in v0.5.365.

Docs: ReCasaOS/docs#60.

Latest since 2027-01-01, install check passed (run 53184658977).

### Added

- **An alert when the processor stays too hot** ([ReCasaOS/CasaOS#432](https://github.com/ReCasaOS/CasaOS/pull/432), [ReCasaOS/CasaOS-UI#546](https://github.com/ReCasaOS/CasaOS-UI/pull/546)). At or above 85 °C for 5 minutes by default, adjustable from 60 to 105 °C in the Alerts window.

### Fixed

- **Some Ryzen no longer show a processor temperature higher than the real one** ([ReCasaOS/CasaOS#432](https://github.com/ReCasaOS/CasaOS/pull/432)): the sensor's real figure (`Tdie`) is read before the offset one.

## [0.5.365] - 2027-01-01

Components: CasaOS-AppManagement `v0.4.188` (was `v0.4.187`). The others as in v0.5.364.

Docs: none, nothing to document.

Latest since 2027-01-01, install check passed (run 53145179859).

### Fixed

- **An update never goes behind the version the container runs** ([ReCasaOS/CasaOS-AppManagement#182](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/182)). Thanks to [@LyWilson](https://github.com/LyWilson). When another tool replaced a container with a newer image and left the compose file on the old version, a catalogue ahead of the file and behind the container counted as an update, and installing it put the app back. It is now refused, with the reason shown, by the update button, "Update all" and the night update. A tag that names a whole series (`6.4`, `15-alpine`) is not counted as behind a version of that series.

## [0.5.364] - 2026-12-31

Components: CasaOS-UI `v0.4.368` (was `v0.4.367`). The others as in v0.5.363.

Docs: none, nothing to document.

Latest since 2026-12-31, install check passed (run 52990181368).

## [0.5.363] - 2026-12-31

Components: CasaOS-AppManagement `v0.4.187` (was `v0.4.186`). The others as in v0.5.362.

Docs: none, nothing to document.

Latest since 2026-12-31, install check passed (run 52961984723).

### Fixed

- **An update no longer takes an older version from another app store** ([ReCasaOS/CasaOS-AppManagement#183](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/183), from [ReCasaOS/CasaOS#427](https://github.com/ReCasaOS/CasaOS/issues/427) and [ReCasaOS/CasaOS#430](https://github.com/ReCasaOS/CasaOS/issues/430)). Thanks to BILLYBOBERTJOE for the two reports. On a box with several app stores that publish the same app, each lookup answered with a store picked at random: an update could be checked against one store and written from another, which put Syncthing 2.1.7 back to 1.29.0, and the update badge, the update button and the app's page could disagree. The stores are now read in the order of the list, the first one that has the app answers everywhere, and an update never writes a version behind the installed one.

### Changed

- **A forced update no longer writes an older version** (same pull request). "Update anyway" after a scan block still updates; it is refused, with both versions named, when the store's version is behind the installed one or cannot be compared with it. Editing the tag in the app's settings stays possible.
- **A floating tag kept in the app's `.env`** (`TAG=latest`) stays in the file after an update, as a floating tag written in the compose file already did.

## [0.5.362] - 2026-12-30

Components: CasaOS-AppManagement `v0.4.186` (was `v0.4.185`). The others as in v0.5.361.

Docs: none, nothing to document.

Latest since 2026-12-30, install check passed (run 52818861180).

### Changed

- **The container statistics cost Docker less processor time** ([ReCasaOS/CasaOS-AppManagement#181](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/181)). Thanks to [@abbyck](https://github.com/abbyck). The statistics listed every container every 5 seconds, and with Docker's containerd image store that list is costly. The list is now made again when Docker reports a change, and at least once a minute; the figures are still read every 5 seconds. On the author's box (Celeron N3450, 12 containers) Docker's share of one core went from about 13 % to about 1 %; we did not measure it again. A box with Podman lists as before.

## [0.5.361] - 2026-12-30

Components: all as in v0.5.360.

Docs: none, nothing to document.

### Fixed

- **Moving Docker's data no longer stops on a missing `rsync`** ([ReCasaOS/CasaOS-Install#715](https://github.com/ReCasaOS/CasaOS-Install/pull/715)). The move copies with it, and the installer did not install it; an update now does.

## [0.5.360] - 2026-12-29

Components: CasaOS-AppManagement `v0.4.185` (was `v0.4.184`), CasaOS-UI `v0.4.367` (was `v0.4.366`). The others as in v0.5.359.

Docs: none, nothing to document.

Latest since 2026-12-29, install check passed (run 52583356647). A move of Docker's data to a dashboard drive, followed by a reboot, has not been tried on a real machine.

### Fixed

- **Docker's data can be moved to a drive added from the dashboard** ([ReCasaOS/CasaOS-AppManagement#180](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/180)). Such a drive has no line in `/etc/fstab`, so the move refused it. The move now writes that line (`nofail`, by UUID), and takes it back when the move is undone or the data moves back.
- **Docker's data can also go under `/mnt`** ([ReCasaOS/CasaOS-UI#540](https://github.com/ReCasaOS/CasaOS-UI/pull/540)).

## [0.5.359] - 2026-12-29

Components: CasaOS-UI `v0.4.366` (was `v0.4.365`). The others as in v0.5.358.

Docs: none, nothing to document.

Latest since 2026-12-29, install check passed (run 52487118960).

### Fixed

- **On a phone, the account window can be closed and a Settings row no longer overlaps its options** ([ReCasaOS/CasaOS-UI#539](https://github.com/ReCasaOS/CasaOS-UI/pull/539), from [ReCasaOS/CasaOS#420](https://github.com/ReCasaOS/CasaOS/issues/420)). Thanks to [@Akj511](https://github.com/Akj511) for the report. The account window, which fills a small screen, has a Close button like Settings. In Settings, a row whose name and choices do not fit on one line puts the choices on the next line. After Close, the focus goes back to the button that opened the window.

## [0.5.358] - 2026-12-28

Components: CasaOS-AppManagement `v0.4.184` (was `v0.4.183`). The others as in v0.5.357.

Docs: none, nothing to document.

### Fixed

- **"Restore…" on a destination with a restic repository reads its snapshots once** ([ReCasaOS/CasaOS-AppManagement#179](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/179), from [ReCasaOS/CasaOS#421](https://github.com/ReCasaOS/CasaOS/issues/421)). Thanks to [@M4lmostoso](https://github.com/M4lmostoso) for the report and its cause. The list of what a destination holds read the repository's snapshots once, then once more per app, so on a slow remote with about ten apps it passed the interface's 60 seconds. The snapshots are now read once for the whole list.

install check: passed (run 52433727979)

## [0.5.357] - 2026-12-27

Components: CasaOS-UI `v0.4.365` (was `v0.4.364`). The others as in v0.5.356.

Docs: none, nothing to document.

### Fixed

- **On a phone, Settings can be closed, windows scroll to their end and a long press opens the app menu** ([ReCasaOS/CasaOS-UI#538](https://github.com/ReCasaOS/CasaOS-UI/pull/538), from [ReCasaOS/CasaOS#420](https://github.com/ReCasaOS/CasaOS/issues/420)). Settings, which fills a small screen, has a Close button. A window is no taller than the visible part of the screen, so its last lines are no longer under the browser's bar. A long press on an app opens its menu on the three dashboards, and does not open the app when the finger lifts. The close icons of the update and network windows are buttons with a name.

install check: passed (run 52264280325)

## [0.5.356] - 2026-12-27

Components: CasaOS-LocalStorage `v0.4.90` (was `v0.4.89`). The others as in v0.5.355.

Docs: none, the FAQ's list of failure causes follows.

### Added

- **The health of an eMMC** ([ReCasaOS/CasaOS-LocalStorage#71](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/71)). Thanks to [@abbyck](https://github.com/abbyck). smartctl has no eMMC support, so an eMMC, the system disk of many small boxes, had no health in the drive list. Its wear is now read from the kernel: it is failed when its reserved blocks are at the urgent step, and `GET /v1/disks/health` gives the steps as `emmc_pre_eol` (1 to 3) and `emmc_life_time` (1 to 11). An SD card, or an eMMC that does not tell its state, is as before. The alerts do not read the two new fields yet.

### Changed

- **The install waits for the package manager before the dependencies** ([#708](https://github.com/ReCasaOS/CasaOS-Install/pull/708)), as it already did before Docker: on a machine just started, another package manager holds dpkg's lock.
- **A failed install names more of apt's errors** ([#708](https://github.com/ReCasaOS/CasaOS-Install/pull/708)): `dpkg_error` (a package's install script failed), `hash_mismatch` (a downloaded package does not match the repository's lists) and `mirror_unreachable` (a repository did not answer), each with what to do about it. `apt_dependencies` also knows the words of apt 3, and `disk_full` apt's own check of the room left.

install check: passed (run 52150374450)

## [0.5.355] - 2026-12-27

Components: CasaOS `v0.4.187` (was `v0.4.186`), CasaOS-UI `v0.4.364` (was `v0.4.363`). The others as in v0.5.354.

Docs: none, the page on links in Files follows.

### Changed

- **Files: the owner's operations go through the same pinned-folder path as the accounts'** ([ReCasaOS/CasaOS#414](https://github.com/ReCasaOS/CasaOS/pull/414), [#415](https://github.com/ReCasaOS/CasaOS/pull/415), [#417](https://github.com/ReCasaOS/CasaOS/pull/417), [ReCasaOS/CasaOS-UI#537](https://github.com/ReCasaOS/CasaOS-UI/pull/537)). A new folder, a new file, a rename, the editor's save, uploads, delete, extract, compress, copy and move open the folder they change and work inside it. A path that goes through a symbolic link is refused, and Files says so: "This path goes through a link that Files does not follow. Open the real folder instead." The links a box needs are declared in `casaos.conf`, under `[file] TrustedLinks` (comma-separated): each sits directly in `/` or `/DATA` and belongs to root. At the first start after the update the list is filled once with the root-owned links found at `/DATA`; a list emptied by hand stays empty.
- **Copies write each file under a temporary name first** ([ReCasaOS/CasaOS#416](https://github.com/ReCasaOS/CasaOS/pull/416), [#417](https://github.com/ReCasaOS/CasaOS/pull/417)). A file is renamed over its final name once whole, so a cancelled copy leaves the file that was there as it was, and what is copied is written to the disk once per copied item, before a move to another disk removes its source. A single file's progress shows once it is whole.
- **What a copy keeps and skips.** Files and folders keep their permission bits only, without setuid, setgid or sticky. Inside a copied folder, a link is copied as the file it points to only when that file stays in the folder holding the copied item and the link is not written from `/`; other links, and links to folders, are skipped and listed at the end of the copy. With "skip", a folder already at the destination is left as it is.
- **The editor saves a file that is a link only when it points to a file of the same folder**, and a delete does not go into a folder that sits on another disk than the folder it is in.
- The logs window of a fleet service follows the light theme ([ReCasaOS/CasaOS-UI#536](https://github.com/ReCasaOS/CasaOS-UI/pull/536)).

install check: passed (run 52117096473)

## [0.5.354] - 2026-12-26

Components: CasaOS `v0.4.186` (was `v0.4.185`), CasaOS-UI `v0.4.363` (was `v0.4.362`). The others as in v0.5.353.

Docs: ReCasaOS/docs#59 (the owner of the files Files writes, and the other pages of the recent features).

### Fixed

- **The owner chosen for Files also goes to replaced files and to archives** ([ReCasaOS/CasaOS#410](https://github.com/ReCasaOS/CasaOS/pull/410)). With an owner chosen in **Settings > System**, a file replaced by an upload or by a copy went back to root, and what Extract and Compress wrote took the owner of the folder. They now get the chosen owner, like any new file, and a copied file keeps its special mode bits. With no owner chosen, nothing changes.
- **A PDF in Chinese, Japanese or Korean opens on a box without internet** ([ReCasaOS/CasaOS-UI#535](https://github.com/ReCasaOS/CasaOS-UI/pull/535)). The preview fetched its character tables from a public server; they now come with the dashboard.

### Changed

- A development dependency of the dashboard is updated ([ReCasaOS/CasaOS-UI#534](https://github.com/ReCasaOS/CasaOS-UI/pull/534)), and two tests of the fleet no longer fail at random ([ReCasaOS/CasaOS#409](https://github.com/ReCasaOS/CasaOS/pull/409)).

install check: passed (run 52017050941)

## [0.5.353] - 2026-12-26

Components: CasaOS-UI `v0.4.362` (was `v0.4.361`). The others as in v0.5.352.

Docs: none yet.

### Fixed

- **A PDF opens in the Files preview** ([ReCasaOS/CasaOS#408](https://github.com/ReCasaOS/CasaOS/issues/408), [ReCasaOS/CasaOS-UI#530](https://github.com/ReCasaOS/CasaOS-UI/pull/530)). The preview showed the file name and the Download button over a blank area, with no error: the viewer was drawn 0 px wide. Thanks to @Kiainigenk.
- **A PDF that cannot be read says so** ([ReCasaOS/CasaOS-UI#532](https://github.com/ReCasaOS/CasaOS-UI/pull/532)). The preview kept spinning; it now stops and shows that the preview could not be loaded.
- **The CPU limit of a cluster service reads "1 core"** ([ReCasaOS/CasaOS-UI#533](https://github.com/ReCasaOS/CasaOS-UI/pull/533)). It read "1 cores", and French kept the decimal point.
- **The online demo knows the owner-of-files setting** ([ReCasaOS/CasaOS-UI#531](https://github.com/ReCasaOS/CasaOS-UI/pull/531)).

install check: passed (run 51983281978)

## [0.5.352] - 2026-12-26

Components: CasaOS `v0.4.185` (was `v0.4.184`), CasaOS-UserService `v0.4.51` (was `v0.4.50`), CasaOS-UI `v0.4.361` (was `v0.4.360`). The others as in v0.5.351.

Docs: none yet.

### Added

- **Choose the owner of the files that Files writes** ([ReCasaOS/CasaOS#407](https://github.com/ReCasaOS/CasaOS/pull/407), [ReCasaOS/CasaOS-UI#529](https://github.com/ReCasaOS/CasaOS-UI/pull/529)). Files wrote everything as root, so an app running as another user (PUID 1000, for example) could not change what was uploaded or copied. **Settings > System** has a new row, **Owner of files written by Files**, for the owner account: root (the default, nothing changes), an account of the box, or a user and group ID. From then on, the files and folders that Files uploads, creates and copies get that owner. Files already there keep theirs, and a drive that keeps no owners (FAT, exFAT, NTFS, a network share) is left as it is.

### Fixed

- **The memory figure counts shared memory** ([ReCasaOS/CasaOS#404](https://github.com/ReCasaOS/CasaOS/issues/404)). The dashboard, the memory chart and the high-memory alert left out shared memory (the RAM of virtual machines, tmpfs), so a box could look almost idle while it was nearly full. Used memory is now the total minus what is available, as `free` shows it. Thanks to @txustas.
- **A sign-in from an IPv6 link-local address keeps its own address** ([ReCasaOS/CasaOS-UserService#35](https://github.com/ReCasaOS/CasaOS-UserService/pull/35)). Thanks to @Rafael-Dagostim.

install check: passed (run 51943184229)

## [0.5.351] - 2026-12-26

Components: CasaOS `v0.4.184` (was `v0.4.183`), CasaOS-LocalStorage `v0.4.89` (was `v0.4.88`), CasaOS-UI `v0.4.360` (was `v0.4.359`). The others as in v0.5.350.

Docs: none yet.

### Changed

- **The Fleet page as cards with tiles** ([ReCasaOS/CasaOS-UI#528](https://github.com/ReCasaOS/CasaOS-UI/pull/528), [ReCasaOS/CasaOS#403](https://github.com/ReCasaOS/CasaOS/pull/403)). On the master, each box is a card with its CPU and a curve over 15 minutes, memory, disk and network. In **Containers**, an app opens on its CPU, memory, published ports and how long it has run, read from its box at that moment; a box not yet updated says to update it first. Virtual machines, updates, backups, the cluster, its services and the journal take the same cards, and a box with a failed backup or a service with a failed task arrives open, in a red frame.

### Fixed

- **A drive formatted whole takes its volume label as its name** ([ReCasaOS/CasaOS#354](https://github.com/ReCasaOS/CasaOS/issues/354)). A drive whose filesystem is written on the whole drive, with no partition table, had no label in the list of drives, so the dashboard showed its model. Thanks to @Akj511.

install check: passed (run 51911458554)

## [0.5.350] - 2026-12-25

Components: CasaOS-UI `v0.4.359` (was `v0.4.358`). The others as in v0.5.349.

Docs: none yet.

### Fixed

- **The update window keeps saying what the download servers answered** ([ReCasaOS/CasaOS#317](https://github.com/ReCasaOS/CasaOS/issues/317)). The line about the download servers disappeared as soon as the update started, and showed nothing when the check itself could not be done. It now stays above the log while the update runs, and a check that could not be done says so, with **Check again**. Thanks to @Akj511.

install check: passed (run 51833966648)

## [0.5.349] - 2026-12-25

Components: CasaOS `v0.4.183` (was `v0.4.182`), CasaOS-AppManagement `v0.4.183` (was `v0.4.182`), CasaOS-Gateway `v0.4.55` (was `v0.4.54`), CasaOS-LocalStorage `v0.4.88` (was `v0.4.87`), CasaOS-UI `v0.4.358` (was `v0.4.357`). The others as in v0.5.348.

Docs: none yet.

### Added

- **A cluster of the fleet's boxes (Docker Swarm), optional** ([ReCasaOS/CasaOS#400](https://github.com/ReCasaOS/CasaOS/pull/400), [ReCasaOS/CasaOS-UI#524](https://github.com/ReCasaOS/CasaOS-UI/pull/524)). On the master, the **Fleet** page has a new **Cluster** card. Off by default. Turned on, it uses the fleet's own address, or a local address of the box for boxes on one network. A box joins only after its owner accepted it on the box itself. The card shows each node with its state, role and Docker version, and lets the owner add or remove a box, edit labels and choose the managers. It has run against a test engine only, not yet on a real cluster.
- **Services and stacks on the cluster** ([ReCasaOS/CasaOS-AppManagement#177](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/177), [ReCasaOS/CasaOS-UI#525](https://github.com/ReCasaOS/CasaOS-UI/pull/525)). While the cluster is on, a **Services** section under the card creates a service from an image (replicas, ports, variables, the boxes it may run on), changes it, rolls it back and removes it, and deploys a stack from a Compose file. Each service shows its tasks, box by box. The owner only.
- **Health check, limits, logs and rebalance for a service** ([ReCasaOS/CasaOS-AppManagement#178](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/178), [ReCasaOS/CasaOS-UI#526](https://github.com/ReCasaOS/CasaOS-UI/pull/526)). A service can have a health check, a memory limit and a CPU limit. A new service starts the new task before it stops the old one and goes back by itself when the update fails; with a port published on its box only, the old task stops first. **Logs** shows the last lines of every task with the box they come from, and **Rebalance** places the tasks again on the boxes the cluster has now.
- **Recreate an app from its files** ([ReCasaOS/CasaOS#398](https://github.com/ReCasaOS/CasaOS/issues/398)). The menu of a Compose app has **Recreate** under Restart, with **Recreate all** for a group and the same action in Desktop mode. It asks first, then makes the app's containers again from its Compose file and `.env` as they are on disk, so a change made outside the dashboard is applied. Volumes, folders and images are kept and no image is pulled. Thanks to @Akj511.
- **Name a drive** ([ReCasaOS/CasaOS#354](https://github.com/ReCasaOS/CasaOS/issues/354)). A drive now shows the name you type, else its volume label, else its model. A pencil beside each drive in the **Drives shown** lists sets the name, up to 32 characters. It is kept per account and is display only: nothing is written on the disk, and where a drive is formatted the real device stays visible. Thanks to @Akj511.

install check: passed (run 51816755694)

## [0.5.348] - 2026-12-24

Components: CasaOS `v0.4.182` (was `v0.4.181`). The others as in v0.5.347.

Docs: none yet.

v0.5.347 stayed a pre-release: its install check failed on the automatic update. This release carries everything it added.

### Fixed

- **The check of the download servers follows the installer the box really downloads** ([ReCasaOS/CasaOS#397](https://github.com/ReCasaOS/CasaOS/pull/397)). With an installer address set in the box's configuration, the check still read the files of the release on GitHub, could judge the network out of reach and put the night's update off. It now checks that installer alone. With the release's own installer nothing changes.

install check: passed (run 51636832383)

## [0.5.347] - 2026-12-24

Components: CasaOS `v0.4.181` (was `v0.4.180`), CasaOS-AppManagement `v0.4.182` (was `v0.4.181`), CasaOS-Gateway `v0.4.54` (was `v0.4.53`), CasaOS-UI `v0.4.357` (was `v0.4.356`). The others as in v0.5.346.

Docs: none yet.

### Added

- **Back up files and folders of the box, outside the apps** ([ReCasaOS/CasaOS#309](https://github.com/ReCasaOS/CasaOS/issues/309)). **Backups** has a new **System files** tab: the owner lists full paths, such as `/etc/fstab` or a folder of systemd units, and backs them up now or on a schedule, to any destination. They are filed apart from the box's own backup, up to 1 GiB together. The apps' data, the accounts' password files, the box's own data folder, the containers' storage and anything reached through a symbolic link are refused; choose the files or folders you need, not `/etc` whole.
- **Put those files back, aside or in place** ([ReCasaOS/CasaOS#309](https://github.com/ReCasaOS/CasaOS/issues/309)). From a backup of the system files, tick what to put back. By default it goes into a new folder under `/var/lib/casaos/restored`, readable by root only, and nothing on the box is written over. **Put back in place** writes over the live file, only where the list still names it; a folder goes back in place only where there is none now. A button empties what was put aside. Thanks to @NJ-MICHAEL.
- **The update window checks the download servers first** ([ReCasaOS/CasaOS#317](https://github.com/ReCasaOS/CasaOS/issues/317)). When it opens, it says whether the servers the update downloads from answer, and how fast: fine, slow or out of reach, with **Check again**. The update can always be started anyway. Thanks to @Akj511.
- **The SHA-256 of a file, from its menu in Files** ([ReCasaOS/CasaOS#325](https://github.com/ReCasaOS/CasaOS/issues/325)). **Checksum** computes it on the box and shows it with a copy button, to compare with the one a download page gives. Thanks to @Akj511.
- **Choose which drives the dashboard shows** ([ReCasaOS/CasaOS#354](https://github.com/ReCasaOS/CasaOS/issues/354)). The home layout window and, in Desktop mode, the **This box** panel have a **Drives shown** list: an unticked drive leaves the health strip, the cards, the widgets and the performance page. Nothing changes on the drive itself. In Desktop mode the network card can be chosen from the same panel and from the performance page. Thanks to @Akj511.

### Changed

- **A night update waits when the download servers are slow or out of reach** ([ReCasaOS/CasaOS#317](https://github.com/ReCasaOS/CasaOS/issues/317)). The automatic update checks them before it starts and leaves the box as it is that night when they answer too slowly or not at all. The third night in a row, an alert says so. The **Update** button is not held back.

## [0.5.346] - 2026-12-24

Components: CasaOS-AppManagement `v0.4.181` (was `v0.4.180`), CasaOS-UI `v0.4.356` (was `v0.4.355`). The others as in v0.5.345.

Docs: ReCasaOS/docs#57 (the dashboard on a phone's home screen), not merged yet. None yet for the NVIDIA card.

### Added

- **Choose which NVIDIA card an app gets** ([ReCasaOS/CasaOS-AppManagement#173](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/173), [ReCasaOS/CasaOS-UI#513](https://github.com/ReCasaOS/CasaOS-UI/pull/513)). On a box with several NVIDIA cards, **Use the GPU** gave an app all of them. The app's settings, under **Resources**, now have an **NVIDIA card** list: all the cards, as before, or one. The list shows only when Docker on the box can give each card alone. If the chosen card is no longer on the box, or Docker cannot give it alone, the app starts without an NVIDIA card and the settings say so. An app whose file asks for NVIDIA itself keeps its own request. Asked on Discord.
- **Back up the box from the update window** ([ReCasaOS/CasaOS#321](https://github.com/ReCasaOS/CasaOS/issues/321)). When a backup destination exists, the window that offers a ReCasaOS update has a **Back up this box now** button. It asks before it starts, because the services that hold the box's files stop for the copy, and it never starts or blocks the update. Thanks to @Akj511.
- **Put an app on the desktop, or take it off, from Start and the taskbar** ([ReCasaOS/CasaOS#384](https://github.com/ReCasaOS/CasaOS/issues/384)). In Desktop mode, an app's menu there has **Add to the desktop** or **Remove from desktop**. Removing the icon does not uninstall the app or unpin it from Start.

### Changed

- **The dashboard can be added to a phone's home screen from any address** ([ReCasaOS/CasaOS-UI#516](https://github.com/ReCasaOS/CasaOS-UI/pull/516)): the box's IP address, a port, your own domain or the relay. It then opens without the browser's bars. It does not work offline.

install check: passed (run 51582702047)

## [0.5.345] - 2026-12-23

Components: CasaOS-UserService `v0.4.50` (was `v0.4.49`), CasaOS-UI `v0.4.355` (was `v0.4.354`). The others as in v0.5.344.

Docs: none yet.

### Added

- **Keep me signed in on this device** ([ReCasaOS/CasaOS#394](https://github.com/ReCasaOS/CasaOS/issues/394)). The login page has a new box, ticked as before. Untick it on a computer that is not yours: the session then lives in that tab only, closing the tab or the window ends it, and the box forgets it after 12 hours without use instead of seven days. A reload keeps the session. Password, passkey, 2FA and recovery code sign-ins all follow the box. Thanks to @trolles.
- **End the session when the browser closes, for the whole box** ([ReCasaOS/CasaOS#394](https://github.com/ReCasaOS/CasaOS/issues/394)). An admin can turn it on in **Settings → System**: the login page no longer offers to stay signed in, and every new session ends with the browser and after 12 hours without use. Sessions already open when it is turned on are not affected; **Sign out everywhere else**, in the Account menu, ends those of an account.

### Changed

- **A failed install or update names its cause in the anonymous statistics** ([ReCasaOS/CasaOS-Install#693](https://github.com/ReCasaOS/CasaOS-Install/pull/693)). Nearly every step that can stop the installer now says why in one word (not enough memory, a full disk, a package that could not be found, a machine restarted during the update...), never a path, a host name or an error's text. Several steps said nothing until now.

### Fixed

- **The memory check no longer needs `free`.** On a minimal system without the procps package, the installer read no memory at all and stopped; it now reads `/proc/meminfo`.
- **The downloaded packages are removed at the end of an install.** They stayed in the temporary folder until the next run, where they counted against that run's disk check.
- **A late answer no longer brings a session back after a sign-out.** An account change (password, 2FA, passkey) answered after the person had signed out could write its session back in the browser.

install check: passed (run 51449658478)

## [0.5.344] - 2026-12-22

Components: CasaOS `v0.4.180` (was `v0.4.179`), CasaOS-UI `v0.4.354` (was `v0.4.353`). The others as in v0.5.343.

Docs: ReCasaOS/docs#55 and ReCasaOS/docs#56 (a fixed IP address, ifupdown included), not merged yet.

### Added

- **Fixed IP address: a card that ifupdown manages can be changed too** ([ReCasaOS/CasaOS#387](https://github.com/ReCasaOS/CasaOS/issues/387)). Until now **Settings → System → Access → IP address** only changed a card held by netplan or NetworkManager. It now also changes a card set in `/etc/network/interfaces`, as on a Debian server installed from the ISO. The change is the same trial of two minutes, and the old setting comes back by itself if nobody keeps the new one, a restart of the box included. Only the card's own lines are rewritten in the file; the rest stays as it is. If the old setting comes back, the file is put back as it was before the trial; what someone wrote in it during those two minutes is kept aside in a copy. The card is off for a few seconds during the change.
- A card is left alone, with the reason on screen, when its setting is more than the form can keep: ifupdown2 or ifupdown-ng, a bridge, a bond or a VLAN on the card, commands in its stanza, a file that cloud-init writes, or DNS servers held by another tool such as systemd-resolved.

### Fixed

- **`casaos network apply` says what it waits for** when a change fails and the old setting is not back at the first try; it used to stay silent while it tried again.

install check: passed (run 51084649564)

## [0.5.343] - 2026-12-22

Components: CasaOS-AppManagement `v0.4.180` (was `v0.4.179`), CasaOS-UserService `v0.4.49` (was `v0.4.48`), CasaOS-UI `v0.4.353` (was `v0.4.352`). The others as in v0.5.342.

Docs: none.

### Fixed

- **Update every app: only the services whose image moved are listed** ([ReCasaOS/CasaOS-AppManagement#170](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/170)). For an app with several services, the window listed every service as having "a newer image" as soon as one of them had, the ones built on the box included, which have no registry to compare with. It now names the services the last check found moved, and never a service built on the box. The list is right after the first image check made by this version; until then it shows every service the update pulls.

### Added

- **Devices of the box: `/dev/aipu` is in the list** ([ReCasaOS/CasaOS#315](https://github.com/ReCasaOS/CasaOS/issues/315)). **Add from the box**, in an app's Devices, now shows the NPU of boards such as the CIX P1. Thanks to @Akj511.

### Changed

- **The accounts service moves to echo v4.16.3** ([ReCasaOS/CasaOS#363](https://github.com/ReCasaOS/CasaOS/issues/363)), which fixes GO-2026-6872. The caller's address is now read by an explicit rule: a forwarded address counts only when the request comes from the box itself, as the gateway's do. Thanks to @Rafael-Dagostim.
- **The banner in the browser console spells ReCasaOS.**

install check: passed (run 51044048956)

## [0.5.342] - 2026-12-22

Components: CasaOS `v0.4.179` (was `v0.4.178`), CasaOS-LocalStorage `v0.4.87` (was `v0.4.86`), CasaOS-UI `v0.4.352` (was `v0.4.351`). The others as in v0.5.341.

Docs: none.

### Fixed

- **Fixed IP address: the confirm page says what happened when nobody keeps the new address** ([ReCasaOS/CasaOS#387](https://github.com/ReCasaOS/CasaOS/issues/387)). When the two minutes ran out, the page ended on "Nothing is waiting for confirmation here", or stayed on "Keep this setting?" with one second left. It now says that the time is up and that the box goes back to its old address; **Keep** clicked too late is answered the same way. Only the message was wrong: the box did go back. Seen while trying v0.5.341 in a real browser, in virtual machines.
- **Fixed IP address: the address field is named "IPv4 address"**. It read "Link URL", the words of another window, in every language; in French the card's line "En cours" now reads "Réglage actuel".
- **The folder of a drive that is gone no longer stays in `/DATA`** ([ReCasaOS/CasaOS#389](https://github.com/ReCasaOS/CasaOS/issues/389)). A USB drive or SD card unmounted by anything else than the dashboard (a shutdown, `umount` by hand) left its empty folder behind for good, on boxes whose drives mount in `/DATA` or `/media`. Such a folder is now removed within a minute or two, and the ones already left go the same way. Only an empty folder that holds nothing but the mount tool's own mark is removed, never one with files in it. Thanks to @Akj511.

install check: passed (run 50995001368)

## [0.5.341] - 2026-12-21

Components: CasaOS `v0.4.178` (was `v0.4.177`), CasaOS-Gateway `v0.4.53` (was `v0.4.52`), CasaOS-UI `v0.4.351` (was `v0.4.350`). The others as in v0.5.340.

Docs: none.

### Added

- **A fixed IP address from the dashboard** ([ReCasaOS/CasaOS#387](https://github.com/ReCasaOS/CasaOS/issues/387)). **Settings → System → Access → IP address** sets a wired card to a fixed IPv4 address (address, mask, gateway, DNS) or back to DHCP. The change is a trial of two minutes: the dashboard opens a confirm page at the new address, and unless **Keep** is clicked there the old setting comes back by itself, also after a restart in the middle. The address is refused when it sits inside a Docker or Tailscale range, or when another machine already answers for it; that last check is only possible for an address inside the network the card is on now, and the dashboard says so when it could not be made. It works on systems whose network is managed by netplan or NetworkManager (Ubuntu Server, Ubuntu Desktop, the Debian cloud images, Armbian, Raspberry Pi OS); on the others the card is shown with the reason it cannot be changed. `sudo casaos network` does the same from a shell. Wi-Fi, IPv6, VLANs and bonds are not covered. Thanks to @opentux-project for the request.

install check: passed (run 50898064270), all 21 install legs

## [0.5.340] - 2026-12-21

Components: CasaOS `v0.4.177` (was `v0.4.176`). The others as in v0.5.339.

Docs: ReCasaOS/docs#54 (Podman on Ubuntu 24.04).

### Added

- **Podman beside Docker on Ubuntu 24.04 too, experimental** ([ReCasaOS/CasaOS#328](https://github.com/ReCasaOS/CasaOS/issues/328)). **Add Podman** in **Settings → Docker and apps → Container engines**, `sudo casaos podman add` and the installer's `--podman` now also work on Ubuntu 24.04, which comes with Podman 4.9. Debian 13 or later and Ubuntu 26.04 or later work as before; Ubuntu's releases between the two LTS and Debian 12 are still refused. The install check gets an optional `Ubuntu 24.04 with Podman` leg. Thanks to @Akj511 for the request.

install check: passed (run 50803500087), all 22 legs, the new Ubuntu 24.04 with Podman one included

## [0.5.339] - 2026-12-21

Components: CasaOS-UI `v0.4.350` (was `v0.4.349`). The others as in v0.5.338.

Docs: none.

### Fixed

- **Desktop mode: an app that comes later gets its icon on the desktop** ([ReCasaOS/CasaOS#384](https://github.com/ReCasaOS/CasaOS/issues/384)). The desktop only placed the apps it found when it was first made: an app installed afterwards, a container started by hand or one imported was only in Start. Each new app or link now gets an icon, once; an icon you take off does not come back. A desktop saved before this version places nothing by itself: use **Add to the desktop** in the menu of the desktop's background for what is already missing. A container that ReCasaOS does not manage has **Import to CasaOS** in its menu. Thanks to @Akj511 for the report.
- **Desktop mode: the scrollbars follow the look of the desktop** ([ReCasaOS/CasaOS#342](https://github.com/ReCasaOS/CasaOS/issues/342)). The Start menu, the update window and other windows showed the browser's own grey bars, and the menu of Settings had a sideways bar it should not have. A long entry of that menu now goes on two lines. Thanks to @Akj511.

## [0.5.338] - 2026-12-21

Components: CasaOS-AppManagement `v0.4.179` (was `v0.4.178`), CasaOS-UI `v0.4.349` (was `v0.4.348`). The others as in v0.5.337.

Docs: none.

### Added

- **Stop the apps that use another one during its copy (CasaOS#365).** In **Settings → Backups → Schedules**, **Linked apps** says which apps to stop along with an app while it is copied, such as the apps that use a Redis. They stop before it and start again after it, once it is back. This holds for every backup that stops the app, whichever schedule or click starts it. An app that answers DNS is never stopped, and an app already busy is left running and named in the backup history.
- **The dashboard says why an app is off.** An app stopped for the copy of another reads **Stopped during the backup of** that app, and the backup history lists the apps it also stopped.

### Changed

- **Starting an app during its copy is refused.** An app stopped for a backup, its own or another's, can no longer be started or restarted until the copy ends: before, it could come back under the copy.
- **An app that does not come back is tried again.** A container that fails to start after a copy gets a second try, and the box tries again at its next start for those still off.

## [0.5.337] - 2026-12-20

Components: CasaOS `v0.4.176` (was `v0.4.175`), CasaOS-AppManagement `v0.4.178` (was `v0.4.177`), CasaOS-UI `v0.4.348` (was `v0.4.347`), module vuln-scan `v0.2.6` (was `v0.2.5`). The others as in v0.5.336.

Docs: none.

### Added

- **Check what an update fixes, before taking it.** The Security window of an app no longer says that its update fixes a vulnerability when nobody has looked at the new image. **Check the update** downloads the image the update would install, without updating the app or moving its tag, scans it, and says which vulnerabilities it fixes and which ones it still has. The image is kept when it fixes something, so the update downloads nothing again, and removed otherwise. Only the owner of the box can run it.
- **The night checks the flagged apps.** After the nightly scan, the box checks the update of each app that has critical or exploited vulnerabilities, one app at a time, and only when Docker has at least 20 GiB free. An answer is checked again after a week, and dropped when the registry no longer publishes what was looked at.

### Changed

- **The list, the app card and the alerts stop offering an update that fixes nothing.** An app whose checked update keeps its critical or exploited vulnerabilities no longer shows **update**, and the alerts no longer say that updating fixes them.

## [0.5.336] - 2026-12-20

Components: CasaOS `v0.4.175` (was `v0.4.174`), CasaOS-UI `v0.4.347` (was `v0.4.346`). The others as in v0.5.335.

Docs: none.

### Fixed

- **Watched addresses are read as soon as the box starts** ([ReCasaOS/CasaOS#320](https://github.com/ReCasaOS/CasaOS/issues/320)). They used to wait five minutes on **Waiting for first check**. During those five minutes a failed read is shown but is not counted as an outage and sends no alert, since the apps of the box are still starting; an outage that begins then is reported a few minutes later.
- **The dots on the links follow the box sooner** ([ReCasaOS/CasaOS#320](https://github.com/ReCasaOS/CasaOS/issues/320)). They could stay grey for up to a minute after **Address monitoring** already showed the answer. They now show what that window reads, and are read every ten seconds while an address waits for its first check. Thanks to @Akj511 for both reports.

## [0.5.335] - 2026-12-20

Components: CasaOS `v0.4.174` (was `v0.4.173`), CasaOS-AppManagement `v0.4.177` (was `v0.4.176`), CasaOS-UI `v0.4.346` (was `v0.4.345`). The others as in v0.5.334.

Docs: ReCasaOS/docs#53 (Podman beside Docker).

### Added

- **Podman beside Docker, experimental** ([ReCasaOS/CasaOS#328](https://github.com/ReCasaOS/CasaOS/issues/328)), on Debian 13 and Ubuntu 26.04 or later. Nothing changes for a box that does not ask for it. Thanks to @Akj511 for the request.
  - **Add it or take it away**: **Add Podman** in Settings, Docker and apps, Container engines; `sudo casaos podman add` and `sudo casaos podman remove` in a terminal; or `--podman` when installing. Docker is neither replaced nor restarted.
  - **Choose the engine of each app** when installing it, from the App Store or your own compose file. Its tile says **Podman**. Docker stays the default, and an app keeps its engine.
  - **Apps on Podman come back after a restart of the box**, unless you had stopped them or their restart policy says no.
  - **What is missing on Podman**: no copy of an app's data before an update, so no going back to the version before; no apps from a Git repository, image rebuilds, clean-up or NVIDIA cards; an app restored after being uninstalled comes back on Docker. While Podman is installed but stopped, its apps cannot be uninstalled.
  - Tried in virtual machines, not yet on a real box.
- **Links: a link can be renamed, and watched from Desktop mode** ([ReCasaOS/CasaOS#320](https://github.com/ReCasaOS/CasaOS/issues/320)). **Edit link** changes the name on every dashboard. In Desktop mode, a link's menu has **Watch this address**, and its icon shows whether the address answers. Thanks to @Akj511.

## [0.5.334] - 2026-12-20

Components: CasaOS-UI `v0.4.345` (was `v0.4.344`). The others as in v0.5.333.

Docs: none, the page about Desktop mode is not published yet (ReCasaOS/docs#44).

### Changed

- **Desktop mode: the windows wear the look of the desktop** ([ReCasaOS/CasaOS#342](https://github.com/ReCasaOS/CasaOS/issues/342)). Files, Settings and its windows, the App Store, Logs, Statistics, Storage, virtual machines and the Compose import follow **Aurora**, **Dusk** or **Daylight**, and **High contrast**. A new look applies at once to the windows and tabs already open. The **Appearance** setting is hidden in Desktop mode, where the desktop's look decides. The classic and the new dashboards do not change. A color taken from your own wallpaper stays on the desktop. Not tried on a real box yet. Thanks to @Akj511 for the request.

## [0.5.333] - 2026-12-20

Components: CasaOS-LocalStorage `v0.4.86` (was `v0.4.85`), CasaOS-UI `v0.4.344` (was `v0.4.343`). The others as in v0.5.332.

Docs: ReCasaOS/docs#52 (Change the space ext4 keeps for the system).

### Added

- **Storage: the space an ext4 drive keeps for the system can be changed** ([ReCasaOS/CasaOS#331](https://github.com/ReCasaOS/CasaOS/issues/331)). In the Storage Manager, the line **Reserved for the system** of a data drive has a **Change** button: 0, 1, 2 or 5 %. A confirmation says about how much space is gained or lost. Nothing is erased and the drive stays in use. The button is not shown for the drive the system runs on. Tried on a disk image, not yet on a real drive. Thanks to @icemanemp for the request.

### Fixed

- **Storage: two operations on one disk at the same instant no longer overlap.** Formatting, removing, adding to a RAID or taking out of one: the second request is told that the disk is busy. A disk and its partitions now count as one, and a disk leaving a RAID is covered too.

### Notes

- The installer's new `--podman` option (experimental, [ReCasaOS/CasaOS#328](https://github.com/ReCasaOS/CasaOS/issues/328)) adds nothing with this release: it needs a later version of CasaOS, and says so. ReCasaOS itself installs as usual.

## [0.5.332] - 2026-12-20

Components: CasaOS-UI `v0.4.343` (was `v0.4.342`). The others as in v0.5.331.

Docs: ReCasaOS/docs#49 (Copy and paste on a phone or a tablet).

### Added

- **Terminal: Copy and Paste buttons on a touch screen** ([ReCasaOS/CasaOS#373](https://github.com/ReCasaOS/CasaOS/issues/373)), for the box's terminal and an app's. On a phone or a tablet nothing could be copied from the terminal, nor pasted into it. **Copy** opens its text, history included, to select with a finger or copy whole; **Paste** takes a text and sends it. Both are made to work over plain HTTP too. Tried in an emulated phone, not yet on a real one. Thanks to Billybobertjoe for the report.

### Fixed

- **Terminal: the login prompt comes back after the session drops.** The old screen stayed, and nothing more could be typed until the page was reloaded.

## [0.5.331] - 2026-12-20

Components: CasaOS `v0.4.173` (was `v0.4.172`), CasaOS-AppManagement `v0.4.176` (was `v0.4.175`), CasaOS-UI `v0.4.342` (was `v0.4.341`). The others as in v0.5.330.

Docs: none, the pages are still to write: no page describes watching a link's address or the container engines window yet.

### Added

- **Apps: watch the address of an external link** ([ReCasaOS/CasaOS#320](https://github.com/ReCasaOS/CasaOS/issues/320)). On the owner's account, the menu of an external link has **Watch this address**. The box then checks the address every minute, and on the new dashboard the card says **Online**, **No answer**, **Unreachable since** with the time, or **Pending**. Deleting the link, or changing its address, takes the monitor with it. An address already watched from Settings is left alone: the menu says **Watched in Settings**. It is the box that checks, not the browser: an address reachable only through a VPN, or one that asks for a login (401/403), can read unreachable. Thanks to @Akj511 for the report.
- **Settings, Docker and apps: Container engines** ([ReCasaOS/CasaOS#328](https://github.com/ReCasaOS/CasaOS/issues/328)). The owner sees the box's container engines, with their version and whether they run: Docker, and Podman when it answers, with what ReCasaOS cannot do with it. Podman is only shown for now: apps are still installed on Docker.

### Changed

- **The update log says which package download is retrying, and why** ([ReCasaOS/CasaOS#317](https://github.com/ReCasaOS/CasaOS/issues/317)): the server, the number of the try and the reason, instead of staying silent. The tries and the waits are the same. Thanks to @Akj511 for the report.

### Fixed

- **Files: a Google Drive's "Shared with me" can be shown again** ([ReCasaOS/CasaOS#372](https://github.com/ReCasaOS/CasaOS/issues/372)) when an earlier try had left it mounted without saving it; it answered "already in use".

## [0.5.330] - 2026-12-20

Components: CasaOS-LocalStorage `v0.4.85` (was `v0.4.84`), CasaOS-UI `v0.4.341` (was `v0.4.340`). The others as in v0.5.329.

Docs: none, no page describes this setting yet.

### Added

- **Storage: the minimum free space of a MergerFS pool can be set** ([ReCasaOS/CasaOS#330](https://github.com/ReCasaOS/CasaOS/issues/330)). In the Storage Manager, a pool has **Advanced Settings** with **Minimum free space**: a disk with less free space than this is skipped when a new file is created. The panel shows the value in effect and the saved one, takes a custom amount and can go back to the default. The value is kept for each pool and applied again when the box starts. Only the owner can change it. Thanks to @icemanemp for this work.

### Fixed

- **Files: unticking a folder in list view no longer opens it.**
- **Desktop mode: the network speed labels no longer read "not working" and "upwards"** in some languages.
- **The network chart names its two series in the user's language.**

## [0.5.329] - 2026-12-19

Components: CasaOS `v0.4.172` (was `v0.4.171`), CasaOS-UI `v0.4.340` (was `v0.4.339`). The others as in v0.5.328.

Docs: none.

### Added

- **Files: a Google Drive's "Shared with me"** ([ReCasaOS/CasaOS#372](https://github.com/ReCasaOS/CasaOS/issues/372)). The **+** menu of Files has **Show Shared with me of** followed by the account, for each Google Drive: the files other people shared with that account appear as a second entry in the sidebar, read only. **Hide Shared with me**, on that entry, takes it away; removing the drive removes it too.

### Fixed

- **Desktop mode: the copy taken before an update can be used and removed** ([ReCasaOS/CasaOS#374](https://github.com/ReCasaOS/CasaOS/issues/374)). An update made from Desktop mode kept its copy, but nothing there could go back to it or delete it. An app's menu, **More…**, now has an **Updates** section: go back to the version before, delete the copy, update without a copy, do not check for updates, release notes, rebuild images. Thanks to @Akj511 for the report.
- **A second "go back" or "delete the copy" is no longer sent while the first is still on its way**, on the dashboard's app card as in Desktop mode.

## [0.5.328] - 2026-12-18

Components: CasaOS `v0.4.171` (was `v0.4.170`), CasaOS-AppManagement `v0.4.175` (was `v0.4.174`), CasaOS-Gateway `v0.4.52` (was `v0.4.51`), CasaOS-UserService `v0.4.48` (was `v0.4.47`), CasaOS-MessageBus `v0.4.35` (was `v0.4.34`), CasaOS-LocalStorage `v0.4.84` (was `v0.4.83`), CasaOS-UI `v0.4.339` (was `v0.4.338`). The App Store and the tools are unchanged.

Docs: none, the pages are still to write: no page describes handing the master role to another box yet.

### Added

- **Fleet: hand the master role to another box.** A box card's menu has **Make it the master**: that box becomes the master and the old master becomes one of its boxes, without joining them again. It needs a relay, and the chosen box has to be online and up to date (the menu says why when it is not offered). Boxes that are offline follow when they come back; the confirmation lists those too old to follow, which need a new code. Alert channels are not copied. If the new master never confirms, the change can be cancelled. The dashboard's side of this shipped in v0.5.327; it needs the core of this release.

### Changed

- **Dashboard: a right-click anywhere on an app's card opens its menu** ([ReCasaOS/CasaOS#327](https://github.com/ReCasaOS/CasaOS/issues/327)).
- **No more notice about the anonymous statistics**, neither on the dashboard after signing in nor at the end of the installer. The switch and **See what is sent** stay in Settings, System, and nothing changes in what is sent by default. This came with v0.5.327.
- **Translations from Crowdin:** Simplified Chinese covers many more screens, with smaller additions in other languages.

### Fixed

- **Files: a folder with entries the disk cannot read is listed** ([ReCasaOS/CasaOS#364](https://github.com/ReCasaOS/CasaOS/issues/364)). On a damaged file system, one unreadable entry showed an error and an empty folder. Files now lists what it can read and says which entries it cannot; a copy, move or delete stopped by the disk says so. Thanks to @Akj511 for the report.
- **Files: a cancelled upload no longer leaves its half-written file on the disk**, and neither does a copy or a move cut off by the box stopping the core, or an upload that cannot be finished.
- **Files: copying a folder no longer stops at a link that points to nothing** ([ReCasaOS/CasaOS#353](https://github.com/ReCasaOS/CasaOS/issues/353)). The link is left out, the rest is copied and the dashboard says so.
- **Apps: an install or update error is shown in full** ([ReCasaOS/CasaOS#367](https://github.com/ReCasaOS/CasaOS/issues/367)) instead of being cut after one line.

### Under the hood

- **Go dependencies updated** in the core, app management, gateway, local storage, message bus and user service (`golang.org/x/net` 0.64.0 among them, with `brotli`, `compress` and `gobwas/ws` where used), for advisories reported by govulncheck. Thanks to @Rafael-Dagostim.
- **The installer names why a download failed** (network, server, TLS, disk, checksum, archive) in the statistics it already sends, when they are on. This came with v0.5.327.

## [0.5.327] - 2026-12-17

Components: CasaOS-UI `v0.4.338` (was `v0.4.336`). The others as in v0.5.325. v0.5.326 was tagged and never published: its run stopped in the installer's own tests, before signing; this release is the same content with the tests fixed.

Docs: none.

### Fixed

- **Dashboard: the Graphics card tile keeps each card's temperature when the box has two.** With two graphics cards the tile showed only load and memory on each row; the temperature now ends each row when it is measured, even when a card gives no load reading.

## [0.5.325] - 2026-12-16

Components: CasaOS-AppManagement `v0.4.174` (was `v0.4.173`), CasaOS-UI `v0.4.336` (was `v0.4.334`). The others as in v0.5.324.

Docs: none, the pages are still to write: no page describes adding a device from the box yet.

### Added

- **Apps: give an app a device of the box from a list** ([ReCasaOS/CasaOS#315](https://github.com/ReCasaOS/CasaOS/issues/315)). In an app's settings, the **Devices** section has **Add from the box**: it lists the box's graphics, video, DMA buffer, serial and USB adapter devices and other accelerators, with their driver and group. Ticking one adds its line to the app, and the device's group to the app's groups when the app needs it to open the device; unticking takes it back. Only the owner sees the list, and only devices of those kinds are offered, never disks or memory. Thanks to @Akj511 for the request.
- **Dashboard in Russian.** The dashboard's Russian translation now covers every screen: about 4,500 texts added since the fork were still in English. Corrections from Russian speakers are welcome.

### Changed

- **Backups: restores of the whole box run one at a time.** A second restore asked while one runs now waits for the first to end. The same version also prepares a restore for a fleet whose master can be handed to another box; that part does nothing until the core and the dashboard carry it.

## [0.5.324] - 2026-12-16

Components: CasaOS-UI `v0.4.334` (was `v0.4.333`). The others as in v0.5.323.

Docs: none, the pages are still to write: no page describes the groups of apps yet.

### Added

- **Dashboard: groups of apps** ([ReCasaOS/CasaOS#327](https://github.com/ReCasaOS/CasaOS/issues/327)). On the new dashboard, make your own groups ("Media", "Network"...): each is a section above the apps with no group, whose header folds it to one line and says how many apps it holds and how many run. An app card's menu has **Put in a group…** and **Remove from the group**; on a computer a card can be dragged from one group to another. A group can be renamed or deleted, and deleting it never uninstalls its apps. Groups belong to the account and change nothing in Docker. Thanks to @Akj511 for the request.
- **Dashboard: start, stop, restart or update a whole group.** A group's menu has **Start all**, **Stop all**, **Restart all** and **Update…**. The apps are listed first, then asked one after another in the group's order (stopping goes the other way round), each waited for; a window shows each app's outcome, with the reason when one fails. **Update…** opens **Update every app** with only the group's apps ticked.

### Fixed

- **Desktop mode: a block can be put flush against the right side.** The clock, the API cards and the This box panel dropped on the last column are drawn flush right instead of leaving a gap.

## [0.5.323] - 2026-12-15

Components: CasaOS-AppManagement `v0.4.173` (was `v0.4.172`), CasaOS-UI `v0.4.333` (was `v0.4.331`). The others as in v0.5.322.

Docs: none, the pages are still to write: no page describes the readings on an app's card yet.

### Added

- **Dashboard: the readings of an API widget on the card of its app.** In **Customize the dashboard**, an API widget can be placed on an installed Compose app: its readings then show on that app's card, in detail, compact or hidden, and the widget leaves its own panel. The choice is kept with the account, so another browser shows the same. Thanks to @icemanemp for the feature.
- **Dashboard: widgets placed under the apps use the whole width.** Addresses and API widgets moved under the app grid spread their entries across the row instead of one narrow column. Thanks to @icemanemp.

### Fixed

- **Backups: a destination on a drive mounted on demand is accepted** ([ReCasaOS/CasaOS#352](https://github.com/ReCasaOS/CasaOS/issues/352)). With `x-systemd.automount` in `/etc/fstab`, saving a destination on **A drive of this box** failed, and so would its check, its backups and its restores. The drive mounted on top is now the one read; while it is not mounted yet, the destination is said not mounted and nothing is copied.

## [0.5.322] - 2026-12-15

Components: CasaOS-UI `v0.4.331` (was `v0.4.330`). The others as in v0.5.321.

Docs: none, the pages are still to write: no page describes the Desktop mode yet.

### Added

- **Desktop mode: the clock, the API cards and the This box panel can be moved.** Drag one with the mouse and it settles on the grid of the icons; its place is kept with the desktop, so it follows the account to another browser and goes into an exported desktop. A right-click on a moved block offers **Put back in its place**. Icons are no longer dropped under a block. On a narrow window and on a phone nothing changes.
- **Desktop mode: Backups, Fleet, Security and AI access as tools of the desktop.** They show in Start and its search, and in the **Admin tools** folder of a new desktop; Fleet, Security and AI access only where their service answers. They are the owner's, as in the Classic dashboard.
- **Desktop mode: the backup mark on an app's icon**, as on its card in the Classic dashboard.
- **Desktop mode: the bell says when a new ReCasaOS is available and when a backup failed.** A click on the notice opens the update window or the backups window.

### Fixed

- **Fleet: closing the window that installs an app on several boxes gives the keyboard back to its button in Safari too.**

## [0.5.321] - 2026-12-15

Components: as in v0.5.320.

Docs: none, no reader sees a difference: the installer and its components are those of v0.5.320.

This release is not held: once its install check has passed it becomes the latest one, the first since v0.5.314. It carries v0.5.320, which stayed a pre-release because one leg of its install check failed on the runner, and the changes of v0.5.315 to v0.5.319.

### Fixed

- **The install check no longer fails on a machine whose port 443 is already taken.** Since v0.5.317 the installer leaves port 443 to the program that holds it and turns its own HTTPS off. The check still expected the gateway to answer there, so the release of v0.5.320 stopped on GitHub's arm64 machine, where another program listens on 443. The step now says who holds the port and passes. Nothing changes on a box.

## [0.5.320] - 2026-12-15

Components: CasaOS `v0.4.170` (was `v0.4.167`), CasaOS-AppManagement `v0.4.172` (was `v0.4.171`), CasaOS-Gateway `v0.4.51` (was `v0.4.50`), CasaOS-UI `v0.4.330` (was `v0.4.326`). The others as in v0.5.319.

Docs: none, the pages are still to write: archives in Files, the Fleet journal and the updates that wait for a box have no page yet.

This release is not held: once its install check has passed it becomes the latest one, the first since v0.5.314. It carries the changes of v0.5.315 to v0.5.319, which stayed pre-releases.

### Added

- **Archives in Files.** A right-click on a zip, tar (plain or compressed), 7z or RAR archive offers **Extract here** and **Extract to…**; the content always lands in a new folder, so nothing already there is replaced. A selection can be compressed to zip, tar or tar.gz. Both run as tasks of the copy queue. ([ReCasaOS/CasaOS#335](https://github.com/ReCasaOS/CasaOS/issues/335))
- **A file task says where it is.** Copy, move, extract and compress show their bytes, their items and the time left; when the total is not known the bar runs without a percent. A task that failed stays in red with its reason (no room left, permission refused, archive protected by a password…) instead of disappearing. Deleting for good runs as a task too, so a big folder no longer freezes the page. ([ReCasaOS/CasaOS#335](https://github.com/ReCasaOS/CasaOS/issues/335))
- **Fleet: restart or shut down a box from its card**, and search the Updates and Backups tabs.
- **Fleet: a box's curves.** Its card opens the CPU, memory, disk and network history the box keeps for its own Statistics page.
- **Fleet: a Journal tab.** It lists what happened to the master's boxes: a box that left or came back, an action sent, an update asked, with its result.
- **Fleet: an update for a box that is offline can wait for it.** **Update when it is back** on the Updates tab keeps the ReCasaOS update of an offline box; it leaves once, by itself, when the box reaches the master again, and is dropped after 7 days. It can be cancelled until then, and the journal says what became of it. Only the update can wait: a restart or a power-off never leaves days later.
- **Fleet: install an app on several boxes at once.** **Install an app** on the Containers tab takes one app of the store and the boxes to put it on. Each box installs it from its own store and checks its own ports; a box that already has the app keeps it as it is and says so, a box that refuses says why, and the others go on. Nothing is undone on the boxes where it worked.
- **Choose a folder on any mounted disk** for an account's folders and for a network share. ([ReCasaOS/CasaOS#341](https://github.com/ReCasaOS/CasaOS/issues/341))
- **A name for each backup schedule** so two schedules can be told apart. ([ReCasaOS/CasaOS#308](https://github.com/ReCasaOS/CasaOS/issues/308))
- **Storage shows the space ext4 keeps for root**. ([ReCasaOS/CasaOS#331](https://github.com/ReCasaOS/CasaOS/issues/331))
- **The GPU line of an app says "manual"** when its compose file hands it a `/dev/dri` device by itself, instead of reading as no GPU. ([ReCasaOS/CasaOS#315](https://github.com/ReCasaOS/CasaOS/issues/315))
- **The address of an external link is checked**, and a link no longer shows **Running** like an app. ([ReCasaOS/CasaOS#320](https://github.com/ReCasaOS/CasaOS/issues/320))

### Fixed

- **A file sent in several parts is put together from the whole parts of that one upload**, and each upload has its own name, so two uploads of the same file name never share their parts.
- **IPv6 addresses.** App links and the health check of an app put an IPv6 host in brackets, a port published on IPv4 and IPv6 is listed once, the SMB discovery and the reading of a visitor's address take IPv6 peers, and a reverse proxy that reaches the gateway over `::1` keeps the visitor's own address.
- **Fleet says when a box's sign-in to the private network has expired**.
- **The Syncthing widget opens the box's own address** when the app has no Web UI address set, as its app card does.
- **Desktop mode: the Files window fills its width** and its grid follows the size of the window.
- **Desktop mode: no dashboard wallpaper, blank frame or Discord banner flashing** before the desktop shows, nor in the App Store window. ([ReCasaOS/CasaOS#342](https://github.com/ReCasaOS/CasaOS/issues/342))
- **Desktop mode: the Start menu's footer and pins are laid out whole**, and the processor's name no longer sits on its meter.
- **Desktop mode: a change made while the desktop loads or saves is kept.** A new desktop pins Files alone to the taskbar.

## [0.5.319] - 2026-12-14

Components: CasaOS-UI `v0.4.326` (was `v0.4.324`). The others as in v0.5.318.

Docs: none, the pages are still to write: no page describes the Desktop mode yet, so its widgets and headlines have no page to go to.

This release is held as a pre-release, like v0.5.315 to v0.5.318 whose changes it carries.

### Added

- **The weather, the headlines and the small API widgets in Desktop mode.** Under the big clock, the weather and the API widgets set as compact show as chips: a click opens the details, and when the row is full a **+N** button lists the others. A right-click on a widget (or Shift+F10) switches it between a chip and a card. The headlines of **News in the footer** show on the left of the taskbar when that setting is on and the bar has room. The desktop now follows the order, the hidden widgets and the chip or card choice of the new dashboard, so a change made on one shows on the other; before, it showed every API widget as a card. As before, only the owner sees them. ([ReCasaOS/CasaOS#339](https://github.com/ReCasaOS/CasaOS/issues/339), [ReCasaOS/CasaOS-UI#427](https://github.com/ReCasaOS/CasaOS-UI/pull/427))

### Fixed

- **In Desktop mode, a page's own X closes its window.** Closing the App Store, or any other page opened in a window, with the X of its own header loaded the home page inside the window, so the whole desktop showed twice. The window now closes. ([ReCasaOS/CasaOS#337](https://github.com/ReCasaOS/CasaOS/issues/337), [ReCasaOS/CasaOS-UI#425](https://github.com/ReCasaOS/CasaOS-UI/pull/425))
- **Files is readable in a window in dark mode.** In Desktop mode, the Files window drew names, dates, column headers and the counter in dark grey on a dark background, and the label of **Upload or create** in dark on blue. They now use the dashboard's own text colours. ([ReCasaOS/CasaOS#338](https://github.com/ReCasaOS/CasaOS/issues/338), [ReCasaOS/CasaOS-UI#426](https://github.com/ReCasaOS/CasaOS-UI/pull/426))
- **An app that uses another container's network installs again.** The settings form wrote the container name as the hostname, and Docker refuses a hostname with `network_mode: container:` or `service:`, so the app failed with "conflicting options: hostname and the network mode". The form no longer invents a hostname, keeps the one the compose file declares, and writes none with another container's network. An app already saved with the invented hostname on a bridge or host network keeps it. ([ReCasaOS/CasaOS-UI#424](https://github.com/ReCasaOS/CasaOS-UI/pull/424))

### Proof

The release run 49310078185 signed and published the installer on 2026-12-14 at 16:04Z as a pre-release. Of its jobs that ran, 21 are green and 2 failed; the run is marked failed. The 15 install legs are green, one of them, DietPi on x86, on a second attempt: on the first, GitHub's runner got a 403 from a package mirror of its own before the guest booted. Two of the 4 bundle legs failed, the published bundle on amd64 with the current Docker and with Docker preinstalled, both at the store step: that step looked for `big-bear-dockge` in the ReCasaOS catalogue, and the catalogue published at 16:11Z, during the run, dropped the Big Bear apps that another source also has (286 to 261 apps). The store itself answered with its 261 apps. The leg now looks for an app the catalogue keeps ([ReCasaOS/CasaOS-Install#649](https://github.com/ReCasaOS/CasaOS-Install/pull/649)), merged after this release was tagged, so these two legs stay red for this release. The promote and announce jobs did not run, since `release/PRERELEASE` holds the release. No leg opens the Desktop mode or the settings form of an app: the chips, the headlines, the window's close and the Files window ran in the tests of CasaOS-UI and in browser walks against a stub; the hostname fix was found by reading the code and ran in the tests of CasaOS-UI. Not seen: a real box, a touch screen, Firefox and Safari.

## [0.5.318] - 2026-12-14

Components: CasaOS-UI `v0.4.324` (was `v0.4.323`), CasaOS-LocalStorage `v0.4.83` (was `v0.4.82`). The others as in v0.5.317.

Docs: none, the pages are still to write: no page describes the Desktop mode yet, and the pages on the dashboard do not say which one an account opens on.

This release is held as a pre-release, like v0.5.315 to v0.5.317 whose changes it carries.

### Added

- **Desktop mode.** In **Settings**, **Display**, **Dashboard style**, an account can choose a desktop: icons on a grid with folders, apps in windows that move, resize and snap, a taskbar with Start, pins, notifications and the clock, and a home screen with a dock on a phone. Files opens in a window, an app's menu starts, stops, updates or uninstalls it where the classic dashboard allows it, the owner restarts or shuts the box down from Start, and a Task Manager shows processes and usage. The look is Aurora, Dusk, Daylight or the account's own picture, with bigger text, high contrast and fewer effects. The layout is kept per account on the box. This is the work of maamoonxviii. ([ReCasaOS/CasaOS-UI#413](https://github.com/ReCasaOS/CasaOS-UI/pull/413), [ReCasaOS/CasaOS-UI#414](https://github.com/ReCasaOS/CasaOS-UI/pull/414), [ReCasaOS/CasaOS-UI#415](https://github.com/ReCasaOS/CasaOS-UI/pull/415), [ReCasaOS/CasaOS-UI#416](https://github.com/ReCasaOS/CasaOS-UI/pull/416))

### Changed

- **The new dashboard is the default.** An account that reads at least one module (storage, virtual machines, backups, fleet, system), the owner included, opens on the new dashboard after the update, even if it never turned the beta on. An account that reads no module keeps the classic one. **Back to the classic dashboard**, or the choice in **Settings**, **Display**, brings Classic back, and that choice is now remembered. An account that had turned the beta on and then off again lands on the new dashboard once. ([ReCasaOS/CasaOS-UI#417](https://github.com/ReCasaOS/CasaOS-UI/pull/417))

### Fixed

- **A disk added to a storage protected by SnapRAID no longer reads Protected.** SnapRAID kept the list of disks written when the protection was set up, so a disk merged into the storage later had no parity while the dashboard still said **Protected**. The Storage manager now says **A disk is not protected**, names the disk, and **Protect them too** adds it to the protection: the disks already protected keep their names, the schedule and the removal guard stay, and **Sync needed** shows until a sync went well. The parity file already on the parity disk now counts as room, so adding a disk is no longer refused on a parity disk that is mostly full. ([ReCasaOS/CasaOS#329](https://github.com/ReCasaOS/CasaOS/issues/329), [ReCasaOS/CasaOS-LocalStorage#57](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/57), [ReCasaOS/CasaOS-UI#421](https://github.com/ReCasaOS/CasaOS-UI/pull/421))

### Proof

The release run 49198222814 signed and published the installer on 2026-12-14 at 07:07Z as a pre-release. Its 23 jobs that ran are green, the 15 install legs and the 4 bundle legs among them; one leg, the published bundle on arm64 with Docker preinstalled, needed a second attempt: on the first, port 443 was already taken on GitHub's runner, so the installer turned the box's own HTTPS off, as v0.5.317 makes it do, and the leg's check of HTTPS on 443 failed. The promote and announce jobs did not run, since `release/PRERELEASE` holds the release. No leg opens the Desktop mode, chooses a dashboard or adds a disk to a storage protected by SnapRAID: the Desktop mode and the default dashboard ran in the tests of CasaOS-UI and in browser walks against a stub; the SnapRAID fix ran in the tests of CasaOS-LocalStorage and with the real `snapraid` in a throwaway container. Not seen: a real box, a touch screen, Firefox and Safari for the Desktop mode.

## [0.5.317] - 2026-12-13

Components: as in v0.5.316.

Docs: ReCasaOS/docs#43

This release is held as a pre-release, like v0.5.315 and v0.5.316 whose changes it carries.

### Fixed

- **A reverse proxy on port 443 starts again after a reboot.** The box serves an HTTPS of its own on 443, and at boot it took the port before Docker could, so a proxy that lived there under CasaOS did not start. The install and the update now turn that HTTPS off when another program listens on 443, or when a container that Docker means to start publishes it. Nothing changes where a port was chosen, a certificate imported or set, or a domain configured. A proxy that could not start has to be started again. ([ReCasaOS/CasaOS-Install#643](https://github.com/ReCasaOS/CasaOS-Install/pull/643))

install check: result added after the check

## [0.5.316] - 2026-12-13

Components: CasaOS `v0.4.167` (was `v0.4.166`), CasaOS-AppManagement `v0.4.171` (was `v0.4.170`). The others as in v0.5.315.

Docs: none, `apps/update-apps` already says the check finds nothing for an image no registry holds, and `get-started/terminal` says nothing of how the terminal's connection is kept: this release makes the box match them.

This release is held as a pre-release, like v0.5.315 whose changes it carries.

### Fixed

- **An app on an image built on the box no longer fails its update check.** An image that no registry publishes, such as one tagged by hand to go back to an earlier version, made the check answer that the registry could not be reached. The check now reads such an image as local, with no update to offer. A registry that asks for a login the box has, or that answers an error, is still reported as before. ([ReCasaOS/CasaOS#322](https://github.com/ReCasaOS/CasaOS/issues/322), [ReCasaOS/CasaOS-AppManagement#153](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/153))
- **The dashboard's terminal no longer drops its connection on a busy screen.** The shell's output went to the browser in pieces that could end in the middle of a character of several bytes, such as the ones `btop` draws with; the browser refuses such a piece and closes the connection. A piece now ends on a whole character, and output is no longer lost between two pieces. ([ReCasaOS/CasaOS#318](https://github.com/ReCasaOS/CasaOS/issues/318), [ReCasaOS/CasaOS-Common#22](https://github.com/ReCasaOS/CasaOS-Common/pull/22), [ReCasaOS/CasaOS#326](https://github.com/ReCasaOS/CasaOS/pull/326))
- **An idle terminal is no longer cut behind a reverse proxy.** A shell where nothing is typed or printed sent nothing, and a proxy closes a silent connection (nginx after 60 seconds by default). The box now sends a ping every 30 seconds on the host terminal. ([ReCasaOS/CasaOS#302](https://github.com/ReCasaOS/CasaOS/pull/302))

### Proof

The release run 49110765797 signed and published the installer on 2026-12-13 at 13:11Z as a pre-release. Its 23 jobs that ran are green, the 15 install legs and the 4 bundle legs among them; one leg, arm64 with Docker preinstalled, needed a second attempt: on the first, port 443 was already taken on GitHub's runner, so the Gateway did not serve HTTPS there (`listen tcp :443: bind: address already in use`), as on that same leg for v0.5.309 and v0.5.311. The promote and announce jobs did not run, since `release/PRERELEASE` holds the release. The lock file of the release (`components.lock`) names CasaOS `v0.4.167`, CasaOS-AppManagement `v0.4.171`, CasaOS-Gateway `v0.4.50`, CasaOS-UserService `v0.4.47`, CasaOS-MessageBus `v0.4.34`, CasaOS-LocalStorage `v0.4.82` and CasaOS-UI `v0.4.323`. No leg checks an app on an image no registry holds, nor opens the dashboard's terminal: the update check ran in the AppManagement tests and against a Docker daemon in a throwaway setup; the terminal's frames ran in the tests of CasaOS-Common and under `btop` with fast key presses in a throwaway setup (connection dropped in 2 runs of 3 before, in none of 24 after); the ping ran in the core's tests. Not seen: a real box, arm64 for the terminal, a real reverse proxy in front of an idle terminal, the reporter's own freeze of ReCasaOS/CasaOS#318, which he has not confirmed as this fault.

## [0.5.315] - 2026-12-12

Components: CasaOS `v0.4.166` (was `v0.4.165`), CasaOS-AppManagement `v0.4.170` (was `v0.4.169`), CasaOS-Gateway `v0.4.50` (was `v0.4.49`), CasaOS-UI `v0.4.323` (was `v0.4.322`). The others as in v0.5.314.

Docs: ReCasaOS/docs#39, ReCasaOS/docs#41, ReCasaOS/docs#42

### Added

- **A domain checked through Cloudflare's DNS, with no port to open.** In **Settings**, **System**, **Domains**, the owner saves a **Cloudflare API token** with Zone Read and DNS Edit on their zone, then adds a domain and picks **DNS (Cloudflare)**. Let's Encrypt checks the domain by a TXT record that the box writes through Cloudflare's API and deletes after use: ports 80 and 443 can stay closed on the router, and the name can point to the box's local address. The box keeps the token readable by root only and never shows it again; box backups and clones leave it out, and the window says so after a restore. ([ReCasaOS/CasaOS#294](https://github.com/ReCasaOS/CasaOS/issues/294), [ReCasaOS/CasaOS#311](https://github.com/ReCasaOS/CasaOS/pull/311), [ReCasaOS/CasaOS-AppManagement#148](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/148), [ReCasaOS/CasaOS-UI#407](https://github.com/ReCasaOS/CasaOS-UI/pull/407))
- **One certificate for every name under a parent.** For a domain checked by DNS, **One certificate for every name under example.com** gets `*.example.com` once and serves each name one level under it, so the names of the apps stay out of the public certificate logs. The certificate stays when its last domain goes, until the owner removes it. ([ReCasaOS/CasaOS#294](https://github.com/ReCasaOS/CasaOS/issues/294), [ReCasaOS/CasaOS#312](https://github.com/ReCasaOS/CasaOS/pull/312), [ReCasaOS/CasaOS-Gateway#36](https://github.com/ReCasaOS/CasaOS-Gateway/pull/36), [ReCasaOS/CasaOS-UI#408](https://github.com/ReCasaOS/CasaOS-UI/pull/408))
- **Local network and VPN only, on each domain.** A domain with this switch on answers the box's local network and its VPNs, and refuses everyone else with a plain message. It starts on for a domain checked by DNS and off for one checked on port 80, and the owner turns it on or off per domain. ([ReCasaOS/CasaOS#294](https://github.com/ReCasaOS/CasaOS/issues/294), [ReCasaOS/CasaOS#313](https://github.com/ReCasaOS/CasaOS/pull/313), [ReCasaOS/CasaOS-Gateway#37](https://github.com/ReCasaOS/CasaOS-Gateway/pull/37), [ReCasaOS/CasaOS-UI#409](https://github.com/ReCasaOS/CasaOS-UI/pull/409))
- **A name for the dashboard itself.** **Use this name for the dashboard** serves the dashboard under a domain, behind the dashboard's own lock, with a certificate of its own. The dashboard has one name at most, and a name never moves between the dashboard and an app. A passkey belongs to the name it was made on: sign in once under the new name and add one there. ([ReCasaOS/CasaOS#294](https://github.com/ReCasaOS/CasaOS/issues/294), [ReCasaOS/CasaOS#313](https://github.com/ReCasaOS/CasaOS/pull/313), [ReCasaOS/CasaOS-Gateway#37](https://github.com/ReCasaOS/CasaOS-Gateway/pull/37), [ReCasaOS/CasaOS-UI#409](https://github.com/ReCasaOS/CasaOS-UI/pull/409))
- **Keep an image out of Docker Cleanup.** In **Settings**, **Docker cleanup**, each image of no installed app has a **Keep** button. A kept image leaves the list for a **Kept images** card, where **Stop keeping** puts it back, and no cleanup deletes it, the weekly one included. The mark is on the exact image, not on its name: a build made again under the same tag is a new image. Uninstalling an app that uses a kept image still removes the images of that app, as before. ([ReCasaOS/CasaOS#316](https://github.com/ReCasaOS/CasaOS/issues/316), [ReCasaOS/CasaOS-AppManagement#152](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/152), [ReCasaOS/CasaOS-UI#412](https://github.com/ReCasaOS/CasaOS-UI/pull/412))

### Fixed

- **An image published again for another processor type is no longer an update.** The update check compared the digest of the whole image list, which changes when a publisher adds or rebuilds one platform. It now compares the image of the box's own platform. An update that brings no new image no longer stops the app nor takes a copy, and the copy before an update no longer leaves a `recasaos-before-update` tag behind each time. ([ReCasaOS/CasaOS#310](https://github.com/ReCasaOS/CasaOS/issues/310), [ReCasaOS/CasaOS-AppManagement#147](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/147))
- **Docker Cleanup shows the whole build cache a clean deletes.** The card counted only the records no image shares, so it could say a few kilobytes for a cache of several gigabytes. It now shows the whole cache, says how much of it is shared with images, and says "up to" when part is shared (**Free up to 4.99 GB**), because a shared record frees less than its size, or nothing. ([ReCasaOS/CasaOS#314](https://github.com/ReCasaOS/CasaOS/issues/314), [ReCasaOS/CasaOS-AppManagement#149](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/149), [ReCasaOS/CasaOS-UI#410](https://github.com/ReCasaOS/CasaOS-UI/pull/410))
- **An update's progress card no longer stays on "Unpacking the image".** When the dashboard lost its connection during an update, as it does when the app updated is the reverse proxy in front of it, the card never heard the end. Once the connection is back, the dashboard asks the box what still runs and closes a card whose operation is over, with a notice to check that it went through. The copy step is now named before the app stops. ([ReCasaOS/CasaOS#307](https://github.com/ReCasaOS/CasaOS/issues/307), [ReCasaOS/CasaOS-AppManagement#150](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/150), [ReCasaOS/CasaOS-UI#411](https://github.com/ReCasaOS/CasaOS-UI/pull/411))

### Changed

- **A smaller footer**, on one line when there is room. ([ReCasaOS/CasaOS-UI#406](https://github.com/ReCasaOS/CasaOS-UI/pull/406))
- `klauspost/compress` v1.20.5 in CasaOS-AppManagement. ([ReCasaOS/CasaOS-AppManagement#151](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/151))

### Going back to an earlier release

If you go back to an earlier ReCasaOS after this update, the box forgets the **Local network and VPN only** switches and the dashboard's own name at its first change: after updating again, turn the switches back on, and remove the dashboard's name (shown with no app) and add it again.

### Proof

The release run 49022457474 signed and published the installer on 2026-12-12 at 21:48Z as a pre-release, on its first attempt, with its 23 jobs that ran green: the 15 install legs and the 4 bundle legs among them. The promote and announce jobs did not run, since `release/PRERELEASE` holds the release. The lock file of the release (`components.lock`) names CasaOS `v0.4.166`, CasaOS-AppManagement `v0.4.170`, CasaOS-Gateway `v0.4.50`, CasaOS-UserService `v0.4.47`, CasaOS-MessageBus `v0.4.34`, CasaOS-LocalStorage `v0.4.82` and CasaOS-UI `v0.4.323`. No leg adds a domain, asks Cloudflare or Let's Encrypt, nor runs the Docker cleanup: the domains checked by DNS, the wildcard certificate, the local-only switch and the dashboard's own name ran in the tests of the core and the Gateway and in two end-to-end suites on the two together, in a throwaway setup, before the release; the kept images and the build cache figures ran in the AppManagement tests and on Docker 29.10.1 in a throwaway setup. Not seen: a real box, a real Cloudflare zone, a real certificate from Let's Encrypt by DNS, the windows in a browser.

## [0.5.314] - 2026-12-11

Components: CasaOS-AppManagement `v0.4.169` (was `v0.4.168`), CasaOS-UI `v0.4.322` (was `v0.4.321`). The others as in v0.5.313.

Docs: ReCasaOS/docs#38

### Fixed

- **The copy before an update no longer refuses an app on a big disk.** The copy had to leave a tenth of the whole disk free, so on a 1 TB disk a 51 MB copy was refused while hundreds of gigabytes were free. A tenth is now asked of a disk of 50 GiB or less, and 5 GiB at most above that. When there is no room, the update says on which disk, how much the copy needs, how much is free and how much must stay free, and offers to update without a copy; a room the box could not measure is said as such. ([ReCasaOS/CasaOS#307](https://github.com/ReCasaOS/CasaOS/issues/307), [ReCasaOS/CasaOS-AppManagement#145](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/145), [ReCasaOS/CasaOS-UI#399](https://github.com/ReCasaOS/CasaOS-UI/pull/399))
- **The Docker cleanup no longer offers what a container uses.** It trusted Docker's counts alone, which say nothing of a volume's folder bound by its path, nor of an image mounted as files. It now reads every container, the ones started by hand included: an image a container runs or mounts, a volume it mounts by name or through the folder of its data, and a folder it binds, itself or through a folder inside it, stay off the lists, and the box looks again just before it deletes or moves anything. A container that binds a folder around them, such as `/`, `/DATA` or Docker's folder of volumes, keeps no volume or folder off the lists. ([ReCasaOS/CasaOS#305](https://github.com/ReCasaOS/CasaOS/issues/305), [ReCasaOS/CasaOS#306](https://github.com/ReCasaOS/CasaOS/issues/306), [ReCasaOS/CasaOS-AppManagement#146](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/146))
- **A container's Files tab and logs on a narrow window.** The toolbar of the Files tab (Hidden files, the up arrow, refresh) and the viewer's bar wrap instead of running off the side. In the logs, a move up now holds the list at once while an app keeps writing; following resumes on the way down. ([ReCasaOS/CasaOS#303](https://github.com/ReCasaOS/CasaOS/issues/303), [ReCasaOS/CasaOS-UI#400](https://github.com/ReCasaOS/CasaOS-UI/pull/400))
- **The list of installed stores in the App Store window on a phone** drops under its button, like the filters beside it, instead of a box that Safari on iPhone could cut on the left. ([ReCasaOS/CasaOS#304](https://github.com/ReCasaOS/CasaOS/issues/304), [ReCasaOS/CasaOS-UI#401](https://github.com/ReCasaOS/CasaOS-UI/pull/401))

### Proof

The release run 48884944694 signed and published the installer on 2026-12-12 and offered it to boxes as Latest, with its 25 jobs green on its third attempt. The first attempt was signed more than 6 hours after the build, so publishing refused it and the whole run was built and signed again. On the second attempt two legs failed on the runners, not on the installer: Install on AlmaLinux 9 stopped before its machine started, when the runner's own `apt` was refused by packages.microsoft.com (403); Install the published bundle and use it (arm64, Docker preinstalled) found port 443 already taken on the runner, so the gateway served no HTTPS. The third attempt ran those two jobs again and both passed. The lock file of the release (`components.lock`) names CasaOS `v0.4.165`, CasaOS-AppManagement `v0.4.169`, CasaOS-Gateway `v0.4.49`, CasaOS-UserService `v0.4.47`, CasaOS-MessageBus `v0.4.34`, CasaOS-LocalStorage `v0.4.82` and CasaOS-UI `v0.4.322`. The step The update kept a copy before it passed on the three bundle legs that run it, with the new rule for the room the copy must leave. No leg runs the Docker cleanup: the new rules for what a container holds ran in the AppManagement tests and on Docker 29.10.1 in a throwaway setup before the release (CasaOS-AppManagement#146). Not seen: a real box, a phone, Safari on iPhone for the App Store window.

## [0.5.313] - 2026-12-11

Components: CasaOS `v0.4.165` (was `v0.4.164`), CasaOS-Gateway `v0.4.49` (was `v0.4.48`), CasaOS-UserService `v0.4.47` (was `v0.4.46`), CasaOS-UI `v0.4.321` (was `v0.4.320`). The others as in v0.5.312.

Docs: ReCasaOS/docs#37

### Added

- **Your own certificate for the dashboard's HTTPS port.** In **Settings**, **System**, **HTTPS certificate**, the owner imports a certificate chain and its private key, pasted or picked from files. The box checks that the key belongs to the certificate and says why when it refuses one, serves it for the names it covers and keeps its own certificate for any other name. The window shows the certificate's names, issuer and end date, in orange in its last 30 days and in red once expired. **Send browsers to HTTPS**, off by default, sends a browser that opens the dashboard by one of those names over HTTP to HTTPS. **Remove** puts the box's own certificate back and deletes the key. Over plain HTTP the import is off, since the key would cross the network unencrypted. ([ReCasaOS/CasaOS#176](https://github.com/ReCasaOS/CasaOS/issues/176), [ReCasaOS/CasaOS-Gateway#32](https://github.com/ReCasaOS/CasaOS-Gateway/pull/32), [ReCasaOS/CasaOS-UI#391](https://github.com/ReCasaOS/CasaOS-UI/pull/391))
- **Domains for apps, with a certificate from Let's Encrypt.** In **Settings**, **System**, **Domains**, the owner points a domain they own at an installed app, and the box serves it over HTTPS. The box checks the DNS record and port 80 first and says what is wrong in plain words, then gets a certificate from Let's Encrypt by HTTP-01 and renews it 30 days before its end; a certificate of one's own can be imported instead. A domain follows its app when its port changes. Once there is a domain, the dashboard answers the local network and VPN only, so a domain opens its app, never the dashboard; a first domain added from the internet, as on a rented server, leaves the dashboard open, and a console way back in is in the docs. ([ReCasaOS/CasaOS#294](https://github.com/ReCasaOS/CasaOS/issues/294), [ReCasaOS/CasaOS#296](https://github.com/ReCasaOS/CasaOS/pull/296), [ReCasaOS/CasaOS-Gateway#34](https://github.com/ReCasaOS/CasaOS-Gateway/pull/34), [ReCasaOS/CasaOS-UI#392](https://github.com/ReCasaOS/CasaOS-UI/pull/392))

### Changed

- **New recovery codes on an account without a password.** **Regenerate** keeps the session it is clicked in, signs out the other sessions and says so before the confirmation. After a sign-in with the last recovery code, the sign-in page shows the 8 new codes the box made, once, with **Copy**, **Download** and **I have saved these codes**, which opens the dashboard. ([ReCasaOS/CasaOS#254](https://github.com/ReCasaOS/CasaOS/issues/254), [ReCasaOS/CasaOS-UserService#28](https://github.com/ReCasaOS/CasaOS-UserService/pull/28), [ReCasaOS/CasaOS-UI#349](https://github.com/ReCasaOS/CasaOS-UI/pull/349))
- **Only the owner changes the gateway's settings.** Its port, routes, certificate and domains are changed by the owner's account or by the box's own services. ([ReCasaOS/CasaOS-Gateway#33](https://github.com/ReCasaOS/CasaOS-Gateway/pull/33))

### Proof

The release run 48826340258 signed and published the installer on 2026-12-11 and offered it to boxes as Latest, on its first attempt: 24 of its 25 jobs green. The optional leg Install on Armbian (x86, Trixie) stopped before it started a machine: Armbian's link for the image sent the download to a mirror that answered 404 for that file. The lock file of the release (`components.lock`) names CasaOS `v0.4.165`, CasaOS-AppManagement `v0.4.168`, CasaOS-Gateway `v0.4.49`, CasaOS-UserService `v0.4.47`, CasaOS-MessageBus `v0.4.34`, CasaOS-LocalStorage `v0.4.82` and CasaOS-UI `v0.4.321`. The first dry run of the release branch stopped at the check of the module catalogue builder: core `v0.4.165` reserves the route group `domains`, which the builder's copy of the list lacked; the list was mended in the release PR and the second dry run passed. No leg imports a certificate, adds a domain or signs in with a recovery code: the domains were run end to end before the release in Docker, with the Gateway, core, UserService and MessageBus of their branches and Pebble as the ACME server (CasaOS#296); the new recovery codes ran on the real stack in Docker in Edge with virtual authenticators (CasaOS-UI#349); the two dialogs were walked on the UI's mock. Not seen: a real box, a real domain with Let's Encrypt, Firefox, Safari.

## [0.5.312] - 2026-12-11

Components: CasaOS `v0.4.164` (was `v0.4.163`), CasaOS-AppManagement `v0.4.168` (was `v0.4.167`), CasaOS-UI `v0.4.320` (was `v0.4.319`). The others as in v0.5.311.

Docs: ReCasaOS/docs#36

### Added

- **Choose the network card the dashboard follows.** The network figures follow the card that carries the box's default route (**Automatic**), no longer the one that moved the most bytes since boot, which on a box with Ethernet and Wi-Fi both up was often the wrong one. On a box with several cards, the Network card of the new dashboard, its compact tile and the classic Network status widget have a menu to pick a card by its name, or Automatic again. The choice is kept for the account, no longer per browser as a position in the list, which pointed at another card when the order changed. When the default route leaves by a bridge, a bond, a VLAN or a VPN, Automatic follows the busiest card. ([ReCasaOS/CasaOS#291](https://github.com/ReCasaOS/CasaOS/issues/291), [ReCasaOS/CasaOS#301](https://github.com/ReCasaOS/CasaOS/pull/301), [ReCasaOS/CasaOS-UI#394](https://github.com/ReCasaOS/CasaOS-UI/pull/394))
- **Show all in an app's settings.** An entry at the top of the section list shows every section one under the other, as the settings were before their sections; picking a section goes back to one at a time, which stays the default. The browser remembers the choice. A port the box refuses now opens the tab of the service that publishes it. ([ReCasaOS/CasaOS#298](https://github.com/ReCasaOS/CasaOS/issues/298), [ReCasaOS/CasaOS-UI#396](https://github.com/ReCasaOS/CasaOS-UI/pull/396))

### Changed

- **The Storage card starts folded.** On a box with several drives the card listed four of them and grew taller than its neighbours, which stretched with empty space. It now gives the total and a button such as **9 drives** that unfolds every drive. ([ReCasaOS/CasaOS-UI#395](https://github.com/ReCasaOS/CasaOS-UI/pull/395))

### Fixed

- **An app's terminal follows the size of the window.** The shell of an app's container started at 100 columns and 30 lines whatever the window showed, and kept that size: in a narrower window a full screen program such as `nano` drew for a screen the browser did not show, so the line it edited was not always the line on screen, and a line could be deleted in place of another. The shell now starts at the size on screen and follows every change, full screen included. ([ReCasaOS/CasaOS#299](https://github.com/ReCasaOS/CasaOS/issues/299), [ReCasaOS/CasaOS-AppManagement#144](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/144), [ReCasaOS/CasaOS-UI#397](https://github.com/ReCasaOS/CasaOS-UI/pull/397))
- **A badge of words stays on the app's icon.** "New commits" on an app from Git, and other badges of two words, wrapped below their colour and over the icon and the app's name. They hold on one line now, and on the compact tiles the state of an app from Git goes in the tile's chip. ([ReCasaOS/CasaOS#300](https://github.com/ReCasaOS/CasaOS/issues/300), [ReCasaOS/CasaOS-UI#398](https://github.com/ReCasaOS/CasaOS-UI/pull/398))

### Proof

The release run 48767221208 signed and published the installer on 2026-12-11 and offered it to boxes as Latest, on its first attempt: 25 jobs green. The lock file of the release (`components.lock`) names CasaOS `v0.4.164`, CasaOS-AppManagement `v0.4.168`, CasaOS-Gateway `v0.4.48`, CasaOS-UserService `v0.4.46`, CasaOS-MessageBus `v0.4.34`, CasaOS-LocalStorage `v0.4.82` and CasaOS-UI `v0.4.320`. The CasaOS `v0.4.164` packages were built on the second attempt of their own run: the first stopped at the provenance step, on a `500` from Sigstore's transparency log, before anything was published. No leg picks a network card, opens an app's terminal, unfolds the Storage card or reads an app's settings: those were checked before the release by the tests of CasaOS#301, CasaOS-AppManagement#144 (on a real websocket and container shell) and CasaOS-UI#394 to #398, and the screens were looked at in a browser on the UI's mock. Not seen: a real box, Firefox, Safari.

## [0.5.311] - 2026-12-11

Components: CasaOS-AppManagement `v0.4.167` (was `v0.4.166`), CasaOS-UI `v0.4.319` (was `v0.4.318`). The others as in v0.5.310.

Docs: none, `apps/update-apps` says an app shows an Update badge when an update is waiting and `storage/files` says images open in a viewer that zooms and rotates: this release makes the box match them again.

### Fixed

- **An Update badge no longer stays on an app the check can no longer offer an update for.** The answer of a past check was kept for an app that now runs an image built on the box, or whose registry cannot be asked, such as one moved to an image of the owner's own: its badge stayed while the update lists no longer named it. Each check now forgets the answer of an app it cannot ask, and asks the update button again for one whose registry did not answer. ([ReCasaOS/CasaOS#297](https://github.com/ReCasaOS/CasaOS/issues/297), [ReCasaOS/CasaOS-AppManagement#143](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/143))
- **A picture opens again in Files.** Since the dashboard moved to Vite, the image viewer opened blank: its library's new major version takes the pictures from its content and no longer tells when it is ready, so no picture was drawn and the zoom and rotate buttons did nothing. The viewer is written for that version again. ([ReCasaOS/CasaOS#295](https://github.com/ReCasaOS/CasaOS/issues/295), [ReCasaOS/CasaOS-UI#393](https://github.com/ReCasaOS/CasaOS-UI/pull/393))

### Proof

The release run 48734358470 signed and published the installer on 2026-12-11, and the release was offered to boxes as Latest. Its first attempt published the installer as a pre-release and stopped there, on two legs that failed for their runner: the arm64 leg with Docker preinstalled found port 443 already taken on GitHub's runner (`bind: address already in use`), so the gateway served no HTTPS there, with the same gateway `v0.4.48` that passed that leg in v0.5.310; and on Rocky Linux 10, the step that adds a firewall and the newest kernel stopped in `dnf`, Rocky's appstream asking for an `rpm-libs` its BaseOS did not have yet, before any check of the box. The second attempt ran both legs again, green, then offered the release; 25 jobs green. The lock file of the release (`components.lock`) names CasaOS `v0.4.163`, CasaOS-AppManagement `v0.4.167`, CasaOS-Gateway `v0.4.48`, CasaOS-UserService `v0.4.46`, CasaOS-MessageBus `v0.4.34`, CasaOS-LocalStorage `v0.4.82` and CasaOS-UI `v0.4.319`; the `-v` of the CasaOS-AppManagement binary was checked by hand on amd64 before the release. No leg runs an app on an image built on the box or opens a picture in Files: those were checked before the release by the tests of CasaOS-AppManagement#143 and CasaOS-UI#393, and the viewer was looked at in a browser on the UI's mock. Not seen: a real box.

## [0.5.310] - 2026-12-10

Components: CasaOS-AppManagement `v0.4.166` (was `v0.4.164`), CasaOS-Gateway `v0.4.48` (was `v0.4.47`), CasaOS-LocalStorage `v0.4.82` (was `v0.4.81`), CasaOS-MessageBus `v0.4.34` (was `v0.4.33`), CasaOS-UserService `v0.4.46` (was `v0.4.45`), CasaOS-UI `v0.4.318` (was `v0.4.317`). The others as in v0.5.309.

Docs: none, no page of the docs says which image an update writes, what `-v` prints or how the Settings cards are laid out, so `apps/update-apps` and the Settings pages stay true.

### Fixed

- **An update keeps an image you chose from another repository than the store's.** When a store app's service ran an image from another repository than the store entry's (your own build such as `local/home-assistant`, or another project's image of the app), the update check compared version numbers only: a store version equal to or newer than yours was offered, and the update wrote the store's image over yours. Such a service is now kept on its own image, by the Update button, Update all and the nightly updates alike, and can still be updated from its own source; the update screen names the service it keeps. A store entry that only moves its image to another registry (Docker Hub to `lscr.io` or `ghcr.io`) keeps updating the apps it installed. ([ReCasaOS/CasaOS#292](https://github.com/ReCasaOS/CasaOS/issues/292), [ReCasaOS/CasaOS-AppManagement#141](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/141))
- **A store version behind yours is refused also when a digest pins it.** The check that refuses a store version older than the one an app runs read no tag in a reference pinned by digest, such as Big Bear's `ghcr.io/home-assistant/home-assistant:2026.11.0@sha256:…`, so a box on Home Assistant 2026.12.0 from that entry was offered 2026.11.0, and the update wrote it. The tag before the digest is now read: an older one is refused, a newer one or a rebuild of the same tag is offered as before. ([ReCasaOS/CasaOS#292](https://github.com/ReCasaOS/CasaOS/issues/292), [ReCasaOS/CasaOS-AppManagement#142](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/142))
- **Each service's `-v` names its release.** CasaOS-AppManagement, CasaOS-Gateway, CasaOS-LocalStorage, CasaOS-MessageBus and CasaOS-UserService printed a version written in their code long ago (`v0.4.4`, `v0.4.8`, `v0.4.19`); the release build now stamps the tag it builds, and a build without the stamp says `v0.0.0-dev`. Updates never used these strings. On the update that brings them, the installer log may say `No migration path found` for these services: nothing is migrated. ([ReCasaOS/CasaOS#293](https://github.com/ReCasaOS/CasaOS/issues/293), [ReCasaOS/CasaOS-AppManagement#140](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/140), [ReCasaOS/CasaOS-Gateway#31](https://github.com/ReCasaOS/CasaOS-Gateway/pull/31), [ReCasaOS/CasaOS-LocalStorage#56](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/56), [ReCasaOS/CasaOS-MessageBus#17](https://github.com/ReCasaOS/CasaOS-MessageBus/pull/17), [ReCasaOS/CasaOS-UserService#29](https://github.com/ReCasaOS/CasaOS-UserService/pull/29))
- **No gap under a short group of the Settings panel.** With the list of categories shown, the cards of a category sit in two columns that stack on their own, so a short group such as "Language and theme" no longer leaves a gap under it. ([ReCasaOS/CasaOS#269](https://github.com/ReCasaOS/CasaOS/issues/269), [ReCasaOS/CasaOS-UI#390](https://github.com/ReCasaOS/CasaOS-UI/pull/390))

### Proof

The release run 48641317211 signed and published the installer on 2026-12-10, and the release was offered to boxes as Latest. Its first attempt published the installer as a pre-release and stopped there: on the amd64 leg with Docker preinstalled, the step "A RAID array is one storage" ran out of its 15 minutes while the runner was still installing `linux-modules-extra` for `scsi_debug` from Ubuntu's mirror, before any check of the box. No change of this release touches storage. The second attempt ran that leg again, green, then offered the release; 25 jobs green. The lock file of the release (`components.lock`) names CasaOS `v0.4.163`, CasaOS-AppManagement `v0.4.166`, CasaOS-Gateway `v0.4.48`, CasaOS-UserService `v0.4.46`, CasaOS-MessageBus `v0.4.34`, CasaOS-LocalStorage `v0.4.82` and CasaOS-UI `v0.4.318`; the `-v` of each service's published binary was checked by hand on amd64 before the release. No leg runs an app pinned by tag and digest or made in the dashboard under a store app's name: those were checked before the release by the tests of CasaOS-AppManagement#141 and #142. Not seen: a real box.

## [0.5.309] - 2026-12-10

Components: CasaOS-LocalStorage `v0.4.81` (was `v0.4.80`), CasaOS-AppManagement `v0.4.164` (was `v0.4.163`). The others as in v0.5.308.

### Fixed

- **An NVMe drive's temperature on the dashboard is of now again.** The dashboard took it from a SMART read kept for a day, which only the disk alerts refreshed, so on a box without them it did not move. An NVMe drive's temperature now comes from the kernel's own sensor, read without running smartctl; on a kernel without that sensor, an NVMe drive's SMART read is kept ten minutes instead of a day. Hard disks keep the day, so that sleeping disks are left alone. Virtual devices such as zram are no longer asked for SMART. ([ReCasaOS/CasaOS#290](https://github.com/ReCasaOS/CasaOS/issues/290), [ReCasaOS/CasaOS-LocalStorage#55](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/55))
- **An app made in the dashboard is no longer updated from a store app of the same name.** An app created in the dashboard's own form (Custom install, or an imported compose file edited there) was compared with the app store's entry that shares its name, an entry it never came from: an app named `homeassistant` running a newer Home Assistant was told of the store's older version, and one running an older version would have been switched to the store's image. Such an app now follows only its own image's registry: the badge, its Update button, Update all, the nightly updates and the list of apps to update agree. ([ReCasaOS/CasaOS#292](https://github.com/ReCasaOS/CasaOS/issues/292), [ReCasaOS/CasaOS-AppManagement#139](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/139))

### Proof

The release run 48605790015 signed and published the installer on 2026-12-10, and the release was offered to boxes as Latest. Its first attempt published the installer as a pre-release and stopped there: the arm64 leg with Docker preinstalled found port 443 already taken on GitHub's runner (`bind: address already in use`), so the gateway served no HTTPS there, with the same gateway `v0.4.47` that passed that leg in v0.5.308. The second attempt ran that leg again, green, then offered the release; 25 jobs green. The lock file of the release (`components.lock`) names CasaOS `v0.4.163`, CasaOS-LocalStorage `v0.4.81`, CasaOS-AppManagement `v0.4.164` and CasaOS-UI `v0.4.317`. No leg has an NVMe drive or an app made in the dashboard under a store app's name: those were checked before the release by the tests of CasaOS-LocalStorage#55 (hwmon and smartctl fixtures) and CasaOS-AppManagement#139. Not seen: a real box, real disks.

## [0.5.308] - 2026-12-10

Components: CasaOS `v0.4.163` (was `v0.4.162`), CasaOS-LocalStorage `v0.4.80` (was `v0.4.79`), CasaOS-AppManagement `v0.4.163` (was `v0.4.162`), CasaOS-UI `v0.4.317` (was `v0.4.316`). The others as in v0.5.307.

Docs: none yet; the pages on Alerts and on Git apps will follow.

### Added

- **Alerts on an NVMe drive's own health.** Beside the temperature, sector and SMART alerts of v0.5.307, an NVMe drive is now followed through its health log: an alert when its spare space falls under the threshold its maker set, one for each critical warning it raises (temperature, reliability degraded, media read-only, volatile memory backup failed...), saying what to do, and one when it has used 90 %, then 100 %, of the life its maker rates it for. Warnings and spare space tell when they are back to normal; wear does not go back. ([ReCasaOS/CasaOS#278](https://github.com/ReCasaOS/CasaOS/issues/278), [ReCasaOS/CasaOS-LocalStorage#54](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/54), [ReCasaOS/CasaOS#289](https://github.com/ReCasaOS/CasaOS/pull/289))
- **An Override tab for apps deployed from Git.** The owner edits, in the app's settings, the compose override file beside the repository's compose file (`docker-compose.override.yml` beside `docker-compose.yml`): extra volumes, environment, `x-casaos` icon and title, without a terminal and without touching a tracked file. Applying checks the file with the repository's compose files, warns before saving one that gives a service privileged mode, host networking or devices, then starts the app again on its current build, without rebuilding; if it does not start, the previous override is put back. Git updates keep the file and read it. The tab says when the repository tracks a file of that name, and when `COMPOSE_FILE` in the `.env` leaves it out. Backups do not hold the override yet. ([ReCasaOS/CasaOS#287](https://github.com/ReCasaOS/CasaOS/issues/287), [ReCasaOS/CasaOS-AppManagement#138](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/138), [ReCasaOS/CasaOS-UI#387](https://github.com/ReCasaOS/CasaOS-UI/pull/387))
- **Add a variable to an app's `.env` without its syntax.** Above the editor of the `.env` tab, a Name, a Value and an Add button write the line for you, quoted when the value needs it; a name already there gets its line changed instead of a second one. Nothing is saved before Apply. ([ReCasaOS/CasaOS#275](https://github.com/ReCasaOS/CasaOS/issues/275), [ReCasaOS/CasaOS-UI#388](https://github.com/ReCasaOS/CasaOS-UI/pull/388))

### Changed

- **Frosted glass on the menus and the Settings panel.** The account menu, the app menu, the sort and "+" menus above the apps, the wallpaper's right-click menu and the Settings panel are frosted glass, in the light and the dark theme, like the dashboard's cards. Phones, browsers without the blur and a system set to reduce transparency keep solid menus, and so do the large windows. ([ReCasaOS/CasaOS#273](https://github.com/ReCasaOS/CasaOS/issues/273), [ReCasaOS/CasaOS-UI#389](https://github.com/ReCasaOS/CasaOS-UI/pull/389))

### Proof

The release run 48558493546 signed and published the installer on 2026-12-10, and the release was offered to boxes as Latest. Its first attempt stopped before signing, nothing published: GitHub answered 504 six times in a row for the `checksums.txt` of CasaOS-Gateway `v0.4.47`, a pin unchanged since earlier releases; the second attempt ran every job, 25 green, every install-check leg at its first try, the optional ones included. The lock file of the release (`components.lock`) names CasaOS `v0.4.163`, CasaOS-LocalStorage `v0.4.80`, CasaOS-AppManagement `v0.4.163` and CasaOS-UI `v0.4.317`. No leg has an NVMe drive in trouble, an override saved from the new tab, or the menus seen in a browser: those were checked before the release by the tests of CasaOS-LocalStorage#54 and CasaOS#289 (smartctl fixtures), CasaOS-AppManagement#138 and CasaOS-UI#387, CasaOS-UI#388 (its quoting checked against compose's own parser), and CasaOS-UI#389 with screenshots on a mock. Not seen: a real box, real disks.

## [0.5.307] - 2026-12-10

Components: CasaOS `v0.4.162` (was `v0.4.161`), CasaOS-LocalStorage `v0.4.79` (was `v0.4.78`), CasaOS-AppManagement `v0.4.162` (was `v0.4.161`), CasaOS-UI `v0.4.316` (was `v0.4.315`). The others as in v0.5.306.

Docs: none yet; the pages on Alerts and on Git apps will follow.

### Added

- **Alerts on the disks' health.** With an alert channel set and the Disks category on, the box reads every disk's SMART every 15 minutes, without ever waking a disk that sleeps, and tells you when a disk is too hot, when its count of bad sectors goes up (reallocated, pending or uncorrectable sectors, or an NVMe drive's media errors), and when a disk whose SMART could be read can no longer be read. Settings, Alerts has two new thresholds: a hard disk is too hot from 50 °C, an SSD or NVMe drive from 70 °C, both adjustable. A temperature alert is resolved once the disk is 5 °C under its threshold. Disks are followed by their serial number. ([ReCasaOS/CasaOS#278](https://github.com/ReCasaOS/CasaOS/issues/278), [ReCasaOS/CasaOS-LocalStorage#53](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/53), [ReCasaOS/CasaOS#282](https://github.com/ReCasaOS/CasaOS/pull/282), [ReCasaOS/CasaOS-UI#383](https://github.com/ReCasaOS/CasaOS-UI/pull/383))
- **The env files a Git app's clone lacks, written with its first deployment.** When the compose file of an app deployed from Git reads an `env_file` the repository does not have (such as `backend/.env` beside a committed `backend/env.example`), the app's window shows it before the first deployment, prefilled from the example beside it, and the box writes it with the deployment. No terminal needed. ([ReCasaOS/CasaOS#286](https://github.com/ReCasaOS/CasaOS/issues/286), [ReCasaOS/CasaOS-AppManagement#137](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/137), [ReCasaOS/CasaOS-UI#386](https://github.com/ReCasaOS/CasaOS-UI/pull/386))
- **Each drive on the Storage card.** From two drives on, the Storage card of the new dashboard lists every drive with its name, what it holds and a bar, red when the drive is almost full; four at most, then a `+N` line. ([ReCasaOS/CasaOS-UI#375](https://github.com/ReCasaOS/CasaOS-UI/pull/375))

### Proof

The release run 48526551786 signed and published the installer on 2026-12-10, and the release was offered to boxes as Latest. Every install-check leg was green at its first try, the optional ones included, among them the Alerts step and the deployment of an app from its git repository. The lock file of the release (`components.lock`) names CasaOS `v0.4.162`, CasaOS-LocalStorage `v0.4.79`, CasaOS-AppManagement `v0.4.162` and CasaOS-UI `v0.4.316`. No leg has a disk that runs hot or loses sectors, nor a repository whose compose file reads an env_file it lacks: those were checked before the release by the tests of CasaOS-LocalStorage#53 and CasaOS#282 (smartctl fixtures), CasaOS-AppManagement#137 and CasaOS-UI#386, and the Storage card of CasaOS-UI#375 on a mock. Not seen: a real box, real disks.

## [0.5.306] - 2026-12-10

Components: CasaOS `v0.4.161` (was `v0.4.160`), CasaOS-AppManagement `v0.4.161` (was `v0.4.160`), CasaOS-UI `v0.4.315` (was `v0.4.314`). The others as in v0.5.305. Holds everything v0.5.305 added: v0.5.305 was never offered to boxes.

Docs: none yet.

### Fixed

- **A backup destination saved through the API to a plain folder works again.** In v0.5.305 checking, using or purging such a destination failed with an error 500; a folder destination saved before drives were remembered is used as before, and a line in the log says to save it again for the drive check. This is what stopped v0.5.305 at its install check. ([ReCasaOS/CasaOS-AppManagement#134](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/134))
- **A folder left out of backups no longer drops the whole folder an app mounts.** When an excluded folder sat inside a larger folder an app mounts, the larger folder was left out whole and the backup held only the compose file. Now the rest is copied and only the excluded folder is left out, and a restore does not write into it. A backup that ends up with none of the app's data shows **Done, no data** with the reason, and does not count for retention. ([ReCasaOS/CasaOS#284](https://github.com/ReCasaOS/CasaOS/issues/284), [ReCasaOS/CasaOS-AppManagement#135](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/135), [ReCasaOS/CasaOS-UI#384](https://github.com/ReCasaOS/CasaOS-UI/pull/384))
- **App settings open for a port written with a .env reference.** A compose file with a port such as `"${API_PORT:-8000}:${API_PORT:-8000}"` gave an error 500 when its settings were opened. The reference is now kept as written; the container port shows the number it stands for and is changed in the .env. ([ReCasaOS/CasaOS#285](https://github.com/ReCasaOS/CasaOS/issues/285), [ReCasaOS/CasaOS-AppManagement#136](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/136), [ReCasaOS/CasaOS-UI#385](https://github.com/ReCasaOS/CasaOS-UI/pull/385))
- **A protected share no longer shuts the guest shares.** Creating a share protected by an account refused macOS, Time Machine and smbclient on every guest share. The guest shares now keep working next to a protected one, and a box already in that state is fixed at the next start. With both kinds of share, a client has to connect to the protected share with its account's name. ([ReCasaOS/CasaOS#283](https://github.com/ReCasaOS/CasaOS/issues/283), [ReCasaOS/CasaOS#288](https://github.com/ReCasaOS/CasaOS/pull/288))
- **A stalled download no longer holds an install or update for hours.** The installer's downloads now give up after 15 s without a connection or 60 s without data, then retry, instead of waiting up to about 2 h 30. A slow download that still moves is not cut. ([ReCasaOS/CasaOS-Install#616](https://github.com/ReCasaOS/CasaOS-Install/issues/616), [ReCasaOS/CasaOS-Install#620](https://github.com/ReCasaOS/CasaOS-Install/pull/620))

### Proof

The release run 48491105812 signed and published the installer on 2026-12-10, and the release was offered to boxes as Latest. Every install-check leg was green at its first try, the optional ones included. The step that stopped v0.5.305, a backup destination saved through the API to a plain folder and then checked, passed on the legs that run it. The lock file of the release (`components.lock`) names CasaOS `v0.4.161`, CasaOS-AppManagement `v0.4.161` and CasaOS-UI `v0.4.315`. No leg makes a nested backup exclusion, a `${VAR}` container port, a protected share next to a guest share or a stalled download: those were checked before the release by the tests of CasaOS-AppManagement#135 (with real restic and rclone runs), CasaOS-AppManagement#136, CasaOS#288 and CasaOS-Install#620. Not seen: a real box, a real Mac.

## [0.5.305] - 2026-12-10

Never offered to boxes: its install check failed on a backup destination saved through the API (fixed in v0.5.306).

Components: CasaOS `v0.4.160` (was `v0.4.159`), CasaOS-AppManagement `v0.4.160` (was `v0.4.159`), CasaOS-UI `v0.4.314` (was `v0.4.313`). The others as in v0.5.304.

Docs: none yet; the pages on Alerts and on backup destinations will follow.

### Added

- **A drive of the box as a backup destination.** Backups can now go to a folder on a drive of the box itself (under /media, /mnt or /DATA), such as a USB drive kept for backups. When the destination is saved, the box remembers which drive is mounted there; before every backup, check and sync, and every couple of seconds while copying, it makes sure that same drive is still there. If the drive is unplugged or another one is mounted in its place, the run is refused or stopped with the usual backup-failed alert, so backups never land on the system disk. A run also needs at least 1 GB free on the drive. A folder on the system disk itself is refused. Regular and restic backups, schedules, retention and restore work as with the other destinations. ([ReCasaOS/CasaOS#280](https://github.com/ReCasaOS/CasaOS/issues/280), [ReCasaOS/CasaOS-AppManagement#133](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/133), [ReCasaOS/CasaOS-UI#382](https://github.com/ReCasaOS/CasaOS-UI/pull/382))
- **Choose the address alert messages link to.** Settings, Alerts has an optional **Link in the messages**: an IP, a host name with an optional port, or an http/https URL (a reverse-proxy path is kept). Alert messages and their links to the logs then use it instead of the address the box picks. Left empty, nothing changes. On a box with several network cards the box picks the first card in alphabetical order, which is not always the one people use. ([ReCasaOS/CasaOS#279](https://github.com/ReCasaOS/CasaOS/issues/279), [ReCasaOS/CasaOS#281](https://github.com/ReCasaOS/CasaOS/pull/281), [ReCasaOS/CasaOS-UI#381](https://github.com/ReCasaOS/CasaOS-UI/pull/381))

install check: failed (run 48461011019), the backup destination step on three legs

## [0.5.304] - 2026-12-10

Components: CasaOS-UI `v0.4.313` (was `v0.4.311`; `v0.4.312` was tagged but never published). The others as in v0.5.303.

Docs: none yet; the pages on an app's settings, the app menu and App launching will follow.

### Changed

- **An app's menu in sections.** The menu of an app card groups its entries in labelled sections, in the style of the Settings menu, and works from the keyboard: arrows move in it, Escape closes it and gives the focus back to its button. ([ReCasaOS/CasaOS#273](https://github.com/ReCasaOS/CasaOS/issues/273), [ReCasaOS/CasaOS-UI#372](https://github.com/ReCasaOS/CasaOS-UI/pull/372), [ReCasaOS/CasaOS-UI#379](https://github.com/ReCasaOS/CasaOS-UI/pull/379))
- **An app's settings window, second round.** The head shows only the app's name, with a green, yellow or red dot for its state instead of the "Running" badge; the tabs sit on one line (it scrolls sideways on a phone); a line separates the section list from the options. The **Compose** tab has **Validate** (the local checks and the dry run the box already does; an error points to its line) and **Copy**. The Environment tab is now **Environment (.env)**, with **Hide values** and **Import .env file** (the import fills the editor; **Apply** still saves it). ([ReCasaOS/CasaOS#275](https://github.com/ReCasaOS/CasaOS/issues/275), [ReCasaOS/CasaOS-UI#376](https://github.com/ReCasaOS/CasaOS-UI/pull/376))
- **Open every installed app in a new tab, on every device.** Settings, App launching has a new switch, **Open installed apps in a new tab**: every installed app opens in a new tab, apps installed later included, while the built-in ones (Files, App Store, Statistics...) stay inside. The App launching choices are now kept on the box for the account, not only in one browser. ([ReCasaOS/CasaOS#276](https://github.com/ReCasaOS/CasaOS/issues/276), [ReCasaOS/CasaOS-UI#378](https://github.com/ReCasaOS/CasaOS-UI/pull/378))

### Fixed

- **The three-lines button did nothing on a phone.** In portrait, the button at the left of the top bar opens the side panel of the classic home screen; the Beta home has no side panel, so there it did nothing. It now shows only with the classic home. ([ReCasaOS/CasaOS#277](https://github.com/ReCasaOS/CasaOS/issues/277), [ReCasaOS/CasaOS-UI#377](https://github.com/ReCasaOS/CasaOS-UI/pull/377))

### Proof

The release run 48432625154 signed and published the installer on 2026-12-10, and the release was offered to boxes as Latest. Every install-check leg was green at its first try, the optional ones included (Rocky Linux and AlmaLinux 9 and 10, Armbian x86 and arm64, Raspberry Pi OS). The lock file of the release (`components.lock`) names CasaOS-UI `v0.4.313`. No leg opens an app's menu, its settings window or App launching: the changes were checked before the release by CasaOS-UI tests (the menu sections and its keyboard, with the Escape focus case of CasaOS-UI#379; the settings window head, tabs, Validate, Copy, Hide values and the .env import in CasaOS-UI#376; the button's breakpoint in CasaOS-UI#377; the account-kept App launching choice in CasaOS-UI#378) and on a stub. Not seen: a real box, a real phone, two devices on one account.

## [0.5.303] - 2026-12-09

Components: CasaOS-UI `v0.4.311` (was `v0.4.310`). The others as in v0.5.302.

Docs: ReCasaOS/docs#34

### Changed

- **An app's settings as a list of sections.** The **Settings** tab of an app's settings window shows its sections (Image, General, Network, Volumes, Environment, Devices and command, Resources, Container) as a list, one shown at a time, in the style of the Settings menu. Each entry keeps its one-line summary; a section with a field to correct turns red, and a failed save opens it. A bar at the bottom says whether something changed, with **Discard** and **Save and apply** (it recreates only the containers whose definition changed, so it is not a full restart). The Environment section has a filter. Leaving the tab with unsaved changes now asks first. On a phone the sections become a row of pills and the fields go to one column. Nothing changes in the compose file that is written. ([ReCasaOS/CasaOS#275](https://github.com/ReCasaOS/CasaOS/issues/275), [ReCasaOS/CasaOS-UI#373](https://github.com/ReCasaOS/CasaOS-UI/pull/373))
- **More apps get an icon of their own.** When a Docker image is typed in the install or settings form, or a compose file without CasaOS details is imported, the icon is now looked up on [dashboardicons.com](https://dashboardicons.com/) first, and on icon.casaos.io only when dashboardicons has none. On the 183 apps of the CasaOS store, the guess finds an icon for 119 apps instead of 65. Installed apps keep the icon they have. ([ReCasaOS/CasaOS-UI#374](https://github.com/ReCasaOS/CasaOS-UI/pull/374))

### Proof

The release run 48361272953 signed and published the installer on 2026-12-09, and the release was offered to boxes as Latest. Every install-check leg was green, the optional ones included (Rocky Linux and AlmaLinux 9 and 10, Armbian x86 and arm64, Raspberry Pi OS); one leg, Ubuntu 26.04, failed at its first try because Ubuntu's security mirror answered 404 for a package samba needs (`libcups2t64`), before anything of the release ran, and it was green when run again with nothing changed. The lock file of the release (`components.lock`) names CasaOS-UI `v0.4.311`. No leg opens an app's settings nor types an image: both changes were checked before the release by CasaOS-UI tests (the section list in CasaOS-UI#373; the icon guess, its fallback and the guard against a late answer in CasaOS-UI#374) and in the UI on a stub (the form falls back on icon.casaos.io for `pihole/pihole`, keeps dashboardicons for `jellyfin/jellyfin`). Not seen: a real box.

## [0.5.302] - 2026-12-09

Components: CasaOS `v0.4.159` (was `v0.4.158`). The others as in v0.5.301.

Docs: none; the pages on System packages do not describe the reboot notice.

### Fixed

- **The reboot notice of System packages stayed after a reboot.** After a package update that needed a reboot, the System packages window kept its yellow "a reboot is needed" notice for good, whether the box was restarted from ReCasaOS or over SSH: the notice also read a line of the last update's log, and that log survives a reboot. The notice now follows only the system's own marker, which a reboot clears, so it shows while a reboot is really pending and goes away after it. Boxes whose log already holds that line are fixed too. ([ReCasaOS/CasaOS#272](https://github.com/ReCasaOS/CasaOS/issues/272), [ReCasaOS/CasaOS#274](https://github.com/ReCasaOS/CasaOS/pull/274))

### Proof

The release run 48300851462 signed and published the installer on 2026-12-09, and the release was offered to boxes as Latest. Every install-check leg was green, the optional ones included (Rocky Linux and AlmaLinux 9 and 10, Armbian x86 and arm64, Raspberry Pi OS); one leg, the published bundle on amd64 with the current Docker, failed at its first try because port 443 was already taken on the runner when the gateway started, so the gateway served no HTTPS, and it was green when run again with nothing changed. The lock file of the release (`components.lock`) names CasaOS `v0.4.159`. No leg reboots a box after a package update: the fix was checked before the release by a CasaOS test that fails without it (a log holding the reboot line, and no reboot marker, gives no notice) and by the existing test with the marker present. Not seen: a real box, the reporter's Oracle Cloud VM.

## [0.5.301] - 2026-12-09

Components: CasaOS-UI `v0.4.310` (was `v0.4.309`). The others as in v0.5.300.

Docs: none; the pages on the dashboard do not say which network interface the network figures follow.

### Fixed

- **The network figures stayed at 0 on a phone.** The network card and the health strip of the dashboard follow one network interface, the one picked in the card's menu, and that pick is kept by each browser. A browser where nothing had been picked, such as a phone, followed the first interface of the list, which on a box with two ports can be the one with no cable: the figures stayed at 0 Bytes/s there while a computer showed the real traffic. With nothing picked, the dashboard now follows the interface that has carried the most traffic, and keeps it while the page is open, as long as it is still there. A pick made in the card's menu still wins at once. ([ReCasaOS/CasaOS#270](https://github.com/ReCasaOS/CasaOS/issues/270), [ReCasaOS/CasaOS-UI#369](https://github.com/ReCasaOS/CasaOS-UI/pull/369), [ReCasaOS/CasaOS-UI#370](https://github.com/ReCasaOS/CasaOS-UI/pull/370))
- **The network card when the interfaces change.** A pick kept for an adapter that has since been unplugged made the network card fail and emptied the whole side panel. When an interface took the place of another in the list, its curve inherited the other's points and its first rate was wrong; rates are now worked out from the same interface's previous sample. Going to another interface and back no longer drops the live points of its curve, nor reads the history again. ([ReCasaOS/CasaOS-UI#369](https://github.com/ReCasaOS/CasaOS-UI/pull/369), [ReCasaOS/CasaOS-UI#370](https://github.com/ReCasaOS/CasaOS-UI/pull/370), [ReCasaOS/CasaOS-UI#371](https://github.com/ReCasaOS/CasaOS-UI/pull/371))

### Proof

The release run 48289246868 signed and published the installer on 2026-12-09, and the release was offered to boxes as Latest. Every install-check leg was green at the first try, the optional ones included (Rocky Linux and AlmaLinux 9 and 10, Armbian x86 and arm64, Raspberry Pi OS). The lock file of the release (`components.lock`) names CasaOS-UI `v0.4.310`. No leg reads the network figures of the dashboard: the fixes were checked before the release by the CasaOS-UI tests (each written to fail first) and in a browser against the mock server at phone and desktop width, with two interfaces whose traffic changes lead. Not seen: a real box with two ports, the reporter's phone, the live points of a curve after switching interface in a real browser (tests only).

## [0.5.300] - 2026-12-08

Components: CasaOS-UI `v0.4.309` (was `v0.4.308`). The others as in v0.5.299.

Docs: none; the pages on the Settings menu describe its categories and its search, not what the menu does when a window closes.

### Changed

- **The Settings menu comes back when a window of it closes.** Opening a setting that has its own window (Global variables, Accounts, Alerts and the others) shut the menu, which had to be reopened for each setting. The menu now comes back when the window closes, on the category it was on, with the search as it was, and on a phone inside that category; the row that opened the window has the focus again. It stays shut when the window led to another page, when another window is still open over it, or when the window was not opened from the menu. ([ReCasaOS/CasaOS#269](https://github.com/ReCasaOS/CasaOS/issues/269), [ReCasaOS/CasaOS-UI#367](https://github.com/ReCasaOS/CasaOS-UI/pull/367), [ReCasaOS/CasaOS-UI#368](https://github.com/ReCasaOS/CasaOS-UI/pull/368))

### Fixed

- **The search of the Settings menu on a phone.** The magnifier of the search field was tiny on a touch screen and sat in the top corner of the field. It is now a full-size icon centred in the field, and the text typed is large enough that an iPhone no longer zooms in on the field. ([ReCasaOS/CasaOS-UI#366](https://github.com/ReCasaOS/CasaOS-UI/pull/366))

### Proof

The release run 48155100704 signed and published the installer on 2026-12-08, and the release was offered to boxes as Latest. Every install-check leg was green at the first try, the optional ones included (Rocky Linux and AlmaLinux 9 and 10, Armbian x86 and arm64, Raspberry Pi OS). The lock file of the release (`components.lock`) names CasaOS-UI `v0.4.309`. No leg opens the Settings menu: the return of the menu was checked before the release by the CasaOS-UI tests, one of them with the real menu and a real window, and in a browser against the mock server (Global variables, Accounts, Fleet, API widgets with its editor over it, the Web UI port closed with Escape, a confirmation closed with Escape, and Private registries at a phone width); the magnifier was measured there at a phone width. Not seen: a real box, a real phone, Firefox and Safari; saving a new port, running an update and closing its log were read in the code, not walked.

## [0.5.299] - 2026-12-08

Components: as in v0.5.298.

Docs: none, the statistics FAQ does not list the cause words.

### Changed

- **A failed services' check says which service did not run.** When the check at the end of an install or an update fails, the anonymous statistics now carry, with the step `services`, the service that did not run, as a word of a closed list (`gateway_not_running`, `message_bus_not_running`, `user_service_not_running`, `local_storage_not_running`, `app_management_not_running`, `rclone_not_running`, `casaos_not_running`), never the text of an error. Until now only the Docker steps named a cause. ([ReCasaOS/CasaOS-Install#604](https://github.com/ReCasaOS/CasaOS-Install/pull/604))

### Proof

The release run 48127709597 signed and published the installer on 2026-12-08, and the release was offered to boxes as Latest. Every install-check leg was green at the first try except the optional Raspberry Pi OS 32-bit leg, which never booted its machine: the runner's own apt got 404s from Ubuntu's ports mirror (gst-plugins-base) while installing the tools of the leg. The tests of the services' check (`scripts/test-install-undo.sh`) show the cause it now leaves; no leg makes a service fail, so the cause has not been seen coming from a real box yet.

## [0.5.298] - 2026-12-08

Components: CasaOS-UI `v0.4.308` (was `v0.4.307`). The others as in v0.5.297.

Docs: none yet; the pages that show the Settings menu still carry the three-column captures and will be redone on this release.

### Changed

- **The Settings menu is sorted into categories.** The three long columns give way to seven categories: Display, System, Storage and backups, Docker and apps, Accounts and access, Monitoring, Updates. On a PC the list sits on the left and the open category on the right, its rows grouped in cards; on a phone the list comes first and a category opens over it, with a link to go back. Every row is still there, in one category only, and none changes what it does. The arrow keys, Home and End move between categories, the menu reopens on the category last used, and Updates carries the version and the dot that says an update waits. An account that may not change settings keeps Display alone. ([ReCasaOS/CasaOS#269](https://github.com/ReCasaOS/CasaOS/issues/269), [ReCasaOS/CasaOS-UI#361](https://github.com/ReCasaOS/CasaOS-UI/pull/361))
- **The buttons of the Settings menu say what they do.** A button that opens a window of settings reads **Configure**: Wallpaper, WebUI Port, Docker data and Automatic app updates now follow that word. Docker cleanup reads **Clean up…**, the dots saying that a window comes before anything is deleted. ([ReCasaOS/CasaOS-UI#363](https://github.com/ReCasaOS/CasaOS-UI/pull/363))

### Added

- **Search in the Settings menu.** A field at the top of the menu finds a setting by its name, in the language shown or in English, case and accents ignored, and by a few usual words such as smb or 2fa. Every category with a match shows under its title; `/` puts the cursor in the field. ([ReCasaOS/CasaOS-UI#362](https://github.com/ReCasaOS/CasaOS-UI/pull/362))
- **The Settings menu in every language.** The 28 languages other than English, French and Brazilian Portuguese get the words of the menu they lacked, and Brazilian Portuguese its three missing labels (Global variables, Private registries, Address monitoring). These translations were not read by native speakers: corrections are welcome. ([ReCasaOS/CasaOS-UI#364](https://github.com/ReCasaOS/CasaOS-UI/pull/364))

### Fixed

- **Files on a phone: the menu opens in the Files window.** With Files open as a window over the dashboard, a tap on the menu button showed nothing: the list of places (Root, Shared, Trash and the others) slid in behind the window. It now opens inside the window, over the file list, and closes on a tap beside it, on Escape or once a place is picked. The same goes for FilesDrop, Shared and Trash. ([ReCasaOS/CasaOS#268](https://github.com/ReCasaOS/CasaOS/issues/268), [ReCasaOS/CasaOS-UI#360](https://github.com/ReCasaOS/CasaOS-UI/pull/360))

### Proof

The release run 48119664743 signed and published the installer on 2026-12-08, and the release was offered to boxes as Latest. Every install-check leg was green at the first try, the optional ones included (Rocky Linux and AlmaLinux 9 and 10, Armbian x86 and arm64, Raspberry Pi OS). The lock file of the release (`components.lock`) names CasaOS-UI `v0.4.308`. No leg opens the Settings menu or Files at a phone width: both were checked before the release by the CasaOS-UI tests and in a browser against the mock server (the menu on a PC and at a phone width, search, the keyboard; the Files window at 390 px, FilesDrop, Shared and Trash included). Not seen: a real box, a real phone, a tablet width for the menu, and the 28 added languages read by native speakers.

## [0.5.297] - 2026-12-08

Components: CasaOS-AppManagement `v0.4.159` (was `v0.4.158`), CasaOS-UI `v0.4.307` (was `v0.4.306`). The others as in v0.5.296.

Docs: none yet; the page owed on rebuilding an app's images will describe the card.

### Fixed

- **Rebuild images says what it is doing.** The progress card of a rebuild stayed on "Starting update" with an empty bar for as long as the build ran, which is minutes on a real stack. It now reads **Building the images**, with the step the build is on below it (the service, the step's number, the command) and a bar that follows the steps, then moves on to the start of the app. ([ReCasaOS/CasaOS-AppManagement#132](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/132), [ReCasaOS/CasaOS-UI#359](https://github.com/ReCasaOS/CasaOS-UI/pull/359))

### Proof

The release run 48038904829 signed and published the installer on 2026-12-08, and the release was offered to boxes as Latest. Every install-check leg was green at the first try (Rocky Linux and AlmaLinux 9 and 10, Armbian x86 and Raspberry Pi OS included) except the optional Armbian arm64 leg, which never started its install: Armbian's download link answered 403 for the image. The lock file of the release (`components.lock`) names CasaOS-AppManagement `v0.4.159` and CasaOS-UI `v0.4.307`. No leg rebuilds an app: the steps were checked before the release by the CasaOS-AppManagement tests (the lines of a real build output turned into steps) and the CasaOS-UI tests (the card's line). The card has not been seen on a real build yet.

## [0.5.296] - 2026-12-08

Components: CasaOS-UI `v0.4.306` (was `v0.4.305`). The others as in v0.5.295.

Docs: the Statistics page describes the switch ([ReCasaOS/docs#28](https://github.com/ReCasaOS/docs/pull/28)).

### Added

- **The processor as a percent of the machine, in Statistics.** A switch next to the periods shows a processor percent either as Docker gives it, a percent of one core (0 to 400 % on four cores, still the default), or as a percent of the whole machine (0 to 100 %). It applies to the list, the apps summed from their containers, the figure, the charts, their (max) lines, the limit line and the table. The chart says which percent it shows, and the choice is kept for each account. Alert thresholds are not changed: the Alert settings now say what a processor threshold is compared with (the container's limit, or the machine when it has none; the machine; a virtual machine's own processors). ([ReCasaOS/CasaOS-UI#358](https://github.com/ReCasaOS/CasaOS-UI/pull/358), requested in [ReCasaOS/CasaOS#267](https://github.com/ReCasaOS/CasaOS/issues/267))

### Proof

The release run 48024576143 signed and published the installer on 2026-12-08; every install-check leg was green at the first try (Rocky Linux and AlmaLinux 9 and 10, Armbian and Raspberry Pi OS included), and the release was offered to boxes as Latest. The lock file of the release (`components.lock`) names CasaOS-UI `v0.4.306`. No leg opens Statistics: the switch was checked before the release by the CasaOS-UI tests and on a dashboard mock, where the list, the figure, the charts and the table change to a percent of the machine and the chart caption says so. It has not been seen on a real box yet, and keeping the choice after a reload is proven by tests only.

## [0.5.295] - 2026-12-08

Components: CasaOS-UI `v0.4.305` (was `v0.4.304`). The others as in v0.5.294.

Docs: none; the screens the docs describe are the desktop ones, which do not change.

### Fixed

- **The new dashboard on a phone.** The app filters (All, Running, Stopped, Updates) get their own row under the title instead of a column of squeezed circles. The "Drag icons to sort" tip, which ran off the screen, is no longer shown on a phone, where icons cannot be dragged. A last tile alone on its row (Network with three tiles) takes the whole width, so its rate stays on one line. The graphics card chosen for the top of the home now shows as a tile on a phone too; it was left out. ([ReCasaOS/CasaOS-UI#355](https://github.com/ReCasaOS/CasaOS-UI/pull/355))

### Changed

- **A lighter top and app list on a phone.** The beta bar fits on one line: the Beta tag stays, and "Back to the classic dashboard" becomes an icon. The system support badge shows its icon alone while the end of support is far off; an end that is near keeps its words. App cards are shorter, and their version line is left to the app's settings. ([ReCasaOS/CasaOS-UI#355](https://github.com/ReCasaOS/CasaOS-UI/pull/355))

install check: result added after the check

## [0.5.294] - 2026-12-08

Components: CasaOS-UI `v0.4.304` (was `v0.4.303`). The others as in v0.5.293.

Docs: none yet; a line on MEGA in the backup destinations page is owed.

### Added

- **MEGA as a backup destination.** **Backup destinations** now offers **MEGA**, filled in with the account's email (`user`), its password (`pass`, kept hidden) and `hard_delete`. Set `hard_delete` to `true`: otherwise the space old backups free stays in MEGA's rubbish bin and counts against the account's storage. An account with two-factor sign-in cannot be used, because the code it asks for expires before the next backup. ([ReCasaOS/CasaOS-UI#357](https://github.com/ReCasaOS/CasaOS-UI/pull/357))

### Proof

The release run 48017819659 signed and published the installer on 2026-12-08; every install-check leg was green at the first try (Rocky Linux and AlmaLinux 9 and 10, Armbian and Raspberry Pi OS included), and the release was offered to boxes as Latest. The lock file of the release (`components.lock`) names CasaOS-UI `v0.4.304`. No leg backs up to MEGA: the destination was checked before the release against rclone v1.76.0 (a MEGA remote is created at once with its password stored obscured, and a wrong login is refused with rclone's own error) and in the dashboard, where picking MEGA fills in its three fields and its help line. No backup to a real MEGA account has been tried yet.

## [0.5.293] - 2026-12-08

Components: CasaOS-AppManagement `v0.4.158` (was `v0.4.157`), CasaOS-UI `v0.4.303` (was `v0.4.302`). The others as in v0.5.292.

Docs: none yet; a page on rebuilding an app's images is owed.

### Added

- **An app whose images are built on the box can be updated: Rebuild images.** A compose file with `build:` sections names images no registry holds, so **Check then update** never found anything for it. Its card now has **Rebuild images**: the box builds the images again from the sources that are on it, on base images pulled afresh, then recreates the containers. It fetches no new source: put the new code on the box first. A build that fails leaves the app as it runs, and an app that does not hold on the new image (a container that exits with an error, restarts in a loop or reports itself unhealthy) gets the previous image back. The entry is refused, with the reason, for an app whose Dockerfile is not beside its compose file, which is the case of an app installed from the dashboard; it serves a stack started by hand from its source folder. An app deployed from a git repository keeps its Repository tab. ([ReCasaOS/CasaOS-AppManagement#131](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/131), [ReCasaOS/CasaOS-UI#356](https://github.com/ReCasaOS/CasaOS-UI/pull/356))

install check: result added after the check

## [0.5.292] - 2026-12-07

Components: CasaOS `v0.4.158` (was `v0.4.157`), CasaOS-UI `v0.4.302` (was `v0.4.301`). The others as in v0.5.291.

Docs: ReCasaOS/docs#27 (the terminal's key login, Statistics by app, the CasaOS log); the key file button and `.ppk` files of this release are not described yet.

### Added

- **The terminal takes a key file, PuTTY's `.ppk` included.** A **Choose a key file** button in the terminal reads the private key from a file instead of a paste. A `.ppk` file of version 3 is read as it is, with or without a passphrase (ed25519, RSA, ECDSA). A `.ppk` of the older version 2 is refused with what to do: open it in PuTTYgen 0.75 or later and save it again as version 3. ([ReCasaOS/CasaOS#262](https://github.com/ReCasaOS/CasaOS/issues/262), [ReCasaOS/CasaOS#266](https://github.com/ReCasaOS/CasaOS/pull/266), [ReCasaOS/CasaOS-UI#354](https://github.com/ReCasaOS/CasaOS-UI/pull/354))
- **The terminal does not ask for the key again while the dashboard tab stays open.** The key and its passphrase are kept in the tab's memory only: closing or reloading the tab, Logout, a refused login or **Use another key** forgets them. Nothing is stored on the box or in the browser. ([ReCasaOS/CasaOS-UI#354](https://github.com/ReCasaOS/CasaOS-UI/pull/354))
- **An invitation to the Discord server**: a card on top of the dashboard, to close once per account, and an icon in the contact bar. ([ReCasaOS/CasaOS-UI#353](https://github.com/ReCasaOS/CasaOS-UI/pull/353))

### Fixed

- **A file left by macOS in the start scripts' folder is no longer run.** A `._` side file copied into `/etc/casaos/start.d` was run as a script at every start, failed, and made the log say "one or more start scripts failed"; names that start with a dot are now skipped. ([ReCasaOS/CasaOS-Common#20](https://github.com/ReCasaOS/CasaOS-Common/pull/20), [ReCasaOS/CasaOS#265](https://github.com/ReCasaOS/CasaOS/pull/265))

### Proof

The release run 47922586598 signed and published the installer on 2026-12-07; the 19 install-check legs were green at the first try (Rocky Linux and AlmaLinux 9 and 10, Armbian and Raspberry Pi OS included), and the release was offered to boxes as Latest. The lock file of the release (`components.lock`) names CasaOS `v0.4.158` and CasaOS-UI `v0.4.302`. No leg logs in through the terminal or leaves a dot file in `/etc/casaos/start.d`: the `.ppk` login was proven before the release by the tests of ReCasaOS/CasaOS#266, on key files written by PuTTY's own `puttygen` (version 3 read, version 2 refused), and on a stack with a key-only SSH server, as that pull request describes; the key kept for the tab by the tests of ReCasaOS/CasaOS-UI#354; the skipped dot files by the test of ReCasaOS/CasaOS-Common#20. Not seen: a real box, and a `.ppk` written by PuTTY on Windows.

## [0.5.291] - 2026-12-07

Components: CasaOS `v0.4.157` (was `v0.4.156`), CasaOS-UI `v0.4.301` (was `v0.4.300`). The others as in v0.5.290.

Docs: none yet, the terminal's key login and the new Statistics list are not described on docs.recasaos.org; a docs pull request follows.

### Added

- **The terminal logs in with a private key.** On a machine whose user has no password (the images of Oracle Cloud, AWS and other providers), type the user name, then paste the private key at the `Password:` prompt (OpenSSH or PEM); a key protected by a passphrase asks for it. The key is used for that connection only: it is not stored on the box and not written to a log. A login that fails says why (the passphrase is missing or wrong, the text is not a key, the server refused this user, no SSH server answers on that port). Hardware keys (`sk-`) are not supported. ([ReCasaOS/CasaOS#262](https://github.com/ReCasaOS/CasaOS/issues/262), [ReCasaOS/CasaOS#263](https://github.com/ReCasaOS/CasaOS/pull/263), [ReCasaOS/CasaOS-UI#350](https://github.com/ReCasaOS/CasaOS-UI/pull/350))
- **Statistics lists the apps folded over their containers, as the Logs page does.** The line of an app shows the whole app, the sum of its containers; opening it picks one container, with its image and its alert settings. An app of one container has nothing to open. ([ReCasaOS/CasaOS-UI#352](https://github.com/ReCasaOS/CasaOS-UI/pull/352))

### Changed

- **The CasaOS log reads line by line, in colour.** In the Logs tab of the CasaOS window, each line shows its time, its level in colour and its message, then its fields dimmed; warnings and errors are tinted, and a click opens a line with every field. Only the last 1 000 lines are shown, and the download still gives the whole file. ([ReCasaOS/CasaOS-UI#351](https://github.com/ReCasaOS/CasaOS-UI/pull/351))
- The terminal only talks to this box's own SSH server: it checks the server's host key against the box's, and refuses another server on the port with its own message. A box whose SSH host keys cannot be read gets no terminal, and is told so. ([ReCasaOS/CasaOS#263](https://github.com/ReCasaOS/CasaOS/pull/263))

### Fixed

- **The Account menu no longer draws a button over its text.** In Portuguese and French, on an account without a password, "Set a password" covered the line beside it; the menu now wraps. On the sign-in page, the "Use your password instead" link has a line of its own instead of touching the passkey button. Reported by kendikaku. ([ReCasaOS/CasaOS#254](https://github.com/ReCasaOS/CasaOS/issues/254), [ReCasaOS/CasaOS-UI#348](https://github.com/ReCasaOS/CasaOS-UI/pull/348))
- A sign-in made right after Logout is no longer undone by an answer that belonged to the session before. ([ReCasaOS/CasaOS-UI#342](https://github.com/ReCasaOS/CasaOS-UI/pull/342))

### Proof

The release run 47894930664 signed and published the installer on 2026-12-07; the 19 install-check legs were green at the first try (Rocky Linux and AlmaLinux 9 and 10, Armbian and Raspberry Pi OS included), and the release was offered to boxes as Latest. The lock file of the release (`components.lock`) names CasaOS `v0.4.157` and CasaOS-UI `v0.4.301`. No leg logs in through the terminal, opens Statistics or reads the CasaOS log: the key login was proven before the release on a stack with a key-only SSH server (ed25519 and RSA keys, with and without a passphrase, a second SSH server on another port refused), and by the tests of ReCasaOS/CasaOS#263; the Statistics list, the log and the Account menu by the captures and the tests of their pull requests. The reporter of ReCasaOS/CasaOS#262 logged in with his key on his own machine after the release. Not seen: a box whose SSH host keys cannot be read.

## [0.5.290] - 2026-12-07

Components: CasaOS `v0.4.156` (was `v0.4.155`). The others as in v0.5.289.

Docs: ReCasaOS/docs#24 (the FAQ: a failed update also says why, as one word).

### Fixed

- **A first install no longer stops at Docker because of a repository of the machine.** On Debian and Ubuntu, Docker now comes from Docker's own repository, as it already did on the derivatives: get.docker.com ran apt strictly and stopped at the first package source of the machine that answered an error, while the installer's own refresh of the package lists lets such a source through. A refresh that fails is said, and the install goes on; only Docker's packages missing stops it. Raspberry Pi OS 32-bit and the Red Hat family keep get.docker.com. ([ReCasaOS/CasaOS-Install#584](https://github.com/ReCasaOS/CasaOS-Install/pull/584))
- **The install waits for another package manager.** On a machine just started, unattended-upgrades holds dpkg's lock, and Docker's install failed on it at once; it now waits up to ten minutes. ([ReCasaOS/CasaOS-Install#584](https://github.com/ReCasaOS/CasaOS-Install/pull/584))
- **A Docker that is not running is started.** The check meant to start it ended the install before it tried. ([ReCasaOS/CasaOS-Install#584](https://github.com/ReCasaOS/CasaOS-Install/pull/584))

### Changed

- **A failed Docker install says why and what to do** (another package manager's lock, an interrupted dpkg, a repository that answers an error, no name resolution, download.docker.com unreachable, no Docker package for this release, a distribution get.docker.com refuses), instead of "Installation failed, please try again." ([ReCasaOS/CasaOS-Install#584](https://github.com/ReCasaOS/CasaOS-Install/pull/584))
- The anonymous statistics' `update_failed` also carries why the run failed, when the installer can tell, as one word of a closed list (the README lists them), never the text of an error; the Docker step is split into `docker`, `docker_install` and `docker_answer`. ([ReCasaOS/CasaOS#261](https://github.com/ReCasaOS/CasaOS/pull/261), [ReCasaOS/CasaOS-Install#584](https://github.com/ReCasaOS/CasaOS-Install/pull/584))
- The install check's rebuild leg also checks that a rebuilt box has its virtual machine again. ([ReCasaOS/CasaOS-Install#583](https://github.com/ReCasaOS/CasaOS-Install/pull/583))

### Proof

The release run 47813064228 signed and published the installer on 2026-12-07; the 19 install-check legs were green at the first try (Rocky Linux and AlmaLinux 9 and 10, Armbian and Raspberry Pi OS included), and the release was offered to boxes as Latest. The lock file of the release (`components.lock`) names CasaOS `v0.4.156`. On the fresh Debian 13 and Ubuntu 26.04 machines Docker 29.10.1 came from Docker's own repository and get.docker.com was not run; on Raspberry Pi OS 32-bit it came from get.docker.com, as before. No leg had another package manager running, a broken package source or a Docker that would not start: those paths, the causes they name and the wait are proven by `scripts/test-install-distribution.sh` (with the real `pgrep` and real processes for the wait), not on a machine.

## [0.5.289] - 2026-12-07

Components: CasaOS `v0.4.155` (was `v0.4.154`), CasaOS-AppManagement `v0.4.157` (was `v0.4.156`), CasaOS-UI `v0.4.300` (was `v0.4.299`), module `virt` `v0.2.11` (was `v0.2.10`). The others as in v0.5.288.

Docs: ReCasaOS/docs#23 (what a rebuild brings back; the clone page waits until its steps are walked).

This release is held as a pre-release: see `release/PRERELEASE`.

### Added

- **Clone to this box.** On a fresh install, add the backup destination of another box of yours and choose **Clone to this box**: its accounts, settings and the apps you tick come here, and this box stays itself, with its own certificate, its disks and its place in a fleet. Both boxes keep running. Each app can come with its data or without it. When the report is closed, every backup schedule and cloud sync that came from the other box is left switched off, and switching one on to the other box's destination asks first, since two boxes writing to one destination mix their backups. ([ReCasaOS/CasaOS-AppManagement#122](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/122), [ReCasaOS/CasaOS-UI#326](https://github.com/ReCasaOS/CasaOS-UI/pull/326))
- **A rebuilt box is the same box on the relay's private network.** The backup of the box now keeps its place on that network. A rebuild on a new machine puts it back, and the report says whether the box is connected again. Only a backup taken after this update holds it. ([ReCasaOS/CasaOS-AppManagement#123](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/123), [ReCasaOS/CasaOS-UI#332](https://github.com/ReCasaOS/CasaOS-UI/pull/332))
- **A rebuilt box gets its modules back.** After the apps, a rebuild installs again the modules the old box had, each the way the **Modules** window installs it. The check before the rebuild lists them, and the report has one line per module. A plain restore of the box installs nothing and leaves this machine's modules as they are. ([ReCasaOS/CasaOS-AppManagement#126](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/126), [ReCasaOS/CasaOS-UI#340](https://github.com/ReCasaOS/CasaOS-UI/pull/340))
- **A rebuilt box gets its virtual machines back when their disks are on the machine.** The VM module keeps a copy of the definitions of its VMs, and the backup of the box holds that copy: definitions only, never a disk. Once the modules are back, a rebuild defines the VMs again, with their fixed address and their start with the box. The check lists the VMs it will put back and those whose disk is not on this machine, and the report has one line per VM. ([ReCasaOS/CasaOS-VirtManagement#25](https://github.com/ReCasaOS/CasaOS-VirtManagement/pull/25), [ReCasaOS/CasaOS-AppManagement#129](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/129), [ReCasaOS/CasaOS-UI#345](https://github.com/ReCasaOS/CasaOS-UI/pull/345))
- The install check clones a box, restores a box's place on a relay's network and rebuilds a box with a module ([ReCasaOS/CasaOS-Install#540](https://github.com/ReCasaOS/CasaOS-Install/pull/540), [ReCasaOS/CasaOS-Install#546](https://github.com/ReCasaOS/CasaOS-Install/pull/546), [ReCasaOS/CasaOS-Install#558](https://github.com/ReCasaOS/CasaOS-Install/pull/558)).

### Changed

- **The advice to leave a relay says what leaving costs.** Where a box could do without its relay, the advice now says that leaving gives up the box's place on the relay's private network, and its public name with it. ([ReCasaOS/CasaOS#255](https://github.com/ReCasaOS/CasaOS/pull/255))

### Proof

The release run 47783628044 signed and published the installer on 2026-12-07 at 08:51Z as a pre-release; the promote job did not run, since `release/PRERELEASE` holds the release. All 19 install-check legs were green on the first try. The lock file of the release (`components.lock`) names CasaOS `v0.4.155`, CasaOS-AppManagement `v0.4.157` (`6660dba8`) and CasaOS-UI `v0.4.300` (`acaa3240`).

On the three legs that run the box steps, the rebuild step reached its report with the app restored and the `mcp` module installed again, and the new clone step reached its report with the app restored and every schedule and sync that came with the backup left switched off. Inside these two steps, no check was skipped.

The release run itself did not exercise the restore of a box's place on a relay's network: that check is in the **Fleet relay** step, which did not run on any leg while the repository variable `RELAY_REPO` was not set. The variable was then set, and the install check was run again on this release (run 47794185588, all 19 legs green): on the three legs that run the step, with a relay started on the runner, the box was node `1` at `100.64.0.1` before the backup, the same node at the same address after a restore on a machine whose Tailscale was off and whose state file was gone, and the same again after a second restore with Tailscale running.

Not proven: no leg has a virtual machine, so putting the machines back rests on the tests of the VM module and of AppManagement. The windows were not seen in a browser, and nothing here ran on a real box, which is why the release is held.

## [0.5.288] - 2026-12-07

Components: CasaOS-UI `v0.4.299` (was `v0.4.298`). The others as in v0.5.287.

Docs: ReCasaOS/docs#22 (the merge of /DATA warns and asks to type I AM SURE).

### Fixed

- **Changing the merged storage of `/DATA` asks to type `I AM SURE` again.** In the **Merge storages** window, a warning and a typed confirmation were meant to come before a change to a `/DATA` that holds files. They never showed: the window lost the answer about the size of `/DATA` and went straight on, **Remove merged storage** included. The warning and the confirmation are back, as soon as `/DATA` holds a file, and also when its size cannot be read. The running apps are then stopped and started again by the window itself. A merged storage outside `/DATA` is not concerned. The fault dates from before the fork. ([ReCasaOS/CasaOS-UI#346](https://github.com/ReCasaOS/CasaOS-UI/pull/346))

### Proof

The release run 47780266555 signed and published the installer on 2026-12-07 at 08:29Z, and the promote job made it the latest release at 08:57Z. All 19 install-check legs were green, the optional Armbian and Raspberry Pi OS legs included. The lock file of the release (`components.lock`) names CasaOS-UI `v0.4.299` (`a895f89e`), which is `v0.4.298` plus the one commit of this fix.

What the legs do not prove: none of them opens the **Merge storages** window. The fix rests on the tests of the component (three new ones, two of which fail without it; the 231 tests of the Storage screens pass on the tagged commit). It was not walked in a browser, nor on a real box.

## [0.5.287] - 2026-12-07

Components: CasaOS-UserService `v0.4.45` (was `v0.4.44`), CasaOS-Gateway `v0.4.47` (was `v0.4.46`), CasaOS-UI `v0.4.298` (was `v0.4.297`), module `mcp` `v0.6.1` (was `v0.6.0`). The others as in v0.5.286.

Docs: ReCasaOS/docs#14 (sign in without a password).

### Added

- **An account without a password.** An account that has passkeys can drop its password. Next to **Password**, click **Edit**, then **Go passwordless** and **Confirm with a passkey**: the password is erased, two-factor authentication is turned off, the other sessions are signed out, and the box shows 8 recovery codes once, to copy or download. The account then signs in with **Sign in with a passkey**, or with **Sign in with a recovery code** (each code signs in once). Every step that asked for the password (adding or deleting a passkey, **Sign out everywhere else**, new recovery codes) takes **Confirm with a passkey** or a recovery code instead, on every account that has passkeys. The last passkey of an account without a password cannot be deleted. **Set a password** brings the password back and removes the recovery codes; the passkeys stay. Where passkeys do not work (at an IP address, or through remote access), only a recovery code signs this account in: keep your password if you use remote access often. The shell reset `casaos-user-service -ru` also removes the account's recovery codes. ([ReCasaOS/CasaOS-UserService#27](https://github.com/ReCasaOS/CasaOS-UserService/pull/27), [ReCasaOS/CasaOS-Gateway#28](https://github.com/ReCasaOS/CasaOS-Gateway/pull/28), [ReCasaOS/CasaOS-UI#337](https://github.com/ReCasaOS/CasaOS-UI/pull/337))

### Changed

- **AI access counts the account routes as never offered.** The passkey, recovery-code and passwordless routes are listed among those an assistant is never given, so the AI access status counts them there. ([ReCasaOS/ReCasaOS-MCP#24](https://github.com/ReCasaOS/ReCasaOS-MCP/pull/24))

### Fixed

- **No `NvidiaGPUInfoList error` in the log of a box without an NVIDIA card.** Each opening of the sign-in page ran `nvidia-smi` even where it is not installed, and logged an error. The box now checks that the tool exists first. Thanks to [@fumetasing](https://github.com/fumetasing) ([ReCasaOS/CasaOS-UserService#26](https://github.com/ReCasaOS/CasaOS-UserService/pull/26)).

### Proof

The release run 47766532371 signed and published the installer on 2026-12-07 at 07:13Z, and the promote job made it the latest release at 07:41Z. All 19 install-check legs were green, the optional Armbian and Raspberry Pi OS legs included. The lock file of the release (`components.lock`) names CasaOS-UserService `v0.4.45` (`0ad2a902`), CasaOS-Gateway `v0.4.47` (`7a3d244f`) and CasaOS-UI `v0.4.298` (`7eccec4d`), and its module catalogue names `mcp` `v0.6.1` (`918002af`); the other components are those of v0.5.286. Every leg installs the new dashboard and signs in with a password, but no leg adds a passkey: the account without a password is proven by the tests of the accounts service, the Gateway and the dashboard, and, before the merge, by the three run together in Docker and driven from Edge with two virtual authenticators. There, two passkeys were added, the account dropped its password and showed its 8 codes, which were downloaded, it signed in with a passkey and with a recovery code, the old password was refused, the last passkey could not be deleted, new codes replaced the old ones, at the IP address a recovery code signed in and **Set a password** brought the password back, and `-ru` removed the codes. Not seen: a real box, a phone.

## [0.5.286] - 2026-12-06

Components: CasaOS-UI `v0.4.297` (was `v0.4.296`). The others as in v0.5.285.

Docs: ReCasaOS/docs#19 (no switch on a box without a card); docs/gpu.md of this repository says the same.

### Changed

- **No *Use the GPU* switch on a box without a graphics card.** In an app's settings, under **Resources**, the switch and its line *No GPU on this box* were shown on every box, where there was nothing to give. They are now left out when the box has no Intel, AMD or NVIDIA card. The switch stays on a service that already has it on (an app brought from another box, a card taken out), so it can be turned off. ([ReCasaOS/CasaOS-UI#344](https://github.com/ReCasaOS/CasaOS-UI/pull/344))

### Fixed

- **Privileged is on one line.** In the same card, the name *Privileged* sat on a line of its own, above its switch. The name is now inside the switch, like *Use the GPU*. ([ReCasaOS/CasaOS-UI#344](https://github.com/ReCasaOS/CasaOS-UI/pull/344))

### Proof

The release run 47708026307 signed and published the installer on 2026-12-06 at 22:13Z, and the promote job made it the latest release at 22:44Z. All 19 install-check legs were green, the optional Armbian and Raspberry Pi OS legs included. The lock file of the release (`components.lock`) names CasaOS-UI `v0.4.297` (`fb32510e`); the other components are those of v0.5.285. Every leg installs the new dashboard and signs in, but no leg opens an app's settings: the two changes are proven by the dashboard tests only (no switch without a card, the switch kept on a service that has it on, the name of *Privileged* inside its switch; 87 tests of the settings form). Not seen: the card in a browser, a real box.

## [0.5.285] - 2026-12-06

Components: CasaOS-Gateway `v0.4.46` (was `v0.4.45`), module `mcp` `v0.6.0` (was `v0.5.0`). The others as in v0.5.284.

Docs: ReCasaOS/docs#18

### Added

- **A dashboard can show the box's state.** With a *Read only* token from the AI access card, a dashboard reads `/v2/mcp/summary`: one JSON document with the version and whether an update exists, the uptime and the load, the processor, the memory, the network rate, the graphics cards, the volumes and the disks with their SMART state. The Gateway lets the route through without a session, and the module checks the token as it does for an assistant. A box that has the module takes this version when it updates to this release, and a new install takes it too. ([ReCasaOS/ReCasaOS-MCP#25](https://github.com/ReCasaOS/ReCasaOS-MCP/pull/25), [ReCasaOS/CasaOS-Gateway#29](https://github.com/ReCasaOS/CasaOS-Gateway/pull/29))

### Proof

The release run 47707373563 signed and published the installer on 2026-12-06 at 22:05Z, and the promote job made it the latest release at 22:34Z. All 19 install-check legs were green, the optional Armbian and Raspberry Pi OS legs included. The lock file of the release (`components.lock`) names CasaOS-Gateway `v0.4.46` (`c8c15a53`), and its module catalogue names `mcp` `v0.6.0` (`be0ac84f`); the other components are those of v0.5.284. No leg installs the AI access module or reads `/v2/mcp/summary`: the summary is proven by the module's tests and the Gateway's route test, and, on an earlier head of the module, by the Gateway, the accounts service and the module run together in Docker, where a Read only token got the document, a missing token got 401, and a stopped storage service left the rest of the document in place.

## [0.5.284] - 2026-12-06

Components: CasaOS-UI `v0.4.296` (was `v0.4.295`). The others as in v0.5.283.

Docs: none, the documentation says nothing about how the order of the apps is saved or how a language is named in the list.

### Fixed

- **The dashboard no longer saves the order of the apps every 10 seconds.** An uninstalled app keeps its place in the saved order, so it comes back there if it is installed again. The home took that place for a change: while the dashboard was open, each reading of the apps saved the same order again, and the box rewrote the file each time. ([ReCasaOS/CasaOS-UI#343](https://github.com/ReCasaOS/CasaOS-UI/pull/343))
- **Slovak is named *Slovenčina* in the language list.** It read *Angličtina*, Slovak for "English". ([ReCasaOS/CasaOS-UI#343](https://github.com/ReCasaOS/CasaOS-UI/pull/343))

### Proof

The release run 47698916387 signed and published the installer on 2026-12-06 at 20:43Z, and the promote job made it the latest release at 21:12Z. All 19 install-check legs were green, the optional Armbian and Raspberry Pi OS legs included. The lock file of the release (`components.lock`) names CasaOS-UI `v0.4.296` (`401cab78`); the other components are those of v0.5.283. Every leg installs the new dashboard and signs in, but no leg leaves the dashboard open long enough to watch the order of the apps, nor reads the language list: the order is proven by the dashboard tests (a saved order that keeps an uninstalled app is not saved again at each read) and on the dashboard's development server with its mock back end, where the dashboard of main posted the same order at each read and this one only read it. Neither has been seen on a real box yet.

## [0.5.283] - 2026-12-06

Components: CasaOS-AppManagement `v0.4.156` (was `v0.4.155`). The others as in v0.5.282.

Docs: ReCasaOS/docs#17 (what *No GPU on this box* covers); docs/gpu.md of this repository says the same.

### Fixed

- **A server board's BMC chip is not a graphics card.** The *Use the GPU* switch of an app's settings counted every display device of the box as a graphics card, the small display chip of a server board's remote management (its BMC, often a Matrox or an ASPEED) too. That chip cannot do an app's work, so a box with only that chip said *its driver is not loaded*; it now says *No GPU on this box*. Beside an NVIDIA card that the box could not give to apps yet, the chip could also make the switch look usable. Only Intel, AMD and NVIDIA cards count now. ([ReCasaOS/CasaOS-AppManagement#128](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/128))
- **The list of the apps that have the graphics card** could be read by one request while another one rewrote it. It is now copied first. ([ReCasaOS/CasaOS-AppManagement#127](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/127))

### Proof

The release run 47679425554 signed and published the installer on 2026-12-06 at 17:33Z, and the promote job made it the latest release at 18:00Z. All 19 install-check legs were green, the optional Armbian and Raspberry Pi OS legs included. The lock file of the release (`components.lock`) names CasaOS-AppManagement `v0.4.156` (`39678d0b`); the other components are those of v0.5.282. The legs show that the box installs and starts with this AppManagement, but no leg reads what the *Use the GPU* switch says: that is proven by the AppManagement tests. With only a Matrox BMC chip (`102b:0532`), the box now finds no card and the switch says *No GPU on this box*; with an ASPEED BMC chip beside an NVIDIA card the box cannot give to apps yet, the switch is no longer offered as usable and names the NVIDIA reason. Both tests failed before the change. Neither has been seen on a real server board yet.

## [0.5.282] - 2026-12-06

Components: CasaOS `v0.4.154` (was `v0.4.153`), CasaOS-UI `v0.4.295` (was `v0.4.294`). The others as in v0.5.281.

Docs: ReCasaOS/docs#15 (the Graphics card card on Intel graphics); docs/gpu.md of this repository describes it too ([#559](https://github.com/ReCasaOS/CasaOS-Install/pull/559)).

### Added

- **The Graphics card card follows Intel graphics.** On the new dashboard, a box with Intel graphics run by the `i915` driver now has the *Graphics card* card: its load is the busiest of the 3D and video parts, shown as *Video · 3D*. Intel graphics show no memory and no power draw; only Arc cards show a temperature, on recent kernels. Intel graphics run by the newer `xe` driver (Lunar Lake, Arc B-series) are not measured yet: the card says *No measure available*. On a box with an NVIDIA card and an active Intel integrated graphics, the card now shows two rows, one per card, without the NVIDIA memory and W · °C line. ([ReCasaOS/CasaOS#260](https://github.com/ReCasaOS/CasaOS/pull/260), [ReCasaOS/CasaOS-UI#341](https://github.com/ReCasaOS/CasaOS-UI/pull/341))

### Changed

- **The NVIDIA load counts the video encoder and decoder.** For NVIDIA cards, the load is now the busiest of the 3D part and the video encoder and decoder: a transcode shows. Load history from before this release counted 3D only. ([ReCasaOS/CasaOS#260](https://github.com/ReCasaOS/CasaOS/pull/260))

### Proof

The release run 47668370758 signed and published the installer on 2026-12-06 at 15:43Z, and the promote job made it the latest release at 16:11Z. 18 of the 19 install-check legs were green. The optional Armbian (x86) leg stopped before installing: its Armbian 26.11.5 image had not grown its disk yet, so the installer found less than 1 GB free and refused, as it should. [#563](https://github.com/ReCasaOS/CasaOS-Install/pull/563) makes the Armbian legs grow the disk themselves, and the same leg was green in the run of v0.5.283. The lock file of the release (`components.lock`) names CasaOS `v0.4.154` (`08559136`) and CasaOS-UI `v0.4.295` (`d7dfe818`); the other components are those of v0.5.281. No leg has a graphics card, so the card was proven on the branch of ReCasaOS/CasaOS#260 and ReCasaOS/CasaOS-UI#341 before they were merged. On a test box with Intel Iris Xe graphics (i5-12600H, `i915`, Debian 12, kernel 6.1), the 3D part read 11-18 % as soon as a hardware video encode started. At rest the load stayed at 0 and the graphics kept their power-saving state for 599.995 s of 600: reading the counters does not wake them. The video part of that encode showed only about 15 s in, at 2.6-7 %. A second run on the same box later that day, with the released CasaOS `v0.4.154` installed, did not show that delay: during a 30 s hardware encode, `intel_gpu_top` and the card were read every second side by side. The video part was on the card from its first reading after the encode started, at 6.4-6.7 % against 6.1-7.5 % in `intel_gpu_top`, and the 3D part read 11.6-11.9 % against 11-12.5 %. The only gap was the card's 5 s reading period, at the start and at the end. Why the first run showed the video part late is not known. With an RTX 3080 and an NVENC encode, the video part read 15-48 % and the load was the busiest part in all 13 readings. The two-row layout and *No measure available* for `xe` are proven by the service and dashboard tests only.

## [0.5.281] - 2026-12-06

Components: CasaOS-AppManagement `v0.4.155` (was `v0.4.154`), CasaOS-UI `v0.4.294` (was `v0.4.293`). The others as in v0.5.280.

Docs: ReCasaOS/docs#16 (Finish the backup, and a red day on the Backups card).

### Added

- **Finish the backup.** When the last run of a scheduled backup failed or was stopped, the top of the *Backups* window says so and offers **Finish the backup**: those backups run again now, each with its schedule's settings. Nothing is offered while a backup runs, an app backed up to two destinations is done again one destination per click, and a backup that is only late is left to the scheduler, which catches it up by itself. Backups started by hand, by this button or through the API, now copy one after the other instead of side by side: several uploads at once to the same cloud drive is how its rate limit failed backups on a real box. ([ReCasaOS/CasaOS-AppManagement#125](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/125), [ReCasaOS/CasaOS-UI#339](https://github.com/ReCasaOS/CasaOS-UI/pull/339))

### Fixed

- **The Backups card said *Succeeded* beside a red day.** When one app failed in the night's backups among good ones, the card read only the app backed up last, which had worked, while the row of days read every app. Both now read the last run of each app and destination of the day: the card names the app that failed and why, and the *Backups* panel says how many failed. ([ReCasaOS/CasaOS-UI#339](https://github.com/ReCasaOS/CasaOS-UI/pull/339))
- **A failed update puts the uninstaller back too.** After an update that failed late, the release that was installed was put back, but `/usr/bin/casaos-uninstall` stayed the new release's one. ([#556](https://github.com/ReCasaOS/CasaOS-Install/pull/556))

### Proof

The release run 47666276845 signed and published the installer on 2026-12-06 at 15:23Z, and the promote job made it the latest release at 15:51Z. Of the 23 install-check legs, 22 were green. The optional Armbian (x86, Trixie) leg failed before the installer did anything, as in v0.5.280: the installer's own check refused the machine for less than 1 GB of free disk space, on an image whose partition had not been grown to the disk (the kernel log of the leg says the GPT does not end at the end of the disk). The Armbian arm64 and Raspberry Pi OS legs were green. The lock file of the release (`components.lock`) names CasaOS-AppManagement `v0.4.155` (`3ae1bdbc`) and CasaOS-UI `v0.4.294` (`d2c49dd9`); the other components are those of v0.5.280. No leg runs a backup: *Finish the backup*, the forced backups taking turns and the card that follows the day are proven by the tests of both components (two chains of forced backups copy one after the other, a chain that waited does not copy into a rebuild; one app failed among good ones on the card and the row of days) and in a browser on the dashboard's mock with stubbed backup states (the banner lists the failed app and not the late one, and one click forces one destination of the app). The uninstaller put back after a failed update (#556) is proven by `scripts/test-install-undo.sh`, run by the release's assemble job. Not seen: a real failed backup finished from the button, the forced backups against a real cloud drive, nothing on a real box yet.

## [0.5.280] - 2026-12-06

Components: CasaOS-AppManagement `v0.4.154` (was `v0.4.153`), CasaOS-UI `v0.4.293` (was `v0.4.292`). The others as in v0.5.279.

Docs: none, the docs site has no page on the Graphics card card yet; the line is described in docs/gpu.md of this repository ([#554](https://github.com/ReCasaOS/CasaOS-Install/pull/554)).

### Added

- **Which apps have the graphics card.** On the new dashboard, the *Graphics card* card tells the owner of the box which apps were given the card: *Given to: Jellyfin, Immich*, with two names then a count, and every name when pointing at the line; *No app has it* when none. An app is listed when one of its running containers was given the card through its **Use the GPU** switch. It says who has the card, not who is working on it right now: an idle app that has the card is listed too. An app whose own compose file asks for the card with the switch off is not listed, nor is a program started outside ReCasaOS. The line follows the apps within two minutes. ([ReCasaOS/CasaOS-AppManagement#124](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/124), [ReCasaOS/CasaOS-UI#338](https://github.com/ReCasaOS/CasaOS-UI/pull/338))

### Proof

The release run 47658089292 signed and published the installer on 2026-12-06 at 14:01Z, and the promote job made it the latest release at 14:29Z. Of the 19 install-check legs, 18 were green. The optional Armbian (x86, Trixie) leg failed before the installer did anything: the installer's own check refused the machine for less than 1 GB of free disk space, on an image whose partition had not been grown to the disk (the kernel log of the leg says the GPT does not end at the end of the disk). The leg was green in v0.5.279 with the same installer script; the Armbian arm64 and Raspberry Pi OS legs were green. The lock file of the release (`components.lock`) names CasaOS-AppManagement `v0.4.154` (`6b2e4a74`) and CasaOS-UI `v0.4.293` (`fc0fb716`); the other components are those of v0.5.279. Every leg installs the new dashboard and signs in, but no leg has a graphics card: the line is proven by the tests of both components and on a development stack with an NVIDIA RTX 3080 through Docker Desktop, in a Chromium browser (*Given to: GPU Demo*, then *No app has it* after the app was stopped; an account that is not the owner sees the card without the line). On that stack the app asked for the card in its own compose file as well as through the switch, since Docker Desktop does not let AppManagement add the card by itself. Not seen: the switch alone on a Linux box with an NVIDIA card, an AMD card, the *+N* form in a browser, and nothing on a real box yet.

## [0.5.279] - 2026-12-06

Components: CasaOS-UI `v0.4.292` (was `v0.4.291`). The others as in v0.5.278.

Docs: none, no page describes the Change wallpaper window.

### Added

- **A plain colour instead of a wallpaper.** The Change wallpaper window offered the two built-in pictures and an upload only. A fourth tile, *Plain colour*, opens the browser's colour picker: the preview shows the colour at once, and Apply saves it, for the dashboard or for the login screen. Reopened, the window shows the tile selected with the saved colour. ([ReCasaOS/CasaOS-UI#336](https://github.com/ReCasaOS/CasaOS-UI/pull/336), asked in [ReCasaOS/CasaOS#258](https://github.com/ReCasaOS/CasaOS/issues/258))

### Proof

The release run 47637490453 signed and published the installer on 2026-12-06 at 10:19Z, and the promote job made it the latest release at 10:48Z. All 19 install-check legs were green, the optional Armbian and Raspberry Pi OS legs included. The lock file of the release (`components.lock`) names CasaOS-UI `v0.4.292` (`87e52afe`); the other components are those of v0.5.278. Every leg installs the new dashboard and signs in, but no leg opens the Change wallpaper window: the plain colour is proven by the dashboard tests and, for the dashboard, on the development stack in a Chromium browser. The login screen in a plain colour is proven by the tests only, and neither has been seen on a real box yet.

## [0.5.278] - 2026-12-05

Components: CasaOS-UI `v0.4.291` (was `v0.4.290`). The others as in v0.5.277.

Docs: none, the Files page names the Code editor without describing how it scrolls, and no page says how the first language is picked.

### Fixed

- **A long file scrolls in the Code editor again.** In Files, a file longer than the window could not be scrolled, with the mouse wheel or the arrow keys: the editor grew as tall as the file inside a box that hides what overflows. The editor now fills its box and scrolls inside it, and its Consolas font is back. The compose, `.env` and Git app editors, which overflowed their box the same way, now scroll inside it too. ([ReCasaOS/CasaOS-UI#334](https://github.com/ReCasaOS/CasaOS-UI/pull/334), reported in [ReCasaOS/CasaOS#256](https://github.com/ReCasaOS/CasaOS/issues/256))
- **A browser set to a bare language gets the dashboard in that language.** A browser whose language is only `fr`, `de` or `nb`, or a listed language in an unlisted region (`fr-CA`, `en-GB`, `zh-HK`), got the dashboard in English and a blank Language field. The closest listed language is now chosen at the first sign-in: `fr-CA` gives French, `pt` European Portuguese, `zh-HK` traditional Chinese. A dashboard that already saved such a value stays in English, and its Language field now reads *English*. ([ReCasaOS/CasaOS-UI#335](https://github.com/ReCasaOS/CasaOS-UI/pull/335))

### Proof

The release run 47547995502 signed and published the installer on 2026-12-05 at 17:32Z, and the promote job made it the latest release at 17:59Z. All 19 install-check legs were green, the optional Armbian and Raspberry Pi OS legs included. The lock file of the release (`components.lock`) names CasaOS-UI `v0.4.291` (`8c84f7e3`); the other components are those of v0.5.277. Every leg installs the new dashboard and signs in, but no leg opens the Code editor or sets a browser language: the scrolling is proven by the dashboard tests (the editor fills its box) and on the development stack in a Chromium browser (a long file scrolled with the wheel and the arrow keys in Files, and an editor of fixed height kept its text inside its box); the language choice by the dashboard tests. Neither has been seen in Firefox or on a real box yet.

## [0.5.277] - 2026-12-05

Components: CasaOS `v0.4.153` (was `v0.4.152`), CasaOS-UserService `v0.4.44` (was `v0.4.43`), CasaOS-Gateway `v0.4.45` (was `v0.4.44`), CasaOS-UI `v0.4.290` (was `v0.4.288`; `v0.4.289`, tagged on the way, is not pinned). The others as in v0.5.276.

Docs: ReCasaOS/docs#12 for passkeys; the graphics card usage is described in docs/gpu.md of this repository ([#544](https://github.com/ReCasaOS/CasaOS-Install/pull/544)).

### Added

- **Sign in with a passkey.** The Account menu has a new **Passkeys** row. *Add a passkey* asks for your password, then your device creates the passkey (fingerprint, face, PIN or a security key) and you give it a name. On the sign-in page, *Sign in with a passkey* signs you in with no password and no two-factor code; the password keeps working beside it. Passkeys work only when the box is opened at an `https://` address with a domain name (behind a reverse proxy or a tunnel) or at `localhost`, never at an IP address: there the sign-in page shows no passkey button and the Passkeys screen says why. A passkey signs in only through the address it was made at. Renaming needs no password; deleting asks for it and signs out your other sessions. The shell reset `casaos-user-service -ru` now also removes the account's passkeys. ([ReCasaOS/CasaOS-UserService#25](https://github.com/ReCasaOS/CasaOS-UserService/pull/25), [ReCasaOS/CasaOS-Gateway#27](https://github.com/ReCasaOS/CasaOS-Gateway/pull/27), [ReCasaOS/CasaOS-UI#333](https://github.com/ReCasaOS/CasaOS-UI/pull/333), asked in [ReCasaOS/CasaOS#254](https://github.com/ReCasaOS/CasaOS/issues/254))
- **How busy the graphics card is.** On the new dashboard, a box with an NVIDIA or AMD graphics card shows a *Graphics card* card: its load, its own memory in use, its power draw and temperature when the card reports them, and a curve of the last 15 minutes; with two cards, one row each. *Statistics* keeps the load, the memory and the temperature for 7 days. A card set aside for virtual machines, asleep or unreadable says so instead of showing figures. Intel graphics are not followed yet. ([ReCasaOS/CasaOS#253](https://github.com/ReCasaOS/CasaOS/pull/253), [ReCasaOS/CasaOS-UI#331](https://github.com/ReCasaOS/CasaOS-UI/pull/331), [ReCasaOS/CasaOS-Common#19](https://github.com/ReCasaOS/CasaOS-Common/pull/19))

### Proof

The release run 47533577740 signed and published the installer on 2026-12-05, and the promote job made it the latest release at 15:32Z. All 19 install-check legs were green, the optional Armbian and Raspberry Pi OS legs included. The lock file of the release (`components.lock`) names CasaOS `v0.4.153` (`3d3001d7`), CasaOS-UserService `v0.4.44` (`b8fac022`), CasaOS-Gateway `v0.4.45` (`b2009249`) and CasaOS-UI `v0.4.290` (`e5810d77`). Every leg creates an account and signs in with its password through the new CasaOS-UserService, which adds its passkey table as it starts. No leg uses a passkey or a graphics card: passkeys are proven by the UserService tests with a simulated authenticator and by the real stack in Docker, driven in Edge with its virtual authenticator (add, sign out, sign in with two-factor on, rename, delete, an IP address refused); the graphics card by the core and dashboard tests and by a real stack with an RTX 3080 through Docker Desktop. After the release, the author of #254 reported passkeys working on a desktop and on an iPhone 17 ([comment](https://github.com/ReCasaOS/CasaOS/issues/254#issuecomment-7440621179)); the graphics card has not been seen on a real box yet.

## [0.5.276] - 2026-12-05

Components: CasaOS-UI `v0.4.288` (was `v0.4.286`; `v0.4.287`, tagged on the way, is not pinned). The others as in v0.5.275.

Docs: none, the Files page does not describe the columns of its list, nor the Fleet its per-box results.

### Added

- **A folder's size in Files, on demand.** In the list view, the Size column of a folder reads *Calculate*: a click measures the folder and everything in it and shows the result, a click on the size measures again. Nothing is measured until asked, since going through a large folder can take minutes and wakes sleeping disks. A size stays shown when the folder is listed again, until the page is reloaded; a folder that cannot be measured reads *Failed*. ([ReCasaOS/CasaOS-UI#330](https://github.com/ReCasaOS/CasaOS-UI/pull/330), asked in [ReCasaOS/CasaOS#252](https://github.com/ReCasaOS/CasaOS/issues/252))

### Changed

- **A box or a system that cannot do something says so, not that it failed.** In the Fleet, a box that cannot run a grouped action (*Update packages* on Rocky Linux or AlmaLinux, for one) now reads *Not supported: its reason* in a quiet tone on its row, where it read *Failed* in red. In the Modules window, a reason this machine cannot have a module is its sentence alone, without the code that followed it. ([ReCasaOS/CasaOS-UI#329](https://github.com/ReCasaOS/CasaOS-UI/pull/329))

### Fixed

- **The state under a short app name is no longer cut.** On the new dashboard, an app with a short name (Gitea, Plex, Sonarr) showed *Runn…*, *Stop…* or *Unheal…* under it; the whole word now shows. ([ReCasaOS/CasaOS-UI#328](https://github.com/ReCasaOS/CasaOS-UI/pull/328))

### Proof

The release run 47506480814 signed and published the installer on 2026-12-05, and the promote job made it the latest release at 10:26Z. 18 of the 19 install-check legs were green; the optional Armbian x86 leg failed at the download of its cloud image, before any install, as for v0.5.275. The lock file of the release (`components.lock`) names CasaOS-UI `v0.4.288` (`e12c3e19`). No leg opens Files, the Fleet or the new dashboard: the folder size is proven by the dashboard's tests and a look in a browser against the development stub (a measured folder, a refused one), the two other changes by the dashboard's tests. Not seen on a real box yet.

## [0.5.275] - 2026-12-05

Components: CasaOS-UI `v0.4.286` (was `v0.4.285`). The others as in v0.5.274.

Docs: none, the dashboard links to pages already on docs.recasaos.org.

### Added

- **The dashboard links to its documentation.** A "?" in the header of six windows opens the page of [docs.recasaos.org](https://docs.recasaos.org) that explains it, on a tab of its own: Backups, Storage Manager, App Store (on its first screen), Fleet (in the settings and as a page) and Alerts. The footer has a Documentation icon, first of its row, and the welcome screen a "New here? Read the first steps" link. The labels are in English and French; the other languages show the English ones. ([ReCasaOS/CasaOS-UI#324](https://github.com/ReCasaOS/CasaOS-UI/pull/324))

### Changed

- The dashboard's code is checked with ESLint 10 (was 8). The few rewrites it asked for were read one by one; no window looks or works differently. ([ReCasaOS/CasaOS-UI#323](https://github.com/ReCasaOS/CasaOS-UI/pull/323))

### Proof

The release run 47502534071 signed and published the installer on 2026-12-05, and the promote job made it the latest release at 09:10Z. 18 of the 19 install-check legs were green at the first try; the optional Armbian x86 leg failed at the download of its cloud image, before any install, as for v0.5.273. The lock file of the release (`components.lock`) names CasaOS-UI `v0.4.286` (`1ce10be4`). No leg opens a window of the dashboard: the links are proven by the dashboard's tests (each of the six windows, the footer and the welcome screen) and were looked at in its mock (the footer and the Backups window), not on a box.

## [0.5.274] - 2026-12-05

Components: CasaOS-UI `v0.4.285` (was `v0.4.284`). The others as in v0.5.273.

A pre-release, like v0.5.273: it is held with the work for Rocky Linux and AlmaLinux, and goes out with it.

### Changed

- **The update window has a tab for each release you skipped.** Since v0.5.267 the window lists the notes of every release after the one installed, one after the other; it now shows one tab per release, the newest open, and the line that says older releases are left out sits under the tabs. With a single release on offer the window is as before. A box sees the tabs from the update after the one that installs this release, because the dashboard already installed draws the window. ([ReCasaOS/CasaOS-UI#322](https://github.com/ReCasaOS/CasaOS-UI/pull/322), asked in [ReCasaOS/CasaOS#243](https://github.com/ReCasaOS/CasaOS/issues/243))

### Proof

The release run 47445722106 signed and published the installer on 2026-12-04 as a pre-release; the 19 install-check legs were green at the first try, the four of Rocky Linux and AlmaLinux 9 and 10, the two of Armbian and the two of Raspberry Pi OS included, and the promote job did not run (`release/PRERELEASE`). The lock file of the release (`components.lock`) names CasaOS-UI `v0.4.285` (`193c3f1f`). No leg opens the update window: the tabs are proven by the dashboard's tests and were looked at in its mock with the notes of v0.5.260 to v0.5.267 (dark and light, desktop and phone width), not on a box.

## [0.5.273] - 2026-12-04

Components: CasaOS `v0.4.152` (was `v0.4.151`). The others as in v0.5.271.

v0.5.272 was tagged but never published: its build stopped at the test of the optional packages, which expected `setfacl` to be missing, and the build machine has it. This release is v0.5.272 with that test fixed.

A pre-release, like v0.5.271: it is held with the work for Rocky Linux and AlmaLinux, and goes out with it.

### Fixed

- **Sharing a folder an app owns no longer takes it from the app.** A protected share gave its folder to the share account, so an app that owns its folder and takes it back when it starts (the `consume` folder of Paperless-ngx) locked the share out, and removing the share gave the folder to root. A folder that belongs to somebody other than root and the share accounts now keeps its owner where its filesystem supports access lists (ACLs): the share account is let in by an entry on the folder and on what is made in it, and what the share drops there belongs to the folder's owner, so the app can read and delete it. Removing the share takes the entries off. Where the entry would do nothing (FAT, exFAT, NTFS, a pool of disks merged in `/DATA`), and for a folder of root's, the folder goes to the share account as before. A share made before this keeps working as it was: share it again to have its folder keep its owner. ([ReCasaOS/CasaOS#251](https://github.com/ReCasaOS/CasaOS/pull/251), asked in [ReCasaOS/CasaOS#248](https://github.com/ReCasaOS/CasaOS/issues/248))
- The installer brings `setfacl` (package `acl`) for it, when the system can install it: a box that cannot goes on, its shares hand their folder over as before. ([#523](https://github.com/ReCasaOS/CasaOS-Install/pull/523))

### Proof

The release run 47444609127 signed and published the installer as a pre-release on 2026-12-04 at 23:14Z, held with the work for Rocky Linux and AlmaLinux (`release/PRERELEASE`), so the promote job did not run. 14 of the 15 install-check legs were green; the optional Armbian x86 leg failed at the download of its cloud image, as for v0.5.267 (dl.armbian.com sent 305 of its 932 MB in the ten minutes the step allows), before any install. The lock file of the release (`components.lock`) names CasaOS `v0.4.152`. No leg shares a folder: the access lists are proven by the core's tests on a real filesystem as root (in CI too), and their effect through Samba by a try with Samba 4.22 in Docker, where an app's user read and deleted what the share dropped. Not seen on a real box yet.

## [0.5.271] - 2026-12-04

Components: CasaOS-Gateway `v0.4.44` (was `v0.4.43`), CasaOS-UserService `v0.4.43` (was `v0.4.42`), CasaOS-MessageBus `v0.4.33` (was `v0.4.32`), CasaOS-LocalStorage `v0.4.78` (was `v0.4.77`). The others as in v0.5.270.

A pre-release, like v0.5.270. With it every pinned service has its setup for Rocky Linux and AlmaLinux, so the install check's legs for those systems can be run against it; it stays a pre-release until they are green.

### Added

- **The last four services have their setup for Rocky Linux and AlmaLinux**: a `rhel` folder for the setup script of the gateway, the user service, the message bus and the storage service, found through the system's family like the folders of Debian and Ubuntu. Nothing changes on Debian and Ubuntu. ([ReCasaOS/CasaOS-Gateway#26](https://github.com/ReCasaOS/CasaOS-Gateway/pull/26), [ReCasaOS/CasaOS-UserService#24](https://github.com/ReCasaOS/CasaOS-UserService/pull/24), [ReCasaOS/CasaOS-MessageBus#16](https://github.com/ReCasaOS/CasaOS-MessageBus/pull/16), [ReCasaOS/CasaOS-LocalStorage#51](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/51))
- The storage service installs a tool it lacks (mdadm, for one) with the package manager the system has, `dnf` where there is no `apt-get`. ([ReCasaOS/CasaOS-LocalStorage#51](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/51))

### Changed

- **A Btrfs mirror is refused at once on a system whose kernel has no Btrfs**, with a message that says so, instead of failing in the middle of the work. The refusal needs evidence: a system that does not say what its kernel supports is let through as before. ([ReCasaOS/CasaOS-LocalStorage#51](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/51))

Nothing of this has run on a Rocky Linux or AlmaLinux machine yet: the install check has no leg for them until this release exists.

install check: result added after the check

## [0.5.270] - 2026-12-04

Components: CasaOS `v0.4.151` (was `v0.4.150`). The others as in v0.5.269.

A pre-release, like v0.5.269: it stays one until the work for Rocky Linux and AlmaLinux is released with its own components and proven on those systems.

### Added

- **The anonymous statistics say more, within what they already promised (versions, hardware, country).** Every event now carries the update channel and the night update's switch, the version of each installed module and the online catalogue of the modules the box read, the filesystem that holds `/DATA` and whether ZFS, a Btrfs mirror, mergerfs or LVM are used, the exact CPU (`Intel(R) N100`, or a board's chip such as `brcm,bcm2712`) and the graphics devices by their PCI identifiers, with their names when the box has `pci.ids`. Two events are new: `update_failed`, sent once after an install or an update that failed, from the marker the installer leaves since v0.5.269 (the release it was installing, the step it stopped at, what was put back), and `module_failed`, sent once after a module's job that failed. Every value is checked on the box and sent as `unknown` when it is not of its expected shape; nothing is sent while the statistics are off. *See what is sent*, in the settings, shows the new properties; the README lists them. ([ReCasaOS/CasaOS#250](https://github.com/ReCasaOS/CasaOS/pull/250), [ReCasaOS/CasaOS-Install#520](https://github.com/ReCasaOS/CasaOS-Install/pull/520))

### Changed

- The install check's capture leg also checks the new properties of `heartbeat`, and sends an `update_failed` from a marker it leaves, end to end.

### Proof

The release run 47434765937 signed and published the installer on 2026-12-04 as a pre-release; the 15 install-check legs were green at the first try, the two of Armbian and the two of Raspberry Pi OS included, and the promote job did not run (`release/PRERELEASE`). The lock file of the release (`components.lock`) names CasaOS `v0.4.151`. In the four Docker legs the local capture server got a `heartbeat` carrying the new properties, the `version_changed`, and one `update_failed` sent from the marker the leg left, with its four values; the marker was gone after it. No leg runs a module job that fails: `module_failed` is proven by the core's tests alone. No leg has ZFS, a Btrfs mirror, mergerfs, LVM, a graphics card or `pci.ids`: those values are proven by the core's tests, and the CPU and the graphics device were read once on a real x86 machine.

## [0.5.269] - 2026-12-04

Components: CasaOS `v0.4.150` (was `v0.4.149`), CasaOS-AppManagement `v0.4.153` (was `v0.4.148`), CasaOS-UI `v0.4.284` (was `v0.4.278`). The others as in v0.5.268.

A pre-release, like v0.5.268: it stays one until the work for Rocky Linux and AlmaLinux is released with its own components and proven on those systems.

### Added

- **An app can use the box's graphics card.** The settings of an app have a **Graphics card** switch per service, for the owner. The app's file keeps only the wish (`x-casaos: gpu: true`); the box works out what the container needs each time it creates it, so the same app moves to another box, or gets its card back after a restore, without an edit. With an Intel or AMD card the container gets the render device (`/dev/dri`) and the group that may open it. A box without a usable card says why, and an app that asks for a card the box no longer has still starts, without it. ([ReCasaOS/CasaOS-AppManagement#116](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/116), [ReCasaOS/CasaOS-UI#314](https://github.com/ReCasaOS/CasaOS-UI/pull/314), [#315](https://github.com/ReCasaOS/CasaOS-UI/pull/315))
- **NVIDIA cards.** The box never installs the NVIDIA driver: that stays the owner's. With the driver there, the switch says what is missing between the driver and Docker (the NVIDIA Container Toolkit, or its setup) and links to the help page; once it is ready the app gets the card. An app whose container cannot start with the card is started again without it. ([ReCasaOS/CasaOS-AppManagement#118](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/118), [ReCasaOS/CasaOS-UI#318](https://github.com/ReCasaOS/CasaOS-UI/pull/318), [ReCasaOS/CasaOS-Install#511](https://github.com/ReCasaOS/CasaOS-Install/pull/511))
- **An Install button for the NVIDIA Container Toolkit**, on Debian and Ubuntu, where the driver is there and the toolkit is not. It adds NVIDIA's package repository, after checking the fingerprint of its key, and installs the toolkit; a window follows the steps and says at which one it stopped. Docker is not restarted and no running app is touched: the box asks Docker for the card by its device name (CDI), which Docker reads without a restart. Measured on Debian 12, Debian 13 and Ubuntu 24.04. ([ReCasaOS/CasaOS#249](https://github.com/ReCasaOS/CasaOS/pull/249), [ReCasaOS/CasaOS-AppManagement#120](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/120), [ReCasaOS/CasaOS-UI#320](https://github.com/ReCasaOS/CasaOS-UI/pull/320), [ReCasaOS/CasaOS-Install#517](https://github.com/ReCasaOS/CasaOS-Install/pull/517))
- **Private registries.** Settings has a **Private registries** window, for the owner: the registries the box signs in to (ghcr.io, a registry of one's own, a private repository of Docker Hub), each with its user name. The box tries a login before it keeps it and says why a registry refuses; a password never comes back. The logins are in Docker's own config for root, the file `docker login` writes, so every pull and update check uses them, and that file joins the backup of the box. ([ReCasaOS/CasaOS-AppManagement#117](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/117), [ReCasaOS/CasaOS-UI#317](https://github.com/ReCasaOS/CasaOS-UI/pull/317))

### Changed

- **The dashboard is built with Vite 8** instead of Vue CLI 5, with CodeMirror 6, xterm 6 and newer libraries under it. Nothing is meant to look different; the first page weighs less (its entry file goes from 864 kB to 130 kB). The work of nochilli, finished here. ([ReCasaOS/CasaOS-UI#319](https://github.com/ReCasaOS/CasaOS-UI/pull/319), from [#312](https://github.com/ReCasaOS/CasaOS-UI/pull/312))
- CasaOS-AppManagement `v0.4.153` also carries its part of the work for Rocky Linux and AlmaLinux: a `rhel` folder for its setup script. Nothing changes on Debian and Ubuntu. ([ReCasaOS/CasaOS-AppManagement#119](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/119))
- The installer leaves a marker when an install or an update fails (the step it had reached and what was put back), for the anonymous statistics. No pinned service reads it yet: nothing is sent until the core that does is released. None is left with `--no-telemetry`. ([ReCasaOS/CasaOS-Install#520](https://github.com/ReCasaOS/CasaOS-Install/pull/520))

### Fixed

- **"Update every app" no longer says it asks the registries.** The window said it was asking every image's registry and asked none: its list comes from the last check the box kept, and still does. It now says "Loading…", and the plan gets five minutes instead of one, for a box that measures every app's data for the copy before the update. ([ReCasaOS/CasaOS-UI#316](https://github.com/ReCasaOS/CasaOS-UI/pull/316))
- **The question about room for the copy before an update is asked.** Updating one app never asked "Not enough room for the copy before the update. Update without a copy?": the update started and the box refused it. ([ReCasaOS/CasaOS-UI#316](https://github.com/ReCasaOS/CasaOS-UI/pull/316))
- **An app that refuses to open in a frame says so**, with a link to open it in a new tab, instead of an empty frame. ([ReCasaOS/CasaOS-UI#316](https://github.com/ReCasaOS/CasaOS-UI/pull/316))
- **A login of Docker Hub is used for the images of Docker Hub.** It was looked for under the first part of the image's name, where `docker login` files it under Docker Hub's own address, so it was never found. ([ReCasaOS/CasaOS-AppManagement#117](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/117))
- **The update check signs in with the password as typed.** A password with a `?` or a `~` at some places pulled its image and failed its update check. ([ReCasaOS/CasaOS-AppManagement#117](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/117))

### Proof

The release run 47434544899 signed and published the installer on 2026-12-04 as a pre-release; the 15 install-check legs were green at the first try, the two of Armbian and the two of Raspberry Pi OS included, and the promote job did not run (`release/PRERELEASE`). The lock file of the release (`components.lock`) names CasaOS `v0.4.150`, CasaOS-AppManagement `v0.4.153` and CasaOS-UI `v0.4.284`. The legs ask the dashboard's page and get it (200) from the build made with Vite; none runs it in a browser. No leg has a graphics card and none opens the new windows: the graphics card work is proven by the tests of its services and by runs of the real services on Debian 12, Debian 13 and Ubuntu 24.04 under WSL2 with a real NVIDIA card, where the toolkit was installed from the button, Docker was not restarted and an app got the card. Not seen yet: a Linux box with its own NVIDIA driver, arm64, a real transcode, a login to a real private registry from the window, and the dashboard built with Vite on a real box.

## [0.5.268] - 2026-12-04

Components: CasaOS `v0.4.149` (was `v0.4.148`). The others as in v0.5.267.

A pre-release: it stays one until the work for Rocky Linux and AlmaLinux below is released with its own components and proven on those systems.

### Fixed

- **Windows sees the box again on Debian 13.** Debian 13 has no `wsdd` package, so the installer went on without it (`E: Package 'wsdd' has no installation candidate`) and the box no longer showed in the Network view of Windows Explorer; its shares still opened by `\\name`. The installer now installs `wsdd`, and `wsdd2` only where `wsdd` cannot be installed (Debian 14 has `wsdd` again and no `wsdd2`); the box's discovery service runs `wsdd` when it is there and `wsdd2` otherwise, for Windows discovery only, on the same interface. Where a firewall is on, the port `wsdd2` answers on (3702/tcp) is opened. ([ReCasaOS/CasaOS-Install#515](https://github.com/ReCasaOS/CasaOS-Install/pull/515), [ReCasaOS/CasaOS#247](https://github.com/ReCasaOS/CasaOS/pull/247), reported in [ReCasaOS/CasaOS-UI#312](https://github.com/ReCasaOS/CasaOS-UI/pull/312))
- **One discovery service, not two.** The `wsdd` package of Debian 12 and Ubuntu 22.04, and the `wsdd2` package, start a service of their own beside the box's. On those boxes the box's own service could not take its port (`Address already in use`), so the setting of the interfaces in `/etc/casaos/smb-discovery.conf` had no effect. The packages' services are now turned off and the box's own one answers alone. ([ReCasaOS/CasaOS#247](https://github.com/ReCasaOS/CasaOS/pull/247))

### Added

- **The installer's part of the work for Rocky Linux and AlmaLinux 9 and 10** (a reduced box: no modules, no Docker or system updates from the dashboard, no system upgrade, no USB auto-mount): packages with `dnf -y`, EPEL where a package comes from it, mergerfs from its project at a pinned version with its digest checked, Docker through get.docker.com, the dashboard's ports and Samba opened in firewalld and two SELinux booleans turned on, once and written down for the uninstaller. It has not run on those systems yet, and the services this release pins do not have their setup for that family. Nothing changes on Debian and Ubuntu. ([ReCasaOS/CasaOS-Install#514](https://github.com/ReCasaOS/CasaOS-Install/pull/514))

### Proof

The release run 47429622749 signed and published the installer on 2026-12-04 as a pre-release; the 15 install-check legs were green in the end, and the promote job did not run (`release/PRERELEASE`). The first try of the Armbian x86 leg stopped while downloading its image (10 minutes, 306 of 932 MB): the installer never ran there; the leg was run again and passed. The lock file of the release (`components.lock`) names CasaOS `v0.4.149`. On Debian 13, Raspberry Pi OS and Armbian x86 (Trixie) the installer said `E: Package 'wsdd' has no installation candidate` and installed `wsdd2`; on Debian 12 and Ubuntu 24.04 it installed `wsdd`; no unit had failed after the Debian 13 install. No leg asks the box for Windows discovery: that is proven in Debian 13 and Debian 12 containers running systemd ([ReCasaOS/CasaOS#247](https://github.com/ReCasaOS/CasaOS/pull/247)), not yet from a real Windows.

## [0.5.267] - 2026-12-04

Components: CasaOS `v0.4.148` (was `v0.4.146`). The others as in v0.5.266.

### Changed

- **The update window shows the notes of every release you skipped.** It showed only the notes of the release on offer, so a box a few releases behind missed what the ones in between changed. It now lists each release after the one installed, up to the one on offer, newest first, and the title of each links to its page on GitHub. A box on releases reads the releases only, one on the pre-release channel the pre-releases too. Twenty at most, then a link to all releases. ([ReCasaOS/CasaOS#246](https://github.com/ReCasaOS/CasaOS/pull/246), asked in [ReCasaOS/CasaOS#243](https://github.com/ReCasaOS/CasaOS/issues/243))
- CasaOS `v0.4.148` also carries the first part of the work for Rocky Linux and AlmaLinux: the Samba service is found by its name on the system (`smbd`, or `smb` there). Nothing changes on Debian and Ubuntu, where it stays `smbd`. ([ReCasaOS/CasaOS#245](https://github.com/ReCasaOS/CasaOS/pull/245))

### Proof

The release run 47421508311 signed and published the installer on 2026-12-04; 14 of the 15 install-check legs were green, the one of Armbian arm64 and the two of Raspberry Pi OS included, and the promote job made the release Latest at 21:13Z. The Armbian x86 leg, optional, failed twice at the download of its cloud image: dl.armbian.com sent 305 of its 932 MB in the ten minutes the step allows, so the box was never started; an optional leg that fails does not hold the release back, and it did not. The lock file of the release (`components.lock`) names CasaOS `v0.4.148`. No leg opens the update window: the notes of the skipped releases are proven by the tests of the core, and the Markdown they make was rendered with `marked`, each title a link to its release. A box sees them from its next update on: the update to this release is still shown by the core it replaces. Not seen on a real box yet.

## [0.5.266] - 2026-12-04

Components: CasaOS `v0.4.146` (was `v0.4.145`), CasaOS-AppManagement `v0.4.148` (was `v0.4.147`), CasaOS-UI `v0.4.278` (was `v0.4.277`). The others as in v0.5.265.

### Added

- **The box watches the addresses you name, and says when one stops answering.** *Settings* has an *Address monitoring* line, for the owner of the box: up to twenty addresses, an app of the box by its address on the network, a site, another machine. The box asks each one every minute, dashboard open or not. An address answers when its status is 2xx or 3xx; after three failed reads in a row it is down, and an alert is sent in a new category, on by default, then another when the address answers again. The new home has an *Addresses* card that says how many answer, with the status and the time of the last read of each, and an address that is down is listed in *Needs attention*. `localhost` is refused: an app of the box is watched by the address of the box on the network. Nothing is read in the five minutes after the box starts, nor while an update of Docker or an upgrade of the system holds the apps down. The list is part of the backup of the box. ([ReCasaOS/CasaOS#242](https://github.com/ReCasaOS/CasaOS/pull/242), [ReCasaOS/CasaOS-AppManagement#115](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/115), [ReCasaOS/CasaOS-UI#313](https://github.com/ReCasaOS/CasaOS-UI/pull/313))

### Proof

The release run 47382174978 signed and published the installer on 2026-12-04; the 14 install-check legs were green, the two of Armbian and the one of Raspberry Pi OS included, and the promote job made the release Latest at 17:31Z. The lock file of the release (`components.lock`) names CasaOS `v0.4.146`, CasaOS-AppManagement `v0.4.148` and CasaOS-UI `v0.4.278`. No leg watches an address: the reads, the outage after three failures and the alert are proven by the tests of the core, the window and the card by the dashboard's own tests and a look in a browser against the development stub. No address has been watched on a real box yet, and no alert of this kind was ever sent.

## [0.5.265] - 2026-12-04

Components: CasaOS-UI `v0.4.277` (was `v0.4.276`). The others as in v0.5.264.

### Added

- **The global variables have a screen.** The variables given to every app of the box, an API key for example, could only be set through the API. *Settings* now has a *Global variables* line, for the owner of the box: it lists the variables with their values hidden, shows one value on request, and adds, edits or deletes one variable at a time. Each change brings the running apps up again to take it: the screen says so before it is made, with how many apps restart, and asks nothing when no app runs. A name takes letters, digits and `_`, and no digit first. ([ReCasaOS/CasaOS-UI#311](https://github.com/ReCasaOS/CasaOS-UI/pull/311))

### Proof

The release run 47362574066 signed and published the installer on 2026-12-04; the 13 install-check legs were green in the end, and the promote job made the release Latest at 16:43Z. The first try of the Armbian x86 leg was cut by the 45 minutes of its job: its image took 30 minutes to come, then the runner's apt stalled. A cut leg is cancelled, not failed, so the run was cancelled and the release not offered though the leg is optional; the leg was run again and passed. The lock file of the release (`components.lock`) names CasaOS-UI `v0.4.277`. No leg opens the global variables screen: it is proven by the dashboard's own tests and was seen in a browser against the development stub, not on a real box yet.

## [0.5.264] - 2026-12-04

Components: CasaOS-UI `v0.4.276` (was `v0.4.274`). The others as in v0.5.263.

### Fixed

- **A file sent from the Files tab of a container arrives with its content.** The dashboard sent the upload as JSON, so the file's content never left the browser. It now goes out as a form, as the picture of an account already did. ([ReCasaOS/CasaOS-UI#310](https://github.com/ReCasaOS/CasaOS-UI/pull/310))
- **A restart whose answer was lost is no longer told to be tried again.** When an upgrade of the system asks the machine to restart, the core can be stopped before its answer is out, and the page said "Try again", which invited a second restart. A 502, 503 or 504 to a call that changes the machine is now told like a call that timed out: it may have been carried out, and the state shown is what the machine says. A read keeps "try again". The modules page follows the same rule. ([ReCasaOS/CasaOS-UI#309](https://github.com/ReCasaOS/CasaOS-UI/pull/309))

### Proof

The release run 47343511975 signed and published the installer on 2026-12-04; the 12 install-check legs were green, Armbian included, and the promote job made the release Latest at 14:02Z. The lock file of the release (`components.lock`) names CasaOS-UI `v0.4.276`. No leg sends a file to a container, and none loses the answer to a restart: the upload is proven by a test of the dashboard that reads the request as it leaves, the restart message by the dashboard's own tests. Neither is seen on a real box yet.

## [0.5.263] - 2026-12-04

Components: modules `mcp` `v0.5.0` (was `v0.4.0`), `virt` `v0.2.10` (was `v0.2.9`). The others as in v0.5.262.

### Changed

- **A new VM can have its file systems frozen for a live snapshot, and AppData is no longer shared whole with a VM.** A new VM gets the channel of the QEMU guest agent: without it, freezing the guest's file systems before a live snapshot could never work, even with `qemu-guest-agent` in the guest. VMs made before keep their definition. A folder shared with a VM can no longer be `/DATA/AppData` itself, which handed the guest every app's data; one app's folder under it is still accepted. A box that has the module already gets this version from the online catalogue; this release makes it the one a new install takes. ([ReCasaOS/CasaOS-VirtManagement#21](https://github.com/ReCasaOS/CasaOS-VirtManagement/pull/21))
- **The AI access module carries the version of the `recasaos` command line.** The release of the module now also holds `recasaos`, a command line for a terminal on the owner's computer, which talks to the module with a token from the *AI access* card and has the rights of that token. Nothing changes in what the module does on a box: a new install takes `v0.5.0` so that the module and the command line people download are at the same version. The installer does not install the command line.

### Proof

The release run 47330320773 signed and published the installer on 2026-12-04; the 12 install-check legs were green, Armbian included, and the promote job made the release Latest at 13:21Z. The module catalogue of the release (`modules-catalogue-v0.5.263.json`) names `mcp` `v0.5.0`, `virt` `v0.2.10` and `vuln-scan` `v0.2.5`, the versions the online catalogue offers. The release of `mcp` `v0.5.0` lists eight files in its `checksums.txt`: the build kept the two archives of the module. No leg installs a module, makes a VM or shares a folder with one: the two changes of the VM module are proven by its own tests, and are not seen on a real box yet.

## [0.5.262] - 2026-12-04

Components: module `mcp` `v0.4.0` (was `v0.2.4`). The others as in v0.5.261.

### Added

- **An assistant can read and manage the whole box.** The AI access module now describes the drives and the storage (disks, storages, RAID arrays and Btrfs mirrors, SnapRAID, ZFS, LVM, disk sleep, USB and cloud drives), the folders shared on the network and the apps published outside with their protection, the fleet, the accounts, the files, and the rest of the box (Docker's data folder, notifications, ports, power savings, weather, module cards): 404 actions are described and classed. Whatever can lose data, make the box unreachable, open it more than before or cut someone off goes through `destroy`, a tool of its own that only a token allowed everything can call; what takes a password, hands back a code, gives a way in or carries the content of a file is not offered. A box that has the module already gets this version from the online catalogue; this release makes it the one a new install takes. ([ReCasaOS/ReCasaOS-MCP#15](https://github.com/ReCasaOS/ReCasaOS-MCP/pull/15), [#17](https://github.com/ReCasaOS/ReCasaOS-MCP/pull/17), [#19](https://github.com/ReCasaOS/ReCasaOS-MCP/pull/19), [#20](https://github.com/ReCasaOS/ReCasaOS-MCP/pull/20), [#21](https://github.com/ReCasaOS/ReCasaOS-MCP/pull/21), [#22](https://github.com/ReCasaOS/ReCasaOS-MCP/pull/22))

### Fixed

- **Tailscale's package source left aside by an earlier upgrade of the system is put back.** Before v0.5.260, an upgrade of the system put Tailscale's apt source aside and never put it back, and a box upgraded then still had no source to update Tailscale from. At its next update, the installer finds that file and, when it is the line the installer itself wrote for the older release, writes it again for the release the box is on and removes the file put aside. It changes nothing when the file is the owner's own, when a source is already in place, when Tailscale's repository does not answer or does not serve the release, or while an upgrade of the system is open. ([ReCasaOS/CasaOS-Install#492](https://github.com/ReCasaOS/CasaOS-Install/pull/492))

### Proof

The release run 47320356630 signed and published the installer on 2026-12-04; the 12 install-check legs were green, Armbian included, and the promote job made the release Latest at 11:15Z. The module catalogue of the release (`modules-catalogue-v0.5.262.json`) names `mcp` `v0.4.0`, with `virt` `v0.2.9` and `vuln-scan` `v0.2.5` as before. No leg installs the AI access module or calls one of its actions, and none upgrades the system: the actions are proven by the module's own tests, the return of Tailscale's source by the installer's script tests. Neither is seen on a real box yet.

## [0.5.261] - 2026-12-04

Components: CasaOS `v0.4.145` (was `v0.4.144`). The others as in v0.5.260.

### Fixed

- **The commands to put Docker's package source back by hand are printed as they are.** When the last block of an upgrade of the system leaves Docker's source aside, or stops on it, it prints the commands to put it back. For a source kept in a `.sources` file, one of those commands came out with a character missing on Debian and Ubuntu, so the line that was printed was not the one to copy. A source kept in a `.list` file, the usual case, was printed right. ([ReCasaOS/CasaOS#241](https://github.com/ReCasaOS/CasaOS/pull/241))

### Proof

The release run 47298229574 signed and published the installer on 2026-12-04; the 12 install-check legs were green, Armbian included, and the promote job made the release Latest at 08:51Z. No leg upgrades the system, so none prints these commands: the change is proven by the core's own test of the text, and by hand under dash, where `echo` turns the `\1` of the command into a byte and `printf` prints it as it is. It is not yet seen on a real upgrade.

## [0.5.260] - 2026-12-04

Components: CasaOS `v0.4.144` (was `v0.4.143`). The others as in v0.5.259.

### Fixed

- **Tailscale's package source is put back after an upgrade of the system.** The installer writes Tailscale's apt source in a file of its own. An upgrade of the system put that file aside with the other vendors' sources and never put it back, so Tailscale had no source left to update from. The last block of the upgrade now writes it again for the new release, the way it does for Docker's; when Tailscale's repository does not answer, the file stays aside and the commands to put it back by hand are printed. The readiness report says it as a note with Docker's, where it warned on every box. A source of Tailscale's that shares its file with another vendor, or sits in `sources.list`, stays aside as before. ([ReCasaOS/CasaOS#240](https://github.com/ReCasaOS/CasaOS/pull/240))

### Proof

The release run 47291429881 signed and published the installer on 2026-12-04; the 12 install-check legs were green, Armbian included, and the promote job made the release Latest at 08:01Z. The os-readiness-proof run 47293384025 installed v0.5.260 on a Debian 11 and an Ubuntu 22.04 guest, and both were green: on the clean box `sources_third_party` is a note that names `docker.list` in `docker_files` and `tailscale.list` in `tailscale_files`, with no `other_files` ([#489](https://github.com/ReCasaOS/CasaOS-Install/pull/489) is the expectation it ran with). No leg upgrades the system: the file put back after the upgrade is proven by the core's own tests, which run the lines of the last block in a shell (published, not published, no network, no curl, a second run); it is not yet seen on a real upgrade.

## [0.5.259] - 2026-12-03

Components: CasaOS `v0.4.143` (was `v0.4.142`), CasaOS-UI `v0.4.274` (was `v0.4.273`). The others as in v0.5.258.

### Fixed

- **An upgrade of the system is refused before it starts when GRUB is set to be written to something that is not a disk.** On a machine that starts in BIOS mode, the package of GRUB keeps the list of the devices it writes itself to. When that list names a RAID array (some hosting images do, with `/boot` on an array), the update of GRUB ended in error in the middle of the upgrade, after the point of no return, and the upgrade stopped there. The readiness report now refuses such a machine, names what kind of device is in the list, and says how to set the disks again (`sudo dpkg-reconfigure grub-pc`); the plan's first block stops on it as well, and on a device that is gone. A disk or a partition passes. ([ReCasaOS/CasaOS#239](https://github.com/ReCasaOS/CasaOS/pull/239), [ReCasaOS/CasaOS-UI#305](https://github.com/ReCasaOS/CasaOS-UI/pull/305), [ReCasaOS/CasaOS-UI#308](https://github.com/ReCasaOS/CasaOS-UI/pull/308))

### Proof

The release run 47169103635 signed and published the installer on 2026-12-03; the 12 install-check legs were green, Armbian included, and the promote job made the release Latest at 18:40Z. No leg has GRUB set to be written to a RAID array, and none upgrades the system: the refusal is proven by the core's own tests (the readiness check on a fake machine, the plan's first block on fake commands) and by the interface's tests of its sentence. The machine the upgrade stopped on was mended by hand and finished its upgrade; the refusal itself is not yet seen on a real box.

## [0.5.258] - 2026-12-03

Components: CasaOS-UI `v0.4.273` (was `v0.4.269`), CasaOS-LocalStorage `v0.4.77` (was `v0.4.76`), CasaOS-AppManagement `v0.4.147` (was `v0.4.146`). The others as in v0.5.257.

### Added

- **The Logs page on a phone.** Under 768 px, the filters card gives way to one line of tools: the search, **Filters** (with the number of filters set) and an actions button. The filters set show as chips, each taken away by its cross. **Filters** opens a sheet from the bottom (range, level and output as segments, the box on a master, regex); the actions button opens another one (Pause, Now, Download, Clear, the time, and Restart and Stop for one app the account may change). With one app read, its name is left out of each line. ([ReCasaOS/CasaOS-UI#302](https://github.com/ReCasaOS/CasaOS-UI/pull/302))
- **The time of a log line, to choose.** Full, short (hours and minutes) or not shown: a phone shows it short and a wider screen in full, until this browser chooses, from the sheet or from a select beside the actions.

### Changed

- **A warning or an error in the logs carries a badge** after the time (WARN, ERROR) instead of a tinted row; an ordinary line has none.

### Fixed

- **Scrolling up in the logs no longer stops at 20 000 lines.** Older pages are read past it, the newest lines go instead, and **Now** reads the live end again. ([ReCasaOS/CasaOS-UI#301](https://github.com/ReCasaOS/CasaOS-UI/pull/301))
- **Clear stays cleared on a fleet box.** The lines a fleet box sends again at each poll no longer come back after **Clear**.
- **No line of the logs is lost when the size cap removes today's file.** A read that went on from a line of that file found nothing, then began in the middle of a line, once the file was made again; and a line written during the removal went with it. ([ReCasaOS/CasaOS-AppManagement#112](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/112))
- **The live I/O of the ZFS tab shows on OpenZFS 2.1 to 2.3.** It read a counter these versions do not have; it now adds up the counters of the pool's datasets (volumes are not counted). The parsers are now tested on outputs captured on OpenZFS 2.1, 2.2 and 2.3. ([ReCasaOS/CasaOS-LocalStorage#48](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/48))
- **Create Storage and Create RAID sit above the tabs of the Storage manager on a phone**, no longer over them. ([ReCasaOS/CasaOS-UI#299](https://github.com/ReCasaOS/CasaOS-UI/pull/299))
- **The window to make a virtual machine offers "Start it when this machine starts" only when the VM module can do it** (v0.2.4 and later), as the detail page already did. ([ReCasaOS/CasaOS-UI#300](https://github.com/ReCasaOS/CasaOS-UI/pull/300))
- **A box running CasaMOD keeps the new dashboard after an update.** CasaMOD put back, at each start, the page it saved at its first one, which still loaded the old dashboard. Once an update is kept, its saved page becomes the new one and CasaMOD is restarted, so its mods land on it. ([ReCasaOS/CasaOS-Install#476](https://github.com/ReCasaOS/CasaOS-Install/pull/476), refs [ReCasaOS/CasaOS#82](https://github.com/ReCasaOS/CasaOS/issues/82))

### Proof

The release run 47159905209 signed and published the installer on 2026-12-03; the 12 install-check legs were green, Armbian included, and the promote job made the release Latest at 17:49Z. No leg opens the Logs page on a phone, reads a ZFS pool or runs CasaMOD: the phone layout and the time choice are proven by the interface's own tests and a mock dev server, the ZFS I/O by LocalStorage's tests on outputs captured from OpenZFS 2.1, 2.2 and 2.3 in virtual machines, the lost-line fix by AppManagement's own tests, and the CasaMOD refresh by the installer's shell test, not yet on a box with real disks or a real CasaMOD.

## [0.5.257] - 2026-12-03

Components: CasaOS-LocalStorage `v0.4.76` (was `v0.4.75`), CasaOS-UI `v0.4.269` (was `v0.4.268`). The others as in v0.5.256.

### Added

- **A Btrfs mirror beside the mdadm RAID.** **Create a RAID** offers a Btrfs mirror (RAID1, data and metadata on two copies) first, and takes it by default when exactly two blank disks are offered. Its panel adds a disk, replaces one, takes one out (its data moves to the other disks first, and the panel says when it may be unplugged) and deletes the mirror. A monthly check reads every copy at an hour you choose and repairs from the other copy what it can; you may also start or stop one by hand. A mirror that started with a disk missing is put back on two copies once the disk is back or replaced. **Needs attention** names a lost disk by its model and serial, with its old name as a hint, and says what the last check repaired or could not. btrfs-progs is installed when the first mirror is made. A Btrfs filesystem made by hand is shown and may be checked, not changed. One disk of a mirror can no longer be formatted alone. Only mirrors: no other Btrfs RAID level, no snapshots. ([ReCasaOS/CasaOS-LocalStorage#47](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/47), [ReCasaOS/CasaOS-UI#298](https://github.com/ReCasaOS/CasaOS-UI/pull/298), refs [ReCasaOS/CasaOS#67](https://github.com/ReCasaOS/CasaOS/issues/67))

### Proof

The release run 47077946479 signed and published the installer on 2026-12-03; the 12 install-check legs were green, Armbian included, and the promote job made the release Latest at 09:51Z. No leg makes a RAID: the Btrfs mirror is proven by LocalStorage's own tests, by a whole cycle on a real kernel with loop disks (create, lose a disk, start degraded, replace, back to two copies), and by the interface's own tests, not yet on a box with real disks.

## [0.5.256] - 2026-12-02

Components: CasaOS-UI `v0.4.268` (was `v0.4.267`). The others as in v0.5.255.

### Changed

- **The Containers tab of an app is drawn as cards.** It was a table of eight columns. Each container is now a card: its name, state and health on top with its actions, the image on its own line, and four tiles (processor with its curve of the last 15 minutes, memory with its bar against the limit, published ports, how long it has been running or stopped). Past two containers the cards arrive folded on one line, so that an app of five containers still fits the window; a container that is stopped, one whose health check fails and one past 90 % of its processor or memory arrive open. Under a tenth of a core the processor reads "less than 0.1 core" instead of "0 core". After a sketch from a user, kendikaku. ([ReCasaOS/CasaOS-UI#297](https://github.com/ReCasaOS/CasaOS-UI/pull/297))

### Added

- **A way to the Containers tab from the card of an app.** The menu of the card has a **Containers** entry under **Setting**. On the new dashboard (beta), the state under the name of the app ("Running") is a link to the tab; past one container, its hint says how many there are. The rest of the card still opens the app. Both are for an account that may change the app.

### Proof

The release run 46984606030 signed and published the installer on 2026-12-02, and 11 of the 12 install-check legs were green. The twelfth, Armbian, could not download its cloud image: Armbian's server (`dl.armbian.com`) answered 502 that whole evening, and the release stayed a pre-release. The leg was run again on 2026-12-03, once the server answered: the 12 legs are green and the promote job made the release Latest. No leg opens the settings of an app: the Containers tab is proven by the interface's own tests and by the local mock, not yet seen on a box.

## [0.5.255] - 2026-12-02

Components: CasaOS-UI `v0.4.267` (was `v0.4.266`). The others as in v0.5.254.

### Fixed

- **The layout of the new dashboard (beta) is kept for every account.** An account that is not the administrator could arrange its dashboard and save, and found the default one again at the next opening: its saved layout was not read when the page opened. ([ReCasaOS/CasaOS-UI#296](https://github.com/ReCasaOS/CasaOS-UI/pull/296))

### Changed

- **Storage and Backups are the same cards in every zone of the new dashboard.** Moved to the left column or under the apps, they turned back into the panels of before the cards. They are now the cards they are on top, wherever they stand; the list of the drives, **Manage storage**, **Back up** and **Manage** are one click away, behind the card. Two cases keep a panel: an account that may only read keeps the panel of the drives, since its card opens nothing, and the two panels still stand beside the compact tiles.

### Proof

The release run 46980158459 signed and published the installer on 2026-12-02, and 11 of the 12 install-check legs were green. The twelfth, Armbian, could not download its cloud image (`dl.armbian.com` answered 502), and the release stayed a pre-release. The leg was run again on 2026-12-03: the 12 legs are green, and the promote job made the release Latest until v0.5.256 followed it a few minutes later. No leg opens the dashboard's layout: the two fixes are proven by the interface's own tests and by the local mock.

## [0.5.254] - 2026-12-02

Components: CasaOS-UI `v0.4.266` (was `v0.4.265`). The others as in v0.5.253.

### Added

- **Each account arranges the new dashboard (beta).** A button beside the bell opens **Customize the dashboard**: the cards listed by zone, with a row per card to choose its zone, move it up or down, or hide it. Nothing changes before **Save**; **Reset to the default layout** goes back to the dashboard of before any choice. ([ReCasaOS/CasaOS#234](https://github.com/ReCasaOS/CasaOS/issues/234), [ReCasaOS/CasaOS-UI#295](https://github.com/ReCasaOS/CasaOS-UI/pull/295))
  - **Every card can be hidden**, the five on top included (CPU, Memory, Storage, Network, Backups), and the fleet. "Needs attention" can be moved, not hidden.
  - **Three zones**: the row on top, for the five measures; the left column; and a new row under the apps, in as many columns as the width gives. An API widget can still be a chip in the top bar, now chosen from the same window.
  - **A card takes the form of its zone**: out of the top row, Storage and Backups are their panels (the drives, the thread of backups, their buttons) and CPU, Memory and Network are their cards. With no card in the left column, the apps take the whole width.
  - The layout is each account's own, kept with the order of the widgets that the classic dashboard already shares with the new one; the classic dashboard shows none of the new cards and no longer rewrites that list without them.
  - Untouched, the dashboard is the one of v0.5.253.

### Changed

- **The Widgets Settings card leaves the new dashboard**: its list, its search bar switch and the chip button of an API widget are in the Customize window. The classic dashboard keeps its card.

### Known limits

- The row on top takes the five measures only, and the window has buttons, no drag and drop.
- A browser tab left open on an older interface, or an update that is put back, rewrites the shared list without the layout: the dashboard is then the default one again, and nothing else is lost.

### Proof

The release run 46957065167 signed and published the installer on 2026-12-02, and 11 of the 12 install-check legs were green. The twelfth, Armbian, could not download its cloud image (`dl.armbian.com` answered 502), and the release stayed a pre-release. The leg was run again on 2026-12-03: the 12 legs are green, and the promote job made the release Latest until v0.5.255 followed it a few minutes later. No leg opens the dashboard's layout: it is proven by the interface's own tests and by the local mock, not yet seen on a box.

## [0.5.253] - 2026-12-02

Components: CasaOS `v0.4.142` (was `v0.4.141`), CasaOS-UI `v0.4.265` (was `v0.4.264`). The others as in v0.5.252.

### Changed

- **The five cards on top of the new dashboard (beta) show more than a figure.** CPU, Memory, Storage, Network and Backups each have a head with an icon, the figure with its word ("56 GB used"), and a short curve of the last 15 minutes read from the history the machine already keeps, so the curves are full as soon as the home opens. A figure above 90 % gets a word in the head ("High", "Almost full") and not only a colour.
  - **CPU** has a thin bar per processor, beside the power and the temperature. The core now says the load of each processor.
  - **Storage** says the health of every drive ("Healthy", or how many have failed and the first one's name), names a data drive that is over 90 % full, and gives the read and write speed of all disks.
  - **Network** has its two rates with arrows in the colours of their curves.
  - **Backups** has the seven last days with their initials, what runs now (the app, the destination, how far it is), and the reason of a failure on one line for the accounts that may change things.
  - The Storage and Backups cards of the left column are no longer shown beside them, as they said the same things; they come back with the compact tiles, which stay in the dashboard's settings. An account that may only read keeps the Storage card of the left column. An open rebuild of the box is now said in "Needs attention".
  - On a phone the compact tiles are shown whatever the setting.
- **The Containers tab of an app's settings fits its window.** Eight columns: how long a container has run, or when it stopped and its exit code, sit under its state; the processor is said in cores of those allotted ("2.1 cores of 4"), with a curve of the last 15 minutes; the memory against its limit on one line; the published ports as chips. A total heads an app with several containers. ([ReCasaOS/CasaOS#232](https://github.com/ReCasaOS/CasaOS/issues/232), [ReCasaOS/CasaOS#235](https://github.com/ReCasaOS/CasaOS/pull/235), [ReCasaOS/CasaOS-UI#294](https://github.com/ReCasaOS/CasaOS-UI/pull/294))

## [0.5.252] - 2026-12-02

Components: CasaOS `v0.4.141` (was `v0.4.140`), CasaOS-UI `v0.4.264` (was `v0.4.263`), modules `virt` `v0.2.9` (was `v0.2.8`), `vuln-scan` `v0.2.5` (was `v0.2.3`), `mcp` `v0.2.4` (was `v0.2.3`). The others as in v0.5.251.

### Changed

- **A machine with modules can take the upgrade of the operating system (beta).** The readiness report refused any machine with a module installed (virtual machines, the vulnerability scan, AI access), and a machine with libvirt, and the only way through was to remove the modules and libvirt by hand. The upgrade now pauses the modules itself.
  - **Before the hop**, last of its checks, the core asks each module to get ready and stops its service. The virtual machines module shuts every machine down as a press of its power button does, never by force, and keeps the list of the ones that were running.
  - **After it**, whenever no upgrade holds the machine any more (it succeeded, it was undone, it was called off), the services are started again and the virtual machines that were running are started again.
  - **A module that is not ready in its time** (three minutes for the virtual machines) refuses the start: nothing is changed, and what was shut down is started again. The page names the module and says why.
  - **A machine that restarts in the middle of a hop** has its modules paused again before the hop is gone on with.
  - The readiness report now says which modules will be paused. It still refuses a module that is too old to say what it needs (update it first), and every server software other than the libvirt of the virtual machines module (a database, a mail or directory server).
  - The modules of this release say what they need; a module installed before it is updated with the release.
  - Not tried yet on a real machine: an upgrade from Ubuntu 22.04 to 24.04, or from Debian 12 to 13, with virtual machines. ([ReCasaOS/CasaOS#230](https://github.com/ReCasaOS/CasaOS/pull/230), [ReCasaOS/CasaOS-VirtManagement#20](https://github.com/ReCasaOS/CasaOS-VirtManagement/pull/20), [ReCasaOS/ReCasaOS-VulnScan#12](https://github.com/ReCasaOS/ReCasaOS-VulnScan/pull/12), [ReCasaOS/ReCasaOS-MCP#14](https://github.com/ReCasaOS/ReCasaOS-MCP/pull/14), [ReCasaOS/CasaOS-UI#291](https://github.com/ReCasaOS/CasaOS-UI/pull/291))
- **The Security window of an app names each image as its containers do**, with the services that run it, instead of by its digest alone: the vulnerability scan module now says it. ([ReCasaOS/ReCasaOS-VulnScan#13](https://github.com/ReCasaOS/ReCasaOS-VulnScan/pull/13))

### Proof

The release run 46880898697 passed at once: the sign job was approved, the installer was published, the 12 install-check legs were green, and the promote job made the release Latest. The module catalogue of the release (`modules-catalogue-v0.5.252.json`) names `virt` `v0.2.9`, `vuln-scan` `v0.2.5` and `mcp` `v0.2.4`, each with what it needs around an upgrade of the operating system. No leg of this run upgrades an operating system: the pause of the modules is proven by the tests of the core and of the modules (the virtual machines module against libvirt's test driver), and not yet by a hop on a machine with virtual machines.

## [0.5.251] - 2026-12-02

Components: CasaOS-UI `v0.4.263` (was `v0.4.262`). The others as in v0.5.250.

### Fixed

- **An old Docker update result no longer comes back each time System packages is opened.** The window showed the result of the last Docker update at every opening: "Docker was updated to 29.9.3" above a Docker that was 29.10.1 by then, and Dismiss lasted until the window was closed. Dismiss is now kept in the browser, and a success that a newer Docker has overtaken is not shown. A failure, and a restart still to do, stay until they are dismissed. ([ReCasaOS/CasaOS#231](https://github.com/ReCasaOS/CasaOS/issues/231), [ReCasaOS/CasaOS-UI#293](https://github.com/ReCasaOS/CasaOS-UI/pull/293))

### Changed

- **The Security window of an app says what to do.** A head card puts it in words ("Update this app", "An update is offered", "Nothing urgent"...), with the counts, the scan dates, "Scan now", and an "Update" that runs the app card's own check then update. Under it, each image lists its vulnerabilities in two folding groups, "To fix first" (critical, or already exploited) and "The others", one line per vulnerability with its packages, the versions, a link and whether it is exploited. An image is named as its containers name it when the scan module says so. ([ReCasaOS/CasaOS-UI#292](https://github.com/ReCasaOS/CasaOS-UI/pull/292))

### Proof

The release run 46874561653 passed on its first attempt: the sign job was approved, the installer was published, the 12 install-check legs were green and the promote job made the release Latest. The legs install the bundle and use it; none opens System packages after a Docker update, nor the Security window of an app. The Docker result rests on the tests of its window (dismissed at the next opening, another run shown again, an overtaken success left out, a failure and a pending restart kept): it was not looked at in a browser. The Security window rests on the tests of ReCasaOS/CasaOS-UI#292 and on a view in the mock stack. CasaOS-UI `v0.4.263` is tagged on the merge of ReCasaOS/CasaOS-UI#293, not on the head of its main branch, which had received ReCasaOS/CasaOS-UI#291 by then: that one is not in this release.

## [0.5.250] - 2026-12-02

Components: CasaOS `v0.4.140` (was `v0.4.139`), CasaOS-AppManagement `v0.4.146` (was `v0.4.145`), CasaOS-UI `v0.4.262` (was `v0.4.261`). The others as in v0.5.249.

### Added

- **A copy of an app's data before its update, and a way back to it.** A new version can change its database the first time it starts, and the version before may no longer read it: putting the old image back, as a failed update already did, was not enough. Before an update replaces an app, the app is stopped and its own data is copied to `/DATA/.recasaos/before-update/<app>/`: its folders under `/DATA/AppData/<app>` and its named volumes, with the compose file and `.env` it had. Folders it shares (`/DATA/Media`, `/DATA/Downloads`…) are neither copied nor put back, and are named. On btrfs or xfs the copy shares its blocks and takes little room; elsewhere it is a full copy. One copy per app, replaced at the next update, removed with the app.
  - **A failed update now puts the data back too**, with the old image, compose file and `.env`. An app that starts but is never confirmed healthy keeps its new version, as before.
  - **Go back to the version before**, in the app's menu (owner only), while the copy is there: what the app wrote since the update is lost, and the confirmation says so. The night then leaves the app alone while the same update is offered. The menu also shows the copy's size, with a button to delete it, and a per-app switch **Update without a copy**.
  - **Room**: a copy is made only if the disk keeps 10 % free after it. When it would not, the night leaves the app as it is (one alert, the first night), the Update button says no copy will be made and asks, and Update all names those apps once before it starts.
  - **An update or a go-back cut by a power cut or a restart** is finished at the next start of the service: the app is started again, on its version before when the copy was not complete, and a go-back is done again from the copy. The app's journal says so.
  - Not for git apps, nor for a change of settings.
  - Not tried yet on a real box: the shared copy on btrfs/xfs, `/DATA` on mergerfs, a real power cut. ([ReCasaOS/CasaOS-AppManagement#111](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/111), [ReCasaOS/CasaOS-UI#290](https://github.com/ReCasaOS/CasaOS-UI/pull/290), [ReCasaOS/CasaOS#229](https://github.com/ReCasaOS/CasaOS/pull/229), [ReCasaOS/CasaOS-Install#460](https://github.com/ReCasaOS/CasaOS-Install/pull/460))

### Proof

The release run 46855426914 passed at once: the sign job was approved, the installer was published, the 12 install-check legs were green, and the promote job made the release Latest. On the three legs that install the published bundle and run apps (amd64 with Docker preinstalled, amd64 and arm64 with a current Docker), the new step updated an app, found its copy and its manifest, then went back to the version before from the copy: "the update kept a copy before it, and smoke went back to it". The leg that checks the Docker engine alone skips it, as it skips the other app steps, and the QEMU legs do not run it. The copy that shares its blocks on btrfs or xfs, `/DATA` on mergerfs, the room rule on a full disk and an update cut by a real power cut rest on their tests: none has been tried on a real box.

## [0.5.249] - 2026-12-01

Components: CasaOS-LocalStorage `v0.4.75` (was `v0.4.74`), CasaOS-UI `v0.4.261` (was `v0.4.260`). The others as in v0.5.248.

### Added

- **The space an LVM volume group has left shows on the storage, with a button to use it.** Ubuntu Server installs on LVM and gives the system a part of the disk only (half of a 40 GB disk, when we tried): the rest is free in the volume group, and Storage Manager showed a small system on a large disk without saying where the rest was. The storage's card now says how much its volume group has left, and **Use this space** gives it to the volume and grows the filesystem, the storage staying in use. It asks first: this cannot be undone, and the space is no longer there for other volumes or for LVM snapshots. For ext2, ext3 and ext4, and plain volumes only: for anything else (XFS, a thin or mirrored volume, a snapshot, a volume group that is not complete) the space is still shown, with the reason and no button. An extension that stopped halfway is finished by pressing the button again. Nothing changes on a box without LVM. Tried on an Ubuntu Server 24.04 installed from its ISO with the installer's own layout: the system went from 19 to 38 GiB from the dashboard and kept it after a restart. Not tried on thin, snapshot or mirrored volumes, nor on ARM. ([ReCasaOS/CasaOS-LocalStorage#46](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/46), [ReCasaOS/CasaOS-UI#289](https://github.com/ReCasaOS/CasaOS-UI/pull/289))

### Proof

The release run 46744842922 passed on its second attempt: the sign job was approved, the installer was published, and 11 of the 12 install-check legs were green at once. Debian 11 stopped at the end of its installation, GitHub answering HTTP 500 six times to the download of the uninstall script. Run again, it passed, and the promote job made the release Latest. No leg has a disk on LVM: they show that a box without a volume group installs and runs as before, not the new button. The button rests on its tests, on the service run against a real volume group in a container, and on one virtual machine: Ubuntu Server 24.04.5 installed from its ISO with the installer's own layout, ReCasaOS installed from the release before this one with the storage service and the dashboard of this one put in by hand, the system extended from 19 to 38 GiB from the dashboard in a browser, the size kept after a restart, a 200 MB witness file unchanged and the filesystem clean ([ReCasaOS/CasaOS#228](https://github.com/ReCasaOS/CasaOS/pull/228)). It has not been tried on the published v0.5.249 itself, on real hardware, on ARM, nor on thin, snapshot or mirrored volumes.

## [0.5.248] - 2026-12-01

Components: CasaOS-LocalStorage `v0.4.74` (was `v0.4.73`). The others as in v0.5.247.

### Fixed

- **The disks are mounted at start even when the gateway comes up late.** The step that mounts the storages and the merges before Docker starts waited ten seconds for the gateway, which it does not use, then stopped: on a boot where the gateway was later than that, no disk was mounted and the apps were started without them. It no longer needs the gateway. ([ReCasaOS/CasaOS#226](https://github.com/ReCasaOS/CasaOS/issues/226), [ReCasaOS/CasaOS-LocalStorage#44](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/44))

### Changed

- **Docker does not start when the storage could not be mounted.** That step now ends in failure when a storage that is in the box is mounted nowhere, or when a merge is not back although all its disks are, and Docker refuses to start while it has failed: an app started without its disk writes beside it. Docker's journal says so (`journalctl -b -u docker`), and the journal of `casaos-local-storage-first` says which storage. Once it is repaired, restart the box, or run `systemctl restart casaos-local-storage-first && systemctl reset-failed docker.service docker.socket && systemctl start docker`. A storage whose disk is no longer in the box does not hold Docker, as before. The dashboard does not say yet why the apps are stopped. ([ReCasaOS/CasaOS-LocalStorage#45](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/45))

### Proof

The release run 46728179659 passed on its second attempt: the sign job was approved, the installer was published, and 10 of the 12 install-check legs were green at once. DietPi stopped before installing anything, GitHub answering HTTP 500 to the download of the installer, and Linux Mint 22.3 stopped when the download of a component's package from GitHub failed. Run again, both passed, and the promote job made the release Latest. The legs install the bundle and use it, with the drop-in of Docker in place; none restarts the box, starts the gateway late or makes a mount fail. The mount without the gateway rests on its test and on the binary run in a container with no gateway. Docker held on a failed restore rests on its tests and on a systemd in a container with a stand-in for Docker, then with the real binary and units: it has not been tried on a real box, nor with a real disk that fails to mount.

## [0.5.247] - 2026-12-01

Components: CasaOS-AppManagement `v0.4.145` (was `v0.4.144`), CasaOS-UI `v0.4.260` (was `v0.4.259`). The others as in v0.5.246.

### Changed

- **The dashboard costs Docker less while it is shown.** Each reading of the apps asked Docker, for every app, for a list of its containers and then an inspection of each one. It now lists every app's containers in a single request, and reads their health and exit code from that list. The owner's dashboard now reads the apps every 10 seconds instead of 5, like the other accounts'. It still reads them at once when the page is shown again, and when an app is installed, changed or updated. An app that stops or turns unhealthy outside ReCasaOS can take up to 10 seconds to show it. ([ReCasaOS/CasaOS#223](https://github.com/ReCasaOS/CasaOS/issues/223), [ReCasaOS/CasaOS-AppManagement#110](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/110), [ReCasaOS/CasaOS-UI#288](https://github.com/ReCasaOS/CasaOS-UI/pull/288))

### Added

- **A note on the Google Drive backup destination**: like Files' "Connect Google Drive", it recommends a Google app of your own, with a link to the guide that shows how to make one. The app rclone shares with all its users is slowed down by Google, and is being retired. ([ReCasaOS/CasaOS#176](https://github.com/ReCasaOS/CasaOS/issues/176), [ReCasaOS/CasaOS-UI#285](https://github.com/ReCasaOS/CasaOS-UI/pull/285))

### Proof

The release run 46694946041 passed on its first attempt: the sign job was approved, the installer was published, the 12 install-check legs were green and the promote job made the release Latest. The legs install the bundle and use it; none measures what the dashboard costs Docker or opens the Google Drive destination. The single list rests on its unit test and on the route tests of ReCasaOS/CasaOS-AppManagement#110, run on Linux; the 10 s pace on the tests of ReCasaOS/CasaOS-UI#288. What it saves on a real box has not been measured yet.

## [0.5.246] - 2026-12-01

Components: CasaOS `v0.4.139` (was `v0.4.137`), CasaOS-UI `v0.4.259` (was `v0.4.257`). The others as in v0.5.244.

The widgets of the new dashboard, and the Power saving of the pre-release v0.5.245, which is described under that version below and comes to every box with this one. Nothing in Power saving is on until the owner turns it on; it has been tried in tests only, not yet on real hardware.

### Added

- **Order and hide the cards from the new dashboard**: a "Widget settings" card under the module cards and the API widgets lists them, with a handle to move each one (or the arrow keys) and a switch to hide it. The order is the one the classic dashboard saves, and its own widgets keep their places in it. ([ReCasaOS/CasaOS#225](https://github.com/ReCasaOS/CasaOS/issues/225), [ReCasaOS/CasaOS-UI#286](https://github.com/ReCasaOS/CasaOS-UI/pull/286))
- **An API widget as a chip in the top bar** of the new dashboard: in that list, the button "Show in the top bar" takes an API widget out of the column and draws it next to the weather, with its name and its first value. Past three chips, the others are behind a "+N". The module cards stay cards. ([ReCasaOS/CasaOS-UI#287](https://github.com/ReCasaOS/CasaOS-UI/pull/287))

### Fixed

- A switch of the widgets settings no longer hands the dashboard the browser's own event as if it were the list of the widgets.

### Proof

The release run 46663484372 passed on its third attempt: the sign job was approved, the installer was published, and 9 of the 12 install-check legs were green at once. The three on an Ubuntu base (Ubuntu 24.04, Ubuntu 26.04, Linux Mint 22.3) failed twice because archive.ubuntu.com and security.ubuntu.com did not answer: apt could not fetch `net-tools`, then could not refresh its lists. Run again once the mirrors answered, the three passed, and the promote job made the release Latest. The legs install the bundle and use it; none opens the widgets settings or the Power saving window. The widgets rest on the tests of their two pull requests and on a view in a browser with simulated data; a user then reported the chips working on a real box (ReCasaOS/CasaOS#225). Power saving rests on its tests alone: it has not been tried on real hardware.

## [0.5.245] - 2026-12-01 (pre-release)

Components: CasaOS `v0.4.139` (was `v0.4.137`), CasaOS-UI `v0.4.258` (was `v0.4.257`). The others as in v0.5.244.

v0.5.244 with the Power saving of the pre-release v0.5.242, which a box can no longer be offered now that v0.5.244 is the latest release, and its second part. Held back as a pre-release until the power savings have been tried on real hardware.

### Added

- **Power saving**, in Settings, for the owner: parts of the machine the kernel leaves always on can be allowed to sleep when idle, one switch each, nothing on by default. The USB controller, SATA ports nothing is plugged into, a few chipset parts (audio, SMBus, shared SRAM, LPC, SPI), the NMI watchdog, the writeback interval, and the processor's energy/performance preference where the machine has one. Each is written again at every start and put back as it was when turned off. Network cards, disk controllers and USB devices themselves are never touched. If the box stops within two minutes of a setting being tried, the next start turns nothing on again and says so. ([ReCasaOS/CasaOS#221](https://github.com/ReCasaOS/CasaOS/issues/221), [ReCasaOS/CasaOS#222](https://github.com/ReCasaOS/CasaOS/pull/222), [ReCasaOS/CasaOS-UI#281](https://github.com/ReCasaOS/CasaOS-UI/pull/281))
- **The processor's governor and turbo**, in the same window, each only where the machine has it, kept and put back like the rest. ([ReCasaOS/CasaOS#224](https://github.com/ReCasaOS/CasaOS/pull/224), [ReCasaOS/CasaOS-UI#284](https://github.com/ReCasaOS/CasaOS-UI/pull/284))
- **What the machine does**, in the same window: how many of the parts allowed to sleep are asleep now, the processor package's power over the last day, and how long the processor and its cores spent in each idle state over the last minute. The package's own states are read from the kernel's `msr` device and are absent without it.

## [0.5.244] - 2026-12-01

Components: CasaOS-AppManagement `v0.4.144` (was `v0.4.143`), CasaOS-UI `v0.4.257` (was `v0.4.255`). The others as in v0.5.243.

### Added

- **An app's update checks can be turned off**, from its menu, by the owner: "Do not check for updates". No registry is asked about the app, its update and newer-version badges go at once, and Update all, the nightly updates and its own Check then update button leave it alone and say why. "Check for updates again" puts it back, and an uninstall does too. Not offered on an app built from a repository. ([ReCasaOS/CasaOS#171](https://github.com/ReCasaOS/CasaOS/issues/171), [ReCasaOS/CasaOS-AppManagement#109](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/109), [ReCasaOS/CasaOS-UI#283](https://github.com/ReCasaOS/CasaOS-UI/pull/283))


### Proof

The release run 46546006072 passed on its third attempt, each time with only the failed job run again: first the publish job, whose download of the syft installer from GitHub failed (HTTP 618) before anything was published; then one install-check leg (amd64, Docker preinstalled), where the download of restic failed on the runner and its check found no `restic` command. The sign job was approved, all 12 install-check legs were green, and the promote job made the release Latest. The update checks switch itself: AppManagement service and route tests and CasaOS-UI card specs, and an independent review whose points were fixed before the merge. Not tried on a box.

## [0.5.243] - 2026-12-01

Components: CasaOS-AppManagement `v0.4.143` (was `v0.4.142`), CasaOS-UI `v0.4.255` (was `v0.4.252`). The others as in v0.5.241.

CasaOS-UI `v0.4.255` is `v0.4.252` with this fix alone. `v0.4.253` and `v0.4.254` carry the Power saving window, which is under test in the pre-release v0.5.242 and is not in this release.

### Fixed

- **The dashboard no longer keeps Docker busy.** With the dashboard open, `dockerd` and `containerd` used about 40% of a processor core on Docker 29 with the containerd image store. The app grid asked Docker for the containers of every app twice at each reading: it asks once now. And the dashboard no longer reads the grid while its page is hidden; it reads it at once when shown again. ([ReCasaOS/CasaOS#223](https://github.com/ReCasaOS/CasaOS/issues/223), [ReCasaOS/CasaOS-AppManagement#108](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/108), [ReCasaOS/CasaOS-UI#282](https://github.com/ReCasaOS/CasaOS-UI/pull/282))

### Proof

The release run 46537547122 passed on its second attempt: the sign job was approved, the installer was published, and 11 of the 12 install-check legs were green at once. The twelfth (amd64, Docker current) failed because the download of restic did not go through during the install, which the installer skips with a notice; run again alone, it passed, and the promote job made the release Latest. The legs install the bundle and use it; none measures what Docker costs with the dashboard open. The fix rests on the tests of its two pull requests: the containers of an app are read once per reading of the grid, and the lists are not read while the page is hidden. Not measured on a real box: the 40% reported on ReCasaOS/CasaOS#223 has not been taken again after the update.

## [0.5.241] - 2026-11-30

Components: CasaOS-AppManagement `v0.4.142` (was `v0.4.141`), CasaOS-UI `v0.4.252` (was `v0.4.251`). Unchanged: CasaOS `v0.4.137`, CasaOS-Gateway `v0.4.43`, CasaOS-UserService `v0.4.42`, CasaOS-LocalStorage `v0.4.73`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.8`, module `vuln-scan` `v0.2.3`, rclone `v1.76.0`, restic `v0.19.1`.

### Fixed

- **A restic backup no longer goes back to "Taking stock" in its last seconds.** restic stops giving the time left once it reaches 0, and the totals and the percent were lost with it; they now stay until the backup ends ([ReCasaOS/CasaOS-AppManagement#107](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/107)).
- **A second "Run now" no longer hides the first** in the Running tab while that one still runs ([ReCasaOS/CasaOS-AppManagement#107](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/107)).
- A backup that waits for its app to be free no longer says "folder 0 of 0"; closing the backup window, or leaving the dashboard, no longer leaves a timer asking the box what runs ([ReCasaOS/CasaOS-UI#280](https://github.com/ReCasaOS/CasaOS-UI/pull/280)).

### Proof

The release run 46531591139 passed on its first attempt: the sign job was approved, all 12 install-check legs were green, and the promote job made the release Latest. v0.5.240 was not published on its own: this release is the first to bring its Backups card to boxes, as CasaOS-UI `v0.4.252` holds `v0.4.251`. The legs install, back up and rebuild along the path that succeeds; none follows a restic backup to its last second, starts two "Run now" chains at once or closes a window while it waits. Each fix rests on a test of its pull request that failed before the fix and passes after it. Not seen with a real restic run nor on a real box.

## [0.5.240] - 2026-11-30

Components: CasaOS-UI `v0.4.251` (was `v0.4.250`). Unchanged: CasaOS `v0.4.137`, CasaOS-AppManagement `v0.4.141`, CasaOS-Gateway `v0.4.43`, CasaOS-UserService `v0.4.42`, CasaOS-LocalStorage `v0.4.73`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.8`, module `vuln-scan` `v0.2.3`, rclone `v1.76.0`, restic `v0.19.1`.

### Changed

- **The Backups card of the new dashboard tells its backups as a thread**, in the order of time: the last backup that went well, the attempt that failed or was stopped since, what runs, the next slot, each with its dot. Its two actions hold on one line: "Back up", then "Manage", whose whole name ("Manage backups and restore") is read out and shown on hover. ([ReCasaOS/CasaOS-UI#279](https://github.com/ReCasaOS/CasaOS-UI/pull/279))

### Fixed

- **A failed backup is told with its own date** on that card. One line said "Last:" with the date and the figures of the last good backup, over the error of another day. The figures of the last good backup no longer count the runs that failed beside it.
- **A first backup that runs no longer shows "Last: Invalid Date"**, and the card no longer says "Running" over "No backup yet": what runs is named, by its app until the box gives its figures.

### Proof

The release run 46531343349 passed on its second attempt: the first stopped in the publish job, on the download of the checksums of the tool that writes the SBOM (GitHub answered HTTP 618, as it had to the dry run for rclone's checksums half an hour before), with nothing published yet; that job alone was run again. The sign job was approved, all 12 install-check legs were green, and the promote job made the release Latest. Those legs install and update along the path that succeeds; none opens the dashboard. The card rests on the tests of the pull request and on a mock dashboard in a browser, in French, Brazilian Portuguese and English, at the desktop column and on a 375 px phone, in each of its states and for an account that cannot write. It has not been seen on a real box.

## [0.5.239] - 2026-11-30

Components: CasaOS-AppManagement `v0.4.141` (was `v0.4.140`), CasaOS-UI `v0.4.250` (was `v0.4.249`). Unchanged: CasaOS `v0.4.137`, CasaOS-Gateway `v0.4.43`, CasaOS-UserService `v0.4.42`, CasaOS-LocalStorage `v0.4.73`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.8`, module `vuln-scan` `v0.2.3`, rclone `v1.76.0`, restic `v0.19.1`.

### Added

- **SMB as a backup destination**: a NAS or a Windows computer on the network, with its host, user, password and domain, and its share (and a folder under it) as the place the backups go. A destination without a share is refused, since the top of a server only lists its shares. Its account is told by host, user and port, so a folder sync cannot take the backups of another destination on the same NAS, and a Check on a folder not made yet says the first backup makes it. As a destination, it is also the other side of a folder sync. ([ReCasaOS/CasaOS#153](https://github.com/ReCasaOS/CasaOS/issues/153), [ReCasaOS/CasaOS-AppManagement#106](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/106), [ReCasaOS/CasaOS-UI#278](https://github.com/ReCasaOS/CasaOS-UI/pull/278))


### Proof

The release run 46524922562 passed on its second attempt: one install-check leg (amd64, Docker current) stopped because the download of restic failed on the runner, so restic was not installed and its check found no `restic` command; that leg alone was run again and passed. The sign job was approved, all 12 install-check legs were green, and the promote job made the release Latest. SMB itself: AppManagement client tests, and rclone v1.76.0 against a real Samba server through the remotes the box makes (a raw `smb` remote and an alias at the share's folder): a file written and listed back, Check giving the share's space, a folder not made yet told, a write without a share refused, a wrong password refused at Check. Not tried: a restic repository on SMB, a folder sync to SMB end to end, a Windows or Synology server.

## [0.5.238] - 2026-11-30

Components: CasaOS-AppManagement `v0.4.140` (was `v0.4.139`), CasaOS-UI `v0.4.249` (was `v0.4.248`), rclone `v1.76.0` (was `v1.75.1`). Unchanged: CasaOS `v0.4.137`, CasaOS-Gateway `v0.4.43`, CasaOS-UserService `v0.4.42`, CasaOS-LocalStorage `v0.4.73`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.8`, module `vuln-scan` `v0.2.3`, restic `v0.19.1`.

### Added

- **A backup destination can be changed in place**: "Change…" in its menu opens it with its name and type locked. A blank option keeps what it holds, and the folder, the encryption and its password are not touched. A Google Drive destination can so be given an app of one's own and signed in to again, its schedules and history kept. ([ReCasaOS/CasaOS#176](https://github.com/ReCasaOS/CasaOS/issues/176), [ReCasaOS/CasaOS-AppManagement#105](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/105), [ReCasaOS/CasaOS-UI#277](https://github.com/ReCasaOS/CasaOS-UI/pull/277))

### Changed

- **rclone 1.76.0**. It closes a hole in rclone's remote control when it runs without authentication, as the box's daemon does on its socket (GHSA-f8p4-8g4j-q3m2), and is the version OneDrive for Business and SharePoint need before April 1, 2027.

### Proof

The release run 46519223066 passed on its second attempt: the first stopped at the publish job, whose build-provenance attestation could not get GitHub's identity token (a GitHub error, before anything was published); that job alone was run again. The sign job was approved, all 12 install-check legs were green, and each of them checks that the rclone installed answers `rclone v1.76.0`; the promote job made the release Latest. rclone 1.76.0 was also run in WSL through the checks done on 1.75.1: remotes made for Drive, Dropbox and OneDrive, a destination changed in place with its encryption kept, a mount with the 72-hour folder cache, the sign-in with an app of one's own, and AppManagement's sync and verification integration tests. Changing a destination: client tests, and `config/update` on a real rclone (1.75.1 and 1.76.0) changing the token and the app under an encrypted destination while its crypt remote stayed as it was; two faults found by another session's test (an update waiting for a sign-in, rclone's cache of opened remotes) are fixed and covered. Not tried on a real box or with a real Google app.

## [0.5.237] - 2026-11-30

Components: CasaOS `v0.4.137` (was `v0.4.136`), CasaOS-AppManagement `v0.4.139` (was `v0.4.138`), CasaOS-LocalStorage `v0.4.73` (was `v0.4.72`), CasaOS-UI `v0.4.248` (was `v0.4.247`). Unchanged: CasaOS-Gateway `v0.4.43`, CasaOS-UserService `v0.4.42`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.8`, module `vuln-scan` `v0.2.3`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **Hard disk sleep**, off by default. A hard disk whose partitions were not read or written for its time (15 to 180 minutes, for all disks or per disk, or never) is put to sleep with `hdparm -y`. SSDs, NVMe and removable devices are left out, disks are known by their `/dev/disk/by-id` name, and nothing sleeps while SnapRAID works. A card under the drives of the Storage manager shows each disk's state, read again every 30 seconds while it is open. Tested by icemanemp on two WD Red Plus disks (data and SnapRAID parity) in the pre-release v0.5.230. ([ReCasaOS/CasaOS#213](https://github.com/ReCasaOS/CasaOS/issues/213), [ReCasaOS/CasaOS-LocalStorage#42](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/42), [ReCasaOS/CasaOS-UI#265](https://github.com/ReCasaOS/CasaOS-UI/pull/265), [#276](https://github.com/ReCasaOS/CasaOS-UI/pull/276))
- **A Google app of one's own for Google Drive**, in Files and for backup destinations: a client ID and secret, used by the sign-in and saved with the drive. rclone's shared Google app is slowed down by Google and is being retired. ([ReCasaOS/CasaOS#176](https://github.com/ReCasaOS/CasaOS/issues/176), [ReCasaOS/CasaOS-AppManagement#104](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/104), [ReCasaOS/CasaOS#220](https://github.com/ReCasaOS/CasaOS/pull/220), [ReCasaOS/CasaOS-UI#275](https://github.com/ReCasaOS/CasaOS-UI/pull/275))

### Fixed

- **The warning of a container's Files tab reads in the dark theme**, and **the rows of the Account panel no longer look selected** under the pointer. ([ReCasaOS/CasaOS#217](https://github.com/ReCasaOS/CasaOS/issues/217), [ReCasaOS/CasaOS#218](https://github.com/ReCasaOS/CasaOS/issues/218), [ReCasaOS/CasaOS-UI#274](https://github.com/ReCasaOS/CasaOS-UI/pull/274))

### Changed

- **Portuguese (Brazil)**: the strings added since the last translation, and six corrected, by kendikaku. ([ReCasaOS/CasaOS-UI#272](https://github.com/ReCasaOS/CasaOS-UI/pull/272))

### Proof

The release run 46502244632 passed: the sign job was approved by the owner (the release holds third-party work), all 12 install-check legs were green on the first try, and the promote job made the release Latest. Hard disk sleep was tested by icemanemp on a real box in the pre-release v0.5.230 (LocalStorage v0.4.73, the same build): two WD Red Plus disks went to standby after 15 minutes and stayed asleep for hours with the dashboard and the Drive tab open, and a disk woken by hand went back to sleep alone; the SnapRAID pause, settings after a reboot and per-disk times were not tried. The 30-second reading of the card is covered by a spec. A Google app of one's own: the sign-in hands it to a real rclone 1.75.1, whose Google address then names it; covered by unit tests in AppManagement, the core and the dashboard; not tried with a real Google app. The dark-theme warning, the account rows and the Portuguese strings: unit tests and the CSS rules read in a mock dashboard.

## [0.5.236] - 2026-11-30

Components: CasaOS `v0.4.136` (was `v0.4.135`). Unchanged: CasaOS-UI `v0.4.247`, CasaOS-AppManagement `v0.4.138`, CasaOS-LocalStorage `v0.4.72`, CasaOS-Gateway `v0.4.43`, CasaOS-UserService `v0.4.42`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.8`, module `vuln-scan` `v0.2.3`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **A cloud drive connected from Files no longer asks the provider for a folder's listing every five minutes.** The listing is kept 72 hours; Google Drive, Dropbox and OneDrive tell of a change made elsewhere, which still shows within about a minute. A drive mounted before this takes it at its next mount: the next start of the box, or connecting it again ([ReCasaOS/CasaOS#219](https://github.com/ReCasaOS/CasaOS/pull/219), for [ReCasaOS/CasaOS#176](https://github.com/ReCasaOS/CasaOS/issues/176)).

### Security

- The cookie Files sets for a transfer between devices is read by the server alone: it is no longer handed to the scripts of the page, and it is marked for https when the box is reached over https ([ReCasaOS/CasaOS#215](https://github.com/ReCasaOS/CasaOS/pull/215)).

### Proof

The release run 46494841126 passed on its first attempt: the sign job was approved, all 12 install-check legs were green, and the promote job made the release Latest. Those legs install and update along the path that succeeds; none connects a cloud drive or opens a transfer between devices. The listing kept 72 hours rests on the test of its pull request and on a real `rclone rcd` 1.75.1 mounting a local remote; it has not been measured on a real Google Drive. The cookie rests on a reading of the code, which the code scanning of the repository then confirmed. Neither has been seen on a real box.

## [0.5.235] - 2026-11-30

Components: CasaOS-AppManagement `v0.4.138` (was `v0.4.137`). Unchanged: CasaOS-UI `v0.4.247`, CasaOS `v0.4.135`, CasaOS-LocalStorage `v0.4.72`, CasaOS-Gateway `v0.4.43`, CasaOS-UserService `v0.4.42`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.8`, module `vuln-scan` `v0.2.3`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **A backup that fails half way no longer stays listed as a backup.** What it had copied to the destination, under its own date and without the file that describes a finished backup, was offered by the restore window, by the rebuild of a box and counted by the retention. Now a backup of an app or of the box that fails after it has started to copy deletes what it wrote, in a restic repository or as a dated copy. Only a folder the backup made itself is deleted, and two backups of one app to one destination in the same second no longer share a folder: the second is refused ([ReCasaOS/CasaOS-AppManagement#103](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/103)).
- A container port past 65535 in an app's settings is refused instead of being cut to a wrong number ([ReCasaOS/CasaOS-AppManagement#102](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/102)).

### Proof

The release run 46482814093 passed on its first attempt: the sign job was approved, all 12 install-check legs were green, and the promote job made the release Latest. Those legs install, back up and rebuild along the path that succeeds; none makes a backup fail half way or enters a port past 65535. Both fixes rest on the tests of their pull requests: seven tests of a failed run, also run with `-race`, each failing when the guard it covers is removed, and the tests of the port range. The removal of a failed run has not been tried against a real rclone or restic destination, nor on a real box.

## [0.5.234] - 2026-11-30

Components: CasaOS-UI `v0.4.247` (was `v0.4.246`). Unchanged: CasaOS `v0.4.135`, CasaOS-AppManagement `v0.4.137`, CasaOS-LocalStorage `v0.4.72`, CasaOS-Gateway `v0.4.43`, CasaOS-UserService `v0.4.42`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.8`, module `vuln-scan` `v0.2.3`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **The settings window of an app no longer scrolls as a whole.** With the row of tabs of an installed app, the form was taller than the window's frame, so the window scrolled around a form that scrolls too. One area scrolls now, and the Save button stays at the foot. ([ReCasaOS/CasaOS-UI#271](https://github.com/ReCasaOS/CasaOS-UI/pull/271))
- **The Network field of an app's settings shows the network of the service** when the box does not list it under that name (the `default` network of a compose file): it stayed empty. Picking another network keeps the first one in the list, and going back to it leaves the file as it was.

### Changed

- **The cards of an app's settings and of its Repository tab take the width of the window**, instead of a narrow column in the middle of it.

### Proof

The release run 46473203205 passed on its first attempt: the sign job was approved, all 12 install-check legs were green, and the promote job made the release Latest. Those legs install and update along the path that succeeds; none opens the settings of an app. The three changes rest on the tests of the pull request and on a mock dashboard in a browser, at 1900×1060, 1280×720 and 375 px wide: one area scrolls, and picking another network then taking the first one back leaves the compose file as it was. The empty Network field and the window that scrolled were seen on a real box; the corrected version has not been seen on one yet.

## [0.5.233] - 2026-11-30

Components: CasaOS-AppManagement `v0.4.137` (was `v0.4.136`). Unchanged: CasaOS `v0.4.135`, CasaOS-UI `v0.4.246`, CasaOS-LocalStorage `v0.4.72`, CasaOS-Gateway `v0.4.43`, CasaOS-UserService `v0.4.42`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.8`, module `vuln-scan` `v0.2.3`, rclone `v1.75.1`, restic `v0.19.1`.

### Security

- **Two libraries CasaOS-AppManagement is built with are raised to their fixed versions:** containerd `2.3.7` ([GHSA-vwhp-8p66-mq4f](https://github.com/advisories/GHSA-vwhp-8p66-mq4f)) and OpenTelemetry `1.47.0` ([GHSA-q7gw-24fr-5p69](https://github.com/advisories/GHSA-q7gw-24fr-5p69)). Both come with Docker Compose, which AppManagement embeds; no code of AppManagement changes. ([ReCasaOS/CasaOS-AppManagement#101](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/101))

### Proof

The release run 46468809220 passed: the sign job was approved, all 12 install-check legs were green on the first try, and the promote job made the release Latest. The published `components.lock` pins CasaOS-AppManagement `v0.4.137`. The legs install apps, update them, back them up and restore them with this AppManagement; none of them aims at the two fixed defects themselves. GitHub closed the three alerts of the repository once the new versions were on its main branch. It has not been tried on a real box.

## [0.5.232] - 2026-11-30

Components: CasaOS `v0.4.135` (was `v0.4.134`), CasaOS-UI `v0.4.246` (was `v0.4.245`). Unchanged: CasaOS-AppManagement `v0.4.136`, CasaOS-LocalStorage `v0.4.72`, CasaOS-Gateway `v0.4.43`, CasaOS-UserService `v0.4.42`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.8`, module `vuln-scan` `v0.2.3`, rclone `v1.75.1`, restic `v0.19.1`.

CasaOS-UI `v0.4.246` is the main branch again, with the fix of `v0.4.245` in it. It also carries the hard disk sleep screen of `v0.4.244`, which stays out of sight in this release: the screen shows only with a CasaOS-LocalStorage that has hard disk sleep, still under test in the pre-release v0.5.230.

### Fixed

- **Connecting Google Drive, Dropbox or OneDrive from Files works.** It used the sign-in apps of the original CasaOS, which are not in the open source, so Google answered "OAuth client was not found". It now signs in as the backup destinations do (rclone authorize), and the box adds and mounts the drive. ([ReCasaOS/CasaOS#176](https://github.com/ReCasaOS/CasaOS/issues/176), [ReCasaOS/CasaOS#214](https://github.com/ReCasaOS/CasaOS/pull/214), [ReCasaOS/CasaOS-UI#269](https://github.com/ReCasaOS/CasaOS-UI/pull/269))

### Changed

- **The settings of an app and its Repository tab are one column of cards that fold**, instead of two columns. Each card says in one line what it holds, with counts and never the content of a field; the essential cards start open, the others folded. A card that holds a refused field turns red and says how many; Save opens it and goes to it, on the tab of another service too. In the Repository tab, the log of a build opens when a build starts or fails, and the Access card turns red after a refused test. ([ReCasaOS/CasaOS-UI#270](https://github.com/ReCasaOS/CasaOS-UI/pull/270))
- **More windows and pages as cards:** the virtual machines (the page, the detail of a machine, the creation, the small dialogs), Files (the small dialogs, network storage, sharing a folder), Statistics, Logs, the sign-in and welcome pages, and two Fleet windows. ([ReCasaOS/CasaOS-UI#264](https://github.com/ReCasaOS/CasaOS-UI/pull/264), [#266](https://github.com/ReCasaOS/CasaOS-UI/pull/266), [#268](https://github.com/ReCasaOS/CasaOS-UI/pull/268))

### Proof

The release run 46457173040 passed: the sign job was approved, all 12 install-check legs were green on the first try, and the promote job made the release Latest. The Files sign-in: `POST /v1/cloud` is covered by unit tests with a fake storage and a fake provider, and the form it sends to rclone was checked against a real `rclone rcd` 1.75.1 (OneDrive, Drive and Dropbox created at once, OneDrive without the endless loop of its interactive setup, the same name again replacing the token); the dialog is covered by unit tests. It has not been tried with real Google, Dropbox or Microsoft accounts, nor on a box. The cards: seen in a mock dashboard in a browser and covered by unit tests; never opened on a real box, and no install-check leg opens these windows.

## [0.5.231] - 2026-11-30

Components: CasaOS-AppManagement `v0.4.136` (was `v0.4.135`), CasaOS-UI `v0.4.245` (was `v0.4.243`). Unchanged: CasaOS `v0.4.134`, CasaOS-LocalStorage `v0.4.72`, CasaOS-Gateway `v0.4.43`, CasaOS-UserService `v0.4.42`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.8`, module `vuln-scan` `v0.2.3`, rclone `v1.75.1`, restic `v0.19.1`.

CasaOS-UI `v0.4.245` is `v0.4.243` plus the one fix below, on a branch of its own: `v0.4.244`, which carries the hard disk sleep screen still under test in the pre-release v0.5.230, is not in this release.

### Fixed

- **An app no longer keeps an "update" badge that its Update button answers "is up to date" to.** Saving the settings of an app pulls its images as an update does, but left the update marked as still offered; the answer is now settled after a save, and an update the app store offers stays offered. The card reads the badges again once the Update button was answered, and shows no "update" chip when no update is offered. ([ReCasaOS/CasaOS-AppManagement#100](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/100), [ReCasaOS/CasaOS-UI#267](https://github.com/ReCasaOS/CasaOS-UI/pull/267))

### Changed

- **A failed update whose copy could not be put back keeps the new release's tag.** The new programs keep running, so the box no longer says it runs the old release, and the same update is not offered again for nothing.
- **A copy kept aside by an earlier failed update is removed once an update goes through**, instead of staying in `/var/lib/casaos/update/undo.kept` for ever.

### Added

- **An update cut short by a power cut is undone at the next start.** While an update runs, a mark beside its copy of the installed release says so; at the next start, `casaos-update-undo.service` puts that release back before the CasaOS services start, then the update is offered again. The way back is tried once. An update from the dashboard that is killed while the box keeps running (out of memory) is put back at once, and its services start again. The uninstaller removes the service.

### Proof

The release run 46441752502 passed on its first attempt: the sign job was approved, all 12 install-check legs were green, and the promote job made the release Latest. Those legs install and update along the path that succeeds. The badge fix rests on the tests of the two pull requests and on a mock dashboard in a browser; the update cut short rests on `update-undo-proof` under systemd (run 46378915897). Neither has been seen on a box with apps and data yet, and no real power cut or restart has been tried.

## [0.5.229] - 2026-11-30

Components: CasaOS-LocalStorage `v0.4.72` (was `v0.4.71`), CasaOS-UI `v0.4.243` (was `v0.4.242`). Unchanged: CasaOS `v0.4.134`, CasaOS-AppManagement `v0.4.135`, CasaOS-Gateway `v0.4.43`, CasaOS-UserService `v0.4.42`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.8`, module `vuln-scan` `v0.2.3`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **New partitions start at 1 MiB, aligned for the drive**, instead of sector 34, which was misaligned on drives with 4K physical sectors and on SSDs. Partitions that already exist are not touched. ([ReCasaOS/CasaOS#211](https://github.com/ReCasaOS/CasaOS/issues/211), [ReCasaOS/CasaOS-LocalStorage#40](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/40))
- **SnapRAID: a sync can go past SnapRAID's refusal of a disk that lost all its files.** "Sync anyway" met that refusal again and again; the panel now offers "Sync the emptied disk…", which asks for the disk to be typed again and runs `--force-empty` once. The nightly sync never does. ([ReCasaOS/CasaOS#212](https://github.com/ReCasaOS/CasaOS/issues/212), [ReCasaOS/CasaOS-LocalStorage#41](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/41), [ReCasaOS/CasaOS-UI#263](https://github.com/ReCasaOS/CasaOS-UI/pull/263))
- **Backup sign-in:** the hint names the address the provider really sends back to. ([ReCasaOS/CasaOS-UI#262](https://github.com/ReCasaOS/CasaOS-UI/pull/262))

### Changed

- **More windows as cards:** the settings windows (accounts, updates, system, modules), the apps windows (store, settings, containers, git, small dialogs) and the storage dialogs (RAID, SnapRAID, merge, learn more). ([ReCasaOS/CasaOS-UI#259](https://github.com/ReCasaOS/CasaOS-UI/pull/259), [#260](https://github.com/ReCasaOS/CasaOS-UI/pull/260), [#261](https://github.com/ReCasaOS/CasaOS-UI/pull/261))

### Proof

The release run 46356836831 passed: the sign job was approved, all 12 install-check legs were green on the first try, and the promote job made the release Latest. The alignment was checked with parted 3.6 on Debian 13, on a GPT disk image: the old command starts the partition at sector 34 and fails `align-check optimal`, the new one starts it at 2048 and passes. The SnapRAID change was checked against the real snapraid on tmpfs (a disk synced, emptied, refused, then synced with `force_empty`), and by unit tests on both sides. Neither has been tried on a real drive or a real box yet.

## [0.5.228] - 2026-11-29

Components: unchanged from v0.5.227: CasaOS `v0.4.134`, CasaOS-AppManagement `v0.4.135`, CasaOS-UI `v0.4.242`, CasaOS-Gateway `v0.4.43`, CasaOS-UserService `v0.4.42`, CasaOS-LocalStorage `v0.4.71`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.8`, module `vuln-scan` `v0.2.3`, rclone `v1.75.1`, restic `v0.19.1`. Only the installer changes.

### Fixed

- **The way back of a failed update** (v0.5.227) **no longer drops the journal of a database it could not put back**, and leaves every service of the release running when it puts nothing back. A way back that did not finish no longer makes the next ones fail, and a copy that cannot be kept aside says so. ([ReCasaOS/CasaOS-Install#416](https://github.com/ReCasaOS/CasaOS-Install/pull/416))

### Proof

The release run 46312183620 passed: the sign job was approved, all 12 install-check legs were green on the first try, and the promote job made the release Latest. Those legs install and update along the path that succeeds. The way back itself was proven by `update-undo-proof` on #416, under systemd on amd64 and arm64 (run 46302372759): an update failing at a setup script, one failing at the services' check after its 60-second wait, and one waiting 16 seconds for a slow service. No box with apps and data has been through a failed update yet.

## [0.5.227] - 2026-11-29

Components: CasaOS-AppManagement `v0.4.135`. Unchanged from v0.5.226: CasaOS `v0.4.134`, CasaOS-UI `v0.4.242`, CasaOS-Gateway `v0.4.43`, CasaOS-UserService `v0.4.42`, CasaOS-LocalStorage `v0.4.71`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.8`, module `vuln-scan` `v0.2.3`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **A backup taken before v0.5.214 no longer stops on a folder that held no file.** Such a backup does not say which folders were empty, and a destination kept as dated copies holds nothing of them. Its restore now lists such a folder as not put back and goes on, opening it shows it empty, and its verification counts it as left out. A folder is taken for one of these only when the destination still answers and holds nothing there. The price: a folder such a backup really lost is also reported as not put back, rather than as an error. Backups taken from now on say which folders were empty, and still fail on a part they lost ([ReCasaOS/CasaOS-AppManagement#98](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/98)).

### Changed

- **An update that fails puts the installed release back.** With the services stopped and before anything is replaced, the installer keeps a copy of the programs it writes over, of `/etc/casaos` and of the databases, under `/var/lib/casaos/update/undo`. If the update fails after that, they are put back before the services start again; an update that succeeds drops the copy. A copy that could not be put back stays there, and the next update keeps it aside as `update/undo.kept`. The copy is the size of the components' programs, near 200 MB on arm64. ([ReCasaOS/CasaOS-Install#407](https://github.com/ReCasaOS/CasaOS-Install/pull/407))
- **The services' check at the end of an install waits for a service that is slow to start**: 60 seconds for all of them, then a second look 5 seconds later. A failed check now puts the release back, where it used to leave the new one in place.

This entry was added after v0.5.227 was published: the change went out with it, from `main`, without a line here.

## [0.5.226] - 2026-11-29

Components: CasaOS-AppManagement `v0.4.134`. Unchanged from v0.5.225: CasaOS `v0.4.134`, CasaOS-UI `v0.4.242`, CasaOS-Gateway `v0.4.43`, CasaOS-UserService `v0.4.42`, CasaOS-LocalStorage `v0.4.71`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.8`, module `vuln-scan` `v0.2.3`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **A lock left in a restic repository no longer stops its checks and the deletion of old backups for good.** A restic that was killed (a service stopped mid-run, a check past its time limit) leaves its lock in the repository. Nothing removed it: the weekly check failed with "repository is already locked" and old backups were no longer deleted, until somebody ran `restic unlock` by hand. The box now removes such a lock itself and runs the command once more; a lock held by a restic that is running is left alone. Every restic command is also asked to stop before it is killed, so that it removes its own lock ([ReCasaOS/CasaOS-AppManagement#97](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/97)).

### Proof

The release run 46292778030 passed: the sign job was approved, all 12 install-check legs were green on the first try, and the promote job made the release Latest. The install check does not leave a lock in a repository, so the fix itself rests on the unit tests of CasaOS-AppManagement. Seen on a real box the same day: a repository on Google Drive whose checks had failed since a lock left on 2026-11-09 was checked from the dashboard after the update to v0.5.226, and the check started at 19:08 passed. Not seen: the deletion of old backups resuming, and a lock left by a stop of the service.

## [0.5.225] - 2026-11-29

Components: CasaOS-AppManagement `v0.4.133`. Unchanged from v0.5.224: CasaOS `v0.4.134`, CasaOS-UI `v0.4.242`, CasaOS-Gateway `v0.4.43`, CasaOS-UserService `v0.4.42`, CasaOS-LocalStorage `v0.4.71`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.8`, module `vuln-scan` `v0.2.3`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **A whole restore from a destination kept with restic puts back what a folder with no file held.** A folder that held empty sub-folders or links, and no file, was only made: what the backup kept inside was not put back, and the restore reported success. It is now restored as every other folder is, which also removes what was added to it since the backup. This applies to the restore of an app and of the box. Folders with nothing in them, and destinations kept as dated copies, behave as before ([ReCasaOS/CasaOS-AppManagement#96](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/96)).

## [0.5.224] - 2026-11-29

Components: CasaOS-AppManagement `v0.4.132`, CasaOS-UI `v0.4.242`. Unchanged from v0.5.222: CasaOS `v0.4.134`, CasaOS-Gateway `v0.4.43`, CasaOS-UserService `v0.4.42`, CasaOS-LocalStorage `v0.4.71`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.8`, module `vuln-scan` `v0.2.3`, rclone `v1.75.1`, restic `v0.19.1`.

v0.5.223 carried the same changes as a pre-release, to run the install check on them; it was never made the latest release.

### Added

- **Rebuild this box from its backups, in one go.** On a fresh install, add the destination of the dead box's backups and choose "Rebuild this box": the box's own settings come back first, then each app, one after the other. A check before anything is written lists the apps, the room they need and the folders on disks that are not there. The rebuild goes on with the page closed and can be picked up after a restart; scheduled tasks wait until its report is closed, and cloud syncs stay off until switched on again ([ReCasaOS/CasaOS-AppManagement#95](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/95), [ReCasaOS/CasaOS-UI#258](https://github.com/ReCasaOS/CasaOS-UI/pull/258)).
- The install check now rebuilds a box from its backups ([ReCasaOS/CasaOS-Install#405](https://github.com/ReCasaOS/CasaOS-Install/pull/405)).

### Changed

- A restore of the box's own backup puts rclone's configuration back last, since the copies are read through it.
- An app deployed from Git is cloned again by a restore when its clone is gone.

### Proof

The release run 46284746315 passed: the sign job was approved, all 12 install-check legs were green on the first try, and the promote job made the release Latest. The rebuild step ran on three of the legs and reached its report with the app restored: the setting, the app's file and its container were back, the destination still answered, and the restored sync was refused while the report was open and switched off once it was closed. That step rebuilds the same install after removing a setting, an app and its data, with one small app and a destination on the machine itself. Not tried: a fresh install after a dead box, several apps, a restic destination, an app deployed from Git, a missing disk, a rebuild resumed after a cut, the dashboard window, or a real box.

## [0.5.222] - 2026-11-29

Components: CasaOS-UserService `v0.4.42`. Unchanged from v0.5.221: CasaOS `v0.4.134`, CasaOS-AppManagement `v0.4.131`, CasaOS-UI `v0.4.241`, CasaOS-Gateway `v0.4.43`, CasaOS-LocalStorage `v0.4.71`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.8`, module `vuln-scan` `v0.2.3`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **The password change now has the same limit as the other password checks**: five attempts a minute per account ([ReCasaOS/CasaOS-UserService#20](https://github.com/ReCasaOS/CasaOS-UserService/pull/20)).

## [0.5.221] - 2026-11-29

Components: CasaOS-UI `v0.4.241`. Unchanged from v0.5.220: CasaOS `v0.4.134`, CasaOS-AppManagement `v0.4.131`, CasaOS-Gateway `v0.4.43`, CasaOS-UserService `v0.4.41`, CasaOS-LocalStorage `v0.4.71`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.8`, module `vuln-scan` `v0.2.3`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **Remote access, the Backups tabs and the restore windows take the card layout** of the storage manager and the sharing windows ([ReCasaOS/CasaOS-UI#257](https://github.com/ReCasaOS/CasaOS-UI/pull/257)). Remote access shows the connection state in its head, then one card each for the relay server, the phones and PCs, and the boxes. In Backups, Running, History and Left out are cards, and the Running tab says how many backups run. "Restore from a destination" and "Put back files" show one card per app and the files as a list.
- In the history of backups, a failed run shows its message under its result instead of in a tooltip, so it can be read on a phone.
- Counts in these windows are written out, such as "3 devices · 2 online" or "2 folders".

### Proof

The release run 46257560385 passed: the sign job was approved, all 12 install-check legs were green on the first try, and the promote job made the release Latest. That run installs the dashboard but opens none of these windows. They were looked at against the dashboard's fake core, in the dark and the light theme and at the width of a phone; none was seen on a real box.

## [0.5.220] - 2026-11-29

Components: CasaOS-UserService `v0.4.41`, CasaOS-Gateway `v0.4.43`, CasaOS-UI `v0.4.240`. Unchanged from v0.5.219: CasaOS `v0.4.134`, CasaOS-AppManagement `v0.4.131`, CasaOS-LocalStorage `v0.4.71`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.8`, module `vuln-scan` `v0.2.3`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **Sign out everywhere else.** A button in the account window ends every other session of the account, after its password. A session already open keeps working until it renews, up to 3 hours ([ReCasaOS/CasaOS-UI#256](https://github.com/ReCasaOS/CasaOS-UI/pull/256), [ReCasaOS/CasaOS-UserService#19](https://github.com/ReCasaOS/CasaOS-UserService/pull/19), [ReCasaOS/CasaOS-Gateway#21](https://github.com/ReCasaOS/CasaOS-Gateway/pull/21)).

### Changed

- **Turning two-factor authentication on or off now ends the other sessions**, as a password change does. The browser that did it stays signed in. A dashboard tab opened before the update and used for that change is signed out at its next renewal.
- CasaOS-UserService's release files come with a build provenance attestation and an SBOM ([ReCasaOS/CasaOS-UserService#18](https://github.com/ReCasaOS/CasaOS-UserService/pull/18)).

## [0.5.219] - 2026-11-29

Components: CasaOS `v0.4.134`. Unchanged from v0.5.218: CasaOS-AppManagement `v0.4.131`, CasaOS-UI `v0.4.239`, CasaOS-Gateway `v0.4.42`, CasaOS-UserService `v0.4.40`, CasaOS-LocalStorage `v0.4.71`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.8`, module `vuln-scan` `v0.2.3`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **Public sharing cleans up after a box leaves its relay.** The routes of shared apps that the Gateway still held under the name the box gave up are deleted at the next sync, once the operation under way is over; a refused delete is tried again ([ReCasaOS/CasaOS#209](https://github.com/ReCasaOS/CasaOS/pull/209)).
- **A tunnel the relay operator revoked stays stopped after a restart** of the core, until the owner shares an app again, and Remote access still says why ([ReCasaOS/CasaOS#208](https://github.com/ReCasaOS/CasaOS/pull/208)).
- A Share made while the tunnel was up no longer cuts the wait before the next attempt when that tunnel drops ([ReCasaOS/CasaOS#208](https://github.com/ReCasaOS/CasaOS/pull/208)).
- Two log lines of the core no longer print a stray `%v`. By [@kayaal34](https://github.com/kayaal34) ([ReCasaOS/CasaOS#206](https://github.com/ReCasaOS/CasaOS/pull/206)).

### Proof

The release run 46249132260 passed: the sign job was approved, all 12 install-check legs were green on the first try, and the promote job made the release Latest. The install check shares no app and makes no box leave its relay: the clean-up and the two sharing fixes are covered by the core's tests only, and none of them was seen on a real box.

## [0.5.218] - 2026-11-29

Components: CasaOS-AppManagement `v0.4.131`. Unchanged from v0.5.217: CasaOS `v0.4.133`, CasaOS-UI `v0.4.239`, CasaOS-Gateway `v0.4.42`, CasaOS-UserService `v0.4.40`, CasaOS-LocalStorage `v0.4.71`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.8`, module `vuln-scan` `v0.2.3`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **A folder that held no file no longer breaks a backup's other readers.** On a destination kept as dated copies, such a folder has nothing at the destination. Since v0.5.215 a whole restore makes it, but opening it in "look inside a backup" answered an error, taking it back on its own ended the restore in error, and the verification of the backup called a sound backup failed. That last one hit any app with a mounted folder that holds no file, and the box's own backup, which takes each account's folder. The destination is now asked first: when it holds nothing there, the folder is shown empty, made, or passed over by the verification. A folder the backup does not mark as empty and the destination does not hold still fails ([ReCasaOS/CasaOS-AppManagement#94](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/94)).
- A verification that has nothing to read back, because the backup is nothing but such folders, ends as not verifiable rather than passed.
- The working folder of a verification is no longer part of the box's own backup. A restore of a box backup that holds it says it was not put back, and goes on.

## [0.5.217] - 2026-11-28

Components: CasaOS-LocalStorage `v0.4.71`. Unchanged from v0.5.216: CasaOS `v0.4.133`, CasaOS-AppManagement `v0.4.130`, CasaOS-UI `v0.4.239`, CasaOS-Gateway `v0.4.42`, CasaOS-UserService `v0.4.40`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.8`, module `vuln-scan` `v0.2.3`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **An update no longer takes `/DATA` away from the apps.** On a box whose `/DATA` is a merge of several disks, every update stopped the storage service, and that stop unmounted `/DATA` for some seconds. Anything written there meanwhile landed on the system disk and then kept the merge from being mounted again: the apps came back on an empty folder and looked like fresh installs, with the real data untouched on the disks but out of reach. Stopping the storage service now leaves `/DATA` mounted. The update that brings this fix still stops the service the old way, once. Found, explained and checked on his own box by [@imBxi](https://github.com/imBxi) ([ReCasaOS/CasaOS#207](https://github.com/ReCasaOS/CasaOS/issues/207), [ReCasaOS/CasaOS-LocalStorage#39](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/39)).
- **A `/DATA` that is not empty no longer blocks the merge for ever.** When the merge of a box cannot come back because files were written to the bare `/DATA` folder, they are moved, never deleted, to a dated folder under `/var/lib/casaos/set-aside`, and the merge is mounted. A note in that folder says why it exists. Nothing is moved when a drive is mounted under `/DATA`. Apps that were started on the empty folder keep it until they are restarted: restart them, or the box, once `/DATA` is back ([ReCasaOS/CasaOS-LocalStorage#39](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/39)).
- The uninstall takes the merge off `/DATA` itself before it deletes the apps' data, now that stopping the storage service no longer does ([ReCasaOS/CasaOS-Install#392](https://github.com/ReCasaOS/CasaOS-Install/pull/392)).

### Proof

The release run 46195957501 passed: the sign job was approved, all 12 install-check legs were green on the first try, and the promote job made the release Latest. On the reporter's own box (Debian 12, a merge of four disks), stopping the storage service with `KillMode=process` left `/DATA` mounted, with the same mergerfs process before and after. Moving a `/DATA` that is not empty aside is covered by the service's tests only; neither it nor the uninstall on a box with a merge was tried on a real machine.

## [0.5.216] - 2026-11-28

Components: CasaOS-Gateway `v0.4.42`. Unchanged from v0.5.215: CasaOS `v0.4.133`, CasaOS-AppManagement `v0.4.130`, CasaOS-UI `v0.4.239`, CasaOS-UserService `v0.4.40`, CasaOS-LocalStorage `v0.4.70`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.8`, module `vuln-scan` `v0.2.3`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **Shared apps: the Gateway serves only the addresses of the protection settings it was given.** Once the box has sent these settings, a request for any other address gets "not found" on the listener of shared apps, as for an address that is not shared. Nothing changes for the apps you share ([ReCasaOS/CasaOS-Gateway#20](https://github.com/ReCasaOS/CasaOS-Gateway/pull/20)).
- **The Gateway's release files come with a build provenance attestation and an SBOM**, like those of the other components ([ReCasaOS/CasaOS-Gateway#18](https://github.com/ReCasaOS/CasaOS-Gateway/pull/18)).

### Proof

The release run 46194454512 passed: the sign job was approved, all 12 install-check legs were green on the first try, and the promote job made the release Latest. The install check shares no app, so that run does not exercise the change in the listener of shared apps: it shows that this Gateway installs and serves the dashboard on the 12 systems. The change itself is covered by the Gateway's own tests ([ReCasaOS/CasaOS-Gateway#20](https://github.com/ReCasaOS/CasaOS-Gateway/pull/20)). On a real box that shares an app, updated to this release, the owner saw the shared app still open from the internet (2026-11-28): that shows a shared address is served as before, not the answer to an address that is not shared, which only the tests show. The attestation was checked on the three archives of CasaOS-Gateway `v0.4.42` with `gh attestation verify`.

## [0.5.215] - 2026-11-28

Components: CasaOS-AppManagement `v0.4.130`. Unchanged from v0.5.214: CasaOS `v0.4.133`, CasaOS-UI `v0.4.239`, CasaOS-Gateway `v0.4.41`, CasaOS-UserService `v0.4.40`, CasaOS-LocalStorage `v0.4.70`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.8`, module `vuln-scan` `v0.2.3`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **The restore of an app no longer stops on a folder that held no file.** An app with a folder it has not written to yet could not be restored whole from a destination that keeps one copy per backup: the copy holds nothing of such a folder, and the restore stopped there with "directory not found", with the parts before it back and the parts after it not. A destination switched to restic keeps empty folders and was not affected. A backup now says which folders held no file, and the restore makes them. A backup taken before v0.5.214 does not say it and still stops at such a folder: take a new backup after this update ([ReCasaOS/CasaOS-AppManagement#93](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/93)).

### Proof

The release run 46191132774 passed: the sign job was approved, all 12 install-check legs were green on the first try, and the promote job made the release Latest. That run does not exercise the fix, because the install check was not changed in this release. The proof is a second run of the install check, by hand, against this release, with a folder that holds no file mounted in its test app (run 46192385888, 12 legs green). On the three legs that back the app up and restore it, the manifest marked the folder, the copy held nothing of it, and the restore of the installed app and the restore of the deleted app both put the two parts back with no error. The same run against v0.5.214 had stopped at the restore with "directory not found" (run 46187363030). The test app keeps that folder from now on. Not tried on a real box.

## [0.5.214] - 2026-11-28

v0.5.213 was published as a pre-release only and never offered as a release: its install check found that the restore of a box stopped on a folder that held no file, and every box has one, the folder of an account that has neither a picture nor a file. This release is v0.5.213 with that fixed ([ReCasaOS/CasaOS-AppManagement#92](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/92)). A box backup taken with the pre-release v0.5.213 may not restore: take a new one after this update.

Components: CasaOS-AppManagement `v0.4.129`. Unchanged from v0.5.212: CasaOS `v0.4.133`, CasaOS-UI `v0.4.239`, CasaOS-Gateway `v0.4.41`, CasaOS-UserService `v0.4.40`, CasaOS-LocalStorage `v0.4.70`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.8`, module `vuln-scan` `v0.2.3`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **The backup of the box takes everything the box keeps, not a list written in advance.** The backup of the box itself (its settings, not the apps) copied a fixed list of files, and what newer features keep was missing from it: the alert channels, the feeds, the weather place, which apps update by themselves, what is hidden from the dashboard, the fleet and TLS keys, the folders per account. A box rebuilt from such a backup came back without them. It now takes everything in the box's data folder (`/var/lib/casaos`) except a named list of things that do not belong in it, such as the apps, which have their own backups, what the installer or the store puts back, caches, statistics and logs, and the keys of the backup repositories. A new entry over 50 MB is left out, and the backup says so. What an optional module keeps outside that folder is not in it ([ReCasaOS/CasaOS-AppManagement#91](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/91)).
- **A box restore brings back what the backup holds, and only into the box.** It follows the backup's own list of parts: one that is not a place of the box is written nowhere and reported. What comes back is readable by root only. The gateway is restarted at the end when its certificates or its own files came back, so the dashboard can be unreachable for a moment right after a restore ([ReCasaOS/CasaOS-AppManagement#91](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/91), [ReCasaOS/CasaOS-Install#380](https://github.com/ReCasaOS/CasaOS-Install/pull/380), [ReCasaOS/CasaOS-Install#379](https://github.com/ReCasaOS/CasaOS-Install/pull/379)).

### Proof

The release run 46183834155 passed: the sign job was approved, all 12 install-check legs were green on the first try, and the promote job made the release Latest. Three legs back the box up and restore it (the arm64 "Docker current" leg skips that step): on each, the manifest named the 11 parts of the box, the copy held files for ten of them and nothing for the folder of the first account, which was empty, and the restore put the 11 back with none refused. That folder is what stopped v0.5.213 after 4 parts. Before the tag, the install check had been run by hand against the pre-release v0.5.213 with a file put in every empty folder, and passed on its 12 legs (run 46180692988), and a dry run of the release workflow had assembled the same tree (run 46183515586). The fix was written from tests seen failing first. The backup and the restore of a box are not yet tried on a real box, nor with a real remote destination. The pre-release v0.5.213 was withdrawn.

## [0.5.212] - 2026-11-28

Components: module `virt` `v0.2.8`. Unchanged from v0.5.211: CasaOS `v0.4.133`, CasaOS-UI `v0.4.239`, CasaOS-AppManagement `v0.4.127`, CasaOS-Gateway `v0.4.41`, CasaOS-UserService `v0.4.40`, CasaOS-LocalStorage `v0.4.70`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `vuln-scan` `v0.2.3`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **A virtual machine with UEFI firmware can be created on Debian 12.** Its libvirt (9.0) refused the definition the module wrote, so the VM was never created; a guest that needs UEFI, such as Home Assistant OS, could not be made from the dashboard. The module now writes what that libvirt accepts, and keeps the former definition on the others. Found and explained by [@imBxi](https://github.com/imBxi) ([ReCasaOS/CasaOS-VirtManagement#16](https://github.com/ReCasaOS/CasaOS-VirtManagement/issues/16), [ReCasaOS/CasaOS-VirtManagement#18](https://github.com/ReCasaOS/CasaOS-VirtManagement/pull/18)).

### Proof

The release run 46174673689 passed: the sign job was approved, all 12 install-check legs were green on the first try, and the promote job made the release Latest. The module's tests cover the definition written for each libvirt version, on both sides of the two bounds. It was not tried on a real libvirt 9.0: the report shows the same definition, written by hand, defining and starting on Debian 12.

## [0.5.211] - 2026-11-28

Components: CasaOS-UI `v0.4.239`. Unchanged from v0.5.210: CasaOS `v0.4.133`, CasaOS-AppManagement `v0.4.127`, CasaOS-Gateway `v0.4.41`, CasaOS-UserService `v0.4.40`, CasaOS-LocalStorage `v0.4.70`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.7`, module `vuln-scan` `v0.2.3`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **"Scan now" in an app's Security window no longer fails when the scan module is older than the dashboard.** The window asks the module to scan that app only, and scans every image when the module cannot. A module that had not been updated yet (v0.2.2 or older) was not recognised as one that cannot: the window showed an error and started no scan. It now starts the full scan ([ReCasaOS/CasaOS-UI#255](https://github.com/ReCasaOS/CasaOS-UI/pull/255)).

### Proof

The release run 46172893500 passed on its second attempt: the sign job was approved, 11 of the 12 install-check legs were green on the first try, and the promote job made the release Latest once the twelfth was green. That leg (the published bundle on arm64, "Docker current") had stopped on a failed download of a component this release does not change, and passed when it was run again alone. Before the tag, a dry run of the release workflow on the release branch had assembled the same tree (run 46172575204). The fix passed the dashboard's tests, with a new test that fails without it; the answer it now takes as "scan everything" (400, "no matching operation was found") was read from a throwaway test against the scan module at v0.2.2. No install-check leg exercises it, and it is not yet tried on a real box whose module is older than the dashboard.

## [0.5.210] - 2026-11-28

Components: CasaOS-UI `v0.4.238`, module `vuln-scan` `v0.2.3`. Unchanged from v0.5.209: CasaOS `v0.4.133`, CasaOS-AppManagement `v0.4.127`, CasaOS-Gateway `v0.4.41`, CasaOS-UserService `v0.4.40`, CasaOS-LocalStorage `v0.4.70`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.3`, module `virt` `v0.2.7`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **"Scan now" in an app's Security window scans that app only.** After fixing one app you no longer wait for every image of the box to be scanned again. The date shown in the window is that of the app's own last scan. Thanks to [@Vinz2168](https://github.com/Vinz2168) ([ReCasaOS/ReCasaOS-VulnScan#10](https://github.com/ReCasaOS/ReCasaOS-VulnScan/pull/10), [ReCasaOS/CasaOS-UI#250](https://github.com/ReCasaOS/CasaOS-UI/pull/250)).
- **Shared folders for virtual machines.** A VM's page has a new Shared folders tab: pick a folder under `/DATA` or `/media`, give it a tag, and the tab shows the line to add to the guest's `/etc/fstab`. A change takes effect at the VM's next start. The host needs `virtiofsd`; the tab says how to install it when it is missing. Thanks to [@Vinz2168](https://github.com/Vinz2168) ([ReCasaOS/CasaOS-UI#166](https://github.com/ReCasaOS/CasaOS-UI/pull/166)).

### Fixed

- **Card subtitles no longer cut on wide screens.** The French line under the Logs card and the Brazilian Portuguese line under the AI access card were a few pixels too long and ended in an ellipsis; both are shorter ([ReCasaOS/CasaOS-UI#254](https://github.com/ReCasaOS/CasaOS-UI/pull/254)).

### Proof

The release run 46169601533 passed: the sign job was approved, all 12 install-check legs were green on the first try, and the promote job made the release Latest. The scan of one app and the Shared folders tab passed their own tests and the dashboard's; they are not yet tried on a real box. A module that lacks the new route answers the dashboard in a way "Scan now" does not yet take as "scan everything"; this release ships the module that has the route, and the dashboard side follows in [ReCasaOS/CasaOS-UI#255](https://github.com/ReCasaOS/CasaOS-UI/pull/255). The shorter subtitles were measured in the cards' font (86 and 89 px for 131 px available), not seen again in a browser.

## [0.5.209] - 2026-11-28

Components: CasaOS `v0.4.133`, CasaOS-UI `v0.4.237`, CasaOS-AppManagement `v0.4.127`, module `mcp` `v0.2.3`. Unchanged from v0.5.208: CasaOS-Gateway `v0.4.41`, CasaOS-UserService `v0.4.40`, CasaOS-LocalStorage `v0.4.70`, CasaOS-MessageBus `v0.4.32`, module `virt` `v0.2.7`, module `vuln-scan` `v0.2.2`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **API widgets.** You can build a dashboard card from any JSON API, without code: give an address, press Test, click the fields of the answer to keep, choose how each is shown (text, number, size, percent, duration, date) and up to three colour rules per row. The cards show on both home pages and are shown, hidden and ordered like the built-in ones. A recipe can be exported and imported as a file; an export never contains a secret. Keys and tokens are stored on the box, never sent back and never logged. The box only reads (GET, JSON, 5 seconds, 256 KiB at most), and refuses loopback and link-local addresses. The box backup carries the widgets, and the AI access module can read them ([ReCasaOS/CasaOS#204](https://github.com/ReCasaOS/CasaOS/pull/204), [ReCasaOS/CasaOS-UI#252](https://github.com/ReCasaOS/CasaOS-UI/pull/252), [ReCasaOS/CasaOS-AppManagement#90](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/90), [ReCasaOS/ReCasaOS-MCP#12](https://github.com/ReCasaOS/ReCasaOS-MCP/pull/12)).

### Fixed

- **qBittorrent no longer answers "Unauthorized" when opened from its card.** qBittorrent 4 refuses a page asked from another site, and the dashboard counted as one. An app is now opened without telling it where the click came from ([ReCasaOS/CasaOS#202](https://github.com/ReCasaOS/CasaOS/issues/202), [ReCasaOS/CasaOS-UI#253](https://github.com/ReCasaOS/CasaOS-UI/pull/253)).
- **The weather menu is readable under the light theme.** Its text was dark on the menu's dark background ([ReCasaOS/CasaOS#203](https://github.com/ReCasaOS/CasaOS/issues/203), [ReCasaOS/CasaOS-UI#253](https://github.com/ReCasaOS/CasaOS-UI/pull/253)).
- After a box restore, the files that hold secrets are set back to owner-only ([ReCasaOS/CasaOS-AppManagement#90](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/90)).

### Proof

The release run 46136753303 passed: the sign job was approved, all 12 install-check legs were green on the first try, and the promote job made the release Latest. API widgets passed their own tests and the dashboard's, and were checked in a browser on mock data; they are not yet tried on a real box. The qBittorrent fix was checked against qBittorrent 4.6.7 with requests, not yet by a click on a real box. The weather menu was measured in a browser under both themes.

## [0.5.208] - 2026-11-28

Components: CasaOS-UI `v0.4.236`. Unchanged from v0.5.207: CasaOS `v0.4.132`, CasaOS-AppManagement `v0.4.126`, CasaOS-Gateway `v0.4.41`, CasaOS-UserService `v0.4.40`, CasaOS-LocalStorage `v0.4.70`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.2`, module `virt` `v0.2.7`, module `vuln-scan` `v0.2.2`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **A line under the Logs and AI access cards.** On the new dashboard, these two cards of the System section now say what they are for, like the others: "System and app logs" and "Connect AI assistants", in English, French and Brazilian Portuguese ([ReCasaOS/CasaOS#201](https://github.com/ReCasaOS/CasaOS/issues/201), [ReCasaOS/CasaOS-UI#251](https://github.com/ReCasaOS/CasaOS-UI/pull/251)).

### Proof

The release run 46127262765 passed: the sign job was approved, all 12 install-check legs were green on the first try, and the promote job made the release Latest. The change passed the dashboard's tests; the two cards are not yet seen in a browser.

## [0.5.207] - 2026-11-27

Components: CasaOS `v0.4.132`, CasaOS-UI `v0.4.235`, CasaOS-AppManagement `v0.4.126`, module `vuln-scan` `v0.2.2`. Unchanged from v0.5.206: CasaOS-Gateway `v0.4.41`, CasaOS-UserService `v0.4.40`, CasaOS-LocalStorage `v0.4.70`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.2`, module `virt` `v0.2.7`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **Vulnerabilities attackers already exploit.** Once a day the scan module downloads CISA's list of exploited vulnerabilities (KEV) and the EPSS scores. A high vulnerability on that list counts as a critical one for the badge and the alert. The Security window lists what you can fix first, then exploited vulnerabilities, then by EPSS score. You get an alert when an app gains an exploited vulnerability ([ReCasaOS/ReCasaOS-VulnScan#8](https://github.com/ReCasaOS/ReCasaOS-VulnScan/pull/8), [ReCasaOS/CasaOS#196](https://github.com/ReCasaOS/CasaOS/pull/196), [ReCasaOS/CasaOS-UI#244](https://github.com/ReCasaOS/CasaOS-UI/pull/244)).
- **An unhealthy app is restarted automatically.** A container that stays unhealthy for 5 minutes is restarted, at most 3 times per app in 6 hours, and never while another operation runs on the app. On by default, with a switch in the settings menu. You get an alert when an app was restarted, and another when it is no longer unhealthy; each restart shows in Logs ([ReCasaOS/CasaOS-AppManagement#88](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/88), [ReCasaOS/CasaOS#197](https://github.com/ReCasaOS/CasaOS/pull/197), [ReCasaOS/CasaOS-UI#246](https://github.com/ReCasaOS/CasaOS-UI/pull/246)).

### Proof

The release run 46076776244 passed: the owner approved the sign job, all 12 install-check legs were green on the first try, and the promote job made the release Latest. Both features passed their own tests and the dashboard's; they are not yet seen on a real box.

## [0.5.206] - 2026-11-27

Components unchanged from v0.5.205: CasaOS `v0.4.131`, CasaOS-UI `v0.4.234`, CasaOS-AppManagement `v0.4.125`, CasaOS-Gateway `v0.4.41`, CasaOS-UserService `v0.4.40`, CasaOS-LocalStorage `v0.4.70`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.2`, module `virt` `v0.2.7`, module `vuln-scan` `v0.2.1`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **The first update checked by the box.** A box on v0.5.205 installs this release only after checking its signature and release ([ReCasaOS/CasaOS#199](https://github.com/ReCasaOS/CasaOS/pull/199)). Nothing else changes.

### Proof

The release run 46019744938 passed: the owner approved the sign job, all 12 install-check legs were green on the first try, and the promote job made the release Latest. On a real box that was on v0.5.205 (core v0.4.131), the Update action took `install.sh` and `install.sh.sig` from v0.5.206. The box kept the checked script in its private update folder, root only and 0700, byte for byte the published `install.sh`. It ran that file as the unit `CasaOS update v0.5.206`. The box came back on v0.5.206 with every service active.

## [0.5.205] - 2026-11-27

Components: CasaOS `v0.4.131`. Unchanged from v0.5.204: CasaOS-UI `v0.4.234`, CasaOS-AppManagement `v0.4.125`, CasaOS-Gateway `v0.4.41`, CasaOS-UserService `v0.4.40`, CasaOS-LocalStorage `v0.4.70`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.2`, module `virt` `v0.2.7`, module `vuln-scan` `v0.2.1`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **Signed installer.** Each release now publishes `install.sh.sig`, an Ed25519 signature of `install.sh`. It is made in a protected job that the owner approves. The release also publishes build provenance and an SBOM for its assets ([#367](https://github.com/ReCasaOS/CasaOS-Install/pull/367)).
- **The box checks the installer before an update.** The Update button and the night update take `install.sh` and its signature from the same release. The box runs the script only if the signature is ReCasaOS's and the script is that release, no older than the one installed. A release that cannot be downloaded is tried again later. One whose signature is missing or wrong is not installed, and you get an alert ([ReCasaOS/CasaOS#199](https://github.com/ReCasaOS/CasaOS/pull/199)).

### Proof

The release run 45969256924 passed: the owner approved the sign job, the published `install.sh.sig` verifies against `release/installer-signing.pub`, `gh attestation verify install.sh --repo ReCasaOS/CasaOS-Install` passes, all 12 install-check legs were green on the first try, and the promote job made the release Latest. Not proven yet: a box on v0.4.131 updating through the check, which first happens with the next release.

## [0.5.204] - 2026-11-26

Components: CasaOS-Gateway `v0.4.41`. Unchanged from v0.5.203: CasaOS `v0.4.130`, CasaOS-UI `v0.4.234`, CasaOS-AppManagement `v0.4.125`, CasaOS-UserService `v0.4.40`, CasaOS-LocalStorage `v0.4.70`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.2`, module `virt` `v0.2.7`, module `vuln-scan` `v0.2.1`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **A module's page opens from its card and its tile.** They open the page in a new tab, which sends no token, and the gateway refused it. The gateway now lets exactly `GET` of `<gateway_route>/` (and of `<gateway_route>`) through without a token, for the route of an installed module; every other path under the route still needs the token ([ReCasaOS/CasaOS-Gateway#19](https://github.com/ReCasaOS/CasaOS-Gateway/pull/19), [#368](https://github.com/ReCasaOS/CasaOS-Install/pull/368)).

### Proof

The install check of this release (run 45888276080) passed on all 12 legs on the first try, and the promote job made it Latest.

## [0.5.203] - 2026-11-26

Components: CasaOS `v0.4.130`, CasaOS-UI `v0.4.234`. Unchanged from v0.5.202: CasaOS-AppManagement `v0.4.125`, CasaOS-Gateway `v0.4.40`, CasaOS-UserService `v0.4.40`, CasaOS-LocalStorage `v0.4.70`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.2`, module `virt` `v0.2.7`, module `vuln-scan` `v0.2.1`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **A module can show a card on the home screens.** A module, ours or another author's, serves a description of its card at `<its route>/card` (title, icon, status, up to 8 rows, up to 2 buttons, a link); the dashboard reads it strictly and draws it, as a widget on the classic home (shown, hidden and ordered in Widget settings) and as a panel on the new dashboard. The administrator's only. The core lists the running modules that may have one at `GET /v1/sys/modules/cards` ([ReCasaOS/CasaOS#198](https://github.com/ReCasaOS/CasaOS/pull/198), [ReCasaOS/CasaOS-UI#247](https://github.com/ReCasaOS/CasaOS-UI/pull/247)). The format is in [docs/modules.md](docs/modules.md#a-modules-card) ([#363](https://github.com/ReCasaOS/CasaOS-Install/pull/363)).
- **A module's tile in the app grid.** A card with a link also gives its module a tile beside Logs and Security, which opens the module's page in a new tab; a card with only a link is just a tile ([ReCasaOS/CasaOS-UI#248](https://github.com/ReCasaOS/CasaOS-UI/pull/248), [#364](https://github.com/ReCasaOS/CasaOS-Install/pull/364)).

### Proof

The install check of this release (run 45854525365) passed on all 12 legs on the first try, and the promote job made it Latest. The cards and tiles were checked against the dashboard's fake core in a browser; they are not yet seen on a real box.

## [0.5.202] - 2026-11-26

Components: CasaOS-UI `v0.4.233`. Unchanged from v0.5.201: CasaOS `v0.4.129`, CasaOS-AppManagement `v0.4.125`, CasaOS-Gateway `v0.4.40`, CasaOS-UserService `v0.4.40`, CasaOS-LocalStorage `v0.4.70`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.2`, module `virt` `v0.2.7`, module `vuln-scan` `v0.2.1`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **The confirmation of a module's install says what it does in a few lines.** One line for the version and the level, the module's description, one sentence for what the install does (with the system packages and their sizes only when there are any), and one line for the checks, with any that did not pass shown above it. *See the details* holds the full text of what the install does to the machine, where the archive comes from and every check. The warning and the confirmation box of a module written outside ReCasaOS are unchanged ([ReCasaOS/CasaOS-UI#245](https://github.com/ReCasaOS/CasaOS-UI/pull/245)).

### Proof

The install check of this release (run 45821612756) passed on all 12 legs on the first try, and the promote job made it Latest.

## [0.5.201] - 2026-11-26

Components: CasaOS `v0.4.129`, CasaOS-AppManagement `v0.4.125`, CasaOS-UserService `v0.4.40`, CasaOS-LocalStorage `v0.4.70`, CasaOS-MessageBus `v0.4.32`, module `mcp` `v0.2.2`, module `virt` `v0.2.7`, module `vuln-scan` `v0.2.1`. Unchanged from v0.5.200: CasaOS-Gateway `v0.4.40`, CasaOS-UI `v0.4.232`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **The API of each service and module is described by its `openapi.yaml` alone.** Its doc route (`/doc/v2/<name>`) serves the OpenAPI description, at the route and at `/openapi.yaml`, and nothing else; the HTML page that used to be there is removed ([ReCasaOS/CasaOS#195](https://github.com/ReCasaOS/CasaOS/pull/195), [ReCasaOS/CasaOS-AppManagement#87](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/87), [ReCasaOS/CasaOS-UserService#17](https://github.com/ReCasaOS/CasaOS-UserService/pull/17), [ReCasaOS/CasaOS-LocalStorage#37](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/37), [ReCasaOS/CasaOS-MessageBus#11](https://github.com/ReCasaOS/CasaOS-MessageBus/pull/11), [ReCasaOS/ReCasaOS-MCP#9](https://github.com/ReCasaOS/ReCasaOS-MCP/pull/9), [ReCasaOS/ReCasaOS-VulnScan#6](https://github.com/ReCasaOS/ReCasaOS-VulnScan/pull/6), [ReCasaOS/CasaOS-VirtManagement#13](https://github.com/ReCasaOS/CasaOS-VirtManagement/pull/13)).
- Two tests of the core that depended on the speed of the machine no longer do ([ReCasaOS/CasaOS#194](https://github.com/ReCasaOS/CasaOS/pull/194)).

### Proof

The install check of this release (run 45806870763) passed on 11 of its 12 legs on the first try. The Armbian leg failed before installing anything: the address of its test image redirected to mirrors that did not have the new Armbian image yet (HTTP 404). The release was then made Latest by hand.

## [0.5.200] - 2026-11-26

Components: CasaOS-UI `v0.4.232`. Unchanged from v0.5.199: CasaOS `v0.4.128`, CasaOS-AppManagement `v0.4.124`, CasaOS-Gateway `v0.4.40`, CasaOS-UserService `v0.4.39`, CasaOS-LocalStorage `v0.4.69`, module `mcp` `v0.2.0`, module `virt` `v0.2.6`, module `vuln-scan` `v0.2.0`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **The Modules window says who wrote a module.** A module whose repository is not ReCasaOS's says *Written by {owner}, not by ReCasaOS*, with a link to its repository. Before such a module is installed, the window says who wrote it and that it runs with every right on the machine, and the install waits for *I understand that ReCasaOS did not write this module* to be ticked; an update shows the same warning. The *Community* level now reads *Written outside ReCasaOS, reviewed when it entered the catalogue, not tested by ReCasaOS* ([ReCasaOS/CasaOS-UI#243](https://github.com/ReCasaOS/CasaOS-UI/pull/243)).
- **The night updates such a module only if its owner says so.** An installed module of another owner has its own *Update it at night* switch, off unless turned on; it acts when automatic updates are on, 24 hours after a new version appears.
- **A withdrawn version is shown.** A module whose installed version the catalogue withdrew shows the version and the reason given; it stays installed, and that version is offered to no box.

### Changed

- **An update at the end of an install that meets a withdrawn version says it as nothing to do.** If the catalogue withdraws the version of this release between the list of the modules and their update, the module keeps the version it has and the install says so, instead of reporting a failed update.

### Proof

The install check of this release (run 45778000243) passed on 11 of its 12 legs. Ubuntu 26.04 failed once because its package index was incomplete at that moment, and passed when run again. The Armbian leg failed twice before installing anything: the address of its test image redirected to a mirror that did not have the new Armbian image yet (HTTP 404). The release was then made Latest by hand. The Modules window was checked in a browser against the dashboard's development stub; not tried yet on a real box: a module written outside ReCasaOS, which the catalogue does not hold yet.

## [0.5.199] - 2026-11-26

Components: CasaOS `v0.4.128`, CasaOS-AppManagement `v0.4.124`, CasaOS-UI `v0.4.231`, module `vuln-scan` `v0.2.0`. Unchanged from v0.5.198: CasaOS-Gateway `v0.4.40`, CasaOS-UserService `v0.4.39`, CasaOS-LocalStorage `v0.4.69`, module `mcp` `v0.2.0`, module `virt` `v0.2.6`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **An app update that makes things worse is not applied.** When the `vuln-scan` module is installed, an app update looks at the new image before the app is recreated. If the new image carries more critical vulnerabilities with a known fix than the one the app runs, the update is undone: the app keeps its containers, its tags and its files, and the image that was pulled is removed. Fewer or as many vulnerabilities, a scan that cannot conclude, a module that is absent or does not answer, or more than 10 minutes for the app: the update goes through. This holds for the update button, *Update every app* and the night ([ReCasaOS/ReCasaOS-VulnScan#5](https://github.com/ReCasaOS/ReCasaOS-VulnScan/pull/5), [ReCasaOS/CasaOS-AppManagement#86](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/86)).
- **The dashboard says so.** The update card says *Checking the new version for vulnerabilities* while the new image is scanned. A blocked update opens a window on the app that was updated: how many more critical vulnerabilities the new version has, the ones it adds and the version that fixes each, *Keep the installed version*, and for the owner *Update anyway*. *Update every app* and the list of the last nights show an update blocked with its reason ([ReCasaOS/CasaOS-UI#242](https://github.com/ReCasaOS/CasaOS-UI/pull/242)).
- **The night tells it once.** A night that blocks an app's update says so in its alert, and does not try that app again until the registry publishes another image or the app's next version changes ([ReCasaOS/CasaOS#193](https://github.com/ReCasaOS/CasaOS/pull/193)).
- **A switch turns the check off**: *Check the new version before an update*, in *Automatic app updates*, shown when the module is installed and on by default.
- **Modules written outside ReCasaOS can enter the catalogue.** The core reads a third format of the online catalogue, where each module says the repository it comes from; a module that ReCasaOS did not write is said so before it is installed, and the night updates it only if its owner said yes for it ([ReCasaOS/CasaOS#192](https://github.com/ReCasaOS/CasaOS/pull/192)). The catalogue builder writes that format ([#354](https://github.com/ReCasaOS/CasaOS-Install/pull/354)); the catalogue shipped with this release is unchanged.

### Proof

The install check of this release passed on all 12 legs on the first try (run 45719359058), and the promote job made it Latest. Not proven on a real box yet: an update actually blocked, the window on the dashboard, the night's alert, and how long a first scan of a new image takes on a small box.

## [0.5.198] - 2026-11-25

Components: CasaOS-UI `v0.4.230`. Unchanged from v0.5.197: CasaOS `v0.4.126`, CasaOS-AppManagement `v0.4.123`, CasaOS-Gateway `v0.4.40`, CasaOS-UserService `v0.4.39`, CasaOS-LocalStorage `v0.4.69`, module `mcp` `v0.2.0`, module `virt` `v0.2.6`, module `vuln-scan` `v0.1.3`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

This is the release that offers to every box what v0.5.197 held as a pre-release: a module can get a new version without a new release of ReCasaOS (see the v0.5.197 entry below).

### Added

- **The settings menu says when a module has an update.** The settings icon of the top bar carries its red dot when an installed module has a later version waiting, as it does for an update of ReCasaOS, and the *Modules* row of the menu carries the same dot and says how many updates wait. The count is read when the dashboard loads and when the Modules window closes ([ReCasaOS/CasaOS-UI#241](https://github.com/ReCasaOS/CasaOS-UI/pull/241)).

### Proof

v0.5.197 was tried on a real box: the box fetched the catalogue published by ReCasaOS/modules, the Modules window gave its date, and a version of the `mcp` module that no release of ReCasaOS ships (`v0.2.1`, published through the catalogue alone) was offered there.

The install check of this release passed on all 12 legs on the first try (run 45664874381), and the promote job made it Latest. Not proven on a real box yet: the update of a module from the online catalogue, by hand or by the night after its 24 hours.

## [0.5.197] - 2026-11-25

Components: CasaOS `v0.4.126`. Unchanged from v0.5.196: CasaOS-AppManagement `v0.4.123`, CasaOS-Gateway `v0.4.40`, CasaOS-UserService `v0.4.39`, CasaOS-LocalStorage `v0.4.69`, CasaOS-UI `v0.4.229`, module `mcp` `v0.2.0`, module `virt` `v0.2.6`, module `vuln-scan` `v0.1.3`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

This release is published as a pre-release until the online catalogue has been tried on a real box.

### Added

- **A module can get a new version without a new release of ReCasaOS.** Until now a box learned the version of a module only from the catalogue that came with its release. It now also reads a catalogue published by [ReCasaOS/modules](https://github.com/ReCasaOS/modules), where each version of a module is proposed as a pull request, checked (the archives against their published sums, the tag against its commit, the list read by the real core) and published when it is merged. The box fetches it shortly after it starts, every 6 hours, and when the Modules window asks; it keeps a fetched catalogue only when it is valid as a whole and not older than the one it has. For each module it takes the highest version its system accepts, from either catalogue, so a box too old for the newest version of a module keeps the one of its release. A box that cannot reach the catalogue goes on with the versions that came with ReCasaOS ([ReCasaOS/CasaOS#189](https://github.com/ReCasaOS/CasaOS/pull/189)).
- **The night updates the installed modules**, with the switch and the hours of the automatic updates of ReCasaOS: a version is installed 24 hours after the box first saw it, one module after the other, never a module that is not installed and never backwards. A version that failed is put back and not tried again; one alert tells what the night did.
- **The Modules window says where its versions come from**, with the date of the catalogue, and has a *Look for newer versions* button. The window itself came with the interface of v0.5.196; the line and the button show with this release's core ([ReCasaOS/CasaOS-UI#239](https://github.com/ReCasaOS/CasaOS-UI/pull/239)).
- **`[modules] OnlineCatalogue = false`** in `/etc/casaos/casaos.conf` turns the online catalogue off: the box then offers only the versions that came with its release.

### Changed

- **An update of ReCasaOS brings the modules to the versions of that release, not further.** The update of the installed modules at the end of an install now works from the release's own catalogue (`casaos module list --shipped`, `casaos module update --shipped`), so that a release installed at night does not also install a module version the box has seen for less than a day. A module that is already ahead of the release is left as it is.
- The catalogue builder can write the online format, and its download loop is a script of its own that the catalogue's repository calls ([#343](https://github.com/ReCasaOS/CasaOS-Install/pull/343)). A module may not take the name of the units of the installer's update of the modules.

### Proof

The core's part passed its tests with the race detector on Linux and ran on a full stack in a container: a core fetched the catalogue really published by ReCasaOS/modules and kept it, refused an older one, replaced a broken one, wrote nothing through a link, and went back to the release's list with the setting off. The catalogue's repository published twice, once by hand and once from a merge, and its check ran on a pull request. The installer's update of the modules was tested with the exact arguments of its three calls, for a core at `v0.4.126` and for older ones. The release build proved this release's catalogue with the pinned core, and the install check passed on all 12 legs on the first try (run 45642528741); on those installs the update of the modules ran with `--shipped` and found nothing to update, as expected.

Not proven yet, and the reason this release is held as a pre-release: a real box that fetches the catalogue, a module version offered and installed from it, and an update made by the night after its 24 hours.

## [0.5.196] - 2026-11-25

Components: CasaOS-UI `v0.4.229`. Unchanged from v0.5.195: CasaOS `v0.4.125`, CasaOS-AppManagement `v0.4.123`, CasaOS-Gateway `v0.4.40`, CasaOS-UserService `v0.4.39`, CasaOS-LocalStorage `v0.4.69`, module `mcp` `v0.2.0`, module `virt` `v0.2.6`, module `vuln-scan` `v0.1.3`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **The weather menu has room inside.** Its text touched the menu's edges; it now has a margin all around, and a long place name wraps ([ReCasaOS/CasaOS-UI#240](https://github.com/ReCasaOS/CasaOS-UI/pull/240)).

### Changed

- **The Modules window is ready to look for newer versions.** The interface part of the modules' own catalogue is in ([ReCasaOS/CasaOS-UI#239](https://github.com/ReCasaOS/CasaOS-UI/pull/239)); the core of this release does not have its part yet, so the window looks and works as before.

### Proof

The weather menu was seen too tight on a real box with v0.5.194, then checked on the mock with the fix and a long place name. The Modules window passed its own tests and was seen on the mock in its pull request; it was not tried against this release's core. The install check passed on all 12 legs on the first try (run 45635508383), and the promote job made it Latest.

## [0.5.195] - 2026-11-25

Components: CasaOS-UI `v0.4.228`. Unchanged from v0.5.194: CasaOS `v0.4.125`, CasaOS-AppManagement `v0.4.123`, CasaOS-Gateway `v0.4.40`, CasaOS-UserService `v0.4.39`, CasaOS-LocalStorage `v0.4.69`, module `mcp` `v0.2.0`, module `virt` `v0.2.6`, module `vuln-scan` `v0.1.3`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **The weather menu is no longer crossed by the app cards' settings buttons.** On the new dashboard, the small gear of the cards under the open weather menu showed through it ([ReCasaOS/CasaOS-UI#238](https://github.com/ReCasaOS/CasaOS-UI/pull/238)).

### Proof

Seen on a real box with v0.5.194, then checked on the mock with the fix: nothing covers the open menu. The install check passed on all 12 legs on the first try (run 45625892140), and the promote job made it Latest.

## [0.5.194] - 2026-11-25

Components: CasaOS `v0.4.125`, CasaOS-UI `v0.4.227`. Unchanged from v0.5.193: CasaOS-AppManagement `v0.4.123`, CasaOS-Gateway `v0.4.40`, CasaOS-UserService `v0.4.39`, CasaOS-LocalStorage `v0.4.69`, module `mcp` `v0.2.0`, module `virt` `v0.2.6`, module `vuln-scan` `v0.1.3`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **The weather on the new dashboard.** Settings → *Weather*: the owner searches a town by name, picks the units (°C and km/h, or °F and mph) and turns it on. The new dashboard then shows the icon, the temperature and the place next to its bell; its menu, in the dashboard's glass, gives the humidity, the wind and five days with their chance of rain. It is off by default, the owner's only, and the classic dashboard does not show it. The box, not the browser, asks [Open-Meteo](https://open-meteo.com/) (no key): every 30 minutes with the coordinates of the chosen place, and with the name typed when a place is searched. When Open-Meteo does not answer, the last forecast stays with the time it was read ([ReCasaOS/CasaOS#188](https://github.com/ReCasaOS/CasaOS/issues/188), [ReCasaOS/CasaOS#190](https://github.com/ReCasaOS/CasaOS/pull/190), [ReCasaOS/CasaOS-UI#236](https://github.com/ReCasaOS/CasaOS-UI/pull/236), [ReCasaOS/CasaOS-UI#237](https://github.com/ReCasaOS/CasaOS-UI/pull/237)).

### Proof

The core's weather passed its tests (settings, cache, a failed read, the place search) and the answers of the live Open-Meteo API were checked by hand against what the core reads. The interface passed its full suite and was seen on the mock: the widget and its menu on the new dashboard, none on the classic one, the place search, the units and the save. Not seen yet on a real box. The install check passed on all 12 legs on the first try (run 45620860128), and the promote job made it Latest.

## [0.5.193] - 2026-11-25

Components: module `mcp` `v0.2.0`. Unchanged from v0.5.192: CasaOS `v0.4.124`, CasaOS-AppManagement `v0.4.123`, CasaOS-Gateway `v0.4.40`, CasaOS-UserService `v0.4.39`, CasaOS-LocalStorage `v0.4.69`, CasaOS-UI `v0.4.226`, module `virt` `v0.2.6`, module `vuln-scan` `v0.1.3`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **An AI assistant can read and manage the system of the box.** The `mcp` module now offers the system's actions: the machine's state and load, the updates of ReCasaOS, of the packages and of Docker, the optional modules, the alerts and statistics settings, the guided upgrade of the operating system, restart and shutdown. 241 actions are classed, 55 more than before. Shutdown, restart, every update, the install and removal of a module and each acting step of the operating system upgrade go through `destroy`, the tool an assistant can ask before using; a *Read only* token neither finds nor runs them. The terminal and the SSH sign-in are never offered. The drives, the shares, the accounts, Files and the fleet are not offered yet ([ReCasaOS/ReCasaOS-MCP#5](https://github.com/ReCasaOS/ReCasaOS-MCP/pull/5)).

A box that has the module installed gets the new version with this update, or from the Modules page.

### Proof

The module's `v0.2.0` passed its tests with the race detector on Linux and ran on a full stack in a container (the real Gateway, accounts service, message bus and core) with a read token and a full token; no action that goes through `destroy` was run there. The catalogue of this release was built from the published archives, with `mcp` at `v0.2.0` in the core tier. The install check passed on all 12 legs on the first try (run 45583537065), and the promote job made it Latest.

## [0.5.192] - 2026-11-24

Components: unchanged from v0.5.191: CasaOS `v0.4.124`, CasaOS-AppManagement `v0.4.123`, CasaOS-Gateway `v0.4.40`, CasaOS-UserService `v0.4.39`, CasaOS-LocalStorage `v0.4.69`, CasaOS-UI `v0.4.226`, module `mcp` `v0.1.0`, module `virt` `v0.2.6`, module `vuln-scan` `v0.1.3`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **The `mcp` module is in the core tier.** It is maintained here like `virt` and `vuln-scan`, and the Modules page no longer presents it as a community module. v0.5.191 listed it in the community tier and stayed a pre-release; this release is the one boxes are offered.

### Proof

The module was tried on a real box by its maintainer before this release. The catalogue was built from the published archives of the three modules, with `mcp` at `v0.1.0` in the core tier. The install check of this release passed on all 12 legs on the first try (run 45505321694), and the promote job made it Latest.

## [0.5.191] - 2026-11-24

Components: CasaOS-Gateway `v0.4.40`, CasaOS-UserService `v0.4.39`, CasaOS-UI `v0.4.226`, new module `mcp` `v0.1.0`. Unchanged from v0.5.190: CasaOS `v0.4.124`, CasaOS-AppManagement `v0.4.123`, CasaOS-LocalStorage `v0.4.69`, module `virt` `v0.2.6`, module `vuln-scan` `v0.1.3`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

This release is published as a pre-release: the module has run on a stack in a container, not yet on a real box.

### Added

- **An AI assistant can read and manage the box, as an optional module.** The module `mcp` (Modules page, or `casaos module install mcp`, community tier) serves an MCP endpoint behind the Gateway. An assistant running on a computer of the same network connects to it with a token the owner creates, and gets five tools: it searches the box's actions, reads how one is called, then runs it through `read`, `change` or `destroy`, so that an assistant can ask before the last. Every call is made as the owner's account, through the Gateway. Each action of the box's API carries a class in the module (`read`, `secret`, `change`, `danger`, `never`), and an action without a class is not offered: 186 actions are classed today, those of the apps, the backups, the virtual machines and part of the storage; the older routes of the system, the drives, the shares, the accounts and Files are not offered yet. Passwords, two-factor settings and the creation or deletion of accounts are never offered. One line per call is kept in `/var/log/casaos/mcp-calls.log`, without any value ([ReCasaOS/ReCasaOS-MCP#1](https://github.com/ReCasaOS/ReCasaOS-MCP/pull/1)).
- **Two levels of token.** *Read only* runs the actions that read and answer with no secret. *Everything* also reads what can carry a secret, changes and deletes: such a token has the owner's full power over the box, and the window says so when it is chosen.
- **An *AI access* card for the owner**, shown when the module is installed: the tokens with their level and last use, a token revoked after a confirmation, a new token shown once with the command to give the assistant. The address in that command is the box's own on the local network ([ReCasaOS/CasaOS-UI#235](https://github.com/ReCasaOS/CasaOS-UI/pull/235)).
- The Gateway lets the module's endpoint through, which checks its own token ([ReCasaOS/CasaOS-Gateway#16](https://github.com/ReCasaOS/CasaOS-Gateway/pull/16)), and the accounts service hands the box's own services a five-minute access token for an account ([ReCasaOS/CasaOS-UserService#16](https://github.com/ReCasaOS/CasaOS-UserService/pull/16)).

Limits: the assistant must run on a computer of the same network as the box; a Gateway whose main port serves HTTPS only, or that is bound to one address, is not supported by the module yet; uploads, downloads, streams and consoles are not offered.

### Proof

CI passed on the four pull requests; the module's, the accounts service's and the Gateway's tests also pass on Linux with the race detector. On a stack in a container (the real Gateway, accounts service, message bus and core, the module built from its branch) the owner created and revoked tokens, a real MCP client connected over the local network with a read token and with a full one, saw only the three reading tools with the first, ran a read and a change, and a revoked token was refused at once; the journal held one line per call and no token, value or secret. The card was seen in a browser on the mock. Not seen yet: the module installed by `casaos module install` on a real box, an app installed and removed through an assistant, whether an assistant asks before `destroy`, and the actions of app management, storage and virtual machines, which were not in that stack. The release runs of the four components passed on their tags.

## [0.5.190] - 2026-11-24

Components: CasaOS-UI `v0.4.225`, module `vuln-scan` `v0.1.3`. Unchanged from v0.5.189: CasaOS `v0.4.124`, CasaOS-AppManagement `v0.4.123`, CasaOS-Gateway `v0.4.39`, CasaOS-UserService `v0.4.38`, CasaOS-LocalStorage `v0.4.69`, module `virt` `v0.2.6`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **A scan no longer freezes the vulnerability scan module.** The scan and the module's API shared one 512 MB memory cap. A scan of a large image went over it, the module stopped answering for as long as the scan crawled (50 minutes on a real box), and the dashboard left out its Security card. Trivy now runs in a systemd scope of its own, capped at 1.5 GB, with the same low CPU and I/O priority; the API keeps its 512 MB ([ReCasaOS/ReCasaOS-VulnScan#4](https://github.com/ReCasaOS/ReCasaOS-VulnScan/pull/4)).
- **The Security card comes back by itself.** A module that does not answer within 15 s is asked again a minute later, the card keeping its place, instead of being taken for absent until the page is reloaded ([ReCasaOS/CasaOS-UI#234](https://github.com/ReCasaOS/CasaOS-UI/pull/234)).

### Proof

CI passed on ReCasaOS-VulnScan#4, with a new test of the scope's command line, and on CasaOS-UI#234, with new tests of the probe (true, false on 404, null with no answer, a bounded wait) and of the card asked for again at its saved place. The freeze was seen on a real box (memory pressure at 85 % full, the status route pending); after a restart of the module the card came back. On that box `systemd-run --scope` gave a command its own cgroup and kept the service's nice 19 and idle I/O class. A full scan under the new scope has not been watched on a real box yet. The release runs of both components passed on their tags. The install check of this release passed on all 12 legs on the first try (run 45499238798), and the promote job made it Latest.

## [0.5.189] - 2026-11-24

Components: CasaOS `v0.4.124`, CasaOS-UI `v0.4.224`. Unchanged from v0.5.188: CasaOS-AppManagement `v0.4.123`, CasaOS-Gateway `v0.4.39`, CasaOS-UserService `v0.4.38`, CasaOS-LocalStorage `v0.4.69`, module `virt` `v0.2.6`, module `vuln-scan` `v0.1.2`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **An update channel: releases, or pre-releases too.** Settings > Updates > *Update channel*. With *Pre-releases too*, the Update button also offers a pre-release newer than the last release, and installs it by its own tag; once a release is newer, the release is offered again. The night's automatic update still installs releases only, whatever the channel. A box going back to *Releases* keeps the version it runs until a newer release comes ([ReCasaOS/CasaOS#186](https://github.com/ReCasaOS/CasaOS/pull/186), [ReCasaOS/CasaOS-UI#233](https://github.com/ReCasaOS/CasaOS-UI/pull/233)).

### Proof

CI passed on CasaOS#186, with new tests of the channel (release until chosen, back to release, an unknown or unreadable channel), of the pre-release offered (the newest one newer than the last release, drafts left out, the release offered again once newer, a feed set in config unchanged) and of the routes behind the token, and on CasaOS-UI#233, with new tests of the row and of saving the channel. Not looked at in a browser, nor tried on a real box: the first pre-release offered this way will be the proof. The release runs of both components passed on their tags. The install check of this release passed on all 12 legs on the first try (run 45475179625), and the promote job made it Latest.

## [0.5.188] - 2026-11-24

Components: CasaOS `v0.4.123`, CasaOS-UI `v0.4.223`. Unchanged from v0.5.187: CasaOS-AppManagement `v0.4.123`, CasaOS-Gateway `v0.4.39`, CasaOS-UserService `v0.4.38`, CasaOS-LocalStorage `v0.4.69`, module `virt` `v0.2.6`, module `vuln-scan` `v0.1.2`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

All for the owner's account, in Files ([ReCasaOS/CasaOS#184](https://github.com/ReCasaOS/CasaOS/issues/184)):

- **Search by name.** A search field in Files' header (Ctrl+K goes to it): Enter searches the folder shown and below, *Search everywhere* every folder Files can show. Names only, links not followed, at most 200 results; network shares, cloud drives and the system's own folders are not walked into from outside ([ReCasaOS/CasaOS#185](https://github.com/ReCasaOS/CasaOS/pull/185), [ReCasaOS/CasaOS-UI#231](https://github.com/ReCasaOS/CasaOS-UI/pull/231)).
- **A path typed or copied.** A pencil beside the path turns it into a field to type or paste a path (Enter opens it), and a button copies the folder shown ([ReCasaOS/CasaOS-UI#230](https://github.com/ReCasaOS/CasaOS-UI/pull/230)).
- **The room left.** The free and total space of the drive the folder is on, beside the item count, and the size of the Trash beside its entry (#230).
- **Type badges.** The extension (PDF, ZIP, MD…) on a file's icon, except over an image's thumbnail (#230).
- **Drives with their room, external sources apart.** A bar under each internal and USB drive in the sidebar, and an *External* heading before USB devices, network shares and cloud accounts ([ReCasaOS/CasaOS-UI#232](https://github.com/ReCasaOS/CasaOS-UI/pull/232)).

### Proof

CI passed on CasaOS#185, with new tests of the search (names, case, a link not walked through, each limit, network mounts and overlays read from the mount table, a search held to the roots as the listing is, from `/` and from inside a root, paths outside refused), and on CasaOS-UI#230, #231 and #232, with new tests of the path typed, the copy, the room left, the trash size, the badges, the search and the drives' bars. An independent review of the search route found nothing that reveals names past what Files may list; its two points before a release (a network mount that stops answering, container layers filling the budget) were fixed before the merge. Not looked at in a browser, nor tried on a real box. The release runs of both components passed on their tags. The install check of this release passed on all 12 legs on the first try (run 45467972917), and the promote job made it Latest.

## [0.5.187] - 2026-11-24

Components: CasaOS-UI `v0.4.222`. Unchanged from v0.5.186: CasaOS `v0.4.122`, CasaOS-AppManagement `v0.4.123`, CasaOS-Gateway `v0.4.39`, CasaOS-UserService `v0.4.38`, CasaOS-LocalStorage `v0.4.69`, module `virt` `v0.2.6`, module `vuln-scan` `v0.1.2`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **The new dashboard shows the version an app runs on a desktop too.** It came after "Running" and the memory, and the tiles are narrow enough on a desktop that it was always cut off. It now has its own line under them, smaller; a long one is cut there and shown whole on hover ([ReCasaOS/CasaOS#179](https://github.com/ReCasaOS/CasaOS/issues/179), [ReCasaOS/CasaOS-UI#229](https://github.com/ReCasaOS/CasaOS-UI/pull/229)).

### Proof

CI passed on CasaOS-UI#229, with the card's test now checking the version is on its own line and whole on hover. Not looked at in a browser, nor tried on a real box. The release run of CasaOS-UI passed on its tag. The install check of this release passed on all 12 legs on the first try (run 45444518651), and the promote job made it Latest.

## [0.5.186] - 2026-11-24

Components: CasaOS-AppManagement `v0.4.123`. Unchanged from v0.5.185: CasaOS `v0.4.122`, CasaOS-Gateway `v0.4.39`, CasaOS-UserService `v0.4.38`, CasaOS-LocalStorage `v0.4.69`, CasaOS-UI `v0.4.221`, module `virt` `v0.2.6`, module `vuln-scan` `v0.1.2`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **Docker cleanup counts only the old app versions it can free.** An old version a container still uses (an app whose container was not recreated after its update, or a leftover stopped container) cannot be removed, and *Free up* left it while the count kept saying it was there. It is no longer counted, and a removal Docker refuses is written in the log with its reason ([ReCasaOS/CasaOS#167](https://github.com/ReCasaOS/CasaOS/issues/167), [ReCasaOS/CasaOS-AppManagement#85](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/85)).

### Proof

CI passed on CasaOS-AppManagement#85, with a new test that failed before the fix: an old version a container uses is neither counted nor asked to be removed, one whose containers the daemon did not count is still removed. Not reproduced on a real box (one at hand had 61 old versions, none held by a container); the reporter showed his: a Redis container of another app still running the image its tag had moved from. The release run of CasaOS-AppManagement passed on its tag. The install check of this release passed on all 12 legs on the first try (run 45426266575), and the promote job made it Latest.

## [0.5.185] - 2026-11-24

Components: CasaOS-UI `v0.4.221`. Unchanged from v0.5.184: CasaOS `v0.4.122`, CasaOS-AppManagement `v0.4.122`, CasaOS-Gateway `v0.4.39`, CasaOS-UserService `v0.4.38`, CasaOS-LocalStorage `v0.4.69`, module `virt` `v0.2.6`, module `vuln-scan` `v0.1.2`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **The app sort menu looks like the filters beside it.** It was the browser's own list box; it is now a round chip with a sort icon and the order chosen, opening the dashboard's menu with a check on that order ([ReCasaOS/CasaOS#183](https://github.com/ReCasaOS/CasaOS/issues/183), [ReCasaOS/CasaOS-UI#228](https://github.com/ReCasaOS/CasaOS-UI/pull/228)).

### Proof

CI passed on CasaOS-UI#228; only the menu's template and style changed, the orders and their tests are the same. Not looked at in a browser, nor tried on a real box. The release run of CasaOS-UI passed on its tag. The install check of this release passed on all 12 legs on the first try (run 45419964245), and the promote job made it Latest.

## [0.5.184] - 2026-11-24

Components: CasaOS-UI `v0.4.220`. Unchanged from v0.5.183: CasaOS `v0.4.122`, CasaOS-AppManagement `v0.4.122`, CasaOS-Gateway `v0.4.39`, CasaOS-UserService `v0.4.38`, CasaOS-LocalStorage `v0.4.69`, module `virt` `v0.2.6`, module `vuln-scan` `v0.1.2`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **The order you give your apps is kept.** Each save of the order forgot the apps the dashboard did not show at that moment, and a page load saves it a few times: a card joining (Logs, Security, Fleet, Virtual Machines), or the list read right after an update, before every app is back. An app missing from one such save lost its place and came back at the end, so the arrangement looked reset after updates. Every app now keeps its saved place. An order already lost has to be arranged once more ([ReCasaOS/CasaOS#183](https://github.com/ReCasaOS/CasaOS/issues/183), [ReCasaOS/CasaOS-UI#227](https://github.com/ReCasaOS/CasaOS-UI/pull/227)).

### Proof

CI passed on CasaOS-UI#227, with two new tests that failed before the fix: a save from a list lacking saved apps keeps them at their place, and a list read before the apps are back does not lose their order. A real box's user-service log showed the cause on a plain reload: four saves of the order within a second, one without the Logs and Security cards. The fix has not been tried on a real box. The release run of CasaOS-UI passed on its tag. The install check of this release passed on all 12 legs on the first try (run 45417354753), and the promote job made it Latest.

## [0.5.183] - 2026-11-24

Components: CasaOS-UI `v0.4.219`. Unchanged from v0.5.182: CasaOS `v0.4.122`, CasaOS-AppManagement `v0.4.122`, CasaOS-Gateway `v0.4.39`, CasaOS-UserService `v0.4.38`, CasaOS-LocalStorage `v0.4.69`, module `virt` `v0.2.6`, module `vuln-scan` `v0.1.2`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **The new dashboard's apps can be sorted.** A *Sort by* menu next to the All / Running / Stopped / Updates filters: *Custom order* (the order you drag, still the default), *Name* A to Z or Z to A, *Memory used* (largest first), *Running first*. It works with the filters, and the browser remembers the choice. Apps are dragged in the custom order only, so a sorted view never changes the saved order. The classic dashboard is unchanged ([ReCasaOS/CasaOS#183](https://github.com/ReCasaOS/CasaOS/issues/183), [ReCasaOS/CasaOS-UI#226](https://github.com/ReCasaOS/CasaOS-UI/pull/226)).

### Proof

CI passed on CasaOS-UI#226, with new tests of each order, ties kept in the custom order, the remembered choice (and a browser refusing its storage), a sorted grid combined with a filter, and a drag of a sorted grid saving nothing. Not looked at in a browser, nor tried on a real box. The release run of CasaOS-UI passed on its tag. The install check of this release passed on all 12 legs on the first try (run 45414689501), and the promote job made it Latest.

## [0.5.182] - 2026-11-24

Components: CasaOS `v0.4.122`. Unchanged from v0.5.181: CasaOS-AppManagement `v0.4.122`, CasaOS-Gateway `v0.4.39`, CasaOS-UserService `v0.4.38`, CasaOS-LocalStorage `v0.4.69`, CasaOS-UI `v0.4.218`, module `virt` `v0.2.6`, module `vuln-scan` `v0.1.2`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **The footer shows ReCasaOS's releases until you choose otherwise.** A box whose owner never saved Settings > *Footer news* shows the headlines of https://github.com/ReCasaOS/CasaOS-Install/releases.atom, read every 30 minutes. Turning it off, or changing the feeds, is kept as chosen ([ReCasaOS/CasaOS#180](https://github.com/ReCasaOS/CasaOS/issues/180), [ReCasaOS/CasaOS#182](https://github.com/ReCasaOS/CasaOS/pull/182)).

### Proof

CI passed on CasaOS#182, with a new test: a box with no settings reads the releases feed, a saved "off" is kept over it, and a settings file that cannot be read stays off. Not tried on a real box. The release run of CasaOS passed on its tag. The install check of this release passed on all 12 legs on the first try (run 45411010566), and the promote job made it Latest.

## [0.5.181] - 2026-11-24

Components: CasaOS `v0.4.121`, CasaOS-UI `v0.4.218`. Unchanged from v0.5.180: CasaOS-AppManagement `v0.4.122`, CasaOS-Gateway `v0.4.39`, CasaOS-UserService `v0.4.38`, CasaOS-LocalStorage `v0.4.69`, module `virt` `v0.2.6`, module `vuln-scan` `v0.1.2`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **Headlines of your own RSS or Atom feeds in the dashboard's footer.** Settings > *Footer news*: a switch, off by default, and up to ten feeds, one address per line. The footer shows one headline at a time, the next every few seconds, paused while pointed at; a click opens it in a new tab. The box reads the feeds every 30 minutes, from the Internet only: a feed served by the box itself or its own network is refused, and the settings say why a feed could not be read. For the owner's account only ([ReCasaOS/CasaOS#180](https://github.com/ReCasaOS/CasaOS/issues/180), [ReCasaOS/CasaOS#181](https://github.com/ReCasaOS/CasaOS/pull/181), [ReCasaOS/CasaOS-UI#225](https://github.com/ReCasaOS/CasaOS-UI/pull/225)).

### Proof

CI passed on CasaOS#181, with new tests of the feeds (RSS 2.0, RSS 1.0 and Atom, a Latin-1 feed, relative links, links that must be dropped, the addresses refused, a redirect toward a refused address, nothing read while off, the cache and a failed refresh keeping its headlines, refused settings writing nothing), and on CasaOS-UI#225, with new tests of the footer and the settings. The footer and the settings were checked in a browser on the classic mock dashboard; the new dashboard's footer is the same bar, not looked at there. Not tried on a real box. The release runs of both components passed on their tags. The install check of this release passed on all 12 legs on the first try (run 45404860910), and the promote job made it Latest.

## [0.5.180] - 2026-11-24

Components: CasaOS-AppManagement `v0.4.122`, CasaOS-UI `v0.4.217`. Unchanged from v0.5.179: CasaOS `v0.4.120`, CasaOS-Gateway `v0.4.39`, CasaOS-UserService `v0.4.38`, CasaOS-LocalStorage `v0.4.69`, module `virt` `v0.2.6`, module `vuln-scan` `v0.1.2`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **Each app card says the version the app runs, and links its release notes.** The version is read from the image (its `org.opencontainers.image.version` label, else its tag unless that is `latest`): under the name on the classic card, after Running on the new dashboard. When the image names a GitHub repository as its source, the card's menu has *Release notes*, which opens that repository's releases page. Apps installed from a compose file only; nothing changes for loose containers ([ReCasaOS/CasaOS#179](https://github.com/ReCasaOS/CasaOS/issues/179), [ReCasaOS/CasaOS-AppManagement#84](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/84), [ReCasaOS/CasaOS-UI#224](https://github.com/ReCasaOS/CasaOS-UI/pull/224)).

### Proof

CI passed on CasaOS-AppManagement#84, with a new test of the version and the link (label over tag, `latest`, digests, a registry with a port, and sources that must give no link: http, another host, a lookalike host, `javascript:`), and on CasaOS-UI#224, with new card tests. The card and its menu were checked in a browser on a mock dashboard; the new dashboard's card by its unit test only. Not tried on a real box. The release runs of both components passed on their tags. The install check of this release passed on all 12 legs on the first try (run 45388491978), and the promote job made it Latest.

## [0.5.179] - 2026-11-24

Components: CasaOS-UI `v0.4.216`, module `vuln-scan` `v0.1.2`. Unchanged from v0.5.178: CasaOS `v0.4.120`, CasaOS-AppManagement `v0.4.121`, CasaOS-Gateway `v0.4.39`, CasaOS-UserService `v0.4.38`, CasaOS-LocalStorage `v0.4.69`, module `virt` `v0.2.6`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **The vulnerability scan follows the apps.** The module scanned at night, after its install and on demand: an app that was just updated kept the results of the image it no longer ran until 05:30, an app just installed had none, and a removed one stayed in the list. The module now scans when the images the apps run are no longer those of its last scan. A restart of an app, or a container made by hand, starts nothing ([ReCasaOS/ReCasaOS-VulnScan#3](https://github.com/ReCasaOS/ReCasaOS-VulnScan/pull/3)).
- **The Security card and the red badge follow too.** After an app is installed, updated, changed or removed, the dashboard reads the scans at once, and again when the scan that follows has ended; it read them once in five minutes at most ([ReCasaOS/CasaOS-UI#223](https://github.com/ReCasaOS/CasaOS-UI/pull/223)).

### Proof

CI passed on the two pull requests, and the release runs of both tags. Not seen on a real machine or in a browser: both changes are covered by their tests only.

## [0.5.178] - 2026-11-24

Components: CasaOS-UI `v0.4.215`, module `vuln-scan` `v0.1.1`. Unchanged from v0.5.177: CasaOS `v0.4.120`, CasaOS-AppManagement `v0.4.121`, CasaOS-Gateway `v0.4.39`, CasaOS-UserService `v0.4.38`, CasaOS-LocalStorage `v0.4.69`, module `virt` `v0.2.6`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **A Security card for the vulnerability scan.** Where the module `vuln-scan` is installed, the dashboard has a Security card, for the administrator. Its window says where the scan stands, can start one, and lists each app with what was found, the apps an update would fix first; a line opens the vulnerabilities of that app. The card comes as soon as the module is installed, without a reload ([ReCasaOS/CasaOS-UI#222](https://github.com/ReCasaOS/CasaOS-UI/pull/222)).

### Changed

- **The vulnerability scan module is in the `core` tier.** It is maintained by ReCasaOS and was proven on a real machine (v0.5.177); the Modules page said `community`.

### Fixed

- **The module scans right after its install.** A box that had just installed it had nothing to show until 05:30, and no way to the Scan now button, which sat in a window that only opens once a scan has run ([ReCasaOS/ReCasaOS-VulnScan#2](https://github.com/ReCasaOS/ReCasaOS-VulnScan/pull/2)).

### Proof

CI passed on the two pull requests, and the release runs of both tags. The card, its window and the vulnerabilities of an app opened from it were checked in a browser on a mock dashboard. Not seen: the window while a first scan runs and the card coming right after an install (tests only), and the module v0.1.1 on a real machine.

## [0.5.177] - 2026-11-24

Components: CasaOS `v0.4.120`, CasaOS-UI `v0.4.214`, new module `vuln-scan` `v0.1.0`. Unchanged from v0.5.176: CasaOS-AppManagement `v0.4.121`, CasaOS-Gateway `v0.4.39`, CasaOS-UserService `v0.4.38`, CasaOS-LocalStorage `v0.4.69`, module `virt` `v0.2.6`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **A vulnerability scan of the installed apps, as an optional module.** The module `vuln-scan` (Modules page, or `casaos module install vuln-scan`) checks the images of the installed apps every night against a vulnerability database, with a copy of Trivy that ships inside the module and is pinned by its SHA-256. An app's card shows a red badge only when the scan found a critical vulnerability that an update of the app fixes; the Security entry of the app's menu lists every critical and high vulnerability that has a fix, with the version that fixes it, and can start a scan. A new category of Settings › Alerts, on by default, sends the same news once. Only the administrator sees any of it. The module is in the `community` tier: it needs about 2 GB beside Docker's data for its database, and skips an image it has no room to read ([ReCasaOS/ReCasaOS-VulnScan#1](https://github.com/ReCasaOS/ReCasaOS-VulnScan/pull/1), [ReCasaOS/CasaOS#178](https://github.com/ReCasaOS/CasaOS/pull/178), [ReCasaOS/CasaOS-UI#221](https://github.com/ReCasaOS/CasaOS-UI/pull/221)).

### Proof

CI passed on the three pull requests. On a real machine (Ubuntu 22.04, amd64, ten apps, twenty images) running v0.5.176, `casaos module install vuln-scan` installed the published v0.1.0 from a catalogue built from its archives: the service started, its routes answered 401 without a token, and a scan of every image took seven minutes, skipped none, left 1.7 GB of database and an empty temporary folder, and named the one app that had both a critical vulnerability and an update offered. The alert and the badge need this release's core and dashboard and were not seen on that machine; the badge and the Security window were checked in a browser on a mock dashboard. Not tried: the nightly run, a Raspberry Pi, a remove.

## [0.5.176] - 2026-11-23

Components: CasaOS-UI `v0.4.213`. Unchanged from v0.5.175: CasaOS `v0.4.119`, CasaOS-AppManagement `v0.4.121`, CasaOS-Gateway `v0.4.39`, CasaOS-UserService `v0.4.38`, CasaOS-LocalStorage `v0.4.69`, module `virt` `v0.2.6`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **The dashboard is fully translated into Brazilian Portuguese.** Every text of the dashboard now has a pt_BR translation, where only about one in ten had one, and the existing ones were reviewed. Contributed by @kendikaku ([ReCasaOS/CasaOS-UI#220](https://github.com/ReCasaOS/CasaOS-UI/pull/220)).

### Proof

The pt_BR file has exactly the keys of the English one, none dropped, and keeps every `{placeholder}` and the `@` and `|` signs vue-i18n reads. Not seen in a browser. The release run of CasaOS-UI passed on its tag. The first tag run of this release stopped before publishing anything, because `CASAOS_RELEASE_TAG` had not been bumped (fixed by #311). The install check of this release then passed on all 12 legs on the first try (run 45250310084), and the promote job made it Latest.

## [0.5.175] - 2026-11-23

Components: CasaOS-LocalStorage `v0.4.69`, CasaOS-UI `v0.4.212`. Unchanged from v0.5.174: CasaOS `v0.4.119`, CasaOS-AppManagement `v0.4.121`, CasaOS-Gateway `v0.4.39`, CasaOS-UserService `v0.4.38`, module `virt` `v0.2.6`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **`/DATA` is readable by every user again.** The merged `/DATA` was mounted without `allow_other`, so on boxes whose mergerfs is older than 2.35 (Ubuntu 24.04 ships 2.33.5) only root could read it, and containers running as another user (PUID 1000, for example) got `Permission denied` after an upgrade from CasaOS v0.4.15. It is mounted with `defaults,allow_other,use_ino` again, as in CasaOS v0.4.15 ([ReCasaOS/CasaOS#175](https://github.com/ReCasaOS/CasaOS/issues/175), [ReCasaOS/CasaOS-LocalStorage#36](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/36)).
- **The File Manager's Sort by menu opens over the list.** In list view the column headers covered the top of the menu. The Type column and sort choice are now translated in every language ([ReCasaOS/CasaOS#174](https://github.com/ReCasaOS/CasaOS/issues/174), [ReCasaOS/CasaOS-UI#219](https://github.com/ReCasaOS/CasaOS-UI/pull/219)).

### Proof

CI passed on CasaOS-LocalStorage#36, with a new test that the mergerfs mount keeps `allow_other`, `use_ino` and its `fsname`, and on CasaOS-UI#219. The menu was checked in a browser on a mock dashboard: without the fix the first choice sat under the list header, with it every choice is on top. The reporter of #175 mounted test branches by hand on Ubuntu 24.04.5 with mergerfs 2.33.5: with the old options neither a non-root user nor a container running as `1000:1000` could read them, with the new ones both could. A full upgrade to this release has not met a real box yet, and the menu has not been seen on one. The release runs of both components passed on their tags. The install check of this release passed on all 12 legs (run 45215726468), the DietPi leg on a rerun: on the first try the runner's own apt ran out its timeout while unpacking QEMU's packages, before the installer started (fixed by #308, whose run 45220532281 passed all 12 legs on this release). The release was promoted to Latest by hand while that rerun was going; the promote job confirmed it once the rerun passed.

## [0.5.174] - 2026-11-23

Components: CasaOS-UI `v0.4.211`. Unchanged from v0.5.173: CasaOS `v0.4.119`, CasaOS-AppManagement `v0.4.121`, CasaOS-Gateway `v0.4.39`, CasaOS-UserService `v0.4.38`, CasaOS-LocalStorage `v0.4.68`, module `virt` `v0.2.6`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **The File Manager sorts again.** In list view the Name, Type, Date modified and Size headers sort, and a second click reverses the order; the grid view gets a Sort by menu with the same choices. Folders stay first, names sort in natural order (`b2` before `b10`), and the choice is kept in the browser ([ReCasaOS/CasaOS#174](https://github.com/ReCasaOS/CasaOS/issues/174), [ReCasaOS/CasaOS-UI#218](https://github.com/ReCasaOS/CasaOS-UI/pull/218)).

### Proof

CI passed on CasaOS-UI#218, with new tests of the sort (folders first, natural name order, date, size and type both ways), and the sort was tried in a browser on a mock dashboard: grid view by name and by date modified, list view by size from its header. Not tried on a real box. The release run of CasaOS-UI passed on its tag. The install check of this release passed on all 12 legs (run 45140296793), the Armbian leg on a rerun: on the first try dl.armbian.com broke off the image download (curl error 92). The release was promoted to Latest by hand while that rerun was still downloading; the promote job confirmed it once the rerun passed.

## [0.5.173] - 2026-11-20

Components: CasaOS `v0.4.119`, CasaOS-AppManagement `v0.4.121`, CasaOS-UI `v0.4.210`. Unchanged from v0.5.172: CasaOS-Gateway `v0.4.39`, CasaOS-UserService `v0.4.38`, CasaOS-LocalStorage `v0.4.68`, module `virt` `v0.2.6`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

Published as a pre-release: what it adds to v0.5.172, and v0.5.170 to v0.5.172 themselves, have not met a real box yet.

### Added

- **Three more alerts, in two new categories of Settings › Alerts.** App updates: what the night's automatic updates did (the apps updated, and those whose update failed, each still running the version it had; a night that changed nothing says nothing), and the newer versions of images pinned to one, each told once, even across a restart. Cleanup: what the weekly cleanup freed, or why it failed. Both are on by default and can be turned off like the others ([ReCasaOS/CasaOS#170](https://github.com/ReCasaOS/CasaOS/issues/170), [ReCasaOS/CasaOS-AppManagement#83](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/83), [ReCasaOS/CasaOS#173](https://github.com/ReCasaOS/CasaOS/pull/173), [ReCasaOS/CasaOS-UI#217](https://github.com/ReCasaOS/CasaOS-UI/pull/217)).

### Proof

CI passed on the three pull requests: the events of AppManagement (a night that changed nothing says nothing, a newer version told once across restarts, the cleanup's result or failure), the alerts the core makes of them, and the two switches of Settings › Alerts. No alert has been sent from a real box yet: the release stays a pre-release. The release runs of the components passed on their tags. The install check of this release passed on all 12 legs at once (run 44807722488); `release/PRERELEASE` kept it a pre-release.

## [0.5.172] - 2026-11-20

Components: CasaOS-UI `v0.4.209`. Unchanged from v0.5.171: CasaOS `v0.4.118`, CasaOS-AppManagement `v0.4.120`, CasaOS-Gateway `v0.4.39`, CasaOS-UserService `v0.4.38`, CasaOS-LocalStorage `v0.4.68`, module `virt` `v0.2.6`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

Published as a pre-release: what it adds to v0.5.171, and v0.5.170 and v0.5.171 themselves, have not met a real box yet.

### Added

- **An account's network shares, from Accounts.** Each account other than the owner has a section Network shares. Give network access makes the share account of the same name, with a password of its own (network shares cannot use the sign-in password); then the network password can be changed, the access removed, the account's network folders set, and its folders in Files opened on the network: they are ticked in the network folders window, each read-only or read-write as in Files, to review before saving. A folder already shared keeps its other accounts; a folder shared for the first time is shared with this account alone. A name a network account cannot take is said ([ReCasaOS/CasaOS#168](https://github.com/ReCasaOS/CasaOS/issues/168), [ReCasaOS/CasaOS-UI#216](https://github.com/ReCasaOS/CasaOS-UI/pull/216)).

### Proof

CI passed on the pull request; the Accounts screen and the network folders window are covered by their specs. Nothing of it has met a real box yet: the release stays a pre-release. The release run of CasaOS-UI passed on its tag. The install check of this release passed on all 12 legs at once (run 44800818044); `release/PRERELEASE` kept it a pre-release.

## [0.5.171] - 2026-11-20

Components: CasaOS `v0.4.118`, CasaOS-Gateway `v0.4.39`, CasaOS-UserService `v0.4.38`, CasaOS-UI `v0.4.208` (with CasaOS-Common `v0.4.35`). Unchanged from v0.5.170: CasaOS-AppManagement `v0.4.120`, CasaOS-LocalStorage `v0.4.68`, module `virt` `v0.2.6`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

Published as a pre-release: the folders of an account, and the container files of v0.5.170, have not met a real box yet.

### Added

- **An account can be given folders in Files, each to read or to read and write.** In Accounts, each account other than the owner has a section Folders in Files: add a folder with the folder picker, set it to Read or Read and write, take it away. An account given folders sees the Files app with those folders only; above them it sees only the way down to them. In a folder it may only read, nothing can be made, sent, pasted, renamed, moved or deleted. The drives, the shares, the transfer between devices and the trash stay the owner's: an account deletes for good. With no folder, Files stays closed, as before. The box confines every path of such an account to its folders: each read and change goes through the folder itself as the system opened it, so a folder swapped for a link out of it, by the account or by an app writing there, leads nowhere outside; a copy or a move waiting in the queue reads the account's folders again when it runs. A folder taken away applies within five seconds ([ReCasaOS/CasaOS#168](https://github.com/ReCasaOS/CasaOS/issues/168), [ReCasaOS/CasaOS#172](https://github.com/ReCasaOS/CasaOS/pull/172), [ReCasaOS/CasaOS-UserService#15](https://github.com/ReCasaOS/CasaOS-UserService/pull/15), [ReCasaOS/CasaOS-Gateway#15](https://github.com/ReCasaOS/CasaOS-Gateway/pull/15), [ReCasaOS/CasaOS-UI#215](https://github.com/ReCasaOS/CasaOS-UI/pull/215), [ReCasaOS/CasaOS-Common#15](https://github.com/ReCasaOS/CasaOS-Common/pull/15)).

### Proof

CI passed on the five pull requests. The confinement of an account is tested as root: every route of Files through the folder's root, on folders holding links out of them (relative and absolute) with no check before, a queued copy whose destination is swapped for a link, a device or a pipe in a folder, a folder taken away. On a real stack (Gateway, UserService and core, run in WSL) an account was checked through the Gateway: 45 checks passed, from no folder (nothing) to read-only and read-write folders, links to /etc and to other folders, downloads, archives, uploads, copies, the trash and Samba closed, the owner unchanged, and the folders taken away. The Files page was seen in a browser as such an account. Nothing of it has met a real box yet: the release stays a pre-release. The release runs of the components passed on their tags. The install check of this release passed on all 12 legs at once (run 44792680930); `release/PRERELEASE` kept it a pre-release.

## [0.5.170] - 2026-11-20

Components: CasaOS-AppManagement `v0.4.120`, CasaOS-UI `v0.4.207`. Unchanged from v0.5.169: CasaOS `v0.4.117`, CasaOS-Gateway `v0.4.38`, CasaOS-UserService `v0.4.37`, CasaOS-LocalStorage `v0.4.68`, module `virt` `v0.2.6`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

Published as a pre-release: the container files have not met a real box yet.

### Added

- **The files inside an app's container, in a Files tab.** Beside Terminal and Logs, and as a button per running container in the Containers tab, for the owner of the box: folders with their size, permissions, owner and date, a text file read, edited and saved in place, a file downloaded to the disk as it comes, files sent with their progress, a new folder or file, a deletion after a confirmation. The window says whether a folder is on a volume, kept when the app is updated, or in the container itself, lost then. The files are read from the box, so an image without a shell is browsed too, and nothing leaves the container: a link or `..` resolves inside it, no device or file of /proc and /sys is opened, a file bound in from the box is written in place, and a volume, or a folder holding one, is never deleted. Nothing is written while the app is updated, restored or removed. Needs Linux 5.6 or newer ([ReCasaOS/CasaOS#169](https://github.com/ReCasaOS/CasaOS/issues/169), [ReCasaOS/CasaOS-AppManagement#82](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/82), [ReCasaOS/CasaOS-UI#214](https://github.com/ReCasaOS/CasaOS-UI/pull/214)).

### Fixed

- **App icons in the Automatic app updates window.** An app whose icon does not load, or that has none, shows the dashboard's default icon instead of a broken image ([ReCasaOS/CasaOS-UI#213](https://github.com/ReCasaOS/CasaOS-UI/pull/213)).

### Proof

CI passed on both pull requests: reading (folders, modes and owners, links and `..` kept inside, device nodes, FIFOs and /proc never opened) and writing (owner of the folder, a replaced file keeping its mode, a name taken meanwhile left alone, a mount point or a folder holding one never removed, a file bound in written in place, the app held) are tested as root, the mounts made in another mount namespace as Docker makes them. Neither the window nor the routes have met a real container yet: the release stays a pre-release until they are tried on a box. The release runs of CasaOS-AppManagement `v0.4.120` and CasaOS-UI `v0.4.207` passed on their tags. The install check of this release passed on all 12 legs at once (run 44769721824); `release/PRERELEASE` kept it a pre-release.

## [0.5.169] - 2026-11-20

v0.5.168 was tagged but never published: its build stopped at once, since the release tag in `release/components.env` still named v0.5.167. This release is v0.5.168 with that tag set.

Components: CasaOS-AppManagement `v0.4.119`, CasaOS-UI `v0.4.205`. Unchanged from v0.5.167: CasaOS `v0.4.117`, CasaOS-Gateway `v0.4.38`, CasaOS-UserService `v0.4.37`, CasaOS-LocalStorage `v0.4.68`, module `virt` `v0.2.6`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **Newer versions of an image pinned to one are said.** An app pinned to a version, like `1.40.2`, never gets an update: the newer version is another tag. Once a day the box reads the tags the registry holds for every pinned image, once per repository, and keeps for each the highest bug-fix, minor and major version of the same flavour, as the registry spells them: only a trailing build number may differ, and an architecture, a distribution release or a CUDA or PHP version is never crossed. A prerelease is offered the release it leads to; prereleases are offered to nothing else. The card shows the next bug-fix or minor version as a badge, never a major version alone, and the Tag list in the app's settings offers every newer version, major ones included. Nothing is applied by itself. A registry that does not answer keeps what the last day found, and a repository with more than 50,000 tags is not concluded on ([ReCasaOS/CasaOS#167](https://github.com/ReCasaOS/CasaOS/issues/167), [ReCasaOS/CasaOS-AppManagement#81](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/81), [ReCasaOS/CasaOS-UI#212](https://github.com/ReCasaOS/CasaOS-UI/pull/212)).

### Proof

CI passed on both pull requests: reading the tags (as the registry spells them, only a trailing build number differing within a flavour, a prerelease offered its release, one read per repository, a failed registry keeping the last day, a list too long not concluded on) and the card and Tag list are tested. The badge was seen in a browser on the mock server; the reading ran against the real registries once on a development box before the review fixes, not since. The release runs of CasaOS-AppManagement `v0.4.119` and CasaOS-UI `v0.4.205` passed on their tags. The install check of this release passed on all 12 legs (run 44748873065): 11 at once, and amd64 with Docker preinstalled on a second try, after apt stalled while the machine was being prepared. The workflow made the release the latest one on 2026-11-20.

## [0.5.167] - 2026-11-20

Components: CasaOS-AppManagement `v0.4.118`, CasaOS-UI `v0.4.204`. Unchanged from v0.5.166: CasaOS `v0.4.117`, CasaOS-Gateway `v0.4.38`, CasaOS-UserService `v0.4.37`, CasaOS-LocalStorage `v0.4.68`, module `virt` `v0.2.6`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **Apps can update by themselves at night, app by app.** Settings has a new entry, Automatic app updates, with a switch per app, off for every app. Every night at two, on the box's clock, the apps turned on are updated one after another when they have an update, with the update button's own update. An update is applied only once it has been known for a few days, three unless the owner chooses otherwise, since an image published broken is usually replaced within a day or two. An app that does not start again is put back on the version it ran, and the alert of a failed update is raised; an app that fails two nights in a row is left alone until its switch is turned off and on again. The night waits while something runs on an app or an upgrade of the system is open, the box's own update waits for the night, and a night that cannot start within two hours is skipped. Apps built from a repository deploy by themselves already and are not offered ([ReCasaOS/CasaOS#167](https://github.com/ReCasaOS/CasaOS/issues/167), [ReCasaOS/CasaOS-AppManagement#80](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/80), [ReCasaOS/CasaOS-UI#211](https://github.com/ReCasaOS/CasaOS-UI/pull/211)).

### Fixed

- **A failed update puts the app back on the image it ran.** When an update kept its tag, `latest` pulled again for a newer build, putting the old compose file back started the app on the new image all the same, since the tag had moved. The image each service ran is now noted before the pull, and a failed update points the tag back at it, unless another app runs the new one. This holds for updates made by hand too.

### Proof

CI passed on both pull requests: the night's rules (off until turned on, the first night after, the wait, the window, two failures, apps that are gone or busy, no second night at once, the exclusion of "Update every app") and the rollback of a moved tag are tested. The window was seen in a browser on the mock server. No night has run on an installed box, and the rollback of a moved tag has only met a fake daemon. The release runs of CasaOS-AppManagement `v0.4.118` and CasaOS-UI `v0.4.204` passed on their tags. The install check of this release passed on all 12 legs (run 44733735942): 11 at once, and Armbian on a second try, after apt stalled while the machine was being prepared. The workflow made the release the latest one on 2026-11-20.

## [0.5.166] - 2026-11-20

Components: CasaOS-AppManagement `v0.4.117`, CasaOS-UI `v0.4.203`. Unchanged from v0.5.165: CasaOS `v0.4.117`, CasaOS-Gateway `v0.4.38`, CasaOS-UserService `v0.4.37`, CasaOS-LocalStorage `v0.4.68`, module `virt` `v0.2.6`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **The Docker cleanup can run by itself every week.** A switch at the bottom of the window, off by default, makes the box free the old app versions and the build cache on Sunday at four in the morning, on its own clock. Nothing else: images and volumes of no app are only ever deleted in the window, after a list. Turned on, the first run is the next Sunday, never at once. A run waits while something runs on an app or while an upgrade of the system is open, and a box that was off on Sunday runs when it is back ([ReCasaOS/CasaOS#167](https://github.com/ReCasaOS/CasaOS/issues/167), [ReCasaOS/CasaOS-AppManagement#79](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/79), [ReCasaOS/CasaOS-UI#210](https://github.com/ReCasaOS/CasaOS-UI/pull/210)).
- **The window lists the last cleanups.** What each one freed, whether the box made it by itself or it was done by hand, and why a run failed.

### Proof

CI passed on both pull requests: the weekly run frees the old versions and the build cache and nothing else, waits while the box is busy, and writes a failure once. The card was seen in a browser on the mock server. The weekly run has not met the Docker of an installed box. The release runs of CasaOS-AppManagement `v0.4.117` and CasaOS-UI `v0.4.203` passed on their tags. The install check of this release passed on all 12 legs (run 44719679771): 11 at once, and Ubuntu 24.04 on a second try, after apt stalled three times while the machine was being prepared. The workflow made the release the latest one on 2026-11-20.

## [0.5.165] - 2026-11-20

Components: CasaOS-AppManagement `v0.4.116`, CasaOS-UI `v0.4.202`. Unchanged from v0.5.164: CasaOS `v0.4.117`, CasaOS-Gateway `v0.4.38`, CasaOS-UserService `v0.4.37`, CasaOS-LocalStorage `v0.4.68`, module `virt` `v0.2.6`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **The Docker cleanup lists the folders of apps that are gone.** An install that failed, or an app whose containers were removed by hand, leaves a folder among the apps with no container to go with it. Such an app is not on the dashboard, and its folder kept its images and volumes out of the cleanup for ever. The window now lists these folders first, with nothing ticked, and moves the ones chosen to `apps-removed`, beside the folder of the apps. Moved, not deleted: a folder holds the compose file of the app. The list is shown when an app cannot be read too, since such a folder is the usual reason ([ReCasaOS/CasaOS-AppManagement#77](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/77), [ReCasaOS/CasaOS-UI#209](https://github.com/ReCasaOS/CasaOS-UI/pull/209)).

### Fixed

- **An image name Docker cannot read no longer stops the Docker cleanup.** On a real box an app named its image `ghcr.io/mckaywrigley/chatbot-ui@undefined`, and the window offered nothing. No image was ever pulled under such a name, so it holds nothing back any more; every image of its repository is kept ([ReCasaOS/CasaOS-AppManagement#78](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/78)).

### Proof

CI passed on the three pull requests, with the back end's tests run against Docker: a folder with no container is listed and moved aside, the folder of an app that has one is refused, and an unreadable image name holds nothing. The new row was seen in a browser on the mock server. Not tried on the box that showed the faults. The release runs of CasaOS-AppManagement `v0.4.116` and CasaOS-UI `v0.4.202` passed on their tags. The install check of this release passed on all 12 legs (run 44705737828), and the workflow made the release the latest one on 2026-11-20.

## [0.5.164] - 2026-11-20

Components: CasaOS-AppManagement `v0.4.115`, CasaOS-UI `v0.4.201`. Unchanged from v0.5.163: CasaOS `v0.4.117`, CasaOS-Gateway `v0.4.38`, CasaOS-UserService `v0.4.37`, CasaOS-LocalStorage `v0.4.68`, module `virt` `v0.2.6`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **The Docker cleanup no longer stops on a compose file that Docker Compose would refuse.** On a real box the window said it could not read what an app needs, and offered nothing: the folder of an app that was gone still held a compose file whose service set both `network_mode` and `networks`. Such a file still says which images and volumes are the app's, and the cleanup now reads them from it. A file that does not parse still holds the cleanup, naming the app ([ReCasaOS/CasaOS-AppManagement#76](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/76)).
- **The build cache can be freed when an app cannot be read.** It holds the data of no app; its button was greyed out with the rest ([ReCasaOS/CasaOS-UI#208](https://github.com/ReCasaOS/CasaOS-UI/pull/208)).

### Changed

- **The folder sync window says what an account reaches.** A backup destination added with a folder only reaches inside that folder, so a sync task on it only showed the backup files. The window now says so under the list of accounts, and that adding the same account again with its folder left empty reaches the rest ([ReCasaOS/CasaOS#153](https://github.com/ReCasaOS/CasaOS/issues/153), [ReCasaOS/CasaOS-UI#204](https://github.com/ReCasaOS/CasaOS-UI/pull/204)).

### Proof

CI passed on the three pull requests; a test loads a compose file with `network_mode` and `networks` and reads its image and its volume. The fix was not yet tried on the box that showed the fault. The release runs of CasaOS-AppManagement `v0.4.115` and CasaOS-UI `v0.4.201` passed on their tags. The install check of this release passed on all 12 legs (run 44699819717), and the workflow made the release the latest one on 2026-11-20.

## [0.5.163] - 2026-11-19

Components: CasaOS-AppManagement `v0.4.114`, CasaOS-UI `v0.4.200`. Unchanged from v0.5.162: CasaOS `v0.4.117`, CasaOS-Gateway `v0.4.38`, CasaOS-UserService `v0.4.37`, CasaOS-LocalStorage `v0.4.68`, module `virt` `v0.2.6`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **Docker cleanup, in the settings.** A new window lists what apps left behind on the disk and frees it, one row at a time: the old versions an update replaced, the build cache, the images no container uses, and the volumes no container uses. Images and volumes are judged against the installed apps, not against what runs: a stopped app, or one between the two halves of an update, keeps its images and its data. Images open ticked, since an app that needs one again downloads it. Volumes open with nothing ticked, each with the app that made it, its size and its date, and the question before a deletion names them. What Docker refuses is listed with its reason. Only the owner sees the window ([ReCasaOS/CasaOS#167](https://github.com/ReCasaOS/CasaOS/issues/167), [ReCasaOS/CasaOS-AppManagement#75](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/75), [ReCasaOS/CasaOS-UI#207](https://github.com/ReCasaOS/CasaOS-UI/pull/207)).

### Changed

- **Nothing is deleted while something runs on an app.** During an install, an update, a backup, a restore, a folder sync or a move of Docker's data, the window offers nothing and says why. The same when the compose file of an app cannot be read, which it names. While a cleanup deletes, no install or update starts.
- **The old app versions leave alone an image an app pins by its digest.** "Free up" in the Storage widget and in the new window removes each old version by itself, never forced, and skips an image an installed app names by digest.

### Proof

CI passed on both pull requests, with the back end's tests run against Docker. The window was driven in a browser on the mock server: the review of volumes, the question, a refused volume. No deletion was run against the Docker of an installed box. Not in this release, from the request: a schedule, a run history, stopped containers of no app, unused networks. The release runs of CasaOS-AppManagement `v0.4.114` and CasaOS-UI `v0.4.200` passed on their tags. The install check of this release passed on all 12 legs (run 44621273737): 11 at once, and Ubuntu 26.04 on a second try, after archive.ubuntu.com answered 520 during the first. The workflow made the release the latest one on 2026-11-19.

## [0.5.162] - 2026-11-19

Components: CasaOS-AppManagement `v0.4.113`, CasaOS-UI `v0.4.199`. Unchanged from v0.5.161: CasaOS `v0.4.117`, CasaOS-Gateway `v0.4.38`, CasaOS-UserService `v0.4.37`, CasaOS-LocalStorage `v0.4.68`, module `virt` `v0.2.6`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **The dashboard says when an app runs but its health check fails.** An app whose database stopped answering looked like one in good shape. The card of a running app now reads "Unhealthy" when one of its containers fails its Docker health check, and "Starting up" while a check has not passed yet. An app with no health check shows nothing more than before ([ReCasaOS/CasaOS#166](https://github.com/ReCasaOS/CasaOS/issues/166), [ReCasaOS/CasaOS-AppManagement#74](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/74), [ReCasaOS/CasaOS-UI#206](https://github.com/ReCasaOS/CasaOS-UI/pull/206)).
- **The Health chip of a container opens its check.** In the Containers tab of an app, the chip shows the command Docker runs, how often, and the last five runs with what they printed. Two buttons lead to the Compose tab, where a check is edited, and to the container's logs. The command and its output are shown to the owner only.

### Proof

CI passed on both pull requests. The card was seen in a browser on the mock server; the Containers tab was not, and is covered by component tests. The shape of a check was read from a real Docker daemon; the new route was not tried on an installed box. The release runs of CasaOS-AppManagement `v0.4.113` and CasaOS-UI `v0.4.199` passed on their tags. The install check of this release passed on all 12 legs (run 44535021646), and the workflow made the release the latest one on 2026-11-19.

## [0.5.161] - 2026-11-18

Components: CasaOS-UI `v0.4.198`. Unchanged from v0.5.160: CasaOS `v0.4.117`, CasaOS-Gateway `v0.4.38`, CasaOS-AppManagement `v0.4.112`, CasaOS-UserService `v0.4.37`, CasaOS-LocalStorage `v0.4.68`, module `virt` `v0.2.6`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **Featured apps no longer slide on their own.** The row at the top of the app store moved by itself, with no way to stop it. It now stays still, and the arrows move it as before ([ReCasaOS/CasaOS#163](https://github.com/ReCasaOS/CasaOS/issues/163), [ReCasaOS/CasaOS-UI#205](https://github.com/ReCasaOS/CasaOS-UI/pull/205)).
- **The installer says when Docker cannot work on the system's root.** On a system whose root is itself an overlay (FriendlyElec images for the NanoPi R5S), Docker cannot unpack images and apps fail to install. The installer now prints a notice with the two ways out, and goes on ([#277](https://github.com/ReCasaOS/CasaOS-Install/pull/277)).

### Proof

CI passed on both pull requests; the installer's test covers an overlay and an ext4 root. The featured row was not seen in a browser, and the notice was not tried on a box with an overlay root. The release run of CasaOS-UI `v0.4.198` passed on its tag. The install check of this release passed on all 12 legs (run 44212153164), and the workflow made the release the latest one on 2026-11-18.

## [0.5.160] - 2026-11-16

Components: CasaOS `v0.4.117`. Unchanged from v0.5.159: CasaOS-Gateway `v0.4.38`, CasaOS-AppManagement `v0.4.112`, CasaOS-UserService `v0.4.37`, CasaOS-LocalStorage `v0.4.68`, CasaOS-UI `v0.4.197`, module `virt` `v0.2.6`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **A folder sync that holds back an OS upgrade is named.** While a folder sync runs, the box refuses an OS upgrade or a Docker update, and the refusal showed the sync as `(invalid name)`. It now reads `folder-sync` ([ReCasaOS/CasaOS#162](https://github.com/ReCasaOS/CasaOS/pull/162)).

### Proof

CI passed on the pull request, with one test on the names. Not tried on a box with a sync running. The release run of CasaOS `v0.4.117` passed on its tag. The install check of this release passed on all 12 legs (run 43954910936), and the workflow made the release the latest one on 2026-11-16.

## [0.5.159] - 2026-11-16

Components: CasaOS-AppManagement `v0.4.112`, CasaOS-UI `v0.4.197`. Unchanged from v0.5.158: CasaOS `v0.4.116`, CasaOS-Gateway `v0.4.38`, CasaOS-UserService `v0.4.37`, CasaOS-LocalStorage `v0.4.68`, module `virt` `v0.2.6`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **A folder of the box can be kept in sync with a cloud account, on a schedule.** Settings has a new entry, Folder sync. A task pairs a folder under `/DATA`, `/media` or `/mnt` with a folder of one of the backup destinations (S3, Dropbox, Google Drive, OneDrive and the others), in one of three directions: cloud to box, box to cloud, or both ways. It runs every hour, every day or every week, or at once from its card. One-way tasks copy without deleting, or mirror the source. What a pass overwrites or deletes goes to an archive folder next to the synced one, kept 30 days by default. A pass that would delete more than half of a side stops and waits for the owner's confirmation, an empty or missing side never empties the other, and a folder that holds the box's backups is refused. In both ways, a file changed on both sides is kept twice, as `photo.conflict1.jpg` and `photo.conflict2.jpg`; after a stopped pass, files deleted since the last good pass can come back, and the task says so. A running pass shows in the top bar and holds back an OS upgrade. Only the owner sees and manages the tasks ([ReCasaOS/CasaOS-AppManagement#73](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/73), [ReCasaOS/CasaOS-UI#203](https://github.com/ReCasaOS/CasaOS-UI/pull/203), [ReCasaOS/CasaOS#153](https://github.com/ReCasaOS/CasaOS/issues/153); design in [ReCasaOS/CasaOS#161](https://github.com/ReCasaOS/CasaOS/pull/161)).

### Proof

CI passed on the three pull requests. Tests run the passes against the real rclone `v1.75.1` daemon, with local folders and an S3 served by rclone: the three directions, the archive, the delete cap and its confirmation, the first two-way pass and the refusals. The window was driven in a browser on the mock server, before its last round of fixes. Not tried: an installed box, and a real Dropbox, Google Drive, OneDrive or AWS S3 account. The release runs of CasaOS-AppManagement `v0.4.112` and CasaOS-UI `v0.4.197` passed on their tags. The install check of this release passed on all 12 legs (run 43935438219), and the workflow made the release the latest one on 2026-11-16.

## [0.5.158] - 2026-11-16

Components: CasaOS `v0.4.116`, CasaOS-UI `v0.4.196`. Unchanged from v0.5.157: CasaOS-Gateway `v0.4.38`, CasaOS-AppManagement `v0.4.111`, CasaOS-UserService `v0.4.37`, CasaOS-LocalStorage `v0.4.68`, module `virt` `v0.2.6`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **An icon next to the version checks for updates now.** The box keeps the latest version it read for 20 minutes, and nothing asked again: a box just updated could not see a release published a few minutes later. In Settings > Updates, a small refresh icon next to the current version asks the box to look at once. The check is open on the network, so the box looks past its cache at most once per half minute ([ReCasaOS/CasaOS#160](https://github.com/ReCasaOS/CasaOS/pull/160), [ReCasaOS/CasaOS-UI#202](https://github.com/ReCasaOS/CasaOS-UI/pull/202)).

### Proof

CI passed on both pull requests. Tests cover the check with and without the refresh, three refreshes in a row looking once, and the icon's call. The icon was seen in a browser on the mock server; it was not tried on a box against GitHub. The release runs of CasaOS `v0.4.116` and CasaOS-UI `v0.4.196` passed on their tags. The install check of this release passed on all 12 legs (run 43873807348), and the workflow made the release the latest one on 2026-11-16.

## [0.5.157] - 2026-11-16

Components: CasaOS-UI `v0.4.195`. Unchanged from v0.5.156: CasaOS `v0.4.115`, CasaOS-Gateway `v0.4.38`, CasaOS-AppManagement `v0.4.111`, CasaOS-UserService `v0.4.37`, CasaOS-LocalStorage `v0.4.68`, module `virt` `v0.2.6`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **The Merge storages window shows the space the box says is used.** It showed the size of a storage minus its free space, which counts the space ext4 keeps for the administrator as used: 13.68 GB for a system drive that holds 1.83 GB, while the dashboard said 1.83 GB. It now shows the used space the box reports, as the Storage tab does ([ReCasaOS/CasaOS-UI#201](https://github.com/ReCasaOS/CasaOS-UI/pull/201), [ReCasaOS/CasaOS#155](https://github.com/ReCasaOS/CasaOS/issues/155)).

### Proof

CI passed on the pull request, with two tests on the figure shown. The window was not opened in a browser. The release run of CasaOS-UI `v0.4.195` passed on its tag. The install check of this release passed on all 12 legs (run 43867992032), the Armbian one after a 31-minute download of its image, and the workflow made the release the latest one on 2026-11-16.

## [0.5.156] - 2026-11-16

Components: CasaOS-AppManagement `v0.4.111`. Unchanged from v0.5.155: CasaOS `v0.4.115`, CasaOS-Gateway `v0.4.38`, CasaOS-UserService `v0.4.37`, CasaOS-LocalStorage `v0.4.68`, CasaOS-UI `v0.4.194`, module `virt` `v0.2.6`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **A box can keep its owner's own rclone.** The installer replaces any rclone that is not the pinned version, so a rclone the owner built or patched was swapped for the stock one on every update. With the file `/etc/casaos/keep-rclone` present (`touch /etc/casaos/keep-rclone`), the installer leaves rclone alone; without it nothing changes. A kept rclone may lack what the backups rely on ([#265](https://github.com/ReCasaOS/CasaOS-Install/pull/265), [ReCasaOS/CasaOS#159](https://github.com/ReCasaOS/CasaOS/issues/159)).

### Changed

- **Where the logs are kept is the owner's alone.** An account of role `user` reads the settings of the logs (retention, size, use) without the folder they are kept in ([ReCasaOS/CasaOS-AppManagement#71](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/71)).

### Proof

CI passed on the pull requests. A test reads the settings of the logs as the owner, as a service of the box and as two accounts of role `user`; a test of the installer covers a box with the file and one without. The build of CasaOS-AppManagement failed once on a test of the backup schedules that set the zone of the process while another task read the clock; the test no longer does ([ReCasaOS/CasaOS-AppManagement#72](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/72)). Not run on a real box. The release run of CasaOS-AppManagement `v0.4.111` passed on its tag. The first release run of this version stopped before publishing anything, because its tag was pushed before CasaOS-AppManagement `v0.4.111` was published; run again, the install check passed on all 12 legs (run 43864395541), and the workflow made the release the latest one on 2026-11-16.

## [0.5.155] - 2026-11-16

Components: CasaOS-LocalStorage `v0.4.68`, CasaOS-UI `v0.4.194`. Unchanged from v0.5.154: CasaOS `v0.4.115`, CasaOS-Gateway `v0.4.38`, CasaOS-AppManagement `v0.4.110`, CasaOS-UserService `v0.4.37`, module `virt` `v0.2.6`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **A drive a board boots from is no longer offered for formatting.** The eMMC of a NanoPi R5S holds the board's loader and kernel in partitions with no filesystem; nothing mounts them, so Create Storage offered the drive, and formatting it would have left the board unable to start. A drive is now held back when it carries a partition with no filesystem under a name a board's loader looks for (`uboot`, `kernel`, `boot`, ...), or two partitions or more with no filesystem and a name of their own, whatever the maker. The default names of partitioning tools do not count, so an old PC disk stays free to erase. A loader written in raw sectors outside any partition (Armbian images, for one) cannot be seen this way ([ReCasaOS/CasaOS-LocalStorage#35](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/35), [ReCasaOS/CasaOS#155](https://github.com/ReCasaOS/CasaOS/issues/155)).
- **A drive in use no longer reads "Free drive".** In Storage manager > Drive, a drive whose partitions show no mount point was always called free: the system drive of a box with an overlay root, the member of an array, a drive the box holds back. The row now shows the mount points of the storages on the drive, or "In use" when the box does not offer it for a new storage ([ReCasaOS/CasaOS-UI#200](https://github.com/ReCasaOS/CasaOS-UI/pull/200)).

### Proof

CI passed on both pull requests. Tests cover the reporter's eMMC, a layout whose names are in no list, an old Windows disk and a disk with one named partition; and the four texts of the drive row. Not run on the board, and the Drives tab was not opened in a browser. The release runs of CasaOS-LocalStorage `v0.4.68` and CasaOS-UI `v0.4.194` passed on their tags. The install check of this release passed on all 12 legs (run 43862326872), and the workflow made the release the latest one on 2026-11-16.

## [0.5.154] - 2026-11-16

Components: CasaOS-AppManagement `v0.4.110`, CasaOS-UI `v0.4.193`, module `virt` `v0.2.6`. Unchanged from v0.5.153: CasaOS `v0.4.115`, CasaOS-Gateway `v0.4.38`, CasaOS-UserService `v0.4.37`, CasaOS-LocalStorage `v0.4.67`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **Each module shows on the new dashboard with its own right.** The new dashboard is offered to an account that reads at least one module. Its storage, backups and fleet cards and the virtual machines' tiles each need their own right only; the load, memory, disk space and network of the box need System. Before, Storage, Backups, Fleet or Virtual Machines without System showed nothing there. The help under each box of Settings → Accounts says so ([ReCasaOS/CasaOS-UI#199](https://github.com/ReCasaOS/CasaOS-UI/pull/199)).
- **A container started outside an app is the owner's alone.** An account of role `user` no longer has it on its dashboard, nor in Statistics, in the containers' load or in the logs. An app installed before the compose apps keeps its card, its details and its logs ([ReCasaOS/CasaOS-AppManagement#70](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/70)).
- **Where a virtual machine's files are on the box is the administrator's alone.** An account with the Virtual Machines right still reads the machines, their state, their disks and their shared folders, without their place on the box; the ISO in a drive is not named ([ReCasaOS/CasaOS-VirtManagement#12](https://github.com/ReCasaOS/CasaOS-VirtManagement/pull/12)).

### Proof

CI passed on the three pull requests. Tests cover each right alone on the new dashboard (with no call outside what the box allows it), the containers no app owns on each list, and a virtual machine read by an account that is not the administrator. Not seen in a browser, not run on a real box, and the virtual machines' change not tried against a real libvirt. The release runs of CasaOS-AppManagement `v0.4.110`, CasaOS-UI `v0.4.193` and the module `virt` `v0.2.6` passed on their tags. The install check of this release passed on all 12 legs (run 43856762621), and the workflow made the release the latest one on 2026-11-16.

## [0.5.153] - 2026-11-16

Components: CasaOS-LocalStorage `v0.4.67`. Unchanged from v0.5.152: CasaOS `v0.4.115`, CasaOS-Gateway `v0.4.38`, CasaOS-AppManagement `v0.4.109`, CasaOS-UserService `v0.4.37`, CasaOS-UI `v0.4.192`, module `virt` `v0.2.5`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **A system that runs on an overlay is a storage, on its drive.** On such a box (FriendlyElec images, for one) the Storage tab of the Storage manager listed no system storage, and the dashboard showed the system drive without its temperature. The system storage is now listed with the space the system reports for `/`, on the one drive that holds a filesystem the kernel uses although it is not listed as mounted. When no drive or several match, nothing is guessed and the list is as before ([ReCasaOS/CasaOS-LocalStorage#34](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/34), [ReCasaOS/CasaOS#155](https://github.com/ReCasaOS/CasaOS/issues/155)).

### Proof

CI passed on the pull request. Tests built from the reporter's drive list cover the system storage and the cases where nothing is guessed. Not run on a box with an overlay root, and the dashboard was not opened on it. The release run of CasaOS-LocalStorage `v0.4.67` passed on its tag. The install check of this release passed on all 12 legs (run 43846136746), and the workflow made the release the latest one on 2026-11-16.

## [0.5.152] - 2026-11-16

Components: CasaOS-UI `v0.4.192`. Unchanged from v0.5.151: CasaOS `v0.4.115`, CasaOS-Gateway `v0.4.38`, CasaOS-AppManagement `v0.4.109`, CasaOS-UserService `v0.4.37`, CasaOS-LocalStorage `v0.4.66`, module `virt` `v0.2.5`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **A window of the dashboard stays inside a narrow browser window.** In a browser window between 769 and 1088 px wide, the windows opened as a card (Accounts, for one) were wider than the space they had: their right edge was cut off, with part of the Close button ([ReCasaOS/CasaOS-UI#198](https://github.com/ReCasaOS/CasaOS-UI/pull/198)).

### Proof

CI passed on the pull request and the release run of CasaOS-UI `v0.4.192` passed on its tag. The fault was seen on the Accounts window of the released dashboard at 1024 px. The rule was tried on a page loading the stylesheets of the released dashboard, at 1024 and 1400 px, and is present in the stylesheets of `v0.4.192`; the dashboard itself was not opened with it. The install check of this release passed on all 12 legs (run 43826700356).

## [0.5.151] - 2026-11-16

Components: CasaOS-AppManagement `v0.4.109`, CasaOS-UI `v0.4.191`, CasaOS-LocalStorage `v0.4.66`. Unchanged from v0.5.150: CasaOS `v0.4.115`, CasaOS-Gateway `v0.4.38`, CasaOS-UserService `v0.4.37`, module `virt` `v0.2.5`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **Hide an app from the dashboard, for every account.** An app's Settings > Visibility tab has a "Hide from the dashboard" switch, next to the ticks that hide the app from chosen accounts. It removes the app's icon from the dashboard of every account, the owner's included; the app keeps running and stays reachable by its address. A line under the app list, shown to the owner only, counts the hidden apps and draws them again, greyed, so the switch can be turned off. Uninstalling the app forgets the choice ([ReCasaOS/CasaOS-AppManagement#69](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/69), [ReCasaOS/CasaOS-UI#197](https://github.com/ReCasaOS/CasaOS-UI/pull/197), [ReCasaOS/CasaOS#156](https://github.com/ReCasaOS/CasaOS/issues/156)).

### Fixed

- **The Storage widget shows the system disk on a box whose system runs on an overlay.** On such a box (FriendlyElec images, for one) no partition is listed as mounted on `/`, and the dashboard showed 0 of 0. The widget now falls back to what the system itself reports for `/`. A disk the kernel holds is also no longer offered for formatting, even when none of its partitions is listed as mounted ([ReCasaOS/CasaOS-LocalStorage#33](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/33), [ReCasaOS/CasaOS#155](https://github.com/ReCasaOS/CasaOS/issues/155)).

### Proof

CI passed on every pull request. The dashboard switch was walked through in a browser on a local stack built from the merged code, with the owner and a `user` account: the routes, the icon leaving the list, the owner's line and the uninstall. It was not tried on a real box. The storage fix has its tests and the kernel check was tried by hand on mounted devices; it was not run on a box with an overlay system, and the Storage manager of such a box still lists no system storage. The component release runs passed on their tags. The install check of this release passed on all 12 legs (run 43824045205), and the workflow made the release the latest one on 2026-11-16.

## [0.5.150] - 2026-11-15

Components: CasaOS-UI `v0.4.190`. Unchanged from v0.5.149: CasaOS `v0.4.115`, CasaOS-Gateway `v0.4.38`, CasaOS-AppManagement `v0.4.108`, CasaOS-UserService `v0.4.37`, CasaOS-LocalStorage `v0.4.65`, module `virt` `v0.2.5`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **The Accounts window shows each account on its own rows.** An account's rights and their help lines were drawn over the next account and over the form that creates an account, because the row kept the fixed height of the settings menu ([ReCasaOS/CasaOS-UI#196](https://github.com/ReCasaOS/CasaOS-UI/pull/196), [ReCasaOS/CasaOS#150](https://github.com/ReCasaOS/CasaOS/issues/150)).

### Proof

CI passed on the pull request and the release run of CasaOS-UI `v0.4.190` passed on its tag. The fault was seen in a browser on a stack built from the released components, walked through with the owner, a `user` account with no right and one with every right; the rule of the fix was tried in that page, not on a build of the dashboard. The window was then looked at on the released dashboard `v0.4.190`, served by the same stack: each account keeps its own rows. The install check of this release passed on all 12 legs (run 43790738413), and the release was made the latest one on 2026-11-16.

## [0.5.149] - 2026-11-15

Components: CasaOS-UserService `v0.4.37`, CasaOS-Gateway `v0.4.38`, CasaOS-AppManagement `v0.4.108`, CasaOS-UI `v0.4.189`. Unchanged from v0.5.148: CasaOS `v0.4.115`, CasaOS-LocalStorage `v0.4.65`, module `virt` `v0.2.5`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **User accounts, closed by default.** The owner can create accounts with the role `user`. A `user` reaches only their own account and the apps that are not hidden from them; every other request is refused by the Gateway. The owner can grant a read-only right per module (storage, virtual machines, backups, fleet, system) in the Accounts window, hide an app from chosen accounts, and remove the hidden entry of an app that is no longer installed. A `user` sees no write control, no terminal and no files, and the dashboard refreshes by polling instead of the message bus ([ReCasaOS/CasaOS-UserService#14](https://github.com/ReCasaOS/CasaOS-UserService/pull/14), [ReCasaOS/CasaOS-Gateway#14](https://github.com/ReCasaOS/CasaOS-Gateway/pull/14), [ReCasaOS/CasaOS-AppManagement#68](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/68), [ReCasaOS/CasaOS-UI#195](https://github.com/ReCasaOS/CasaOS-UI/pull/195), [ReCasaOS/CasaOS#150](https://github.com/ReCasaOS/CasaOS/issues/150)).

### Proof

CI passed on every pull request and on the release run of each component. The accounts proof (`dev/accounts-proof`) passed in release mode on a local stack built from the merged code, with the owner and one `user` account, and its negative controls turned the checks red. It was not run on a real guest yet and the dashboard was not walked through in a browser with a `user` account. This release stayed a pre-release for that reason and was never offered to boxes: v0.5.150 replaces it. The install check of this release passed on all 12 legs (run 43754533308).

## [0.5.148] - 2026-11-15

Components: CasaOS-AppManagement `v0.4.107`, CasaOS-UI `v0.4.188`. Unchanged from v0.5.147: CasaOS `v0.4.115`, CasaOS-Gateway `v0.4.37`, CasaOS-UserService `v0.4.36`, CasaOS-LocalStorage `v0.4.65`, module `virt` `v0.2.5`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **"Check then update" works for an image pinned by digest.** For an image written `repo:tag@sha256:...`, the tag stayed in the address asked of the registry, which answered 404, and the check said `its registry could not be reached` ([ReCasaOS/CasaOS-AppManagement#66](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/66), [ReCasaOS/CasaOS#152](https://github.com/ReCasaOS/CasaOS/issues/152)).
- **An app behind a reverse proxy opens on its hostname, with no port added.** With a hostname set under Settings › Web UI and the port left empty, the card opened `https://app.example.com:10443/`, a port Docker publishes on the box. A port is now guessed only for an app that names neither a port nor a hostname ([ReCasaOS/CasaOS-AppManagement#67](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/67)).
- **An app that names only a hostname can be opened.** With no published port and no index, such as Home Assistant on the host network, the dashboard said the app had no web interface ([ReCasaOS/CasaOS-UI#194](https://github.com/ReCasaOS/CasaOS-UI/pull/194); both are [ReCasaOS/CasaOS#151](https://github.com/ReCasaOS/CasaOS/issues/151)).

### Proof

CI passed on every pull request. The digest fix was checked against ghcr.io with the image of the report, which now returns its digest; three test cases cover the address. The port rule has a test of five cases, run in WSL, and the hostname rule has two specs. Neither hostname fix was tried on a box behind a reverse proxy. The install check of this release passed on all 12 legs (run 43715941583).

## [0.5.147] - 2026-11-14

Components: CasaOS-UI `v0.4.187`. Unchanged from v0.5.146: CasaOS `v0.4.115`, CasaOS-Gateway `v0.4.37`, CasaOS-AppManagement `v0.4.105`, CasaOS-UserService `v0.4.36`, CasaOS-LocalStorage `v0.4.65`, module `virt` `v0.2.5`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **The Files sidebar tip about sharing shows only while the Shared row is hovered.** The first-visit tip stayed on screen and covered the last row in list view; it, its close button and its `shared_init_data` setting are gone ([ReCasaOS/CasaOS-UI#193](https://github.com/ReCasaOS/CasaOS-UI/pull/193), [ReCasaOS/CasaOS#145](https://github.com/ReCasaOS/CasaOS/issues/145)). The row is not focusable, so the keyboard does not show the tip.

### Proof

CI passed on the pull request and the release run of CasaOS-UI `v0.4.187` passed on its tag. The tip was looked at in a browser on the mock dashboard with a real hover and leave; four specs cover it. The install check of this release passed on all 12 legs (run 43586975458).

## [0.5.146] - 2026-11-13

Components: CasaOS-AppManagement `v0.4.105`, CasaOS-UI `v0.4.186`. Unchanged from v0.5.145: CasaOS `v0.4.115`, CasaOS-Gateway `v0.4.37`, CasaOS-UserService `v0.4.36`, CasaOS-LocalStorage `v0.4.65`, module `virt` `v0.2.5`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **An app with a one-shot service no longer reads Stopped.** A service that finished its job (exit code 0) is left out of the app's state while another of its containers runs. A crash, a manual stop or a restarting service still count, and an app with nothing running still reads stopped ([ReCasaOS/CasaOS-AppManagement#65](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/65), part of [ReCasaOS/CasaOS#149](https://github.com/ReCasaOS/CasaOS/issues/149)).
- **`no` can be chosen as a restart policy, and is kept.** The settings form had no such choice and rewrote `restart: no` to `unless-stopped` on save, so a one-shot service was restarted for ever ([ReCasaOS/CasaOS-UI#192](https://github.com/ReCasaOS/CasaOS-UI/pull/192), the other part of #149).
- **The first-visit tip of the Files sidebar stays beside its row.** In full screen it covered the Shared button, and after closing Files it stayed on the home screen ([ReCasaOS/CasaOS-UI#190](https://github.com/ReCasaOS/CasaOS-UI/pull/190), [ReCasaOS/CasaOS#145](https://github.com/ReCasaOS/CasaOS/issues/145)).
- **The Open tip of an app card no longer covers the next card.** It goes above or below the card, never beside it ([ReCasaOS/CasaOS-UI#191](https://github.com/ReCasaOS/CasaOS-UI/pull/191), [ReCasaOS/CasaOS#147](https://github.com/ReCasaOS/CasaOS/issues/147)).

### Proof

CI passed on every pull request and the release runs of AppManagement `v0.4.105`, CasaOS-UI `v0.4.185` and `v0.4.186` passed on their tags. The two tips were looked at in a browser on the mock dashboard (the Files tip in the window, in full screen and after closing; the card tip on the last column). The state rule has a test of five cases, run in WSL; the restart policy has four specs. The restart form was not looked at in a browser, and no multi-service app was run for real. The install check of this release passed on all 12 legs (run 43480526233).

## [0.5.145] - 2026-11-13

Components: CasaOS-AppManagement `v0.4.104`, CasaOS-UI `v0.4.184`. Unchanged from v0.5.144: CasaOS `v0.4.115`, CasaOS-Gateway `v0.4.37`, CasaOS-UserService `v0.4.36`, CasaOS-LocalStorage `v0.4.65`, module `virt` `v0.2.5`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **The Statistics list hides the uninstalled apps by default.** AppManagement marks the containers Docker no longer lists with `removed: true` ([ReCasaOS/CasaOS-AppManagement#64](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/64)); the window leaves them out, and a switch, shown only when there are some, lists them again. One that is selected stays listed ([ReCasaOS/CasaOS-UI#189](https://github.com/ReCasaOS/CasaOS-UI/pull/189), second half of [ReCasaOS/CasaOS#146](https://github.com/ReCasaOS/CasaOS/issues/146); the Logs half is in v0.5.144).

### Proof

CI passed on both pull requests and the release runs of AppManagement `v0.4.104` and CasaOS-UI `v0.4.184` passed on their tags. The AppManagement test of a vanished container asserts the flag; the UI has two new specs. The Statistics change was not looked at in a browser. A date-bound log test of AppManagement, which had started failing as its fixed date left the 7-day window, now uses yesterday's date. The install check of this release passed on all 12 legs (run 43463675698).

## [0.5.144] - 2026-11-13

Components: CasaOS-UI `v0.4.183`. Unchanged from v0.5.143: CasaOS `v0.4.115`, CasaOS-Gateway `v0.4.37`, CasaOS-AppManagement `v0.4.103`, CasaOS-UserService `v0.4.36`, CasaOS-LocalStorage `v0.4.65`, module `virt` `v0.2.5`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **The Logs list hides the uninstalled apps by default.** A checkbox, shown only when there are some, lists them again; an uninstalled app that is selected, or that the page was opened on, stays listed ([ReCasaOS/CasaOS-UI#187](https://github.com/ReCasaOS/CasaOS-UI/pull/187), half of [ReCasaOS/CasaOS#146](https://github.com/ReCasaOS/CasaOS/issues/146)). The Statistics list still shows the removed containers: the backend lists them as stopped, so it needs a change first.

### Fixed

- **The first-visit tip of the Files sidebar no longer covers the Shared label.** It opens beside the Shared row, over the empty file area, with its full text, instead of over the label and clipped by the sidebar ([ReCasaOS/CasaOS-UI#188](https://github.com/ReCasaOS/CasaOS-UI/pull/188), reported in [ReCasaOS/CasaOS#145](https://github.com/ReCasaOS/CasaOS/issues/145)).

### Proof

The dashboard's CI passed on both pull requests (the full suite and the build), and the release run of CasaOS-UI `v0.4.183` passed on its tag. The share tip was looked at in a browser on the mock dashboard; the Logs change has two unit tests and was not looked at in a browser. The install check of this release passed on all 12 legs (run 43448977748; the DietPi Trixie leg timed out on its first boot in QEMU and passed on rerun).

## [0.5.143] - 2026-11-13

Components: CasaOS-UI `v0.4.182`. Unchanged from v0.5.142: CasaOS `v0.4.115`, CasaOS-Gateway `v0.4.37`, CasaOS-AppManagement `v0.4.103`, CasaOS-UserService `v0.4.36`, CasaOS-LocalStorage `v0.4.65`, module `virt` `v0.2.5`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **The menu of an app card is no longer cut off on a short window.** The correction of v0.5.141 never took effect: the menu was measured before it was shown. It is now measured once shown, opened on the side with more room, and capped to that room with its own scroll bar, so Uninstall and the other last entries stay reachable. Seen working in a browser on a 300 px high window; a normal window is unchanged ([ReCasaOS/CasaOS-UI#186](https://github.com/ReCasaOS/CasaOS-UI/pull/186), reported in [ReCasaOS/CasaOS#139](https://github.com/ReCasaOS/CasaOS/issues/139)).

### Proof

The dashboard's CI passed on the pull request (the full suite and the build), and the release run of CasaOS-UI `v0.4.182` passed on its tag. The install check passed on all 12 legs on the first try: Debian 11, 12 and 13, Ubuntu 24.04 and 26.04, Armbian and DietPi (x86, Trixie) and Linux Mint 22.3 under QEMU, and the four Docker legs (amd64 and arm64, Docker current and preinstalled); the workflow then made the release the latest one ([run 43420106027](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/43420106027)). The menu was seen working in a browser on a short window, not on a real box.

## [0.5.142] - 2026-11-13

Components: CasaOS `v0.4.115`. Unchanged from v0.5.141: CasaOS-UI `v0.4.181`, CasaOS-Gateway `v0.4.37`, CasaOS-AppManagement `v0.4.103`, CasaOS-UserService `v0.4.36`, CasaOS-LocalStorage `v0.4.65`, module `virt` `v0.2.5`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **Protection of shared apps at the relay.** On a relay that offers it, visitors of shared apps can be cut before they reach the box. In Remote access, the Protection section gains:
  - **Filtering by the relay**, on by default: the relay cuts addresses its operator lists as malicious (block lists, operator bans).
  - **Join the community protection**, off until the owner agrees in a dedicated window (never pre-ticked): the box then sends the relay the addresses it bans (the address, the reason and the app, nothing else), and addresses banned by boxes of two different owners within 24 hours are cut for every box that shares. The owner can stop at any time; the box's reports are then deleted from the relay. Leaving remote access stops sharing.
  - **Cut at the relay**, a new tab of the journal, lists what the relay refused for this box over 7 days.
  - With a relay that does not offer it yet, nothing changes and nothing is shown ([ReCasaOS/CasaOS#143](https://github.com/ReCasaOS/CasaOS/pull/143); the dashboard part shipped with CasaOS-UI `v0.4.181` in v0.5.141, [ReCasaOS/CasaOS-UI#184](https://github.com/ReCasaOS/CasaOS-UI/pull/184); relay side [ReCasaOS/ReCasaOS-Relay#12](https://github.com/ReCasaOS/ReCasaOS-Relay/pull/12); design in [ReCasaOS/CasaOS#144](https://github.com/ReCasaOS/CasaOS/pull/144)).

### Proof

The core, the dashboard and the relay were built task by task, each task reviewed, then each branch reviewed again and corrected before merge. The core's tests (with the race detector) cover the settings and the consent, their push to the relay, the reports sent and never sent, and an older relay; the dashboard's cover the agreement window and the new tab, and the screens were looked at in a browser against a stub of the core; the relay's end-to-end test shows two fleets reporting a visitor, a box that shares cutting it and a box that does not still answering. The CI of the three pull requests and of `main` passed, and the release run of CasaOS `v0.4.115` passed. Not tried: the relay at relay.recasaos.org does not offer it yet (it needs the relay's next version), so no real box has used it. The install check passed on all 12 legs on the first try: Debian 11, 12 and 13, Ubuntu 24.04 and 26.04, Armbian and DietPi (x86, Trixie) and Linux Mint 22.3 under QEMU, and the four Docker legs (amd64 and arm64, Docker current and preinstalled); the workflow then made the release the latest one ([run 43416356616](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/43416356616)).

## [0.5.141] - 2026-11-13

Components: CasaOS-UI `v0.4.181`. Unchanged from v0.5.140: CasaOS `v0.4.114`, CasaOS-Gateway `v0.4.37`, CasaOS-AppManagement `v0.4.103`, CasaOS-UserService `v0.4.36`, CasaOS-LocalStorage `v0.4.65`, module `virt` `v0.2.5`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **The menu of an app card could be cut off.** On a card of the second row the menu (Uninstall, Restart, Turn On...) opened upwards as soon as it did not fit below, without checking that the top had room, and its options were hidden. It now opens below when it fits, otherwise on the side with more room ([ReCasaOS/CasaOS-UI#185](https://github.com/ReCasaOS/CasaOS-UI/pull/185), reported in [ReCasaOS/CasaOS#139](https://github.com/ReCasaOS/CasaOS/issues/139)).

### Proof

The dashboard's CI passed on the pull request (the full suite and the build), and the release run of CasaOS-UI `v0.4.181` passed on its tag. Not tried in a browser with a real second-row card. The install check passed on all 12 legs on the first try: Debian 11, 12 and 13, Ubuntu 24.04 and 26.04, Armbian and DietPi (x86, Trixie) and Linux Mint 22.3 under QEMU, and the four Docker legs (amd64 and arm64, Docker current and preinstalled); the workflow then made the release the latest one ([run 43414373569](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/43414373569)).

## [0.5.140] - 2026-11-13

Components: CasaOS-LocalStorage `v0.4.65`. Unchanged from v0.5.139: CasaOS `v0.4.114`, CasaOS-Gateway `v0.4.37`, CasaOS-AppManagement `v0.4.103`, CasaOS-UI `v0.4.180`, CasaOS-UserService `v0.4.36`, module `virt` `v0.2.5`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **A disk with no partition showed an empty usage bar.** A filesystem made on the whole disk (such as `/dev/sdd`) has no partitions, and the storage list replaced its used space with the sum of its partitions, which is 0. The used space reported by the disk itself is now kept ([ReCasaOS/CasaOS-LocalStorage#32](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/32), reported in [ReCasaOS/CasaOS#142](https://github.com/ReCasaOS/CasaOS/issues/142)).

### Proof

The build of CasaOS-LocalStorage passed on the pull request. Not tried on a real disk without partition. The install check passed on all 12 legs on the first try: Debian 11, 12 and 13, Ubuntu 24.04 and 26.04, Armbian and DietPi (x86, Trixie) and Linux Mint 22.3 under QEMU, and the four Docker legs (amd64 and arm64, Docker current and preinstalled); the workflow then made the release the latest one ([run 43391229057](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/43391229057)).

## [0.5.139] - 2026-11-13

Components: CasaOS-UI `v0.4.180`. Unchanged from v0.5.138: CasaOS `v0.4.114`, CasaOS-Gateway `v0.4.37`, CasaOS-AppManagement `v0.4.103`, CasaOS-UserService `v0.4.36`, CasaOS-LocalStorage `v0.4.64`, module `virt` `v0.2.5`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **The sharing part of the Remote access window, as cards.** Public sharing is a card with the public name under its title and the relay and certificate as chips, one row per shared app with Copy and Stop sharing, and Stop all sharing in its foot. The protection of shared apps is a card with its switch in the head; the people with an access code are a card with Add a person in the head and one row per person (a dot, the name, the apps as tags, the last use, the actions); the events have the titled head of the app's sharing window, filters and Refresh at the right ([ReCasaOS/CasaOS-UI#183](https://github.com/ReCasaOS/CasaOS-UI/pull/183)).

### Fixed

- **The ban rules of the protection settings are aligned** in the Remote access window: its taller fields had pushed their labels apart.
- **Add a person was dark text on the dark card** and could hardly be seen.

### Proof

The dashboard's CI passed on the pull request (the full suite and the build), and the release run of CasaOS-UI `v0.4.180` passed on its tag. Looked at in a browser against a stub of the core. The install check passed on all 12 legs on the first try: Debian 11, 12 and 13, Ubuntu 24.04 and 26.04, Armbian and DietPi (x86, Trixie) and Linux Mint 22.3 under QEMU, and the four Docker legs (amd64 and arm64, Docker current and preinstalled); the workflow then made the release the latest one ([run 43373141498](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/43373141498)).

## [0.5.138] - 2026-11-13

Components: CasaOS `v0.4.114`, CasaOS-Gateway `v0.4.37`, CasaOS-UI `v0.4.179`. Unchanged from v0.5.137: CasaOS-AppManagement `v0.4.103`, CasaOS-UserService `v0.4.36`, CasaOS-LocalStorage `v0.4.64`, module `virt` `v0.2.5`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **Protection of publicly shared apps.** In Remote access, a new "Protection of shared apps" section, and in each shared app's sharing window, its own access and protection:
  - **Access codes per person.** An app can be "Protected by code": only the people given a code for it get in, after typing it once in their browser (they stay recognised for 30 days). Each person has their own code, which opens a chosen set of apps and can be regenerated or removed without touching the others. Mobile and sync apps cannot type a code: an app that must serve them stays open.
  - **OWASP rules** (the Core Rule Set, through Coraza) per box or per app: off, observe (note what would be blocked) or block, with any rule switched off for one app from the journal.
  - **Address and country lists, request limits and automatic bans** for scans, repeated rule hits, too many requests and wrong codes, with bans growing longer on repeat. An address always allowed is never refused or banned.
  - **A journal** of refused and banned requests (date, address, country with its flag, network, app, reason) and the list of active bans, with Unban and Always allow this address. Country and network names come from DB-IP Lite, downloaded once a month while protection is on.
  - **Needs attention** shows a wave of bans on a shared app, missing country data, and a reset of the protection settings.
  - Protection is off by default: nothing changes for a box until its owner turns it on or protects an app ([ReCasaOS/CasaOS-Gateway#13](https://github.com/ReCasaOS/CasaOS-Gateway/pull/13), [ReCasaOS/CasaOS#140](https://github.com/ReCasaOS/CasaOS/pull/140), [ReCasaOS/CasaOS-UI#182](https://github.com/ReCasaOS/CasaOS-UI/pull/182); design in [ReCasaOS/CasaOS#141](https://github.com/ReCasaOS/CasaOS/pull/141)).
- **The sharing window of an app laid out as cards** (address, access, protection, events), like the rest of the dashboard ([ReCasaOS/CasaOS-UI#182](https://github.com/ReCasaOS/CasaOS-UI/pull/182)).

### Fixed

- **A shared app whose port speaks plain HTTP** (Vaultwarden, for one) is reached over HTTP instead of failing with 502 ([ReCasaOS/CasaOS#137](https://github.com/ReCasaOS/CasaOS/pull/137)).
- **The app menu opens upwards** when it does not fit below the card ([ReCasaOS/CasaOS-UI#181](https://github.com/ReCasaOS/CasaOS-UI/pull/181), reported in [ReCasaOS/CasaOS#139](https://github.com/ReCasaOS/CasaOS/issues/139)).

### Proof

Each of the three protection pull requests was built task by task, each task reviewed, then the whole branch reviewed again before merge. The Gateway's tests (with the race detector) cover the order of the filters, the access gate and its cookie, bans and their persistence, the country filter and the OWASP rules on shared hosts; the core's cover the settings file, its push to the Gateway before any shared host, and the API; the dashboard's suite passes (8 607 tests) and the screens were looked at in a browser against a stub of the core. The release runs of CasaOS-Gateway `v0.4.37`, CasaOS `v0.4.114` and CasaOS-UI `v0.4.179` passed. Memory with the OWASP rules on, measured on a test harness: about 50 MB more. Not looked at: a protected app opened through the relay from a phone, the OWASP rules on a real box, a real ARM box's memory. The install check passed on all 12 legs on the first try: Debian 11, 12 and 13, Ubuntu 24.04 and 26.04, Armbian and DietPi (x86, Trixie) and Linux Mint 22.3 under QEMU, and the four Docker legs (amd64 and arm64, Docker current and preinstalled); the workflow then made the release the latest one ([run 43363556770](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/43363556770)).

## [0.5.137] - 2026-11-12

Components: CasaOS-UI `v0.4.177`. Unchanged from v0.5.136: CasaOS `v0.4.112`, CasaOS-AppManagement `v0.4.103`, CasaOS-Gateway `v0.4.36`, CasaOS-UserService `v0.4.36`, CasaOS-LocalStorage `v0.4.64`, module `virt` `v0.2.5`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **The + menu opens above the update chips.** On the dashboard, the "Update" chip of a card showed through the open + menu. The menu now sits above it ([ReCasaOS/CasaOS-UI#180](https://github.com/ReCasaOS/CasaOS-UI/pull/180)).
- **Storage sizes when `used` is missing.** The size falls back to `size - avail` ([ReCasaOS/CasaOS-UI#179](https://github.com/ReCasaOS/CasaOS-UI/pull/179)).

### Proof

The CI of both pull requests passed. Not looked at: the menu in a browser. The install check of this release: result added after the check.

## [0.5.136] - 2026-11-12

Components: CasaOS-Gateway `v0.4.36`. Unchanged from v0.5.135: CasaOS `v0.4.112`, CasaOS-AppManagement `v0.4.103`, CasaOS-UserService `v0.4.36`, CasaOS-LocalStorage `v0.4.64`, CasaOS-UI `v0.4.175`, module `virt` `v0.2.5`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **Shared apps speak HTTP/2.** The listener that serves the visitors of a publicly shared app offered only HTTP/1.1, so a browser opened up to 6 connections per app, each one carried through the box's tunnel to the relay. It now offers HTTP/2 as well: one connection per visitor and app, and pages load faster. WebSockets keep using HTTP/1.1, as before. The dashboard itself is unchanged ([ReCasaOS/CasaOS-Gateway#12](https://github.com/ReCasaOS/CasaOS-Gateway/pull/12)). It goes with the relay's new per-visitor connection limits ([ReCasaOS/ReCasaOS-Relay#11](https://github.com/ReCasaOS/ReCasaOS-Relay/pull/11)), deployed on the relay separately.

### Proof

A test sends a request over HTTP/2 through the share listener, with its PROXY header and TLS, and checks the answer and that the app sees the visitor's address; a client that offers only HTTP/1.1 still gets HTTP/1.1. Go's HTTP/2 server was checked not to announce WebSockets over HTTP/2, so browsers keep opening them over HTTP/1.1. The CI of the pull request and the release run of CasaOS-Gateway `v0.4.36` passed. Not looked at: a shared app in a real browser through the relay. The install check passed on 11 of its 12 legs: Debian 11 and 12, Ubuntu 24.04 and 26.04, Armbian and DietPi (x86, Trixie) and Linux Mint 22.3 under QEMU, and the four Docker legs (amd64 and arm64, Docker current and preinstalled). The Debian 13 leg did not run: Debian's `latest` Trixie folder had no `genericcloud` image to download (HTTP 404, as for v0.5.135). The release was made the latest one by hand ([run 43199171814](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/43199171814)).

## [0.5.135] - 2026-11-11

Components: CasaOS-LocalStorage `v0.4.64`, CasaOS-UI `v0.4.175`. Unchanged from v0.5.134: CasaOS `v0.4.112`, CasaOS-AppManagement `v0.4.103`, CasaOS-Gateway `v0.4.35`, CasaOS-UserService `v0.4.36`, module `virt` `v0.2.5`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **A dead mount no longer takes the storage list down.** The storage service read the system disk from `df`, and stopped altogether when `df` returned an error. `df` does that as soon as one mount cannot be read, a network share in `/etc/fstab` whose server has gone (`Stale file handle`) for example, while it still lists all the others. Every opening of the Storage manager or of the dashboard then restarted the service: the Storage tab read "No standalone storage is available" and the dashboard's Storage card showed only the system drive and the USB disks. The list now reads what `df` gives whatever its answer ([ReCasaOS/CasaOS-LocalStorage#30](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/30), reported in [ReCasaOS/CasaOS#67](https://github.com/ReCasaOS/CasaOS/issues/67)).

### Added

- **A mount that cannot be read is named in "Needs attention".** The new dashboard says which mount `df` cannot read and why ("The mount /media/fotos cannot be read (Stale file handle): check /etc/fstab or the server it comes from"), and when `df` itself does not answer within 15 s. Being refused another user's FUSE mount, as on a desktop, is not counted ([ReCasaOS/CasaOS-LocalStorage#31](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/31), [ReCasaOS/CasaOS-UI#178](https://github.com/ReCasaOS/CasaOS-UI/pull/178), suggested in [ReCasaOS/CasaOS#67](https://github.com/ReCasaOS/CasaOS/issues/67)).
- **The ZFS pools in the dashboard's Storage card.** A pool's disks hold no mounted filesystem, so a pool never showed there. Each pool is now a row with its name, allocated and total size, and its state: healthy when online, its own word (Degraded, Faulted…) and a red bar otherwise ([ReCasaOS/CasaOS-UI#178](https://github.com/ReCasaOS/CasaOS-UI/pull/178), asked in [ReCasaOS/CasaOS#67](https://github.com/ReCasaOS/CasaOS/issues/67)).

### Proof

The person who reported it found `df` exiting with 1 on a dead network share of their box, and their Storage tab came back once that mount was taken out of `/etc/fstab`, which is the cause the fix removes. Tests put a fake `df` on the path that complains and exits 1, and check that the list is still read; others check the reading of `df`'s complaints (a dead share, a path with a space or a quote, the refusals left out) and a `df` that hangs. The dashboard is held by tests on the pool rows (online, degraded, unread state, with the storage list failing) and on the attention lines. The CI of the three pull requests passed, and the release runs of CasaOS-LocalStorage `v0.4.64` and CasaOS-UI `v0.4.175` passed. Not looked at: the dashboard in a browser, a real box with ZFS on this version, a real dead mount with the fix, and a `df` that really hangs. The install check of this release: result added after the check.

## [0.5.134] - 2026-11-11

Components: CasaOS-AppManagement `v0.4.103`. Unchanged from v0.5.133: CasaOS `v0.4.112`, CasaOS-Gateway `v0.4.35`, CasaOS-UserService `v0.4.36`, CasaOS-LocalStorage `v0.4.62`, CasaOS-UI `v0.4.174`, module `virt` `v0.2.5`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **A backup set for 01:30 runs at 01:30 after the box's time zone is changed.** The app service read the time zone once, when it started. On a box whose zone was set afterwards (a cloud image that boots in UTC, for example), every schedule was still read in the old zone until the service restarted: a backup set for 01:30 in São Paulo went off at 22:30. The schedules of the backups and of their verification, and the last and next times the interface shows for them, now follow the zone the box has at that moment. On the day the zone is changed, a schedule whose time in the new zone has not run yet runs once more ([ReCasaOS/CasaOS-AppManagement#63](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/63), reported in [ReCasaOS/CasaOS#136](https://github.com/ReCasaOS/CasaOS/issues/136)).

### Proof

A test gives the app service a zone file at UTC-3 and checks that its clock follows it, then that a zone set on the service itself, and a box with no zone file, keep the zone the service started with; it failed before the fix. The tests of the backups, of their schedules and of their verification passed, the CI of the pull request passed, and the release run of CasaOS-AppManagement `v0.4.103` passed. Not looked at: a real box whose zone is changed while the service runs. The person who reported it has not yet said whether a restart of the service put their schedule right. The install check passed on all 12 legs on the first try, and the workflow then made the release the latest one (run 43073450907).

## [0.5.133] - 2026-11-11

Components: CasaOS-AppManagement `v0.4.102`, CasaOS-UI `v0.4.174`. Unchanged from v0.5.132: CasaOS `v0.4.112`, CasaOS-Gateway `v0.4.35`, CasaOS-UserService `v0.4.36`, CasaOS-LocalStorage `v0.4.62`, module `virt` `v0.2.5`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **The card of an install says what the install is doing.** It read "Installing 75%" and nothing else, then "Installation completed" at the end of the download, with the containers still to be created and started. It now reads, in turn: "Downloading", with how much of the image has arrived, of how much once every layer has said its size, which image of how many when the app has several, and the image's name under the bar; "Unpacking the image"; "Creating the containers"; "Starting, waiting for the app to answer". The last two are on a bar with no figure. The bar itself now moves while a layer downloads, where it waited for each layer to finish, and it no longer reaches the end with the image still being unpacked ([ReCasaOS/CasaOS-AppManagement#62](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/62), [ReCasaOS/CasaOS-UI#177](https://github.com/ReCasaOS/CasaOS-UI/pull/177)).

### Fixed

- **Three wrong first lines on that card.** A page opened half way through an install wrote the bare number, "25". Something beginning on a card left up read "Installing NaN%". The first line of an install went out in English whatever the language ([ReCasaOS/CasaOS-UI#177](https://github.com/ReCasaOS/CasaOS-UI/pull/177)).

### Removed

- **Ten dependencies of the dashboard that nothing imported** ([ReCasaOS/CasaOS-UI#176](https://github.com/ReCasaOS/CasaOS-UI/pull/176)).

### Proof

The counting of a download is held by tests that replay the lines the Docker daemon sends for a pull: a layer on its way, a layer unpacked, an image already on the box, the images of a stack one after the other. The card is held by tests on each step, on a late line of the download that must not take the card back, and on the wording an older app service still gets. The card was seen in a browser on the development server, the events sent by hand. The CI of the three pull requests passed, and the release runs of CasaOS-AppManagement `v0.4.102` and CasaOS-UI `v0.4.174` passed. Not looked at: a real install of an app, on a real box or elsewhere, and a box whose Docker keeps its images in containerd. The install check failed twice on all 12 legs, during an outage at Canonical: the names of Ubuntu's servers (`cloud-images.ubuntu.com`, `azure.archive.ubuntu.com`, `ports.ubuntu.com`) could not be resolved from the runners, and no leg got as far as this release. On the third try, once those servers answered again, it passed on all 12 legs, and the workflow then made the release the latest one (run 43041465150).

## [0.5.132] - 2026-11-11

v0.5.131 was tagged but never published: its build stopped at a check of the release workflow, which still expected the actions to be named by a tag. This release is v0.5.131 with that check brought up to date.

Components: CasaOS `v0.4.112`, CasaOS-AppManagement `v0.4.101`, CasaOS-LocalStorage `v0.4.62`. Unchanged from v0.5.130: CasaOS-Gateway `v0.4.35`, CasaOS-UserService `v0.4.36`, CasaOS-UI `v0.4.173`, module `virt` `v0.2.5`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **A storage is looked at before it is erased or unmounted.** The dashboard offers only the disks that are free, but its list may be old. The routes that format, add or remove a storage now look at the device themselves, just before they do anything to it: adding a storage with a format takes a whole disk that holds nothing in use, formatting takes a storage this box mounted, and removing one unmounts only what is mounted under `/media` or `/mnt`. A device in use is refused with the reason, and nothing has been unmounted or erased ([ReCasaOS/CasaOS-LocalStorage#29](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/29)).
- **A changed global variable no longer starts the apps that were stopped.** Changing or deleting a global variable (the time zone, for example) brought every app up again, the stopped ones too. A running app is still brought up again with the new values; a stopped app has its containers made again with them and stays stopped. Until it is started, such an app shows the state `created` in place of `exited` ([ReCasaOS/CasaOS-AppManagement#60](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/60)).

### Changed

- **A release is offered to boxes only after the install check.** What the release workflow publishes is always a pre-release, which neither the in-app updater nor the one-line install command reads. A last job, which waits for the install check, makes it the latest release, and never over a newer one. `release/PRERELEASE` in the tagged commit still holds a release back until it is promoted by hand. This release is the first one cut that way: it carries no `release/PRERELEASE` ([#217](https://github.com/ReCasaOS/CasaOS-Install/pull/217)).

### Removed

- **Code that nothing called.** Packages, handlers and scripts with no caller leave the core and CasaOS-AppManagement, among them the `cleanup/` scripts under `/usr/share/casaos`, which neither the installer nor the uninstaller ran, and the old `usb-mount` unit and script. Nothing that is served or run changes ([ReCasaOS/CasaOS#135](https://github.com/ReCasaOS/CasaOS/pull/135), [ReCasaOS/CasaOS-AppManagement#61](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/61)).
- **A branch of the Docker install that could not be reached** ([#218](https://github.com/ReCasaOS/CasaOS-Install/pull/218)).

### Proof

The storage routes are held by tests that describe the disks of a box (system disk, array member, volume group, open encrypted volume, storages on a partition, an array and a logical volume, a blank disk) and check, route by route, what is refused with nothing done. The global variables are held by tests on a stand-in for compose: a stopped app is made again and not started, a running one is brought up again. The CI of every pull request passed, and the release runs of CasaOS `v0.4.112`, CasaOS-AppManagement `v0.4.101` and CasaOS-LocalStorage `v0.4.62` passed. Not looked at: a real disk formatted or ejected, a global variable changed on a real box. Nothing was published by the run of v0.5.131: the build stops before the publishing step. The install check passed on all 12 legs on the first try, and the workflow then made the release the latest one, its first promotion of a release (run 43010076294).

## [0.5.130] - 2026-11-11

Components: CasaOS-UserService `v0.4.36`. Unchanged from v0.5.129: CasaOS `v0.4.111`, CasaOS-AppManagement `v0.4.100`, CasaOS-Gateway `v0.4.35`, CasaOS-UI `v0.4.173`, CasaOS-LocalStorage `v0.4.61`, module `virt` `v0.2.5`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **A password change ends the sessions opened before it.** A session renewed itself for seven days at a time without the account being read again, so one opened before a password change, or for an account since deleted, went on. The account now numbers its sessions: a password change, from the dashboard or from the command line, ends every session opened before it, and a session of a deleted account ends at its next renewal. The session that made the change goes on with the new tokens it is answered with, which the dashboard keeps. The update itself signs nobody out ([ReCasaOS/CasaOS-UserService#13](https://github.com/ReCasaOS/CasaOS-UserService/pull/13), [ReCasaOS/CasaOS-UI#175](https://github.com/ReCasaOS/CasaOS-UI/pull/175)).

### Proof

Each case came with a test that failed before the change: a copied token after a password change, a token of a deleted account, a token made before the update. The CI of both pull requests passed, and the release runs of CasaOS-UserService `v0.4.36` and CasaOS-UI `v0.4.173` passed. Not looked at: a password change in a browser on a real box. The install check passed on all 12 legs on the first try (run 42921254876).

## [0.5.129] - 2026-11-10

v0.5.128 was tagged but never published: its build stopped at the check of the module catalogue, which did not know the core's new `share` route. This release is v0.5.128 with that fix.

Components: CasaOS `v0.4.111`, CasaOS-Gateway `v0.4.35`, CasaOS-UI `v0.4.173`. Unchanged from v0.5.127: CasaOS-AppManagement `v0.4.100`, CasaOS-UserService `v0.4.35`, CasaOS-LocalStorage `v0.4.61`, module `virt` `v0.2.5`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

CasaOS `v0.4.111` and CasaOS-Gateway `v0.4.35` are cut from `main` again: they hold the fixes of the side tags `v0.4.110` and `v0.4.34`, and public sharing.

### Added

- **An app shared on the Internet, from its card.** The card's menu has "Share on the Internet". The box chooses its public name once, with the terms of Let's Encrypt, and the app answers at `https://<app>.<name>.box.recasaos.org` to anyone who has the address, with a certificate of its own, behind a CGNAT too. Its card shows a Public badge. The Remote access window lists the shared apps, their address, the certificate and the tunnel, and stops one or all of them. Sharing goes through remote access and its relay: it needs remote access on and a relay that supports it, and the dashboard says why when it is not available. Turning remote access off, leaving the fleet or changing the relay says beforehand that the public addresses stop answering and the name is released ([ReCasaOS/CasaOS#130](https://github.com/ReCasaOS/CasaOS/pull/130), [ReCasaOS/CasaOS-Gateway#10](https://github.com/ReCasaOS/CasaOS-Gateway/pull/10), [ReCasaOS/CasaOS-UI#167](https://github.com/ReCasaOS/CasaOS-UI/pull/167)).

### Changed

- **After a password change, the dashboard keeps the session the user service answers with.** A user service that sends new tokens with the change has them stored where the requests and the message bus read them. CasaOS-UserService `v0.4.35`, in this release, sends none: nothing changes until it does ([ReCasaOS/CasaOS-UI#175](https://github.com/ReCasaOS/CasaOS-UI/pull/175)).

### Fixed

- **A module cannot take the route of public sharing.** The module catalogue refuses a module whose Gateway route is `/v1/share`, as the core does from `v0.4.111` ([ReCasaOS/CasaOS-Install#212](https://github.com/ReCasaOS/CasaOS-Install/pull/212)).

### Proof

The CI of the pull requests passed, and the release runs of CasaOS `v0.4.111`, CasaOS-Gateway `v0.4.35` and CasaOS-UI `v0.4.173` passed. The core's sharing was tested with `-race` against doubles of the relay and the Gateway, and the Gateway's host routes and PROXY listener with `-race`. The dashboard's screens were tried in a browser against the development double of `/v1/share`: name, switch, address, badge, the Remote access list, stopping one app and all of them, the warning before turning remote access off. Not looked at: a real box sharing through a deployed relay, a real Let's Encrypt certificate. The install check passed on all 12 legs on the first try (run 42918526701).

## [0.5.127] - 2026-11-10

Components: CasaOS-UI `v0.4.172`. Unchanged from v0.5.126: CasaOS `v0.4.110`, CasaOS-AppManagement `v0.4.100`, CasaOS-Gateway `v0.4.34`, CasaOS-UserService `v0.4.35`, CasaOS-LocalStorage `v0.4.61`, module `virt` `v0.2.5`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

CasaOS-UI `v0.4.172` also holds the screens of public sharing ([ReCasaOS/CasaOS-UI#167](https://github.com/ReCasaOS/CasaOS-UI/pull/167)). They stay hidden on this release: the dashboard shows them only where the core answers `/v1/share`, and CasaOS `v0.4.110` does not.

### Added

- **A tile per VM on the new dashboard.** The classic dashboard shows each VM next to the Virtual Machines card, with its state. The new dashboard (beta) showed none. Each VM now has its tile in the System row, after that card: the mark of its system, its name and its state in words ([ReCasaOS/CasaOS-UI#174](https://github.com/ReCasaOS/CasaOS-UI/pull/174)).

### Changed

- **Windows of one width.** Every window opened as a card is as wide as the Virtual Machines one, 66rem. They ranged from 26.5 to 50rem. Statistics takes the size of Logs, 100rem and the height of the screen. The windows that were larger stay as they were (Files, App Store, Logs, Fleet, the storage manager, backups, the VM console), and so do the confirmation boxes and the power box ([ReCasaOS/CasaOS-UI#171](https://github.com/ReCasaOS/CasaOS-UI/pull/171)).

### Fixed

- **Text that is not the dashboard's own is shown as text.** The name of an app, the text of an error or a file name went into toasts, notifications and dialogs as it was, where it was read as HTML. Every message is now text written in the dashboard, a translation, or an escaped value, and a test reads the whole source to keep it so ([ReCasaOS/CasaOS-UI#173](https://github.com/ReCasaOS/CasaOS-UI/pull/173)).
- **An app's web interface opens over http or https only.** The address was built with the scheme of the app's compose file, whatever it was. The same holds for the address of a box in the fleet. The `/launch` page, which nothing in the dashboard led to any more, is removed: a bookmark of it no longer opens ([ReCasaOS/CasaOS-UI#173](https://github.com/ReCasaOS/CasaOS-UI/pull/173)).
- **The second line of a card of the new dashboard starts under its name.** It was centred under a longer name ([ReCasaOS/CasaOS-UI#174](https://github.com/ReCasaOS/CasaOS-UI/pull/174)).

### Proof

The CI of the four pull requests passed, the CI of the dashboard's `main` passed on the tagged commit, and the release run passed on the tag. The VM tiles were looked at in the mock dashboard at desktop and phone widths, and the widths of the windows were measured there on four of them. Not looked at: a real box, a click on a VM tile in a browser, the other windows one by one, the escaped messages in a browser, and the tiles and the new widths together. The install check passed on all 12 legs on the first try (run 42916424254).

## [0.5.126] - 2026-11-10

Components: CasaOS-UI `v0.4.171`, module `virt` `v0.2.5`. Unchanged from v0.5.125: CasaOS `v0.4.110`, CasaOS-AppManagement `v0.4.100`, CasaOS-Gateway `v0.4.34`, CasaOS-UserService `v0.4.35`, CasaOS-LocalStorage `v0.4.61`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **A snapshot of a VM that is on.** A running or paused VM no longer has to be shut down for a snapshot. Its disks are snapshotted together, all or none, with the VM paused for that instant and the guest's file systems frozen when its agent answers; a VM that was paused stays paused. Going back to a snapshot and deleting one still need the VM off ([ReCasaOS/CasaOS-VirtManagement#11](https://github.com/ReCasaOS/CasaOS-VirtManagement/pull/11), [ReCasaOS/CasaOS-UI#172](https://github.com/ReCasaOS/CasaOS-UI/pull/172)).
- **A VM that starts with the machine, once created.** The switch was in the dashboard's settings of a VM, but a module that did not report the setting hid it, and `v0.2.3` did not ([ReCasaOS/CasaOS-VirtManagement#9](https://github.com/ReCasaOS/CasaOS-VirtManagement/pull/9)).
- **Folders of the machine shared with a VM** over virtiofs, under `/DATA` or `/media`, through the module's API. The dashboard has no screen for it yet ([ReCasaOS/CasaOS-VirtManagement#10](https://github.com/ReCasaOS/CasaOS-VirtManagement/pull/10)).

### Proof

The CI of the four pull requests passed, the release runs of the module (`v0.2.4`, `v0.2.5`) and of the dashboard passed, and the catalogue of the modules was built from the published `v0.2.5` archives. The tests of the module cover the snapshot of a running VM against a double of libvirt: there is no QEMU in CI. Not looked at: a live snapshot on a real box, a restart of the machine with a VM set to start, a guest mounting a shared folder. The install check passed on all 12 legs on the first try (run 42889550788).

## [0.5.125] - 2026-11-10

Components: CasaOS `v0.4.110`, CasaOS-AppManagement `v0.4.100`, CasaOS-UI `v0.4.170`. Unchanged from v0.5.124: CasaOS-Gateway `v0.4.34`, CasaOS-UserService `v0.4.35`, CasaOS-LocalStorage `v0.4.61`, module `virt` `v0.2.3`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

CasaOS `v0.4.110` is `v0.4.109` with the one fix below; the rest of its `main` waits for its own release.

### Fixed

- **A large copy no longer stops the core.** While a copy or a move runs, its progress measures the destination every three seconds. A file that left the folder between two readings stopped the whole service. The size is now read without it ([ReCasaOS/CasaOS#133](https://github.com/ReCasaOS/CasaOS/pull/133)).
- **A file sent in chunks ends once, in the folder it was sent to.** The same file sent to a second folder shared the chunks counted for the first, and could take its name with a hole in it. The answer to the last chunk now says when the file could not take its name, and a chunk sent twice is not an error ([ReCasaOS/CasaOS#133](https://github.com/ReCasaOS/CasaOS/pull/133)).
- **The app manager starts whatever a store's list or its file of global variables holds.** An `appid` that is not text in a store's recommend list, or a line with no `=` in the file of global variables, stopped the service at every start. Both are passed over. A value keeps the `=` it holds, a long value no longer hides the variables written after it, and a variable the file could not give back is refused when it is set. The variables are read and changed under a lock ([ReCasaOS/CasaOS-AppManagement#59](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/59)).
- **A session that ran out no longer leaves the dashboard waiting.** When the box refused to renew the session, the page waited without end, and after signing in again in the same tab every screen waited as soon as the new session needed renewing. The calls now fail and the dashboard goes to the sign-in ([ReCasaOS/CasaOS-UI#170](https://github.com/ReCasaOS/CasaOS-UI/pull/170)).
- **The install ends well on a box with Wi-Fi alone.** The closing banner dropped a card named `wlo1` because its name holds `lo`, and the install ended in error after everything was installed ([ReCasaOS/CasaOS-Install#204](https://github.com/ReCasaOS/CasaOS-Install/pull/204)).
- **An update from the dashboard goes on with less than 5GB free.** The question was read from a terminal the update does not have, and it stopped without a word. It now says how much room is left and goes on, and stops with a message under 1GB, before anything is changed ([ReCasaOS/CasaOS-Install#204](https://github.com/ReCasaOS/CasaOS-Install/pull/204)).
- **An rclone that cannot be downloaded leaves the one that was there.** The old one was removed before the new one was downloaded ([ReCasaOS/CasaOS-Install#204](https://github.com/ReCasaOS/CasaOS-Install/pull/204)).
- **The uninstaller removes every container, or keeps their data.** With more than one container it removed none, then deleted AppData under them. Containers are stopped and removed one by one, and when some are left AppData and the images are kept ([ReCasaOS/CasaOS-Install#204](https://github.com/ReCasaOS/CasaOS-Install/pull/204)).

### Proof

Each fix came with a test that failed before it. The CI of the four pull requests passed, and the release runs passed on the three tags. Not looked at: a browser on a box whose session ran out, a real box with Wi-Fi alone, a real uninstall. The install check passed on all 12 legs on the first try (run 42879958527).

## [0.5.124] - 2026-11-10

Components: CasaOS-UI `v0.4.169`. Unchanged from v0.5.123: CasaOS `v0.4.109`, CasaOS-AppManagement `v0.4.99`, CasaOS-Gateway `v0.4.34`, CasaOS-UserService `v0.4.35`, CasaOS-LocalStorage `v0.4.61`, module `virt` `v0.2.3`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **An app's settings show the folders it really uses.** For an app installed from the App Store, the host side of a volume read `/DATA/AppData/$AppID/data`. It now reads `/DATA/AppData/<app name>/data`, which is the folder the app has always used. Saving the settings keeps the app on that same folder. The install window still shows `$AppID` ([ReCasaOS/CasaOS-UI#169](https://github.com/ReCasaOS/CasaOS-UI/pull/169)).

### Proof

The change came with tests, the CI of the pull request passed, and the release run passed on the tag. It was not looked at in a browser, on stubbed answers or on a box. The install check of this release: result added after the check.

## [0.5.123] - 2026-11-10

Components: CasaOS-AppManagement `v0.4.99`, CasaOS-UI `v0.4.168`. Unchanged from v0.5.122: CasaOS `v0.4.109`, CasaOS-Gateway `v0.4.34`, CasaOS-UserService `v0.4.35`, CasaOS-LocalStorage `v0.4.61`, module `virt` `v0.2.3`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **Folders no backup of an app copies.** Settings › Backups has a "Left out" tab: one list for the box, one full path per line, for a share on a NAS or a media library kept somewhere else. A folder an app mounts from inside one of them is left out of every backup of that app, manual or scheduled, and the backup's manifest says so. A restore does not write to it either, even from an older backup that still holds it. The list is part of the box's own backup ([ReCasaOS/CasaOS-AppManagement#58](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/58), [ReCasaOS/CasaOS-UI#168](https://github.com/ReCasaOS/CasaOS-UI/pull/168)).

### Fixed

- **A backup no longer copies the kernel's modules.** A VPN app (wg-easy, Tailscale) mounts `/lib/modules` so it can load a module. The backup took that folder for the app's data and copied all of it, which made the backup very slow. It is now left out, like `/dev` and `/sys` ([ReCasaOS/CasaOS-AppManagement#57](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/57), reported in [ReCasaOS/CasaOS#131](https://github.com/ReCasaOS/CasaOS/issues/131)).

### Not in it

- A folder an app mounts that holds an excluded one (the app mounts `/DATA`, the list has `/DATA/nas`) is left out whole: the copy does not skip only the excluded part.
- Paths are compared as written: a symlink to an excluded folder, and a named volume kept on one, are still copied.
- CasaOS-UI `v0.4.168` also carries the switch that starts a VM with the box ([ReCasaOS/CasaOS-UI#165](https://github.com/ReCasaOS/CasaOS-UI/pull/165)). The module `virt` `v0.2.3` pinned here does not know it yet: the switch is hidden on a VM's page, and the one in the window that creates a VM has no effect until the module is released.

### Proof

Each change came with tests, the CI of the three pull requests passed, and the release runs passed on the two tags. The "Left out" tab was looked at against stubbed answers at desktop and phone widths, not on a box, and no real NAS share was backed up. The install check of this release passes on all 12 legs of the published bundle: Debian 11, 12 and 13, Ubuntu 24.04 and 26.04, Armbian and DietPi (x86, Trixie) and Linux Mint 22.3 under QEMU, and the four Docker legs (amd64 and arm64, Docker current and preinstalled) ([run 42851201889](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42851201889)).

## [0.5.122] - 2026-11-10

Components: CasaOS `v0.4.109`, CasaOS-AppManagement `v0.4.98`, CasaOS-Gateway `v0.4.34`, CasaOS-UserService `v0.4.35`, CasaOS-LocalStorage `v0.4.61`. Unchanged from v0.5.121: CasaOS-UI `v0.4.167`, module `virt` `v0.2.3`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

CasaOS `v0.4.109` is `v0.4.108` with the one fix below, and CasaOS-Gateway `v0.4.34` is `v0.4.33` with the one fix below; the rest of their `main` waits for its own release.

### Fixed

- **A restore puts each folder back where the app has it now, and an uninstall deletes only the app's own data folder.**
  - A restore paired the folders of a backup with the app's folders by their place in the list. It now pairs them by service and by path in the container, and a folder the app no longer has is reported as missing. Removing an app with its data deletes `AppData/<app>` and nothing else ([ReCasaOS/CasaOS-AppManagement#56](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/56)).
- **The first account is created once, and the box says less before a sign-in.**
  - A registration key creates the first account only. An address a sign-in succeeded from keeps its own budget of tries. The picture route serves the pictures of the user folders only, and the user name route asks for a session ([ReCasaOS/CasaOS-UserService#12](https://github.com/ReCasaOS/CasaOS-UserService/pull/12)).
- **A cloud sign-in is accepted only when it was started from this box.**
  - The way back from Google Drive, Dropbox or OneDrive carries a value of the box, and a return without it is refused. The storage is said to be added only once it is saved and mounted ([ReCasaOS/CasaOS#132](https://github.com/ReCasaOS/CasaOS/pull/132)).
- **The gateway keeps running when a service registers its routes while requests are served.**
  - The table of path routes is read and written under a lock ([ReCasaOS/CasaOS-Gateway#11](https://github.com/ReCasaOS/CasaOS-Gateway/pull/11)).
- **Mounting a disk takes the device and the folder as they are.**
  - The device and the mount point reach the mount helper as two arguments, a mount point is always one folder of `/media`, and the helper reads the type of the filesystem as a value ([ReCasaOS/CasaOS-LocalStorage#28](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/28)).

### Proof

Each fix came with a test that failed before it. The CI of the five pull requests passed, and the release runs passed on the five tags. No box was available for a real restore, a real cloud sign-in or a real disk. The install check of this release: result added after the check.

## [0.5.121] - 2026-11-10

Components: CasaOS-AppManagement `v0.4.97`. Unchanged from v0.5.120: CasaOS `v0.4.108`, CasaOS-UI `v0.4.167`, CasaOS-LocalStorage `v0.4.60`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.34`, CasaOS-MessageBus `v0.4.31`, CasaOS-Gateway `v0.4.33`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **The upgradable app list names each app instead of printing a JSON object.**
  - `GET /v2/app_management/apps/upgradable` marshalled the whole i18n title map into `title`, so it read `{"en_us":"Nextcloud"}`. It is now the `en_us` title, or the compose name when there is none, as the update-all planner already did ([ReCasaOS/CasaOS-AppManagement#55](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/55), by OpenDeernet). Reported in [ReCasaOS/CasaOS#129](https://github.com/ReCasaOS/CasaOS/issues/129).

### Proof

The app manager's CI passed on the pull request, and its release run passed on its tag. Nothing in the dashboard reads that endpoint, so there is nothing to see in a browser. The install check passed on all 12 legs on the first try (run 42806845575).

## [0.5.120] - 2026-11-09

Components: CasaOS-Gateway `v0.4.33`, CasaOS-UI `v0.4.167`. Unchanged from v0.5.119: CasaOS `v0.4.108`, CasaOS-AppManagement `v0.4.96`, CasaOS-LocalStorage `v0.4.60`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.34`, CasaOS-MessageBus `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **The snapshots of a ZFS dataset open.**
  - The ZFS tab asked for them as `?params[dataset]=...`, so the box saw no dataset and answered "no such ZFS dataset" for every one ([ReCasaOS/CasaOS-UI#164](https://github.com/ReCasaOS/CasaOS-UI/pull/164)). Reported by se3 in [ReCasaOS/CasaOS#66](https://github.com/ReCasaOS/CasaOS/discussions/66).
- **A long backup error wraps instead of overflowing the card and the notice.**
  - restic and rclone errors are kilobytes of unbroken URLs; the card now keeps four lines (the whole text in the tooltip), and toasts and persistent notices wrap too (CasaOS-UI v0.4.166).

### Changed

- **The HTTPS port can be changed, or turned off, without a restart, and the gateway checks `address=` at start.**
  - The Gateway side of the HTTPS port field in the port settings (the dashboard has had the field since v0.5.116 and keeps it hidden while the gateway has no such route, which was the case until now): `GET` and `PUT /v1/gateway/httpsport`, two changes in a row do not overlap ([ReCasaOS/CasaOS-Gateway#9](https://github.com/ReCasaOS/CasaOS-Gateway/pull/9)).
  - `address=` is checked when the gateway starts and waited for at boot ([ReCasaOS/CasaOS-Gateway#8](https://github.com/ReCasaOS/CasaOS-Gateway/pull/8)).

### Proof

The CI of both Gateway pull requests and of the UI pull request passed, and the Gateway's tests ran with `-race`. No box with a ZFS pool, and no browser on a box with a changed HTTPS port, was available: se3's ZFS pool will tell for the snapshots. The install check passed on all 12 legs on the first try (run 42644976164), and the release runs of CasaOS-Gateway `v0.4.33` and CasaOS-UI `v0.4.167` passed on their tags.

## [0.5.119] - 2026-11-09

Components: CasaOS-AppManagement `v0.4.96`. Unchanged from v0.5.118: CasaOS `v0.4.108`, CasaOS-UI `v0.4.165`, CasaOS-LocalStorage `v0.4.60`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.34`, CasaOS-MessageBus `v0.4.31`, CasaOS-Gateway `v0.4.32`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **A OneDrive backup destination can be saved after the sign-in.**
  - rclone's OneDrive configuration goes on after the token to questions (the kind of connection, which drive) and asks them on the daemon's own terminal, where nobody answers: saving never returned and the dashboard said the rclone daemon was not answering. rclone is now asked not to be interactive; it keeps the token, `drive_id` and `drive_type` the sign-in gave and answers at once ([ReCasaOS/CasaOS-AppManagement#54](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/54)). Reproduced with rclone 1.75.1.
- **The sign-in can be finished when the browser reached rclone itself.**
  - Through a tunnel to the box, rclone takes the code and exits by itself; finishing the sign-in then said no sign-in was waiting while the token was already there. It is now taken ([ReCasaOS/CasaOS-AppManagement#53](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/53)).
  - Both reported in [ReCasaOS/CasaOS#7](https://github.com/ReCasaOS/CasaOS/issues/7).

### Proof

The app manager's CI passed on both pull requests, and its release run passed on its tag. A real Microsoft sign-in followed by a save was not run by us. The install check passed on all 12 legs (run 42636751608).

## [0.5.118] - 2026-11-09

Components: CasaOS-AppManagement `v0.4.95`. Unchanged from v0.5.117: CasaOS `v0.4.108`, CasaOS-UI `v0.4.165`, CasaOS-LocalStorage `v0.4.60`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.34`, CasaOS-MessageBus `v0.4.31`, CasaOS-Gateway `v0.4.32`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **Saving a OneDrive, Google Drive or Dropbox backup destination before the sign-in has finished says so, instead of looking like a dead rclone.**
  - Saved without a token, rclone started its own browser sign-in and waited for a browser the box does not have until the call timed out; the dashboard then showed "the rclone daemon is not answering" although it was running. The destination is now refused at once with "sign in first" ([ReCasaOS/CasaOS-AppManagement#52](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/52)). Reported in [ReCasaOS/CasaOS#7](https://github.com/ReCasaOS/CasaOS/issues/7).

### Added

- **Docker labels of a container are accepted and checked by the app manager** ([ReCasaOS/CasaOS-AppManagement#51](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/51)). The API half only: names the system uses are refused, and `GET /info` lists `labels` under `features`. The dashboard side is not in this release.

### Proof

The app manager's CI passed on both pull requests. The install check passed on all 12 legs (run 42626920644, rerun once after the app manager's release assets were not yet published).

## [0.5.117] - 2026-11-09

Components: CasaOS `v0.4.108`. Unchanged from v0.5.116: CasaOS-UI `v0.4.165`, CasaOS-AppManagement `v0.4.93`, CasaOS-LocalStorage `v0.4.60`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.34`, CasaOS-MessageBus `v0.4.31`, CasaOS-Gateway `v0.4.32`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **An OS upgrade interrupted in the middle of a package's unpack can be resumed.**
  - A kill or a power cut while dpkg unpacks leaves the package half installed. Neither `dpkg --configure -a` nor `apt-get -f install` mends that, and `resume` stopped with `dpkg_broken`.
  - The repair that `resume` runs now unpacks such a package again, first, from the archive already in apt's cache; one whose archive is not there is left to the steps that follow, as before ([ReCasaOS/CasaOS#125](https://github.com/ReCasaOS/CasaOS/pull/125)). It applies to every hop.
  - The upgrade proof from Ubuntu 22.04 to 24.04 found it: the unit was killed while dpkg unpacked libssl3t64. The core leg of that proof passed: the hop from 22.04 to 24.04, its restart and its check.

### Proof

The core's CI passed on the pull request, and its release run passed on its tag. The install check of this release passes on all 12 legs of the published bundle: Debian 11, 12 and 13, Ubuntu 24.04 and 26.04, Armbian and DietPi (x86, Trixie) and Linux Mint 22.3 under QEMU, and the four Docker legs (amd64 and arm64, Docker current and preinstalled) ([run 42622564268](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42622564268)).

The upgrade proof from Ubuntu 22.04 to 24.04, on Ubuntu's 22.04 cloud image under QEMU, passes on both legs ([run 42624706117](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42624706117)):
- **core** (C1–C7): the flag off, the switch, the refresh, the plan and its rehearsal, the refusals, the call-off and the hop itself, its restart and its check. The refresh with another security line (C3b, C3c) is not testable: those are lines of Debian 11.
- **faults** (F1–F4): the unit killed before and after the point of no return, the network cut after it, and a power cut while dpkg upgrades; each is resumed to the end. F2, the kill that left a package half unpacked in v0.5.114, now passes.

## [0.5.116] - 2026-11-09

Components: CasaOS-UI `v0.4.165`. Unchanged from v0.5.115: CasaOS `v0.4.107`, CasaOS-AppManagement `v0.4.93`, CasaOS-LocalStorage `v0.4.60`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.34`, CasaOS-MessageBus `v0.4.31`, CasaOS-Gateway `v0.4.32`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **The storage manager, in the shape of the Backups windows.** Its four tabs are cards with an icon tile, a name, a chip that says where things stand, and rows under it ([ReCasaOS/CasaOS-UI#163](https://github.com/ReCasaOS/CasaOS-UI/pull/163)).
  - **ZFS**: one card per pool with its health, layout, last scan and live read/write rates, the drives as chips; the datasets as a table whose rows open their snapshots in place, with what "own size" and "written since" mean.
  - **Storage**: a card per storage with its tags (OS, Merged, SnapRAID, "80 % full"), its drive and mount point, the bar and what is free; the members of an array as chips, the one that failed in red with Take out.
  - **Merged storage**: CasaOS HD with its sources as a table; SnapRAID as a card with its state, parity, last sync, last check and changes, Sync now in the head.
  - **Drive**: a table with what each drive carries, its SMART health and its temperature.
  - The window takes the width of the Backups one: six columns did not fit in the old 640 px.

### Not in it

- The rare actions stay as buttons rather than a menu; a missing merge source is not listed among the sources; nothing was looked at on a phone.
- The new texts exist in English and French only.

### Proof

The dashboard's CI passed on the pull request (the full suite and the build), and the release run of CasaOS-UI v0.4.165 passed on its tag. The install check of this release passes on all 12 legs of the published bundle: Debian 11, 12 and 13, Ubuntu 24.04 and 26.04, Armbian and DietPi (x86, Trixie) and Linux Mint 22.3 under QEMU, and the four Docker legs (amd64 and arm64, Docker current and preinstalled) ([run 42619142061](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42619142061)).

## [0.5.115] - 2026-11-09

Components: CasaOS-LocalStorage `v0.4.60`, CasaOS-UI `v0.4.164`. Unchanged from v0.5.114: CasaOS `v0.4.107`, CasaOS-AppManagement `v0.4.93`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.34`, CasaOS-MessageBus `v0.4.31`, CasaOS-Gateway `v0.4.32`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **A box with ZFS shows its pools, datasets and snapshots.** A "ZFS" tab appears last in the Storage manager, only on a box that has ZFS with at least one pool; nothing changes on the others. It only reads: nothing in it creates, destroys, rolls back, restores or scrubs ([ReCasaOS/CasaOS-LocalStorage#27](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/27), [ReCasaOS/CasaOS-UI#157](https://github.com/ReCasaOS/CasaOS-UI/pull/157), design [ReCasaOS/CasaOS#124](https://github.com/ReCasaOS/CasaOS/pull/124), asked for in [discussion 66](https://github.com/ReCasaOS/CasaOS/discussions/66)).
  - Per pool: health (green only for ONLINE; a pool whose state cannot be read is grey, never green), the drives and the disk each is on, the last scrub or resilver, capacity, fragmentation, the live read and write rates, and a detail with ZFS's own `status:` / `action:` lines and the tree of its vdevs with their error counters.
  - Per dataset: a bar of what is used, the mount point (or why it is not mounted), what is available, referenced and held by snapshots; the snapshots of a dataset are listed when it is opened (the newest 200).
  - `GET /v1/disks/zfs`, `/v1/disks/zfs/snapshots?dataset=` and `/v1/disks/zfs/io` (CasaOS-LocalStorage `v0.4.60`). Only `zpool list`, `zpool status` and `zfs list` are run, without a shell, with time-outs and one at a time, so that a pool that stopped answering cannot pile processes up. A box without ZFS answers `available: false` and the dashboard shows nothing.

### Not in it

- Checked on a real box only against what a user pasted from OpenZFS 2.4.1 (Ubuntu 26.04): `zpool list`, `zfs list` and `zpool status` of a healthy mirror. A degraded pool, a scrub or resilver in progress, log/cache/spare devices, a volume, a locked dataset and the I/O counters are tested on files written from the OpenZFS documentation, not on a real pool; OpenZFS 2.1, 2.2 and 2.3 were not tried.
- The live rates come from the kernel's counters of each pool (`/proc/spl/kstat/zfs/<pool>/io`); they were not compared with `zpool iostat`.
- The tab was not looked at in a browser.

### Proof

The CI of the three pull requests passed, and the release runs of CasaOS-LocalStorage `v0.4.60` and CasaOS-UI `v0.4.164` passed on their tags. The install check of this release: result added after the check.

## [0.5.114] - 2026-11-09

Components: CasaOS `v0.4.107`. Unchanged from v0.5.113: CasaOS-UI `v0.4.163`, CasaOS-AppManagement `v0.4.93`, CasaOS-LocalStorage `v0.4.59`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.34`, CasaOS-MessageBus `v0.4.31`, CasaOS-Gateway `v0.4.32`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **The plan of the upgrade from Ubuntu 22.04 to 24.04 is no longer blocked on a cloud image.**
  - Ubuntu's cloud images record the archive's priority, `required`, for libdb5.3, libext2fs2, libssl3, libtirpc3 and usrmerge, and the plan refused to remove a required package.
  - These are noble's 64-bit time_t renames (each `…t64` is installed by the same upgrade) and usrmerge, which noble no longer needs. The plan and the guard of the hop now let them through when the successor is installed; any other required removal still stops ([ReCasaOS/CasaOS#123](https://github.com/ReCasaOS/CasaOS/pull/123)).
  - The first upgrade proof on the Ubuntu 22.04 cloud image found it: the install, the switch and the refresh passed, the plan was blocked.

### Proof

The core's CI passed on its pull request, and its release run passed on its tag. The install check of this release passes on all 12 legs of the published bundle: Debian 11, 12 and 13, Ubuntu 24.04 and 26.04, Armbian and DietPi (x86, Trixie) and Linux Mint 22.3 under QEMU, and the four Docker legs (amd64 and arm64, Docker current and preinstalled) ([run 42609241103](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42609241103)).

The upgrade proof from Ubuntu 22.04 to 24.04 ([run 42611438391](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42611438391)): the core leg passes, C1–C7, the hop included. The faults leg fails on F2: the unit was killed while dpkg unpacked libssl3t64, and the repair stopped with `dpkg_broken`. F1, F3 and F4 pass. Fixed in v0.5.117.

## [0.5.113] - 2026-11-09

Components: CasaOS `v0.4.106`, CasaOS-UI `v0.4.163`, CasaOS-AppManagement `v0.4.93`. Unchanged from v0.5.112: CasaOS-LocalStorage `v0.4.59`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.34`, CasaOS-MessageBus `v0.4.31`, CasaOS-Gateway `v0.4.32`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **A signed-in account could read a service's private routes as the box itself.** `GET /v1/sys/proxy` fetched the address the "add a link" panel gave it with CasaOS-Common's HTTP helpers, which add the internal secret to any request aimed at loopback, and relayed the whole response ([ReCasaOS/CasaOS#122](https://github.com/ReCasaOS/CasaOS/pull/122)).
  - The route now sends a plain request, accepts `http` and `https` addresses only (400 otherwise), and gives back only the status the address answered with. The panel reads nothing else.
  - A test shows the service receiving no `Authorization` header; it failed before the change.

### Added

- **An app that shows nothing in the dashboard's frame says why.** With "open apps in the dashboard" on, an app that forbids framing, serves an HTTPS certificate the browser does not trust, or is served over plain HTTP under an HTTPS dashboard opened as an empty dialog. The box now asks the app, the dashboard says which of the three it is and offers "Open in a new tab", and that app opens in a tab from then on ([ReCasaOS/CasaOS-AppManagement#47](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/47), [ReCasaOS/CasaOS-UI#151](https://github.com/ReCasaOS/CasaOS-UI/pull/151)).
  - `GET /v2/app_management/web/frame-check`; a box without it changes nothing in the dashboard.
- **Follow a running backup, and stop it.** CasaOS-AppManagement `v0.4.93` serves what the dashboard of v0.5.111 and v0.5.112 (CasaOS-UI `v0.4.162`) already asks for: what is copied, how fast, how much out of how much, and a Stop button (`GET /backup/running`, `POST /backup/running/{backup_id}/stop`) ([ReCasaOS/CasaOS-AppManagement#50](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/50), [ReCasaOS/CasaOS-UI#155](https://github.com/ReCasaOS/CasaOS-UI/pull/155)). That dashboard tolerates an AppManagement without the routes, and had nothing to show without them.

### Not in it

- The frame check is checked on the handler against a real box's apps (NiFi, Jellyfin) and in the dashboard's tests, not in a browser with both parts deployed.
- The live progress of a backup was not run on a real box.
- The upgrade from Ubuntu 22.04 to 24.04 of v0.5.112 is still unproven on a real guest.

### Proof

The CI of the three pull requests passed, and the release runs of CasaOS `v0.4.106`, CasaOS-AppManagement `v0.4.93` and CasaOS-UI `v0.4.163` passed on their tags. The install check of this release: result added after the check.

## [0.5.112] - 2026-11-09

Components: CasaOS `v0.4.105`. Unchanged from v0.5.111: CasaOS-UI `v0.4.162`, CasaOS-AppManagement `v0.4.92`, CasaOS-LocalStorage `v0.4.59`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.34`, CasaOS-MessageBus `v0.4.31`, CasaOS-Gateway `v0.4.32`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **The upgrade from Ubuntu 22.04 to 24.04.** A box on Ubuntu 22.04 gets a plan and can run the hop, as one on 24.04 does to 26.04 ([ReCasaOS/CasaOS#121](https://github.com/ReCasaOS/CasaOS/pull/121)).
  - The hop runs the whole upgrade in one step, as `do-release-upgrade` does, and takes Ubuntu's phased updates.
  - apt's simulation in the image `ubuntu:22.04` goes through: 90 packages upgraded, 14 new, 9 removed (the 64-bit time_t renames and usrmerge), none of which stops the plan.
  - The hop is offered only while Canonical offers it (`meta-release-lts`), as for 26.04.

### Proof

The core's suite passed on Linux and its CI passed on the pull request. The install check of this release passes on all 12 legs of the published bundle: Debian 11, 12 and 13, Ubuntu 24.04 and 26.04, Armbian and DietPi (x86, Trixie) and Linux Mint 22.3 under QEMU, and the four Docker legs (amd64 and arm64, Docker current and preinstalled) ([run 42597871408](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42597871408)).

The upgrade proof from Ubuntu 22.04 to 24.04 ([run 42599591491](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42599591491)) fails at C4: the install, the switch and the refresh pass, and the plan is blocked on five required packages of the cloud image. Fixed in v0.5.114.

## [0.5.111] - 2026-11-09

Components: CasaOS-UI `v0.4.162`. Unchanged from v0.5.110: CasaOS `v0.4.104`, CasaOS-AppManagement `v0.4.92`, CasaOS-LocalStorage `v0.4.59`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.34`, CasaOS-MessageBus `v0.4.31`, CasaOS-Gateway `v0.4.32`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **Backups › Destinations as cards.** Each destination is a card: an icon tile, the name with a chip that says where it stands ("Repository checked", "Check failed", "Reachable", "Not checked yet"), the restic lines under it. Check and Restore stay as buttons; the restic choices and Forget go into a menu, since six pills in a row said nothing. "This box" takes one line, its destination preselected. The new-destination form is a grid: the options a backend usually wants are fields labelled with rclone's own key, in monospace, so the names that make a destination work stay in view; only a row added by hand has its key typed ([ReCasaOS/CasaOS-UI#156](https://github.com/ReCasaOS/CasaOS-UI/pull/156)).

### Not in it

- The new-destination card does not fold, and the type of an existing destination is not shown: the API does not give it.
- The new texts exist in English and French only.
- Checked against stubbed answers at desktop and phone widths, not on a box.

### Proof

The dashboard's CI passed on the pull request (the full suite and the build), and the release run of CasaOS-UI v0.4.162 passed on its tag. The install check of this release passes on all 12 legs of the published bundle: Debian 11, 12 and 13, Ubuntu 24.04 and 26.04, Armbian and DietPi (x86, Trixie) and Linux Mint 22.3 under QEMU, and the four Docker legs (amd64 and arm64, Docker current and preinstalled) ([run 42590600326](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42590600326)).

## [0.5.110] - 2026-11-09

Components: CasaOS `v0.4.104`, CasaOS-UI `v0.4.161`, CasaOS-AppManagement `v0.4.92`. Unchanged from v0.5.109: CasaOS-LocalStorage `v0.4.59`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.34`, CasaOS-MessageBus `v0.4.31`, CasaOS-Gateway `v0.4.32`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **The master of a fleet shows the backups of all its boxes, can start them and can verify them.**
  - A Backups tab lists every box with the state of each app and destination (ok, failed, late, never run, suspended during an OS upgrade, unknown), when it last ran, and whether it is running now. A box is never shown green when it is offline, out of date or unreadable.
  - From the master: back up now (one box or several), verify a backup by reading it back, check a restic repository, and set how often the boxes verify by themselves (off by default).
  - Notifications come from the master only, with the name of the box: a failed or late backup, a failed verification.
  - Apps whose scheduled backup is fine show a green badge, on the dashboard and in the fleet's container list. Apps without a schedule show none ([ReCasaOS/CasaOS-AppManagement#49](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/49), [ReCasaOS/CasaOS#119](https://github.com/ReCasaOS/CasaOS/pull/119), [ReCasaOS/CasaOS-UI#154](https://github.com/ReCasaOS/CasaOS-UI/pull/154)).

### Fixed

- A scheduled backup recorded when its tick began instead of when it began itself, which could show hours of duration on the app's tile.

### Proof

The CI of the three pull requests passed, and the release runs of CasaOS `v0.4.104` and CasaOS-UI `v0.4.161` passed on their tags; the release run of CasaOS-AppManagement `v0.4.92` failed once on a test that races with its own cancellation and passed on re-run. Not proven: a fleet of real boxes, and a real restic repository check from the master. Install check: result added after the check.

## [0.5.109] - 2026-11-09

Components: CasaOS-UI `v0.4.160`, CasaOS-AppManagement `v0.4.91`. Unchanged from v0.5.108: CasaOS `v0.4.103`, CasaOS-LocalStorage `v0.4.59`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.34`, CasaOS-MessageBus `v0.4.31`, CasaOS-Gateway `v0.4.32`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **A OneDrive backup destination signs in from the dashboard, as Google Drive and Dropbox do.** Until now it took a token, a `drive_id` and a `drive_type` copied from `rclone config` on a computer that has a browser.
  - The person opens Microsoft's sign-in page and pastes back the address of the page that then fails to load. The box finishes the sign-in, then asks Microsoft which drive the account has (`/me/drive`) and fills in its `drive_id` and `drive_type` ([ReCasaOS/CasaOS-AppManagement#48](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/48), [ReCasaOS/CasaOS-UI#153](https://github.com/ReCasaOS/CasaOS-UI/pull/153)).
  - Microsoft's global cloud only: OneDrive in China or for the US government keeps the manual steps.
- **Each box's card in the fleet shows its network rate** ([ReCasaOS/CasaOS-UI#152](https://github.com/ReCasaOS/CasaOS-UI/pull/152)).

### Fixed

- The French button "Connect OneDrive" read "Connectez Google Drive". It now reads "Connecter OneDrive".

### Proof

The CI of both pull requests passed, and the release runs of CasaOS-AppManagement `v0.4.91` and CasaOS-UI `v0.4.160` passed on their tags. Not proven: a sign-in with a real Microsoft account. The install check of this release passes on all 12 legs of the published bundle, each on its first attempt: Debian 11, 12 and 13, Ubuntu 24.04 and 26.04, Armbian and DietPi (x86, Trixie) and Linux Mint 22.3 under QEMU, and the four Docker legs (amd64 and arm64, Docker current and preinstalled) ([run 42564185090](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42564185090)).

## [0.5.108] - 2026-11-09

Components: CasaOS `v0.4.103`. Unchanged from v0.5.107: CasaOS-UI `v0.4.159`, CasaOS-AppManagement `v0.4.90`, CasaOS-LocalStorage `v0.4.59`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.34`, CasaOS-MessageBus `v0.4.31`, CasaOS-Gateway `v0.4.32`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **The upgrade from Ubuntu 24.04 to 26.04 no longer stops on the new name of a root login setting.**
  - OpenSSH 9.6 of 24.04 prints `permitrootlogin without-password`; OpenSSH 10.2 of 26.04 prints `prohibit-password`, the other name of the same setting. Block 7 compared them as text and stopped before the restart.
  - For that hop, the comparison reads both names as one setting; any other change still stops it. The Debian upgrades are unchanged ([ReCasaOS/CasaOS#118](https://github.com/ReCasaOS/CasaOS/pull/118)).
  - The fourth upgrade proof on the Ubuntu 24.04 cloud image found it, after the whole upgrade to 26.04 had gone through.

### Proof

The core's CI passed on its pull request. The release run of v0.5.107, its install check included, passed. The install check of this release passes on all 12 legs of the published bundle; the Ubuntu 24.04 and 26.04 and Linux Mint legs passed on re-run, after their first attempt timed out on archive.ubuntu.com ([run 42553870901](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42553870901)). The upgrade proof from Ubuntu 24.04 to 26.04 passes on both legs, on the Ubuntu 24.04 cloud image under QEMU ([run 42573083461](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42573083461)): the switch, the refresh, the plan, the rehearsal, the refusals, the call-off and the hop to 26.04, its restart and its check (kernel 6.8 to 7.0); the unit killed before and after the point of no return, each repaired by `resume`. That run aimed the network cut and the power cut at block 6, where a hop in one step has no work; with the proof aimed at block 5 ([ReCasaOS/CasaOS-Install#169](https://github.com/ReCasaOS/CasaOS-Install/pull/169)), the faults leg passes all four faults ([run 42585409170](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42585409170)): the hop reaches its restart with the network cut after its point of no return, and a power cut in block 5 with dpkg at work is repaired by `resume`, to 26.04 and its check. A first proof run ([run 42557679275](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42557679275)) passed the same core leg; its unit killed after the point of no return failed on the proof itself, which asked for the restart again after a guest that had already restarted in 15 s.

## [0.5.107] - 2026-11-08

Components: CasaOS `v0.4.102`. Unchanged from v0.5.106: CasaOS-UI `v0.4.159`, CasaOS-AppManagement `v0.4.90`, CasaOS-LocalStorage `v0.4.59`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.34`, CasaOS-MessageBus `v0.4.31`, CasaOS-Gateway `v0.4.32`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **The upgrade from Ubuntu 24.04 to 26.04 runs in one step, as `do-release-upgrade` does.**
  - The minimal step first (`apt-get upgrade`, as Debian's release notes say) installed tcpdump of 26.04 while systemd of 24.04 was still in place. Its `systemd-sysusers` refused the new tcpdump's user file, and the upgrade stopped after its point of no return.
  - Block 5 now runs the whole upgrade (`dist-upgrade`) for that hop. The Debian upgrades keep their minimal step ([ReCasaOS/CasaOS#117](https://github.com/ReCasaOS/CasaOS/pull/117)).
  - The third upgrade proof on the Ubuntu 24.04 cloud image found it. The switch, the refresh, the plan, the rehearsal, the refusals and the call-off passed; the hop stopped there.

### Proof

The core's CI passed on its pull request, and its release run passed on its tag. The release run of v0.5.106, its install check included, passed. The install check and the upgrade proof of this release: results added after them.

## [0.5.106] - 2026-11-08

Components: CasaOS `v0.4.101`. Unchanged from v0.5.105: CasaOS-UI `v0.4.159`, CasaOS-AppManagement `v0.4.90`, CasaOS-LocalStorage `v0.4.59`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.34`, CasaOS-MessageBus `v0.4.31`, CasaOS-Gateway `v0.4.32`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **The upgrade from Ubuntu 24.04 to 26.04 includes the phased updates, as `do-release-upgrade` does.** Ubuntu hands some updates out in waves, and holds one at 0% when it halts it. apt deferred such an update (`software-properties-common`, which every cloud image has) and would have left it on 24.04. With v0.5.105 the plan of such a box stopped at "apt's output was not understood" (`plan_unparsed`). The plan's simulations and the upgrade now include them, as ubuntu-release-upgrader does since 2024 (LP: #2045784) and as the refresh already did. The Debian upgrades are unchanged ([ReCasaOS/CasaOS#116](https://github.com/ReCasaOS/CasaOS/pull/116)).
  - The second upgrade proof on the Ubuntu 24.04 cloud image found it. The switch, the refusals and the refresh passed, and so did the move of sudo fixed in v0.5.105. The plan stopped there.

### Proof

The core's CI passed on its pull request, and its release run passed on its tag. The release run of v0.5.105, its install check included, passed. The install check and the upgrade proof of this release: results added after them.

## [0.5.105] - 2026-11-08

Components: CasaOS `v0.4.100`. Unchanged from v0.5.104: CasaOS-UI `v0.4.159`, CasaOS-AppManagement `v0.4.90`, CasaOS-LocalStorage `v0.4.59`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.34`, CasaOS-MessageBus `v0.4.31`, CasaOS-Gateway `v0.4.32`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **An Ubuntu 24.04 box that has sudo gets its plan to 26.04.** Every cloud image of Ubuntu has sudo. The upgrade moves it to sudo-rs, which ends apt's simulation on `E: Conf Broken sudo-common` as well, while the real upgrade goes through (sudo-rs in place, `sudo` works, `dpkg --audit` clean). With v0.5.104 such a box got "the simulation failed" (`sandbox_solver_failed`). The plan and the runbook now let that error through for that hop only, as they do for coreutils ([ReCasaOS/CasaOS#115](https://github.com/ReCasaOS/CasaOS/pull/115)).
  - The first upgrade proof on the Ubuntu 24.04 cloud image found it: the switch, the refusals and the refresh passed, and the plan stopped there.

### Proof

The core's CI passed on its pull request, and its release run passed on its tag. The install check of v0.5.104 passed on all 12 legs. The install check and the upgrade proof of this release: results added after them.

## [0.5.104] - 2026-11-08

Components: CasaOS `v0.4.99`, CasaOS-UI `v0.4.159`. Unchanged from v0.5.103: CasaOS-AppManagement `v0.4.90`, CasaOS-LocalStorage `v0.4.59`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.34`, CasaOS-MessageBus `v0.4.31`, CasaOS-Gateway `v0.4.32`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **The upgrade from Ubuntu 24.04 to Ubuntu 26.04 (beta).** Until now an Ubuntu 24.04 box got "a plan cannot be made" (`hop_not_planned`). It now gets a plan, a runbook and a run, with the apt blocks of the Debian hops ([ReCasaOS/CasaOS#112](https://github.com/ReCasaOS/CasaOS/pull/112)).
  - **Only when Canonical offers it.** The plan first reads Canonical's list of the upgrades it offers (`meta-release-lts`), as `do-release-upgrade` does. A hop that is not in it, or that the list says is not supported, is refused (`not_offered`). The same goes for a list that cannot be read ([ReCasaOS/CasaOS#110](https://github.com/ReCasaOS/CasaOS/pull/110)).
  - **Ubuntu's sources are read and rewritten.** This covers `sources.list` and `ubuntu.sources`, with `-updates` and `-security` moved and `-backports` left out. Two cases are refused ([ReCasaOS/CasaOS#109](https://github.com/ReCasaOS/CasaOS/pull/109)):
    - Ubuntu Pro (`esm.ubuntu.com`), whose sources Ubuntu's `pro` tool rewrites during an upgrade;
    - a line of another distribution's archive.
  - **The move of coreutils to rust-coreutils is let through.** It ends apt's simulation of the full upgrade on `E: Conf Broken coreutils-from-uutils`, while the real upgrade goes through. The plan and the runbook let that one error through for that hop only.
  - **The check of DSA host keys covers this hop.** Ubuntu 26.04 has OpenSSH 10.2 ([ReCasaOS/CasaOS#114](https://github.com/ReCasaOS/CasaOS/pull/114)).
  - **The upgrade guide says the new refusals**, in English and French ([ReCasaOS/CasaOS-UI#150](https://github.com/ReCasaOS/CasaOS-UI/pull/150)).

### Fixed

- **The readiness report no longer flakes when it ends exactly at its time limit.** A timeout at the end of the report's time is `not_finished` ([ReCasaOS/CasaOS#105](https://github.com/ReCasaOS/CasaOS/pull/105)).

### Not in it

- **No hop from Ubuntu 24.04 to 26.04 has been run on a real machine yet.**
  - What was run: in the images `ubuntu:24.04` and `ubuntu:26.04`, apt's real simulations, a real `upgrade --without-new-pkgs` then `dist-upgrade` that ended on 26.04.1, and the core's whole test suite under rust-coreutils.
  - The upgrade proof (os-upgrade-proof) has no Ubuntu leg yet. Until it does, the runbook says that no such hop was measured.
- **The upgrade from Ubuntu 22.04 to 24.04 is not planned yet** (`hop_not_planned`).
- **Until 2026-11-28 the readiness report warns** that the upgrade to 26.04 is held back (`hold_until`).

### Proof

The core's CI passed on each pull request, and its release run passed on its tag. The dashboard's CI (lint, the full suite and the build) passed on its pull request, and its release run passed on its tag. The install check of this release: result added after the check.

## [0.5.103] - 2026-11-08

Components: CasaOS-UI `v0.4.158`. Unchanged from v0.5.102: CasaOS `v0.4.98`, CasaOS-AppManagement `v0.4.90`, CasaOS-LocalStorage `v0.4.59`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.34`, CasaOS-MessageBus `v0.4.31`, CasaOS-Gateway `v0.4.32`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **A backup in progress is no longer "Succeeded".** The Backups card of the beta dashboard read only the runs that had finished: while the next app was being copied it still said the last one succeeded. It now says "Running", with the app and its percentage, and reads the runs again as soon as the copy ends ([ReCasaOS/CasaOS-UI#149](https://github.com/ReCasaOS/CasaOS-UI/pull/149)).
- **A backup's progress card no longer says "Installing".** It read "Installing Backing up casaos-system"; it now reads "Backing up this box", and the toasts at the end name the box the same way ([ReCasaOS/CasaOS-UI#149](https://github.com/ReCasaOS/CasaOS-UI/pull/149)).
- **Backups › Schedules says when the next run really comes.** The box checks every minute, so a schedule that never ran goes off within a minute of saving and a missed slot is caught up within one; "at the next check, a slot was missed" now says that. An app icon that does not load shows the app's initial, a cut app name has a tooltip, and "apps stopped during the copy" is left out when only this box is chosen ([ReCasaOS/CasaOS-UI#149](https://github.com/ReCasaOS/CasaOS-UI/pull/149)).
- **The install retries a 5xx from GitHub.** Its downloads (components, rclone, restic, the module catalogue, the uninstall script) failed at once on a 502, 503 or 504; they now retry, and a 404 still fails at once ([ReCasaOS/CasaOS-Install#166](https://github.com/ReCasaOS/CasaOS-Install/pull/166)).

### Not in it

- Saving a new schedule still backs up within a minute, with the apps stopped when that option is on, whatever time was chosen: the dashboard now says so, the scheduler is unchanged.
- A dashboard opened while a backup runs says "Running" only from the next progress event: the box does not list the copies in progress.

### Proof

The dashboard's CI passed on the pull request (lint, the full suite and the build) and the release run passed on its tag. The fixes were checked by the test suite, not on a box. The install check of this release passes on all 12 legs of the published bundle, each on its first attempt: Debian 11, 12 and 13, Ubuntu 24.04 and 26.04, Armbian and DietPi (x86, Trixie) and Linux Mint 22.3 under QEMU, and the four Docker legs (amd64 and arm64, Docker current and preinstalled) ([run 42498650796](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42498650796)).

## [0.5.102] - 2026-11-08

Components: CasaOS-UI `v0.4.157`. Unchanged from v0.5.101: CasaOS `v0.4.98`, CasaOS-AppManagement `v0.4.90`, CasaOS-LocalStorage `v0.4.59`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.34`, CasaOS-MessageBus `v0.4.31`, CasaOS-Gateway `v0.4.32`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **The Account menu has its own width again.** Since v0.5.100 it opened as wide as the settings menu on a PC, nearly the whole window, with its fields in a narrow column; only the settings menu is wide now ([ReCasaOS/CasaOS#106](https://github.com/ReCasaOS/CasaOS/issues/106), [ReCasaOS/CasaOS-UI#148](https://github.com/ReCasaOS/CasaOS-UI/pull/148)).
- **The top bar's menus cover the beta dashboard.** With the beta dashboard, the gear chips of the system apps, the NEW and update chips and the "Built into CasaOS." tip showed on top of the open Account and Settings menus. The beta dashboard now sits under the top bar, as the classic one does ([ReCasaOS/CasaOS#107](https://github.com/ReCasaOS/CasaOS/issues/107), [ReCasaOS/CasaOS-UI#148](https://github.com/ReCasaOS/CasaOS-UI/pull/148)).

### Proof

The dashboard's CI passed on the pull request (lint, the full suite and the build) and the release run passed on its tag. Both fixes were checked in the dashboard against stubbed answers at 1400 px, not on a box. The install check of this release passes on all 12 legs of the published bundle: Debian 11, 12 and 13, Ubuntu 24.04 and 26.04, Armbian and DietPi (x86, Trixie) and Linux Mint 22.3 under QEMU, and the four Docker legs (amd64 and arm64, Docker current and preinstalled) ([run 42474317775](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42474317775)). The Mint and Armbian legs were red on their first attempt on a 504 from GitHub during the install (a component tarball, the default app store) and green when run again; the bundle itself was assembled only once the downloads of the release script retried a 5xx ([ReCasaOS/CasaOS-Install#162](https://github.com/ReCasaOS/CasaOS-Install/pull/162)).

## [0.5.101] - 2026-11-08 (not published)

Components: CasaOS-UI `v0.4.156`, CasaOS-AppManagement `v0.4.90`. Unchanged from v0.5.100: CasaOS `v0.4.98`, CasaOS-LocalStorage `v0.4.59`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.34`, CasaOS-MessageBus `v0.4.31`, CasaOS-Gateway `v0.4.32`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **The size of each backup run.** AppManagement measures what a backup reads on the box as the copy goes (a file's size, the files under a folder added up, whichever engine carries it) and keeps it on the run's record and in the API (`bytes`; 0 for a restore and for runs made before this release) ([ReCasaOS/CasaOS-AppManagement#46](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/46)).

### Changed

- **Backups › Schedules as cards.** The tab was a flat list of checkboxes. Each schedule is now a card: a head that says when, where and what ("Every day at 03:00 to offsite", "This box and 6 apps, the last 7 are kept") with its switch; a body that opens on demand with the apps as tiles (All / None, "6 of 15") and the destination, frequency, time, keep and stop-the-apps choices. Under them, the next run by the server's own rule (a missed slot says "at the next check") and the last one: when, how long the batch took, how much it read and whether it succeeded ([ReCasaOS/CasaOS-UI#145](https://github.com/ReCasaOS/CasaOS-UI/pull/145)).
- **The left column of the beta dashboard.** Needs attention, Storage, Backups and Fleet each had their own layout. The four cards now share one: a head with an icon tile, the title and a chip that says the essential (`2`, `3 healthy`, `Succeeded`, `4 of 6 boxes online`); rows with a coloured dot and the value at the right; a foot with the action. Needs attention wears a ring in the colour of its worst alert and shrinks to its head with "All good". Backups says how long the last go took, how much it read and where it went, and when the next scheduled one comes ([ReCasaOS/CasaOS-UI#147](https://github.com/ReCasaOS/CasaOS-UI/pull/147)).

### Not in it

- A run made before this release has no size: the dashboard shows none for it.
- The Fleet card does not say for how long a box has been offline.
- The new texts exist in English and French only.
- Both dashboard changes were checked against stubbed answers at desktop and phone widths, not on a box.

### Proof

The dashboard's CI passed on both pull requests (the full suite and the build); AppManagement's suite ran on Linux in the pull request's CI, and both release runs passed on their tags. This release was never published: its release run ([run 42469726811](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42469726811)) failed four times on GitHub's 504s of 8 November while downloading the component tarballs, before the bundle's downloads learnt to retry ([ReCasaOS/CasaOS-Install#162](https://github.com/ReCasaOS/CasaOS-Install/pull/162)). Everything listed here shipped in v0.5.102.

## [0.5.100] - 2026-11-08

Components: CasaOS `v0.4.98`, CasaOS-UI `v0.4.155`. Unchanged from v0.5.99: CasaOS-AppManagement `v0.4.89`, CasaOS-LocalStorage `v0.4.59`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.34`, CasaOS-MessageBus `v0.4.31`, CasaOS-Gateway `v0.4.32`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **The upgrade from Debian 12 to Debian 13.** A Debian 12 box got "a plan cannot be made" (hop_not_planned): it now gets a plan, a runbook and a run, with the blocks of the hop from Debian 11 ([ReCasaOS/CasaOS#104](https://github.com/ReCasaOS/CasaOS/pull/104)).
  - The sources in the deb822 form (`.sources` files, the form of Debian's cloud images) are read and rewritten stanza by stanza; Docker's `docker.sources` is put aside whole, and a file that mixes Debian and another source is refused. A list given by `mirror+file:///etc/apt/mirrors/debian.list` is judged by its addresses ([ReCasaOS/CasaOS#103](https://github.com/ReCasaOS/CasaOS/pull/103)).
  - Four checks from the release notes of Debian 13: an SSH server whose host keys are all DSA is refused (a warning when only some are); an encrypted disk without `systemd-cryptsetup`, a `/etc/sysctl.conf` Debian 13 no longer reads, and `/tmp` turning into a tmpfs are warned.
- **The upgrade guide says why no plan can be made**, with a button to ask again, where it pointed at details that were hidden ([ReCasaOS/CasaOS-UI#144](https://github.com/ReCasaOS/CasaOS-UI/pull/144)).
- **Debian and Ubuntu derivatives** ([ReCasaOS/CasaOS-Install#155](https://github.com/ReCasaOS/CasaOS-Install/pull/155), [ReCasaOS/CasaOS#102](https://github.com/ReCasaOS/CasaOS/pull/102)).
  - On Linux Mint, LMDE, Pop!_OS, Zorin or elementary, the installer adds Docker's own repository for the base release instead of running get.docker.com, which picked the wrong one; with no base release named, it stops at the Docker step and says to install Docker by hand.
  - A first install stops on a Proxmox VE host (`--allow-proxmox-host` goes on anyway), Proxmox Backup Server, Proxmox Mail Gateway and TrueNAS SCALE; OpenMediaVault is warned. An existing installation is updated anyway, with a warning.
  - The anonymous statistics gain `os_variant` (Raspberry Pi OS, Armbian, DietPi, Proxmox and the others, from fixed marker files), listed in the README. Raspberry Pi OS 32-bit is told once that Docker 28 is its last.
  - The README lists the supported systems; the install check gains Armbian, DietPi and Linux Mint legs.

### Not in it

- No hop from Debian 12 to 13 was run on a real machine: the runbook says so. The upgrade proof (os-upgrade-proof) still runs the hop from Debian 11 only.

### Proof

The core's suite passed on Linux before each pull request, and the release runs of CasaOS v0.4.98 and CasaOS-UI v0.4.155 passed on their tags. The install check of this release passes on all 12 legs of the published bundle: Debian 11, 12 and 13, Ubuntu 24.04 and 26.04, Armbian and DietPi (x86, Trixie) and Linux Mint 22.3 under QEMU, and the four Docker legs (amd64 and arm64, Docker current and preinstalled) ([run 42463202631](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42463202631)). The Mint leg was red in the release run ([run 42460138142](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42460138142)) on its own check, not on the install ([ReCasaOS/CasaOS-Install#158](https://github.com/ReCasaOS/CasaOS-Install/pull/158)). The hop from Debian 12 to 13 itself was not run on a machine.

## [0.5.99] - 2026-11-07

Components: CasaOS-UI `v0.4.154`. Unchanged from v0.5.98: CasaOS `v0.4.96`, CasaOS-AppManagement `v0.4.89`, CasaOS-LocalStorage `v0.4.59`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.34`, CasaOS-MessageBus `v0.4.31`, CasaOS-Gateway `v0.4.32`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **The operating system badge shows whatever the end of support.** It was the only way into the operating system window and its upgrade guide, and it appeared only when security support had ended or ended within 180 days: a Debian 12, supported by Debian LTS until 30 June 2028, could not reach the upgrade to Debian 13 before January 2028. Every Debian or Ubuntu the core knows now has the badge: a quiet one that says until when the system is supported ("System supported until 30 June 2028"), or "Operating system" when the core gives no date; amber and red stay for an end that is near or past. The window says the same date as a success message. Variants such as Raspberry Pi OS and systems the core does not know still have none ([ReCasaOS/CasaOS-UI#143](https://github.com/ReCasaOS/CasaOS-UI/pull/143)).

### Not in it

- The quiet badge was not seen in a browser, in either theme, nor the upgrade guide run from it on a real Debian 12.

### Proof

The dashboard's suite (7961 tests) passed before the pull request, and its release run passed on the tag. The install check of this release passes on all 9 legs of the published bundle: Debian 11, 12 and 13 and Ubuntu 24.04 and 26.04 under QEMU, and the four Docker legs (amd64 and arm64, Docker current and preinstalled) ([run 42418090586](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42418090586)).

## [0.5.98] - 2026-11-07

Components: CasaOS-UI `v0.4.153`. Unchanged from v0.5.97: CasaOS `v0.4.96`, CasaOS-AppManagement `v0.4.89`, CasaOS-LocalStorage `v0.4.59`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.34`, CasaOS-MessageBus `v0.4.31`, CasaOS-Gateway `v0.4.32`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **The settings menu reads as three cards.** Display, System and Updates each sit on a raised card with hairlines between the rows, the icons on a small tile, and the Configure and Change buttons on a light tint instead of a dark pill lost on the dark panel. On a phone every control of the menu reaches 44 px, which the accessibility pass of v0.5.93 had missed ([ReCasaOS/CasaOS-UI#141](https://github.com/ReCasaOS/CasaOS-UI/pull/141)).
- **The settings windows on a phone, and in the light theme.** Already in v0.5.95 and not noted there: Backups, Alerts, Update, Modules, Fleet and the other settings windows have 44 px controls on a phone, named remove buttons, a backup history that keeps Restore on the screen, and their sections on cards ([ReCasaOS/CasaOS-UI#134](https://github.com/ReCasaOS/CasaOS-UI/pull/134)). Those cards were white on white in the light theme; this release gives them a grey of their own.

### Not in it

- Seen on a mock at 1100, 800 and 390 px in both themes, not on a real box or a touch screen.

### Proof

The dashboard's suite and build passed on the pull request and on main. The install check of this release passes on all 9 legs of the published bundle: Debian 11, 12 and 13 and Ubuntu 24.04 and 26.04 under QEMU, and the four Docker legs (amd64 and arm64, Docker current and preinstalled) ([run 42413680875](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42413680875)).

## [0.5.97] - 2026-11-07

Components: CasaOS `v0.4.96`, CasaOS-UI `v0.4.152`. Unchanged from v0.5.96: CasaOS-AppManagement `v0.4.89`, CasaOS-LocalStorage `v0.4.59`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.34`, CasaOS-MessageBus `v0.4.31`, CasaOS-Gateway `v0.4.32`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **Remote access: reach the box from a phone or PC, from anywhere.** In the settings, "Remote access" puts the box on a private network at the ReCasaOS relay. No domain is needed, no port is opened and nothing is exposed on the internet. Then:
  - "Add a phone or PC" gives a short code. In the official Tailscale app, choose a custom server (the relay), log in, and type the code on the page that opens. The window shows the steps for iPhone, Android, Windows and Mac.
  - The box's address on that network opens its dashboard.
  - Devices stay until removed, from the same window.
  - A fleet master has remote access too, and lists every box of the fleet with its address. Each box now tells its master its dashboard's port.
  - Joining a fleet, disabling remote access or disabling a master asks for confirmation first, because the devices lose access.
  - Links: [ReCasaOS/CasaOS#101](https://github.com/ReCasaOS/CasaOS/pull/101), [ReCasaOS/CasaOS-UI#140](https://github.com/ReCasaOS/CasaOS-UI/pull/140). The relay side is in [ReCasaOS/ReCasaOS-Relay#3](https://github.com/ReCasaOS/ReCasaOS-Relay/pull/3) (relay v0.5.0, deployed on relay.recasaos.org).

### Not in it

- Not tried yet with a real phone. The relay's end-to-end tests drive real Tailscale clients through the code page in CI; the iPhone and Android menus come from Tailscale's documentation.
- A relay older than v0.5.0 (self-hosted and not updated) refuses remote access with a message saying so.

### Proof

The core's Go suite (with -race) and the dashboard's suite and build passed on both pull requests and on main. The install check of this release passes on all 9 legs of the published bundle: Debian 11, 12 and 13 and Ubuntu 24.04 and 26.04 under QEMU, and the four Docker legs (amd64 and arm64, Docker current and preinstalled) ([run 42401784640](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42401784640)).

## [0.5.96] - 2026-11-07

Components: CasaOS-AppManagement `v0.4.89`, CasaOS-UI `v0.4.151`. Unchanged from v0.5.95: CasaOS `v0.4.95`, CasaOS-LocalStorage `v0.4.59`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.34`, CasaOS-MessageBus `v0.4.31`, CasaOS-Gateway `v0.4.32`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **The dependencies Dependabot flagged.** The dashboard moves to vue-i18n 11 (an XSS through `srcdoc` in the 9.x line, which has no fix), happy-dom 21 and vite 6.4.5 for its tests and build, and newer follow-redirects, fast-uri, qs, glob and minimatch. A language without a translation still reads the sentence in English, with an English date, as before. AppManagement takes go-jose 4.1.6: a denial of service when parsing JWKs with RSA keys, and two panics ([ReCasaOS/CasaOS-UI#138](https://github.com/ReCasaOS/CasaOS-UI/pull/138), [ReCasaOS/CasaOS-UI#139](https://github.com/ReCasaOS/CasaOS-UI/pull/139), [ReCasaOS/CasaOS-AppManagement#45](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/45)).

### Not in it

- The echo v4 alerts on the five Go services (a rate-limiter bypass and a proxy header: none of the services uses either middleware) and docker/distribution in AppManagement (its registry client is never called) have no fix on their line. They are dismissed as not used, not fixed.
- vue-i18n 11 and happy-dom 21 were checked by the dashboard's test suite and build, not in a browser.

### Proof

The dashboard's CI passed on both pull requests and on main (the full suite and the build), and AppManagement's Go suite passed on main. The install check of this release passes on all 9 legs of the published bundle: Debian 11, 12 and 13 and Ubuntu 24.04 and 26.04 under QEMU, and the four Docker legs (amd64 and arm64, Docker current and preinstalled) ([run 42394764681](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42394764681)).

## [0.5.95] - 2026-11-07

Components: CasaOS-UI `v0.4.150`. Unchanged from v0.5.94: CasaOS `v0.4.95`, CasaOS-AppManagement `v0.4.88`, CasaOS-LocalStorage `v0.4.59`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.34`, CasaOS-MessageBus `v0.4.31`, CasaOS-Gateway `v0.4.32`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **Subtitles in the Files video player.** The player is ArtPlayer 5.4. The subtitle files (`.srt`, `.vtt`, `.ass`) in the video's folder are listed in its settings under *Subtitles*, with *No subtitles* first; a file named after the video (`Movie.srt`, `Movie.fr.srt` for `Movie.mkv`) is shown at start. The player follows the dashboard's language where ArtPlayer has it, English otherwise ([ReCasaOS/CasaOS-UI#136](https://github.com/ReCasaOS/CasaOS-UI/pull/136), [ReCasaOS/CasaOS#100](https://github.com/ReCasaOS/CasaOS/issues/100)).
- **Open in a new tab.** Files, Terminal, Virtual Machines, Statistics, Logs, Fleet and the App Store have a button next to their close button that opens the window on a tab of its own, where it is (the folder, the VM, the item, the app and box of Logs, the app shown in the store), at an address that can be bookmarked. The CasaOS-UI README lists those addresses ([ReCasaOS/CasaOS-UI#137](https://github.com/ReCasaOS/CasaOS-UI/pull/137), [ReCasaOS/CasaOS#99](https://github.com/ReCasaOS/CasaOS/issues/99)).

### Not in it

- The subtitles were not tried with a real video in a browser: the player's options were checked against ArtPlayer 5 in tests.
- The new-tab button was clicked through in Statistics against the dashboard's stubbed answers; the other windows use the same button.

### Proof

The dashboard's CI passed on both pull requests and on main (the full suite and the build). The install check of this release passes on all 9 legs of the published bundle: Debian 11, 12 and 13 and Ubuntu 24.04 and 26.04 under QEMU, and the four Docker legs (amd64 and arm64, Docker current and preinstalled) ([run 42369401305](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42369401305)).

## [0.5.94] - 2026-11-07

Components: CasaOS `v0.4.95`, CasaOS-AppManagement `v0.4.88`, CasaOS-UI `v0.4.149`, CasaOS-UserService `v0.4.34`, CasaOS-Gateway `v0.4.32`, CasaOS-MessageBus `v0.4.31`, CasaOS-LocalStorage `v0.4.59`. Unchanged from v0.5.93: module `virt` `v0.2.3`, rclone `v1.75.1`, restic `v0.19.1`.

Most of this release is the work Vinz2168 brought over from their fork ([ReCasaOS/CasaOS#84](https://github.com/ReCasaOS/CasaOS/issues/84)).

### Added

- **Several accounts per network share.** A protected share opens for any number of share accounts, each with read and write or read only. *Share accounts* in the settings menu gets a **Folders** button per account: the /DATA folders, mounted disks and shares that account opens, and how. Deleting an account hands its shares to another member; when a share changes owner, only the old owner's files change hands, never inside /DATA itself, AppData, a disk's root, another protected share or a disk mounted inside. New share accounts take their ids in 800-899, away from the uids containers use ([ReCasaOS/CasaOS#94](https://github.com/ReCasaOS/CasaOS/pull/94), [ReCasaOS/CasaOS-UI#118](https://github.com/ReCasaOS/CasaOS-UI/pull/118)).
- **Move Docker's data to another folder, and back.** Settings → Docker data moves images, containers and volumes to a folder on another disk under /DATA or /media (ext4, xfs; not NTFS, exFAT, FAT, network or FUSE disks, nor the btrfs storage driver) through systemd bind mounts, checks that Docker finds every image and restarts the containers that ran, and keeps the old copy until it is deleted from the same window. A move cut by a reboot or a power cut is put back, or kept when it had ended and checks out, at the next start ([ReCasaOS/CasaOS-AppManagement#40](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/40), [ReCasaOS/CasaOS-UI#119](https://github.com/ReCasaOS/CasaOS-UI/pull/119)).
- **The new login page can be switched on.** The settings switch added in v0.5.90 now saves: CasaOS-UserService remembers which login page the box shows ([ReCasaOS/CasaOS-UserService#11](https://github.com/ReCasaOS/CasaOS-UserService/pull/11)).
- **`recasaos*` service names.** Every service also answers to its `recasaos…` name (`systemctl status recasaos`, `systemctl restart recasaos-gateway`); logs stay under the `casaos…` names ([ReCasaOS/CasaOS#95](https://github.com/ReCasaOS/CasaOS/pull/95) and the matching PRs in each service).
- **The web terminal is an `xterm-256color`**, so programs show their colours ([ReCasaOS/CasaOS-Common#12](https://github.com/ReCasaOS/CasaOS-Common/pull/12), [ReCasaOS/CasaOS#98](https://github.com/ReCasaOS/CasaOS/pull/98)).
- CasaOS-Gateway creates a missing `gateway.ini`, and the Gateway, UserService and MessageBus binaries carry the ReCasaOS name.
- **One backup schedule for several apps, and for the box itself.** A schedule is a destination, a time and a retention with boxes to tick: "This box" and the apps. The box's own backup, until now only on the button, runs on a schedule like an app. Schedules saved before are shown grouped by their settings ([ReCasaOS/CasaOS-AppManagement#44](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/44), [ReCasaOS/CasaOS-UI#135](https://github.com/ReCasaOS/CasaOS-UI/pull/135)).
- **What the box's backup holds.** "What is copied", under "Back up this box", lists each path and what it holds, and what is not copied: the apps and their data, the files in your folders, the restic passwords.
- **The restic password can be read again.** A destination kept with restic has a "Restic password" button that shows it and downloads it as a text file. The box's own backup still leaves it out, on purpose: keep a copy away from the box.
- **New installs use the ReCasaOS app catalogue.** The default store, which named IceWhale's store and a Big Bear repository that has answered 404 since 2026-11-04, is the catalogue ReCasaOS builds nightly from IceWhale, RoqueOS and our Big Bear fork, with a jsdelivr fallback. Existing boxes keep their configuration ([ReCasaOS/CasaOS-AppManagement#38](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/38)).

### Fixed

- **The box's backup holds the backup schedules.** The dashboard said it did; the file was not in it.
- **A click right after a Docker data move is not refused.** A move recorded its end a moment before it let go of its lock, so a new move or "Delete old copy" sent at once was refused, and the release build of AppManagement v0.4.86 failed on it ([ReCasaOS/CasaOS-AppManagement#43](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/43)).

### Not in it

- The Docker data move and the multi-account shares were tested by their unit tests and on the contributor's Linux Mint box, not on a box of ours; the moves cut by a power cut were checked with simulated systemd, not real power cuts.
- The Docker data move refuses disks mounted by the dashboard itself (not in fstab) and a mergerfs /DATA: most external disks cannot be picked yet.
- Share accounts created before this release keep their ids, which can be 999, the uid of some database containers.
- The new backup screens were checked by their tests only, not in a browser nor on a box. Any signed-in dashboard user can read a restic password.

### Proof

Every pull request's CI passed (the full suites and the builds). The install check of this release passes on all 9 legs of the published bundle: Debian 11, 12 and 13 and Ubuntu 24.04 and 26.04 under QEMU, and the four Docker legs (amd64 and arm64, Docker current and preinstalled) ([run 42353069388](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42353069388)).

## [0.5.93] - 2026-11-06

Components: CasaOS-UI `v0.4.147`. Unchanged from v0.5.92: CasaOS `v0.4.94`, CasaOS-AppManagement `v0.4.85`, CasaOS-LocalStorage `v0.4.58`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **Virtual Machines, Statistics, Logs and Fleet on a phone.** Measured at 390 px wide, 16 of 19 controls on Virtual Machines, all of Statistics and Logs, and 9 of 20 on Fleet were below 44 px. On a phone or a touch screen they now all reach 44 px; a mouse keeps the compact size ([ReCasaOS/CasaOS-UI#132](https://github.com/ReCasaOS/CasaOS-UI/pull/132), [ReCasaOS/CasaOS-UI#133](https://github.com/ReCasaOS/CasaOS-UI/pull/133)).
- **The plus and minus of the number fields have a name.** The CPU, memory and disk fields of a virtual machine and the retention fields of the logs settings read "Decrease" and "Increase" to a screen reader; they had none.
- **Text below 12 px.** The axis labels of the Statistics charts (11 px) and two badges (11.2 px) are 12 px.

### Not in it

- Only Virtual Machines, Statistics, Logs and Fleet were done. Files, App Store, Terminal, Welcome and the settings, storage and backup windows were not checked (the stubbed answers do not fill them), and the Fleet Updates tab still is the old table, which scrolls sideways inside its box on a phone.
- The two new texts exist in English and French only.
- Checked in a narrowed browser window against stubbed answers, not on a touch device.
- The login page switch still cannot be saved: CasaOS-UserService `v0.4.33` does not have the setting (see v0.5.90).

### Proof

The dashboard's CI passed on both pull requests (the full suite and the build). The install check of this release: result added after the check.

## [0.5.92] - 2026-11-06

Components: CasaOS-UI `v0.4.146`. Unchanged from v0.5.91: CasaOS `v0.4.94`, CasaOS-AppManagement `v0.4.85`, CasaOS-LocalStorage `v0.4.58`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **The Logs tile no longer jumps to the end of the dashboard.** On a box with the Virtual Machines module, Logs moved to the last place about five seconds after a reload. The Virtual Machines, Fleet and Logs cards each appear when their own check answers; when one answered first, the order was saved without the cards still waiting, and the next read of the grid put them last. A save now keeps the saved place of every card that has not appeared yet ([ReCasaOS/CasaOS-UI#131](https://github.com/ReCasaOS/CasaOS-UI/pull/131), [ReCasaOS/CasaOS#97](https://github.com/ReCasaOS/CasaOS/issues/97)).

### Not in it

- The fix was checked by a test that replays the report (Virtual Machines answering first, then Logs, then a new read of the grid), not in a browser or on a box with the Virtual Machines module.
- The login page switch still cannot be saved: CasaOS-UserService `v0.4.33` does not have the setting (see v0.5.90).

### Proof

The dashboard's CI passed on the pull request (the full suite and the build). The install check of this release passes on all 9 legs of the published bundle: Debian 11, 12 and 13 and Ubuntu 24.04 and 26.04 under QEMU, and the four Docker legs (amd64 and arm64, Docker current and preinstalled) ([run 42232071522](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42232071522)).

## [0.5.91] - 2026-11-06

Components: CasaOS-UI `v0.4.145`. Unchanged from v0.5.90: CasaOS `v0.4.94`, CasaOS-AppManagement `v0.4.85`, CasaOS-LocalStorage `v0.4.58`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **Fleet: update a box from its card.** The "Update available" tag on a box's card is a button: after a confirmation it starts the ReCasaOS update on that box, the same call as the Updates tab, and reads "Updating…" until the box is back with another version. A refusal shows the box's reason. The master's tag stays a label: it updates from its own settings ([ReCasaOS/CasaOS-UI#129](https://github.com/ReCasaOS/CasaOS-UI/pull/129)).
- **Fleet: more on each card.** Under the meters, the cores, frequency and temperature of the CPU, and used / total memory and disk. A box with no virtual machines no longer shows an empty block, and the virtual machines tile hides when there are none in the fleet ([ReCasaOS/CasaOS-UI#129](https://github.com/ReCasaOS/CasaOS-UI/pull/129)).
- **Fleet: Containers grouped by box, Virtual Machines as cards.** The Containers tab is a list with one group per box (its status and how many containers run), filter chips with counts (all, running, stopped, to update), a search, and buttons on each row to start, stop, restart or update one container; a box's header checkbox checks everything controllable in it. The Virtual Machines tab shows one card per machine (state, vCPUs, memory, system) with its own buttons and filter chips. A box that cannot be read is named once instead of a row. Stopped and paused states are now readable in the dark theme ([ReCasaOS/CasaOS-UI#130](https://github.com/ReCasaOS/CasaOS-UI/pull/130)).

### Not in it

- The Updates tab keeps its table, the tab labels have no counts, and the two new lists were not looked at on a phone-width screen.
- The login page switch still cannot be saved: CasaOS-UserService `v0.4.33` does not have the setting (see v0.5.90).
- Everything was checked in a browser against stubbed answers, not against real boxes through the relay.

### Proof

The dashboard's CI passed on both pull requests (the full suite and the build). The install check of this release passes on all 9 legs of the published bundle: Debian 11, 12 and 13 and Ubuntu 24.04 and 26.04 under QEMU, and the four Docker legs (amd64 and arm64, Docker current and preinstalled) ([run 42213199776](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42213199776)).

## [0.5.90] - 2026-11-06

Components: CasaOS-UI `v0.4.144`. Unchanged from v0.5.89: CasaOS `v0.4.94`, CasaOS-AppManagement `v0.4.85`, CasaOS-LocalStorage `v0.4.58`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **Fleet: the overview is a grid of cards.** Four tiles sum the fleet (boxes online, applications running, virtual machines running, boxes to update), chips filter the boxes (all, online, offline, to update) with their counts, and a sort puts the boxes that need a person first. Each box is a card with its status, version, system, applications and VMs, and CPU, memory and disk meters; the actions menu, the add-box dialogs and the 30 s refresh are unchanged. The Containers, Virtual Machines and Updates tabs keep their tables ([ReCasaOS/CasaOS-UI#127](https://github.com/ReCasaOS/CasaOS-UI/pull/127)).
- **The Terminal asks for its login like a console.** `recasaos login:` offers the last user, the password is not echoed, `user:port` picks another SSH port, a wrong password asks again, and logging out returns to the prompt. A setting opens the Terminal full screen in this browser ([ReCasaOS/CasaOS-UI#121](https://github.com/ReCasaOS/CasaOS-UI/pull/121), by Vinz2168).
- **A new login page, opt-in.** "New login page (beta)" in the settings menu, under "New dashboard (beta)", switches the box to a login card over the wallpaper; the classic page stays the default ([ReCasaOS/CasaOS-UI#123](https://github.com/ReCasaOS/CasaOS-UI/pull/123), by Vinz2168).

### Not in it

- **The login page switch cannot be saved yet.** The box keeps the setting in CasaOS-UserService, whose `v0.4.33` here does not have it (it is merged on its `main`, [ReCasaOS/CasaOS-UserService#11](https://github.com/ReCasaOS/CasaOS-UserService/pull/11), not released): until that service is released and pinned, the switch is refused and flips back.
- **The terminal password is typed into xterm's hidden field**, not an `input type="password"`: a password manager cannot fill it, and a phone keyboard with prediction may learn it. The SSH login itself is unchanged.
- The Fleet cards were checked in a browser against stubbed answers at 1 440 px and 390 px, not against real boxes through the relay.

### Proof

The dashboard's CI passed on the three pull requests (the full suite and the build). The install check of this release passes on all 9 legs of the published bundle: Debian 11, 12 and 13 and Ubuntu 24.04 and 26.04 under QEMU, and the four Docker legs (amd64 and arm64, Docker current and preinstalled) ([run 42203927216](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42203927216)).

## [0.5.89] - 2026-11-06

Components: CasaOS-UI `v0.4.143`. Unchanged from v0.5.88: CasaOS `v0.4.94`, CasaOS-AppManagement `v0.4.85`, CasaOS-LocalStorage `v0.4.58`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **A master adds itself to its fleet.** Turning the master role on (relay or advanced address) enrols the box itself right away, so it shows on the Fleet page without "Add this box"; when that enrolment fails, the role stays on, the settings say why, and "Add this box" stays on the Fleet page to retry ([ReCasaOS/CasaOS-UI#126](https://github.com/ReCasaOS/CasaOS-UI/pull/126)).

### Fixed

- **The Logs page has room for its lines.** Opened from the dashboard, the page was a 640 px modal that cut every line after about 25 characters; it now takes the window. Apps without an icon, or whose icon does not load, show the default one instead of a broken image ([ReCasaOS/CasaOS-UI#128](https://github.com/ReCasaOS/CasaOS-UI/pull/128)).
- **Uninstalling disables every unit.** `casaos-uninstall` left `casaos-wsdd.service` and `casaos-local-storage-first.service` enabled, with their symlinks pointing at removed unit files; both are now in the list it disables ([ReCasaOS/CasaOS-Install#126](https://github.com/ReCasaOS/CasaOS-Install/pull/126), by Vinz2168).

### Proof

The dashboard's CI passed on both pull requests (the full suite and the build); the uninstaller's module checks pass under dash. The install check of this release: green on every leg of the published v0.5.89 bundle (five QEMU guests, Docker current and preinstalled on amd64 and arm64, [run 42181845491](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42181845491)), including the logs proof. The "amd64, Docker preinstalled" leg had to be rerun twice: it hung twice at the start of the RAID step with no output, before its first command had printed anything, and passed the third time; the step is being made to say what it waits for ([ReCasaOS/CasaOS-Install#133](https://github.com/ReCasaOS/CasaOS-Install/pull/133)).

## [0.5.88] - 2026-11-06

Components: CasaOS `v0.4.94`, CasaOS-AppManagement `v0.4.85`, CasaOS-UI `v0.4.141`. Unchanged from v0.5.87: CasaOS-LocalStorage `v0.4.58`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **Logs: every app's lines and events, kept, live, searchable, across the fleet.** A new Logs page (a launcher card, "Logs" in an app's menu, the Logs tab of the terminal panel) shows the lines of one or several apps in one stream, with their Docker events (started, died with its exit code, out of memory, restarting, unhealthy, updated from one image to another…) in the same timeline, a search (text or regular expression), filters by service, stdout/stderr and level, time ranges, pause, and a download. The lines are kept on the box under `/DATA/AppData/casaos/logs` and survive a container's recreation, an update and an uninstall: 7 days and 2 GiB by default, adjustable in Settings › Logs, where "Other containers" also follows what was started outside ReCasaOS. A fleet master reads any box's logs through the relay (live within 3 s). The push alert for an app that died, is unhealthy or keeps restarting links to the Logs page at that minute. The old per-app log panel and `GET /v2/app_management/compose/{id}/logs` keep working ([ReCasaOS/CasaOS-AppManagement#42](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/42), [ReCasaOS/CasaOS#96](https://github.com/ReCasaOS/CasaOS/pull/96), [ReCasaOS/CasaOS-UI#125](https://github.com/ReCasaOS/CasaOS-UI/pull/125)).

### Changed

- **The install check proves the logs.** After the crash-check app exits, the check waits for its `died` event, finds the lines it wrote before dying in the day file and in the API, downloads them, and reads the default settings ([ReCasaOS/CasaOS-Install#128](https://github.com/ReCasaOS/CasaOS-Install/pull/128)).
- CasaOS `v0.4.94` also carries everything merged on its `main` since `v0.4.93` (the OS upgrade to Debian 13 work, [ReCasaOS/CasaOS#90](https://github.com/ReCasaOS/CasaOS/pull/90)), not released before.

### Not in it

- Lines a box had already lost before the first start of this release are gone: the collector starts at `now − 7 days` of what Docker still holds.
- A line read from the history is at least one second old; the live stream shows it at once. On a fleet box the live view is up to 3 s behind.
- "Load older" stops once 20 000 lines are in memory; a custom range with an end date reaches older history.
- Not seen on a real box or a phone: the page was tested in CI and in a headless Chromium at 1 000 lines/s (no frame over 70 ms, 51 rows in the DOM).

### Proof

The three pull requests' CI passed (Go tests with the race detector for the core and AppManagement; the dashboard's 7 754 tests and its build). The install check of this release: green on every leg of the published v0.5.88 bundle (five QEMU guests, Docker current and preinstalled on amd64 and arm64, [run 42168217663](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42168217663)), including the new logs proof: the crash-check app's lines before its death are in the day file and the API, its `died` event carries exit code 1, the export returns them and the settings answer the defaults. It does not open the Logs page in a browser.

## [0.5.87] - 2026-11-06

Components: CasaOS-UI `v0.4.140`. Unchanged from v0.5.86: CasaOS `v0.4.93`, CasaOS-AppManagement `v0.4.84`, CasaOS-LocalStorage `v0.4.58`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **Custom Install keeps what is typed.** Leaving the Docker Image field set it to `undefined`, leaving App Name cleared it, and a host port typed by hand was dropped, so the form could never be submitted. The three fields now keep their value, and the port fields say why they are invalid ([ReCasaOS/CasaOS#91](https://github.com/ReCasaOS/CasaOS/issues/91), [ReCasaOS/CasaOS-UI#124](https://github.com/ReCasaOS/CasaOS-UI/pull/124)).
- **A refused install says why.** Install showed `[object Object]` when the box refused it; it now shows the reason, for example "there are ports in use", and opens the form on the ports ([ReCasaOS/CasaOS#91](https://github.com/ReCasaOS/CasaOS/issues/91), [ReCasaOS/CasaOS-UI#124](https://github.com/ReCasaOS/CasaOS-UI/pull/124)).
- **Every interface name is readable in the Network status menu.** The unselected interface was white text on a white row ([ReCasaOS/CasaOS#92](https://github.com/ReCasaOS/CasaOS/issues/92), [ReCasaOS/CasaOS-UI#124](https://github.com/ReCasaOS/CasaOS-UI/pull/124)).
- **The Free up notification is readable.** After old app versions were removed, the Storage widget's notification was dark text on a dark box; it now shows how much space was freed ([ReCasaOS/CasaOS#93](https://github.com/ReCasaOS/CasaOS/issues/93), [ReCasaOS/CasaOS-UI#124](https://github.com/ReCasaOS/CasaOS-UI/pull/124)).

### Proof

The dashboard's full test suite (147 files, 7676 tests) passed locally and CI passed on the pull request; two new specs fail before the fix and pass after it. The install check of this release: green on every leg of the published v0.5.87 bundle (five QEMU guests, Docker current and preinstalled on amd64 and arm64, [run 42161336191](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42161336191)). It does not open the Custom Install form or the dashboard widgets in a browser.

## [0.5.86] - 2026-11-05

Components: CasaOS-UI `v0.4.139`. Unchanged from v0.5.85: CasaOS `v0.4.93`, CasaOS-AppManagement `v0.4.84`, CasaOS-LocalStorage `v0.4.58`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **The SnapRAID parity disk no longer shows in the file manager.** It holds only parity files, and opening or editing them weakens the protection; the file manager's disk list now leaves out any partition SnapRAID holds as parity, also after a disk is plugged or unplugged. Data disks are unchanged ([ReCasaOS/CasaOS-UI#117](https://github.com/ReCasaOS/CasaOS-UI/pull/117)).
- **Delete from the right-click menu works again.** The menu asked "Are you sure?" in place of its own Delete item, and closed before the second click could land, so nothing was deleted. It now asks in the same confirmation dialog as the toolbar's Delete ([ReCasaOS/CasaOS-UI#117](https://github.com/ReCasaOS/CasaOS-UI/pull/117)).

### Proof

The dashboard's lint and its filebrowser, Storage and dashboard specs (257) passed on the pull request, and the CasaOS-UI `v0.4.139` release run (tests and build) is green. The install check of this release: green on every leg of the published v0.5.86 bundle (five QEMU guests, Docker current and preinstalled on amd64 and arm64, [run 42111124360](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/42111124360)).

## [0.5.85] - 2026-11-05

Components: CasaOS-AppManagement `v0.4.84`, CasaOS-UI `v0.4.138`. Unchanged from v0.5.84: CasaOS `v0.4.93`, CasaOS-LocalStorage `v0.4.58`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **Sign in to Google Drive and Dropbox from the dashboard.** A box has no browser, so the token of a Google Drive or Dropbox backup destination had to come from `rclone authorize` run on another computer. The destination form now has a "Sign in" button: the box runs `rclone authorize` itself and gives the provider's sign-in page; once signed in, the browser lands on `127.0.0.1:53682`, a page that does not load on your computer, and its address is pasted back into the form, which fills in the token. Only that address's query is replayed, on the box's own loopback, and it must carry the state of the sign-in waiting; one sign-in at a time, expiring after ten minutes. Running `rclone authorize` elsewhere and pasting the token still works ([ReCasaOS/CasaOS-AppManagement#39](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/39), [ReCasaOS/CasaOS-UI#116](https://github.com/ReCasaOS/CasaOS-UI/pull/116)).

### Not in it

- OneDrive keeps its manual steps: its destination also needs a `drive_id` and a `drive_type`, which only `rclone config` finds out.
- Not seen with a real sign-in: nobody has signed in to a real Google or Dropbox account through it yet, so the last step, reading the token rclone prints, is checked only against a stand-in rclone.
- Not seen on a real box: whether the service's systemd unit lets AppManagement run `rclone` and listen on port 53682.

### Proof

Both pull requests' CI passed (the dashboard's tests and build; AppManagement's build). The Go tests of `pkg/rclone` and `route/v2` pass on Linux, and four other tests (they need a Docker daemon or git) fail the same way on a clean `main` in the same container, so none comes from this change. Against the real rclone, `v1.61.1` and the `v1.75.1` this release ships, in a container: the link it prints, the redirect to the provider's page, a wrong state refused before it reaches rclone, and a second sign-in taking the place of the first. The install check of this release: green on every leg of the published v0.5.85 bundle (five QEMU guests, Docker current and preinstalled on amd64 and arm64). The release job itself needed three re-runs, each time on a 504 from GitHub while fetching a `checksums.txt` of a component (a different one each time, all reachable again minutes later), not on anything in the release. The install check does not exercise the sign-in.

## [0.5.84] - 2026-11-04

Components: CasaOS-UI `v0.4.137`. Unchanged from v0.5.83: CasaOS `v0.4.93`, CasaOS-AppManagement `v0.4.83`, CasaOS-LocalStorage `v0.4.58`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **Starred files and folders in Files.** Add to Starred / Remove from Starred in the menu of a file or a folder, and a Starred section in the sidebar with a remove button on each entry. A starred file opens its folder and the file; an entry that was moved or deleted shows greyed out instead of vanishing. It is the per-user list the sidebar already kept for folder shortcuts, so the new-folder dialog's checkbox (now "Add to Starred") feeds it too, and no core change is needed ([ReCasaOS/CasaOS-UI#115](https://github.com/ReCasaOS/CasaOS-UI/pull/115), [ReCasaOS/CasaOS#82](https://github.com/ReCasaOS/CasaOS/issues/82)).

### Not in it

- Not seen on a real box: checked in a browser against the dashboard's stub with a fake folder tree (star, unstar, open a starred file, a missing entry, the list after a reload), not against a core.
- The `pin-sidepanel` CasaMOD writes the same list directly, so its pins show only after a reload and its injected buttons may land in the wrong place; the native feature replaces it.

### Proof

The dashboard's tests (7672, with a new `starred.spec.js`) and the lint pass, and the build passes in CI. The install check of this release passes on all 9 legs: Debian 11, 12 and 13 and Ubuntu 24.04 and 26.04 under QEMU, and the four Docker legs (amd64 and arm64, Docker current and preinstalled) ([run 41882824101](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/41882824101)).

## [0.5.83] - 2026-11-04

Components: CasaOS-UI `v0.4.136`. Unchanged from v0.5.82: CasaOS `v0.4.93`, CasaOS-AppManagement `v0.4.83`, CasaOS-LocalStorage `v0.4.58`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **The tiles of the beta dashboard's strip stay level in every browser.** The Storage, Backups and SnapRAID tiles were `<button>` elements, which some browsers do not stretch to the row, so they sat lower than CPU, Memory and Network. The tiles are now the same `div`s, the clickable ones with the button role, the keyboard (Enter and Space), a pointer and a focus ring ([ReCasaOS/CasaOS-UI#114](https://github.com/ReCasaOS/CasaOS-UI/pull/114)).

### Not in it

The cause was read from the pattern in screenshots of a real box and not reproduced: in Chromium the tiles were already level. If they still sit uneven, the browser is the thing to find out.

### Proof

The dashboard's tests (49 on the strip, with a new keyboard one) and the lint pass, and the build passes in CI. The install check of this release passes on all 11 legs ([run 41837525197](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/41837525197)).

## [0.5.82] - 2026-11-04

Components: CasaOS `v0.4.93`, CasaOS-UI `v0.4.135`. Unchanged from v0.5.81: CasaOS-AppManagement `v0.4.83`, CasaOS-LocalStorage `v0.4.58`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **The CPU tile of the beta dashboard says more:** under the percentage, the number of cores, the frequency, the power draw and the temperature, each left out when the box does not report it. The power is the Intel RAPL energy counter turned into watts between two samples, so a virtual machine, an ARM or an AMD box shows none. The memory tile shows used over total, and the tiles of the strip stay level, with "No backup yet" wrapping instead of being cut ([ReCasaOS/CasaOS-UI#112](https://github.com/ReCasaOS/CasaOS-UI/pull/112), [#113](https://github.com/ReCasaOS/CasaOS-UI/pull/113)).
- **The core sends the frequency:** `sys_cpu` carries `freq`, the mean of the cores' current frequency in MHz, 0 when the box has no cpufreq ([ReCasaOS/CasaOS#81](https://github.com/ReCasaOS/CasaOS/pull/81)).
- **The editor opens 24 more text types** ([ReCasaOS/CasaOS-UI#111](https://github.com/ReCasaOS/CasaOS-UI/pull/111)).

### Added

- **A relay for the Fleet network:** a relay server setting in the Fleet modal and in the core, relay state and readable relay errors, boxes marked when a relay change needs a new code ([ReCasaOS/CasaOS#79](https://github.com/ReCasaOS/CasaOS/pull/79), [#80](https://github.com/ReCasaOS/CasaOS/pull/80), [ReCasaOS/CasaOS-UI#110](https://github.com/ReCasaOS/CasaOS-UI/pull/110)).

### Not in it

The relay has not been proven on real boxes behind CGNAT, and its official address `relay.recasaos.org` is not verified: treat the Fleet relay as untested in the field. The frequency has not been read on a real box.

### Proof

The dashboard's tests (7666) and the lint pass, and the build passes in CI; the core's build passes in CI and the new `pkg/cpufreq` has its own tests. The install check of this release passes on all 11 legs, among them the four Docker legs that now check the ReCasaOS catalogue instead of the Big Bear store (the step that failed on v0.5.81).

## [0.5.81] - 2026-11-04

Components: CasaOS-UI `v0.4.133`. Unchanged from v0.5.80: CasaOS `v0.4.92`, CasaOS-AppManagement `v0.4.83`, CasaOS-LocalStorage `v0.4.58`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

All on the beta dashboard (the "New dashboard (beta)" switch in the settings); the classic dashboard is unchanged.

- **The panels and the alerts open the dialogs behind them.** The Storage panel and the SnapRAID tile open the Storage manager, the Backups panel and tile open the backups dialog (destinations, schedules, history, restore), and each line of Needs attention opens what it is about ([ReCasaOS/CasaOS-UI#103](https://github.com/ReCasaOS/CasaOS-UI/pull/103)).
- **The app cards show the memory each app uses** beside "Running", and an app with an update carries a blue "Mise à jour" chip instead of the short corner badge; the NEW marker is gone ([ReCasaOS/CasaOS-UI#104](https://github.com/ReCasaOS/CasaOS-UI/pull/104), [#105](https://github.com/ReCasaOS/CasaOS-UI/pull/105)).
- **A phone gets its own navigation:** a bottom tab bar (Home, Apps, Files, Settings), and the system and favorite apps as tiles of three ([ReCasaOS/CasaOS-UI#106](https://github.com/ReCasaOS/CasaOS-UI/pull/106), [#108](https://github.com/ReCasaOS/CasaOS-UI/pull/108)).
- **The favorites can be reordered by dragging** ([ReCasaOS/CasaOS-UI#107](https://github.com/ReCasaOS/CasaOS-UI/pull/107)).

### Added

- **A bell in the beta bar** counts what needs a person and brings the Needs attention list into view ([ReCasaOS/CasaOS-UI#109](https://github.com/ReCasaOS/CasaOS-UI/pull/109)).
- **Back up now** in the Backups panel backs the box up to where the last backup went, after the dialog that says the services holding its files are stopped for the copy ([ReCasaOS/CasaOS-UI#109](https://github.com/ReCasaOS/CasaOS-UI/pull/109)).

### Not in it

A "Widgets" setting for the beta, and a notification feed beyond the Needs attention list.

### Proof

The dashboard's tests (7622) and the lint pass, and the build passes in CI. The beta dashboard was drawn against a stand-in for a box, at a desktop and a phone width. What none of it shows: the page on a real box with its own icons, wallpaper and disks, and the Back up now call itself (the confirmation was opened, not confirmed: the stand-in has no services to stop). The install check of this release: 8 of its 10 legs pass; the two amd64 Docker legs fail at the store step, because the Big Bear store (the second default `appstore`) has answered 404 since 2026-11-04, so the box lists 181 apps instead of about 421 and `ayon` is missing. This release changes the UI only; the cause is the dead source, not the release, and the fix is a catalogue of our own.

## [0.5.80] - 2026-11-03

Components: CasaOS-LocalStorage `v0.4.58`. Unchanged from v0.5.79: CasaOS `v0.4.92`, CasaOS-UI `v0.4.132`, CasaOS-AppManagement `v0.4.83`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **A drive formatted from the dashboard is given back reliably.** After the filesystem was made, the storage service read its UUID before the system had it, and on a slow box gave up: the drive was formatted but not added, and the API answered with a failure. It now asks udev to read the partition again and waits for it ([ReCasaOS/CasaOS-LocalStorage#25](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/25)).

### Proof

The CI of the storage service builds it and the partition tests pass; the change is two calls to `udevadm`, which no unit test covers. It was found by the install check, whose leg that formats a blank drive (Docker preinstalled, amd64) was red on both runs of v0.5.77 and of v0.5.78 and green on the next dispatch of the same bundle: the failure was intermittent, and the one request that was timed took about 4 s against 1.8 s in a green run, which is what three retries running out would look like. The answer of the service in a failing run was never captured, so that cause is likely and not proven. The install check of this release: green on all eleven jobs of the published v0.5.80 bundle, and green on that leg (Docker preinstalled, amd64) in two more dispatches of the same bundle. That does not show the fix at work: the leg also went green on v0.5.78 (one dispatch) and in the run of v0.5.79, which have no fix, after five red runs in a row, so the failure may have gone away with the runners and not with this change.

## [0.5.79] - 2026-11-03

Components: CasaOS-UI `v0.4.132`. Unchanged from v0.5.78: CasaOS `v0.4.92`, CasaOS-AppManagement `v0.4.83`, CasaOS-LocalStorage `v0.4.57`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **The beta dashboard's Storage panel lists each disk with its role.** One row per disk: the system drive, the data disks and the parity disks of SnapRAID, with the size used, the temperature and the SMART state ([ReCasaOS/CasaOS-UI#98](https://github.com/ReCasaOS/CasaOS-UI/pull/98)).
- **A click anywhere on an app card of the beta dashboard opens the app,** not only its icon ([ReCasaOS/CasaOS-UI#99](https://github.com/ReCasaOS/CasaOS-UI/pull/99)).
- **The beta bar fits a phone:** the button to go back to the classic dashboard goes under the title instead of squeezing it ([ReCasaOS/CasaOS-UI#100](https://github.com/ReCasaOS/CasaOS-UI/pull/100)).
- **Favorites and subtitles on the beta dashboard.** "Add to favorites" in an app's menu pins it in a Favorites row above the list (kept per user). The system cards have a second line: the updates waiting on the App Store, what Files and Statistics are for, the number of virtual machines ([ReCasaOS/CasaOS-UI#102](https://github.com/ReCasaOS/CasaOS-UI/pull/102)).

### Added

- **A Ko-fi link in the footer,** as a text link under the credits and as a cup icon on the right of the bar ([ReCasaOS/CasaOS-UI#101](https://github.com/ReCasaOS/CasaOS-UI/pull/101)).

### Not in it

The "back up now" and "restore" buttons, the memory each app uses, dragging the favorites to reorder them and a bottom tab bar on a phone were in the proposal and are not here.

### Proof

The dashboard's tests (7602) and the lint of the changed files pass, and the build passes in CI. The beta dashboard was drawn against a stand-in for a box. What it does not show: the page on a real box, with its own icons, wallpaper and disks. The install check of this release: result added after the check.

## [0.5.78] - 2026-11-03

Components: CasaOS `v0.4.92`, CasaOS-UI `v0.4.130`. Unchanged from v0.5.77: CasaOS-AppManagement `v0.4.83`, CasaOS-LocalStorage `v0.4.57`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **The Virtual Machines module installs on Ubuntu 26.04.** apt 3 prints a `Solving dependencies...` line that the plan of the install did not know, so the plan failed with `apt_failed` before anything was installed. The line is now read as the progress line it is ([ReCasaOS/CasaOS#78](https://github.com/ReCasaOS/CasaOS/pull/78), [ReCasaOS/CasaOS#76](https://github.com/ReCasaOS/CasaOS/issues/76)).
- **Markdown files open in Files.** A `.md` file offered a download instead of the editor ([ReCasaOS/CasaOS-UI#97](https://github.com/ReCasaOS/CasaOS-UI/pull/97), [ReCasaOS/CasaOS#75](https://github.com/ReCasaOS/CasaOS/issues/75)).

### Added

- **More plain-text files open in the Files editor:** `.m3u`, `.m3u8`, `.strm`, `.nfo`, `.vtt`, `.properties`, `.ovpn`, `.patch` and `README` ([ReCasaOS/CasaOS-UI#97](https://github.com/ReCasaOS/CasaOS-UI/pull/97), [ReCasaOS/CasaOS#74](https://github.com/ReCasaOS/CasaOS/issues/74)).

### Proof

The dashboard's tests (7586) pass and the build of the dashboard passes in CI, and so does the core's build with its tests. What none of it shows: the Virtual Machines module installed on a real Ubuntu 26.04 (the fix is tested on the line apt 3.2 prints, as the report quotes it), and the Files editor opened in a browser on a `.md` file. The install check of this release: result added after the check.

## [0.5.77] - 2026-11-03

Components: CasaOS `v0.4.91`, CasaOS-UI `v0.4.129`. Unchanged from v0.5.76: CasaOS-AppManagement `v0.4.83`, CasaOS-LocalStorage `v0.4.57`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **The Fleet page.** On a box that is the master of a fleet, a Fleet card next to Statistics (and Fleet in the settings) opens one page for every box of the fleet: an overview with who is online, offline since when or never connected, the version and what runs on each box, then the containers, the virtual machines and the updates of all the boxes, with Start, Stop, Restart and Update applied to several at once. Fleet is also a category of the alerts settings ([ReCasaOS/CasaOS-UI#87](https://github.com/ReCasaOS/CasaOS-UI/pull/87)).
- **The beta dashboard shows the fleet.** On a master, a Fleet panel lists the boxes with how many are online, a box that has been gone for ten minutes or more (the delay of the core's own alert) comes up in Needs attention, and a Beta strip at the foot of the panel opens the Fleet page. Nothing shows on a box that is not a master ([ReCasaOS/CasaOS-UI#93](https://github.com/ReCasaOS/CasaOS-UI/pull/93), [#95](https://github.com/ReCasaOS/CasaOS-UI/pull/95)).

### Fixed

- **A master with no gateway certificate can add boxes.** Adding a box read the gateway's certificate to put its fingerprint in the enrolment code and failed with a missing file when there was none, even with HTTPS off. A missing certificate now gives an empty fingerprint, and the chain check alone decides; a file that exists but holds no certificate is still an error ([ReCasaOS/CasaOS#72](https://github.com/ReCasaOS/CasaOS/pull/72)).
- **Videos open again in Files.** Opening any video threw an error before the player started, because an old audio component was loaded for every file. Audio now plays through the browser's own player, under the title and the artist ([ReCasaOS/CasaOS-UI#92](https://github.com/ReCasaOS/CasaOS-UI/pull/92), [ReCasaOS/CasaOS#71](https://github.com/ReCasaOS/CasaOS/issues/71)).
- **The text editor shows the file again.** Every file opened empty; saving was not affected ([ReCasaOS/CasaOS-UI#94](https://github.com/ReCasaOS/CasaOS-UI/pull/94), [ReCasaOS/CasaOS#73](https://github.com/ReCasaOS/CasaOS/issues/73)).

### Proof

The dashboard's tests (7566 at the Fleet link) and the lint pass, and the build of the dashboard passes. The Fleet page and the panel were run against the full core stack in Docker and against a stand-in for a box at a desktop and a phone width, which is how the certificate defect above was found. What none of it shows: a fleet of two real boxes (only the box itself was enrolled), the certificate pin over a real HTTPS master, the light theme, and the two Files fixes against a real backend (the video player was mounted on a generated file, the editor is covered by a unit test). The install check of this release: green on nine of the ten legs of the published v0.5.77 bundle (the five QEMU guests, Docker current on amd64 and arm64, Docker preinstalled on arm64), red on one: Docker preinstalled on amd64, at the step that formats a blank drive into a storage, on the first run and on a re-run of that leg. The same leg is red today on v0.5.76, dispatched by hand, where it was green when that release was cut, and nothing this release changes touches storage, so this release is not the cause. The cause is not found: the log does not show the answer of the storage service. The release was promoted with that leg red.

## [0.5.76] - 2026-11-03

Components: CasaOS-UI `v0.4.126`. Unchanged from v0.5.75: CasaOS `v0.4.90`, CasaOS-AppManagement `v0.4.83`, CasaOS-LocalStorage `v0.4.57`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Changed

- **The beta dashboard has the layout that was proposed for it.** It is still opt-in (the "New dashboard (beta)" switch in the settings) and the classic dashboard stays the default. The side panels, "Needs attention", "Storage" (the system drive and the USB disks, with their SMART state) and "Backups" (the last good backup, where it went, and whether the last one failed), are on the left; the apps are on the right as one row each, with the icon, the name and whether the app is running, and filters by state (all, running, stopped, with an update). While a filter hides apps the grid cannot be dragged, so an order without them is never saved. On a narrow screen the apps come first. The backups tile of the strip shows the day and the time instead of a date cut short ([ReCasaOS/CasaOS-UI#91](https://github.com/ReCasaOS/CasaOS-UI/pull/91)).

### Not in it

The role and the temperature of each disk, the "back up now" and "restore" buttons, the memory each app uses and a row of favourites were in the proposal and are not here: the routes or the entry points they need do not exist yet.

### Proof

The dashboard's tests (7466) and the lint of the changed files pass, and the page was drawn against a stand-in for a box at a desktop and a phone width. What it does not show: the page on a real box, with its own icons, wallpaper and disks.

## [0.5.75] - 2026-11-03

Components: CasaOS `v0.4.90`, CasaOS-UI `v0.4.125`. Unchanged from v0.5.74: CasaOS-AppManagement `v0.4.83`, CasaOS-LocalStorage `v0.4.57`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **Automatic updates install again.** A box with the switch on never installed anything: the only target was the latest release, which had to be 48 hours old, and this repository publishes a release every few hours, so the latest was never old enough (v0.5.58 to v0.5.73 in five days, the longest gap 23 hours). While the latest release is too young, the core now aims at the newest stable release that is old enough, read from the list of releases of this repository, and installs it with the `install.sh` that release carries. One attempt a night, so a box that is behind catches up one release per night. A feed set in the configuration or by the install check is left as it was, and the update button is unchanged ([ReCasaOS/CasaOS#70](https://github.com/ReCasaOS/CasaOS/pull/70)).
- **The delay is 24 hours, not 48.** It is still time to notice and withdraw a bad release, and a box trails the latest by about a day. The dashboard says "one day" in English, French and Italian ([ReCasaOS/CasaOS-UI#90](https://github.com/ReCasaOS/CasaOS-UI/pull/90)).

### Also in the core

- **The core half of the fleet** (several boxes under one master) was merged into the core before this release and ships with it: the `/v1/fleet` routes and the member's outbound tunnel ([ReCasaOS/CasaOS#69](https://github.com/ReCasaOS/CasaOS/pull/69)). The dashboard half is not in this release's dashboard.

### Proof

The core's unit tests of the decision cover the latest release too young, the settled release already installed, a settled release that failed twice, and a latest release old enough; the pull request's CI ran the core's tests with coverage on Linux. What it does not show: the install check does not exercise the settled path (its fake feed has no list of releases, so the core keeps the old behaviour there), the call to the GitHub list, the per-release installer, and the dashboard text on a real box.

## [0.5.74] - 2026-11-03

Components: CasaOS-LocalStorage `v0.4.57`, CasaOS-UI `v0.4.124`. Unchanged from v0.5.73: CasaOS `v0.4.89`, CasaOS-AppManagement `v0.4.83`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **A check of an empty SnapRAID is no longer a failure.** SnapRAID ends a check with an error and says "The array appears to be empty" when nothing has been synced yet. The box showed that as a red banner on the Merged Storage tab, and the weekly check would have raised an alert every Sunday. It is now a check that had nothing to check ([ReCasaOS/CasaOS-LocalStorage#23](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/23)).
- **The drives SnapRAID holds can no longer be formatted or removed by mistake.** In the Storage manager, a data disk or the parity disk of a SnapRAID is tagged "SnapRAID" or "SnapRAID parity", and the Format, Rename and Remove buttons give way to a line saying to remove the protection first ([ReCasaOS/CasaOS-UI#89](https://github.com/ReCasaOS/CasaOS-UI/pull/89)). The box itself now refuses to format or remove such a storage (409, "this storage is part of SnapRAID: remove the protection first"), whoever asks ([ReCasaOS/CasaOS-LocalStorage#23](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/23)).

### Proof

The SnapRAID step of the install check has two more assertions. Before any sync, a check is asked for and has to come back without failure. After the first sync, the box is asked, through the calls the Storage manager makes, to format and to remove a data disk and the parity disk: every call is refused with 409, both disks are still mounted, and the parity file and a data file are still there. Result: green on every leg of the published v0.5.74 bundle (five QEMU guests, Docker current and preinstalled on amd64 and arm64), at the first run: the check before any sync came back with `ok: true`, and the four calls were refused. What it does not show: the tag and the hint in the Storage manager (unit tests only), and the dialogs on a real box.

## [0.5.73] - 2026-11-03

Components: CasaOS-UI `v0.4.123`. Unchanged from v0.5.72: CasaOS `v0.4.89`, CasaOS-AppManagement `v0.4.83`, CasaOS-LocalStorage `v0.4.56`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **A new dashboard, as an option (beta).** A switch in Settings, "New dashboard (beta)", saved with the other system settings. The beta puts the widgets of the side bar in a health strip across the top, and Files and the App Store in a System row above the apps grid; a button brings the classic dashboard back at any time. The classic dashboard stays the default ([ReCasaOS/CasaOS-UI#84](https://github.com/ReCasaOS/CasaOS-UI/pull/84)).

### Fixed

- **Create SnapRAID formats a blank drive.** On a drive with no partition and no filesystem, the first step failed with only the drive's name on screen: the dialog chose the drives to erase from a field the box sets to false for every drive, so none was ever formatted. A drive with no partition and no filesystem the box can mount is now the one that is formatted (the dialog already says "Will be erased" before the confirmation); a drive with partitions or a filesystem is still mounted as it is ([ReCasaOS/CasaOS-UI#86](https://github.com/ReCasaOS/CasaOS-UI/pull/86)).

### Proof

The install check of this release takes one of the blank virtual disks its RAID steps leave behind and formats it through the call the dialog makes: the box makes a partition and a filesystem, mounts it, a file written there is read back, then the storage is removed and the disk wiped again, nothing left mounted or listed. Result: green on every leg of the published v0.5.73 bundle (five QEMU guests, Docker current and preinstalled on amd64 and arm64), after a first run of the step on the v0.5.72 bundle that had failed only on the step itself (it looked for a virtual disk in a list the box does not put one in). What it does not show: the dialog itself on a real box, the rule that tells a blank drive from the others (the box does not list a virtual disk, so it is covered by unit tests only), and the beta dashboard (a page switch, also unit tests only).

## [0.5.72] - 2026-11-02

Components: CasaOS-LocalStorage `v0.4.56`, CasaOS-UI `v0.4.122`. Unchanged from v0.5.71: CasaOS `v0.4.89`, CasaOS-AppManagement `v0.4.83`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **Create a SnapRAID in one dialog.** Merging drives and protecting them with a parity drive were two features in two places, and nothing said the merge had to come first. The Storage manager now has a "Create SnapRAID" button (a banner on the Storage tab, and a button on the empty Merged Storage tab): tick the drives to merge, the biggest drive left is suggested to hold the protection, and one confirmation ("I AM SURE") does the rest, step by step on screen: a drive that is not a storage yet becomes one (mounted as it is when it holds a filesystem, erased only when it has to be formatted, and the dialog says which), SnapRAID is set up (a protection drive that is too small is refused before anything is merged), the drives are merged, and the first sync starts. If the first sync cannot start, the storage is made anyway and the daily sync does it ([ReCasaOS/CasaOS-UI#83](https://github.com/ReCasaOS/CasaOS-UI/pull/83)).
- **The merged storage appears in a folder you choose**, `/media/Pool` by default. There, your apps keep running and nothing has to be initialized. Typing `/DATA` keeps the previous behaviour: the apps are stopped for a moment and started again, even when the merge fails. The folder has to be an absolute path of plain names that is not a storage, does not hold one and does not lie inside one. The Merged Storage tab, its edit dialog and the SnapRAID panel follow the real folder of the merge ([ReCasaOS/CasaOS-UI#83](https://github.com/ReCasaOS/CasaOS-UI/pull/83)).

### Fixed

- **A merged storage that is not on `/DATA` survives a restart and can be removed.** At boot, only a merge on `/DATA` was looked for: with any other merge, mergerfs was switched off and the choice was saved, so the merge was not mounted again after a restart. Removing a merge was only recognised on `/DATA` too, and it switched mergerfs off even when another merge was left. Boot now looks at every merge, removal works on any folder, and mergerfs goes off only with the last merge ([ReCasaOS/CasaOS-LocalStorage#21](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/21)).
- Editing or removing such a merge from the dashboard no longer stops the apps, and no longer writes a second merge on `/DATA`.

### Proof

The install check of this release makes a merged storage on `/media/Pool` through the API, from a plain directory, then loses its mount and starts `casaos-local-storage` again as a reboot does: the merge is found again, mounted again with its files readable, and listed. It then removes the merge from the same place: nothing is left mounted or listed, and the files are still where they were. Result: green on every leg (five QEMU guests, Docker current and preinstalled on amd64 and arm64) in the re-run of the published v0.5.72 bundle; the first run had failed only on the check itself, which tested a root-owned mount with `mountpoint` as the runner user. What it does not show: merges of real drives (the step merges a directory), SnapRAID on that merge, an actual reboot, and a box with several merges.

## [0.5.71] - 2026-11-02

Components: CasaOS-LocalStorage `v0.4.55`, CasaOS-UI `v0.4.121`. Unchanged from v0.5.70: CasaOS `v0.4.89`, CasaOS-AppManagement `v0.4.83`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **Remove on a RAID array deletes the array.** The button answered "done" and did nothing: the array stayed mounted and its disks stayed locked in it, so Create RAID would not take them. It now asks for the array's name typed again, unmounts the array, stops it and erases the RAID header of each disk, so the disks read blank. Everything on the array is lost. It is refused, and nothing is erased, while the system, the merged storage or SnapRAID is on the array, while volumes are stacked on it (LVM, encryption), or while an app holds it open ([ReCasaOS/CasaOS-LocalStorage#20](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/20), [ReCasaOS/CasaOS-UI#82](https://github.com/ReCasaOS/CasaOS-UI/pull/82)).

### Proof

The install check of this release deletes, on four virtual disks, the array its RAID step makes: a wrong name is refused, so is an array that is not there, and so is an array a process holds open (the file is still there, the array is still listed); then the deletion unmounts it, stops it, takes it off the storage list and leaves the four disks without a RAID header or a signature, and two of them make a new mirror. Result ([run 41446539719](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/41446539719)): every leg is green, the new step included. Held open by a process, the array answers 409 and stays as it was; then `md127`, made of four disks, is deleted, and no disk is left with a RAID header or a signature. What it does not show: an array mounted again after a stop that was refused, real drives, and an array under LVM or encryption, which is refused and not taken down.

## [0.5.70] - 2026-11-02

Components: CasaOS-UI `v0.4.120`. Unchanged from v0.5.69: CasaOS `v0.4.89`, CasaOS-AppManagement `v0.4.83`, CasaOS-LocalStorage `v0.4.54`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

v0.5.69 was published as a pre-release and is not offered to anyone; this release replaces it and carries everything it described (SnapRAID for the merged storage, the way back from restic, choosing the files to put back).

### Changed

- **The Repair dialog of SnapRAID says what a repaired file looks like.** `snapraid fix` puts the bytes of a lost file back but keeps neither its owner nor its permissions: a file that was `644` and owned by user 1234 comes back `600` and owned by root. An app that runs as another user cannot read what was repaired until its owner and permissions are set again, so the dialog says it before the name of the disk is typed, in English and in French. Putting the owner and the permissions back by itself is not done ([ReCasaOS/CasaOS-UI#81](https://github.com/ReCasaOS/CasaOS-UI/pull/81)).

### Proof

The install check of v0.5.69 is what found it: SnapRAID passed its first sync, its sync held back after thirty files were removed and its repair, and the step failed only when the script read a repaired file without `sudo`. That script now reads it with `sudo` and prints the owner and the mode of a repaired file next to those of a file that was never lost. Result ([run 41430165416](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/41430165416)): every leg is green, the SnapRAID step included. The first sync adds 52 files, the sync after thirty removals is held back, the repair brings the files back and a deleted 5 MB file comes back with the same SHA-256, the full check passes and a disk that is not mounted stops everything. A repaired file is `600 root:root` where a file that was never lost is `644 root:root`, which is what the dialog now says. What it does not show: removing a data disk from an existing setup, a parity disk on a RAID array or an encrypted storage, real drives, and a restic repository on a real S3 or SFTP remote.

## [0.5.69] - 2026-11-02

Components: CasaOS-AppManagement `v0.4.83`, CasaOS-LocalStorage `v0.4.54`, CasaOS-UI `v0.4.119`. Unchanged from v0.5.68: CasaOS `v0.4.89`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **SnapRAID protects the merged storage against the loss of a disk.** In Storage manager, on the Merged Storage tab, pick one or two storages of their own as parity: if a merged disk dies, a new one is rebuilt from the parity, while every disk stays an ordinary disk that can be read anywhere. `snapraid` is installed from the Debian archive the first time, as `mdadm` is for a RAID array. The box syncs every night at 3 (the hour is a setting of the API, not yet of the panel) and checks the disks on Sundays after a good sync; files written after the last sync are not protected until the next one. A sync that finds more than 40 files removed since the last one is held back, with the reason on screen and a **Sync anyway** button, so a deleted folder or an unmounted disk does not wipe out the protection of what it held. Nothing runs while a data or parity disk is not mounted where it was set up. **Repair…** puts back the files lost from a disk, as they were at the last sync, and asks for the name of the disk to be typed again. Removing the protection leaves the disks, their files and the parity files alone ([ReCasaOS/CasaOS-LocalStorage#19](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/19), [ReCasaOS/CasaOS-UI#80](https://github.com/ReCasaOS/CasaOS-UI/pull/80)).
- **A destination kept with restic can go back to rclone, and be resumed.** **Switch back to rclone…** in Settings, Backups, Destinations makes the next backups stamped copies again. Nothing is deleted: the repository stays on the destination, the box keeps its password, what the repository holds stays listed and restorable, and a schedule's retention counts the copies of both kinds. **Resume restic** switches the destination to restic again with the password it already has ([ReCasaOS/CasaOS-AppManagement#34](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/34), [ReCasaOS/CasaOS-UI#78](https://github.com/ReCasaOS/CasaOS-UI/pull/78)).
- **Choose the files to put back from a backup.** **Choose files…** in the restore dialog opens the backup folder by folder and puts back only what is ticked, over the files that are there and deleting nothing else; the app is stopped while they are copied. The backup of the box itself is still restored whole ([ReCasaOS/CasaOS-AppManagement#35](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/35), [ReCasaOS/CasaOS-UI#79](https://github.com/ReCasaOS/CasaOS-UI/pull/79)).

### Proof

The install check of this release (result added after the check) is the first to protect two disks with SnapRAID on loop devices: a refused setup, a first sync, a sync held back when thirty files are gone, a repair that needs the disk typed again and brings a deleted file back byte for byte, a full check of the disks, and a disk that is not mounted. It also takes a destination from restic back to rclone and reads the backups of both kinds, and looks inside a backup to put back a folder and a file. What it does not show: removing a data disk from an existing SnapRAID setup, a parity disk on a RAID array or an encrypted storage, real drives, and a restic repository on a real S3 or SFTP remote. Result ([run 41412454351](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/41412454351)): every leg is green except the SnapRAID step on the amd64 leg with the preinstalled Docker, which is described under 0.5.70; the steps that take a destination back to rclone from restic and that browse a backup passed on that leg.

## [0.5.68] - 2026-11-01

Components: CasaOS `v0.4.89`, CasaOS-AppManagement `v0.4.82`, CasaOS-UI `v0.4.118`. Unchanged from v0.5.67: CasaOS-LocalStorage `v0.4.53`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Added

- **An S3 destination can name its bucket.** Until now the bucket of an S3 backup was the name of the app, which providers that share one namespace for every customer refuse. The destination form has a **Bucket** field (**Folder (optional)** for the other backends): the backups lie inside it, encrypted or not, and with restic the repository is `<bucket>/casaos-restic`. A destination without one is made as before ([ReCasaOS/CasaOS-AppManagement#32](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/32), [ReCasaOS/CasaOS-UI#76](https://github.com/ReCasaOS/CasaOS-UI/pull/76)).
- **A restic repository is checked once a week, and you are told when it is not sound.** The box runs `restic check` on every destination switched to restic: a week after the last good check, a day after a failed one, one at a time, and not while the move to another Debian is open. A repository that does not check out raises an alert, in the same place as a failed backup: *The restic repository at "nas" does not check out*. The check reads the index, the snapshots and the list of packs with their sizes; it does not read the data inside the packs, which would mean downloading the whole repository every week. Settings, Backups, Destinations shows how the last check went and has a **Check repository** button for a check now ([ReCasaOS/CasaOS-AppManagement#33](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/33), [ReCasaOS/CasaOS#65](https://github.com/ReCasaOS/CasaOS/pull/65), [ReCasaOS/CasaOS-UI#77](https://github.com/ReCasaOS/CasaOS-UI/pull/77)).
- **The installer asks for a GitHub star once**, in its last lines, on the first install only ([ReCasaOS/CasaOS-Install#82](https://github.com/ReCasaOS/CasaOS-Install/pull/82)).

### Fixed

- **Uninstalling an app no longer deletes its named volumes when the data is not to go.** `Delete userdata` governed the config folder only, and a successful uninstall removed the volumes of the app (a database) whatever it said. They now go with the config folder and stay without it, and the next install of the app finds its data. The dialog says so ([ReCasaOS/CasaOS-AppManagement#30](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/30), [ReCasaOS/CasaOS-UI#76](https://github.com/ReCasaOS/CasaOS-UI/pull/76)).
- **Checking an S3 destination works.** S3 has no *About*, which rclone reports as an error, so the check answered 500 for a destination that worked. It lists the destination instead, and a bucket that is not there says so ([ReCasaOS/CasaOS-AppManagement#31](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/31)).

### Changed

- The photographs of the 2022 dashboard and the contributors file are out of the CasaOS repository ([ReCasaOS/CasaOS#64](https://github.com/ReCasaOS/CasaOS/pull/64)). A development stack that relocates its data with `DataPath` takes the restic keys and the check records along, which changes nothing on a box ([ReCasaOS/CasaOS-AppManagement#27](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/27), by [nightfullstar](https://github.com/nightfullstar)).

### Proof

The install check of this release ([run 41319405609](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/41319405609)) is the first to make an S3 destination with a bucket and to keep a restic repository in it, to run a repository check on demand over SFTP and over S3 and read its record back, to name a bucket that is not there, and to uninstall an app that has a named volume twice: once without deleting the data, where the volume and what is in it must still be there for the next install, and once deleting it, where the volume must be gone. Result: every leg is green, the five QEMU legs and the four others, and the three new steps ran and passed on the three legs that run them (amd64 with the preinstalled Docker, amd64 with the current Docker, arm64 with the preinstalled Docker; the arm64 leg with the current Docker only checks the engine and skips them). What it does not show: a provider's own S3, and the weekly pass itself (an hour ticker; the check it runs is the one the button runs).

## [0.5.67] - 2026-10-31

Components: CasaOS-AppManagement `v0.4.79`. Unchanged from v0.5.66: CasaOS `v0.4.88`, CasaOS-LocalStorage `v0.4.53`, CasaOS-UI `v0.4.116`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`, restic `v0.19.1`.

### Fixed

- **A backup to a destination kept with restic works.** In v0.5.66 a destination could be switched to restic but the first backup to it failed with `unable to locate cache directory: neither $XDG_CACHE_HOME nor $HOME are defined`: the service has neither variable, creating the repository does not need a cache and a backup does. restic is now told to keep its cache in `/var/cache/casaos/restic` ([ReCasaOS/CasaOS-AppManagement#29](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/29)). Backups to destinations that are not switched were never affected.

### Proof

The install check of v0.5.66 is what found it, on three legs with the same error; nothing after the first backup had run. The real-binary test now runs without those two variables, as the service does, and fails with that message when the setting is left out. The install check of this release is the first to take two backups with restic, restore the first and look at the owner of the file. Result ([run 41216302763](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/41216302763)): every leg is green, and the two restic steps ran and passed on the three legs that run them (amd64 with the preinstalled Docker, amd64 with the current Docker, arm64 with the preinstalled Docker; the arm64 leg with the current Docker only checks the engine and skips them). The destination is switched and the password comes back once, the key file is root-only and a second switch is refused; two backups of an app are taken and the destination holds a repository with nothing of the app readable in it; it lists both runs; the restore of the first brings its content back, removes the file added since and puts back the owner of the file (set to 1234 beforehand), and the app is up again. What it does not show: a real S3 or SFTP remote under restic, since the destination is an `alias` onto a local folder.

## [0.5.66] - 2026-10-31

**Known problem, fixed in 0.5.67:** a backup to a destination switched to restic fails (no cache directory); switching itself works.

Components: CasaOS-AppManagement `v0.4.78`, CasaOS-UI `v0.4.116`, and a new one, restic `v0.19.1`. Unchanged from v0.5.65: CasaOS `v0.4.88`, CasaOS-LocalStorage `v0.4.53`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`.

### Added

- **A backup destination can keep its backups with restic.** In Settings, Backups, Destinations, **Keep with restic...** switches a destination: from then on a backup there goes into a restic repository (folder `casaos-restic`, reached through the same rclone remote, so credentials and backends are configured once). A backup costs what changed since the last one instead of another full copy, and files keep their owners and permissions, which an rclone copy loses. It is opt-in per destination; the runs, schedules, retention and restores are the same ones. Backups already at the destination stay where they are and can still be restored, but are no longer listed once it is switched, and there is no way back yet.
- **The password of the repository is shown once**, in a dialog that has to be acknowledged. It is kept on the box in `/var/lib/casaos/backups/restic/<name>.key` (root only). **The box's own backup does not hold it**: a key kept inside the repository it opens would not open anything on a new box. Write it down; without it the repository cannot be read. Giving the dialog the password of a repository that is already there attaches the destination to it, which is how backups are reached again from another box.
- `GET` and `PUT /v2/app_management/backup/destinations/{name}/restic` ([ReCasaOS/CasaOS-AppManagement#28](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/28), [ReCasaOS/CasaOS-UI#75](https://github.com/ReCasaOS/CasaOS-UI/pull/75)).
- **restic is installed at a pinned version**, from its own release, with one digest per architecture checked before it is unpacked, like rclone. It is optional: if it cannot be downloaded the install goes on with a warning and the switch answers that restic is not installed. A digest that does not match ends the install. `bzip2` joins the dependencies, since restic is published as `.bz2`.

### Proof

The commands are tested with a faked restic, and once with the real restic 0.19.1 on Linux (back a folder up twice, change it, restore, purge one run). The install check, which runs against this release, switches an `alias` destination, takes two backups of an app with restic, finds a repository on disk with nothing of the app readable in it, restores the first and expects the first content back, the file added since gone and the file's owner (set to 1234) kept. What it does not show: a real S3 or SFTP remote under restic.

## [0.5.65] - 2026-10-31

Components: CasaOS-LocalStorage `v0.4.53`, CasaOS-UI `v0.4.115`. Unchanged from v0.5.64: CasaOS `v0.4.88`, CasaOS-AppManagement `v0.4.77`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`.

### Added

- **A RAID 1 of three drives can be changed to a RAID 5 too, with no drive to add.** The **Change to RAID 5** button shows on a healthy mirror of three active drives (no spare). The window names the last drive of the mirror, which comes out, is erased and goes back in as the third drive of the RAID 5, and goes only once that drive's name is typed again. It also says what is lost: **a mirror of three survives two failed drives, a RAID 5 survives one**. What is gained is room, twice what the mirror held. As for a mirror of two, the array stays usable while it reorganizes, and **Use the new space** grows the filesystem afterwards.
- mdadm can only take out the member in the **last slot** when it cuts a RAID 1 down from three drives to two, so `GET /v1/disks/raid` now tells each member's `slot` (-1 for a spare), and the call refuses (400) any other drive, naming the right one. It is also refused for a mirror that is degraded or resynchronizing (409), for a spare in the array, and for a disk that holds anything besides that drive and the array (another partition, the system disk).
- A step that fails says what state the array is left in and puts the drive back in the mirror while that is possible. A drive that has just been failed is given a few seconds to be let go by the kernel before it is taken out (up to ten tries).

### Proof

The commands are tested with a simulated `mdadm`. The RAID proof (`raid-proof`, dispatch only) now has thirteen blank drives and a step 7d: a RAID 1 of three drives made by the product, four refusals that leave it as it was (the first drive, a wrong confirmation, a blank drive that is not a member, RAID 6), the change to a RAID 5 of the same three drives with its file unchanged, the filesystem grown, and after a restart of the guest the RAID 5, its file and its filesystem size ([ReCasaOS/CasaOS-Install#75](https://github.com/ReCasaOS/CasaOS-Install/pull/75)). Result on this release ([run 41196186349](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/41196186349)): **no check fails**, 78 pass on Debian 12 and 76 on Ubuntu 24.04 (whose image already has `mdadm`, so its two checks of the product installing it are skipped). In the new step the array tells the slot of each of its three drives, the four refusals leave the mirror as it was, the array ends as a RAID 5 of the same three drives, whole and idle, with its file unchanged and more than 1.5 times the room; after the filesystem step the filesystem holds more than 1.5 times what it did, no `raid-*.backup` file is left, and after a restart of the guest the RAID 5, its file and its grown filesystem are all back. What it cannot show: giving the bitmap back on a RAID 5 of 100 GiB or more, since its drives are 64 MiB.

## [0.5.64] - 2026-10-31

Components: CasaOS-LocalStorage `v0.4.52`, CasaOS-UI `v0.4.114`. Unchanged from v0.5.63: CasaOS `v0.4.88`, CasaOS-AppManagement `v0.4.77`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`.

### Added

- **A RAID 1 of two drives can be changed to a RAID 5 of three, from Storage.** A mirror that is healthy and doing nothing else gets a **Change to RAID 5** button. A blank drive is chosen (it must be at least as big as the array's members) and erased once its name is typed again. The array stays usable while it reorganizes onto the new drive in the background, which takes hours for large drives, and its tag reads "Reshaping 42 %". Do not switch the box off before it is over.
- **Use the new space.** Once the reorganization is over, the RAID 5 holds twice what the mirror held but the filesystem on it has not grown. A **Use the new space** button appears when the array holds clearly more than the filesystem, and grows an ext2, ext3 or ext4 filesystem into the room, mounted or not.
- Only RAID 1 to RAID 5 is offered (RAID 6 and the other levels answer 400). `POST /v1/disks/raid/:name/level` and `POST /v1/disks/raid/:name/filesystem` in LocalStorage; `GET /v1/disks/raid` also tells the array's `size` and whether it keeps a `bitmap`.
- A step that fails brings the array back to a RAID 1 with its bitmap, and the error says whether that worked. A mirror that is degraded or resynchronizing is refused (409) before any drive is touched. The write-intent bitmap, which a reshape refuses, is taken off first; it is given back by the filesystem step once the RAID 5 holds 100 GiB or more, where mdadm would have given it by itself. The reshape's backup file is kept on the system disk (`raid-<name>.backup` in the database folder), never on the array, and removed by the filesystem step.

### Proof

The commands are tested with a simulated `mdadm`. The RAID proof (`raid-proof`, dispatch only) now has ten blank drives and a step that makes a RAID 1 with the product, adds a bitmap by hand, checks seven refusals that leave it and the drives as they were, changes it to a RAID 5, grows the filesystem, and after a restart of the guest looks for the RAID 5, its file and its filesystem size ([ReCasaOS/CasaOS-Install#72](https://github.com/ReCasaOS/CasaOS-Install/pull/72)). Result on this release ([run 41184071313](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/41184071313)): **no check fails**, 60 pass on Debian 12 and 58 on Ubuntu 24.04 (whose image already has `mdadm`, so its two checks of the product installing it are skipped). In the new step the bitmap added by hand is seen by `GET /v1/disks/raid`, the seven refusals leave the array and the drives as they were, the array ends as a RAID 5 of three drives, whole and idle, with no bitmap left, its file unchanged and twice the room; after the filesystem step the filesystem holds more than 1.5 times what it did, no `raid-*.backup` file is left, and after a restart of the guest the RAID 5, its file and its grown filesystem are all back. What it cannot show: giving the bitmap back on a RAID 5 of 100 GiB or more, since its drives are 64 MiB.

## [0.5.63] - 2026-10-30

Components: CasaOS-LocalStorage `v0.4.51`. Unchanged from v0.5.62: CasaOS `v0.4.88`, CasaOS-AppManagement `v0.4.77`, CasaOS-UI `v0.4.113`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`.

### Fixed

- **A storage on a RAID array no longer keeps the storages after it from being mounted again at boot.** The unit that mounts the storages again before Docker (`casaos-local-storage-first`) read the first partition of each device it had just mounted. A RAID array holds its filesystem itself and has no partition, so the unit panicked (`index out of range [0] with length 0`) and every storage listed after the array stayed unmounted; the wait for the merges that follows it was skipped as well. This has been so for any storage made on a RAID array since v0.5.59, and went unseen because the proof's only such storage came last. The device is now asked for its own mount point when it has no partition ([ReCasaOS/CasaOS-LocalStorage#16](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/16)). If you are on v0.5.59 to v0.5.62 and have a storage on a RAID array, upgrade, then restart once: until then, mount the storages listed after it by hand after each restart.

### Proof

Found by the RAID proof on v0.5.62 (below). The proof now also prints the journal of that unit when a leg fails ([ReCasaOS/CasaOS-Install#69](https://github.com/ReCasaOS/CasaOS-Install/pull/69)). Result on this release ([run 41110630169](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/41110630169)): **no check fails**, 37 pass on Debian 12 and 35 on Ubuntu 24.04 (whose image already has `mdadm`, so its two checks of the product installing it are skipped). That includes `raid0-data-after-reboot`, the one that failed on v0.5.62: the RAID 0 and the RAID 1 storages, both made by the product, are mounted again after the restart with their files intact, and so is the mirror made by hand and repaired.

## [0.5.62] - 2026-10-30

Components: CasaOS-LocalStorage `v0.4.50`, CasaOS-UI `v0.4.113`. Unchanged from v0.5.61: CasaOS `v0.4.88`, CasaOS-AppManagement `v0.4.77`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`.

### Added

- **A RAID 0 can be made from Create RAID, from 2 drives.** It has no protection: one failed drive loses everything on the storage. So the window asks for a box to be ticked saying so (it is forgotten when the level changes), the estimate says that one failed drive loses everything, and the call carries `accept_data_loss`. Without it the API answers 400 before any drive is looked at or wiped. It suits data that can be made again (a cache, a scratch folder). It is the last level in the list, so the window still opens on RAID 1, and the status line of a RAID 0 carries a "No protection" tag. `linear` stays refused ([ReCasaOS/CasaOS-LocalStorage#15](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/15), [ReCasaOS/CasaOS-UI#72](https://github.com/ReCasaOS/CasaOS-UI/pull/72)).

### Proof

Creating a RAID 0 is tested with a simulated `mdadm`. The RAID proof (`raid-proof`, dispatch only) now has a RAID 0 leg: the product refuses it without the consent and wipes nothing, makes it with the consent, mounts it under `/media/Fast`, and after a restart of the guest the array is assembled again with its file intact ([ReCasaOS/CasaOS-Install#67](https://github.com/ReCasaOS/CasaOS-Install/pull/67)). Result on this release ([run 41104111637](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/41104111637)): on Debian 12 and Ubuntu 24.04 the refusals, the creation, the mount, the file and the array assembled again after the restart all pass, and one check fails, `raid0-data-after-reboot`: **the RAID 0 is not mounted again after the restart.** The cause, read in the unit's journal ([run 41107522581](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/41107522581)), is not the RAID 0 but the boot unit panicking on the RAID 1 storage mounted before it (see v0.5.63). **On v0.5.62, a storage on a RAID array is usable once made, but the storages listed after it are not mounted again after a restart: upgrade to v0.5.63.**

## [0.5.61] - 2026-10-30

Components: CasaOS-LocalStorage `v0.4.49`. Unchanged from v0.5.60: CasaOS `v0.4.88`, CasaOS-AppManagement `v0.4.77`, CasaOS-UI `v0.4.112`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`.

### Fixed

- **`mdadm` is now really installed when a RAID array is made or repaired on a box that lacks it.** v0.5.60 said it did, and on a real box it answered `mdadm is not installed and could not be installed (sudo apt install mdadm): Shell Injection Detected`. The command was run through a helper whose shell-injection check reads `DEBIAN_FRONTEND=noninteractive`, passed as an argument, as a shell assignment and refuses it. `apt-get` is now started directly, with that variable in its environment, and the end of apt's own words goes into the error if it fails. The v0.5.60 line below stands for what it was meant to do, not for what it did ([ReCasaOS/CasaOS-LocalStorage#14](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/14)).
- Nothing was erased by the failed installation: it comes after every check of the request and before the first drive is wiped.

### Proof

Why it was not caught: the tests simulated the command, and the RAID proof installed `mdadm` by hand before it started. The proof now lets the product make its array first, on a guest that has no `mdadm` yet, and checks that the refusals install nothing and that the creation leaves `mdadm` on the guest ([ReCasaOS/CasaOS-Install#65](https://github.com/ReCasaOS/CasaOS-Install/pull/65)). On an image that already has `mdadm` (Ubuntu's, probably) those two checks are skipped and the log says so. Result on this release ([run 41104117488](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/41104117488)): on Debian 12 the product refused five bad requests without installing `mdadm` (`refusals-installed-nothing`), then made its array and left `mdadm` on the guest (`mdadm-installed-by-product`), so the fix works on a real box. On Ubuntu 24.04 the image already has `mdadm`, and those two checks are skipped. Every other check passed on both, the restart included; the only failures were the six RAID 0 checks of the later script, which v0.5.61 does not offer.

## [0.5.60] - 2026-10-30

Components: CasaOS-LocalStorage `v0.4.48`. Unchanged from v0.5.59: CasaOS `v0.4.88`, CasaOS-AppManagement `v0.4.77`, CasaOS-UI `v0.4.112`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`.

### Added

- **`mdadm` is installed for you when a RAID array is made or repaired on a box that lacks it.** Before, the window answered `mdadm is not installed (sudo apt install mdadm)` and left you at the command line. Now `apt-get` installs it, without any question, after every check of the request and before the first drive is wiped, so a refused request installs nothing. If apt cannot (no network, dpkg locked, not Debian or Ubuntu), the answer is the same as before, now saying "and could not be installed", and no drive is touched. The repair window waits 60 seconds for its answer, the creation window 10 minutes: an installation slower than a minute shows a timeout in the repair window while it goes on ([ReCasaOS/CasaOS-LocalStorage#13](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/13)). The install itself is tested with a simulated `apt-get`; the RAID proof installs `mdadm` by hand before it starts, so it does not exercise this path.

## [0.5.59] - 2026-10-30

Components: CasaOS-LocalStorage `v0.4.47`, CasaOS-UI `v0.4.112`. Unchanged from v0.5.58: CasaOS `v0.4.88`, CasaOS-AppManagement `v0.4.77`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`.

### Added

- **A software RAID array can be made from the Storage manager.** A **Create RAID** button sits next to **Create Storage**. The window asks for the name of the storage, a level, and the blank drives to use, shows what the array will hold and how many failed drives it survives, and asks for the name to be typed again before the drives are erased. The levels are RAID 1 (2 drives or more), RAID 5 (3), RAID 6 (4) and RAID 10 (4): the ones that go on when a drive fails. RAID 0 and linear are not offered. Every refusal comes before the first drive is touched (the system disk, a drive that holds something, a drive named twice, too few drives for the level, `mdadm` not installed, a name that is not typed again). Then the drives are wiped, the array is made with `mdadm --create`, formatted and mounted under `/media/<name>` like any new storage, and it is usable at once while it synchronizes ([ReCasaOS/CasaOS-LocalStorage#12](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/12), [ReCasaOS/CasaOS-UI#71](https://github.com/ReCasaOS/CasaOS-UI/pull/71)).

### Fixed

- **A storage on a RAID array is mounted again after a restart even if the array comes up a second late.** The unit that mounts the storages again before Docker did not wait for udev, so a storage on an array assembled late stayed unmounted and the apps wrote to the folder under it, on the system disk. While a drive carries a RAID header with no array on it, the boot now reads the drives again, once a second, 15 seconds at most. A box with no such drive waits for nothing; a drive left over from an array that is gone costs the 15 seconds at each start.

### Proof

The RAID proof (`raid-proof`) passed on this release on Debian 12 and Ubuntu 24.04, 26 checks of 26 on each ([run](https://github.com/ReCasaOS/CasaOS-Install/actions/runs/41076798748)). After the repair of v0.5.53, it now makes a RAID 1 through the API on two blank virtual disks. It first sends six bad requests (the name not typed again, RAID 0, RAID 5 on two disks, the system disk, a member of the other array, a bad name), each answered 4xx with the two disks still blank. Then the array is made, formatted and mounted under `/media/Made`, with a file on it. After a restart of the guest, the array is assembled again, mounted again by ReCasaOS itself, and the file is intact ([ReCasaOS/CasaOS-Install#61](https://github.com/ReCasaOS/CasaOS-Install/pull/61)). Not proven: an array that comes up late at boot. The proof does not make one late, so the wait of the fix above is covered by its unit tests only.

## [0.5.58] - 2026-10-29

Components: CasaOS `v0.4.88`, CasaOS-UI `v0.4.111`. Unchanged from v0.5.57: CasaOS-AppManagement `v0.4.77`, CasaOS-LocalStorage `v0.4.46`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`.

### Fixed

- **A derivative of Debian or Ubuntu is no longer refused every module.** On Linux Mint 22.2, where ReCasaOS installs, `casaos module list` said `os` for `virt`: the module check read `ID=linuxmint` and nothing else, while the installer already reads `ID_LIKE`. A box whose `ID_LIKE` names `ubuntu` or `debian` is now read as the release it is built on when its os-release gives a codename the core knows, from one fixed table (`jammy`, `noble`, `resolute` for Ubuntu 22.04, 24.04, 26.04; `bookworm`, `trixie` for Debian 12, 13). The derivative's own version is never taken for a release, and an unknown codename, none, or a codename under the other distribution's key is still refused with `os`. The `os` check of the plan says both, `ubuntu:24.04 (linuxmint:22.2, UBUNTU_CODENAME=noble)`, and the Modules page shows it. The proofs of the modules run on Debian and Ubuntu only, never on a derivative ([ReCasaOS/CasaOS#60](https://github.com/ReCasaOS/CasaOS/pull/60) and [ReCasaOS/CasaOS-UI#68](https://github.com/ReCasaOS/CasaOS-UI/pull/68), by @Vinz2168; closes [ReCasaOS/CasaOS#56](https://github.com/ReCasaOS/CasaOS/issues/56)).
- **The processor's temperature shows on a box with no thermal zone.** The dashboard read the fixed path `/sys/class/hwmon/hwmon0/temp1_input`, and on a laptop `hwmon0` is the charger, so Intel's `coretemp` (`hwmon2` there, which lists only its cores) was never read and the temperature was 0. The chip is now found by its name, `coretemp` for Intel, `k10temp` and `zenpower` for AMD, with `temp1` when it has one and the hottest core otherwise, before the thermal zones. A board with none of these chips (an ARM board) reads what it read. The power in watts is still read from `intel-rapl` only ([ReCasaOS/CasaOS#61](https://github.com/ReCasaOS/CasaOS/pull/61)).

## [0.5.57] - 2026-10-28

Components: CasaOS-AppManagement `v0.4.77`, CasaOS-UI `v0.4.110`. Unchanged from v0.5.56: CasaOS `v0.4.86`, CasaOS-LocalStorage `v0.4.46`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`.

### Fixed

- **The .env tab, the Compose tab and the .env box of a git app saved the browser's own event instead of the text.** Applying a `.env` failed with `unexpected character "{" in variable name "{\"isTrusted\":true,...}"`, and the Compose tab would have saved that event as the compose file. Since the move to Vue 3, the code editors passed the parent the `input` event of their hidden text area besides the text ([ReCasaOS/CasaOS-UI#67](https://github.com/ReCasaOS/CasaOS-UI/pull/67)).
- **A service behind a profile that is off stays in the app's file.** The file written for an app installed with its `.env` had only the services of the profiles the `.env` turned on, so turning one on later (Watchtower, a proxy) brought nothing back, and the Compose tab did not show an engine behind a profile: the first save, App Store update or image refresh took it out of the app. The file now keeps every service with its profiles, and the `COMPOSE_PROFILES` of the `.env` decides what runs, as with docker compose. The port check of a save skips a service whose profile is off. An app installed before this release has to be installed again once to get the services that were left out ([ReCasaOS/CasaOS-AppManagement#26](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/26)).
- **The image of a service that has `build:` and `image:` is pulled when it is not on the box, and a private registry's login is seen.** A compose file installed as a custom app, written for a CI that pushes the images, ended with `No such image`: a pull never fetched a service that has a build section. And the pull read the registry login from `/config.json`, never from `~/.docker/config.json` where `docker login` writes it. Both are fixed; an image that is already on the box is not replaced ([ReCasaOS/CasaOS-AppManagement#25](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/25)).
- **The web UI port can be changed again from the settings.** The panel sent the port as a number, and the gateway reads it as text: the change was refused with `Unmarshal type error: expected=string, got=number` ([ReCasaOS/CasaOS-UI#65](https://github.com/ReCasaOS/CasaOS-UI/pull/65)).
- **`${HOME}` in a compose file is the user's home when the service has none.** A service started by systemd has no `HOME`, so a volume such as `${HOME}/.docker/config.json` (the usual Watchtower one) was taken for the name of a volume, and the install failed with `refers to undefined volume $HOME/...`. A volume path that starts with a variable the `.env` does not define now says which variable has no value ([ReCasaOS/CasaOS-AppManagement#24](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/24)).
- **The help under Install as written says what the form really does** to a compose: it rewrites the ports, the commands and the volumes, and adds limits. It does not drop `depends_on` or `healthcheck`, as v0.5.55 said ([ReCasaOS/CasaOS-UI#66](https://github.com/ReCasaOS/CasaOS-UI/pull/66)).

## [0.5.56] - 2026-10-28

Components: CasaOS-AppManagement `v0.4.75`, CasaOS-UI `v0.4.108`. Unchanged from v0.5.55: CasaOS `v0.4.86`, CasaOS-LocalStorage `v0.4.46`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`.

### Added

- **`COMPOSE_PROFILES` in the `.env` installed with an app turns its profiles on**, as docker compose reads it. Before, every service behind a profile was left out of the app, and nothing in its `.env` could bring it back. A service of a profile it names is now installed and runs. A service of another profile (a reverse proxy, an updater) is still left out ([ReCasaOS/CasaOS-AppManagement#23](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/23)).

### Fixed

- **The custom app form takes what a service shares through a YAML anchor** (`<<: *php`). Such services reached the form with no image, environment or volumes ([ReCasaOS/CasaOS-UI#64](https://github.com/ReCasaOS/CasaOS-UI/pull/64)).

## [0.5.55] - 2026-10-28

Components: CasaOS-AppManagement `v0.4.74`, CasaOS-UI `v0.4.107`. Unchanged from v0.5.54: CasaOS `v0.4.86`, CasaOS-LocalStorage `v0.4.46`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`.

### Added

- **A customized app is installed together with its `.env`.** The Import window takes the app's `.env` next to the compose, pasted or dropped as a file. The compose is checked with its values, an `env_file: .env` included, and the `.env` is written next to the app's `docker-compose.yml`, readable by root only. A `${KEY}` of the compose stays as written, so the `.env` remains editable afterwards from the app's settings. A key CasaOS sets itself (`TZ`, `PUID`, `PGID`, `AppID`) is refused with its name ([ReCasaOS/CasaOS-AppManagement#22](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/22)).
- **Install as written.** The Import window can send the compose, and its `.env`, straight to the install. The form rewrites the ports, the commands and the volumes of every service and adds limits, so a stack written for docker compose could not be installed through it: a port with a variable such as `${HTTP:-127.0.0.1:8080}:80` and a shell-form command come out broken. (This entry first said the form dropped `depends_on`, `healthcheck`, `deploy`, `profiles` and `env_file`. It keeps them.) A compose without a name asks for one, and nothing else of the text changes, anchors included ([ReCasaOS/CasaOS-UI#63](https://github.com/ReCasaOS/CasaOS-UI/pull/63)).

## [0.5.54] - 2026-10-28

Components: CasaOS-AppManagement `v0.4.73`, CasaOS-UI `v0.4.106`. Unchanged from v0.5.53: CasaOS `v0.4.86`, CasaOS-LocalStorage `v0.4.46`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`.

The RAID proof (`raid-proof`) passed on v0.5.53 on Debian 12 and Ubuntu 24.04, 13 checks of 13 on each. It made a real mdadm RAID 1 on virtual disks, failed a disk, took it out and added a new disk through the API, and checked the refusals. The array rebuilt, and survived a restart with its data intact. This release adds the fixes below and is published as a pre-release until its install check is green.

### Added

- **A git app deploys the compose file and the profiles its `.env` names**, as `docker compose` reads them. `COMPOSE_FILE=docker-compose.prod.yml` chooses the file, or files, to deploy. `COMPOSE_PROFILES=engine` turns profiles on, for the build as well as the start. Before, a git app deployed only `compose.yaml`, `compose.yml`, `docker-compose.yaml` or `docker-compose.yml`, and never built a service behind a profile. The deploy dialog says so ([ReCasaOS/CasaOS-AppManagement#21](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/21), [ReCasaOS/CasaOS-UI#62](https://github.com/ReCasaOS/CasaOS-UI/pull/62)).

### Fixed

- **A compose file pasted at install time now uses a variable's default or message when nothing sets the variable.** `${FILES:-4}` was "$FILES", so a number written that way (replicas, a port) failed to load, and `${PASSWORD:?message}` never showed its message ([ReCasaOS/CasaOS-AppManagement#20](https://github.com/ReCasaOS/CasaOS-AppManagement/pull/20)).

## [0.5.53] - 2026-10-27

Components: CasaOS-LocalStorage `v0.4.46`, CasaOS `v0.4.86`, CasaOS-UI `v0.4.105`. Unchanged from v0.5.52: CasaOS-AppManagement `v0.4.72`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`.

Published as a pre-release until the RAID proof (`raid-proof`) is green on real guests.

### Added

- **The state of each software RAID array (mdadm).** The Storage manager shows it under the storage on the array: healthy, degraded, rebuilding (with the percent and the time left), resyncing, checking, or not running. It also shows the array's level and its disks (failed, rebuilding, spare) and how many disks are missing. An array with no storage mounted on it is listed on its own. The storage widget on the home page adds a RAID tag when an array needs you. The state is read from the kernel; mdadm is not needed for it ([ReCasaOS/CasaOS-LocalStorage#8](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/8), [ReCasaOS/CasaOS-UI#60](https://github.com/ReCasaOS/CasaOS-UI/pull/60)).
- **Alerts for RAID arrays**, checked every five minutes in the Disks category. One tells when an array is degraded, naming the failed disk when there is one. One tells when an array stops running. One tells when an array is complete again, which is how a finished rebuild is told ([ReCasaOS/CasaOS#59](https://github.com/ReCasaOS/CasaOS/pull/59)).
- **Repairing an array from the Storage manager.** *Add a disk* erases a blank disk and adds it where one is missing or failed, and the array then rebuilds onto it. Only blank disks at least as big as the array's members are offered, and the disk's name must be typed again. *Take out* removes a failed disk. Both need mdadm, which an array almost always comes with ([ReCasaOS/CasaOS-LocalStorage#9](https://github.com/ReCasaOS/CasaOS-LocalStorage/pull/9), [ReCasaOS/CasaOS-UI#61](https://github.com/ReCasaOS/CasaOS-UI/pull/61)).

## [0.5.52] - 2026-10-27

Components: CasaOS `v0.4.85`, CasaOS-UI `v0.4.104`. Unchanged from v0.5.51: CasaOS-AppManagement `v0.4.72`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-LocalStorage `v0.4.45`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`.

### Added

- **A trash in Files.** Deleting moves items to the trash of their disk, where they stay thirty days. Restore puts an item back where it was: if the name is taken it comes back as "photo (restored).jpg", and if its folder is gone the folder is made again. The trash can also delete an item for good or empty itself. The confirmation has a box to delete permanently instead. A read-only or network disk has no trash: the dashboard names those items and offers to delete them permanently. The trash uses the freedesktop.org layout (`.Trash-0` at the root of each disk), so Linux file managers see the same one. Under `[file] ManagementRoots`, it shows and restores only what was below a root ([ReCasaOS/CasaOS#58](https://github.com/ReCasaOS/CasaOS/pull/58), [ReCasaOS/CasaOS-UI#59](https://github.com/ReCasaOS/CasaOS-UI/pull/59)).

### Fixed

- On a phone, the home page fits the screen's width instead of running past its right edge, and the sidebar slides in and out properly ([ReCasaOS/CasaOS-UI#58](https://github.com/ReCasaOS/CasaOS-UI/pull/58)).

## [0.5.51] - 2026-10-25

Components: CasaOS-UI `v0.4.103`. Unchanged from v0.5.50: CasaOS `v0.4.84`, CasaOS-AppManagement `v0.4.72`, module `virt` `v0.2.3`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-LocalStorage `v0.4.45`, CasaOS-Gateway `v0.4.31`, rclone `v1.75.1`.

### Changed

- A virtual machine's tile in the app grid shows the mark of the system it runs (Debian, Ubuntu, Windows, Home Assistant…), in a colour that stays readable in both themes; a machine with no known system keeps the screen ([ReCasaOS/CasaOS-UI#57](https://github.com/ReCasaOS/CasaOS-UI/pull/57), by @Vinz2168).

## [0.5.50] - 2026-10-24

Components: CasaOS `v0.4.84`, CasaOS-AppManagement `v0.4.72`, CasaOS-Gateway `v0.4.31`, CasaOS-UserService `v0.4.33`, CasaOS-MessageBus `v0.4.30`, CasaOS-LocalStorage `v0.4.45`, CasaOS-UI `v0.4.102`, module `virt` `v0.2.3`. Unchanged from v0.5.49: rclone `v1.75.1`.

Most of this release was contributed by @ppenguin.

### Security

- **A refresh token no longer opens any route.** It is signed with the same key as the access token and lives seven days; every service but the core accepted it as an access token. Only the access token is accepted now, and the refresh call is unchanged ([ReCasaOS/CasaOS-Common#10](https://github.com/ReCasaOS/CasaOS-Common/pull/10)).
- echo `v4.16.1` in every service, containerd `v2.3.6` in app management, and patched dashboard dependencies (dompurify, music-metadata, build tools), from Dependabot alerts.

### Added

Every setting below is opt-in: left unset, nothing changes.

- **`[file] ManagementRoots`** (casaos.conf) confines the file manager to the folders you list: every path, upload, copy and move is checked, links that lead out are refused, and a root itself cannot be deleted, renamed or moved ([ReCasaOS/CasaOS#49](https://github.com/ReCasaOS/CasaOS/pull/49)).
- **`[server] ImageManaged = true`** for hosts whose system image owns updates and packages (NixOS, A/B images): the package, OS and update routes are absent and the dashboard hides them, and modules come from units shipped in the image ([ReCasaOS/CasaOS#53](https://github.com/ReCasaOS/CasaOS/pull/53), [ReCasaOS/CasaOS-UI#55](https://github.com/ReCasaOS/CasaOS-UI/pull/55)).
- **`[app] FirstAdmin = local`** (user-service.conf): the first administrator is created on the machine with `casaos-user-service -bootstrap-admin`, and nobody on the network can claim an empty box ([ReCasaOS/CasaOS-UserService#6](https://github.com/ReCasaOS/CasaOS-UserService/pull/6)).
- **`[server] SambaMainConfig = external`**: the host owns `smb.conf` and CasaOS manages only `smb.casa.conf`, which `smb.conf` must include ([ReCasaOS/CasaOS#55](https://github.com/ReCasaOS/CasaOS/pull/55)).
- `Authorization: Bearer <token>` is accepted by every service as well as the bare token ([ReCasaOS/CasaOS#46](https://github.com/ReCasaOS/CasaOS/issues/46)).

### Fixed

- Editing or removing a share reloads Samba and closes only that share, instead of restarting it and cutting every open transfer ([ReCasaOS/CasaOS#42](https://github.com/ReCasaOS/CasaOS/pull/42)).
- When the app grid fails to load, the built-in apps stay, the icon order is no longer saved without your apps, and the error shows once ([ReCasaOS/CasaOS-UI#53](https://github.com/ReCasaOS/CasaOS-UI/pull/53), [#56](https://github.com/ReCasaOS/CasaOS-UI/pull/56)).
- The message bus keeps subscriptions made before it starts, and no longer crashes when an event arrives as it stops ([ReCasaOS/CasaOS-MessageBus#4](https://github.com/ReCasaOS/CasaOS-MessageBus/pull/4), [#7](https://github.com/ReCasaOS/CasaOS-MessageBus/pull/7)).
- `casaos-user-service -ru` writes the new password and clears two-factor authentication in one write, and says so when it fails ([ReCasaOS/CasaOS-UserService#6](https://github.com/ReCasaOS/CasaOS-UserService/pull/6)).

## [0.5.49] - 2026-10-23

Components: CasaOS `v0.4.83`, CasaOS-UserService `v0.4.32`. Unchanged from v0.5.48: CasaOS-UI `v0.4.101`, CasaOS-AppManagement `v0.4.71`, module `virt` `v0.2.2`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, rclone `v1.75.1`.

### Fixed

- **One bad upload request no longer blocks every later upload.** A chunk number outside the file, or a chunk count its size cannot have, made the upload the file manager uses fail while it held its lock: every upload after it hung until the core restarted. Both are refused now, and the older upload route checks its chunk number before using it as a file name ([ReCasaOS/CasaOS#50](https://github.com/ReCasaOS/CasaOS/pull/50)).
- `casaos-user-service -ru` (reset a user's password) exits once done, instead of starting a second user service that took the running one's place at the gateway ([ReCasaOS/CasaOS-UserService#4](https://github.com/ReCasaOS/CasaOS-UserService/pull/4), by @ppenguin).
- The helper scripts run `bash` from PATH, so hosts without `/bin/bash` (NixOS) can run them; Debian and Ubuntu run the same bash ([ReCasaOS/CasaOS-Common#6](https://github.com/ReCasaOS/CasaOS-Common/pull/6), by @ppenguin).

## [0.5.48] - 2026-10-23

Components: CasaOS-UI `v0.4.101`. Unchanged from v0.5.47: CasaOS `v0.4.82`, CasaOS-AppManagement `v0.4.71`, module `virt` `v0.2.2`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, rclone `v1.75.1`.

### Fixed

- On a touch screen, swiping over the app grid scrolls it instead of moving an icon: dragging an icon now starts only after a long press on touch screens (a mouse still drags at once) ([ReCasaOS/CasaOS#37](https://github.com/ReCasaOS/CasaOS/issues/37)).

## [0.5.47] - 2026-10-23

Components: CasaOS `v0.4.82`. Unchanged from v0.5.46: CasaOS-UI `v0.4.100`, CasaOS-AppManagement `v0.4.71`, module `virt` `v0.2.2`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, rclone `v1.75.1`.

### Security

- A token in a URL (`?token=`) is accepted only for reads (GET and websockets), and only the access token is accepted: a leaked download link no longer gives write access, and the refresh token no longer opens the API.
- `GET /v1/sys/version/check`, which answers without signing in, no longer writes a row to the database at every call (anyone could fill the disk).
- The tokens of connected cloud storages (Dropbox, Google Drive, OneDrive) and rclone's replies are no longer written to the logs.
- Samba: a password with a comma can no longer add mount options, and a crafted user name or port is refused.

### Fixed

- **Moving files can no longer delete them.** A move on the same disk is a rename; across disks the source is removed only after a complete copy. A destination inside the source, or a paste into a folder that would overwrite the source's own parent, is refused. Links and bind mounts are taken into account, and no delete ever crosses a mounted disk or network share.
- A failed copy is reported as failed instead of finished; cancelling the running copy stops it and starts the next one; a cancelled overwrite keeps the old file.
- Uploads close their files, a re-upload no longer keeps the tail of an older file, and an upload over an existing file keeps its permissions, owner and links. Saving in the code editor writes a new file and renames it, so a crash never leaves an empty file.
- The core no longer crashes on the Drop page's websocket or in the progress of copies, and no longer stays down when the gateway is restarting at the same moment (it waits up to two minutes).
- A Samba connection whose server is unreachable at boot is kept instead of deleted, can be deleted from the dashboard, and an unmount that fails never deletes files on the share.
- Installing or updating a module no longer kills apt or dpkg on a timer (only the download is time-limited), and the operating-system upgrade sees a module command started by hand.
- The end of a resource alert is delivered even during an update; the repeat count of an alert only says "since" within a day.
- The machine's statistics record the free space of `/` only, so mounting and unmounting disks over months no longer uses up the series.
- An old `casaos.conf` no longer resets the dashboard's port at every start.

## [0.5.46] - 2026-10-22

Components: none changed (CasaOS `v0.4.81`, CasaOS-AppManagement `v0.4.71`, CasaOS-UI `v0.4.100`, module `virt` `v0.2.2`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, rclone `v1.75.1`).

### Added

- **Installed modules are updated with the release.** When a release is applied (the dashboard's update button, automatic updates, or running the installer again), every module that is installed and has a newer version in the catalogue of the new release is updated too, with the module assistant's own plan, backup and roll-back. A module that cannot be updated keeps running at its old version, and the message says how to retry (the Modules window or `sudo casaos module update <name>`); the installer's exit status never changes. It never installs a module that is not installed and never goes back to an older version. A run by hand can opt out with `--no-module-update` or `RECASAOS_MODULE_UPDATE=0`; the dashboard's update and the automatic updates have no opt-out. On those two paths the update of the modules runs in a unit of its own once the system update has finished, and writes to `/var/log/casaos/upgrade.log`; a reboot while it waits drops the pending module updates, which the Modules window still offers.

### Known limits

- Not yet exercised on a real machine: the shell code is tested with a stand-in for the module assistant and for `systemd-run`. If a module is not updated by a release, update it from the Modules window and tell us.

## [0.5.45] - 2026-10-22

Components: CasaOS-UI `v0.4.100`. Unchanged from v0.5.44: CasaOS `v0.4.81`, CasaOS-AppManagement `v0.4.71`, module `virt` (CasaOS-VirtManagement) `v0.2.2`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, rclone `v1.75.1`.

### Fixed

- **Uploading an image to a module that is too old says so, before sending anything.** The dashboard now asks the virtual machines module with an empty request before it sends a file. A module without the upload route (the dashboard is updated with the system, the module on its own) is reported with "update it in Settings -> Modules" instead of a multi-gigabyte transfer cut with a network error; a name or checksum the module refuses, or a file that already exists, is reported at once too.

This release also publishes v0.5.44 (upload an installation image from the browser), which stayed a pre-release.

## [0.5.44] - 2026-10-21

Components: CasaOS-UI `v0.4.99`, module `virt` (CasaOS-VirtManagement) `v0.2.2`. Unchanged from v0.5.43: CasaOS `v0.4.81`, CasaOS-AppManagement `v0.4.71`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, rclone `v1.75.1`.

### Added

- **Upload an installation image from the browser.** When creating a virtual machine, an *Upload an image* button and a drop zone send an ISO or a disk image (`.iso`, `.qcow2`, `.img`, `.raw`, `.vmdk`, `.vdi`, and `.xz`/`.gz`/`.zip` of them) straight to `/DATA/VM/iso`, with a progress bar (percent, speed, time left), a Cancel button and an optional SHA-256 that the file is checked against. The uploaded image is selected for the new machine. The module checks the name, refuses to overwrite a file, keeps free space for the system, writes to a `.part` file that is renamed only when complete and verified, and bounds both idle time and total time. The limit is 64 GiB by default (`[images] MaxUploadGiB` in the module's configuration).

## [0.5.43] - 2026-10-21

Components: CasaOS-UI `v0.4.98`. Unchanged from v0.5.42: CasaOS `v0.4.81`, CasaOS-AppManagement `v0.4.71`, module `virt` (CasaOS-VirtManagement) `v0.2.1`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, rclone `v1.75.1`.

### Fixed

- **The settings of an app whose Compose file lists its devices in the long form no longer crash the editor.** Opening the settings of an app such as Plex with a graphics device (`source`, `target`, `permissions`) failed with `split is not a function`. The editor now reads every shape a Compose file can use for devices and environment variables (strings, numbers, booleans, empty values, objects), and keeps a device's permissions when it saves. A variable written as a bare `KEY` is saved as `KEY=` (an empty value), not as a pass-through from the host.

## [0.5.42] - 2026-10-21

Components: CasaOS `v0.4.81`, CasaOS-AppManagement `v0.4.71`, CasaOS-UI `v0.4.97`, module `virt` (CasaOS-VirtManagement) `v0.2.1`, all on CasaOS-Common `v0.4.30`. Unchanged from v0.5.41: CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, rclone `v1.75.1`.

### Added

- **System apps are marked.** App Store, Files, Virtual Machines and Statistics carry a small gear chip ("System app") on their card in the app grid.
- **A tile per virtual machine in the app grid.** Each VM of the `virt` module gets a tile (a screen icon with a "VM" chip and a state dot, distinct from containers) right after the Virtual Machines card. A running or paused VM opens its console directly; any other VM opens the Virtual Machines window on it, and nothing is ever started by a click. The tiles are not part of the saved order.

### Fixed

- Statistics list: every container of an app was called `app`; the list now reads `application / service`, with a number for duplicates.
- Statistics charts: the mouse wheel no longer zooms a chart instead of scrolling the page.
- A restart of the core, AppManagement or virt that crosses a minute boundary no longer forgets an alert count in progress: the store writes the minute in progress when it closes (Common `v0.4.30`). The minute in progress counts as its minute, so an alert can fire up to a minute earlier after a restart, never twice.

## [0.5.41] - 2026-10-20

Components: CasaOS `v0.4.80`, CasaOS-AppManagement `v0.4.70`, CasaOS-UI `v0.4.96`, module `virt` (CasaOS-VirtManagement) `v0.2.0`. Unchanged from v0.5.40: CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Added

- **Statistics of the containers, the virtual machines and the machine.** A *Statistics* app in the dashboard shows processor, memory, network, disk and health of every container (including those started by hand), every virtual machine and the machine itself, live and over 7 days, with a list on the left, detailed charts, a common cursor, zoom and a table alternative. History is kept in fixed-size files under `/var/lib/casaos/stats` (about 3 MB per item).
- **Resource alerts.** Each item has its own alert rules (processor above 90 % for 10 minutes and memory above 90 % for 5 minutes by default, editable from the app); a virtual machine that crashes raises an alert too. Alerts show as a banner and a count on the app icon, as a pop-up notification, and reach the phone through the alert hub under the new `resources` category (on by default).
- `virt` `v0.2.0`: the statistics and alert routes of the virtual machines. Memory used by a guest needs the balloon driver, and only virtual machines created from this version report it.

### Known limits

- A restart of the core, AppManagement or virt that crosses a minute boundary forgets a processor or memory count in progress: the alert is late by up to the length of its rule.
- This release is a pre-release: the statistics have been proven by unit tests and, for the dashboard, against a stub of the contract; the proof on real guests (Docker, libvirt) is still to come.

## [0.5.40] - 2026-10-19

Components: CasaOS `v0.4.79`. Unchanged from v0.5.39: CasaOS-UI `v0.4.94`, module `virt` (CasaOS-VirtManagement) `v0.1.3`, CasaOS-AppManagement `v0.4.69`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Fixed

- The plan of the update of a module no longer refuses every update with `apt_failed`: the planner now reads the line that apt prints for a package that is already installed (`Skipping <package>, it is already installed and upgrade is not set.`). v0.5.39, which carries the update of a module, was never promoted to the latest release because of this; v0.5.40 is the release that carries it.

## [0.5.39] - 2026-10-19

Components: CasaOS `v0.4.78`, CasaOS-UI `v0.4.94`. Unchanged from v0.5.38: module `virt` (CasaOS-VirtManagement) `v0.1.3`, CasaOS-AppManagement `v0.4.69`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Added

- **An installed module can be updated.** The Modules window says when the catalogue of this release holds a newer version of an installed module (a badge on its card) and offers *Update*; at a console it is `casaos module plan <name> --update` and `casaos module update <name>`. The plan shows what the update adds and changes nothing. The job backs up the files of the module, stops its service, puts the new files in place, starts it again, and puts the old version back if anything fails; a job that is cut short is recovered by the next update, remove or install. A module the owner had stopped stays stopped, the owner's own configuration and `/DATA` are never touched, and a file the owner edited is kept as the owner left it. The contract is in `docs/os-modules.md`.

## [0.5.38] - 2026-10-19

Components: CasaOS-UI `v0.4.93`. Unchanged from v0.5.37: CasaOS `v0.4.77`, module `virt` (CasaOS-VirtManagement) `v0.1.3`, CasaOS-AppManagement `v0.4.69`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Changed

- **`virt` is now a *core* module**: it has been installed and used to create virtual machines on real machines (Ubuntu 22.04, Debian 12), not only proved on a simulated one.

### Fixed

- The *Modules* window says in words what a half-done package manager means (the new `dpkg_state` check and the `dpkg_broken` failure), in English and French, instead of showing an unknown code.

## [0.5.37] - 2026-10-19

Components: module `virt` (CasaOS-VirtManagement) `v0.1.3`. Unchanged from v0.5.36: CasaOS `v0.4.77`, CasaOS-UI `v0.4.92`, CasaOS-AppManagement `v0.4.69`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Fixed

- **Virtual machines can be created on the NAT network.** `virt` v0.1.3 installs `dnsmasq-base`, which libvirt starts for the network named casaos and only recommends: without it the first machine failed with "Cannot check dnsmasq binary". A box that has `virt` already can run `apt-get install dnsmasq-base`.

## [0.5.36] - 2026-10-19

Components: CasaOS-UI `v0.4.92`, module `virt` (CasaOS-VirtManagement) `v0.1.2`. Unchanged from v0.5.35: CasaOS `v0.4.77`, CasaOS-AppManagement `v0.4.69`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Added

- **`virt` now installs on Ubuntu 22.04** (it already did on Debian 12 and 13, Ubuntu 24.04 and 26.04): `v0.1.2` of the module adds 22.04 to its systems, proven on a simulated libvirt.

### Fixed

- **The Virtual Machines card comes and goes on the dashboard as soon as the module is installed or removed**, without reloading the page.

## [0.5.35] - 2026-10-19

v0.5.34 was tagged but its build stopped before anything was published, so this release carries what it was to carry. Components unchanged from v0.5.33: CasaOS `v0.4.77`, CasaOS-UI `v0.4.91`, CasaOS-AppManagement `v0.4.69`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Added

- **The first optional module, `virt` (virtual machines)**, `CasaOS-VirtManagement` `v0.1.1`. The release now carries a module catalogue with it, so the *Modules* window of the dashboard and `casaos module list|plan|install|remove` offer it. Nothing is installed unless you ask: `casaos module install virt`, the Modules window, or `--module virt` on the installer. It is marked *community*: it was proven on a simulated libvirt (Debian 12, Ubuntu 24.04), not yet on real virtual machines.

## [0.5.34] - 2026-10-19

Components unchanged from v0.5.33: CasaOS `v0.4.77`, CasaOS-UI `v0.4.91`, CasaOS-AppManagement `v0.4.69`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Added

- **The first optional module, `virt` (virtual machines)**, `CasaOS-VirtManagement` `v0.1.1`. The release now carries a module catalogue with it, so the *Modules* window of the dashboard and `casaos module list|plan|install|remove` offer it. Nothing is installed unless you ask: `casaos module install virt`, the Modules window, or `--module virt` on the installer. It is marked *community*: it was proven on a simulated libvirt (Debian 12, Ubuntu 24.04), not yet on real virtual machines.

## [0.5.33] - 2026-10-18

Components: CasaOS `v0.4.77`, CasaOS-UI `v0.4.91`. Unchanged from v0.5.32: CasaOS-AppManagement `v0.4.69`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Added

- **A guided wizard for the upgrade of the operating system**, in the *Operating system* window. Six steps are always visible (check the machine, bring the current release up to date, prepare the plan, rehearse, start the upgrade, restart and check), one sentence says where you are and what the one next action is, and one button does it. It closes the finished refresh, asks for the plan by itself and again when it is older than the refresh, and closes the rehearsal once you have put the machine back, so you no longer have to know what the engine requires in which order. It never hides a stop: a failed, interrupted or half-upgraded run shows its state and its own buttons inside the step, and the wizard offers nothing past a state that needs you. The status of the upgrade now tells the time of the last refresh (`last_refresh_at`), so the wizard resumes at the right step after a reload.

### Fixed

- The assistant for optional modules lets an interrupted install finish dpkg (it ends `apt-get` the way that leaves dpkg clean) and repairs an interrupted dpkg before it installs, instead of leaving the next install to fail. Nothing is offered by the catalogue yet.

## [0.5.32] - 2026-10-18

Components: CasaOS `v0.4.76`. Unchanged from v0.5.31: CasaOS-UI `v0.4.90`, CasaOS-AppManagement `v0.4.69`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Fixed

- **The refresh of Debian 11 no longer stops on the security updates that moved to the archive.** The security index of bullseye on `security.debian.org` still lists packages whose files are gone (404), so `apt-get dist-upgrade` failed on a box whose sources still named it, and the guide told you to edit them. The refresh now reads those lines as `archive.debian.org/debian-security` in the temporary sources it writes (your own files are never changed, and it checks they come back byte for byte), and says what it moved. When a download still gets a 404 from `security.debian.org` the refresh stops with the hint `security_archive_gap`.

## [0.5.31] - 2026-10-18

Components: CasaOS `v0.4.75`, CasaOS-UI `v0.4.90`. Unchanged from v0.5.30: CasaOS-AppManagement `v0.4.69`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Added

- **The assistant for optional modules**, `casaos module list|plan|install|remove|status`, a subcommand of the core, with its API (`/v1/sys/modules`) and a *Modules* page in the dashboard. A module is a service in a repository of its own that you install only if you want it: the release carries a catalogue that pins each module's tag, commit and the checksum of its archive, the assistant downloads only that archive, writes only the files the module declares (its program, its one service unit and a sample configuration), and records them so that *Remove* takes away exactly those. The installer gains `--module <name>`. **No module is offered by this release**: the catalogue is empty until the first module (virtual machines) has been proved on real machines, so the dashboard shows nothing new and nothing changes on your box.

### Changed

- Package updates, backups and the upgrade of the operating system wait while a module is being installed or removed, and the other way round.
- `casaos-uninstall` removes the installed modules first and says what stays (the packages they needed and their data).

## [0.5.30] - 2026-10-18

Components: CasaOS-UI `v0.4.89`. Unchanged from v0.5.29: CasaOS `v0.4.74`, CasaOS-AppManagement `v0.4.69`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Added

- **The page of the upgrade of the operating system**, in the *Operating system* window, for the beta that v0.5.29 brought (it is still off by default; the page shows its switch). It follows the state of the upgrade and offers exactly the buttons the core says are valid: the refresh of Debian 11, the rehearsal and the hop (a window with the safety net, the name of the machine typed again, the acknowledgements, and what the plan removes and puts aside), the restart, *go on*, call off, close, take over by hand, and the word that closes a machine that is half upgraded. It says in plain words where the upgrade stands, with its block and progress, whether the point of no return is behind, and what stands in the way of the restart. While the machine restarts it says so, and after fifteen minutes it sends you to the machine's screen with the backup folder, the log and the commands you will need. English and French. **Take a snapshot first: there is no way back from the point of no return except that snapshot.**

### Changed

- The restart and shutdown buttons of the top bar now say why they are refused while an upgrade of the operating system works on the machine, or while something that stands before its restart is not well.
- The window no longer says that ReCasaOS cannot upgrade the operating system for you yet, where the upgrade can be run.

## [0.5.29] - 2026-10-17

Components: CasaOS `v0.4.74`, CasaOS-AppManagement `v0.4.69`. Unchanged from v0.5.28: CasaOS-UI `v0.4.88`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Added

- **An upgrade of the operating system from Debian 11 to Debian 12, as a beta that is off by default and has no page yet: it is driven over the API.** It is switched on by a file, `/etc/casaos/os-upgrade.beta`, or by `POST /v1/sys/os/upgrade/beta`; a machine that never switches it on is unchanged. It follows the procedure that Debian documents, in a transient systemd unit that the core starts: first a refresh of Debian 11 to its last state, then a rehearsal that stops short of the point of no return and puts the machine back, then the hop. Before the point of no return, whatever stops is undone: the sources and the timers of apt are put back. After it nothing is undone and the repair is a click of yours (*go on*), or the run's own text to follow by hand. The restart is always your click, and is refused while something that stands before it is not well (an `/etc/fstab` mount whose disk is not there). After the restart the core checks the machine and judges it against the notes it took before. **Take a snapshot first, and be at the console when it restarts: there is no way back from the point of no return except that snapshot.** The guide is `docs/os-upgrade-beta.md` in the CasaOS repository; it says what is proven (the commands were measured on a guest that booted, the machinery around them was not) and what each state means.
- **The core reads the manifest of a module** (`/etc/casaos/modules/<name>.json`), and the readiness report of the upgrade refuses a machine that has a module installed, naming it. Nothing installs a module yet.

### Changed

- While an upgrade of the operating system works on the machine, the restart and the shutdown of the dashboard are refused (`os_upgrade_open`), the alerts about the apps' containers are kept quiet, and the automatic updates, the update button and the update of Docker say that the machine is busy. Backups and the automatic work of git apps are held the same way: CasaOS-AppManagement `v0.4.69` looks at the flag file `/var/lib/casaos/os-upgrade/busy`, and while it is there the scheduled backups and the five-minute check of git apps wait, and a push from a forge is answered `202` held; what you click yourself (a backup, a restore, a deployment) is not held. A folder it cannot read counts as an upgrade that is open.
- The `systemd-run` of the package and Docker updates now has a limit of 30 seconds.

## [0.5.28] - 2026-10-16

Components: CasaOS `v0.4.73` (unchanged), CasaOS-UI `v0.4.88`. Unchanged from v0.5.27: CasaOS-AppManagement `v0.4.68`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Added

- **The virtual machine page**, behind the *Virtual Machines* card that appears when the opt-in virtualization module is installed ([CasaOS-VirtManagement](https://github.com/Vinz2168/CasaOS-VirtManagement), contributed by Vinz2168): the list of machines (drag to reorder, state, IP with a copy button), and for the one selected its actions, a console (noVNC, loaded only when a console is opened), CPU and memory, disks, CD-ROM, network and USB devices; creating a machine from an ISO or a disk image, deleting it, and the default storage folder. A box without the module never downloads the page. In English, Italian and French. Force off and Force reset ask for a confirmation, and Escape closes only the dialog on top.

### Fixed

- **An app whose icon address does not load no longer shows a broken image in the *App updates* list**: it gets the same default icon as the app grid.
- **The titles of the blocks of the upgrade runbook are said in French** in a French window (the plan section of the *Operating system* window).

### Documentation

- The CasaOS-UI README said the dashboard is a Vue 2.7 application; it is Vue 3.

## [0.5.27] - 2026-10-13

Components: CasaOS `v0.4.73`, CasaOS-UI `v0.4.87`. Unchanged from v0.5.26: CasaOS-AppManagement `v0.4.68`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Added

- **The dashboard can show what an upgrade to the next Debian release would do on your machine, before anything is touched.** In the *Operating system* window, a new *Plan* section (Debian 11 to 12 for now) asks apt to plan the upgrade in a private sandbox against the real mirrors: the sources it would write (the suites moved, the backports lines dropped, third-party sources such as Docker's put aside), the packages upgraded, added, removed and kept back, the disk room it needs and the download, and the packages the upgrade must never remove. The machine is not changed: the only thing written is the sandbox folder, removed afterwards. When the plan is not blocked it also writes, for the owner who wants to do the upgrade by hand with a snapshot and a console, a step-by-step runbook for exactly this machine, with stop lines, a point of no return and a way back before it. ReCasaOS still does not upgrade the system for you.
- **A new proof, `os-plan-proof`**, boots a Debian 11 guest, makes the plan, and checks that the machine did not change, that the plan matches the guest's own sources and that the runbook is sound, with a matrix of things made wrong on purpose (an unreadable source, a dead mirror, no room, a held lock, apt configuration that tries to run hooks).

### Fixed

- **The *System packages* window no longer hides its update button behind an older successful run.** After an update had succeeded once, reopening the window showed that old result and no button until the check was run again.

### Documentation

- CasaOS-UI now carries the Apache-2.0 `LICENSE` that IceWhale added upstream, with a NOTICE that says whose code is whose.

## [0.5.26] - 2026-10-12

Components: CasaOS `v0.4.72`, CasaOS-UI `v0.4.86`. Unchanged from v0.5.25: CasaOS-AppManagement `v0.4.68`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Fixed

- **The readiness report no longer says "ready, with things to look at" on every machine because of Docker's own package source.** Docker's source is on every ReCasaOS machine and the upgrade puts it aside and rewrites it for the new release, so there is nothing for the owner to do: when it is the only source that is neither Debian's nor Ubuntu's, the report says so as a note, and the machine is plain "ready". The warning stays for any other third-party source, and now names only those; its text no longer mixes three cases in one paragraph, no longer lists the same file twice, and mentions mirrors of Debian or Ubuntu without a Release file only where it can apply.

## [0.5.25] - 2026-10-12

Components: CasaOS `v0.4.71`, CasaOS-UI `v0.4.85`. Unchanged from v0.5.24: CasaOS-AppManagement `v0.4.68`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Added

- **The dashboard can tell whether your machine could be upgraded to the next release of its operating system, and why not.** In the *Operating system* window, a new *Readiness* section runs a check of about 55 points on Debian 11 and 12 and Ubuntu 22.04 and 24.04 (amd64): the identity of the system and whether it is a variant ReCasaOS does not cover (Raspberry Pi OS, Armbian, DietPi, Proxmox, OpenMediaVault, TrueNAS), whether a package operation or an app operation is running, an unfinished dpkg state, held packages, the apt sources (cdrom, release nicknames such as `stable`, proposed and backports suites, third-party sources, the format), DKMS drivers and Secure Boot, the boot loader, the disks, the free space, the memory, the network, Docker (its origin, a swarm, a daemon that is down, a newer version on offer, containers that would not come back, published ports) and the date of the last backup. It reads the machine and **changes nothing on it**: no cache is refreshed, no lock is taken, no service is started, and a point it cannot tell is shown as "could not check", never as fine. Each finding says what it found, what to do, and which are only warnings. The report can be copied as text. ReCasaOS does not upgrade the operating system yet: this is the first step, and a refusal here is what the upgrade itself will later refuse on.

### Fixed

- **The address shown at the end of an install is right again** (ReCasaOS/CasaOS#21): on a box whose `gateway.ini` lists `httpsport=` before `port=80`, the installer read both lines as the port and printed `http://192.168.1.15:https 80` with a bash syntax error. It reads the key `port` alone now, and the release workflow checks that on every release.

### Changed

- **A new proof, `os-readiness-proof`**, boots a Debian 11 and an Ubuntu 22.04 guest, makes the machine dirty one way at a time (a held package, a release nickname in the sources, a stopped Docker, an unfinished dpkg journal, a full disk, and so on) and checks that the report names that cause alone, that it names nothing after the dirt is undone, and that the report changes nothing on the guest (the directories of dpkg, apt and ReCasaOS are hashed before and after).

## [0.5.24] - 2026-10-11

Components: CasaOS `v0.4.70`, CasaOS-UI `v0.4.84`. Unchanged from v0.5.23: CasaOS-AppManagement `v0.4.68`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Added

- **The dashboard updates Docker when its packages are on hold, if you tell it to.** Until now a hold on `docker-ce` (an owner's deliberate act) only showed the terminal command that goes round it. The window now says that Docker's packages are on hold and asks for a confirmation of its own, a box to tick ("I know the packages are on hold and I want to update anyway"), then runs what `apt-get install --only-upgrade --allow-change-held-packages` would run. That command drops the hold of the packages it updates (dpkg marks them "install" again); ReCasaOS puts the hold back on the same packages when the update has ended, and the result says whether it did. A hold on any other package that the update would have to change still refuses the update, and a hold set or lifted after you confirmed makes the check ask again.

### Changed

- **The proof of the Docker update puts Docker's packages on hold on its Debian 12 leg** (and docker-ce alone on every other leg, for the refusals): the check has to offer the update with the held packages named, a request that does not confirm the hold has to be refused, and after the update `apt-mark showhold`, the status and the log of the update have to agree that the hold is back.

## [0.5.23] - 2026-10-11

Components: CasaOS `v0.4.69`, CasaOS-UI `v0.4.83`. Unchanged from v0.5.22: CasaOS-AppManagement `v0.4.68`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Added

- **The dashboard says where your system stands in its security support.** A badge in the top bar appears when the free (Debian) or standard (Ubuntu) security updates of your operating system have ended, or end within 180 days; it opens a window with the date, the vendor's separate extended programme where there is one (Debian ELTS, Ubuntu Pro), the next release and the official upgrade documentation. Debian 11, which has had no free security updates since 31 August 2026, is the case that made it. It is read-only, it asks nobody anything, and it says plainly that ReCasaOS cannot upgrade the operating system for you yet: take a snapshot of the machine first, keep console access for when it does not start, and know that there is no automatic way back. Raspberry Pi OS, Armbian, DietPi, Proxmox, OpenMediaVault and every other derivative show nothing, because their support is not Debian's or Ubuntu's. One push message is sent per system, version and state (and only once a message really went out), when a channel is configured.

## [0.5.22] - 2026-10-10

Components: CasaOS `v0.4.68`, CasaOS-UI `v0.4.82`. Unchanged from v0.5.21: CasaOS-AppManagement `v0.4.68`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

v0.5.21 was published as a pre-release only, and never offered to a box: the first real run of its proof found the problem below. This release carries everything v0.5.21 did, below.

### Fixed

- **After an update of Docker that crossed a major version and failed, the dashboard no longer offers a way back.** The first real run of the Docker update proof, on a Debian 11 guest going from Docker 28.0.4 to 29.8.0 (the update itself worked, `nftables` brought in as a new package, Docker away for six seconds, every container back at once), also ran the command that v0.5.21 printed after a failed run to go back. It put Docker 28 and containerd 1.7 back, with the images, and Docker started, but no container started again afterwards, restart policy or not. The log of a run now records its plan, the status says `major_jump`, and the dashboard says that there is no way back that has been shown to work, in the place of the command; the confirmation of a major version says it too. A failed update inside the same major keeps its command.

### Changed

- **The proof of the Docker update records that rollback instead of judging it, and every leg now ends with a failed update**: on the Debian 11 leg a major jump whose Docker cannot start must end failed, say `major_jump`, and offer no command.

## [0.5.21] - 2026-10-10

Components: CasaOS `v0.4.67`, CasaOS-UI `v0.4.81`. Unchanged from v0.5.20: CasaOS-AppManagement `v0.4.68`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Added

- **System packages can update Docker.** Where the Docker line shows a newer Docker, an **Update Docker** button runs the update from the dashboard, without a terminal. It is for docker-ce from Docker's own repository, on Debian and Ubuntu, and it goes through a confirmation that lists what will be installed (the new version, a stronger warning for a major version such as 28 to 29, and the packages Docker 29 newly depends on, `nftables` among them), and which of your containers will not come back by themselves (the ones with no restart policy), and which publish port 53, 80 or 443 or use the host network or the Docker socket. It stops every container while Docker restarts, a few seconds on a quiet box. It downloads first while your apps run, installs only the confirmed list, waits for Docker, and tells you which containers did not return. It starts nothing and rolls nothing back by itself; after a failed run it shows the command that puts the previous versions back, and says that this has not been tested after a major version change.
- **When it refuses, it says why**: the Docker is not docker-ce from Docker's repository (Debian's `docker.io`, a snap), its package is on hold (a hold is your decision, it is not lifted for you), a package operation was left unfinished (`sudo dpkg --configure -a`), Docker does not answer or is a Swarm, the update would also upgrade or remove packages that are not Docker's, there is less than 1 GiB free, or the box is busy (another update, dpkg's lock, an app being installed or backed up, or AppManagement not answering).
- **A proof of that button on real machines** (workflow `docker-update-proof`, run by hand against a release before it is offered): a Debian 11 guest with Docker 28.0.4 updated to 29, and Ubuntu 24.04, Debian 12, Debian 13 and Ubuntu 26.04 guests updated from the previous patch of their Docker, each with containers of every restart policy and a database that acknowledges each write.
- **The installer release can be published as a pre-release** (a `release/PRERELEASE` file in the tagged commit): the in-app updater and the one-line install command read the latest release, which GitHub works out without pre-releases, so a release can be installed by its tag and proven before anybody is offered it.

### Fixed

- **The Docker line no longer says that no newer Docker is offered on a box that is not in English.** `apt-cache policy` prints its words in the box's language ("Installé :", "Candidat :"), and the check looked for the English ones, found nothing, and said there was nothing newer. The package tools now run with `LC_ALL=C`.

## [0.5.20] - 2026-10-09

Components: CasaOS `v0.4.66`, CasaOS-UI `v0.4.80`. Unchanged from v0.5.19: CasaOS-AppManagement `v0.4.68`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Fixed

- **The Docker line no longer says "up to date" of a Docker that is behind.** A `docker-ce` on hold (`apt-mark hold`), or kept back by apt, has no update listed, and v0.5.19 took that for "nothing to update" and said Docker was up to date though a newer version existed in its package sources. The check now reads the newest version apt knows of; when it is later than the installed one and no update is listed for it, the line says which version exists and whether the package is on hold, and the command to type carries `--allow-change-held-packages`, which apt needs to upgrade a held package. "Up to date" became "No newer Docker is offered by this machine's package sources", which is all apt can vouch for.

## [0.5.19] - 2026-10-08

Components: CasaOS `v0.4.65`, CasaOS-UI `v0.4.79`. Unchanged from v0.5.18: CasaOS-AppManagement `v0.4.68`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Changed

- **The System packages update leaves Docker alone, and shows it on a line of its own.** Updating docker-ce or containerd.io restarts the Docker daemon, and every container stops until it is back (measured on six machines: from under a second to a few seconds on a quiet box; apps with a restart policy start again by themselves, the others stay stopped, an app made from a compose file with no `restart:` key among them). The update used to run one `apt-get upgrade` of everything, Docker's packages included, without saying so. It now installs the list its check shows, minus Docker's, after a simulation of exactly that list has been found to change nothing of Docker's and to remove nothing, and the update's unit simulates it once more just before it installs and installs nothing if the answer changed. The check lists Docker apart: its version, where it came from (Docker's own repository, the distribution's `docker.io`, a snap), what is on offer, whether installing it restarts Docker, and the command to type to update it yourself, which names every package the line lists. A box with no Docker engine is not affected.
- **Nothing starts an update while another change is running.** A ReCasaOS update, a package update and a package manager holding dpkg's lock now hold each other off; the automatic updater waits for the box to be free instead of counting a failed attempt.

### Fixed

- **The ReCasaOS update dialog no longer spins for ever when the update is refused.** It gives its button back and says why.
- **The Docker line does not say "up to date" of what apt cannot see**: a snap, or a Docker whose source is not known. It says so, and gives the snap's command.

### Added

- **Every release's install check asks System packages for its list** and requires that Docker has its line and that none of its packages is in the list the update installs, on every system it installs on.
- **A measurement of what a Docker upgrade does to a running box** can be run by hand against the latest release (workflow `docker-upgrade-measure`): how long the daemon is away, which containers come back, whether a database that acknowledges each write loses one, whether AppManagement keeps answering, and, for this release's update, that Docker comes out of it untouched, not restarted, with every container running throughout.

## [0.5.18] - 2026-10-08

Components: all unchanged from v0.5.17. Only the installer changes.

### Fixed

- **Refreshing apt's package lists can no longer hold the install for ever.** A mirror that accepts the connection and then says nothing stopped `apt-get update` for as long as anyone waited: the install check's jobs sat on it for forty minutes, twice. The refresh is now given five minutes (`timeout`, where the system has it); past that the installer says apt did not answer and goes on with the lists the host already has, exactly as it does for any refresh that fails. Nothing else about the install changes.

## [0.5.17] - 2026-10-08

Components: all unchanged from v0.5.16. Only the installer and its documentation change.

### Fixed

- **A Docker that does not answer is said, not met with silence.** The installer asked Docker for its version in a way `set -e` turned into a silent exit: with the `docker` command present and its daemon stopped, the install simply ended. It now says that Docker is installed but does not answer, and how to start it, and does not reinstall Docker over it. The same check after Docker was installed no longer starts the installation again if the daemon does not answer. The two checks also compare the Docker major version as a number (a one-digit major broke the comparison), and the message about the minimum version had lost a line break (`\Current`).

### Added

- **The install check runs on Docker 28 and on the current Docker, on both architectures.** Until now the Raspberry Pi leg (arm64) only ever ran the Docker 28 the runner image comes with. It now also installs the current Docker the way a new machine does, and runs the steps that touch the engine: a compose app, a stack built from a Dockerfile, an app deployed from git. Every leg that starts with a Docker also checks that the installer left its version as it was.
- **The install check can run on any one Docker engine** (`docker_version`, with `engine_arch`, when dispatching it by hand). Docker 24.0.5, the oldest engine in the statistics, and 20.10.24, the oldest the installer accepts, were each installed this way on v0.5.16 and passed the engine steps (compose app, stack built from a Dockerfile, app deployed from git). Those are one-off runs, not part of every release.

### Documentation

- The README says which Docker engines every release is tested on, that the SHA-256 digests do not cover Docker (it is installed with get.docker.com, and apt verifies its packages against Docker's key), and how to update Docker yourself. It also says what the dashboard's *System packages* update does today with Docker: it runs a plain `apt-get upgrade`, which includes Docker's packages when Docker's repository is configured, and that restarts the Docker daemon and stops every container until it is back.

## [0.5.16] - 2026-10-08

Components: all unchanged from v0.5.15 (CasaOS `v0.4.64`, CasaOS-UI `v0.4.78`, CasaOS-AppManagement `v0.4.68`, CasaOS-UserService `v0.4.31`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`). Only the installer changes.

### Fixed

- **A fresh install on Debian 11 says what is wrong, and offers to mend it.** Debian 11 is out of support, and its security repository still lists packages it has deleted: apt refreshed its lists without a complaint, then could not download `ntfs-3g`, and the install ended on apt's raw `404 Not Found`. When apt answers 404 for a package on Debian 11, the installer now names the package and the cause, and asks, when it has a terminal, whether to take that repository from `archive.debian.org`: it keeps the first copy of `/etc/apt/sources.list` as `sources.list.recasaos.bak`, refreshes apt, tries the package again and goes on. `--use-debian-archive`, or `RECASAOS_DEBIAN_ARCHIVE=1` on the install line (`curl ... | sudo bash -s -- --use-debian-archive`), says yes in advance. With neither, and without a terminal, as in the in-app update, it changes nothing and prints the commands to run. A failure that is not a 404 (a lock, a full disk, no network) never touches the sources, and any other system gets the explanation and no change. An upgrade of a box that already has what the installer needs is not affected.

### Added

- **The install check runs on more systems.** Every release is now installed from scratch on Debian 11 (with `--use-debian-archive`), Debian 12, Debian 13, Ubuntu 24.04 and Ubuntu 26.04, as QEMU machines started from each distribution's own cloud image, beside the Ubuntu 22.04 runners on amd64 and arm64. Those are the systems the anonymous statistics show boxes running.

## [0.5.15] - 2026-10-07

Components: CasaOS-UserService `v0.4.31`. Unchanged from v0.5.14: CasaOS `v0.4.64`, CasaOS-UI `v0.4.78`, CasaOS-AppManagement `v0.4.68`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Security

- **Passwords are stored with argon2id instead of an unsalted MD5.** A stolen `user.db` used to give the passwords back to a wordlist in minutes. New accounts, password changes and `casaos-user-service -ru` now store an argon2id hash. An existing account keeps signing in with its password, and its first sign-in after the update replaces the old hash; nothing is asked of you.

### Before you roll back

Once an account has signed in on this release, `user.db` holds an argon2id hash that older releases, and IceWhale's CasaOS, cannot read. If you go back to one, set a new password with the old binary first: `casaos-user-service -ru -user <name>` (it also turns two-factor sign-in off for that account).

## [0.5.14] - 2026-09-28

Components: CasaOS `v0.4.64`, CasaOS-UI `v0.4.78`. Unchanged from v0.5.13: CasaOS-AppManagement `v0.4.68`, CasaOS-UserService `v0.4.30`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

Thanks to [@Vinz2168](https://github.com/Vinz2168) for the Files, App Store and Syncthing changes below.

### Changed

- **The anonymous statistics' heartbeat goes out every three hours** instead of once a day, so the count of running boxes follows the day. Nothing else in what is sent changes, and the dashboard's preview of what is sent says so.

### Added

- **Files and the App Store can open in a tab of their own.** They now follow Settings › App launching like the other apps: with apps set to open in a new tab, or with Files or App Store ticked among the exceptions, they open in their own browser tab. Closing a Files tab while an upload runs asks first. With the setting as it is by default, both keep opening in their windows.

### Fixed

- **The "Sync your data" widget finds Syncthing again.** It asked routes the current app management no longer serves, so it always offered to install Syncthing. It now finds an installed Syncthing, starts a stopped one, opens its web interface the way the app card does, and opens the App Store on Syncthing's page.

## [0.5.13] - 2026-09-27

Components: CasaOS-AppManagement `v0.4.68`. Unchanged from v0.5.12: CasaOS `v0.4.63`, CasaOS-UI `v0.4.77`, CasaOS-UserService `v0.4.30`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Fixed

- **No more "Could not check" for an app built on the box.** An app whose services are all built on the box, like an app deployed from git, runs nothing a registry publishes. The app update check listed it as an app it could not check after every run; it now leaves it out.
- **An app written by hand shows its image.** A compose file without `x-casaos` reached the dashboard without its image, so the dashboard could not recognise what it runs.

## [0.5.12] - 2026-09-25

Components: CasaOS-UI `v0.4.77`. Unchanged from v0.5.11: CasaOS `v0.4.63`, CasaOS-AppManagement `v0.4.67`, CasaOS-UserService `v0.4.30`, CasaOS-MessageBus `v0.4.29`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Changed

- **A tidier settings panel.** The settings are grouped under Display, System and Updates, every row lines up, and the panel is as wide as it needs to be instead of most of the screen. It scrolls when the window is short, and fits a phone.
- **Dialogs that look and behave alike.** Backups, alerts, updates, system packages, apps from git, the Web UI port, app launching and the wallpaper now share one layout: buttons that no longer touch each other, the main action last, errors as short messages, a loading indicator that shows, and tabs that read clearly in the dark theme. Every text passes the contrast AA level in both themes.

### Fixed

- An error no longer shows the "nothing here" message at the same time (system packages, backups, app updates).
- The dialog after an update can be closed with the keyboard.
- The browser no longer fills the dashboard password into a backup's encryption password.
- The port range message is translated.

## [0.5.11] - 2026-09-25

Components: CasaOS-MessageBus `v0.4.29`. Unchanged from v0.5.10: CasaOS `v0.4.63`, CasaOS-AppManagement `v0.4.67`, CasaOS-UI `v0.4.76`, CasaOS-UserService `v0.4.30`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Fixed

- **Push alerts stayed silent after the core restarted.** When several listeners left the message bus at once, the bus could lock itself up: every listener that came after it was connected but never received anything. The alerts of v0.5.10 were the first to notice, as the core listens again each time it restarts. The bus also no longer drops an event that arrives while it is busy with another.

## [0.5.10] - 2026-09-25

Components: CasaOS `v0.4.63`, CasaOS-AppManagement `v0.4.67`, CasaOS-UI `v0.4.76`. Unchanged from v0.5.9: CasaOS-UserService `v0.4.30`, CasaOS-MessageBus `v0.4.28`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Added

- **Push alerts.** Add a channel under *Alerts* in the dashboard's settings (ntfy, Telegram and e-mail have guided forms; Discord, Gotify, Pushover, Matrix and the other Shoutrrr services take a URL) and the box tells you when something needs you: a backup or a restore that failed; a disk whose SMART check fails, a storage above a threshold (90 % by default), a disk that disappeared; an automatic update that succeeded, failed or paused, or a new release when automatic updates are off; an app whose install, update, start or git deployment failed, a container that crashed, went unhealthy or keeps restarting. The same alert is not repeated for six hours, and a message says when a problem is resolved. A channel's address and its tokens stay on the box: the dashboard never shows them back. Nothing is sent until you add a channel.

## [0.5.9] - 2026-09-25

Components: CasaOS-AppManagement `v0.4.66`. Unchanged from v0.5.8: CasaOS `v0.4.62`, CasaOS-UI `v0.4.75`, CasaOS-UserService `v0.4.30`, CasaOS-MessageBus `v0.4.28`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Fixed

- **Backup schedules save again.** Once a schedule had run, saving the list failed with `readOnly property "last_run" in request`: the dashboard sends the schedules back as it read them, and the request validator of the newer OpenAPI library this release line moved to refuses such fields. The server ignores them anyway and keeps its own, so the validator now lets them through (ReCasaOS/CasaOS#7).

## [0.5.8] - 2026-09-24

Components: CasaOS `v0.4.62`, CasaOS-AppManagement `v0.4.65`, CasaOS-UI `v0.4.75`. Unchanged from v0.5.7: CasaOS-UserService `v0.4.30`, CasaOS-MessageBus `v0.4.28`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Added

- **Automatic updates, if you want them.** Turn on *Update automatically* in the dashboard's settings and the box installs new ReCasaOS releases by itself: at night, inside a window you choose (03:00 to 05:00 by default, the box's time), once a release is two days old, and never while a backup, a restore or another app operation runs. It is the same update the button starts. A failed update is tried once more the next night; after a second failure the box waits for you (*Try again*) or for a newer release. The dashboard says what it is waiting for, and tells you once when it has updated itself. Off by default. Releases carry their publication date from this one on, so the first automatic update will be to the release after v0.5.8.

### Fixed

- **An update that fails after copying its files no longer claims the new version.** The installer puts the previous release name back, so the dashboard and the automatic updates see the release the box really runs.

## [0.5.7] - 2026-09-24

Components: CasaOS-AppManagement `v0.4.64`. Unchanged from v0.5.6: CasaOS `v0.4.61`, CasaOS-UI `v0.4.74`, CasaOS-UserService `v0.4.30`, CasaOS-MessageBus `v0.4.28`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Fixed

- **AdGuard Home and Pi-hole are no longer stopped for their own backup.** A backup that holds its app still stopped the DNS server for the length of the copy: the whole network lost its names meanwhile, and so did the box when it used that server, so a copy to a cloud destination failed at its first lookup (ReCasaOS/CasaOS#7). An app that publishes port 53, or AdGuard Home or Pi-hole on the host's network, is now copied running, and the History says it was not stopped.

## [0.5.6] - 2026-09-24

Components: CasaOS-AppManagement `v0.4.63`. Unchanged from v0.5.5: CasaOS `v0.4.61`, CasaOS-UI `v0.4.74`, CasaOS-UserService `v0.4.30`, CasaOS-MessageBus `v0.4.28`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Fixed

- **A OneDrive, Google Drive or Dropbox destination can be saved from the dashboard.** Given the token `rclone authorize` printed on another computer, rclone's default was to refresh it, which starts its own sign-in and waits for a browser the box does not have: saving the destination timed out. The token is now kept as it is given (ReCasaOS/CasaOS#7).

## [0.5.5] - 2026-09-24

Components: CasaOS-UI `v0.4.74`. Unchanged from v0.5.4: CasaOS `v0.4.61`, CasaOS-AppManagement `v0.4.62`, CasaOS-UserService `v0.4.30`, CasaOS-MessageBus `v0.4.28`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Added

- **OneDrive, Google Drive and Dropbox as backup destinations.** The backend picker of a backup destination offers them, each with the fields rclone needs and a line saying how to get the token: a box has no browser to sign in with, so rclone signs in on a computer that has one (`rclone authorize`, or `rclone config` then `rclone config show` for OneDrive) and the token is pasted into the destination. The *Connect OneDrive* of the Files app still does not work: it needs an app registration the official builds carried and ours do not (ReCasaOS/CasaOS#7).

## [0.5.4] - 2026-09-23

Components: CasaOS `v0.4.61`, CasaOS-AppManagement `v0.4.62`, CasaOS-UI `v0.4.73`. Unchanged from v0.5.3: CasaOS-UserService `v0.4.30`, CasaOS-MessageBus `v0.4.28`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Added

- **An app deployed from git can follow tags instead of a branch.** Choose *Follow tags* when registering the app, or later in its Repository tab. The app then runs the highest semver tag of its repository (`v1.4.2`, `1.4.2`), pre-releases (`-rc`, `-beta`) excluded unless you include them, optionally within a pattern such as `v2.*`. Automatic deployment only ever goes up: a deleted tag, a narrowed pattern or a tag moved to another commit never makes the app go back or rebuild by itself (a moved tag is reported). By hand, *Deploy a tag…* lists the eligible tags and deploys any of them, an older one after a confirmation, which pauses automatic deployment. Webhooks work as they are: a tag push starts a check (on GitLab, tick *Tag push events*). Backups record the mode and the tag, and a restore comes back at that tag.
- **Each anonymous-statistics event that leaves the box is logged**: `journalctl -u casaos | grep 'telemetry: sent'` shows them.

## [0.5.3] - 2026-09-23

Components: CasaOS-UI `v0.4.72`. Unchanged from v0.5.2: CasaOS `v0.4.60`, CasaOS-AppManagement `v0.4.61`, CasaOS-UserService `v0.4.30`, CasaOS-MessageBus `v0.4.28`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Fixed

- **In the dark theme, a switch that is on is the bright one.** Every settings switch read the other way round there: on drew a track barely lighter than the panel, while off stood out in mid-grey. Off is now a dim track under a light knob, and on a light track under a dark knob. The light theme is unchanged.

## [0.5.2] - 2026-09-23

Components: CasaOS-AppManagement `v0.4.61`, CasaOS-UI `v0.4.71`. Unchanged from v0.5.1: CasaOS `v0.4.60`, CasaOS-UserService `v0.4.30`, CasaOS-MessageBus `v0.4.28`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Added

- **Webhooks for apps deployed from git.** A push to the app's repository makes the box check it at once instead of at the next five-minute poll. Turn on *Check on every push* in the app's Repository tab, then give the forge the URL and the secret shown there; the tab has short setup guides for GitHub, Gitea/Forgejo and GitLab, and shows the last delivery. A webhook only checks: it deploys only when the app's automatic rebuild would. Deliveries are signed with the app's own secret (`X-Hub-Signature-256`, `X-Gitea-Signature`, `X-Forgejo-Signature`, `X-Gogs-Signature` or `X-Gitlab-Token`); anything else is refused, an unknown app and a webhook turned off get the same answer, and nothing in the body is trusted. Pushes close together share one check, plus one when ten seconds have passed so that the last push is never left to the poll; an app busy with a build gets one check queued for when it is free. The forge must be able to reach the box (a public address, a tunnel, or a forge on the same network). A backup does not carry the secret: a restored app comes back with its webhook off.

## [0.5.1] - 2026-09-23

Components: CasaOS `v0.4.60`, CasaOS-UI `v0.4.70`. Unchanged from v0.5.0: CasaOS-AppManagement `v0.4.60`, CasaOS-UserService `v0.4.30`, CasaOS-MessageBus `v0.4.28`, CasaOS-LocalStorage `v0.4.44`, CasaOS-Gateway `v0.4.30`, Common `v0.4.27`, rclone `v1.75.1`.

### Added

- **Anonymous usage statistics, on by default, and said so.** A box now tells the maintainers that it runs, which release it runs, how fast it updated, and on what kind of hardware: a `heartbeat` at most once a day and a `version_changed` after an install or an upgrade, sent by the core to PostHog Cloud in its EU region. The box is a random id made on first use; no IP address is kept, no name, no file, no app, no network detail. Every install and upgrade ends on a line saying whether statistics are on, the dashboard says it once after login, and its settings show the exact values this box would send. Three ways to turn them off: `--no-telemetry` (or `RECASAOS_TELEMETRY=0`) on the install command, the *Anonymous usage statistics* switch in the dashboard's settings, or `"enabled": false` in `/var/lib/casaos/telemetry.json`. Everything is listed in the README, under [Anonymous statistics](https://github.com/ReCasaOS/CasaOS-Install#anonymous-statistics).
- **The installer logs the release it replaces** (`Previous release: v0.5.0`, `upstream` or `new`).

## [0.5.0] - 2026-09-22

Components: CasaOS-LocalStorage `v0.4.44`. Unchanged from v0.4.99: CasaOS `v0.4.59`, CasaOS-AppManagement `v0.4.60`, CasaOS-UserService `v0.4.30`, CasaOS-MessageBus `v0.4.28`, CasaOS-Gateway `v0.4.30`, CasaOS-UI `v0.4.69`, Common `v0.4.27`, rclone `v1.75.1`.

The distribution moves to 0.5 after the security work of 0.4.97 to 0.4.99; nothing in how it installs or upgrades changes.

### Fixed

- **An encrypted disk is no longer offered for formatting.** A locked LUKS container, or a BitLocker volume on a box that also boots Windows, mounts nothing and holds a format CasaOS cannot read, so its disk was listed as available storage with formatting as the only thing to do with it. Both now count as in use, like RAID, LVM and ZFS members. An opened LUKS stack (dm-crypt, LVM, then a filesystem mounted from fstab), reported upstream as IceWhaleTech/CasaOS-LocalStorage#73, was already kept out.

## [0.4.99] - 2026-09-22

Components: CasaOS `v0.4.59`, CasaOS-AppManagement `v0.4.60`, CasaOS-UserService `v0.4.30`, CasaOS-MessageBus `v0.4.28`, CasaOS-LocalStorage `v0.4.43`, CasaOS-UI `v0.4.69`, Common `v0.4.27`. Unchanged: CasaOS-Gateway `v0.4.30`, rclone `v1.75.1`.

### Security

- **Subscribing to the message bus needs a token.** Anyone who could reach the dashboard's port could subscribe to every event, app activity and dashboard settings included, without signing in. The subscriptions now want the user's token, which the dashboard sends as `?token=` since a browser cannot put a header on a websocket; no other route takes a token from the query. The services' own subscriber sends the boot's secret.
- **Tokens stay out of the logs.** The core, AppManagement, UserService, LocalStorage and the message bus wrote the request URI, query string included, to their access logs, and the terminal, file and event websockets carry the user's token there. They log the path now.
- **The message bus socket left /tmp**, where any local user could create the path first and keep the bus from listening. It is `/var/run/casaos/message-bus.sock`, readable by root only, in a directory only root can write; an upgrade removes the old one.

### Fixed

- **Start scripts run as written, leave a trace, and cannot hold up the start.** The core ran every script in `/etc/casaos/start.d` with `/bin/sh` whatever its first line said, threw away its output, stopped at the first failure and had no time limit, before telling systemd it was ready: a hung script got the core killed and restarted in a loop. Scripts now run after readiness, with their own interpreter, for at most 60 seconds each; each run is logged with its output, and a failure does not stop the others.

### Upgrade notes

- A dashboard left open in another tab during the update keeps its old code and loses its live updates until it is reloaded.
- IceWhale's `casaos-cli`, if it is still on the box, can no longer subscribe to the message bus: it has neither a token nor the boot's secret.

## [0.4.98] - 2026-09-22

Components: CasaOS `v0.4.58`. Unchanged from v0.4.97: CasaOS-AppManagement `v0.4.59`, CasaOS-LocalStorage `v0.4.42`, CasaOS-UserService `v0.4.29`, CasaOS-Gateway `v0.4.30`, CasaOS-MessageBus `v0.4.27`, CasaOS-UI `v0.4.68`, Common `v0.4.26`, rclone `v1.75.1`.

### Fixed

- **`casaos -v` reports the version the box runs, this time for real.** v0.4.95 put the version stamp in a GoReleaser file the release build does not use, so the number came from a default that happened to equal v0.4.56, and v0.4.97 installed a core that called itself 0.4.56. The stamp is now in the build that runs, a build without it says `0.0.0-dev`, and the install check compares `casaos -v` with the tag the distribution pins.

## [0.4.97] - 2026-09-22

Components: CasaOS `v0.4.57`, CasaOS-AppManagement `v0.4.59`, CasaOS-LocalStorage `v0.4.42`, CasaOS-UserService `v0.4.29`, CasaOS-Gateway `v0.4.30`, CasaOS-MessageBus `v0.4.27`, CasaOS-UI `v0.4.68`, Common `v0.4.26`. Unchanged: rclone `v1.75.1`.

### Security

- **The message bus no longer answers anyone who asks.** It let a request through without a token when its `Host` header said `unix`, a header any client sets and the gateway passes on: anyone who could reach the dashboard's port could read and publish every event. It also trusted any process on the box. Local services now need the boot's secret, as they already did everywhere else, and the socket it serves on is root-only. Only the event subscriptions stay open to whoever reaches the dashboard; they carry app activity and dashboard settings, no credential.
- **Every service is built with the current Go.** The release builds were pinned to Go 1.26.0 and missed two dozen fixes in Go's own libraries (HTTP/2, TLS, certificates, HTML templates). They use the latest 1.26 patch now, and the code requires 1.26.8.
- **Dependencies with known vulnerabilities are updated or gone**: the JWT library of every service (a crafted token could exhaust memory), go-getter behind the app store download (file reads outside the target, symlink attacks, command execution through git), the image decoders behind thumbnails, kin-openapi's request validation, containerd, and in the dashboard axios, DOMPurify, the socket.io parser and the markdown renderer. The unmaintained archive library behind folder downloads is replaced.
- **The app store download is locked down**: http(s) only, no symlinks, no header redirects, no `.netrc`, and a URL that downloads nothing is refused instead of replacing the catalogue with an empty one.

### Changed

- **Folder downloads stream** as the archive is written and stop when the browser does. Entries now sit under one top folder named after the folder downloaded, and a file that cannot be read aborts the download instead of being left out silently.
- **LocalStorage lost its unreachable rclone cloud-drive code** (the core serves cloud drives): the service is less than half its former size.
- **App descriptions and tips render without v-md-editor**, which is unmaintained: code blocks lose their colouring, the text follows the dark theme, and forms or styles inside a description are stripped. PDFs open with pdf.js `eval` turned off. The markdown editor no file could open is gone.

### Fixed

- A tip without a translation for the current language no longer breaks the tips window.
- A v2 API request without a `Content-Type` is validated like any other instead of making the core drop the connection.
- The dashboard's event registration at start authenticates, gives up after 30 seconds rather than hold up the start, and logs a failure to the journal.

## [0.4.96] - 2026-09-21

Components: CasaOS-LocalStorage `v0.4.41`. Unchanged from v0.4.95: CasaOS `v0.4.56`, CasaOS-AppManagement `v0.4.58`, CasaOS-UI `v0.4.66`, Gateway `v0.4.29`, UserService `v0.4.28`, MessageBus `v0.4.26`, Common `v0.4.25`, rclone `v1.75.1`.

### Fixed

- **A malformed request to add a storage is refused cleanly.** The call that adds a storage, and can format the disk under it, read its body with unchecked type assertions: a field of the wrong type, or a missing path, made the handler panic and answer 500. It answers 400 now, before any disk is touched.

## [0.4.95] - 2026-09-20

Components: CasaOS `v0.4.56`. Unchanged from v0.4.94: CasaOS-AppManagement `v0.4.58`, CasaOS-UI `v0.4.66`, Gateway `v0.4.29`, UserService `v0.4.28`, MessageBus `v0.4.26`, LocalStorage `v0.4.40`, Common `v0.4.25`, rclone `v1.75.1`.

### Fixed

- **The version a box reports is the version it runs.** `casaos -v`, the system information and the line at the end of an install all read a constant left at `0.4.15` -- the version this fork was taken from in 2022 -- so a box installed today announced itself as four years old. The release build stamps the real tag now, as it already did for the commit and the build date, and a test fails the build if any architecture is left unstamped. The distribution version shown beside it was always right; it comes from somewhere else.

## [0.4.94] - 2026-09-20

Components: CasaOS-AppManagement `v0.4.58`. Unchanged from v0.4.93: CasaOS `v0.4.55`, CasaOS-UI `v0.4.66`, Gateway `v0.4.29`, UserService `v0.4.28`, MessageBus `v0.4.26`, LocalStorage `v0.4.40`, Common `v0.4.25`, rclone `v1.75.1`.

### Fixed

- **A backup asked for while the app is busy waits its turn instead of failing.** One operation at a time per app refused a backup started during an install, an update or a deployment -- which is exactly when somebody clicks Backup, and what a scheduled backup runs into on a busy box. The refused run was written to the history with `is busy` and nothing was copied. A backup held still now waits for the hold to be let go, up to ten minutes, and only then gives up with the same message. Every other operation still refuses at once, because a refusal somebody can read beats a click that hangs.

### Changed

- The installer's banner spells ReCasaOS, and the line at the end of an install says ReCasaOS too. The credit to IceWhale stays under the art.

## [0.4.93] - 2026-09-20

Components: CasaOS `v0.4.55`. Unchanged from v0.4.92: CasaOS-AppManagement `v0.4.57`, CasaOS-UI `v0.4.66`, Gateway `v0.4.29`, UserService `v0.4.28`, MessageBus `v0.4.26`, LocalStorage `v0.4.40`, Common `v0.4.25`, rclone `v1.75.1`.

### Fixed

- **The main service no longer crashes at random.** The network counters behind the dashboard's hardware widget were reinterpreted from one struct into a longer one, which read 24 bytes past the end of the shorter one. Those bytes became a string's data pointer, and the garbage collector fell over it with `found bad pointer in Go heap` or `found pointer to free object`; the box then restarted `casaos.service` and carried on, with a different stack every time. It ran every 5 seconds on every box, and on two HTTP routes besides, so a box could crash several times a day. The counters are copied field by field now, and the three `unsafe` conversions are gone. The code has been there since at least v0.3.7 (2022); it is reported upstream as IceWhaleTech/CasaOS#2581.

## [0.4.92] - 2026-09-17

Components: CasaOS-AppManagement `v0.4.57`, CasaOS-UI `v0.4.66`. Unchanged from v0.4.91: CasaOS `v0.4.54`, Gateway `v0.4.29`, UserService `v0.4.28`, MessageBus `v0.4.26`, LocalStorage `v0.4.40`, Common `v0.4.25`, rclone `v1.75.1`.

### Added

- **An app deployed from its git repository.** "From a git repository…" in the apps menu clones a repository, shows what its compose file will run, lets the `.env` be filled in, then builds and starts it. A stack started by hand whose folder is a git repository can be adopted from its new Repository tab. CasaOS checks the branch every 5 minutes and shows new commits on the card; a switch per app rebuilds them automatically. The running version keeps serving while the new one builds, a failed build changes nothing, and a new version that does not start correctly is rolled back to the previous one. Private repositories are reached with a deploy key CasaOS generates, or with a token. The last three versions can be reverted to in one click.
- **A backup of such an app records where its code comes from.** A restore on a box that does not have the app clones it again at the backed-up commit and builds it; a private repository first asks for its access.

### Changed

- **`git` is installed with CasaOS.**
- **One operation at a time per app.** A build, an update, a settings or `.env` save, and a backup of the same app no longer overlap: the second one is refused and says which operation is running.
- **The install check deploys an app from a bare repository**, rebuilds it while polling its port, and rolls a broken commit back.

## [0.4.91] - 2026-09-15

Components: CasaOS-AppManagement `v0.4.56`. Unchanged from v0.4.90: CasaOS `v0.4.54`, CasaOS-UI `v0.4.65`, Gateway `v0.4.29`, UserService `v0.4.28`, MessageBus `v0.4.26`, LocalStorage `v0.4.40`, Common `v0.4.25`, rclone `v1.75.1`.

### Fixed

- **A container CasaOS creates runs its `post_start` and `pre_start` hooks.** v0.4.90 made these keys load, but AppManagement started what it had created without handing compose the project, and compose then rebuilds the project from the containers' labels, which carry no hook. The install check of v0.4.90 caught it and went red on all three legs at that one assertion: the stack started by hand was listed, its `.env` was read and saved, and the save recreated it with the new value and the override's label, but the hook had not run. The start after an install, a save, an update or a restore now gets the app's project. Starting a stopped app from the dashboard still does not run hooks.

### Changed

- **The install check's last two assertions on that stack say which one failed**: the override's label is printed, and a hook that did not run is named. v0.4.90's red run could not tell the two apart.

## [0.4.90] - 2026-09-15

Components: CasaOS-AppManagement `v0.4.55`, CasaOS-UI `v0.4.65`. Unchanged from v0.4.89: CasaOS `v0.4.54`, Gateway `v0.4.29`, UserService `v0.4.28`, MessageBus `v0.4.26`, LocalStorage `v0.4.40`, Common `v0.4.25`, rclone `v1.75.1`.

### Fixed

- **A stack started with `docker compose up` beside its Dockerfile is an app, and its settings and its `.env` can be saved.** An owner reported such a stack as not editable: its containers sat under Managed elsewhere, and neither its settings nor its `.env` could be saved. Six things stood in the way. AppManagement named no compose file when it loaded a stack and let compose look for a default name in the folder, so a stack started with `-f` and another file name, with an override file beside the main one, or with several `-f` was dropped from the app list with one line in a log. A save parsed the file in a temporary folder, where a relative `env_file` does not exist. The `.env` save refused a file that declares no `name:`, which a hand-written file rarely does. The settings form required an image for a service that is built rather than pulled. A pull fetched an image for every service, which for a built one fetches nothing or replaces the build with a registry image of the same name. And a save recreated the app from its first compose file only. A stack now loads from every file compose recorded for it, is parsed in its own folder, and keeps the image built on the box.
- **Compose files written for current Docker load.** AppManagement read compose files with compose-go v2.1.0, from 2024, which refuses keys that current Docker Compose accepts, such as `gpus`, `post_start`, `models` and `label_file`. It now uses Docker Compose v5.5.1.
- **A container whose stack CasaOS cannot read says why.** Its card under Managed elsewhere says that CasaOS cannot read its compose file, and its detail panel shows the loader's words, which name the file and the field: a Portainer or Dockge stack whose file lives inside that tool's container, a key this version does not know, a typo.

### Changed

- **A backup of a stack started from several compose files** still copies the first file only, and now lists the others as left out, with the reason.
- **The install check starts a stack by hand**: a service built from its Dockerfile, a relative `env_file`, an override file, a `post_start` hook and no `name:`. It checks that the app list claims it, that its `.env` reads and saves, that the save recreates it from both files with the image built on the box and runs the hook, and that a stack whose compose file the host cannot read carries the reason on the app grid.

## [0.4.89] - 2026-09-15

Components: CasaOS `v0.4.54`, CasaOS-AppManagement `v0.4.54`, Gateway `v0.4.29`, UserService `v0.4.28`, MessageBus `v0.4.26`, LocalStorage `v0.4.40`. Unchanged from v0.4.88: CasaOS-UI `v0.4.64`, Common `v0.4.25`, rclone `v1.75.1`.

### Fixed

- **The Go components are built without UPX, which v0.4.84 claimed and did not do.** The v0.4.84 notes said every Go component had been rebuilt without UPX. That was wrong: the change never reached the build configuration, and every amd64 and armv7 binary from v0.4.84 to v0.4.88 was still packed with UPX 3.96. The published app-management binary has no section headers, which is what a packed binary looks like. On the Docker-current leg of the v0.4.88 install check, app-management failed its first start with status 127 and nothing logged, the same failure as on v0.4.83; the installer's second try started it, so no installation was left broken, but the first-start step of the check went red. 127 is the status the UPX stub exits with when it cannot unpack itself, app-management is the largest binary, and its arm64 build, never packed, never failed. The binaries are no longer packed.

## [0.4.88] - 2026-09-15

Components: CasaOS-UI `v0.4.64`, LocalStorage `v0.4.39`. Unchanged from v0.4.87: CasaOS `v0.4.53`, CasaOS-AppManagement `v0.4.53`, Gateway `v0.4.28`, UserService `v0.4.27`, MessageBus `v0.4.25`, Common `v0.4.25`, rclone `v1.75.1`.

Three of the small pull requests that sat unreviewed on IceWhale's repositories, taken in and finished.

### Added

- **The widgets can be put in any order.** Each one in Widgets Settings has a handle: drag it, or focus it and use the arrow keys. The sidebar used to rebuild the saved list in the order the dashboard ships its widgets and write that back over it, so no order could have survived a reload; the saved order wins now, and a widget a newer version adds goes at the end. After IceWhaleTech/CasaOS-UI#270, which as submitted lost the order on the next load.

### Fixed

- **A RAID array is one storage.** lsblk lists an MD array again under every disk it is built on, and the storage list walked every disk: a RAID10 of four disks was four storages holding the same filesystem, in Storage Manager, in the file manager's sidebar and wherever a storage is picked. An array is now a storage of its own, named after its level or System when it holds /, and each mounted filesystem is listed once. After IceWhaleTech/CasaOS-LocalStorage#72, ported onto this distribution's storage accounting.
- **A disk is offered for formatting only when nothing on it is in use.** Only a disk's direct children were checked for a mount point, so a disk whose partitions were RAID members, or held a volume group with a mounted logical volume, was listed as available to format. A mount or swap anywhere below it, or a RAID, LVM or ZFS member anywhere in it, keeps it out of the list.
- **A `.env` file opens as shell in the file editor**, not as JavaScript. From IceWhaleTech/CasaOS-UI#269, whose other half, showing hidden files, was already here.

### Changed

- **The install check runs on the Docker a new machine gets.** The runners come with Docker 28, so the installer never had to install Docker on any leg, while a machine without Docker gets whatever get.docker.com serves that day: Docker 29, which answers no API older than 1.44 and uses the containerd image store on a new installation. A third leg removes the runner's Docker first, and the whole check runs on the one the installer puts there. Its first run, on v0.4.87, installed Docker 29.8.0 and passed every step.
- **The install check builds a RAID10 on four virtual disks** and checks that the storage list shows the array once.

## [0.4.87] - 2026-09-15

Components: CasaOS-AppManagement `v0.4.53`. Unchanged from v0.4.86: CasaOS `v0.4.53`, CasaOS-UI `v0.4.63`, Gateway `v0.4.28`, UserService `v0.4.27`, MessageBus `v0.4.25`, LocalStorage `v0.4.38`, Common `v0.4.25`, rclone `v1.75.1`.

### Fixed

- **The copy of the catalogue stands in for the URL boxes actually use.** v0.4.84 introduced a copy of the App Store catalogue to fall back on, and mapped it to `github.com/IceWhaleTech/_appstore`, a repository frozen since May that no configuration written since February 2025 names: the store every box fetches is the artifact `IceWhaleTech/CasaOS-AppStore` builds on its `gh-pages` branch, `store/main.zip`, through jsdelivr, 178 apps and alive. The copy (`github.com/ReCasaOS/_appstore`) now holds that artifact byte for byte, taken every night, and AppManagement falls back to it for both URLs, the current one and the one a box installed before 2025 and upgraded since may still carry. The install check fetches the copy and counts its apps.

## [0.4.86] - 2026-09-14

Components: CasaOS-AppManagement `v0.4.52`, CasaOS-UI `v0.4.63`. Unchanged from v0.4.85: CasaOS `v0.4.53`, Gateway `v0.4.28`, UserService `v0.4.27`, MessageBus `v0.4.25`, LocalStorage `v0.4.38`, Common `v0.4.25`, rclone `v1.75.1`.

### Added

- **Every app at once.** The grid updated one app at a time: a click, a card, a toast; a box with fifteen apps that all moved was fifteen clicks. `Update every app…` in the apps menu opens what an update would do, app by app and image by image (the catalogue's image where the catalogue moved one, a newer build of the same tag where the registry did), checked against the registries first; the apps to take are ticked and the button names their number. That list is the second confirmation. Once confirmed the box runs them one after another on its own (`POST /compose/updates`), so closing the page changes nothing, and the dialog shows what became of each: updated, already current with the reason, or failed with the error. One run at a time; reopened during a run, the dialog finds it where it is. The install check plans, refuses an empty list, runs the smoke app through it and finds it running after.

## [0.4.85] - 2026-09-13

Components: UserService `v0.4.27`. Unchanged from v0.4.84: CasaOS `v0.4.53`, CasaOS-AppManagement `v0.4.51`, CasaOS-Gateway `v0.4.28`, MessageBus `v0.4.25`, LocalStorage `v0.4.38`, Common `v0.4.25`, CasaOS-UI `v0.4.62`, rclone `v1.75.1`.

### Fixed

- **A session outlives a restart of user-service.** The key tokens are signed with was generated at every start and kept in memory only, so a reboot, an upgrade, or a backup of the box (which stops user-service for the copy) signed everybody out: both legs of the v0.4.84 install check found it, polling with a token issued before the box backup and refused after it, and a person would have been sent back to the login page by the very feature that promised the dashboard back in a few seconds. The key lives in `/var/lib/casaos/db/user-service.key` now, readable by root only, under the directory the box backup already carries, so a box put back from a backup keeps the sessions it had. The key for the window between a password and a second factor is still made at start.

## [0.4.84] - 2026-09-13

Components: CasaOS `v0.4.53`, CasaOS-AppManagement `v0.4.51`, CasaOS-Gateway `v0.4.28`, UserService `v0.4.26`, MessageBus `v0.4.25`, LocalStorage `v0.4.38`, Common `v0.4.25`, CasaOS-UI `v0.4.62`. Unchanged from v0.4.83: rclone `v1.75.1`.

### Added

- **HTTPS without configuring anything.** Most boxes have no certificate to supply — a LAN appliance has no public name to get one for — so the dashboard went over plain HTTP, readable on the wire, and the browser refused it the APIs that need a secure context, the clipboard first among them. When no certificate is configured, the gateway makes one for itself on first start (`/var/lib/casaos/tls`, ten years, this box's hostname and the loopback addresses) and serves the same routes over HTTPS on 443 beside the plain port. Self-signed, so the browser warns once; `httpsport=0` in `gateway.ini` turns it off, and a port somebody else holds is logged and skipped. The install check opens it, reads the certificate's name, and checks the key is root's alone.
- **A scheduled backup that failed is said once, where the dashboard opens.** It went into the run log and nowhere else: the dashboard was closed at three in the morning. A failure still standing (the latest backup of that app to that destination, scheduled, failed) is a red notification at the next open, once per failure.
- **Backups to keep, for the ones somebody asks for.** The manual backups piled up for ever, with only the scheduled ones under a retention. The backup dialog takes a number, `POST /compose/{id}/backup` takes `keep`: once the backup has landed, older ones of that app at that destination beyond it are deleted. Empty keeps everything, as before. The install check takes two with `keep: 1` and finds one on disk.
- **The catalogue from its copy when the original is gone.** The App Store's catalogue is a zip of `IceWhaleTech/_appstore`, which nobody maintains; the day it goes away, every box keeps the copy it has and never sees an update again. AppManagement now fetches this distribution's nightly copy of that repository (`ReCasaOS/_appstore`) when the original stops answering. The configured URL is not changed, and the original is tried first on every update.

### Fixed

- **A token stays valid while user-service restarts.** Every service asked user-service for its signing key every ten seconds and gave up when it did not answer, so the dashboard's token stopped validating the moment user-service was restarting or held still for a backup of the box: both legs of the v0.4.83 install check got a 401 in that window, and every earlier run had passed it by timing. The key does not change while user-service is down; the key last seen serves until it answers again (Common `v0.4.25`, in every Go component).
- **A first start that fails once does not fail the install.** On the amd64 leg of v0.4.83, app-management's `ExecStartPre` exited 127 with five services starting within a fifth of a second; the same bundle installed cleanly on the next run and the same binary ran by hand. 127 is what the UPX stub exits with when it cannot unpack itself, and nothing else on that path exits 127, so the Go components are built without UPX from now on (static and stripped already; gzip in the tarball does the rest), and the installer gives a service that failed its first start five seconds and one more try before calling the install failed. v0.4.83 is a pre-release, so `latest` went back to v0.4.82 until this one.
- **The card of an app with no title shows its name.** A compose file without `x-casaos` gave a nameless card. Found by the new test that takes such an app through the screens.

### Changed

- The class every dashboard modal is opened with is checked: a class passed is a class some stylesheet styles. `account-modal`, passed by two dialogs and styled nowhere, is gone.

## [0.4.83] - 2026-09-13

Components: CasaOS `v0.4.52`, CasaOS-AppManagement `v0.4.49`, Gateway `v0.4.26`, UserService `v0.4.25`, MessageBus `v0.4.24`, LocalStorage `v0.4.37`, Common `v0.4.24`. Unchanged from v0.4.82: CasaOS-UI `v0.4.61`, rclone `v1.75.1`.

### Fixed

- **Loopback is not an identity.** Every service skipped the token for any request from 127.0.0.1, and loopback is not this box's services alone: a container on the host network (Pi-hole, Plex, Home Assistant are commonly run that way), or any local account, reaches the same addresses — and could install a compose file that mounts the root filesystem, read any file as root through the file manager, change the administrator's password or switch two-factor authentication off, format a disk, or re-route the dashboard's API through the gateway's management port. The gateway now writes a random secret to `/var/run/casaos/internal.secret` at every start, readable by root only, and a request is one of ours when it comes from loopback with that secret in its Authorization header; the services send it on their own; anything else needs a person's token, from loopback like from the network. The install check proves it on both counts: the routes that used to be open answer 401 to a plain loopback request, a call with the secret goes through, a wrong secret is nobody. `casaos-cli` (not shipped here) relied on the exemption and needs a token now.
- **`/v1/sys/debug` is behind the token.** The bug-report template (OS, version, disks, the configuration) sat outside the core's protected group, readable by anyone on the network.

### Changed

- **Go 1.26 and current dependencies** in every Go component: echo 4.15 with echo-jwt, x/crypto 0.57, x/net 0.59. Go 1.21, which built every release until now, has been out of support since August 2024, and the binaries carried its standard library. Dependabot alerts are on for every repository of the distribution.
- **The install check runs on arm64 too.** The Raspberry Pi is the machine CasaOS is most often installed on; no release had been installed on one by anybody but users. Both legs are independent.

## [0.4.82] - 2026-09-13

Components: CasaOS-AppManagement `v0.4.48`. Unchanged from v0.4.81: CasaOS `v0.4.51`, CasaOS-UI `v0.4.61`, Gateway `v0.4.25`, UserService `v0.4.24`, LocalStorage `v0.4.35`, MessageBus `v0.4.23`, Common `v0.4.23`, rclone `v1.75.1`.

### Fixed

- **Two apps were missing from the store because they quote their numbers.** PsiTransfer writes `target: "3000"` and ayon `retries: "3"`; the compose specification types both as integers, compose-go's validation refused the files, and the apps were not in the store at all — the log said "contact the contributor" every ten minutes to nobody. A quoted number is a number to everyone but the schema, so where the specification wants an integer and the string is nothing but digits, it is one now. A range, or a string somebody meant as a string, is left as written; a file with nothing to coerce reaches the loader untouched. The install check now looks for both apps in the store.
- **The store stands on a third-party catalogue alone.** Upstream's grid goes blank when only a store on the v2 schema is registered ([IceWhaleTech/CasaOS#2537](https://github.com/IceWhaleTech/CasaOS/issues/2537)). This dashboard already showed an error rather than a blank grid when categories could not be loaded; the install check now switches the box to big-bear alone, restarts, and checks that categories and apps come back with every name filled in, so a regression on either side shows up on the next release rather than in an issue.

## [0.4.81] - 2026-09-13

Components: CasaOS-AppManagement `v0.4.46`. Unchanged from v0.4.80: CasaOS `v0.4.51`, CasaOS-UI `v0.4.61`, Gateway `v0.4.25`, UserService `v0.4.24`, LocalStorage `v0.4.35`, MessageBus `v0.4.23`, Common `v0.4.23`, rclone `v1.75.1`.

### Fixed

- **Do not restore a box from v0.4.80.** Its restore of the box paired the parts of a backup with this box's paths by their number, and a backup numbers its parts over those present when it was taken: on a box without a Samba config the database folder was part 2, and the restore put it where the Samba config goes and the next folder's contents over the database. Caught by the install check on the v0.4.80 tag itself, on a disposable machine. Each part goes back to its own path now, whatever number it landed under, and a test takes a backup with one part absent and restores it where every part exists. v0.4.80 was published for under an hour; if you took a backup of a box with it, the backup is fine — only the restore was wrong, and only when a part was absent when the backup was taken.

## [0.4.80] - 2026-09-13

Components: CasaOS-AppManagement `v0.4.45`, CasaOS-UI `v0.4.61`. Unchanged from v0.4.79: CasaOS `v0.4.51`, Gateway `v0.4.25`, UserService `v0.4.24`, LocalStorage `v0.4.35`, MessageBus `v0.4.23`, Common `v0.4.23`, rclone `v1.75.1`.

### Added

- **Back up the box itself.** Apps could be put back on a machine that has nothing; the machine's own state could not — its users, its shares and their accounts, its schedules, the destinations it sends backups to. A button on the Destinations tab copies `/etc/casaos`, `/etc/samba/smb.casa.conf`, `/var/lib/casaos/db`, `/var/lib/casaos/conf` and rclone's configuration to a destination under the name `casaos-system`, shown as "This box" in History and in the destination browser, and restored from there like an app. The services holding those files are stopped for the copy in both directions — sqlite files copied under a running writer are the same bad backup a database in a container would be — and started again after, whatever happened; rclone is restarted last, once nothing more goes through it, when its configuration came back. The confirmation says the dashboard goes away for a few seconds.
- **A rebuild names itself the way a recreate does** (CasaOS-UI v0.4.61): the rebuild of a v1 app passed an object where the generated client expects a boolean, the client happened to flatten it into a query parameter, and the card matched on the echo of that accident. It sends `rebuild:container:id` now, the mechanism a recreate already uses.
- **The install check does it too:** a marker in the box's state goes out with the backup, is deleted, and comes back with the restore, with every service active again and the login still working.

## [0.4.79] - 2026-09-13

Components: CasaOS-AppManagement `v0.4.44`, CasaOS-UI `v0.4.59`. Unchanged from v0.4.78: CasaOS `v0.4.51`, Gateway `v0.4.25`, UserService `v0.4.24`, LocalStorage `v0.4.35`, MessageBus `v0.4.23`, Common `v0.4.23`, rclone `v1.75.1`.

### Added

- **A card while a backup or a restore runs.** Four events on the message bus — `backup:begin`, `backup:progress`, `backup:end`, `backup:error` — carrying the app, the destination, the run and whether it is a backup or a restore, and the dashboard shows them on the card an install gets: how far along, and a toast at the end saying where it went or what went wrong. Progress is one event per folder rather than per byte: what a person watching wants to know is which folder it is on and how many are left. Until now an app of two hundred gigabytes copied for an hour with nothing on screen.
- **Encrypted destinations.** A checkbox on the destination form puts rclone's crypt backend on top of the one chosen, so names and contents are ciphertext before they leave this box and a bucket at a provider holds what it cannot read. Two remotes: the backend itself under a `-raw` suffix that is refused in a name, never listed and deleted together with the top one; everything else talks to the top one and never knows the difference. The password is obscured into rclone's config the way it keeps every password and cannot be read back — losing it loses every backup at that destination, which the form says before the box is ticked. The install check backs the app up through an encrypted destination, checks that nothing on disk is named `index.html` or `manifest.json`, and reads both back through the remote.
- **Delete one backup**, from the destination browser, with the same kind of confirmation a restore gets. The run log keeps its record: that a backup was taken and later deleted is history worth keeping. The install check deletes one and checks the destination stops listing it while the log still does.

## [0.4.78] - 2026-09-13

Components: CasaOS `v0.4.51`, Gateway `v0.4.25`, UserService `v0.4.24`, LocalStorage `v0.4.35`, MessageBus `v0.4.23`. Unchanged from v0.4.77: CasaOS-AppManagement `v0.4.43`, CasaOS-UI `v0.4.58`, Common `v0.4.23`, rclone `v1.75.1`.

### Fixed

- **Every fresh install failed the first start of two services.** `casaos-message-bus` created the folder of its runtime database and not the one of its persistent database, so its very first start could not open `/var/lib/casaos/db/message-bus.db` — sqlite reports a missing folder as `unable to open database file: out of memory (14)` — and systemd's restart a second later found the folder made by another service in the meantime. In that second, `casaos-local-storage` (and the user service and the core, on a slower box) reached a bus that was not there, and a retry loop that guarded its log line against a nil response dereferenced that response two lines later: a panic, restarted by systemd into a bus that was up by then. Both showed in every install log as `Job for … failed because the control process exited with error code`, and the install check now fails on those words rather than printing them.
- **`CURRENT_BIN_FILE_LEGACY_NOT_FOUND: command not found`, six times per install.** When no legacy binary exists the migration scripts held that sentinel in a variable and then ran the variable as a command. The legacy binary is asked for its version only when there is one to ask.
- **The version floor moves with the core.** A box without the `/var/lib/casaos/fork-release` marker fell back to a `FORK_RELEASE_VERSION` compiled three months ago; it is the release that ships this core now. The marker is the truth for every box that has it.

## [0.4.77] - 2026-09-13

Components: CasaOS-AppManagement `v0.4.43`, CasaOS-UI `v0.4.58`. Unchanged from v0.4.76: CasaOS `v0.4.50`, Gateway `v0.4.24`, UserService `v0.4.23`, LocalStorage `v0.4.34`, MessageBus `v0.4.22`, Common `v0.4.23`, rclone `v1.75.1`.

### Added

- **Restore to a box that has nothing.** The History tab lists what this box did, and a fresh install has done nothing; the backups it needs are on the destination. Every destination now has a Restore… button that lists what it holds (`GET /v2/app_management/backup/destinations/{name}/runs`): each app, whether this box runs it now, and its backups newest first. Restoring an app that is not installed here installs it from the compose file its backup kept and then puts its data back; the confirmation says which of the two is about to happen. The manifests are not read for the listing — a year of nightly runs would take a year of round trips to describe — and a destination that cannot be listed is an error rather than an empty list, because an empty list reads as nothing to restore.
- **The install check does it too.** After the ordinary restore it uninstalls the app with its data, asks the destination what it holds, checks the app shows as not installed, restores it, and checks the container is back with the original content and its compose file in place.

## [0.4.76] - 2026-09-13

Components: CasaOS-AppManagement `v0.4.42`. Unchanged from v0.4.75: CasaOS `v0.4.50`, CasaOS-UI `v0.4.57`, Gateway `v0.4.24`, UserService `v0.4.23`, LocalStorage `v0.4.34`, MessageBus `v0.4.22`, Common `v0.4.23`, rclone `v1.75.1`.

### Fixed

- **A restore shows as one.** The run log recorded restores as restores and the API dropped the flag on the way out: the handler that turns a record into the API's type is written field by field, and the new field was not added there. The dashboard could never have tagged a restore, and the v0.4.75 install check waited two minutes for a run it had already been handed — the restore itself had finished in three seconds. The mapping is one function now, with a test that encodes a record both ways and compares the two whole, so the next field added to the record cannot go missing from the API without that test saying so.

## [0.4.75] - 2026-09-13

Components: CasaOS-AppManagement `v0.4.41`, CasaOS-UI `v0.4.57`. Unchanged from v0.4.74: CasaOS `v0.4.50`, Gateway `v0.4.24`, UserService `v0.4.23`, LocalStorage `v0.4.34`, MessageBus `v0.4.22`, Common `v0.4.23`, rclone `v1.75.1`.

### Added

- **Restore.** Every finished backup in the History tab has a Restore button, and `POST /v2/app_management/backup/restore` behind it. The app is stopped for the copy and started again afterwards; its data folders and volumes are made to hold what the backup holds, and files added since the backup are removed, because a restore means "as it was". Where things go is worked out from the app as it is installed now and never from the paths in the backup's manifest, which is a file on a remote that anyone with the credentials can edit; what the backup holds and the app no longer declares is reported in the run, not written anywhere. An app that is not installed is installed first, from the compose file the backup holds. The confirmation says all of this before anything is touched.
- **The install check restores too.** After the backup it overwrites the file the backup holds, adds one, asks for the restore, and checks that the original content is back and the extra file is gone, with the app running again. From this release on, a release is not green until a backup has been taken and put back on a fresh machine.

## [0.4.74] - 2026-09-13

Components: CasaOS-AppManagement `v0.4.40`. Unchanged from v0.4.73: CasaOS `v0.4.50`, CasaOS-UI `v0.4.56`, Gateway `v0.4.24`, UserService `v0.4.23`, LocalStorage `v0.4.34`, MessageBus `v0.4.22`, Common `v0.4.23`, rclone `v1.75.1`.

### Fixed

- **An app with no `.env` backs up.** The backup plan listed the app's `.env` unconditionally, and most apps have none: rclone was sent after a file that was not there, answered `object not found`, and the whole backup failed on it — with the compose file already copied and the app's data never reached. Found by the install check on v0.4.73, which was the first backup ever run end to end: the daemon on its socket, the destination, a directory synced and a file copied through it, the app held still and started again all worked; this was the one thing left. The inventory looks before it lists.

## [0.4.73] - 2026-09-12

Components: CasaOS-AppManagement `v0.4.39`. Unchanged from v0.4.72: CasaOS `v0.4.50`, CasaOS-UI `v0.4.56`, Gateway `v0.4.24`, UserService `v0.4.23`, LocalStorage `v0.4.34`, MessageBus `v0.4.22`, Common `v0.4.23`, rclone `v1.75.1`.

### Fixed

- **A backup asked for with the button is written down.** The scheduler recorded its runs and the on-demand route did not, so the History tab only ever showed backups that went off by themselves. Found by the install check introduced in v0.4.72, on its first run: the backup ran, and the check waited two minutes for a record that was never going to exist. Both paths finish their record in the same place now, and a failure is written down with its reason before anything else happens with it.

### Changed

- **The install check is its own workflow.** It still runs after every publish, and it can now be run by hand against any release without publishing anything again. When a step fails it prints what the box has to say for itself — the service logs, rclone's job list over its socket, the containers, the run log — before the machine disappears. Its first run also read the gateway port with a pattern that matched nothing and reached port 80 by accident; it reads the file as written now.

## [0.4.72] - 2026-09-12

Components: CasaOS-UI `v0.4.56`, rclone `v1.75.1` (pinned for the first time). Unchanged from v0.4.71: CasaOS `v0.4.50`, AppManagement `v0.4.38`, Gateway `v0.4.24`, UserService `v0.4.23`, LocalStorage `v0.4.34`, MessageBus `v0.4.22`, Common `v0.4.23`.

### Changed

- **rclone is pinned, and verified like every other package.** The installer ran rclone.org's install script, which installs whatever is current that day, while comparing the installed version against a fixed `v1.61.1` that it never installed. So a fresh box got the current release, and every upgrade after that found a version other than the one it named, deleted `/usr/bin/rclone` out from under the running daemon, and downloaded the current one again, announcing a change to v1.61.1 that did not happen. `RCLONE_TAG` is now pinned in `components.env` like the six components; the archive comes from rclone's own release with the digest for each architecture written into `install.sh` at bundle time from the `SHA256SUMS` that release publishes, and is verified before it is unpacked. An upgrade that finds the pinned version installed leaves it alone. Pinned at v1.75.1, the current stable: the boxes out there are already on whatever was current when they last upgraded, so this is not a downgrade for any of them, and the backup feature that drives the daemon gets a known version to be written against.
- **Every release now installs itself on a fresh machine and uses it.** A second job runs after publish, on a clean Ubuntu 22.04 VM: it fetches `install.sh` from the release just made, checks it against its published digest, runs it as the README says, and then does what a person would do with the box — every service active, the fork-release marker and the rclone version equal to what the release pins, the dashboard answering, a first user registered and logged in, an rclone destination created and checked over the daemon's socket, an app installed from a compose file, a backup of it taken with the app held still, and the files found on disk with their manifest, the app back up afterwards. Until now no release had been installed from the published bundle by anyone on this side, and the backup transport had never met a running rclone daemon; both were said plainly in the v0.4.66 and v0.4.67 notes. From this release on, both are checked within the hour of every tag.

### Added

- **The panel shown after sharing a folder says who can open it** — the account chosen a moment earlier, or a warning that anyone on the network can read and write it (CasaOS-UI v0.4.56).

### Fixed

- **A failed uninstall resets its button.** The handler compared a property no event carries, so the spinner stayed until the page was reloaded. The dashboard now checks every property it reads off an event against the names the services actually publish; the message bus validates nothing, and a misspelt name was how the update handlers drew two cards for three years.

## [0.4.71] - 2026-09-12

Components: CasaOS-UI `v0.4.55`. Unchanged from v0.4.70: CasaOS `v0.4.50`, AppManagement `v0.4.38`, Gateway `v0.4.24`, UserService `v0.4.23`, LocalStorage `v0.4.34`, MessageBus `v0.4.22`, Common `v0.4.23`.

### Fixed

- **Updating an app drew two progress cards, and the real one never went away.** The two handlers for the update events read properties no event has ever carried. So an update opened a nameless card with an empty bar, under the key `undefined`, while the image pull filled the app's real card beside it; at the end, the nameless one was removed and the app's card stayed on screen at whatever percentage it had reached, until the page was reloaded. Every app event names its app in `app:name`, which is how the other seven handlers in that file already read it.
- **A failed update says why.** There was no handler for the error event at all, so an update that died left its card sitting at the percentage it stopped on, silent.
- **The New badge after an update means the app was replaced.** It was keyed on a newer image having been pulled, which is also true of a pull that then fails to start the app.
- **An app the catalogue knows nothing about gets a progress card at all.** The card's title was parsed from the app's store entry with no guard, and an app whose compose file has no `x-casaos` has no store entry, so the parse threw inside the event handler and no card was drawn. It falls back to the app's own name. Same family as the six defects closed in v0.4.65 and v0.4.66.
- **The progress line is translated.** "Installing 88%" was printed exactly as written, in English, under a title that had been translated.

## [0.4.70] - 2026-09-12

Components: CasaOS-UI `v0.4.54`. Unchanged from v0.4.69: CasaOS `v0.4.50`, AppManagement `v0.4.38`, Gateway `v0.4.24`, UserService `v0.4.23`, LocalStorage `v0.4.34`, MessageBus `v0.4.22`, Common `v0.4.23`.

### Added

- **Every shared folder says who can open it.** The list named an account only when a share had one, and glued it onto the folder's name; a share open to the whole network said nothing at all, which is exactly what somebody scanning for an unprotected share cannot see. Each row now carries its own tag: the account, or **Everyone** in warning colours.
- **Share accounts have an entrance.** Until now the only way to reach them was a link inside the dialog that assigns an account to a folder, which is no use to somebody who has not made one yet. The **Shared folders** page has a **Manage accounts** button.

Together with v0.4.69 this closes [ReCasaOS/CasaOS#1](https://github.com/ReCasaOS/CasaOS/issues/1), which was two complaints in one: shares could not be protected from the routes people use, and there was nowhere to find the accounts.

## [0.4.69] - 2026-09-12

Components: CasaOS-UI `v0.4.53`. Unchanged from v0.4.68: CasaOS `v0.4.50`, AppManagement `v0.4.38`, Gateway `v0.4.24`, UserService `v0.4.23`, LocalStorage `v0.4.34`, MessageBus `v0.4.22`, Common `v0.4.23`.

### Fixed

- **Sharing a folder could only ever make it public.** Right-click a folder, Share, and the dashboard created the share with guest access and opened no dialog at all: the folder went onto the network readable and writable by anyone, with no opportunity to say otherwise. Ticking **Shared** while creating a folder did the same. Protected shares have been supported since v0.4.40, but the switch that turns one on lived only on the third route — the multi-folder picker reached from the Files sidebar — so both obvious paths were the ones that could not protect anything, and somebody who upgraded specifically to protect a share found nothing had changed.

  Both routes now ask, with the same controls the picker has, and guest access says what it means on screen instead of being left to be discovered. The default is still guest — flipping it would break every folder shared to a TV or a phone — but it is now a visible choice rather than an implied one.

  An existing share is not converted by upgrading: Files → **Shared folders** → the share → change who can open it. Reported as [ReCasaOS/CasaOS#1](https://github.com/ReCasaOS/CasaOS/issues/1).

## [0.4.68] - 2026-09-11

Components: CasaOS-UI `v0.4.52`. Unchanged from v0.4.67: CasaOS `v0.4.50`, AppManagement `v0.4.38`, Gateway `v0.4.24`, UserService `v0.4.23`, LocalStorage `v0.4.34`, MessageBus `v0.4.22`, Common `v0.4.23`.

### Fixed

- **An app's settings panel is as wide as it was meant to be.** It was opened with no CSS class at all, so every rule written for that panel applied to nothing — including the width widened in v0.4.66 for the Containers tab, and the wrapper cap without which Buefy holds any modal at its default 640px. Ten columns squeezed into that width printed one character per line under Image and Memory. The install flow passes the class, which is why that one has always been wide; this was the third panel in this distribution to ship at the default width because the class the caller passes and the stylesheet that keys on it live in different files with nothing linking them. That link is now checked at build time.

## [0.4.67] - 2026-09-11

Components: CasaOS-AppManagement `v0.4.38`, CasaOS-UI `v0.4.51`. Unchanged from v0.4.66: CasaOS `v0.4.50`, Gateway `v0.4.24`, UserService `v0.4.23`, LocalStorage `v0.4.34`, MessageBus `v0.4.22`, Common `v0.4.23`.

The containers this dashboard did not install stop being one undifferentiated heap with a wrong instruction over it.

### Added

- **Three headings where there was one.** "Legacy app (To be rebuilt)" covered three populations that have nothing in common but sitting outside the compose list, and for two of them the instruction was wrong. A container Portainer or Dockge started is managed, just not from here — rebuilding it invites a second copy of something already running. One somebody ran by hand is not an app and has nothing to rebuild. The three groups are read from what the backend already sent and nothing was using.
- **Cards that say what they are.** Docker hands out `adoring_antonelli`, and a container whose name it never set falls back to a 64-character id — for those the name is not an identity and the image is. Image, published port and a rough age now appear on exactly those cards. The age is deliberately rough: nobody deciding whether to delete a stray container needs the minute, and a container created in the future is a clock that disagrees, not an age.
- **A panel that answers "what is this", and can be rid of it.** Image, state, age, command, restart policy, networks, published ports, host paths, named volumes with their size, and the environment — hidden until asked for, because these routinely carry passwords and a panel somebody opens to identify a container should not put them on screen on the way past.

  Removal shows the volumes **before** anything is deleted, with their size, and shows the ones that cannot go saying why: a container comes back from its image, a volume does not. A volume another container still uses is never offered, and neither is one the daemon cannot count references for — guessing wrong in that direction costs disk space, guessing wrong in the other costs somebody's database. The list is decided again, server-side, against what the daemon says at the moment the button is pressed rather than what the screen was drawn from. A volume the daemon then refuses is reported as kept, because a green tick over a disk that did not shrink is a lie.

  A container belonging to a compose project is refused: taking one service out through this door leaves the project in a state its own manager does not expect. Those cards get the panel and nothing else — the app's own uninstall is how a stack goes.

### Fixed

- **An app stopped by a backup that never finished is started again.** A backup stops the app it is copying and starts it back afterwards, which covers every way a backup can fail except the one where nothing runs at all: a kill, a power cut, a service upgrade mid-copy. The app was left off with nothing looking at it. What is about to be stopped is now written down before the first container goes down and erased after the last one comes back, and a note still there when the service starts is an app to relaunch. Once at startup and never on a timer — a note belonging to a backup running right now would be read as one to undo, and the app would come back up in the middle of its own copy.
- **Two panels opened at 640px.** The container panel and the backups panel were given a CSS class that has no rule anywhere in the tree, so both fell back to the default width: host paths and environment variables wrapped one word per line, and the schedule row folded into something unreadable.

### Known, and not introduced here

- The backup transport has not been exercised against a running rclone daemon; the first destination check on a real box is what proves it.
- The cloud-drive connectors still ship without OAuth credentials; unchanged since v0.4.64 and needs applications registered in this project's own name.

## [0.4.66] - 2026-09-11

Components: CasaOS-AppManagement `v0.4.37`, CasaOS-UI `v0.4.50`. Unchanged from v0.4.65: CasaOS `v0.4.50`, Gateway `v0.4.24`, UserService `v0.4.23`, LocalStorage `v0.4.34`, MessageBus `v0.4.22`, Common `v0.4.23`.

Backups, per-container controls, and the last of the defects that all began with an app whose compose file has no `x-casaos`.

### Added

- **Backups.** An app can be copied to an S3 bucket, an SFTP server or an FTP one, on demand or on a schedule, with a retention. None of that transport is new code: this distribution already installs rclone and runs it as a service, so S3, SFTP, FTP, the retries, the resume after a broken connection and the incremental comparison were already on the box. A destination is an rclone remote, which is also where the credentials go — the same config that already holds the ones for cloud drives.

  What is written here is the part rclone cannot know: which paths belong to an app, which of them are its data and which are not, and how to hold the app still while it is copied. `/var/run/docker.sock` is a door rather than data; `/dev`, `/sys` and `/proc` are kernel interfaces with nothing to copy; tmpfs is empty at every start; an anonymous volume has no name to restore it under. Each of those is named in the backup's manifest with its reason, because a backup that quietly drops a mount is discovered on the day it is restored.

  Copying a database while it is writing produces a backup that looks fine and does not restore, so the app is stopped for the length of the copy unless you say otherwise — and whichever was done is recorded, because the only thing worse than an unreliable backup is not knowing which one you have.
- **Start, stop and restart one container** of an app rather than the whole stack, from the Containers tab, with **CPU and memory** beside them, re-sampled while the tab is open.

### Fixed

- **An app with no `x-casaos` is no longer greyed out while every container in it is running.** The status was worked out correctly and then dropped by the dashboard's own grid, which copied it across only for apps that have a catalogue entry. This is the last of the family of six defects that all began with a compose file written by hand.
- **Clicking such an app now opens it.** The port is taken from what its containers publish when the compose file names none. The stack that was reported publishes three; the first of them is the BitTorrent port, so "take the first" is not an answer — the container's own port decides, against a short list of ports images serve web interfaces on, and when none matches nothing is offered rather than a wrong link that looks right until it is clicked.
- **An update stops replacing a floating tag with a fixed one.** An app tracking `develop` had its tag rewritten to whatever version the catalogue named. The decision read the catalogue's tag alone — so a local `develop` survived a catalogue on `latest` and was overwritten by a catalogue on `1.2.3`, which is an accident rather than a rule. Both references decide now. A digest is the opposite case and was got wrong in the first attempt at this: `pull app@sha256:…` returns the same image for ever, so a digest-pinned app can ONLY be updated by rewriting it.
- **A named volume is a name, not a folder.** `type: volume` rendered as `[object Object]` in the compose editor, and a volume declared with nothing under it lost its name silently. The host picker no longer appears on those rows: it browses the host, so choosing a folder turned the volume into a bind on save.
- The settings modal has room for its widest tab, and one app Docker cannot answer about no longer empties the whole dashboard.

### Known, and not introduced here

- The cloud-drive connectors still ship without OAuth credentials; that is unchanged since v0.4.64 and needs applications registered in this project's own name.

## [0.4.65] - 2026-09-10

Components: CasaOS `v0.4.50`, CasaOS-AppManagement `v0.4.36`, CasaOS-Gateway `v0.4.24`, CasaOS-UserService `v0.4.23`, CasaOS-LocalStorage `v0.4.34`, CasaOS-MessageBus `v0.4.22`, CasaOS-UI `v0.4.49`. CasaOS-Common `v0.4.23` unchanged.

A stack written by hand stops being drawn as if it were switched off, and the distribution stops telling people it was made by somebody else.

### Fixed

- **An app with no `x-casaos` is no longer greyed out while every container in it is running.** The dashboard greys a card from its status, and the grid copied that status into the card only inside the branch that runs when the app has store info — which a compose file written by hand does not have. So those apps arrived with no status at all, and no status reads as not running. The status never came from the catalogue: it is folded from every container of every service, and it only had to survive the trip. This is the last of the family of six defects that all began with an app whose compose file has no `x-casaos`; the others were fixed in v0.4.62 and v0.4.63, and this one was hiding behind them because it lives in the grid rather than in the answer the grid reads.
- **Clicking such an app no longer opens the dashboard inside the dashboard.** An app says where its web interface is with a published port or an index, and one written by hand says neither — while the grid fills in the box's own address for it before the card is drawn. The URL built from those three came out as `http://<the box>`. That branch was unreachable while the app had no status, because every click fell into the "not running" half and sent `start` to a stack that was already up; giving the app its status makes it reachable. Having nothing to open is now an answer the card gives, rather than a wrong thing it opens.
- An `x-casaos` with no services under it left the main service name nil, and reading it was a dereference of the same shape as the one that took the whole service down in v0.4.61. It is read through the tolerant path now.
- A test in the message bus that slept a second and then counted cards, which failed a release workflow this morning when six of them shared a runner. It waits for the count instead.

### Changed

- **What ships stops naming IceWhale where it means this distribution.** Five services embed their OpenAPI document verbatim and serve it at `/doc`, so the IceWhale banner each one opened with was plaintext inside the shipped binary and was fetched from `IceWhaleTech/logo` by the reader's browser, and the invitation to IceWhale's Discord went out with it. The dashboard's footer said "Made with ❤️ by IceWhale and YOU!" on every page, the console banner said it on every load, and the first line printed by `curl … | sudo bash` said it too. All of them name this distribution now and credit the project it is built on. The gateway, the user service and the local storage service contain no IceWhale string at all any more; what remains in the other three is the catalogue, the icon CDN, and two registered runtime identifiers that cannot be renamed without breaking installed boxes.
- The "what's new" panel after an update linked to IceWhale's repository rather than the one the update came from; the default icon for an external link was IceWhale's GitHub avatar, fetched from GitHub as the link was added; and a disk at 80% offered help as a link to the Chinese half of IceWhale's wiki, whatever language the reader had chosen.
- The installer's own header said `CasaOS Installer v0.4.36`, and nothing rewrote it — it had been wrong for twenty-nine releases, including the one published this morning. It is filled from `components.env` now by the same pass that fills the digests, and the build already fails on any placeholder left unsubstituted.

### Removed

- `delete-old-service.sh`, which shipped into `/usr/share/casaos/shell` on every box and queried IceWhale's release API, from a script nothing has invoked since CasaOS was a single binary.
- Six scripts in the installer repository that were reachable from nothing: no reference in any tracked file, and published as no release asset. Two of them would have fetched IceWhale's uninstaller from `raw.githubusercontent.com`; one was a complete second installer that pipes a third-party script into root. The uninstaller this distribution actually ships is `casaos-uninstall`, which the installer downloads, verifies against a digest and installs to `/usr/bin`.

### Added

- A test in CasaOS that reads every file the installer ships and fails on any that names IceWhale, with the catalogue, the icon CDN, the cloud OAuth host and the migration lists excused by name. The guard it joins checked four files it was handed; this one asks the opposite question, so a file nobody thought to add has to be excused on purpose rather than merely overlooked. Run against the previous commit it names `delete-old-service.sh`.

### Kept as IceWhale's, deliberately

- The App Store catalogue and everything served from it: the `main.zip` archive, the per-app icons on `cdn.jsdelivr.net`, `icon.casaos.io`, and the curated list of third-party stores. The store URL in particular is written into `/etc/casaos/app-management.conf` on every installed box and the on-disk catalogue directory is derived from it — changing it would orphan the downloaded catalogue and degrade the box to the bundled snapshot until a fresh download succeeded.
- The migration entries, whose release assets exist nowhere else, and the keys that detect an old store URL in order to replace it.
- `cloudoauth.files.casaos.app`, which is the redirect URI registered against IceWhale's own OAuth clients.
- The per-file copyright notices, the `Upstream:` lines in the installer and the uninstaller, and the ZeroTier network name, which deployed boxes match on exactly.

## [0.4.64] - 2026-09-10

Components: CasaOS `v0.4.49`, CasaOS-AppManagement `v0.4.35`, CasaOS-Gateway `v0.4.23`, CasaOS-UserService `v0.4.22`, CasaOS-LocalStorage `v0.4.33`, CasaOS-MessageBus `v0.4.21`, CasaOS-Common `v0.4.23`. CasaOS-UI `v0.4.48` unchanged.

Every component is republished for one reason: the project moved to the ReCasaOS organisation, and a Go module path is not a URL.

### Changed

- **The module paths say where the code lives.** GitHub redirects a moved repository, but the Go tool does not follow that: it compares the path declared in `go.mod` against the path it was asked for and refuses when they differ. So the paths had to be rewritten in the source and released, because a module path is compiled into the binary — it is what every log line, every stack trace and `go version -m` print on a running box. All seven modules are now `github.com/ReCasaOS/*`.
- Nothing that belongs to IceWhale moved with them. The App Store catalogue, the app icons, the cloud OAuth redirect and the migration entries are byte for byte what they were; the substitution was anchored on the host name so it could not reach them.

### Known, and not introduced here

- The cloud-drive connectors (Google Drive, OneDrive, Dropbox) ship without OAuth credentials, so their sign-in cannot complete. `.goreleaser.yaml` carries `-X` flags to inject them, but the release workflow builds with `go build` and its own `-ldflags` and does not run GoReleaser, so those flags have never been applied and `client_id` is its default, `"private build"`. This predates this release; it was found while checking the module rename, because renaming the path those flags address would have made them silently wrong — and it turned out they were already inert.

## [0.4.63] - 2026-09-10

Components: CasaOS-AppManagement `v0.4.34`, CasaOS-UI `v0.4.48`. Unchanged from v0.4.62: CasaOS `v0.4.48`, Gateway `v0.4.22`, UserService `v0.4.21`, MessageBus `v0.4.20`, LocalStorage `v0.4.32`.

### Fixed

- **The second login after an upgrade, for real this time.** v0.4.61 stopped the upgrade dialog's log poll outliving the dialog, which is what deleted the session somebody had just signed back into. But the dashboard that drives an upgrade is the *old* one — the version being replaced — so the upgrade that installed the fix still ran the bug, and cost one last double login. The reload now leaves the session alone entirely, which is safe whatever version drove the upgrade. Clearing it was never load-bearing: an upgrade rotates the token keys, so those tokens are dead whether or not they are deleted, and the first request after the reload lands on the login page anyway. What clearing did change is the case nobody meant — firing late, after somebody had signed in again, and deleting a session that was alive.
- **The message naming apps a check could not verify is readable.** A box with four apps behind one unreachable registry got four lines, each carrying that app's full image reference including its `@sha256:` pin — sixty-four characters of hex apiece — with the same cause repeated four times, and the app names buried in the middle. The reason no longer carries the digest, and apps are grouped by cause: up to three named, the rest counted. Four apps behind one dead registry now read as one fact with four names on it.

## [0.4.62] - 2026-09-10

Components: CasaOS-AppManagement `v0.4.33`. Unchanged from v0.4.61: CasaOS-UI `v0.4.47`, CasaOS `v0.4.48`, Gateway `v0.4.22`, UserService `v0.4.21`, MessageBus `v0.4.20`, LocalStorage `v0.4.32`.

**Upgrade from v0.4.61 if you run a compose app you wrote by hand.** On those hosts v0.4.61 takes the app service down.

### Fixed

- **The app grid no longer crashes the app service.** Reading whether an app is uncontrolled was one expression whose first type assertion had no comma-ok, so a compose file with no `x-casaos` section — one written by hand rather than installed from the store — made it assert a nil value to a map type, which panics. That line had been unreachable for as long as the grid gave up on those apps before reaching it, and v0.4.61 removed exactly that early return, to stop the grid drawing running apps as stopped. So the fix for a greyed-out card became a crash. The grid asks this about every installed app, so a single hand-assembled stack on the host took `casaos-app-management` down on every request: the dashboard answered 502, systemd restarted the service, and the next request killed it again.

- **The same read, one function over.** The grep that followed the crash found its twin in `StoreInfo`, which is called from everywhere: the guard above it tests whether the `x-casaos` KEY is present, which is not the same as its value being a map — and `x-casaos:` with nothing after it puts a nil under a present key. Latent rather than live only because a file shaped that way is rarer than one with no `x-casaos` at all. There is now one rule for this read, and the grid asks it rather than keeping a copy.

## [0.4.61] - 2026-09-10

Components: CasaOS-AppManagement `v0.4.31`, CasaOS-UI `v0.4.47`. Unchanged from v0.4.60: CasaOS `v0.4.48`, Gateway `v0.4.22`, UserService `v0.4.21`, MessageBus `v0.4.20`, LocalStorage `v0.4.32`.

### Fixed

- **An app written by hand is no longer shown as stopped while it runs.** The app grid builds its answer starting from `unknown` and fills the status in at the end — but gave up in between when the store info could not be read, which is the case for any compose file with no `x-casaos` section. The status fold was never reached, so the card was greyed out and the icon dimmed on a stack whose containers were all up. Store info is presentation; its absence is not a reason to stop answering what the app is doing.
- **The installation progress bar moves.** Layers were counted only when the daemon announced `Pulling fs layer` and `Pull complete`. A layer this host already has is announced as `Already exists` instead of that pair, so an image already on disk counted nothing at all: the fraction was zero divided by zero, and what came out of it survived both bounds and reached the dashboard as zero. The bar sat at 0 from the first frame to the last, on exactly the installs that finish fastest. The arithmetic across a stack's images was wrong too — the first image of two was capped at half and the bar then restarted from zero for the second.
- **A check that could not verify an app now says which app, and why.** "Apps that could not be checked: 3" is something to worry about and nothing to do. The reason was there all along, one per app, and the dashboard was reducing it to a count. Three are named at a time, so one unreachable registry behind twenty apps does not fill the screen.
- The storage widget's **Free up** button shows that it is working. Reclaiming is synchronous and reports the bytes it actually freed, so until the daemon had finished walking the layers the button looked like it had done nothing.

## [0.4.60] - 2026-09-10

Components: CasaOS-AppManagement `v0.4.30`, CasaOS-UI `v0.4.46`. Unchanged from v0.4.59: CasaOS `v0.4.48`, Gateway `v0.4.22`, UserService `v0.4.21`, MessageBus `v0.4.20`, LocalStorage `v0.4.32`.

Everything here comes from one box, reported in one sitting: a stack somebody wrote by hand is not a second-class app, and an update is not a reason to lose your seat.

### Fixed

- **An update no longer costs two logins.** The update dialog is opened outside the router view, so closing it unmounts the component — and its upgrade-log poll went on running anyway, because unlike the system-package dialog it had no unmount hook. The installer restarts the user service, which generates its signing key in memory at every start, so the browser's tokens stop verifying; that orphaned poll took a 401, the refresh behind it failed, and you were sent to the login page. You signed in, a session was created — and the same poll, now carrying a valid token, finally read `CasaOS upgrade successfully` and cleared the session it never knew about. The dashboard appeared and was taken away about two hundred milliseconds later, and the reload that followed destroyed the page and the poll with it, which is why the second attempt always worked. Landing on the login page after an update is correct: the old tokens really are dead. Landing there twice was not.
- A failed token refresh no longer leaves the page unable to make another request. It kept the refresh flag raised with its queue full, so every later 401 was parked behind a refresh that would never be attempted again and hung for as long as the page lived — which is why the poll above never reported its own error and never stopped itself.
- Signing in navigates as soon as the session is stored. It used to fetch the system version first, for a router-guard cache nothing else read: when that call failed the throw skipped the navigation and left you on the login page, signed in and unable to tell. The guard's other half went with it — it deleted the access token on arrival whenever that cache was missing, so the only way to fill it was the login it sent you back to.
- **The Containers tab works for the stacks it was added for.** A compose file written by hand carries no `x-casaos` section, and the endpoint read the main service out of it — so the tab answered ``extension `x-casaos` not found`` instead of showing the containers, on exactly the multi-service stacks the tab exists for. Which service leads is a question about the compose file and has an answer without the extension: what `x-casaos.main` names, and otherwise the alphabetically first service. `GET /compose/{id}` had the same failure on the same apps.
- **A hand-written stack can be updated at all.** It has no catalogue entry, and that ended the decision before it reached the registry answer — so the card wore the update badge, drawn from that answer, and the button replied "is up to date" in the same breath. Neither is a failure to answer: both mean the update is a re-pull of the tags the app already names, which is what the update now does. Pressing the button through anyway used to fail with the same missing-extension error.
- **A hand-written stack opens with the name it already has.** App Name is required and is filled from the `x-casaos` section, so the field was blank on every service tab: the settings could not be saved until a name was invented, and renaming started from an empty box rather than the name on the card. The app grid has always shown the compose project name for these apps; the editor now starts from the same one, and a title the compose already carries is left alone.

## [0.4.59] - 2026-09-10

Components: CasaOS-AppManagement `v0.4.29`, CasaOS-UI `v0.4.45`. Unchanged from v0.4.58: CasaOS `v0.4.48`, Gateway `v0.4.22`, UserService `v0.4.21`, MessageBus `v0.4.20`, LocalStorage `v0.4.32`. The core no longer ships with every distribution release: `FORK_RELEASE_VERSION` is the distribution the binary was built for, a floor, and `/var/lib/casaos/fork-release` — which the installer writes on every install and upgrade — is what the dashboard reads.

### Added

- **A Containers tab** in the app settings panel: a row per container of every service, with its state in words, Docker health, image, published host ports, uptime and, once it has stopped, its exit code. Replicas of a scaled service each get a row instead of the first one standing in for all of them.
- **Automatic update checks**, every six hours and once three minutes after start, remembered across a restart. Hours rather than minutes because a sweep is one round trip per distinct image and registries rate-limit anonymous callers by IP. Checking is not applying: nothing here recreates a container on its own.
- **Reclaiming the disk old app versions hold**, from the Storage widget. Hidden until there is something to free; names the count and the size before anything is pressed; only ever images no app runs any more, never the image of a stopped app.
- **A CPU limit** in the compose editor, writing `deploy.resources.limits.cpus`. CPU Shares is a relative weight and changes nothing while the host has spare capacity, so it could not express "at most two cores".
- **Timestamps on log lines**, from the daemon rather than from the moment the line was read, plus a 100 / 1000 / whole-log selector and a Download button. The whole log turns the five-second polling off rather than repeating a multi-megabyte round trip.
- **Pull and recreate for a container CasaOS did not install.** Such a container had no action at all.
- `UpWaitTimeout` under `[app]` in `app-management.conf`, the deadline an app is given to report itself running or healthy after it is started. Five minutes remains the default.

### Fixed

- **Editing an app's compose file no longer loses the edit.** Compose calls an app up only once every service is running-or-healthy, which a one-shot init container — a `db-migrate`, a `chown` sidecar — can never be: it exits 0 and compose answers `container X exited (0)` within a poll or two. That was read as a failed apply and the backup went back over the file that had just been saved, on a stack that was running. The daemon is asked what is actually there now: containers running or exited cleanly is an app that settled and the new file stays; a non-zero exit, a restart loop or no answer is still a failure that rolls back. A stack that is merely slow — a VPN handshake plus two services chained on `service_healthy` with 60-second start periods — is covered by the same change and by the new deadline setting.
- **And a bad edit is still a bad edit.** Everything compose does before it touches a container — resolving an image that does not exist, creating a network or a volume, refusing a duplicate `container_name` — fails with the previous definition's containers still running and healthy, and asking them whether the app came up would read the old app as proof that the new one worked. Creating and starting are now two steps: a create that fails is rolled back like any other failed apply, and only what compose actually created answers for the new definition.
- **A finished update could take the app manager down.** Events are published from goroutines that read the property map while the request that started them is still writing to it, and `app:updated` is written at the very end of a recreate. A concurrent map read and write is a Go runtime fatal, not a recoverable error: the process dies and every app on the box stops being managed until it restarts. The window was small and the trigger was the ordinary success path.
- **An update is decided service by service.** The decision read the main service's tag alone, then refused to trust the registries unless every other image matched the catalogue exactly — so a catalogue that bumped only a sidecar was invisible, and a container added by hand threw the whole answer away. The rule that holds is "no service goes backwards and something really changes".
- **The check asks the containers what they run**, not the local image store what a tag points at. The two diverge the moment anything pulls without a successful recreate — a rolled-back update, or another tool pulling on its own — after which the app is permanently up to date while its containers go on running the image they were created from.
- An app is no longer called up to date on half of it. A two-service stack with one image on Docker Hub and one on a registry that was down reported itself current, and the registry nobody could reach was never mentioned.
- A badge no longer outlives the app it was about. Uninstalling a badged app and installing it again under the same name brought the badge back, on an app whose button then refused to act on it — and persisting the cache had made that permanent rather than something a restart cleared. Saving the cache also used one fixed temporary path, so two checks finishing together could publish half a file and blank every badge on the next start.
- A failed container recreate no longer leaves a stray copy behind. The replacement is created under a derived name before the original is touched; when the stop of the original failed, that copy stayed, and the next recreate found its name taken by a container nobody asked for.
- A recreate no longer fails on a container whose volume was written the way people write them. The clone carries the volumes the container's own configuration does not already name, and `-v films:/media/` is kept as typed while the daemon reports that mount point as `/media` — so the volume was carried twice and the daemon refused the whole thing.
- A failed App Store update is reported as one. The update answers immediately and finishes in the background, so the outcome only ever arrives over the message bus; the card read a missing property as "nothing to report" and opened a green "is the latest version!" toast either way. A recreate whose pull had failed was likewise announced as "No newer image was pulled", an unreachable registry arriving as proof that nothing newer exists.
- A failed recreate says so whichever of its two events arrives first. The error is published from a goroutine and the end-of-update from a defer, so the order is a race, and the card dropped whichever came second: a recreate whose pull worked and whose clone then failed reported nothing at all, and the spinner just stopped.
- The compose editor no longer refuses every stack whose project name is not also one of its service names — a rule the backend never had, which made those files permanently unapplicable.
- Logs and the terminal follow the container row they were opened on, instead of showing the whole stack interleaved under one service's name, and the terminal will not open on a container that has gone away since the row was drawn.
- The container list endpoint reports every container of every service; an adopted container now says which compose project owns it, so a stack deployed by Portainer or Dockge is not offered operations that would clone one of its containers out of the project — and, having nothing else it can be offered, no longer carries a menu button that opens onto an empty box.
- A dangling-image prune counts each image's unique bytes rather than its total size, so the figure named before the button is pressed is the one actually freed.

## [0.4.58] - 2026-09-09

Components: CasaOS `v0.4.48`, CasaOS-AppManagement `v0.4.28`; CasaOS-UI `v0.4.44`, Gateway `v0.4.22`, UserService `v0.4.21`, MessageBus `v0.4.20`, LocalStorage `v0.4.32` unchanged.

### Fixed

- The update badge and the update button agree. An app could wear the badge and answer "is up to date" when you pressed the button, at the same moment, because the two were answering different questions: the badge reported what the registries said, and the button reports what an update would actually write, which for an app with a catalogue entry is the catalogue's compose. An image that has moved somewhere the catalogue will not follow is not an update anyone can take, so it is no longer advertised as one. The count reported after a check moves with it.
- An app whose database container had died showed a green dot. The status of a whole app was the state of its main service's first container and nothing else. Every container of every service counts now, the worst state winning, and a state we do not recognise outranks every state we do.
- The container terminal no longer opens blank and silent. Opening it upgrades the connection, which hijacks it, and the handler then answered a failed `docker exec` with a response nobody was reading: an image with no shell, a container that is not running, any failure at all showed as an empty black box. The reason is written to the terminal now.
- A failed container recreate could destroy both the old container and the replacement. When the replacement would not start, the original was restarted and the replacement removed, and then the code carried on into the step that removes the original "if the replacement started successfully". It had not. When the original had been stopped rather than running, nothing was restored at all. No feature reaches this path today, which is why nobody hit it.

## [0.4.57] - 2026-09-09

Components: CasaOS `v0.4.47`, which carries this distribution's tag in the version the dashboard falls back to and is otherwise identical to v0.4.46. Unchanged from v0.4.56: AppManagement `v0.4.27`, CasaOS-UI `v0.4.44`, Gateway `v0.4.22`, UserService `v0.4.21`, MessageBus `v0.4.20`, LocalStorage `v0.4.32`.

### Fixed

- An upgrade no longer stops because a repository of the host's own has gone stale. Refreshing the package lists gave every repository configured on the machine a vote on whether CasaOS may upgrade, and the script runs with errors fatal: a Debian box whose `bullseye-security` Release file had passed its expiry — that mirror stopped updating, nothing to do with this machine — got `apt-get update` exit 100, and the upgrade ended there with `CasaOS upgrade failed` and nothing else attempted. None of those repositories belong to CasaOS. The refresh reports the failure as a notice and the install carries on with the lists the host already has; if a package it actually needs is missing, the next step still says so, naming the package.

## [0.4.56] - 2026-09-09

Components: CasaOS `v0.4.46`, CasaOS-AppManagement `v0.4.27`, CasaOS-UI `v0.4.44`; Gateway `v0.4.22`, UserService `v0.4.21`, MessageBus `v0.4.20`, LocalStorage `v0.4.32` unchanged.

### Fixed

- "Check then update" could install an older version than the one running. Two faults had to line up. The button never checked: it calls the update endpoint with no `force` parameter, the contract says `force` defaults to false, and the generated binding leaves it nil when the query string omits it — but the handler only ran its check when `force` was explicitly false, so an absent one meant "update anyway", and an update writes the store's compose over the local one whatever version it holds. And the check would not have stopped it: it reported an update whenever the store's tag *differed* from the installed one, in either direction, so a catalogue behind the running app read as an available update. An absent `force` now means not forced, and the check only says yes when the store's tag is genuinely newer. `--force` still applies the store's compose in either direction, which is the way to downgrade on purpose.
- Version comparison read `ls99` as newer than `ls124`. Version ordering compares a build suffix letter by letter, and linuxserver.io — most of what a home server runs — tags every image `<upstream>-ls<build>` and crosses that boundary at every hundredth build. Digit runs are compared as numbers now.
- An image on a registry with a port, like `registry.local:5000/app:2.0`, had its tag read as `5000/app:2.0`. Nothing could order that, so the comparison fell through to "any difference is an update" and the catalogue's older version was installed. The tag is what follows the last colon after the last slash.
- A malformed authentication challenge from a registry could stop the app service. The header is written by the registry, and a directive with no value — which a proxy in front of one produces — read past the end of the parsed pair. It also truncated any authentication URL carrying a query string.
- No call to a registry had an overall deadline. The existing timeouts cover connecting and the TLS handshake, not waiting for a reply, so a registry that answered and then went quiet held its connection for the life of the process.
- An image pinned by digest, and a single-segment repository on a private registry, asked their registry for a URL it could not answer, so neither could ever be checked. A digest is a reference in its own right, and `library/` is Docker Hub's implied namespace and nobody else's.
- The version the dashboard falls back to when `/var/lib/casaos/fork-release` is missing now carries the distribution tag. That marker holds the distribution release, so the fallback has to move with the distribution rather than with the core component; the core ships with every release for that reason, and the installer stops and reinstalls every service on each run anyway.

### Added

- `POST /image-updates` asks each installed app's registry what its tag points at now and compares that with the digest of the copy on disk, and the dashboard's apps menu gains **Check for image updates** to run it. This sees an app that came from no app store, which the store's upgradable list cannot, and a tag republished under the same name, which is what `latest` does every time. Registries are asked once per distinct image, eight at a time. An image no answer can be obtained for — never pulled, built locally, registry unreachable, credentials this host does not have — is reported with its reason and keeps the answer it had, rather than counted as up to date.
- Apps with a newer image carry a badge beside their icon on the dashboard, served from the cache that check fills and never computed while the grid loads.

### Changed

- An app that came from no app store can be updated. Updating one used to look for a catalogue entry, find none and fail, so the dashboard hid the button; anything imported as a compose file was installed once and then frozen. For those the update is a pull of the tags the app already names, through the same path that puts the compose file and the `.env` back if the app fails to come up.

## [0.4.55] - 2026-09-07

Components: CasaOS `v0.4.45`, AppManagement `v0.4.26`, Gateway `v0.4.22`, UserService `v0.4.21`, MessageBus `v0.4.20`, LocalStorage `v0.4.32`; CasaOS-UI `v0.4.43` unchanged.

### Changed

- The six components moved their Go module path from `github.com/IceWhaleTech/CasaOS-*` to `github.com/inkly/CasaOS-*`. The path is compiled into the binary, so it is what a log line, a stack trace and `go version -m` report on a running box. Only module paths were rewritten: the App Store catalogue URL, the icon CDN, issue links, upstream credits and the per-file copyright notices are untouched, and so are every filesystem path, systemd unit name, API route and the `x-casaos` compose key.
- All six now depend on `github.com/inkly/CasaOS-Common v0.4.22`, a fork of upstream `v0.4.21` that changes nothing but its own module path. Before this, each pinned a different IceWhale alpha of it, from `v0.4.4-alpha2` to `v0.4.11-alpha4` — immutable on the module proxy, so nothing was at risk of breaking, but nothing in the JWT helpers the services authenticate each other with could be fixed either.
- Gateway, UserService and MessageBus consequently declare `go 1.21` instead of `go 1.20`, because the forked library declares 1.21. The release pipelines already took their Go version from each module's own `go.mod` and needed no change.
- The shared library brings in `orca-zhang/ecache`, whose package initialiser starts a goroutine that sleeps in a loop for the lifetime of the process. It exists on import alone; no component calls the cache it backs.
- Six coverage jobs read their Go version from `go.mod` instead of repeating it in a literal, and five debug release configs no longer name IceWhaleTech as the owner of the draft they would create.

### Fixed

- The dashboard no longer offers an update that is already installed on a box whose `/var/lib/casaos/fork-release` marker is missing. The version the core falls back to in that case is meant to hold the distribution release, which is what the installer writes to that file and what `version.json` announces; it held the core component's own tag, and the two had drifted from equal to eleven releases apart.
- AppManagement's pin in `release/components.env` is named `CASAOS_APP_MANAGEMENT_TAG`, like the five others, rather than `_VERSION`. Adding the expected `_TAG` line beside the odd `_VERSION` one would have built a green bundle that published an installer downloading the previous release of AppManagement: the stale variable still fills its placeholder, the new one matches none, and the unfilled-placeholder guard sees nothing wrong.

## [0.4.54] - 2026-09-07

Components: CasaOS `v0.4.44`, CasaOS-UI `v0.4.43`, AppManagement `v0.4.25`, Gateway `v0.4.21`, UserService `v0.4.20`, LocalStorage `v0.4.31`; MessageBus `v0.4.19` unchanged.


### Fixed

- Building the release bundle locally aborted with `Not a gzip tarball` on a perfectly good archive whenever the output directory was a Windows drive-letter path. The App Store seed is checked where it is kept rather than in the staging directory, and GNU tar reads a path containing a colon as a remote `host:path`. The archive is handed to tar on standard input now, so tar never parses the path at all. The release runner is Linux and was never affected; the local rebuild that verifies a bundle before every release was.
- The compatibility overlay had a different digest depending on which tar packed it, for the same tree: 259 bytes, all of them the `devmajor` and `devminor` header fields that tar 1.34 writes as octal zeros and tar 1.35 leaves null in `ustar` format. It is packed as `gnu` now, where both versions leave them null, so the release runner and a machine rebuilding the release to check it produce the same archive.

### Changed

- Four components generate their message-bus client from this distribution's own tag instead of IceWhale's live `main` branch, and LocalStorage's coverage job no longer runs a reusable workflow hosted in an IceWhale repository.
- The App Store seed the installer downloads is now an asset of the installer's own release. It is still IceWhale's snapshot, fetched from their release when the bundle is built, republished unchanged and pinned by the digest of the copy we serve. This mirrors a snapshot and changes nothing about who curates the catalogue: AppManagement still polls IceWhale's live store feed, the apps and their icons are still theirs. What it removes is the install-time dependency on IceWhale's release still existing — until now, the day that asset went away every new install failed at `wget`.

### Removed

- The geo-IP call five components made on every install and upgrade: `__get_download_domain` curled `ipconfig.io/country` and `ifconfig.io/country_code` to pick a download mirror by country, at the top of the migration script, before it knew whether a migration applied. The download domain is a constant now.
- The dashboard's last two npm dependencies published by IceWhale. The App Store and compose client is generated from this distribution's own OpenAPI document and committed; the other had no import site.
- The geo-IP call `install.sh` made on every install and upgrade. `Get_Download_Url_Domain` curled `ipconfig.io/country`, falling back to `ifconfig.io/country_code`, as the first step of the run, to decide whether the App Store catalogue should be read from GitHub or from IceWhale's Aliyun mirror. Its only remaining reader was that one substitution: the mirror is now chosen explicitly with `CASA_DOWNLOAD_DOMAIN` on the install line, and nothing is contacted to guess it.
- IceWhale's `update.sh` and the stale `casaos-tags`, both at the repository root. `update.sh` installed IceWhale's `v0.4.4` component bundle from their releases; `casaos-tags` pinned component versions frozen since `v0.4.31`. Nothing in this repository reads either and the release workflow publishes neither, so the only channel that ever served them was GitHub Pages under the `CNAME` IceWhale committed in 2021 - a domain this distribution does not own.
- IceWhale's CasaOS-CLI package. It placed `/usr/bin/casaos-cli` and a bash completion, and nothing in the distribution ever invoked either: no service, setup script, migration script, systemd unit or dashboard call. It was the second of the two IceWhale release assets a new install could not come up without. On a box that already has it, the file stays where it is; it is no longer listed in the install manifest, so `casaos-uninstall` no longer removes it.

## [0.4.53] - 2026-09-06

Components: CasaOS-UI `v0.4.42`; CasaOS `v0.4.43`, AppManagement `v0.4.24`, UserService `v0.4.19`, Gateway `v0.4.20`, MessageBus `v0.4.19`, LocalStorage `v0.4.30` unchanged.

### Fixed

- The QR code on the two-factor enrolment screen rendered as an unscannable 192x28 band: the account panel is mounted inside the top bar's dropdown, where Bulma caps an image at 1.75rem. It is square at its natural size again, with the four-module quiet zone the QR specification asks for.

## [0.4.52] - 2026-09-06

Components: LocalStorage `v0.4.30`, CasaOS-UI `v0.4.41`; CasaOS `v0.4.43`, AppManagement `v0.4.24`, UserService `v0.4.19`, Gateway `v0.4.20`, MessageBus `v0.4.19` unchanged.

### Fixed

- A disk without SMART data (a QEMU/Proxmox virtual disk, a device in standby or one smartctl cannot open) was shown as damaged in the storage widget while the Disk tab called it healthy. LocalStorage now sends a three-state `smart_status` (passed, failed, unavailable) from one helper on every path, and the dashboard shows "No SMART data" / "N/A" for it.
- The system-status dial printed "0.0W / 0°C" on a machine without power and temperature sensors; it prints nothing when neither answers.
- `install.sh` copied the uninstall script it downloads from the release to `/usr/bin/casaos-uninstall` without checking it, although the release's `checksums.txt` carried its digest and every package was verified. The download is now checked against a digest written into `install.sh` at release time from the shipped `casaos-uninstall`; a mismatch stops the install before anything is copied.

## [0.4.51] - 2026-09-06

Components: AppManagement `v0.4.24`; CasaOS `v0.4.43`, CasaOS-UI `v0.4.40`, UserService `v0.4.19`, Gateway `v0.4.20`, MessageBus `v0.4.19`, LocalStorage `v0.4.29` unchanged.

### Fixed

- In AppManagement, a `.env` or compose change whose app then fails to start puts the previous `docker-compose.yml` and `.env` back and starts the previous app from them; before, the new files stayed on disk while the previous containers were gone.
- Every package the installer downloads is now verified against a SHA-256 digest before extraction. Up to v0.4.50 only the CasaOS core, the AppManagement package and the compatibility overlay were checked; the Gateway, MessageBus, UserService and LocalStorage packages, the dashboard, CasaOS-CLI and the App Store were downloaded from their pinned tags and extracted without a check. The Gateway, MessageBus, UserService, LocalStorage and CasaOS-CLI digests come from the `checksums.txt` each of those releases publishes; the dashboard and App Store releases publish none, so their digests are computed from the published tarball when the release bundle is made, which pins the tarball as it was at that moment. The CasaOS-CLI and App Store tags moved from `install.sh` into `release/components.env`.
- The release bundle script now fails when a digest cannot be fetched; before, a fetch failure inside `sed`'s argument was ignored by `set -e` and would have left an empty digest in `install.sh`.

## [0.4.50] - 2026-09-06

Components: CasaOS-UI `v0.4.40`; CasaOS `v0.4.43`, AppManagement `v0.4.22`, UserService `v0.4.19`, Gateway `v0.4.20`, MessageBus `v0.4.19`, LocalStorage `v0.4.29` unchanged.

### Changed

- The dashboard's contact bar keeps two links, to the issues and the repository of inkly/CasaOS; the smart-home block and the app installer's AutoFill hint point at the issues instead of the upstream Discord.

### Removed

- The contact bar's Discord link, in-app feedback form and share dialog.
- The news feed from the upstream blog (an RSS feed fetched from blog-casaos.zimaspace.com), its settings switch, its consent dialogs and the RSS dependency.

## [0.4.49] - 2026-09-06

Components: CasaOS-UI `v0.4.39`; CasaOS `v0.4.43`, AppManagement `v0.4.22`, UserService `v0.4.19`, Gateway `v0.4.20`, MessageBus `v0.4.19`, LocalStorage `v0.4.29` unchanged.

### Fixed

- After an update the user was signed out again a second or two after signing in on the new services: the update dialog's sign-out went through the router guard, whose API call settled only after the next login. The dialog now clears the session locally and reloads the page once the backend answers, each probe bounded to three seconds, the reload once.

## [0.4.48] - 2026-09-06

Components: CasaOS `v0.4.43`, CasaOS-UI `v0.4.38`, AppManagement `v0.4.22`, UserService `v0.4.19`; Gateway `v0.4.20`, MessageBus `v0.4.19`, LocalStorage `v0.4.29` unchanged.

### Added

- Two-factor authentication on the account: a TOTP authenticator enrolled with the password and a code, eight single-use recovery codes, a code step on the login page fed by a five-minute pre-auth token, and a "Two-factor authentication" row in the account panel to turn it on or off. Code and password checks are limited to five a minute per user, a code is accepted once, and every write the routes make to the 2FA columns is a compare-and-set on the row as read. `casaos-user-service -ru -user <name>` resets the password and clears 2FA.
- A `.env` per installed app, edited from a new Environment tab through `GET`/`PUT /v2/app_management/compose/{id}/env`; `${KEY}` references to it, and to `AppID`, `TZ`, `PUID` and `PGID`, survive every settings save and App Store update instead of being baked into `docker-compose.yml`. A `.env` that defines a key the runtime sets itself is refused with a `400` naming the key; a compose whose typed field (`cpus`, `mem_limit`, `privileged`) holds a reference fails to load for editing with a `500` naming the field; a failed load or pull after a `.env` change restores the previous `.env` and `docker-compose.yml`.

### Changed

- ESLint is a CI gate for the dashboard: `pnpm lint` runs `eslint .`, the flat config follows the tree's conventions, one layout pass reformatted 204 files, and a production build with named ids and mangling disabled is byte-identical before and after for 369 of 370 emitted files; the ci workflow runs the lint before the tests and the build. 0 errors, 472 warnings.
- The core no longer carries the `httper.OasisGet` helper, which fetched a bearer token from IceWhale's `api.casaos.io`, nor the `ServerApi` and `Handshake` lines of the sample configuration; a `casaos.conf` that still has them keeps working.

### Fixed

- Four follow-ups to the v0.4.47 dark theme and Vue 3 move: the network graph was empty; the app card menu and the file browser's menus had lost their styling; the Appearance list in the settings panel was unreadable in the dark theme; after an update the browser kept the previous UI until a manual reload, so the update dialog now reloads the page once it has signed out.
- A login attempted while the server could not be reached showed no message; it now falls back to the request error's own message.
- Two lock copies go vet reported in the core's notification service.

## [0.4.47] - 2026-09-06

Components: CasaOS-UI `v0.4.37`; CasaOS `v0.4.42`, Gateway `v0.4.20`, AppManagement `v0.4.21`, MessageBus `v0.4.19`, UserService `v0.4.18`, LocalStorage `v0.4.29` unchanged.

### Added

- A dark theme for the dashboard: light, dark or follow the system, chosen in the settings panel.

### Changed

- The dashboard runs on Vue 3.5 with Buefy 3.1 and Bulma 1.0, same components, same look.

### Fixed

- Links back to the palette's blue; switch focus rings and select placeholders restored; the storage widget's disk summary no longer truncated to the disk name in 28 languages; the app installer's port field accepts ports again.

## [0.4.46] - 2026-09-06

Components: CasaOS-UI `v0.4.36`; CasaOS `v0.4.42`, Gateway `v0.4.20`, AppManagement `v0.4.21`, MessageBus `v0.4.19`, UserService `v0.4.18`, LocalStorage `v0.4.29` unchanged.

### Changed

- The dashboard is fully translated into French: the seventy-six strings of the system package updates, merged storage, the Compose editor, share accounts and Time Machine shares that were still shown in English.

## [0.4.45] - 2026-09-05

Components: CasaOS-UI `v0.4.35`; CasaOS `v0.4.42`, Gateway `v0.4.20`, AppManagement `v0.4.21`, MessageBus `v0.4.19`, UserService `v0.4.18`, LocalStorage `v0.4.29` unchanged.

### Fixed

- The "App launching" row of the settings panel has the shape of its neighbours: an icon, a title line and the panel's spacing, with the current mode as its description. The settings panel and the App launching dialog are translated into French.
- Dashboards before v0.4.34 render the upgrade log as Markdown and ran its lines together. The installer now ends each log line with a Markdown hard break when its output is not a terminal, so the one update every existing host makes through such a dashboard reads line by line.

## [0.4.44] - 2026-09-05

Components: CasaOS-UI `v0.4.34`; CasaOS `v0.4.42`, Gateway `v0.4.20`, AppManagement `v0.4.21`, MessageBus `v0.4.19`, UserService `v0.4.18`, LocalStorage `v0.4.29` unchanged.

### Fixed

- An in-app update never reached its end in the dashboard. The dialog waits for "CasaOS upgrade successfully" or "CasaOS upgrade failed" in the upgrade log, lines the previous updater wrote and this installer never did. It writes them now whenever its output is not a terminal.
- The upgrade log is readable. Run from the dashboard, the installer coloured every line and let wget print its dot progress into the log; colours and the progress bar are now used only on a terminal. The dashboard shows the log as text that follows its own tail instead of running it through the Markdown renderer.

### Changed

- The update dialog shows the release's changelog section, followed by the link to the release, instead of the link alone. The same section is the body of the GitHub release.

## [0.4.43] - 2026-09-05

Components: CasaOS-UI `v0.4.33`; CasaOS `v0.4.42`, Gateway `v0.4.20`, AppManagement `v0.4.21`, MessageBus `v0.4.19`, UserService `v0.4.18`, LocalStorage `v0.4.29` unchanged.

### Fixed

- The dashboard is built for production: its JavaScript drops from 31.3 MB to 13.0 MB and no longer carries Vue's development build.
- The dashboard bundle no longer embeds the environment of the machine that built it.
- The memory slider snaps to the nearest mark instead of showing 256 MB for a hand-edited limit; the drop page no longer throws when left within a second.

### Changed

- Fifteen dashboard dependencies removed; seven abandoned Vue 2 libraries replaced by code in the repository. Groundwork for Vue 3.

## [0.4.42] - 2026-09-04

Components: CasaOS `v0.4.42`, Gateway `v0.4.20`, CasaOS-UI `v0.4.32`, AppManagement `v0.4.21`, MessageBus `v0.4.19`, UserService `v0.4.18`, LocalStorage `v0.4.29`.

### Fixed

- The compatibility overlay no longer points an installed host at another fork's release feed. The setup script it carries wrote `alvins82/CasaOS-Install` URLs into `/etc/casaos/casaos.conf` on every install, so the dashboard updater polled that feed, believed the host was up to date, and would have installed that fork. Hosts installed before this release need one manual run of the install command to be repaired.
- The gateway's self health check retried forever instead of ten times when a listener never answered.

## [0.4.41] - 2026-09-04

Components: CasaOS `v0.4.41`, CasaOS-UI `v0.4.32`, AppManagement `v0.4.21`, Gateway `v0.4.19`, MessageBus `v0.4.19`, UserService `v0.4.18`, LocalStorage `v0.4.29`.

### Security

- The file manager API of CasaOS core now requires a token from loopback as well; UserService and LocalStorage are unchanged.

### Added

- A share can be marked as a Time Machine destination.
- The gateway can bind its public port to a single address.

### Fixed

- Environment values no longer gain a `$` on every save of an app's settings.
- The internal 5-second status posts no longer flood journald.
- The App Store survives having no populated category, shows apps with an empty architecture list, and counts categories the way it lists them.
- The updater panel no longer prints the version twice over.

## [0.4.40] - 2026-09-04

First release of the inkly distribution. Components: CasaOS `v0.4.40`, CasaOS-UI `v0.4.31`, AppManagement `v0.4.20`, Gateway `v0.4.18`, UserService `v0.4.18`, MessageBus `v0.4.18`, LocalStorage `v0.4.29`.

### Changed

- The installer is assembled by a workflow from the components' own releases; every SHA-256 it verifies is fetched from the component's published `checksums.txt`, and the build refuses to publish with a placeholder left unfilled.
- Gateway, MessageBus and UserService are downloaded from this distribution's releases instead of upstream tags frozen in 2024, so their Go-side fixes ship for the first time.
- The uninstaller is a release asset; it was fetched from `get.casaos.io` with TLS verification disabled. rclone is no longer redirected to that server.

### Added

- Authenticated Samba shares with account management and in-place conversion, a Compose editor for installed apps, configurable in-page app launching, HTTPS on the gateway with a supplied certificate, a token required on root-privileged routes even from loopback, the device fingerprint removed from the dashboard.
- Welcome banner names the distribution and credits upstream.

## [0.4.39] - 2026-08-20

### Changed

- No functional code changes since v0.4.38. Re-pin the component releases to the commits now merged into their fork `main` branches:
  - CasaOS LocalStorage `v0.4.27` → `v0.4.28` (commit `fc5bbd3`). This is a republish from `main` after the boot fixes were merged ([CasaOS-LocalStorage #10](https://github.com/alvins82/CasaOS-LocalStorage/pull/10)); the binary sources are byte-identical to v0.4.27, and the repository CHANGELOG now carries backfilled v0.4.26/v0.4.27 entries plus the v0.4.28 republish note.
  - CasaOS AppManagement `v0.4.19` commit pinned from PR-branch tip `bd428f9` to the merge commit `40f2a6f` (identical tree); this is also the commit of the first tagged release of the fork, [CasaOS-AppManagement v0.4.19](https://github.com/alvins82/CasaOS-AppManagement/releases/tag/v0.4.19).
- Republish the CasaOS core packages and the compatibility overlay with the matching `v0.4.39` release marker.

### Verification

- The republished core tarballs are byte-identical to the v0.4.38 release assets (digests verified against the installer's embedded constants, unchanged in v0.4.39).
- The AppManagement v0.4.19 tarballs are reused verbatim from v0.4.38 (digests unchanged); `git diff bd428f9 40f2a6f` on the AppManagement fork is empty.
- The v0.4.39 overlay differs from the v0.4.38 overlay only in the `fork-release` marker.
- The LocalStorage `v0.4.28` assets are published by the `alvins82/CasaOS-LocalStorage` release workflow from tag `v0.4.28`; `git diff v0.4.27 v0.4.28` on that fork shows only the CHANGELOG.md change.

## [0.4.38] - 2026-08-20

### Fixed

- Fix a crash loop found during the first reboot test of v0.4.37: the AppManagement storage recovery sweep called `SetStatus` with a bare cron context that carried no event properties, so `PropertiesFromContext` returned a nil map and `SetStatus` panicked with “assignment to entry in nil map”, restarting the service every ~5 seconds (NRestarts reached 42 before the service gave up).
- Bump CasaOS AppManagement to `v0.4.19` (commit `bd428f9`), which wraps the recovery sweep context with `common.WithProperties` before calling `SetStatus` and adds a defensive nil-map guard in `SetStatus` itself.
- Republish the CasaOS core packages and the compatibility overlay with the matching `v0.4.38` release marker.

### Verification

- The republished core tarballs are byte-identical to the v0.4.37 release assets (digests verified against the installer’s embedded constants).
- The AppManagement `v0.4.19` packages are cross-compiled for amd64, arm64, and arm/v7 with the same static build settings; a file-by-file diff against the v0.4.18 packages shows only the two `sysroot/usr/bin` binaries differ.
- The v0.4.38 overlay differs from the v0.4.37 overlay only in the `fork-release` marker.

## [0.4.37] - 2026-08-20

### Changed

- Bump CasaOS LocalStorage to `v0.4.27` (commit `3d66a74`), which restores all persisted mergerfs mounts during the before-docker `casaos-local-storage-first` init step so `/DATA` is ready before Docker starts, closing the boot window that left user apps unable to start.
- Bump CasaOS AppManagement to `v0.4.18` (commit `9462e3a`), which adds a periodic recovery sweep that starts apps left `exited` because merged storage was not mounted yet at boot and writes stop markers so apps the user explicitly stopped are never started back.
- Republish the CasaOS core packages and the compatibility overlay with the matching `v0.4.37` release marker.

### Verification

- The republished core tarballs are byte-identical to the v0.4.36 release assets (digests verified against the installer’s embedded constants and the v0.4.36 checksum manifest).
- The AppManagement `v0.4.18` packages are cross-compiled for amd64, arm64, and arm/v7 with the same static build settings; the tarball layout matches the v0.4.17 packages file for file.
- The v0.4.37 overlay differs from the v0.4.36 overlay only in the `fork-release` marker; the LocalStorage and AppManagement setup scripts are unchanged between the component versions.
- The LocalStorage `v0.4.27` assets were published by the `alvins82/CasaOS-LocalStorage` release workflow from tag `v0.4.27`.

## [0.4.36] - 2026-08-20

### Changed

- Bump CasaOS LocalStorage to `v0.4.26` (commit `3dd54c6`), which keeps restoring merge mounts every 30 seconds until their source disks appear, reports the offending entries when a merge mount point is not empty, and surfaces the last restore failure through the `merge/init` status endpoint.
- Republish the CasaOS core and AppManagement packages from the verified v0.4.35 bundle and the compatibility overlay with the matching `v0.4.36` release marker.

### Verification

- The republished core and AppManagement tarballs are byte-identical to the v0.4.35 release assets (digests verified against v0.4.35 checksums and the installer’s embedded constants).
- The v0.4.36 overlay differs from the v0.4.35 overlay only in the `fork-release` marker.
- The LocalStorage `v0.4.26` assets were published by the `alvins82/CasaOS-LocalStorage` release workflow from tag `v0.4.26`.

## [0.4.35] - 2026-08-15

### Fixed

- Correct the two truncated AppManagement SHA-256 constants in v0.4.34 and verify exact 64-character digests for amd64, arm64, and arm/v7.
- Publish the compatibility overlay with the matching `v0.4.35` release marker.

### Changed

- Keep the component pins from v0.4.34: CasaOS core `v0.4.28`, CasaOS UI `v0.4.30`, and LocalStorage `v0.4.25`.

### Verification

- Verify all package digests against the release bundle checksum manifest and independently validate the installer’s embedded architecture-specific values.

## [0.4.34] - 2026-08-15

### Fixed

- Correct the hardcoded SHA-256 values for the v0.4.33 fork packages so downloads pass verification during upgrades.
- Publish the compatibility overlay with the matching `v0.4.34` release marker.

### Changed

- Keep the component pins from v0.4.33: CasaOS core `v0.4.28`, CasaOS UI `v0.4.30`, and LocalStorage `v0.4.25`.

### Verification

- Verify all amd64, arm64, and arm/v7 package digests against the release bundle checksum manifest.

## [0.4.33] - 2026-08-15

### Changed

- Pin CasaOS core `v0.4.28` and CasaOS UI `v0.4.30` in the component lock.
- Record the exact merged CasaOS and CasaOS UI commits used by this full bundle.

### Fixed

- Include the systemd power-action fix and the matching UI shutdown/restart behavior ([CasaOS #26](https://github.com/alvins82/CasaOS/pull/26); [CasaOS-UI #15](https://github.com/alvins82/CasaOS-UI/pull/15)).

### Verification

- Rebuilt the platform-neutral amd64, arm64, and arm/v7 installer bundle.
- Preserved SHA-256 verification for all fork-owned installer assets.

## [0.4.32] - 2026-08-14

### Fixed

- Pin CasaOS LocalStorage `v0.4.25`, which restores persisted mergerfs mounts before creating default `/DATA` directories so upgrades and service restarts retain the configured merged storage ([CasaOS-LocalStorage #9](https://github.com/alvins82/CasaOS-LocalStorage/pull/9)).

### Changed

- Keep the CasaOS core, UI, and other component commits from `v0.4.31` while updating the LocalStorage component lock to merge commit `837e73d9383ffaa585bcf11ef1367d7b8440cfcc`.

### Verification

- Rebuilt the platform-neutral amd64, arm64, and arm/v7 installer bundle.
- Preserved SHA-256 verification for all fork-owned installer assets.

## [0.4.31] - 2026-08-14

### Added

- Publish a platform-neutral amd64, arm64, and arm/v7 bundle containing CasaOS core `v0.4.27` with host-level SMB zeroconf discovery through mDNS/DNS-SD and Windows Web Service Discovery.
- Install Avahi and wsdd opportunistically so discovery remains enabled by default where the distribution provides the packages without making installation or upgrades fail when it does not.

### Changed

- Pin CasaOS core commit `723bc2238447aee2b00e97dc15373a35f5ca7381` and tag `v0.4.27` in the component lock.
- Keep CasaOS UI `v0.4.29`, LocalStorage `v0.4.24`, and the unchanged component commits from `v0.4.30`.

### Fixed

- Configure only the mDNS and WS-Discovery firewall ports required for LAN discovery, without enabling SMB1 or legacy NetBIOS ports.

## [0.4.30] - 2026-08-13

### Added

- Publish the next platform-neutral amd64, arm64, and arm/v7 bundle with the merged-storage default-directory fix.

### Changed

- Pin CasaOS core `v0.4.26`, CasaOS UI `v0.4.29`, and CasaOS LocalStorage `v0.4.24` in the component lock.
- Keep the unchanged Gateway, UserService, MessageBus, AppManagement, CLI, and AppStore component commits from `v0.4.29`.

### Fixed

- Create missing `Documents`, `Downloads`, `Gallery`, and `Media` directories when external merged storage is created, while preserving system `AppData` behavior ([CasaOS-LocalStorage #7](https://github.com/alvins82/CasaOS-LocalStorage/pull/7)).

## [0.4.29] - 2026-08-13

### Added

- Publish a platform-neutral amd64, arm64, and arm/v7 bundle containing the latest CasaOS, UI, and LocalStorage releases.
- Add Files dialog, single-surface dashboard scrolling, corrected hidden-files icons, and storage-volume rename controls to the bundled user experience ([CasaOS #21](https://github.com/alvins82/CasaOS/pull/21); [CasaOS-UI #11](https://github.com/alvins82/CasaOS-UI/pull/11); [CasaOS-UI #12](https://github.com/alvins82/CasaOS-UI/pull/12); [CasaOS-UI #13](https://github.com/alvins82/CasaOS-UI/pull/13); [CasaOS-UI #14](https://github.com/alvins82/CasaOS-UI/pull/14)).

### Changed

- Pin CasaOS core `v0.4.26`, CasaOS UI `v0.4.29`, and CasaOS LocalStorage `v0.4.23` in the component lock.
- Keep the exact merged component commits for the release in the component metadata.

### Fixed

- Add protected storage-volume renaming and immediate filesystem-label refresh after a successful rename ([CasaOS-LocalStorage #6](https://github.com/alvins82/CasaOS-LocalStorage/pull/6)).

## [0.4.26] - 2026-08-13

### Added

- Publish a platform-neutral amd64, arm64, and arm/v7 bundle containing the merged CasaOS, UI, and LocalStorage updates.

### Changed

- Pin CasaOS core `v0.4.25`, CasaOS UI `v0.4.28`, and CasaOS LocalStorage `v0.4.22` in the component lock.
- Keep the exact component commits for CasaOS #20, CasaOS-UI #8–#10, and CasaOS-LocalStorage #5 in the release metadata.

### Fixed

- Ship in-dashboard system package updates with the backend terminal-state reconciliation fix ([CasaOS #20](https://github.com/alvins82/CasaOS/pull/20); [CasaOS-UI #10](https://github.com/alvins82/CasaOS-UI/pull/10)).
- Report accurate nested filesystem usage and disk ownership in Storage Manager ([CasaOS-LocalStorage #5](https://github.com/alvins82/CasaOS-LocalStorage/pull/5); [CasaOS-UI #9](https://github.com/alvins82/CasaOS-UI/pull/9)).
- Add the persistent widget search toggle and remove the sidebar clipping scrollbar ([CasaOS-UI #8](https://github.com/alvins82/CasaOS-UI/pull/8)).

## [0.4.25] - 2026-08-12

### Changed

- Pin CasaOS LocalStorage `v0.4.21`, which excludes system storage from merged `/DATA` branches.
- Pin CasaOS UI `v0.4.27`, which labels system storage as excluded and keeps system AppData available at `/DATA/AppData`.
- Publish a complete platform-neutral installer bundle for amd64, arm64, and arm/v7.

### Fixed

- Preserve the existing system data tree while moving `/DATA` onto external mergerfs storage.
- Keep the fork release marker and update manifest aligned so the CasaOS dashboard can discover and apply this release.

## [0.4.22] - 2026-08-12

### Changed

- Pin CasaOS UI `v0.4.26` for the qBittorrent top-level launch behavior.
