# Copy every ISO from C:\UtilityBeyond\ISO onto the Ventoy drive (D:\) and verify sizes.
$ErrorActionPreference = 'Stop'
$src = 'C:\UtilityBeyond\ISO'
$dst = 'D:\'
$log = 'C:\UtilityBeyond\work\copy_isos.log'
Remove-Item $log -ErrorAction SilentlyContinue
function Log($m){ "$((Get-Date).ToString('HH:mm:ss')) $m" | Out-File $log -Append -Encoding utf8 }

# Safety: confirm D: really is the Ventoy partition before writing
$vol = Get-Volume -DriveLetter D
if ($vol.FileSystemLabel -ne 'Ventoy') { Log "ABORT: D: label is '$($vol.FileSystemLabel)', not 'Ventoy'"; Log "DONE"; exit 1 }

Log "START copy (target D: label=$($vol.FileSystemLabel))"
$isos = Get-ChildItem $src -Filter *.iso
foreach ($f in $isos) {
  $out = Join-Path $dst $f.Name
  Log "Copying $($f.Name) ($([math]::Round($f.Length/1GB,2)) GB) ..."
  Copy-Item $f.FullName $out -Force
  $d = Get-Item $out
  if ($d.Length -eq $f.Length) { Log "OK size match: $($f.Name)" }
  else { Log "SIZE MISMATCH: $($f.Name) src=$($f.Length) dst=$($d.Length)" }
}
Log "Free on D: {0:N2} GB" -f ((Get-Volume -DriveLetter D).SizeRemaining/1GB)
Log "DONE"
