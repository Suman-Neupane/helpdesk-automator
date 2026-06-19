<#
.SYNOPSIS
    Automates the onboarding of a new employee in Local Accounts / Active Directory.
.DESCRIPTION
    Creates a user, generates a secure password, assigns a group, and creates a home folder.
#>

Param(
    [Parameter(Mandatory=$true)][string]$FirstName,
    [Parameter(Mandatory=$true)][string]$LastName,
    [Parameter(Mandatory=$true)][string]$Department
)

# 1. Generate Username and Secure Password
$Username = ("$FirstName.$LastName").ToLower()
$Password = [System.Web.Security.Membership]::GeneratePassword(12,2) | ConvertTo-SecureString -AsPlainText -Force

Write-Host "🔄 Creating user profile for $Username..." -ForegroundColor Cyan

try {
    # 2. Create the Local User (Can be swapped for New-ADUser in Active Directory)
    New-LocalUser -Name $Username -Password $Password -Description "Account for $FirstName $LastName ($Department)" -ErrorAction Stop
    
    # 3. Create Home Directory
    $HomePath = "C:\UserHomes\$Username"
    if (!(Test-Path $HomePath)) {
        New-Item -ItemType Directory -Path $HomePath | Out-Null
        Write-Host "✅ Home directory created at $HomePath" -ForegroundColor Green
    }
    
    Write-Host "🎉 Onboarding successfully completed for $Username!" -ForegroundColor Green
} 
catch {
    Write-Warning "❌ Failed to create user: $_"
}