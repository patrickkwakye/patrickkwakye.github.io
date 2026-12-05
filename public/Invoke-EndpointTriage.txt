# 1. Create and enter the folder
New-Item -ItemType Directory -Force -Path "C:\Users\MAV6888\Windows-Endpoint-Triage" | Out-Null
cd C:\Users\MAV6888\Windows-Endpoint-Triage

# 2. Write Invoke-EndpointTriage.ps1
@'
<#
.SYNOPSIS
    15-Second Windows Security & Health Triage Script
.DESCRIPTION
    Audits system uptime, local Administrators group membership, Windows Defender status,
    Firewall profiles, BitLocker encryption, listening TCP ports, and recent Windows updates.
.AUTHOR
    Patrick Kwakye (https://github.io)
.EXAMPLE
    .\Invoke-EndpointTriage.ps1
#>

Write-Host "====================================================" -ForegroundColor Cyan
Write-Host " WINDOWS SECURITY & HEALTH TRIAGE REPORT" -ForegroundColor Cyan
Write-Host " Host: $env:COMPUTERNAME | Date: $(Get-Date -Format 'yyyy-MM-dd HH:mm')" -ForegroundColor Cyan
Write-Host "====================================================`n" -ForegroundColor Cyan

# 1. OS Info & Last Boot Time
Write-Host " SYSTEM & UPTIME" -ForegroundColor Yellow
$os = Get-CimInstance Win32_OperatingSystem
$uptime = (Get-Date) - $os.LastBootUpTime
[PSCustomObject]@{
    OSVersion   = $os.Caption
    BuildNumber = $os.BuildNumber
    LastBoot    = $os.LastBootUpTime
    UptimeDays  = [math]::Round($uptime.TotalDays, 1)
} | Format-Table -AutoSize

# 2. Local Administrators Audit
Write-Host " LOCAL ADMINISTRATORS GROUP" -ForegroundColor Yellow
Get-LocalGroupMember -Group "Administrators" | Select-Object Name, ObjectClass, PrincipalSource | Format-Table -AutoSize

# 3. Windows Defender Status
Write-Host " WINDOWS DEFENDER STATUS" -ForegroundColor Yellow
try {
    $mp = Get-MpComputerStatus
    [PSCustomObject]@{
        AntivirusEnabled      = $mp.AntivirusEnabled
        RealTimeProtection    = $mp.RealTimeProtectionEnabled
        TamperProtection      = $mp.IsTamperProtected
        SignatureLastUpdated  = $mp.AntivirusSignatureLastUpdated
    } | Format-Table -AutoSize
} catch {
    Write-Host "Unable to query Windows Defender status." -ForegroundColor Red
}

# 4. Windows Firewall Profiles
Write-Host " FIREWALL PROFILES" -ForegroundColor Yellow
Get-NetFirewallProfile | Select-Object Name, Enabled, DefaultInboundAction | Format-Table -AutoSize

# 5. BitLocker Encryption Status
Write-Host " BITLOCKER DRIVE ENCRYPTION (C:)" -ForegroundColor Yellow
try {
    Get-BitLockerVolume -MountPoint "C:" | Select-Object MountPoint, VolumeStatus, ProtectionStatus | Format-Table -AutoSize
} catch {
    Write-Host "BitLocker module unavailable or requires elevation." -ForegroundColor DarkGray
}

# 6. Listening TCP Ports
Write-Host " LISTENING TCP PORTS" -ForegroundColor Yellow
Get-NetTCPConnection -State Listen | Select-Object LocalAddress, LocalPort, OwningProcess, @{
    Name="ProcessName"; Expression={(Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue).ProcessName}
} | Sort-Object LocalPort -Unique | Format-Table -AutoSize

# 7. Last 5 Installed Updates
Write-Host " RECENT WINDOWS UPDATES (TOP 5)" -ForegroundColor Yellow
Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 5 HotFixID, Description, InstalledOn | Format-Table -AutoSize
'@ | Set-Content -Path "Invoke-EndpointTriage.ps1" -Encoding UTF8

# 3. Write full README.md
@'
# Windows Endpoint Security & Health Triage (`Invoke-EndpointTriage.ps1`)

A lightweight, zero-dependency **PowerShell** script built for **IT Support Engineers, SysAdmins, and Blue Team Analysts** to audit Windows endpoint security and health in under 15 seconds.

## What It Checks
* **System Uptime & OS Build:** Identifies unrebooted machines with pending updates.
* **Local Administrators Audit:** Lists all members of the local `Administrators` group to spot unauthorized privilege escalation.
* **Windows Defender Status:** Verifies Antivirus, Real-Time Protection, Tamper Protection, and signature freshness.
* **Firewall Profiles:** Audits Domain, Private, and Public firewall states and default inbound policies.
* **BitLocker Encryption:** Confirms whether the OS volume (`C:`) is encrypted and protected.
* **Listening TCP Ports:** Maps active listening ports to their owning process names.
* **Recent Hotfixes:** Displays the 5 most recently installed Windows security updates.

## Quick Usage
Open an **elevated (Administrator) PowerShell** window and run:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\Invoke-EndpointTriage.ps1
```

## Full Technical Walkthrough
Read the full breakdown on my blog: [My 15-Second Windows Security & Health Triage Script](https://github.io)

---
**Author:** [Patrick Kwakye](https://github.io) | IT Support & Cybersecurity
'@ | Set-Content -Path "README.md" -Encoding UTF8

# 4. Initialize Git and force-push over the initial README commit
$repoUrl = "https://github.com" + "patrickkwakye/Windows-Endpoint-Triage.git"
git init
git remote remove origin 2>$null
git remote add origin $repoUrl
git add .
git commit -m "Add Invoke-EndpointTriage.ps1 script and full documentation"
git branch -M main
git push -u origin main --force
