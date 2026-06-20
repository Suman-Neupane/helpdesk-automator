Param(
    [Parameter(Mandatory = $true)][string]$FirstName,
    [Parameter(Mandatory = $true)][string]$LastName,
    [Parameter(Mandatory = $true)][string]$Department
)

$Username = ("$FirstName.$LastName").ToLower()

# Generate a random 12-character password using native PowerShell methods
$RandomPassword = -join ((48..57) + (65..90) + (97..122) | Get-Random -Count 12 | ForEach-Object { [char]$_ })
$Password = ConvertTo-SecureString -String $RandomPassword -AsPlainText -Force

Write-Host "--- Creating User Profile for $Username ---" -ForegroundColor Cyan

try {
    # Create the local user account
    New-LocalUser -Name $Username -Password $Password -Description "Account for $FirstName $LastName ($Department)" -ErrorAction Stop
    
    # Create a home directory path
    $HomePath = "C:\UserHomes\$Username"
    if (!(Test-Path $HomePath)) {
        New-Item -ItemType Directory -Path $HomePath | Out-Null
        Write-Host "SUCCESS: Home directory created at $HomePath" -ForegroundColor Green
    }
    
    Write-Host "SUCCESS: Onboarding completed for $Username!" -ForegroundColor Green
    Write-Host "Temporary Password is: $RandomPassword" -ForegroundColor Yellow
} 
catch {
    Write-Warning "ERROR: Failed to create user: $_"
}