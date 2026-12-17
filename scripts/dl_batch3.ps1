# Batch 3 (2026-12-15): rescue/wipe ISOs + portable tools + browsers for the drive.
# Each download lands in its own new folder under stage3\. Verification is logged; nothing is placed on the drive here.
$ErrorActionPreference = 'Continue'
$work  = 'C:\UtilityBeyond\work'
$stage = "$work\stage3"
$log   = "$work\batch3_dl.log"
$aria  = "$work\aria2\aria2-1.37.0-win-64bit-build1\aria2c.exe"
Remove-Item $log -ErrorAction SilentlyContinue
function Log($m) { "$((Get-Date).ToString('HH:mm:ss')) $m" | Out-File $log -Append -Encoding utf8 }

$items = @(
  @{ n='shredos';     f='shredos-2025.11_32_x86-64_v0.43.1_20261010.iso'; alg='SHA1';   h='4427ccdcb358b7e77a66629a54f6390efdbf71b4';
     u='https://github.com/PartialVolume/shredos.x86_64/releases/download/v2025.11_32_x86-64_0.43.1/shredos-2025.11_32_x86-64_v0.43.1_20261010.iso' },
  @{ n='rescuezilla'; f='rescuezilla-2.6.2-64bit.noble.iso'; alg='SHA256'; h='285db0af83213e2297490ca1cfd74ecd607c3b0a2f1d14e11a8412c0b71eea50';
     u='https://github.com/rescuezilla/rescuezilla/releases/download/2.6.2/rescuezilla-2.6.2-64bit.noble.iso' },
  @{ n='freedos';     f='FD14-LiveCD.zip'; alg='SHA256'; h='2020ff6bb681967fd6eff8f51ad2e5cd5ab4421165948cef4246e4f7fcaf6339';
     u='https://www.ibiblio.org/pub/micro/pc-stuff/freedos/files/distributions/1.4/FD14-LiveCD.zip' },
  @{ n='kaspersky';   f='krd.iso'; alg=''; h='';
     u='https://rescuedisk.s.kaspersky-labs.com/updatable/2024/krd.iso' },
  @{ n='firefox';     f='Firefox Setup 162.0.exe'; alg='SHA256'; h='d39a510cb4c0053ff75619cd7ef2a26e6eb7cea7f3b0ba1dcc441d2002431990';
     u='https://ftp.mozilla.org/pub/firefox/releases/162.0/win64/en-US/Firefox%20Setup%20162.0.exe' },
  @{ n='brave';       f='brave-v1.101.63-win32-x64.zip'; alg='SHA256'; h='55bb94b9230092714b6db6f211a4a2acc836e3f0b6789cd858b9012db0291fe7';
     u='https://github.com/brave/brave-browser/releases/download/v1.101.63/brave-v1.101.63-win32-x64.zip' },
  @{ n='chrome';      f='ChromeStandaloneSetup64.exe'; alg=''; h='';
     u='https://dl.google.com/chrome/install/ChromeStandaloneSetup64.exe' },
  @{ n='crystaldiskinfo'; f='CrystalDiskInfo9_9_5.zip'; alg=''; h='';
     u='https://downloads.sourceforge.net/project/crystaldiskinfo/9.9.5/CrystalDiskInfo9_9_5.zip' },
  @{ n='winscp';      f='WinSCP-6.7.2-Portable.zip'; alg=''; h='';
     u='https://downloads.sourceforge.net/project/winscp/WinSCP/6.7.2/WinSCP-6.7.2-Portable.zip' },
  @{ n='jetbrainsmono'; f='JetBrainsMono-2.304.zip'; alg=''; h='';
     u='https://github.com/JetBrains/JetBrainsMono/releases/download/v2.304/JetBrainsMono-2.304.zip' }
)

Log "START batch3 ($($items.Count) items)"
foreach ($it in $items) {
  $dir = "$stage\$($it.n)"
  $out = "$dir\$($it.f)"
  if (Test-Path $out) { Log "[$($it.n)] already present, re-verifying" }
  else {
    Remove-Item $dir -Recurse -Force -ErrorAction SilentlyContinue
    New-Item -ItemType Directory $dir -Force | Out-Null
    Log "[$($it.n)] downloading $($it.f)"
    & $aria --disable-ipv6=true -x 8 -s 8 -k 4M --file-allocation=none --console-log-level=error --summary-interval=0 `
            --max-tries=5 --retry-wait=5 -d $dir -o $it.f $it.u *> "$dir\_aria.log"
  }
  if (-not (Test-Path $out)) { Log "[$($it.n)] FAILED (no file) - see $dir\_aria.log"; continue }
  $len = (Get-Item $out).Length
  if ($it.alg) {
    $got = (Get-FileHash $out -Algorithm $it.alg).Hash.ToLower()
    if ($got -eq $it.h) { Log "[$($it.n)] VERIFIED OK ($($it.alg)) $len bytes" }
    else { Log "[$($it.n)] HASH MISMATCH ($($it.alg)) got $got expected $($it.h) - $len bytes" }
  } else {
    $got = (Get-FileHash $out -Algorithm SHA256).Hash.ToLower()
    Log "[$($it.n)] DOWNLOADED $len bytes, no publisher hash; SHA256=$got"
  }
}
Log "DONE"
