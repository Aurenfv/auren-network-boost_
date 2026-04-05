# AUREN NETWORK BOOST v7

Write-Host "==============================" -ForegroundColor Cyan
Write-Host "     AUREN NETWORK BOOST" -ForegroundColor Cyan
Write-Host "         by Auren" -ForegroundColor Cyan
Write-Host "==============================" -ForegroundColor Cyan

# Detect adapter
$adapter = (Get-NetAdapter | Where-Object {$_.Status -eq "Up" -and $_.HardwareInterface} | Select-Object -First 1).Name
Write-Host "Using adapter: $adapter"

# Clean
Clear-DnsClientCache

# DNS test
$dnsList = @("1.1.1.1","8.8.8.8","9.9.9.9")
$best = $dnsList[0]

foreach ($dns in $dnsList) {
    if (Test-Connection -Count 1 -ComputerName $dns -Quiet -ErrorAction SilentlyContinue) {
        $best = $dns
        break
    }
}

Write-Host "Best DNS: $best"

Set-DnsClientServerAddress -InterfaceAlias $adapter -ServerAddresses ($best,"8.8.8.8")

# TCP tweaks
netsh interface tcp set heuristics disabled
netsh interface tcp set global autotuninglevel=normal
netsh interface tcp set global rss=enabled
netsh interface tcp set global ecncapability=enabled
netsh interface tcp set global timestamps=disabled
netsh interface tcp set global congestionprovider=ctcp
netsh interface tcp set global fastopen=enabled

# Remove limits
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v NetworkThrottlingIndex /t REG_DWORD /d 4294967295 /f
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v SystemResponsiveness /t REG_DWORD /d 0 /f

# Refresh adapter
Disable-NetAdapter -Name $adapter -Confirm:$false
Start-Sleep -Seconds 2
Enable-NetAdapter -Name $adapter -Confirm:$false

Write-Host "==============================" -ForegroundColor Cyan
Write-Host "   AUREN BOOST COMPLETE" -ForegroundColor Cyan
Write-Host "==============================" -ForegroundColor Cyan
