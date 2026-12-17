# Batch 2: download many portable tools into D:\Tools. Verify Authenticode (reject tampered); AV-flagged kept as archives.
$ErrorActionPreference='Continue'
[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12
$work='C:\UtilityBeyond\work'; $stage="$work\tools2_stage"; $tools='D:\Tools'; $log="$work\tools2_dl.log"
Remove-Item $log -ErrorAction SilentlyContinue
Remove-Item $stage -Recurse -Force -ErrorAction SilentlyContinue; New-Item -ItemType Directory $stage -Force|Out-Null
function Log($m){ "$((Get-Date).ToString('HH:mm:ss')) $m" | Out-File $log -Append -Encoding utf8 }
$vol=Get-Volume -DriveLetter D; if($vol.FileSystemLabel -ne 'Ventoy'){ Log "ABORT: D: not Ventoy"; Log "DONE"; exit 1 }
function DL($u,$o){ $wc=New-Object Net.WebClient; $wc.Headers.Add('User-Agent','Mozilla/5.0 (Windows NT 10.0; Win64; x64)'); $wc.DownloadFile($u,$o) }
function Sig($e){ $s=Get-AuthenticodeSignature $e; $cn=''; if($s.SignerCertificate){$cn=($s.SignerCertificate.Subject -split ',')[0] -replace 'CN=',''}; @{St=$s.Status; Cn=$cn} }
function Place-Exe($n,$dl){ $sig=Sig $dl; if($sig.St -in @('HashMismatch','NotTrusted')){ Log "[$n] REJECTED (tampered: $($sig.St))"; return }
  $d="$tools\$n"; Remove-Item $d -Recurse -Force -ErrorAction SilentlyContinue; New-Item -ItemType Directory $d -Force|Out-Null; Copy-Item $dl $d -Force
  Log "[$n] OK $([math]::Round((Get-Item $dl).Length/1MB,1))MB | sig: $($sig.St) / $($sig.Cn)" }
function Place-Zip($n,$dl,$sigExe){ $ex="$stage\${n}_x"; Remove-Item $ex -Recurse -Force -ErrorAction SilentlyContinue
  try{ Expand-Archive $dl $ex -Force }catch{ Log "[$n] REJECTED (bad zip)"; return }
  $note=''; if($sigExe){ $t=Get-ChildItem $ex -Recurse -Filter $sigExe | Select-Object -First 1
    if($t){ $sig=Sig $t.FullName; if($sig.St -in @('HashMismatch','NotTrusted')){ Log "[$n] REJECTED ($sigExe tampered: $($sig.St))"; return }; $note="$sigExe sig: $($sig.St) / $($sig.Cn)" } else { $note="$sigExe not found (placed, official source)" } }
  else { $note='no exe (data/app files), official source' }
  $d="$tools\$n"; Remove-Item $d -Recurse -Force -ErrorAction SilentlyContinue; New-Item -ItemType Directory $d -Force|Out-Null; Copy-Item "$ex\*" $d -Recurse -Force
  Log "[$n] OK $([math]::Round((Get-Item $dl).Length/1MB,1))MB | $note" }
function Place-Archive($n,$dl){ if(-not(Test-Path $dl)){ Log "[$n] MISSING after download (AV may have quarantined) -> not placed"; return }
  $h=(Get-FileHash $dl -Algorithm SHA256).Hash; $d="$tools\$n"; Remove-Item $d -Recurse -Force -ErrorAction SilentlyContinue; New-Item -ItemType Directory $d -Force|Out-Null; Copy-Item $dl $d -Force
  Log "[$n] OK $([math]::Round((Get-Item $dl).Length/1MB,1))MB | kept as archive (AV-flagged) SHA256=$($h.Substring(0,16))..." }

Log "START batch2"
# --- signed exe tools ---
$exes=@(
 @{n='VeraCrypt';      u='https://github.com/veracrypt/VeraCrypt/releases/download/VeraCrypt_1.26.31/VeraCrypt.Portable.1.26.31.exe'; f='VeraCrypt.Portable.exe'},
 @{n='AngryIPScanner'; u='https://github.com/angryip/ipscan/releases/download/3.12.2/ipscan-3.12.2-win.exe'; f='ipscan-3.12.2-win.exe'},
 @{n='Gpg4win';        u='https://files.gpg4win.org/gpg4win-5.1.2.exe'; f='gpg4win-5.1.2.exe'},
 @{n='OOShutUp10';     u='https://dl5.oo-software.com/files/ooshutup10/OOSU10.exe'; f='OOSU10.exe'},
 @{n='TorBrowser';     u='https://dist.torproject.org/torbrowser/16.0.4/tor-browser-windows-x86_64-portable-16.0.4.exe'; f='tor-browser-portable-16.0.4.exe'},
 @{n='Git';            u='https://github.com/git-for-windows/git/releases/download/v2.56.1.windows.2/PortableGit-2.56.1.2-64-bit.7z.exe'; f='PortableGit-2.56.1.2-64-bit.7z.exe'}
)
foreach($it in $exes){ try{ $dl="$stage\$($it.f)"; Log "[$($it.n)] downloading..."; DL $it.u $dl; Place-Exe $it.n $dl }catch{ Log "[$($it.n)] ERROR: $($_.Exception.Message.Split([char]10)[0])" } }

# --- signed/zip tools ---
$zips=@(
 @{n='CyberChef';       u='https://github.com/gchq/CyberChef/releases/download/v11.7.0/CyberChef_2380912b8dc8bff57db7bee5826f03ce1ea9cbba.zip'; s=''},
 @{n='SystemInformer';  u='https://github.com/winsiderss/systeminformer/releases/download/v4.0.26241.138/systeminformer-4.0.26241.138-bin.zip'; s='SystemInformer.exe'},
 @{n='mRemoteNG';       u='https://github.com/mRemoteNG/mRemoteNG/releases/download/v1.76.20/mRemoteNG-Portable-1.76.20.24669.zip'; s='mRemoteNG.exe'},
 @{n='DBBrowserSQLite'; u='https://github.com/sqlitebrowser/sqlitebrowser/releases/download/v3.13.1/DB.Browser.for.SQLite-v3.13.1-win64.zip'; s='DB Browser for SQLite.exe'},
 @{n='WinDirStat';      u='https://github.com/windirstat/windirstat/releases/download/release/v2.9.3/WinDirStat.zip'; s='windirstat.exe'},
 @{n='WizTree';         u='https://diskanalyzer.com/files/wiztree_4_34_portable.zip'; s='WizTree64.exe'},
 @{n='BleachBit';       u='https://download.bleachbit.org/BleachBit-6.0.6-portable.zip'; s='bleachbit.exe'},
 @{n='SumatraPDF';      u='https://www.sumatrapdfreader.org/dl/rel/3.6.1/SumatraPDF-3.6.1-64.zip'; s='SumatraPDF-3.6.1-64.exe'},
 @{n='CPU-Z';           u='https://download.cpuid.com/cpu-z/cpu-z_3.02.1-en.zip'; s='cpuz_x64.exe'},
 @{n='HWMonitor';       u='https://download.cpuid.com/hwmonitor/hwmonitor_1.68.zip'; s='HWMonitor_x64.exe'},
 @{n='TreeSizeFree';    u='https://downloads.jam-software.de/treesize_free/TreeSizeFree-Portable.zip'; s='TreeSizeFree.exe'},
 @{n='TestDisk';        u='https://www.cgsecurity.org/testdisk-7.3-WIP.win64.zip'; s='testdisk_win.exe'},
 @{n='VSCode';          u='https://update.code.visualstudio.com/latest/win32-x64-archive/stable'; s='Code.exe'},
 @{n='Python';          u='https://www.python.org/ftp/python/3.14.11/python-3.14.11-embed-amd64.zip'; s='python.exe'}
)
foreach($it in $zips){ try{ $dl="$stage\$($it.n).zip"; Log "[$($it.n)] downloading..."; DL $it.u $dl; Place-Zip $it.n $dl $it.s }catch{ Log "[$($it.n)] ERROR: $($_.Exception.Message.Split([char]10)[0])" } }

# --- ExifTool (resolve current version) ---
try{ $p=(Invoke-WebRequest 'https://exiftool.org/' -UseBasicParsing -Headers @{'User-Agent'='Mozilla/5.0'}).Content
  $z=([regex]::Match($p,'exiftool-[0-9.]+_64\.zip')).Value
  if($z){ $dl="$stage\$z"; Log "[ExifTool] downloading $z"; DL "https://exiftool.org/$z" $dl; Place-Zip 'ExifTool' $dl '' } else { Log "[ExifTool] version not found on page" } }catch{ Log "[ExifTool] ERROR: $($_.Exception.Message.Split([char]10)[0])" }

# --- AV-flagged archives (NOT extracted) ---
$arch=@(
 @{n='Nmap';    u='https://nmap.org/dist/nmap-7.92-win32.zip'; f='nmap-7.92-win32.zip'},
 @{n='Hashcat'; u='https://hashcat.net/files/hashcat-8.1.0.7z'; f='hashcat-8.1.0.7z'},
 @{n='John';    u='https://www.openwall.com/john/k/john-1.9.0-jumbo-1-win64.zip'; f='john-1.9.0-jumbo-1-win64.zip'}
)
foreach($it in $arch){ try{ $dl="$stage\$($it.f)"; Log "[$($it.n)] downloading (archive)..."; DL $it.u $dl; Place-Archive $it.n $dl }catch{ Log "[$($it.n)] ERROR: $($_.Exception.Message.Split([char]10)[0])" } }

Log "Tools total: $((Get-ChildItem $tools -Directory).Count) folders"
Log "Free on D: $([math]::Round((Get-Volume -DriveLetter D).SizeRemaining/1GB,1)) GB"
Log "DONE"
