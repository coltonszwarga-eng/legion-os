# Install day: dual boot Arch next to Windows 11 (Lenovo Legion 5, 82JW)

Status: written without access to the machine. Read all of it once before starting. If any step looks different on your screen, stop and ask.

## Before (do these a day ahead)
1. Back up anything important to a cloud drive or an external drive.
2. Run `tools/windows-precheck.ps1` in PowerShell as administrator and fix every TODO it prints.
3. **Save your BitLocker recovery key** if BitLocker is on: https://account.microsoft.com/devices/recoverykey. Changing Secure Boot can trigger a recovery prompt, so have it ready.
4. Turn off Fast Startup (Control Panel > Power Options > Choose what the power buttons do).
5. Make room: open Disk Management, right-click the C: drive, choose **Shrink Volume**, and enter about **120000** (MB, roughly 117 GB). Leave the new space **Unallocated**. Do not format it.
6. Download the Arch ISO from archlinux.org/download and verify its SHA256 against the value on that page.
7. Write it to the USB stick with Rufus (GPT partition scheme, UEFI target) or Ventoy. This erases the stick.
8. Plug the laptop into power. Close Chrome and anything else open.

## Boot the USB
1. Restart. Press **F2** (BIOS) repeatedly while the Lenovo logo shows. You may need to hold Fn.
2. Set **Secure Boot** to Disabled. Save and exit (F10).
3. Restart and press **F12** for the boot menu. Pick the USB entry that says UEFI.
4. Choose "Arch Linux install medium", press Enter. You should reach `root@archiso ~ #`.
5. Connect to Wi-Fi if needed: run `iwctl`, then `station wlan0 connect "YourWiFiName"`, then `exit`. Test with `ping -c 2 archlinux.org`.

## Install with archinstall
Run `archinstall` and choose:
- **Disk configuration: Manual partitioning.** Select the disk, find the **unallocated** space (not any Windows partition), and create two partitions in it:
  1. **1 GiB, FAT32, mount point `/boot`, flag boot/esp.** A separate boot partition means Windows' boot files are never touched.
  2. **The rest, ext4, mount point `/`.**
  Do not delete, format or resize any existing partition.
- **Bootloader:** systemd-boot.
- **Hostname** `legion`, a root password, and a user with sudo.
- **Profile:** Minimal. **Network:** NetworkManager. **Audio:** none (the setup installs it).
- Pick your timezone and region, then Install. Reboot and remove the USB when it asks.

## First boot
1. Press **F12** at startup. You will see two entries: Windows Boot Manager and Linux Boot Manager (or similar). Pick Linux.
2. Log in on the console, then connect to Wi-Fi: `nmtui`.
3. Run:

       sudo pacman -S --needed git
       git clone https://github.com/coltonszwarga-eng/legion-os && cd legion-os
       ./install.sh --dry-run
       ./install.sh

4. Add the AMD power setting (see docs/EFFICIENCY.md), reboot, and log in on tty1. Hyprland should start.
5. Run `hw-report` and keep the output. Then `install-voice` if you want voice, and the Claude Code step in docs/CLAUDE-CODE.md.
6. In the BIOS (F2 > Boot), put your preferred system first in the boot order.

## Clock fix (do once)
Windows and Linux disagree about the hardware clock, so one of them shows the wrong time. In Linux run:

    sudo timedatectl set-local-rtc 1 --adjust-system-clock

## If something goes wrong
- **Windows will not start:** press F12 and choose Windows Boot Manager. Windows' own boot files were not changed by this plan.
- **Windows asks for a BitLocker key:** enter the recovery key you saved.
- **Linux will not start:** boot the Arch USB again, mount your partitions, and ask me for the repair steps. Send me the exact message you see.
- **Anything unexpected during partitioning:** stop and ask. Nothing is lost until you confirm the install.
