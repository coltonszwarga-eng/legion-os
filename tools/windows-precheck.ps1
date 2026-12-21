# Run in PowerShell as Administrator (right-click PowerShell, "Run as administrator").
# Read-only: it changes nothing. It checks what matters before a dual-boot install.
function Show($state, $label, $msg) { Write-Host ("[{0}] {1}: {2}" -f $state, $label, $msg) }

$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) { Show "WARN" "Administrator" "Not running as administrator. Some checks may be wrong. Reopen PowerShell as administrator." }

# Firmware and Secure Boot
try {
  $sb = Confirm-SecureBootUEFI
  if ($sb) { Show "TODO" "Secure Boot" "ON. Turn it off in the BIOS before booting the Arch USB (see docs/INSTALL-DAY.md)." }
  else     { Show "OK"   "Secure Boot" "OFF." }
} catch { Show "WARN" "Secure Boot" "Could not read it. This PC may not be using UEFI." }

# Disk layout
$boot = Get-Disk | Where-Object { $_.IsBoot }
if ($boot.PartitionStyle -eq "GPT") { Show "OK" "Disk layout" "GPT (needed for UEFI dual boot)." }
else { Show "STOP" "Disk layout" "Boot disk is $($boot.PartitionStyle). Ask me before going further." }

# BitLocker
$bl = (manage-bde -status C: 2>&1 | Out-String)
if ($bl -match "Protection On")  { Show "TODO" "BitLocker" "ON. Save your recovery key first: https://account.microsoft.com/devices/recoverykey" }
elseif ($bl -match "Protection Off") { Show "OK" "BitLocker" "Protection is off." }
else { Show "WARN" "BitLocker" "Could not tell. Open Settings > Privacy & security > Device encryption and check." }

# Fast Startup
$fs = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power" -ErrorAction SilentlyContinue).HiberbootEnabled
if ($fs -eq 1) { Show "TODO" "Fast Startup" "ON. Turn it off: Control Panel > Power Options > Choose what the power buttons do." }
else { Show "OK" "Fast Startup" "Off." }

# Free space
$free = [math]::Round((Get-PSDrive C).Free / 1GB)
if ($free -ge 150) { Show "OK" "Free space on C:" "$free GB free." }
else { Show "TODO" "Free space on C:" "$free GB free. Free up space until you can give Linux about 100 GB." }

# Power
$pc = Get-CimInstance Win32_ComputerSystem
Write-Host ""
Write-Host ("Machine: {0} {1}" -f $pc.Manufacturer, $pc.Model)
Write-Host "Next: back up anything important, then follow docs/INSTALL-DAY.md"
