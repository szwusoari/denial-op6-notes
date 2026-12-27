param(
  [string]$Image = '',
  [int]$WaitSec = 3600
)
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$ws = Split-Path -Parent (Split-Path -Parent $here)
if (-not $Image) { $Image = Join-Path $ws 'out\artifacts\boot_b-perpetua-haptic1.img' }
$log = Join-Path $ws 'out\logs\autoflash.log'
New-Item -ItemType Directory -Force -Path (Join-Path $ws 'out\logs') | Out-Null
function Log($m) { $line = "$(Get-Date -Format HH:mm:ss) $m"; $line; Add-Content -Path $log -Value $line -Encoding utf8 }
Log "watcher start image=$Image"
if (-not (Test-Path $Image)) { Log "image missing"; exit 2 }
$deadline = (Get-Date).AddSeconds($WaitSec)
$found = $false
while ((Get-Date) -lt $deadline) {
  $dev = (& fastboot devices 2>&1 | Out-String).Trim()
  if ($dev -match 'fastboot') { $found = $true; Log "fastboot device: $dev"; break }
  Start-Sleep -Seconds 2
}
if (-not $found) { Log 'no fastboot device before timeout'; exit 3 }
Log "flashing $Image"
& fastboot flash boot_b $Image 2>&1 | ForEach-Object { Log $_ }
& fastboot --set-active=b 2>&1 | ForEach-Object { Log $_ }
& fastboot reboot 2>&1 | ForEach-Object { Log $_ }
Start-Sleep -Seconds 6
$wake = Join-Path $ws 'out\probes\wake.txt'
Set-Content -Path $wake -Encoding ascii -Value 'echo WAKE'
$up = $false
$sshArgs = @('-o','StrictHostKeyChecking=no','-o','UserKnownHostsFile=/dev/null','-o','ConnectTimeout=3','root@<private-ip>','uname -r')
for ($i = 0; $i -lt 80; $i++) {
  & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $ws 'tools\op6\sc.ps1') -CmdFile $wake -PumpMs 300 -PortWaitSec 2 2>&1 | Out-Null
  $r = (& wsl.exe -d DSH -- bash -c "ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=3 root@<private-ip> 'uname -r' 2>/dev/null" 2>$null | Out-String).Trim()
  if ($r -match '7\.3\.(7|10)') { $up = $true; Log "SSH up: $r"; break }
  Start-Sleep -Seconds 3
}
if (-not $up) { Log 'ssh did not come up within wait'; exit 4 }
Log 'watcher done'
