# Known risks and unknowns

Nothing here has run on real hardware yet.

## Could break the install
- A package name in `packages/*.txt` may be wrong or renamed. `./install.sh --dry-run` will not catch this, but the real run stops at the first missing package and says which one.
- `nvidia-open-dkms` needs headers matching your kernel. If the build fails, install `linux-headers` for the kernel you booted.
- Quickshell may not be in the official repos. It is optional (Super+H only).

## Could look or behave wrong
- Hyprland config keys change between versions. If it prints an error banner at login, send me the text.
- The status bar power reading needs a battery that reports watts. If it shows 0, the number is unavailable, not zero.
- `power-mode` assumes one display. With an external monitor attached, refresh-rate changes may apply to both.

## Could cost battery
- The NVIDIA GPU may not sleep if something wakes it. Check with `cat /sys/bus/pci/devices/*/power/runtime_status`. Anything running with `prime-run` keeps it awake.
- Voice transcription uses the CPU for a few seconds per use.

## Dual boot
- BitLocker or Secure Boot changes can trigger a recovery-key prompt. Have the key.
- Clock mismatch between Windows and Linux, fixed in `docs/INSTALL-DAY.md`.
- Windows updates occasionally reset the boot order. Fix it from the BIOS boot menu.

## Privacy
- Voice audio stays on the laptop. If no command matches, the words you said are put into a claude.ai link and opened in a browser window you can see.
