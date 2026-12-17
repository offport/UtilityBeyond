# Download Windows 10 22H2 x64 English ISO from Microsoft's official URL and hash it.
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$url = 'https://software.download.prss.microsoft.com/dbazure/Win10_22H2_English_x64v1.iso?t=35bb0306-f7f3-4496-b823-086cdf412e60&P1=1797236446&P2=602&P3=2&P4=oWgFY20BSHjbqHGX1O%2fta5cFiLa2IzytTYQ%2bd9T1lDQzIin15kFaaH7JebMrc0FqwsOpjag4wMLip2h%2fXZBl7rOiiTerSHSaR0lgMjyUgXfnsStsWABsUCqeM%2fS%2bp2iweKi29pMRcek4QyOA4%2b2pARoVRDdjVAXar1g4TjMGTvwDDdvwybkDZObDtJAlYKClyg88B55rfvtO8fan%2b79Uoc7Sh3ymu1gU69xLYPkctvknRL2Y8M9zoc0FsJD8%2bKgFcE1MR5eHoF1GSbUTrqKcp1LwsGnO78a6hOviBTcneBRfDDNyp6%2fQZ0sYg1jQYP53p%2f7C0WqYViKJu2GoR6y6OQ%3d%3d'
$out = 'C:\UtilityBeyond\ISO\Win10_22H2_English_x64.iso'
$log = 'C:\UtilityBeyond\work\win10_dl.log'
Remove-Item $log -ErrorAction SilentlyContinue
function Log($m){ "$((Get-Date).ToString('HH:mm:ss')) $m" | Out-File $log -Append -Encoding utf8 }
Log "START win10"
try { (New-Object Net.WebClient).DownloadFile($url,$out) }
catch { Log "DOWNLOAD FAILED: $($_.Exception.Message)"; Log "DONE"; exit 1 }
$gb = [math]::Round((Get-Item $out).Length/1GB,2)
Log "Downloaded $gb GB; hashing ..."
$h = (Get-FileHash $out -Algorithm SHA256).Hash
Log "SHA256 $h"
Log "DONE"
