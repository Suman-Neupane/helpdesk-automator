<#
.SYNOPSIS
    Automates local directory backups, compresses them to ZIP, and cleans up old backups.
.DESCRIPTION
    Creates a timestamped ZIP archive of a source folder, moves it to a backup destination,
    and automatically deletes backups older than 30 days to preserve disk space.
#>

Param(
    [Parameter(Mandatory=$true)][string]$SourcePath,
    [Parameter(Mandatory=$true)][string]$BackupDestination,
    [int]$RetentionDays = 30
)

# 1. Create unique timestamped filename
$Date = Get-Date -Format "yyyy-MM-dd_HHmm"
$ArchiveName = "Backup_$Date.zip"
$FullDestinationPath = Join-Path -Path $BackupDestination -ChildPath $ArchiveName

Write-Host "📦 Starting backup of $SourcePath..." -ForegroundColor Cyan

try {
    # Ensure backup directory exists
    if (!(Test-Path $BackupDestination)) {
        New-Item -ItemType Directory -Path $BackupDestination | Out-Null
    }

    # 2. Compress and Backup files
    Compress-Archive -Path $SourcePath -DestinationPath $FullDestinationPath -Force -ErrorAction Stop
    Write-Host "✅ Backup successfully created at: $FullDestinationPath" -ForegroundColor Green

    # 3. Retention Policy: Clean up backups older than X days
    Write-Host "🧹 Checking for expired backups older than $RetentionDays days..." -ForegroundColor Cyan
    $ExpiredDate = (Get-Date).AddDays(-$RetentionDays)
    
    Get-ChildItem -Path $BackupDestination -Filter "Backup_*.zip" | Where-Object { $_.LastWriteTime -lt $ExpiredDate } | ForEach-Object {
        Remove-Item $_.FullName -Force
        Write-Host "🗑️ Deleted old backup file: $($_.Name)" -ForegroundColor DarkYellow
    }
}
catch {
    Write-Warning "❌ Backup failed: $_"
}