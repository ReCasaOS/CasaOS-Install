# GPU for apps

Each service of an app has a switch, **Use the GPU**. When it is on, the box gives that service your graphics card as the app's containers are created. Intel and AMD graphics, and boards such as a Raspberry Pi, need nothing installed. An NVIDIA card needs two things on the box first: its driver and the NVIDIA Container Toolkit. The box does not install the driver. It can install the toolkit for you, with a button on the dashboard. If no GPU can be used, the app starts anyway, without it, and the settings say why.

## The switch

In an app's settings, each service has **Use the GPU**.

- **On**: when the app's containers are created, the box gives the service its GPU.
- **Off, or absent**: nothing changes for the app.

The choice is stored in the app's compose file, under the service:

```yaml
x-casaos:
  gpu: true
```

It travels with the app: backup, restore, another box.

If no GPU can be used when the app starts (no card, a broken driver, the app restored on a box without a card), **the app starts anyway**, without the GPU. The line under the switch says why.

A running app is never restarted by the box because a GPU appeared. Open the app's menu and choose **Restart**.

## Choose the NVIDIA card

On a box with several NVIDIA cards, a service that uses the GPU gets all of them. Since v0.5.346 you can give it one: under **Use the GPU**, open the **NVIDIA card** list, pick the card, then click **Save and apply**. Each service of an app has its own choice. To go back, choose **All NVIDIA cards**.

The list shows when the box has more than one NVIDIA card and Docker can give each of them alone. It stays for a service that already has a card chosen, as long as the box has an NVIDIA card. A compose file that asks for NVIDIA itself (`gpus`, `runtime: nvidia`) is kept as written, and that request wins: the list does not show or, for a service with a card chosen before, shows but changes nothing. To choose a card, take that request out of the file first.

The choice is stored next to the switch, by the card's own identifier (`nvidia-smi -L` prints it), so it follows the card if its number changes:

```yaml
x-casaos:
  gpu: true
  nvidia_card: GPU-7c8d9e0f-1a2b-4c3d-9e8f-6f5e4d3c2b1a
```

If that card is not on the box when the app starts (taken out, or the app restored on another box), the app starts without an NVIDIA card. It does not take another one: choose again in the list. A box with no NVIDIA card has no list: the old choice has no effect there, and you can leave it.

## Intel and AMD

Nothing to install. The service gets `/dev/dri` and the group that owns the render node. A Raspberry Pi and similar boards work the same way, through their render node.

## NVIDIA

