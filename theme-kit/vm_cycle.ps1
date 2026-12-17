# Boot-test loop for the Ventoy theme: sync the theme onto the throwaway VHD, boot it in VirtualBox, screenshot.
# Touches only theme\vm\vtest.vhd and the temporary VM 'vtoy-theme-test'.
param(
  [string]$Res = '1920x1080',
  [ValidateSet('efi', 'bios')][string]$Firmware = 'efi',
  [Parameter(Mandatory)][string]$Shot,
  [int]$Downs = 0,
  [int]$Wait = 26,
  [switch]$NoSync
)
$vb = 'C:\Program Files\Oracle\VirtualBox\VBoxManage.exe'
$t = 'C:\UtilityBeyond\work\theme'
$vhd = "$t\vm\vtest.vhd"
$name = 'vtoy-theme-test'

if ((& $vb list runningvms) -match $name) { & $vb controlvm $name poweroff 2>&1 | Out-Null; Start-Sleep -Seconds 3 }

if (-not $NoSync) {
  "select vdisk file=`"$vhd`"`nattach vdisk" | Set-Content "$t\vm\dp_a.txt" -Encoding ascii
  diskpart /s "$t\vm\dp_a.txt" | Out-Null
  Start-Sleep -Seconds 3
  $d = @(Get-Disk | Where-Object { $_.BusType -eq 'File Backed Virtual' -and $_.Location -eq $vhd })
  if ($d.Count -ne 1) { 'ABORT: virtual disk not found'; exit 1 }
  $L = (Get-Partition -DiskNumber $d[0].Number -PartitionNumber 1).DriveLetter
  if (-not $L -or $L -in 'C', 'D', 'E', 'F', 'K', 'I', 'H', 'J') { "ABORT: unexpected drive letter '$L'"; exit 1 }
  Remove-Item "${L}:\ventoy\theme\multiboot\*" -Force
  Copy-Item "$t\out\*" "${L}:\ventoy\theme\multiboot\" -Force
  Copy-Item "$t\build\ventoy.json" "${L}:\ventoy\ventoy.json" -Force
  "select vdisk file=`"$vhd`"`ndetach vdisk" | Set-Content "$t\vm\dp_d.txt" -Encoding ascii
  diskpart /s "$t\vm\dp_d.txt" | Out-Null
  Start-Sleep -Seconds 2
}

& $vb modifyvm $name --firmware $Firmware 2>&1 | Out-Null
& $vb setextradata $name 'VBoxInternal2/EfiGraphicsResolution' $Res 2>&1 | Out-Null
& $vb startvm $name --type headless 2>&1 | Out-Null
Start-Sleep -Seconds $Wait
for ($i = 0; $i -lt $Downs; $i++) { & $vb controlvm $name keyboardputscancode e0 50 e0 d0 2>&1 | Out-Null; Start-Sleep -Milliseconds 110 }
if ($Downs) { Start-Sleep -Seconds 1 }
& $vb controlvm $name screenshotpng "$t\vm\$Shot" 2>&1 | Out-Null
"$Shot : $((Get-Item "$t\vm\$Shot").Length) bytes ($Firmware, requested $Res)"
