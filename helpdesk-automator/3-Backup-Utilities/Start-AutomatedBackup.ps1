Param(
    [Parameter(Mandatory = $true)][string]$SourcePath,
    [Parameter(Mandatory = $true)][string]$BackupDestination,
    [int]$RetentionDays = 30
)

# 1. Generate a unique filename using the current date and time
$Date = Get-Date -Format "yyyy-MM-dd_HHmm"
$ArchiveName = "Backup_$Date.zip"
$FullDestinationPath = Join-Path -Path $BackupDestination -ChildPath $ArchiveName

Write-Host "--- Starting Backup of $SourcePath ---" -ForegroundColor Cyan

try {
    # 2. Create the backup destination folder if it doesn't exist yet
    if (!(Test-Path $BackupDestination)) {
        New-Item -ItemType Directory -Path $BackupDestination | Out-Null
    }

    # 3. Compress the source folder into a ZIP archive
    Compress-Archive -Path $SourcePath -DestinationPath $FullDestinationPath -Force -ErrorAction Stop
    Write-Host "SUCCESS: Backup created at: $FullDestinationPath" -ForegroundColor Green

    # 4. Retention Policy: Scan and delete files older than X days
    Write-Host "--- Checking for expired backups older than $RetentionDays days ---" -ForegroundColor Cyan
    $ExpiredDate = (Get-Date).AddDays(-$RetentionDays)
    
    Get-ChildItem -Path $BackupDestination -Filter "Backup_*.zip" | Where-Object { $_.LastWriteTime -lt $ExpiredDate } | ForEach-Object {
        Remove-Item $_.FullName -Force
        Write-Host "DELETED: Old backup file: $($_.Name)" -ForegroundColor DarkYellow
    }
}
catch {
    Write-Warning "ERROR: Backup failed: $_"
}