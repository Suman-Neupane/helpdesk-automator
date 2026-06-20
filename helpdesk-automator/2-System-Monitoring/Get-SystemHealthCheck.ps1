$DiskThreshold = 10 
$CriticalServices = @("Spooler", "W32Time") 

Write-Host "--- Running System Health Check ---" -ForegroundColor Cyan

Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" | ForEach-Object {
    $PercentFree = [math]::Round(($_.FreeSpace / $_.Size) * 100, 2)
    if ($PercentFree -lt $DiskThreshold) {
        Write-Host "WARNING: Drive $($_.DeviceID) is low! Free: $PercentFree %" -ForegroundColor DarkYellow
    }
    else {
        Write-Host "SUCCESS: Drive $($_.DeviceID) is healthy. Free: $PercentFree %" -ForegroundColor Green
    }
}

foreach ($Service in $CriticalServices) {
    $Status = Get-Service -Name $Service -ErrorAction SilentlyContinue
    if (-not $Status) {
        Write-Host "ERROR: Service $Service not found." -ForegroundColor Red
    }
    elseif ($Status.Status -ne "Running") {
        Write-Host "ALERT: Service $Service is stopped!" -ForegroundColor Red
    }
    else {
        Write-Host "SUCCESS: Service $Service is running." -ForegroundColor Green
    }
}