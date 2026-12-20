# legion-os

A small, efficient Arch Linux + Hyprland setup for a Lenovo Legion laptop. Calm slate and sage look. It is a config layer on Arch, not a new distro.

**Status: untested.** Written in a cloud session with no Legion or Hyprland to run it on.

## Install
On a fresh minimal Arch install (`archinstall`, "minimal" profile, NetworkManager):

    git clone <this repo> legion-os && cd legion-os
    ./install.sh --dry-run    # read what it will do
    ./install.sh

## Layout
- `packages/`: what gets installed
- `config/`: Hyprland, Waybar, fuzzel (launcher), mako, foot
- `bin/`: `power-mode`, `battery-limit`, `start-hypr`, `hw-report`
- `system/`: udev and modprobe files for power
- `docs/EFFICIENCY.md`: design choices and how to measure

## Keys
Super+Return terminal, Super+Space launcher, Super+P cycle power mode, Super+L lock, Super+1..5 workspaces.

## Next
Replace fuzzel with the home-screen launcher from the mockup (Quickshell or eww).
