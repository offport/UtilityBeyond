# Download the remaining recommended bootables, verify against the publishers' checksums, copy to Ventoy D:.
$ErrorActionPreference = 'Continue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$dir = 'C:\UtilityBeyond\ISO'
$log = 'C:\UtilityBeyond\work\more_dl.log'
$ua  = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'
$sz  = 'C:\Program Files\7-Zip\7z.exe'
Remove-Item $log -ErrorAction SilentlyContinue
function Log($m){ "$((Get-Date).ToString('HH:mm:ss')) $m" | Out-File $log -Append -Encoding utf8 }

# CAINE publishes its SHA256 in a text file beside the ISO
$caineSha = ''
try { $c = (New-Object Net.WebClient); $c.Headers['User-Agent']=$ua
      $caineSha = [regex]::Match($c.DownloadString('https://www.caine-live.net/page5/caine14.0.iso.sha256.txt'),'[a-fA-F0-9]{64}').Value } catch {}

$items = @(
  @{ name='linuxmint-22.3-cinnamon-64bit.iso'; alg='SHA256'; sha='a081ab202cfda17f6924128dbd2de8b63518ac0531bcfe3f1a1b88097c459bd4';
     urls=@('https://mirrors.edge.kernel.org/linuxmint/stable/22.3/linuxmint-22.3-cinnamon-64bit.iso') },
  @{ name='Fedora-Workstation-Live-45-1.4.x86_64.iso'; alg='SHA256'; sha='68338c6bfe4f0d64151f2e47efe9f44a8855ad05b460e56b844fb3fa2c9a3beb';
     urls=@('https://download.fedoraproject.org/pub/fedora/linux/releases/45/Workstation/x86_64/iso/Fedora-Workstation-Live-45-1.4.x86_64.iso',
            'https://dl.fedoraproject.org/pub/fedora/linux/releases/45/Workstation/x86_64/iso/Fedora-Workstation-Live-45-1.4.x86_64.iso') },
  @{ name='debian-live-13.8.0-amd64-gnome.iso'; alg='SHA256'; sha='2135003cc5d324312720ab26161c1546b5e0a1a382d5e1a18bf0092bdeb7ff9c';
     urls=@('https://cdimage.debian.org/debian-cd/current-live/amd64/iso-hybrid/debian-live-13.8.0-amd64-gnome.iso') },
  @{ name='TrueNAS-27.0.0.iso'; alg='SHA256'; sha='82654bb3c0b86fd548c7e38ae4cfbdf74f3d47311c9d33c7ecac7e6d20ff6a06';
     urls=@('https://iso.sys.truenas.net/TrueNAS-27/27.0.0/TrueNAS-27.0.0.iso') },
  @{ name='OPNsense-26.7-dvd-amd64.iso.bz2'; alg='SHA256'; sha='95cafedda6d5b22ce832e249dc2309110fbee19f813ad78cf28bb3d387186bfb'; unpack='OPNsense-26.7-dvd-amd64.iso';
     urls=@('https://pkg.opnsense.org/releases/mirror/OPNsense-26.7-dvd-amd64.iso.bz2') },
  @{ name='caine14.0.iso'; alg='SHA256'; sha=$caineSha;
     urls=@('https://www.caine-live.net/Downloads/caine14.0.iso','https://cfitaly.net/caine/caine14.0.iso') },
  @{ name='blackarch-linux-slim-2023.05.01-x86_64.iso'; alg='SHA1'; sha='00949f2908e66314906dce6afc6eaad562349250';
     urls=@('https://ftp.halifax.rwth-aachen.de/blackarch/iso/blackarch-linux-slim-2023.05.01-x86_64.iso') },
  @{ name='Parrot-security-7.5_amd64.iso'; alg='SHA256'; sha='37336807e077fa709fb4d8db75ada9dce0316b64e0badb046d21e0e99c369f97';
     urls=@('https://deb.parrot.sh/parrot/iso/7.5/Parrot-security-7.5_amd64.iso') },
  @{ name='Qubes-R4.3.2-x86_64.iso'; alg='SHA256'; sha='13bc750b4635939acf68e37994c57e200e2a0035e6ad43fc917d239fdc726776';
     urls=@('https://mirrors.edge.kernel.org/qubes/iso/Qubes-R4.3.2-x86_64.iso') },
  @{ name='securityonion-2.4.211-20260407.iso'; alg='SHA256'; sha='185D8CF49CD3BFDD8876B8DDE48343DA90804B0C0EC3EADF0AD90D29C55E72B7';
     urls=@('https://download.securityonion.net/file/securityonion/securityonion-2.4.211-20260407.iso') },
  @{ name='tsurugi_linux_26.03.iso'; alg='SHA512'; sha='1284c3b4145ef2201e831350fde20a1445171be66ca34ab909cbd22eb77d5f19ec28a26275955538bddf7abb77ec5ac0c05f3383502c2ac83770150be1c31d8c';
     urls=@('https://mirrors.gandi.net/tsurugi/01.Tsurugi_Linux_%5BLAB%5D/tsurugi_linux_26.03.iso',
            'https://ftp.nluug.nl/os/Linux/distr/tsurugi/01.Tsurugi_Linux_%5bLAB%5d/tsurugi_linux_26.03.iso') }
)

Log "START more"
foreach ($it in $items) {
  $file = Join-Path $dir $it.name
  if (-not $it.sha) { Log "SKIP $($it.name): no published checksum found"; continue }
  $got = $false
  foreach ($u in $it.urls) {
    Log "Downloading $($it.name) from $(([uri]$u).Host) ..."
    try { $wc = New-Object Net.WebClient; $wc.Headers['User-Agent']=$ua; $wc.DownloadFile($u, $file); $got = $true; break }
    catch { Log "  failed: $($_.Exception.Message)" }
  }
  if (-not $got) { Log "DOWNLOAD FAILED $($it.name)"; continue }
  Log ("Downloaded {0:N2} GB; hashing ({1}) ..." -f ((Get-Item $file).Length/1GB), $it.alg)
  $h = (Get-FileHash $file -Algorithm $it.alg).Hash
  if ($h -ne $it.sha.ToUpper()) { Log "VERIFY FAILED $($it.name): got $h"; continue }
  Log "VERIFIED OK ($($it.alg)): $($it.name)"
  if ($it.unpack) {
    & $sz x $file "-o$dir" -y *> $null
    $iso = Join-Path $dir $it.unpack
    if (-not (Test-Path $iso)) { Log "UNPACK FAILED $($it.name)"; continue }
    Remove-Item $file -Force
    $file = $iso; Log "UNPACKED: $($it.unpack)"
  }
  $leaf = Split-Path $file -Leaf
  $vol = Get-Volume -DriveLetter D
  if ($vol.FileSystemLabel -ne 'Ventoy') { Log "ABORT copy: D: not Ventoy ($($vol.FileSystemLabel))"; continue }
  $need = (Get-Item $file).Length
  if ($vol.SizeRemaining -lt ($need + 300MB)) { Log ("NO SPACE on D: for {0} (needs {1:N2} GB, free {2:N2} GB); kept in ISO folder only" -f $leaf, ($need/1GB), ($vol.SizeRemaining/1GB)); continue }
  Copy-Item $file "D:\$leaf" -Force
  if ((Get-Item "D:\$leaf").Length -eq $need) { Log ("COPIED OK: {0} ({1:N2} GB)" -f $leaf, ($need/1GB)) }
  else { Log "COPY SIZE MISMATCH: $leaf" }
}
Log "Free on D: $([math]::Round((Get-Volume -DriveLetter D).SizeRemaining/1GB,1)) GB"
Log "DONE"
