# legion-os

A small, efficient Arch Linux + Hyprland setup for a Lenovo Legion laptop. Calm slate and sage look. It is a config layer on Arch, not a new distro.

**Status: untested.** Written in a cloud session with no Legion or Hyprland to run it on.

## Install
On a fresh minimal Arch install (`archinstall`, "minimal" profile, NetworkManager):

    git clone https://github.com/coltonszwarga-eng/legion-os && cd legion-os
    ./install.sh --dry-run    # read what it will do
    ./install.sh

## Layout
- `packages/`: what gets installed
- `config/`: Hyprland, Waybar, fuzzel (launcher), mako, foot
- `bin/`: `power-mode`, `battery-limit`, `start-hypr`, `hw-report`
- `system/`: udev and modprobe files for power
- `docs/EFFICIENCY.md`: design choices and how to measure

## Keys
Super+C Claude (browser window), Super+Shift+C Claude Code (terminal), Super+Return terminal, Super+B browser, Super+E files, Super+Space launcher, Super+P cycle power mode, Super+L lock, Super+1..5 workspaces.

## Claude Code
Install once after the main install:

    npm config set prefix ~/.local && npm install -g @anthropic-ai/claude-code

Then Super+Shift+C opens it in a terminal. Super+C opens claude.ai in its own browser window.

## Voice
Super+M listens for up to 6 seconds (press again to stop), turns your speech into text on the laptop, and opens what you asked for: "open terminal", "open files", "lock the screen". Anything it cannot match opens Claude with your words. Install once with `install-voice`. Nothing listens in the background.

## Home screen principles
Simple on purpose: a clock, one search box, and a short list of hotkeys with Claude on top. No widgets, no animation.

## Next
Replace fuzzel with the home-screen launcher from the mockup (Quickshell or eww).
