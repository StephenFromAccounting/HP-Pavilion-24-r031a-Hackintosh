# Downloads the full macOS Sequoia 15.7.9 installer from Apple and puts it on the
# VENTOY USB in 512 MB pieces, because a FAT32 USB can't hold a file over 4 GB.
#   powershell -ExecutionPolicy Bypass -File get-macos.ps1
# Safe to run again: it carries on from where it stopped. It erases nothing.
$ErrorActionPreference = 'Stop'
$url = 'https://swcdn.apple.com/content/downloads/16/08/140-85388-A_3LX3Q36I6P/zxod6nr7zkovvsml6s628z44gdbc4exa5p/InstallAssistant.pkg'
$pc = Join-Path $PSScriptRoot 'macos'
New-Item -ItemType Directory -Force $pc | Out-Null
$want = [int64](@((Invoke-WebRequest $url -Method Head -UseBasicParsing).Headers['Content-Length'])[0])
if ($want -lt 10GB) { throw 'STOPPED: Apple did not answer with the full installer. Nothing downloaded.' }
$have = [int64]((Get-ChildItem $pc -Filter 'part*' | Measure-Object Length -Sum).Sum)
$free = (Get-Item $PSScriptRoot).PSDrive.Free
if ($free + $have -lt $want + 2GB) { throw ('STOPPED: this PC needs {0:n0} GB free.' -f (($want + 2GB) / 1GB)) }
'macOS Sequoia 15.7.9 from Apple: {0:n1} GB' -f ($want / 1e9)

$size = 512MB; $count = [int][math]::Ceiling($want / $size); $list = @()
for ($i = 0; $i -lt $count; $i++) {
  $a = [int64]$i * $size; $b = [math]::Min($a + $size, $want) - 1; $len = $b - $a + 1
  $f = Join-Path $pc ('part{0:d3}' -f $i)
  for ($t = 0; $t -lt 10; $t++) {
    if ((Test-Path $f) -and (Get-Item $f).Length -eq $len) { break }
    "Downloading piece $($i + 1) of $count"
    curl.exe -L --fail -r "$a-$b" -o $f $url
  }
  if (!(Test-Path $f) -or (Get-Item $f).Length -ne $len) { throw 'STOPPED: the download was cut off. Run this again to carry on.' }
  $list += $f
}

$up = Join-Path $pc 'UnPlugged.command'
curl.exe -L --fail -o $up 'https://raw.githubusercontent.com/corpnewt/UnPlugged/master/UnPlugged.command'
if (!(Test-Path $up) -or (Get-Item $up).Length -lt 20000) { throw 'STOPPED: UnPlugged did not download. Run this again.' }
$list += $up

# go.sh joins the pieces inside macOS recovery and starts UnPlugged
$go = @(
  '#!/bin/bash'
  "want=$want"
  'src="$(cd "$(dirname "$0")" && pwd)"'
  'dst="${1:-/Volumes/macOS}"'
  'if [ ! -d "$dst" ]; then echo "STOPPED: no disk named macOS"; exit 1; fi'
  'mkdir -p "$dst/setup"'
  'echo "Joining the setup file. Please wait..."'
  'cat "$src"/part[0-9][0-9][0-9] > "$dst/setup/InstallAssistant.pkg"'
  'got=$(($(wc -c < "$dst/setup/InstallAssistant.pkg")))'
  'if [ "$got" -ne "$want" ]; then echo "STOPPED: setup file is the wrong size"; exit 1; fi'
  'cp "$src/UnPlugged.command" "$dst/setup/"'
  'cd "$dst/setup" && bash UnPlugged.command'
) -join "`n"
$gof = Join-Path $pc 'go.sh'
[IO.File]::WriteAllText($gof, $go + "`n"); $list += $gof

$v = @(Get-Volume | Where-Object { $_.FileSystemLabel -eq 'VENTOY' -and $_.DriveLetter })
if ($v.Count -ne 1) { throw 'Download done. Plug in ONE USB named VENTOY, then run this again to copy it over.' }
$dir = $v[0].DriveLetter + ':\MACSETUP'
New-Item -ItemType Directory -Force $dir | Out-Null
$todo = @($list | Where-Object { $x = Join-Path $dir (Split-Path $_ -Leaf); $_ -notlike '*part*' -or !(Test-Path $x) -or (Get-Item $x).Length -ne (Get-Item $_).Length })
$need = ($todo | ForEach-Object { (Get-Item $_).Length } | Measure-Object -Sum).Sum
if ($v[0].SizeRemaining -lt $need) { throw 'STOPPED: not enough free space on the VENTOY USB.' }
$n = 0
foreach ($f in $todo) { $n++; "Copying to USB: $n of $($todo.Count)"; Copy-Item $f $dir -Force }
foreach ($f in $list) { if ((Get-Item (Join-Path $dir (Split-Path $f -Leaf))).Length -ne (Get-Item $f).Length) { throw 'STOPPED: a file did not copy fully. Run this again.' } }
'ALL DONE. Eject the USB before you pull it out.'
