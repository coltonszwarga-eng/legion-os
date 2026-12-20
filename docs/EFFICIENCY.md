# Efficiency notes

Status: written without access to a Legion, so nothing here is measured. Treat every number as a to-do.

## What the setup does
- No display manager, no blur, no shadows, no animations, solid-colour wallpaper.
- Compositor runs on the integrated GPU (`bin/start-hypr`), so the NVIDIA GPU can sleep.
- Power profile follows AC (udev rule). Screen drops to 60 Hz in eco mode (`bin/power-mode`).
- Dim at 2 min, lock at 5 min, screen off at 5.5 min, suspend at 15 min.
- Waybar polls: clock 60 s, battery 30 s. Everything else is event-driven.
- No Electron apps in the package list.
- Voice is push-to-talk (Super+M). The microphone and speech model run only for a few seconds per use; nothing listens at idle. Measure the CPU spike with `powertop` before relying on it on battery.

## Your machine
Legion 5 15ACH6 (82JW): Ryzen 7 5800H, Radeon Vega graphics (runs the desktop), RTX 3050 Ti (sleeps until used). Run a game or app on the NVIDIA GPU with `prime-run <command>`.

- **AMD power:** add `amd_pstate=active` to the kernel command line (with systemd-boot, edit the `options` line in `/boot/loader/entries/*.conf` and reboot; with GRUB, `GRUB_CMDLINE_LINUX_DEFAULT` in `/etc/default/grub` then `sudo grub-mkconfig -o /boot/grub/grub.cfg`) (needs kernel 6.3+ and a BIOS that exposes CPPC). Then `powerprofilesctl` also changes CPU energy preference. Check with `cat /sys/devices/system/cpu/amd_pstate/status`.
- **MUX:** I believe this generation has none, so hybrid is always on. Unconfirmed, so check the BIOS.

## Legion gotchas
1. **MUX switch.** Many Legions can run in dGPU-only mode. In that mode the integrated GPU is off and the NVIDIA GPU never sleeps, so battery life is poor. Set the BIOS (or Lenovo Vantage on Windows) to Hybrid.
2. **Battery limit.** `bin/battery-limit on` caps charging if your model exposes `conservation_mode`.
3. **Fans and power limits.** Handled by the Lenovo EC. `lenovolegionlinux` (AUR) can change them. Not installed by default.

## How to measure (do this before and after each change)
1. Unplug, set brightness to 30%, close everything, wait 2 minutes.
2. `cat /sys/class/power_supply/BAT*/power_now` (microwatts), or read the W figure in the bar.
3. `sudo powertop` for wake-ups and device power. `cat /sys/bus/pci/devices/*/power/runtime_status` shows whether the NVIDIA GPU is `suspended`.
4. Write results here.

Battery health (Windows report, 2026-12-20): 53,870 mWh full charge vs 60,000 mWh design, about 90%.

| Setup | Idle draw (W) | NVIDIA GPU | Notes |
|---|---|---|---|
| Windows 11, same brightness | | | baseline |
| This setup, eco | | | |
| This setup, balanced | | | |
