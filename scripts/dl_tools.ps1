# Build D:\Tools : download portable tools, verify Authenticode signature (+SHA256 where available), place verified ones only.
$ErrorActionPreference = 'Continue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$work  = 'C:\UtilityBeyond\work'
$stage = "$work\tools_stage"
$log   = "$work\tools_dl.log"
Remove-Item $log -ErrorAction SilentlyContinue
Remove-Item $stage -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory $stage -Force | Out-Null
function Log($m){ "$((Get-Date).ToString('HH:mm:ss')) $m" | Out-File $log -Append -Encoding utf8 }

# Safety: D: must be the Ventoy partition
$vol = Get-Volume -DriveLetter D
if ($vol.FileSystemLabel -ne 'Ventoy') { Log "ABORT: D: label '$($vol.FileSystemLabel)' not 'Ventoy'"; Log "DONE"; exit 1 }
$tools = 'D:\Tools'; New-Item -ItemType Directory $tools -Force | Out-Null
Log "START tools -> $tools"

function Get-File($url,$out){
  $wc = New-Object Net.WebClient
  $wc.Headers.Add('User-Agent','Mozilla/5.0 (Windows NT 10.0; Win64; x64)')
  $wc.DownloadFile($url,$out)
}
function Check-Sig($exe){
  $s = Get-AuthenticodeSignature $exe
  $cn = ''
  if ($s.SignerCertificate) { $cn = ($s.SignerCertificate.Subject -split ',')[0] -replace 'CN=','' }
  [pscustomobject]@{ Status=$s.Status; Signer=$cn }
}

# name; url; kind(exe/zip); exe=signature-check target (filename to find); digest=optional sha256 source url
$items = @(
 @{ n='Sysinternals';    u='https://download.sysinternals.com/files/SysinternalsSuite.zip'; k='zip'; exe='procexp64.exe' },
 @{ n='7-Zip';           u='https://www.7-zip.org/a/7z2606-x64.exe';                         k='exe'; exe='7z2606-x64.exe' },
 @{ n='NotepadPP';       u='https://github.com/notepad-plus-plus/notepad-plus-plus/releases/download/v8.9.9.1/npp.8.9.9.1.portable.x64.zip'; k='zip'; exe='notepad++.exe' },
 @{ n='PuTTY';           u='https://the.earth.li/~sgtatham/putty/latest/w64/putty.zip';      k='zip'; exe='putty.exe' },
 @{ n='WinSCP';          u='https://sourceforge.net/projects/winscp/files/WinSCP/6.7.2/WinSCP-6.7.2-Portable.zip/download'; k='zip'; exe='WinSCP.exe' },
 @{ n='KeePassXC';       u='https://github.com/keepassxreboot/keepassxc/releases/download/2.8.0/KeePassXC-2.8.0-x64.zip'; k='zip'; exe='KeePassXC.exe'; digest='https://github.com/keepassxreboot/keepassxc/releases/download/2.8.0/KeePassXC-2.8.0-x64.zip.DIGEST' },
 @{ n='Rufus';           u='https://github.com/pbatard/rufus/releases/download/v4.16/rufus-4.16p.exe'; k='exe'; exe='rufus-4.16p.exe' },
 @{ n='Everything';      u='https://www.voidtools.com/Everything-1.4.1.1032.x64.zip';        k='zip'; exe='Everything.exe' },
 @{ n='CrystalDiskInfo'; u='https://sourceforge.net/projects/crystaldiskinfo/files/9.9.5/CrystalDiskInfo9_9_5.zip/download'; k='zip'; exe='DiskInfo64.exe' },
 @{ n='Wireshark';       u='https://www.wireshark.org/download/win64/Wireshark-4.4.20-x64.exe'; k='exe'; exe='Wireshark-4.4.20-x64.exe' },
 @{ n='Emsisoft';        u='https://dl.emsisoft.com/EmsisoftEmergencyKit.exe';               k='exe'; exe='EmsisoftEmergencyKit.exe' }
)

foreach ($it in $items) {
  try {
    $dl = Join-Path $stage ([IO.Path]::GetFileName(($it.u -replace '/download$','')))
    if ($it.k -eq 'exe') { $dl = Join-Path $stage $it.exe }
    Log "[$($it.n)] downloading ..."
    Get-File $it.u $dl
    $sz = [math]::Round((Get-Item $dl).Length/1MB,1)

    if ($it.k -eq 'exe') {
      $sig = Check-Sig $dl
      if ($sig.Status -eq 'Valid') {
        New-Item -ItemType Directory "$tools\$($it.n)" -Force | Out-Null
        Copy-Item $dl "$tools\$($it.n)\" -Force
        Log "[$($it.n)] OK ${sz}MB | signed: $($sig.Signer) [$($sig.Status)] -> placed"
      } else { Log "[$($it.n)] REJECTED ${sz}MB | signature $($sig.Status) ($($sig.Signer)) -> NOT placed" }
    }
    else {
      # optional sha256 via digest
      if ($it.digest) {
        try { $d=(New-Object Net.WebClient).DownloadString($it.digest); $exp=([regex]::Match($d,'[a-fA-F0-9]{64}')).Value
              $act=(Get-FileHash $dl -Algorithm SHA256).Hash
              if ($exp -and $act -eq $exp.ToUpper()) { Log "[$($it.n)] SHA256 OK" } else { Log "[$($it.n)] SHA256 MISMATCH exp=$exp act=$act -> NOT placed"; continue } } catch { Log "[$($it.n)] digest fetch failed (continuing to sig check)" }
      }
      $ex = Join-Path $stage "$($it.n)_x"; Remove-Item $ex -Recurse -Force -ErrorAction SilentlyContinue
      Expand-Archive $dl -DestinationPath $ex -Force
      $tgt = Get-ChildItem $ex -Recurse -Filter $it.exe | Select-Object -First 1
      if (-not $tgt) { Log "[$($it.n)] REJECTED | $($it.exe) not found in archive -> NOT placed"; continue }
      $sig = Check-Sig $tgt.FullName
      if ($sig.Status -eq 'Valid') {
        $dest = "$tools\$($it.n)"; Remove-Item $dest -Recurse -Force -ErrorAction SilentlyContinue; New-Item -ItemType Directory $dest -Force | Out-Null
        Copy-Item "$ex\*" $dest -Recurse -Force
        Log "[$($it.n)] OK ${sz}MB | $($it.exe) signed: $($sig.Signer) [$($sig.Status)] -> placed"
      } else { Log "[$($it.n)] REJECTED ${sz}MB | $($it.exe) signature $($sig.Status) ($($sig.Signer)) -> NOT placed" }
    }
  } catch { Log "[$($it.n)] ERROR: $($_.Exception.Message.Split([char]10)[0])" }
}

# Ventoy: copy the already-verified GitHub build from scratch
try {
  $vsrc = "$work\ventoy\ventoy-1.1.19"
  if (Test-Path $vsrc) { $vd="$tools\Ventoy"; Remove-Item $vd -Recurse -Force -ErrorAction SilentlyContinue; New-Item -ItemType Directory $vd -Force | Out-Null; Copy-Item "$vsrc\*" $vd -Recurse -Force; Log "[Ventoy] copied verified v1.1.19 build -> placed" }
} catch { Log "[Ventoy] copy error: $($_.Exception.Message)" }

Log "Tools present: $((Get-ChildItem $tools -Directory).Count) folders"
Log "Free on D: $([math]::Round((Get-Volume -DriveLetter D).SizeRemaining/1GB,1)) GB"
Log "DONE"
