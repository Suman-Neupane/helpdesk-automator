# Help Desk Automator (IT Support Script Toolkit)

## 🎯 Project Overview
This repository contains production-ready PowerShell scripts designed to automate repetitive IT administrative tasks. By implementing these scripts, an IT department can reduce ticket resolution time, eliminate human data-entry errors, and proactively monitor system health.

## 🛠️ Tech Stack & Prerequisites
* **Language:** PowerShell 5.1 / 7+
* **Environment:** Windows 10/11, Windows Server
* **Permissions:** Local Administrator or Domain Admin access required.

## 🚀 Script Features

### 1. User Onboarding & Lifecycle Management
* **File:** `1-User-Management/New-UserOnboarding.ps1`
* **What it does:** Automatically creates a new local or AD user account using parameterized inputs, generates a secure 12-character temporary password, creates a dedicated home directory, and assigns proper department groups.
* **How to run:**
  ```powershell
  .\New-UserOnboarding.ps1 -FirstName "John" -LastName "Doe" -Department "Finance"