The box needs the NVIDIA driver, so that `nvidia-smi` answers on the box, and the NVIDIA Container Toolkit. With both in place, the service gets every NVIDIA card, the way `gpus: all` gives them, unless you [chose one](#choose-the-nvidia-card).

If Secure Boot is on, the kernel may refuse the driver until you enroll a key. Each distribution explains it: [Debian SecureBoot](https://wiki.debian.org/SecureBoot), [Ubuntu: installing NVIDIA drivers](https://ubuntu.com/server/docs/how-to/graphics/install-nvidia-drivers/).

### 1. The driver

**Debian 12 and 13.** Enable the `contrib`, `non-free` and `non-free-firmware` components in your apt sources, then:

```sh
sudo apt update
sudo apt install linux-headers-generic nvidia-driver
sudo reboot
```

On Debian 13, Debian's page lists `nvidia-kernel-dkms nvidia-driver` for the install. Debian's packaged driver does not support the newest cards (Blackwell, the RTX 50 series) and its older series are no longer maintained. Read [Debian's NvidiaGraphicsDrivers page](https://wiki.debian.org/NvidiaGraphicsDrivers) before you choose.

**Ubuntu 22.04 and 24.04.** Ubuntu's server documentation uses `ubuntu-drivers`:

```sh
sudo ubuntu-drivers list --gpgpu
sudo ubuntu-drivers install --gpgpu
sudo reboot
```

The page also installs the matching `nvidia-utils-<version>-server` package. See [Ubuntu's page](https://ubuntu.com/server/docs/how-to/graphics/install-nvidia-drivers/) for the version to use.

**Check it.** After the reboot, `nvidia-smi` must print a table with your card. If it prints an error, fix that first: nothing below works without it.

### 2. The NVIDIA Container Toolkit

Two ways: the button on the dashboard, or by hand.

**From the dashboard.** In an app's settings, under **Use the GPU**, the line `NVIDIA — the container toolkit is missing.` (or `NVIDIA — Docker is not set up for it yet.`) has an **Install** button. It is for the owner of the box. The box then:

1. checks that the driver answers (`nvidia-smi`);
2. adds NVIDIA's package source, and accepts its signing key only if the key's fingerprint is the one ReCasaOS expects;
3. installs the `nvidia-container-toolkit` package and the three packages it is made of, and nothing else;
4. waits for Docker to see the card.

**Docker is not restarted: your apps keep running.** When the window says `Done. Restart the app to use the card.`, restart the app from its menu.

It works on Debian and Ubuntu systems, on amd64 and arm64. It refuses, and says why, when:

- the driver does not answer;
- another update is running on the box, or an app is busy;
- Docker did not answer, or is too old to find the card by itself (update Docker from the dashboard first);
- the box lacks `gpg` or `curl` (install them: `sudo apt install gnupg curl`);
- the toolkit is already there.

The button installs the version NVIDIA publishes as stable that day. The box's normal package updates keep it current.

**If the installation fails.** The window shows one of these:

- `The key of NVIDIA's package source did not match the one expected. Nothing was installed.` Do not go on. Report it.
- A failure adding the package source, or downloading NVIDIA's key (no Internet, a captive portal, a wrong clock): check that the box can reach `nvidia.github.io` and that its clock is right.
- A failure installing: the log in the window says why. NVIDIA's source is removed again if nothing was installed. If the log says `dpkg was interrupted` (the box or the installation was stopped while a package was being unpacked), run `sudo dpkg --configure -a` on the box, then press **Install** again.
- `Installed, but Docker does not see the card yet.` Wait a minute and press **Install** again. If it stays, restart the box. Or restart Docker, if you accept that it stops every app for a moment.

**By hand.** Follow NVIDIA's page, [Installing the NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html), and not a copy of it: the commands and the version change. It comes down to three steps:

1. add NVIDIA's package repository;
2. install the `nvidia-container-toolkit` package;
3. configure Docker with `nvidia-ctk runtime configure --runtime=docker`, then restart Docker.

NVIDIA's [list of tested platforms](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/supported-platforms.html) names, among others, Debian 11, Ubuntu 22.04, Ubuntu 24.04 and Ubuntu 26.04. Debian 12 and 13 are not on that list. NVIDIA says releases "can work on more platforms" than it lists, so they may work, but NVIDIA does not promise it.

**Restarting Docker stops every app for a moment.** Do it when nobody uses the box. With the dashboard's button no restart is needed, because the box asks for the card in the way a running Docker can serve. If you install by hand and use `docker run --gpus` or your own compose files outside ReCasaOS, follow NVIDIA's page, which includes restarting Docker.

### 3. Check that Docker can use the card

NVIDIA's [sample workload](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/sample-workload.html) is:

```sh
sudo docker run --rm --runtime=nvidia --gpus all ubuntu nvidia-smi
```

It must print the same table as `nvidia-smi` on the box. Then turn on **Use the GPU** for your app, and restart the app if it was already running.

## What the line under the switch means

| Line | Meaning |
|---|---|
| `<card> — in use` | The container has the GPU. |
| `<card> — restart the app to use it` | The GPU is there, but the container was created before. Restart the app from its menu. It also applies when the container has an Intel or AMD GPU and a restart would add the NVIDIA card. |
| `No GPU on this box` | Only on a service that already has the switch on: on a box without a card the switch is otherwise not shown. The box sees no Intel, AMD or NVIDIA card. The app runs without it. The small display chip of a server board's remote management (its BMC, often a Matrox or an ASPEED) does not count: it cannot do an app's work. |
| `<card> — its driver is not loaded. The app runs without the GPU.` | The card is seen, its driver is not running. |
| `The chosen NVIDIA card is not on this box. The app runs without it.` | The card picked in **NVIDIA card** was taken out, or the app comes from another box. Choose another card, or **All NVIDIA cards**. |
| `<card> — Docker on this box cannot give this card alone. The app runs without it.` | Docker only offers the NVIDIA cards all together. Choose **All NVIDIA cards**. |
| `NVIDIA — its driver does not answer.` | `nvidia-smi` fails on the box. Fix the driver. An app started from now on runs without the card. One that was already running keeps it until it is restarted. |
| `NVIDIA — the container toolkit is missing.` | Press **Install** next to the line (step 2). |
| `NVIDIA — Docker is not set up for it yet.` | The toolkit is installed, but Docker does not offer the card to containers yet. Press **Install** next to the line. Or, by hand, follow the Docker configuration step of [NVIDIA's installation page](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html) for your Docker version, restart Docker, then run the check of step 3. |

## How busy the card is

If the box has an NVIDIA, AMD or Intel graphics card, the home of the dashboard shows a **Graphics card** card, next to CPU, Memory, Storage and Network. The compact tiles and the phone view do not show it. It shows:

- how busy the card is, in %: the busiest of its 3D and video parts, so a video transcode shows. When the box has one card, NVIDIA and Intel cards also show both figures, Video and 3D;
- how much of the card's own memory is in use, out of its total;
- the card's power draw in watts and its temperature, when the card reports them.

A small curve shows the load over the last 15 minutes.

Like the other cards, it can be moved or hidden from the home's layout window. Accounts that may see the box's load see it.

Load, memory and temperature are kept for 7 days in the **Statistics** window: load and memory on one chart, temperature on another.

With two graphics cards, the one dashboard card has one row per card, with the load and the memory of each. A third card is not followed.

A figure the card does not report is left out, not shown as zero. For AMD cards, the power draw is not shown and video work is not counted in the load. Intel cards show no memory and no power draw; only Arc cards show a temperature, on recent kernels.

When a card has no figures, the card says why:

| Line | Meaning |
|---|---|
| `Reserved for virtual machines` | The card is set aside for virtual machines. The box no longer sees it, so there is nothing to measure. |
| `Asleep` | The system has put the card to sleep. ReCasaOS does not wake it just to measure it. |
| `No measure available` | The card is there, but it could not be read. For NVIDIA, the driver (the one that provides `nvidia-smi`) is missing or does not answer. For AMD, the card has no driver, or an older one that does not report its load. For Intel, the card uses the newer `xe` driver (Lunar Lake, Arc B-series), which is not measured yet, or the box refused to open its counters. |

For the owner of the box, the last line of the card names the apps that have the graphics card: `Given to: Jellyfin, Immich`. With more than two apps, it shows two names and a count, and the full list when you point at the line. `No app has it` means no running app was given the card through its **Use the GPU** switch.

An app is listed when one of its running containers was given the card, that is, when **Use the GPU** is on and the app was started or restarted since. It says who has the card, not who is working on it right now: an idle app that has the card is listed too. An app whose own compose file asks for the card, with the switch off, is not listed, and neither is a program started outside ReCasaOS. The line follows the apps within two minutes.

## What the switch does not do

- It does not set up the app itself. Hardware transcoding must still be turned on inside Jellyfin, Plex, Immich and the like.
- It does not choose among Intel and AMD cards: a service that asks gets all of them. Only an NVIDIA card [can be chosen](#choose-the-nvidia-card).
- It does not install or repair a driver. The button installs the toolkit only.

## After an operating system upgrade

When you upgrade the operating system to a new version from the dashboard, the box pauses third-party package sources. NVIDIA's stays paused until you turn it back on. Until then the toolkit keeps working, but it is no longer updated.

## A card for a virtual machine

A virtual machine can have a whole graphics card to itself, for example to run CUDA or other AI work in a Linux VM with no screen. This is a different thing from **Use the GPU** above: the card goes to the machine, not to the apps.

### What reserving does

Open a virtual machine managed by the dashboard, then its **Graphics card** tab. Each card of the box has a line. **Reserve for virtual machines** hands the card over to virtual machines.

- **The apps lose the card.** From then on no app sees it. An app that asks for it starts without it, and its settings read `Kept for virtual machines`.
- **The box does not stop anything for you.** If a running app uses the card, the window lists it and the button stays blocked until you stop that app yourself.
- **The box does not restart.**
- **The box's own screen can go dark.** Reserving the card that drives the box's own screen turns that screen off. The dashboard stays reachable over the network; the confirmation says so.
- **The box remembers.** When it starts again, it tries to take the card again. If it cannot, the tab says why.

To end the reservation, press **Give back to the box** on the card's line. It is refused while a running virtual machine holds the card. Virtual machines that had the card keep it in their settings, and do not start until the card is reserved again.

A card moved to another slot is shown as moved. Give it back, then reserve it at its new place.

Then switch the card on for a virtual machine that is turned off. The machine sees it as a graphics card plugged into it. If the card has its own sound output (HDMI audio, for instance), that goes along with the card.

### What the box must have

The tab says, for each card, whether it can be given to a virtual machine, and if not, why. Two things have to be true on the box itself. If either is missing, the tab refuses the card and says so.

1. **VT-d (Intel) or AMD-Vi (AMD) is on in the BIOS.** It is sometimes called IOMMU or virtualization for I/O, and is separate from the plain virtualization switch.
2. **The kernel uses it.** Some kernels leave the IOMMU off on Intel. Ubuntu 22.04 does. On a box that boots with GRUB, as Debian and Ubuntu do by default:
   1. Add `intel_iommu=on` to the kernel's command line, in `GRUB_CMDLINE_LINUX_DEFAULT` of `/etc/default/grub`.
   2. Run `sudo update-grub`.
   3. Reboot.

   The dashboard does not write this line for you, and it reads the real state of the box rather than guess it from the version.

### A group shared with other devices

The IOMMU puts devices in groups, and a group goes to a virtual machine as a whole. When the card's group holds something else, such as a disk controller or a network card, the tab refuses it and says why.

The box does not work around this. Kernel options that force the groups apart weaken the wall between the virtual machine and the box, so the dashboard does not offer them. On some boards, a different slot puts the card in a group of its own.

### The driver goes inside the virtual machine

The box installs nothing for this. Install the card's driver inside the virtual machine, as you would on a computer of its own. For NVIDIA, check it there with `nvidia-smi`.

### What it does not do

- It does not share a card between the box and a virtual machine. A reserved card belongs to virtual machines.
- It refuses the only graphics card of a box: that card stays with the box.
- It needs a virtual machine that uses UEFI firmware. A machine that uses BIOS is refused.
- It does not connect or remove a card while the machine runs. Turn the machine off first.
- It does not take a live snapshot or pause a machine that holds a card. A snapshot of a machine that is off is still allowed.
- While a machine holds a card, all of its memory is kept for it while it runs.
- A virtual machine created outside the dashboard that holds the card is named on the card's line. The dashboard does not check that machine's own starts.
- It does not install a driver, on the box or in the machine, and it writes nothing to the box's boot configuration.
