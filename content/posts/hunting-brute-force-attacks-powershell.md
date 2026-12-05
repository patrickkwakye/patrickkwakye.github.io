---
title: "Hunting Windows Brute-Force & Password Spraying Attacks with PowerShell (Event ID 4625)"
date: 2026-12-05T14:50:00Z
draft: false
author: "Patrick Kwakye"
description: "A practical Blue Team and IT Support guide to parsing Windows Security Event ID 4625, decoding Logon Types, and detecting automated brute-force bursts using PowerShell."
tags: ["PowerShell", "Threat Hunting", "Windows Security", "Event ID 4625", "Blue Team", "SOC"]
categories: ["Blue Team & Hardening"]
---

In my recent breakdown of [ARTEX AI and autonomous cyber warfare](/posts/autonomous-cyber-warfare-artex-ai/), I highlighted how modern attack frameworks can fire **nearly 3,000 login attempts per minute** against exposed endpoints and cloud tenants.

When you do not have an enterprise SIEM deployed on a standalone server or small business workstation, **Windows Event Viewer** holds the forensic evidence—but clicking through thousands of raw Security logs manually is slow and painful.

To solve this, I added **`Invoke-BruteForceHunt.ps1`** to my open-source [Windows-Endpoint-Triage](https://github.com) toolkit. In this guide, I explain the key Windows logon forensics behind the script and how to run it during an investigation.

---

## 1. Understanding Windows Event ID 4625 Forensics

Whenever a local or network sign-in fails on Windows, the Local Security Authority Subsystem Service (LSASS) logs **Event ID 4625** in the **Security** log. During an investigation, three fields inside that event tell you everything you need to know:

| Field Name | What It Reveals | Defender Takeaway |
| :--- | :--- | :--- |
| **`TargetUserName`** | The account the attacker tried to access. | Repeated failures across *many* usernames from one IP indicate **Password Spraying**; hundreds of failures against *one* account (`Administrator`) indicate **Brute Force**. |
| **`IpAddress`** | The source IP address originating the login attempt. | Helps distinguish an external internet scanner from an internal lateral movement attempt on your LAN. |
| **`LogonType`** | *How* the attacker attempted to authenticate. | **Type 3 (Network):** SMB file share, PowerShell remoting, or `PsExec` lateral movement.<br>**Type 10 (RemoteInteractive):** Remote Desktop Protocol (RDP) login attempt. |

---

## 2. Common SubStatus Failure Codes to Watch

Event ID `4625` also records a hexadecimal **`SubStatus`** code explaining *why* the login failed:
* **`0xC000006A`:** Valid username, **wrong password** (strong indicator of password guessing).
* **`0xC0000064`:** Username **does not exist** (common when automated bots spray default account names like `admin`, `guest`, or `test`).
* **`0xC0000234`:** Account is currently **locked out** (proves your account lockout threshold successfully triggered).

---

## 3. The Hunting Script (`Invoke-BruteForceHunt.ps1`)

Instead of exporting logs or scrolling through Event Viewer, this script uses `Get-WinEvent` with an XML parser to aggregate failed sign-ins by **Target Username** and **Source IP** in seconds:

```powershell
param(
    [int]\(HoursBack = 24, [int]\)AlertThreshold = 10
)

Write-Host "====================================================" -ForegroundColor Cyan
Write-Host " WINDOWS BRUTE-FORCE & FAILED LOGON HUNTER" -ForegroundColor Cyan
Write-Host " Host: \(env:COMPUTERNAME \vert{} Window: Last\)HoursBack Hours" -ForegroundColor Cyan
Write-Host "====================================================`n" -ForegroundColor Cyan

$startTime = (Get-Date).AddHours(-$HoursBack)

try {
    $events = Get-WinEvent -FilterHashtable @{
        LogName   = 'Security'
        Id        = 4625
        StartTime = $startTime
    } -ErrorAction Stop
} catch {
    Write-Host "No Event ID 4625 (Failed Logon) records found in the last $HoursBack hours—or script is not running as Administrator." -ForegroundColor Green
    exit
}

Write-Host "Total Failed Logon Events Found: $($events.Count)`n" -ForegroundColor Yellow

parsed = foreach (event in \(events) {\)xml = [xml]\(event.ToXml()\)data = @{}
    foreach (\$item in \(xml.Event.EventData.Data) {\)data[\(item.Name] =\)item.'#text'
    }
    [PSCustomObject]@{
        TimeCreated   = \$event.TimeCreated
        TargetUser    = \$data['TargetUserName']
        LogonType     = \$data['LogonType']
        SourceIP      = if (\(data['IpAddress']) {\)data['IpAddress'] } else { "Local/N/A" }
        FailureReason = \$data['SubStatus']
    }
}

Write-Host " TOP TARGETED ACCOUNTS & SOURCE IPs" -ForegroundColor Yellow
summary = parsed | Group-Object TargetUser, SourceIP | Select-Object @{
    Name = "Attempts"; Expression = { \$_.Count }
}, @{
    Name = "TargetUser"; Expression = { (\$_.Name -split ', ')[0] }
}, @{
    Name = "SourceIP"; Expression = { (\$_.Name -split ', ')[1] }
} | Sort-Object Attempts -Descending

\$summary | Format-Table -AutoSize

alerts = summary | Where-Object { \(_.Attempts -ge\)AlertThreshold }
if (\$alerts) {
    Write-Host " [ALERT] Potential Brute-Force / Password Spraying Detected (>= \$AlertThreshold attempts):" -ForegroundColor Red
    \$alerts | Format-Table -AutoSize
} else {
    Write-Host " [OK] No single source exceeded the \$AlertThreshold-attempt threshold." -ForegroundColor Green
}
```

### How to Run It
Open an **elevated (Administrator) PowerShell** window and execute:

```powershell
# Hunt for bursts of 10+ failed logins over the past 24 hours
.\Invoke-BruteForceHunt.ps1 -HoursBack 24 -AlertThreshold 10
```

---

## 4. Immediate Containment Steps If You Spot an Attack
1. **Block the Source IP:** Add an inbound Windows Firewall block rule or drop the offending IP at your edge router/firewall (MikroTik, pfSense, etc.).
2. **Close Exposed RDP/SMB Ports:** Never expose TCP `3389` (RDP) or TCP `445` (SMB) directly to the public internet—require a VPN or Zero-Trust gateway.
3. **Verify Account Lockout Policies:** Ensure `net accounts /lockoutthreshold:5` is enforced so automated scripts cannot keep guessing passwords indefinitely.

---

### Download the Full Toolkit
Both **`Invoke-BruteForceHunt.ps1`** and **`Invoke-EndpointTriage.ps1`** are available on my GitHub repository: **[patrickkwakye/Windows-Endpoint-Triage](https://github.com)**.
