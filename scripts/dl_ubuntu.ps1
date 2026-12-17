# Download latest Ubuntu desktop + server ISOs into C:\UtilityBeyond\ISO and verify SHA256.
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$dest = 'C:\UtilityBeyond\ISO'
$log  = 'C:\UtilityBeyond\work\ubuntu_dl.log'
function Log($m){ "$((Get-Date).ToString('HH:mm:ss')) $m" | Out-File $log -Append -Encoding utf8; $m }
Remove-Item $log -ErrorAction SilentlyContinue
$items = @(
  @{ name='ubuntu-26.10-desktop-amd64.iso';     sha='19efc38dde60055b192526bfbba075ac1da23992f1b006ddd41cbd30db0d9b0c' },
  @{ name='ubuntu-26.10-live-server-amd64.iso'; sha='c8e9d797f718404bdb1e282f8466fe6f5f2e9f03c814bdf11b31326d45200929' }
)
Log "START"
foreach ($it in $items) {
  $url = "https://releases.ubuntu.com/26.10/$($it.name)"
  $out = Join-Path $dest $it.name
  Log "Downloading $($it.name) ..."
  try { Start-BitsTransfer -Source $url -Destination $out -Description $it.name }
  catch { Log "BITS failed ($($_.Exception.Message)); falling back to WebClient"; (New-Object Net.WebClient).DownloadFile($url,$out) }
  $gb = [math]::Round((Get-Item $out).Length/1GB,2)
  Log "Downloaded $gb GB; hashing $($it.name) ..."
  $h = (Get-FileHash $out -Algorithm SHA256).Hash
  if ($h -eq $it.sha.ToUpper()) { Log "VERIFIED OK: $($it.name)" }
  else { Log "VERIFY FAILED: $($it.name) expected $($it.sha) got $h" }
}
Log "DONE"
