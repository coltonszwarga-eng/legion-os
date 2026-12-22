#!/usr/bin/env bash
# Run on a fresh minimal Arch install, as your normal user (not root).
# Usage: ./install.sh [--dry-run]
set -euo pipefail
cd "$(dirname "$0")"
DRY=0; [ "${1:-}" = "--dry-run" ] && DRY=1
run() { if [ "$DRY" = 1 ]; then echo "[dry-run] $*"; else "$@"; fi; }
pkgs() { grep -v '^\s*#' "$1" | grep -v '^\s*$'; }

[ "$(id -u)" -ne 0 ] || { echo "Run as your normal user, not root." >&2; exit 1; }
[ -f /etc/arch-release ] || { [ "$DRY" = 1 ] || { echo "This is for Arch Linux." >&2; exit 1; }; }

echo "== Packages =="
run sudo pacman -S --needed --noconfirm $(pkgs packages/base.txt)

HAS_NVIDIA=0; command -v lspci >/dev/null && lspci | grep -qi nvidia && HAS_NVIDIA=1
if [ "$HAS_NVIDIA" = 1 ]; then
  echo "== NVIDIA detected: installing driver and power rules =="
  run sudo pacman -S --needed --noconfirm $(pkgs packages/nvidia.txt)
  run sudo install -Dm644 system/nvidia-power.conf /etc/modprobe.d/nvidia-power.conf
  run sudo install -Dm644 system/80-nvidia-pm.rules /etc/udev/rules.d/80-nvidia-pm.rules
fi

echo "== Power rules =="
run sudo install -Dm644 system/99-power-profile.rules /etc/udev/rules.d/99-power-profile.rules

run sudo udevadm control --reload

echo "== Services =="
run sudo systemctl enable --now NetworkManager power-profiles-daemon fstrim.timer
if grep -q AuthenticAMD /proc/cpuinfo 2>/dev/null; then
  run sudo pacman -S --needed --noconfirm amd-ucode
  echo "AMD CPU: add 'amd_pstate=active' to your kernel command line (see docs/EFFICIENCY.md)."
fi
if grep -q GenuineIntel /proc/cpuinfo 2>/dev/null; then
  run sudo pacman -S --needed --noconfirm thermald
  run sudo systemctl enable --now thermald
fi

echo "== Config (symlinked, existing files backed up to *.bak) =="
link() { # $1 source, $2 target
  run mkdir -p "$(dirname "$2")"
  if [ -e "$2" ] && [ ! -L "$2" ]; then run mv "$2" "$2.bak"; fi
  run ln -sfn "$PWD/$1" "$2"
}
for d in hypr waybar fuzzel mako foot quickshell; do link "config/$d" "$HOME/.config/$d"; done
for b in bin/*; do link "$b" "$HOME/.local/bin/$(basename "$b")"; done

run xdg-settings set default-web-browser firefox.desktop || true  # install-chrome switches this to Chrome

echo "== Start Hyprland from tty1 (no display manager) =="
LINE='[ -z "${WAYLAND_DISPLAY:-}" ] && [ "${XDG_VTNR:-}" = 1 ] && exec start-hypr'
if [ "$DRY" = 0 ] && ! grep -qF "start-hypr" "$HOME/.bash_profile" 2>/dev/null; then
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bash_profile"
  echo "$LINE" >> "$HOME/.bash_profile"
fi

cat <<MSG

Done. Reboot, log in on tty1, and Hyprland starts.
Then run: hw-report   and keep the output.
Legion extras (optional, AUR): lenovolegionlinux for fan curves and power limits.
MSG
