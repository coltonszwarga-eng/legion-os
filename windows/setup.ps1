# Legion setup for Windows: hotkeys + tiling, tuned to stay light.
#
#   Install:  powershell -ExecutionPolicy Bypass -File setup.ps1
#   Preview:  powershell -ExecutionPolicy Bypass -File setup.ps1 -DryRun
#   Undo:     powershell -ExecutionPolicy Bypass -File setup.ps1 -Undo
#
# Installs one app (GlazeWM). Everything else is a config file or a per-user
# setting, and the old values are saved so -Undo can put them back.
# Works in Windows PowerShell 5.1. Keep this file plain ASCII.
param([switch]$DryRun, [switch]$Undo)

$ErrorActionPreference = 'Stop'

$dir        = Join-Path $HOME '.glzr/glazewm'
$configPath = Join-Path $dir 'config.yaml'
$keysPath   = Join-Path $dir 'keys.txt'
$backupPath = Join-Path $dir 'legion-backup.json'
$runKey     = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
$balanced   = '381b4222-f694-41f0-9685-ff5bb260df2e'

$tweaks = @(
    @{ Name = 'Window transparency off'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'; Key = 'EnableTransparency'; Value = 0; Type = 'DWord' }
    @{ Name = 'Dark apps';               Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'; Key = 'AppsUseLightTheme';  Value = 0; Type = 'DWord' }
    @{ Name = 'Dark taskbar';            Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'; Key = 'SystemUsesLightTheme'; Value = 0; Type = 'DWord' }
    @{ Name = 'Minimize animation off';  Path = 'HKCU:\Control Panel\Desktop\WindowMetrics'; Key = 'MinAnimate'; Value = '0'; Type = 'String' }
)

function Step($text) { Write-Host ''; Write-Host "== $text" -ForegroundColor Cyan }
function Ok($text)   { Write-Host "   $text" -ForegroundColor Green }
function Warn($text) { Write-Host "   $text" -ForegroundColor Yellow }

function Get-RegValue($path, $key) {
    $item = Get-ItemProperty -Path $path -Name $key -ErrorAction SilentlyContinue
    if ($null -eq $item) { return $null }
    return $item.$key
}

function Set-RegValue($path, $key, $value, $type) {
    if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
    New-ItemProperty -Path $path -Name $key -Value $value -PropertyType $type -Force | Out-Null
}

function Write-Text($path, $text) {
    [IO.File]::WriteAllText($path, $text, (New-Object Text.UTF8Encoding $false))
}

function Get-PowerPlan {
    $line = (powercfg /getactivescheme) -join ' '
    if ($line -match '[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}') { return $Matches[0].ToLower() }
    return $null
}

function Find-GlazeWM {
    $installDir = Get-RegValue 'HKLM:\SOFTWARE\glzr.io\GlazeWM' 'InstallDir'
    $candidates = @()
    if ($installDir) { $candidates += Join-Path $installDir 'glazewm.exe' }
    if ($env:ProgramFiles) { $candidates += Join-Path $env:ProgramFiles 'glzr.io/GlazeWM/glazewm.exe' }
    foreach ($c in $candidates) { if (Test-Path $c) { return $c } }
    return $null
}

function Stop-GlazeWM {
    # Ask it to exit first: that brings back windows hidden on other workspaces.
    if (-not (Get-Process glazewm -ErrorAction SilentlyContinue)) { return }
    $exe = Find-GlazeWM
    if ($exe) {
        $cli = Join-Path (Split-Path $exe) 'cli/glazewm.exe'
        if (Test-Path $cli) { & $cli command wm-exit | Out-Null; Start-Sleep -Seconds 2 }
    }
}

# ---------------------------------------------------------------- undo
if ($Undo) {
    Step 'Undoing the Legion setup'
    if (-not (Test-Path $backupPath)) { Warn 'No backup found, so there is nothing to undo.'; return }
    $backup = Get-Content $backupPath -Raw | ConvertFrom-Json
    if ($DryRun) { Warn 'Preview: would restore your old settings and stop GlazeWM.'; return }

    Stop-GlazeWM
    foreach ($t in $tweaks) {
        $old = $backup.Registry.($t.Key)
        if ($null -eq $old) { Remove-ItemProperty -Path $t.Path -Name $t.Key -ErrorAction SilentlyContinue }
        else { Set-RegValue $t.Path $t.Key $old $t.Type }
    }
    Remove-ItemProperty -Path $runKey -Name 'GlazeWM' -ErrorAction SilentlyContinue
    if ($backup.PowerPlan) { powercfg /setactive $backup.PowerPlan }
    if ($backup.OldConfig -and (Test-Path $backup.OldConfig)) { Copy-Item $backup.OldConfig $configPath -Force }
    Remove-Item $backupPath
    Ok 'Your old settings are back.'
    Ok 'To remove the app too: Settings, Apps, Installed apps, GlazeWM, Uninstall.'
    return
}

# ---------------------------------------------------------------- what is on this PC
$browser = 'chrome'
if (-not (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\chrome.exe') -and
    -not (Test-Path 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\chrome.exe')) { $browser = 'msedge' }

$terminal = 'powershell'
if (Get-Command wt -ErrorAction SilentlyContinue) { $terminal = 'wt' }

# Through PowerShell: npm installs claude as a script, which wt cannot start itself.
$claudeCode = $terminal
if (Get-Command claude -ErrorAction SilentlyContinue) {
    $claudeCode = 'powershell -NoExit -ExecutionPolicy Bypass -Command claude'
    if ($terminal -eq 'wt') { $claudeCode = "wt $claudeCode" }
}

# ---------------------------------------------------------------- config
$workspaceKeys = (1..5 | ForEach-Object {
@"
  - commands: ['focus --workspace $_']
    bindings: ['alt+$_']
  - commands: ['move --workspace $_', 'focus --workspace $_']
    bindings: ['alt+shift+$_']
"@
}) -join "`n"

$config = @"
# Written by the Legion setup script. Press Alt+Shift+R after editing.
general:
  startup_commands: []
  shutdown_commands: []
  config_reload_commands: []
  focus_follows_cursor: false
  toggle_workspace_on_refocus: false
  cursor_jump:
    enabled: false
    trigger: 'monitor_focus'
  hide_method: 'cloak'
  show_all_in_taskbar: false

gaps:
  scale_with_dpi: true
  inner_gap: '6px'
  outer_gap:
    top: '6px'
    right: '6px'
    bottom: '6px'
    left: '6px'

window_effects:
  focused_window:
    border:
      enabled: true
      color: '#8fb5a8'
  other_windows:
    border:
      enabled: true
      color: '#2a2f38'

window_behavior:
  initial_state: 'tiling'
  state_defaults:
    floating:
      centered: true
      shown_on_top: false
    fullscreen:
      maximized: false
      shown_on_top: false

workspaces:
  - name: '1'
  - name: '2'
  - name: '3'
  - name: '4'
  - name: '5'

window_rules:
  # Never tile or resize these: games, game launchers, wallpaper, the VM.
  - commands: ['ignore']
    match:
      - window_process: { regex: '^(FortniteClient|FortniteLauncher|RocketLeague|RainbowSix|GeometryDash)' }
      - window_process: { regex: '^(EpicGamesLauncher|EpicWebHelper|steam|steamwebhelper|upc|UbisoftConnect)$' }
      - window_process: { regex: '^(wallpaper32|wallpaper64|VirtualBoxVM|zebar)$' }
      - window_title: { regex: '[Pp]icture.in.[Pp]icture' }
        window_class: { regex: 'Chrome_WidgetWin_1|MozillaDialogClass' }

binding_modes:
  - name: 'resize'
    keybindings:
      - commands: ['resize --width -2%']
        bindings: ['left']
      - commands: ['resize --width +2%']
        bindings: ['right']
      - commands: ['resize --height +2%']
        bindings: ['up']
      - commands: ['resize --height -2%']
        bindings: ['down']
      - commands: ['wm-disable-binding-mode --name resize']
        bindings: ['escape', 'enter', 'alt+r']

keybindings:
  # Open things
  - commands: ['shell-exec $terminal']
    bindings: ['alt+enter']
  - commands: ['shell-exec $browser']
    bindings: ['alt+b']
  - commands: ['shell-exec $browser --app=https://claude.ai/new']
    bindings: ['alt+c']
  - commands: ['shell-exec $browser --app=https://claude.ai/code']
    bindings: ['alt+shift+c']
  - commands: ['shell-exec $claudeCode']
    bindings: ['alt+shift+enter']
  - commands: ['shell-exec $browser --app=https://claude.ai/artifact/CtpKyevVWBc2UKo856Jh8t']
    bindings: ['alt+m']
  - commands: ['shell-exec explorer']
    bindings: ['alt+e']
  - commands: ['shell-exec notepad %userprofile%\.glzr\glazewm\keys.txt']
    bindings: ['alt+k']

  # The window you are in
  - commands: ['close']
    bindings: ['alt+q']
  - commands: ['toggle-fullscreen']
    bindings: ['alt+f']
  - commands: ['toggle-floating --centered']
    bindings: ['alt+v']
  - commands: ['toggle-tiling-direction']
    bindings: ['alt+t']
  - commands: ['wm-enable-binding-mode --name resize']
    bindings: ['alt+r']

  # Move around
  - commands: ['focus --direction left']
    bindings: ['alt+left']
  - commands: ['focus --direction right']
    bindings: ['alt+right']
  - commands: ['focus --direction up']
    bindings: ['alt+up']
  - commands: ['focus --direction down']
    bindings: ['alt+down']
  - commands: ['move --direction left']
    bindings: ['alt+shift+left']
  - commands: ['move --direction right']
    bindings: ['alt+shift+right']
  - commands: ['move --direction up']
    bindings: ['alt+shift+up']
  - commands: ['move --direction down']
    bindings: ['alt+shift+down']

  # Workspaces
$workspaceKeys

  # Control
  - commands: ['wm-toggle-pause']
    bindings: ['alt+shift+g']
  - commands: ['wm-reload-config']
    bindings: ['alt+shift+r']
  - commands: ['wm-exit']
    bindings: ['alt+shift+e']
"@

$keys = @"
YOUR HOTKEYS                          (Alt+K opens this list)

OPEN
  Win, then type     Find and open anything
  Alt + Enter        Terminal
  Alt + B            Browser
  Alt + C            Claude
  Alt + Shift + C    Claude Code
  Alt + Shift + Enter    Claude Code in the terminal
  Alt + M            Voice box
  Alt + E            Files

WINDOWS
  Alt + Q            Close
  Alt + F            Fullscreen on / off
  Alt + V            Float on / off
  Alt + T            Switch side by side / stacked
  Alt + R            Resize with arrows, Esc when done
  Alt + arrows       Go to the window that way
  Alt + Shift + arrows   Move the window that way

WORKSPACES
  Alt + 1 to 5           Go to workspace
  Alt + Shift + 1 to 5   Send window to workspace

CONTROL
  Alt + Shift + G    Pause all hotkeys (again to resume)
  Alt + Shift + E    Quit tiling. Start again: Win, type GlazeWM
  Win + L            Lock
"@

# Notepad and GlazeWM both accept either line ending; keep Windows ones.
$config = ($config -replace "`r`n", "`n") -replace "`n", "`r`n"
$keys   = ($keys   -replace "`r`n", "`n") -replace "`n", "`r`n"

if ($DryRun) {
    Step 'Preview only. Nothing will be changed.'
    if (Find-GlazeWM) { Ok 'GlazeWM is already installed' } else { Ok 'Would install: GlazeWM' }
    Ok "Would write:   $configPath"
    foreach ($t in $tweaks) { Ok "Would set:     $($t.Name)" }
    Ok 'Would set:     Balanced power plan'
    Ok 'Would set:     GlazeWM starts when you sign in'
    Ok "Alt+B opens:   $browser"
    Ok "Alt+Shift+Enter: $claudeCode"
    return
}

# ---------------------------------------------------------------- install
Step 'Installing GlazeWM (tiling and hotkeys)'
$exe = Find-GlazeWM
if ($exe) { Ok 'Already installed' }
else {
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        Warn 'winget is missing. Install "App Installer" from the Microsoft Store, then run this again.'
        return
    }
    Warn 'Windows will ask for permission. Click Yes.'
    winget install --id glzr-io.glazewm --exact --source winget --silent --accept-package-agreements --accept-source-agreements
    $exe = Find-GlazeWM
    if (-not $exe) {
        Warn 'GlazeWM did not install, so nothing else was changed. Send me the text above.'
        return
    }
    Ok 'Installed'
}

Step 'Saving your current settings'
New-Item -ItemType Directory -Path $dir -Force | Out-Null
if (Test-Path $backupPath) { Ok 'Already saved from an earlier run' }
else {
    $registry = @{}
    foreach ($t in $tweaks) { $registry[$t.Key] = Get-RegValue $t.Path $t.Key }
    $oldConfig = $null
    if (Test-Path $configPath) {
        $oldConfig = "$configPath.before-legion"
        Copy-Item $configPath $oldConfig -Force
    }
    $backup = @{ Registry = $registry; PowerPlan = (Get-PowerPlan); OldConfig = $oldConfig }
    Write-Text $backupPath ($backup | ConvertTo-Json)
    Ok 'Saved'
}

Step 'Writing your hotkeys'
Write-Text $configPath $config
Write-Text $keysPath $keys
Ok $configPath

Step 'Making Windows lighter'
foreach ($t in $tweaks) { Set-RegValue $t.Path $t.Key $t.Value $t.Type; Ok $t.Name }
powercfg /setactive $balanced
if ((Get-PowerPlan) -eq $balanced) { Ok 'Balanced power plan' }
else { Warn 'Could not switch to the Balanced power plan. Everything else is fine.' }

Step 'Starting'
Set-RegValue $runKey 'GlazeWM' "`"$exe`"" 'String'
Stop-GlazeWM
# Through explorer, so it runs as you even if this window is an admin one.
Start-Process explorer.exe -ArgumentList "`"$exe`""
$running = $false
foreach ($i in 1..10) {
    Start-Sleep -Seconds 1
    if (Get-Process glazewm -ErrorAction SilentlyContinue) { $running = $true; break }
}
if ($running) { Ok 'GlazeWM is running' } else { Warn 'GlazeWM did not start. Press Win, type GlazeWM, press Enter.' }

# ---------------------------------------------------------------- advice
Step 'Worth a look'
$pc = Get-CimInstance Win32_ComputerSystem
if (-not $pc.AutomaticManagedPagefile) {
    Warn 'Your paging file is NOT on automatic. Win+R, sysdm.cpl, Advanced, Performance Settings,'
    Warn 'Advanced, Change, tick "Automatically manage", OK, restart. Games can crash without it.'
}
$startup = @(Get-CimInstance Win32_StartupCommand | Select-Object -ExpandProperty Name -Unique)
if ($startup.Count) {
    Ok 'These start with Windows. Turn off what you do not need in Settings, Apps, Startup:'
    foreach ($s in $startup) { Write-Host "     - $s" }
}

Write-Host ''
Write-Host 'Done. Press Alt+K to see your hotkeys.' -ForegroundColor Green
