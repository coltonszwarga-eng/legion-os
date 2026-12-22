# legion-os

A small, efficient Arch Linux + Hyprland setup for a Lenovo Legion 5 (82JW: Ryzen 7 5800H, Radeon graphics, RTX 3050 Ti). Calm slate-and-sage look, keyboard-first, Claude one keypress away. It is a config layer on Arch, not a new distro.

**Status: untested.** Written in a cloud session with no Legion or Hyprland to run it on. Expect small fixes on first run, and see `docs/RISKS.md`.

## Where to start
| You want to | Read |
|---|---|
| Rehearse in a VM | `docs/VM-TEST.md` |
| Install for real next to Windows | `docs/INSTALL-DAY.md` (run `tools/windows-precheck.ps1` first) |
| Set up Claude Code | `docs/CLAUDE-CODE.md` |
| Understand the efficiency choices and measure them | `docs/EFFICIENCY.md` |

## Install (on a fresh minimal Arch)

    git clone https://github.com/coltonszwarga-eng/legion-os && cd legion-os
    ./install.sh --dry-run    # read what it will do
    ./install.sh

## Keys
| Key | Does |
|---|---|
| Super + C | Claude (claude.ai in its own window) |
| Super + Shift + C | Claude Code in a terminal |
| Super + M | Voice command: say "open terminal", "new tab", "lock the screen" |
| Super + Space | App launcher (fuzzel) |
| Super + H | Home screen (optional, `install-home`) |
| Super + Return / B / E | Terminal / browser / files |
| Super + P | Cycle power mode (eco, balanced, performance) |
| Super + L | Lock |
| Super + 1..5 | Workspaces |

## Layout
- `packages/`: what gets installed
- `config/`: Hyprland, Waybar, fuzzel, mako, foot, Quickshell home screen
- `bin/`: `power-mode`, `battery-limit`, `start-hypr`, `hw-report`, `voice-cmd`, `install-voice`, `install-home`
- `system/`: udev and modprobe files for power
- `tools/`: Windows-side checks
- `docs/`: guides

## Design rules
Simple on purpose: a clock, one search box, a short hotkey list with Claude on top. No widgets and no animation. Voice is push-to-talk only. Nothing runs in the background that does not have to.

## Windows version

`windows/setup.ps1` gives Windows 11 the same idea: tiling windows and Alt hotkeys (GlazeWM), with lighter settings.
Run it with `powershell -ExecutionPolicy Bypass -File windows\setup.ps1`. Add `-DryRun` to preview or `-Undo` to put your old settings back.
