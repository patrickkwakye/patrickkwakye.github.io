---
title: "My 15-Second Windows Security & Health Triage Script (PowerShell)"
date: 2026-12-05T13:30:00Z
draft: false
author: "Patrick Kwakye"
description: "A lightweight PowerShell diagnostic and security triage script for IT Support and Blue Team engineers to audit local admins, Defender status, open ports, and patches in 15 seconds."
tags: ["PowerShell", "IT Support", "Windows Security", "Incident Triage", "Automation"]
categories: ["IT Operations & Scripting"]
---

When a user reports that their workstation is running unusually slow—or you suspect unauthorized changes on an endpoint—clicking manually through six different Windows Control Panel screens wastes valuable time.

To speed up daily IT Support triage and quick security checks, I put together a lightweight **PowerShell Security & Health Triage Script**. Running it gives an immediate snapshot of who has administrative access, whether endpoint defenses are active, and what network ports are listening.

---

## What the Script Audits

1. **System Uptime & OS Build:** Checks when the machine was last rebooted (a common culprit behind pending updates and sluggish performance).
2. **Local Administrators Membership:** Lists every user or group inside the local `Administrators` group to catch unauthorized privilege escalation.
3. **Windows Defender & Firewall Status:** Verifies real-time protection is enabled, checks the age of antivirus signatures, and confirms Domain/Private/Public firewall profiles are active.
4. **BitLocker Disk Encryption:** Checks whether the OS drive (`C:`) is encrypted.
5. **Suspicious Listening Ports & Recent Hotfixes:** Displays active TCP listening ports alongside the 5 most recently installed Windows updates.

---

## The Triage Script (`Invoke-EndpointTriage.ps1`)

Save this script as `Invoke-EndpointTriage.ps1` and run it inside an **elevated (Administrator) PowerShell** window:

```powershell
<#
.SYNOPSIS
    15-Second Windows Security & Health Triage Script
.AUTHOR
    Patrick Kwakye
#>

Write-Host "====================================================" -ForegroundColor Cyan
Write-Host " WINDOWS SECURITY & HEALTH TRIAGE REPORT" -ForegroundColor Cyan
Write-Host " Host: $env:COMPUTERNAME | Date: $(Get-Date -Format 'yyyy-MM-dd HH:mm')" -ForegroundColor Cyan
Write-Host "====================================================`n" -ForegroundColor Cyan

# 1. OS Info & Last Boot Time
Write-Host "[1] SYSTEM & UPTIME" -ForegroundColor Yellow
\$os = Get-CimInstance Win32_OperatingSystem
uptime = (Get-Date) - os.LastBootUpTime
[PSCustomObject]@{
    OSVersion   = \$os.Caption
    BuildNumber = \$os.BuildNumber
    LastBoot    = \$os.LastBootUpTime
    UptimeDays  = [math]::Round(\$uptime.TotalDays, 1)
} | Format-Table -AutoSize

# 2. Local Administrators Audit
Write-Host "[2] LOCAL ADMINISTRATORS GROUP" -ForegroundColor Yellow
Get-LocalGroupMember -Group "Administrators" | Select-Object Name, ObjectClass, PrincipalSource | Format-Table -AutoSize

# 3. Windows Defender Status
Write-Host "[3] WINDOWS DEFENDER STATUS" -ForegroundColor Yellow
try {
    \$mp = Get-MpComputerStatus
    [PSCustomObject]@{
        AntivirusEnabled      = \$mp.AntivirusEnabled
        RealTimeProtection    = \$mp.RealTimeProtectionEnabled
        TamperProtection      = \$mp.IsTamperProtected
        SignatureLastUpdated  = \$mp.AntivirusSignatureLastUpdated
    } | Format-Table -AutoSize
} catch {
    Write-Host "Unable to query Windows Defender status." -ForegroundColor Red
}

# 4. Windows Firewall Profiles
Write-Host "[4] FIREWALL PROFILES" -ForegroundColor Yellow
Get-NetFirewallProfile | Select-Object Name, Enabled, DefaultInboundAction | Format-Table -AutoSize

# 5. BitLocker Encryption Status
Write-Host "[5] BITLOCKER DRIVE ENCRYPTION (C:)" -ForegroundColor Yellow
try {
    Get-BitLockerVolume -MountPoint "C:" | Select-Object MountPoint, VolumeStatus, ProtectionStatus | Format-Table -AutoSize
} catch {
    Write-Host "BitLocker module unavailable or requires elevation." -ForegroundColor DarkGray
}

# 6. Listening TCP Ports
Write-Host "[6] LISTENING TCP PORTS" -ForegroundColor Yellow
Get-NetTCPConnection -State Listen | Select-Object LocalAddress, LocalPort, OwningProcess, @{
    Name="ProcessName"; Expression={(Get-Process -Id \$_.OwningProcess -ErrorAction SilentlyContinue).ProcessName}
} | Sort-Object LocalPort -Unique | Format-Table -AutoSize

# 7. Last 5 Installed Updates
Write-Host "[7] RECENT WINDOWS UPDATES (TOP 5)" -ForegroundColor Yellow
Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 5 HotFixID, Description, InstalledOn | Format-Table -AutoSize
```

---

## Why This Matters for IT Support & Security

Bridging the gap between helpdesk troubleshooting and cybersecurity starts with **repeatable visibility**. Instead of guessing whether a machine is patched, encrypted, or harboring an unknown local admin account, a 15-second baseline check turns routine ticket handling into proactive endpoint auditing.
