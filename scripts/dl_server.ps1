# Download Windows Server evaluation ISOs (2016, 2019, 2025) from Microsoft CDNs.
# 2022 is already on the stick. Masters go to C:\UtilityBeyond\ISO; copy to E: happens later after mount-verify.
$ErrorActionPreference = 'Stop'
$aria = 'C:\UtilityBeyond\work\aria2\aria2-1.37.0-win-64bit-build1\aria2c.exe'
$dest = 'C:\UtilityBeyond\ISO'
$log  = 'C:\UtilityBeyond\work\server_dl.log'
function Log($m){ $t=(Get-Date).ToString('HH:mm:ss'); Add-Content -LiteralPath $log -Value "$t $m"; Write-Host "$t $m" }

$items = @(
  @{ name='Windows_Server_2016_eval_x64.iso'; size=6972221440;
     url='https://software-download.microsoft.com/download/pr/Windows_Server_2016_Datacenter_EVAL_en-us_14393_refresh.ISO' },
  @{ name='Windows_Server_2019_eval_x64.iso'; size=5296713728;
     url='https://software-download.microsoft.com/download/pr/17763.737.190906-2324.rs5_release_svc_refresh_SERVER_EVAL_x64FRE_en-us_1.iso' },
  @{ name='Windows_Server_2025_eval_x64.iso'; size=6014152704;
     url='https://go.microsoft.com/fwlink/?linkid=2293312&clcid=0x409&culture=en-us&country=us' }
)

Set-Content -LiteralPath $log -Value ((Get-Date).ToString('HH:mm:ss') + ' START server evals')
foreach ($it in $items) {
  $out = Join-Path $dest $it.name
  if ((Test-Path $out) -and ((Get-Item $out).Length -eq $it.size)) { Log "ALREADY OK: $($it.name)"; continue }
  Log "Downloading $($it.name) ..."
  & $aria -x8 -s8 -k1M --disable-ipv6=true --continue=true --allow-overwrite=true --auto-file-renaming=false `
      --console-log-level=warn --summary-interval=0 `
      --dir="$dest" --out="$($it.name)" "$($it.url)" 2>&1 | Out-Null
  if (-not (Test-Path $out)) { Log "FAILED (no file): $($it.name)"; continue }
  $got = (Get-Item $out).Length
  if ($got -eq $it.size) { Log ("OK: {0} ({1:N2} GB)" -f $it.name, ($got/1GB)) }
  else { Log ("SIZE MISMATCH: {0} got {1} expected {2}" -f $it.name, $got, $it.size) }
}
Log 'DONE server evals'
