# Testing in a VM

A VM checks that the install works. It cannot show battery use or GPU sleep.

1. Install Arch with `archinstall` (minimal profile, NetworkManager, a sudo user).
2. Log in, then:
       sudo pacman -S --needed git
       git clone https://github.com/coltonszwarga-eng/legion-os && cd legion-os
       ./install.sh --dry-run
       ./install.sh
3. Reboot, log in on tty1. Hyprland should start. In a VM it may not (weak 3D support). If it does not, run `Hyprland` by hand and send me the last lines of the error.
4. Things to check, and write down what fails:
   - Super+Return opens a terminal, Super+Space opens the launcher.
   - The bar shows workspaces, clock, power mode.
   - Super+P cycles the mode without errors.
   - `hw-report` runs.

## If Hyprland shows a black screen in the VM
1. Switch to another console (Ctrl+Alt+F2), log in, and run `HYPR_SOFTWARE=1 start-hypr`.
2. If it still fails, run `Hyprland 2>&1 | tail -30` and send me the output.
3. A VM with no working 3D may never run Hyprland. That is expected and not a problem with the setup.
