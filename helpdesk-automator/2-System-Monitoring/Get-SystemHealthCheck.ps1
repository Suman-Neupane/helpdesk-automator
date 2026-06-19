<#
.SYNOPSIS
    Monitors system health including disk space and critical services.
#>

$DiskThreshold = 10 # Alert if less than 10% free
$CriticalServices = @("Spooler", "W32Time") # Add service names to monitor

Write-Host "🔍 Running System Health Check..." -ForegroundColor Cyan

# 1. Check Disk Space
Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" | ForEach-Object {
    $FreeSpaceGB = [math]::Round($_.FreeSpace / 1GB, 2)
    $SizeGB = [math]::Round($_.Size / 1GB, 2)
    $PercentFree = [math]::Round(($_.FreeSpace / $_.Size) * 100, 2)
    
    if ($PercentFree -lt $DiskThreshold) {
        Write-Host "⚠️ WARNING: Drive $($_.DeviceID) is running low! Free: $PercentFree%" -ForegroundColor DarkYellow
    } else {
        Write-Host "✅ Drive $($_.DeviceID) looks good. Free: $PercentFree% ($FreeSpaceGB GB)" -ForegroundColor Green
    }
}

# 2. Check Services
foreach ($Service in $CriticalServices) {
    $Status = Get-Service -Name $Service
    if ($Status.Status -ne "Running") {
        Write-Host "🚨 ALERT: Critical Service '$Service' is stopped!" -ForegroundColor Red
    } else {
        Write-Host "✅ Service '$Service' is running smoothly." -ForegroundColor Green
    }
}