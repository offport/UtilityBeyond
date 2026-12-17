# Download Kali Live ISO via BitTorrent (aria2), verify SHA256, copy to Ventoy drive D:.
$ErrorActionPreference = 'Continue'
$work    = 'C:\UtilityBeyond\work'
$aria    = "$work\aria2\aria2-1.37.0-win-64bit-build1\aria2c.exe"
$torrent = "$work\kali-live.torrent"
$dir     = 'C:\UtilityBeyond\ISO'
$name    = 'kali-linux-2026.3-live-amd64.iso'
$sha     = '93a40ef53936719119824c3f0f0742ab50a045e2e082b95e382cf9f2f1f8acbb'
$log     = "$work\kali_torrent.log"
$arialog = "$work\aria2_out.log"
Remove-Item $log,$arialog -ErrorAction SilentlyContinue
function Log($m){ "$((Get-Date).ToString('HH:mm:ss')) $m" | Out-File $log -Append -Encoding utf8 }

Log "START torrent download"
& $aria --seed-time=0 --dir="$dir" --allow-overwrite=true --auto-file-renaming=false `
        --console-log-level=warn --summary-interval=30 --bt-stop-timeout=1800 `
        --check-integrity=true $torrent 2>&1 | Out-File $arialog -Encoding utf8
Log "aria2 exit code: $LASTEXITCODE"

$iso = Join-Path $dir $name
if (-not (Test-Path $iso)) { Log "ISO NOT FOUND after download"; Log "DONE"; exit 1 }
$gb = [math]::Round((Get-Item $iso).Length/1GB,2)
Log "Downloaded $gb GB; hashing ..."
$h = (Get-FileHash $iso -Algorithm SHA256).Hash
if ($h -ne $sha.ToUpper()) { Log "VERIFY FAILED: expected $sha got $h"; Log "DONE"; exit 1 }
Log "VERIFIED OK: $name"

$vol = Get-Volume -DriveLetter D
if ($vol.FileSystemLabel -ne 'Ventoy') { Log "ABORT copy: D: label is '$($vol.FileSystemLabel)', not 'Ventoy'"; Log "DONE"; exit 1 }
Log "Copying to Ventoy D: ..."
Copy-Item $iso "D:\$name" -Force
if ((Get-Item "D:\$name").Length -eq (Get-Item $iso).Length) { Log "COPY OK size match" } else { Log "COPY SIZE MISMATCH" }
Log "Free on D: $([math]::Round((Get-Volume -DriveLetter D).SizeRemaining/1GB,1)) GB"
Log "DONE"
