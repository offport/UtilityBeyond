$log = 'C:\UtilityBeyond\work\server_copy.log'
function Log($m){ $t=(Get-Date).ToString('HH:mm:ss'); Add-Content -LiteralPath $log -Value "$t $m"; Write-Host "$t $m" }
Set-Content -LiteralPath $log -Value ((Get-Date).ToString('HH:mm:ss') + ' START server copy')

# 1. Rename existing 2022 on E: and in the master folder for a consistent name set
foreach ($p in @('E:\SERVER_EVAL_x64FRE_en-us.iso','C:\UtilityBeyond\ISO\SERVER_EVAL_x64FRE_en-us.iso')) {
  if (Test-Path $p) {
    $new = Join-Path (Split-Path $p) 'Windows_Server_2022_eval_x64.iso'
    if (-not (Test-Path $new)) { Rename-Item -LiteralPath $p -NewName 'Windows_Server_2022_eval_x64.iso'; Log "RENAMED $p -> Windows_Server_2022_eval_x64.iso" }
    else { Log "SKIP rename (target exists): $p" }
  }
}

# 2. Copy the three new masters to E:
$files = 'Windows_Server_2016_eval_x64.iso','Windows_Server_2019_eval_x64.iso','Windows_Server_2025_eval_x64.iso'
$expect = @{ 'Windows_Server_2016_eval_x64.iso'=6972221440; 'Windows_Server_2019_eval_x64.iso'=5296713728; 'Windows_Server_2025_eval_x64.iso'=6014152704 }
& robocopy 'C:\UtilityBeyond\ISO' 'E:\' @files /J /NFL /NDL /NP /NJH /NJS | Out-Null

foreach ($f in $files) {
  $dst = "E:\$f"
  if ((Test-Path $dst) -and ((Get-Item $dst).Length -eq $expect[$f])) { Log ("COPIED OK: {0} ({1:N2} GB)" -f $f, ((Get-Item $dst).Length/1GB)) }
  else { Log "COPY PROBLEM: $f present=$(Test-Path $dst)" }
}
$free = (Get-Volume -DriveLetter E).SizeRemaining/1GB
Log ("E: free now {0:N2} GB" -f $free)
Log 'DONE server copy'