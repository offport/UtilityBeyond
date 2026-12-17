# Download Proxmox VE, Tails, GParted Live, SystemRescue; verify SHA256; copy to Ventoy D:.
$ErrorActionPreference = 'Continue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$dir = 'C:\UtilityBeyond\ISO'
$log = 'C:\UtilityBeyond\work\extras_dl.log'
Remove-Item $log -ErrorAction SilentlyContinue
function Log($m){ "$((Get-Date).ToString('HH:mm:ss')) $m" | Out-File $log -Append -Encoding utf8 }

$items = @(
  @{ name='proxmox-ve_9.3-1.iso';            url='https://download.proxmox.com/iso/proxmox-ve_9.3-1.iso';
     sha='cc4fc97b9ac3a5712ad5b665195753571923a18e11f5c2ebb113fdc29a50bd36' },
  @{ name='tails-amd64-7.19.iso';            url='https://download.tails.net/tails/stable/tails-amd64-7.19/tails-amd64-7.19.iso';
     sha='6c5dc826088a08f08bfa8515a6abda64be46e8b0ad6ffb7231eb0f016c5098d5' },
  @{ name='gparted-live-1.8.1-6-amd64.iso';  url='https://downloads.sourceforge.net/project/gparted/gparted-live-stable/1.8.1-6/gparted-live-1.8.1-6-amd64.iso';
     sha='d789c38779f0d6f7026c12f44c2c52a04f66e28a1aea7d51f3045ad1bbf28411' },
  @{ name='systemrescue-13.03-amd64.iso';    url='https://fastly-cdn.system-rescue.org/releases/13.03/systemrescue-13.03-amd64.iso';
     sha='b71b98ba6b92145524cb1a72206b9888a59861ad6fb05d127faf618ca0136891' }
)

Log "START extras"
foreach ($it in $items) {
  $iso = Join-Path $dir $it.name
  Log "Downloading $($it.name) ..."
  try { (New-Object Net.WebClient).DownloadFile($it.url, $iso) }
  catch { Log "DOWNLOAD FAILED $($it.name): $($_.Exception.Message)"; continue }
  $gb = [math]::Round((Get-Item $iso).Length/1GB,2)
  Log "Downloaded $gb GB; hashing $($it.name) ..."
  $h = (Get-FileHash $iso -Algorithm SHA256).Hash
  if ($h -ne $it.sha.ToUpper()) { Log "VERIFY FAILED $($it.name): got $h"; continue }
  Log "VERIFIED OK: $($it.name)"
  $vol = Get-Volume -DriveLetter D
  if ($vol.FileSystemLabel -ne 'Ventoy') { Log "ABORT copy: D: not Ventoy ($($vol.FileSystemLabel))"; continue }
  Copy-Item $iso "D:\$($it.name)" -Force
  if ((Get-Item "D:\$($it.name)").Length -eq (Get-Item $iso).Length) { Log "COPIED OK: $($it.name)" }
  else { Log "COPY SIZE MISMATCH: $($it.name)" }
}
Log "Free on D: $([math]::Round((Get-Volume -DriveLetter D).SizeRemaining/1GB,1)) GB"
Log "DONE"
