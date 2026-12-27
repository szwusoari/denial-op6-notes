param(
  [Parameter(Mandatory=$true)][string]$CmdFile,
  [int]$PumpMs = 2500,
  [string]$Workspace = '',
  [int]$PortWaitSec = 30
)
if (-not $Workspace) { $Workspace = (Resolve-Path (Join-Path (Split-Path $PSCommandPath -Parent) '..\..')).Path }
# Runs a command file line-by-line over the USB gadget serial console exposed by
# the Perpetua kernel on the OnePlus 6 (VID 0525 / PID A4A7, usb_f_acm).
$ErrorActionPreference = 'Continue'
Set-Location $Workspace
$port = $null
for ($i = 0; $i -lt $PortWaitSec; $i++) {
    $p = Get-CimInstance Win32_PnPEntity | Where-Object { $_.DeviceID -match 'VID_0525&PID_A4A7' -and $_.Name -match 'COM\d+' } | Select-Object -First 1
    if ($p -and $p.Name -match '\((COM\d+)\)') { $port = $Matches[1]; break }
    Start-Sleep -Seconds 1
}
if (-not $port) { 'no gadget port'; exit 2 }
$sp = New-Object System.IO.Ports.SerialPort $port, 115200, 'None', 8, 'One'
$sp.ReadTimeout = 500
$sp.DtrEnable = $true
$sp.Open()
$buf = New-Object System.Text.StringBuilder
function Pump([int]$ms) {
    $sw = [Diagnostics.Stopwatch]::StartNew()
    while ($sw.Elapsed.TotalMilliseconds -lt $ms) {
        try { $c = $sp.ReadExisting(); if ($c) { [void]$buf.Append($c) } } catch [System.TimeoutException] {}
        Start-Sleep -Milliseconds 40
    }
}
Pump 800
$sp.Write("`r"); Pump 700
foreach ($line in (Get-Content $CmdFile)) {
    if ($line.Trim().Length -eq 0) { continue }
    $sp.Write($line + "`r")
    Pump $PumpMs
}
$all = $buf.ToString()
$sp.Close(); $sp.Dispose()
$all
$logDir = Join-Path $Workspace 'out\logs'
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
$all | Out-File (Join-Path $logDir 'serial-last.log') -Encoding utf8
