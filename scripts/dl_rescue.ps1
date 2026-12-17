# Download Hiren's BootCD PE, Clonezilla, Memtest86+ ; verify SHA256; copy to Ventoy D:.
$ErrorActionPreference = 'Continue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$dir  = 'C:\UtilityBeyond\ISO'
$work = 'C:\UtilityBeyond\work'
$log  = "$work\rescue_dl.log"
Remove-Item $log -ErrorAction SilentlyContinue
function Log($m){ "$((Get-Date).ToString('HH:mm:ss')) $m" | Out-File $log -Append -Encoding utf8 }

function CopyToVentoy($isoPath){
  $vol = Get-Volume -DriveLetter D
  if ($vol.FileSystemLabel -ne 'Ventoy') { Log "ABORT copy: D: not Ventoy ($($vol.FileSystemLabel))"; return }
  $name = Split-Path $isoPath -Leaf
  Copy-Item $isoPath "D:\$name" -Force
  if ((Get-Item "D:\$name").Length -eq (Get-Item $isoPath).Length) { Log "COPIED OK: $name" } else { Log "COPY SIZE MISMATCH: $name" }
}

Log "START rescue"

# 1 + 2: direct ISOs
$direct = @(
  @{ name='HBCD_PE_x64.iso';                 url='https://www.hirensbootcd.org/files/HBCD_PE_x64.iso';
     sha='16403cdecbb4450452fca4eb6e3aecd3ca5299a430bbac0c31df2e68a990e07c' },
  @{ name='clonezilla-live-3.3.5-7-amd64.iso'; url='https://downloads.sourceforge.net/project/clonezilla/clonezilla_live_stable/3.3.5-7/clonezilla-live-3.3.5-7-amd64.iso';
     sha='4e45d76586bfdfa41490141d5f416cfe8d84b9f655a572acd40001b24f123573' }
)
foreach ($it in $direct) {
  $iso = Join-Path $dir $it.name
  Log "Downloading $($it.name) ..."
  try { (New-Object Net.WebClient).DownloadFile($it.url, $iso) } catch { Log "DOWNLOAD FAILED $($it.name): $($_.Exception.Message)"; continue }
  Log "Downloaded $([math]::Round((Get-Item $iso).Length/1GB,2)) GB; hashing ..."
  $h = (Get-FileHash $iso -Algorithm SHA256).Hash
  if ($h -ne $it.sha.ToUpper()) { Log "VERIFY FAILED $($it.name): got $h"; continue }
  Log "VERIFIED OK: $($it.name)"
  CopyToVentoy $iso
}

# 3: Memtest86+ (zip -> verify zip -> extract iso)
$zip    = "$work\memtest.zip"
$zipsha = 'cdac22082bda1ad1514fe1b0c102c96acde9c7d6f19228bbddd0edf5652af88c'
Log "Downloading Memtest86+ zip ..."
try { (New-Object Net.WebClient).DownloadFile('https://www.memtest.org/download/v9.10/mt86plus_9.10_x86_64.iso.zip', $zip) } catch { Log "MEMTEST DOWNLOAD FAILED: $($_.Exception.Message)" }
if (Test-Path $zip) {
  $zh = (Get-FileHash $zip -Algorithm SHA256).Hash
  if ($zh -eq $zipsha.ToUpper()) {
    Log "VERIFIED OK: memtest zip"
    $ext = "$work\memtest_extract"; Remove-Item $ext -Recurse -Force -ErrorAction SilentlyContinue
    Expand-Archive $zip -DestinationPath $ext -Force
    $mt = Get-ChildItem $ext -Recurse -Filter *.iso | Select-Object -First 1
    if ($mt) {
      $target = Join-Path $dir $mt.Name
      Copy-Item $mt.FullName $target -Force
      Log "Extracted ISO: $($mt.Name) ($([math]::Round($mt.Length/1MB,1)) MB)"
      CopyToVentoy $target
    } else { Log "MEMTEST: no .iso inside zip" }
  } else { Log "MEMTEST VERIFY FAILED: got $zh" }
}

Log "Free on D: $([math]::Round((Get-Volume -DriveLetter D).SizeRemaining/1GB,1)) GB"
Log "DONE"
