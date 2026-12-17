# Download latest Kali Live ISO, verify SHA256, copy to Ventoy drive D:.
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$name = 'kali-linux-2026.3-live-amd64.iso'
$sha  = '93a40ef53936719119824c3f0f0742ab50a045e2e082b95e382cf9f2f1f8acbb'
$url  = "https://cdimage.kali.org/current/$name"
$iso  = "C:\UtilityBeyond\ISO\$name"
$log  = 'C:\UtilityBeyond\work\kali_dl.log'
Remove-Item $log -ErrorAction SilentlyContinue
function Log($m){ "$((Get-Date).ToString('HH:mm:ss')) $m" | Out-File $log -Append -Encoding utf8 }
Log "START kali"
try { (New-Object Net.WebClient).DownloadFile($url,$iso) }
catch { Log "DOWNLOAD FAILED: $($_.Exception.Message)"; Log "DONE"; exit 1 }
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
