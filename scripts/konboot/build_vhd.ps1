$ErrorActionPreference = 'Stop'
$src = 'C:\UtilityBeyond\work\konboot\payload\kon-bootUSB'
$buildDir = 'C:\UtilityBeyond\work\konboot\build'
$vhd = Join-Path $buildDir 'konboot.vhd'
New-Item -ItemType Directory -Force $buildDir | Out-Null
if (Test-Path $vhd) { Remove-Item $vhd -Force }

# 1) create + attach a 64 MB fixed VHD, MBR, one active primary FAT32 partition
$dp = @"
create vdisk file="$vhd" maximum=64 type=fixed
select vdisk file="$vhd"
attach vdisk
convert mbr
create partition primary
active
format fs=fat32 label=KONBOOT quick
assign
exit
"@
$f1 = Join-Path $env:TEMP 'kb_dp1.txt'
Set-Content -Path $f1 -Value $dp -Encoding ASCII
Write-Output '--- diskpart create/format ---'
diskpart /s $f1
Start-Sleep -Seconds 2

# 2) find the mounted volume by label
$vol = Get-Volume | Where-Object { $_.FileSystemLabel -eq 'KONBOOT' } | Select-Object -First 1
if (-not $vol -or -not $vol.DriveLetter) { throw 'KONBOOT volume not found after format' }
$dl = "$($vol.DriveLetter):"
Write-Output "Mounted at $dl ($($vol.FileSystemType), $([math]::Round($vol.Size/1MB)) MB)"

# 3) copy files exactly as the Kon-Boot installer does (+ konbootPLUS.img which menu.lst references)
Copy-Item "$src\EFI" "$dl\" -Recurse -Force
foreach ($x in 'grldr','konboot.img','konbootOLD.img','konbootPLUS.img','menu.lst','konexec64.exe','konexec32.exe') {
  Copy-Item "$src\USBFILES\$x" "$dl\" -Force
}
Write-Output '--- files on the volume ---'
Get-ChildItem "$dl\" -Recurse -File | ForEach-Object { '{0,10:N0}  {1}' -f $_.Length, $_.FullName.Substring(3) }

# 4) detach
$dp2 = @"
select vdisk file="$vhd"
detach vdisk
exit
"@
$f2 = Join-Path $env:TEMP 'kb_dp2.txt'
Set-Content -Path $f2 -Value $dp2 -Encoding ASCII
Write-Output '--- diskpart detach ---'
diskpart /s $f2
Write-Output ("VHD size bytes: " + (Get-Item $vhd).Length)
Write-Output 'DONE VHD BUILD'
