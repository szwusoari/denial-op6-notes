param(
  [string]$Image = '',
  [string]$Slot = 'boot_b',
  [int]$WaitSec = 85,
  [switch]$Probe = $true,
  [string]$Workspace = ''
)
if (-not $Workspace) { $Workspace = (Resolve-Path (Join-Path (Split-Path $PSCommandPath -Parent) '..\..')).Path }
# Flash a Perpetua boot.img to the OnePlus 6 (enchilada) boot_b slot and verify.
# Prereqs: phone already in fastboot (adb/serial 'reboot bootloader'), USB driver fixed.
$ErrorActionPreference = 'Continue'
Set-Location $Workspace
if (-not $Image) { $Image = Join-Path $Workspace 'out\artifacts\boot_b-perpetua.img' }
if (-not (Test-Path $Image)) { "image not found: $Image"; exit 2 }
$dev = (& fastboot devices 2>&1 | Out-String).Trim()
"fastboot: $dev"
if ($dev -notmatch 'fastboot') { "device not in fastboot mode"; exit 3 }
"image: $Image  size: $((Get-Item $Image).Length)  sha256: $((Get-FileHash $Image -Algorithm SHA256).Hash)"
& fastboot flash $Slot $Image 2>&1 | Select-String -Pattern 'Sending|Writing|Finished|FAILED' | ForEach-Object { $_.Line }
& fastboot --set-active=b 2>&1 | Select-String -Pattern 'Setting|Finished|FAILED' | ForEach-Object { $_.Line }
& fastboot reboot 2>&1 | Select-String -Pattern 'Rebooting' | ForEach-Object { $_.Line }
"waiting $WaitSec s ..."
Start-Sleep -Seconds $WaitSec
if ($Probe) {
    $probes = Join-Path $Workspace 'out\probes'
    New-Item -ItemType Directory -Force -Path $probes | Out-Null
    $tmp = Join-Path $probes 'flash-verify-cmds.txt'
    Set-Content -Path $tmp -Encoding ascii -Value @'
systemctl is-active denial; systemctl is-active steinerd
cat /proc/asound/cards 2>/dev/null | tail -2
cat /sys/class/drm/card0-DSI-1/status 2>/dev/null
uptime
echo VERIFY_END
'@
    & powershell -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'sc.ps1') -CmdFile $tmp -PumpMs 3000 2>&1 |
      Select-String -Pattern 'active|inactive|sdm845|connected|VERIFY_END|up ' | ForEach-Object { $_.Line }
}
