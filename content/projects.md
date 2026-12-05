---
title: "Projects & Security Labs"
layout: "single"
url: "/projects/"
---

### 1. Small Business Workgroup Hardening & MikroTik Segmentation
* **Focus:** Windows Endpoint Security, PowerShell Automation, Network Segmentation
* **Overview:** Designed a repeatable security baseline for 5–15 seat small business Workgroups using PowerShell least-privilege scripts, SMB signing, and MikroTik VLAN firewall rules.
* **Read the Write-Up:** [Securing Small Business Workgroups](/posts/securing-smb-workgroups/)

### 2. Automated Windows Security & Health Triage Script (Invoke-EndpointTriage.ps1)
* **Focus:** IT Operations, Incident Triage, PowerShell Scripting
* **Overview:** Lightweight, zero-dependency PowerShell diagnostic tool auditing local Administrators membership, Windows Defender status, firewall profiles, BitLocker encryption, listening TCP ports, and recent patches in under 15 seconds.
* **Source Code:** [View on GitHub (https://github.compatrickkwakye/Windows-Endpoint-Triage)](https://github.compatrickkwakye/Windows-Endpoint-Triage)
* **Read the Write-Up:** [My 15-Second Windows Security & Health Triage Script](/posts/windows-security-triage-powershell/)

### 3. Home Lab SIEM: Detecting Brute-Force & Lateral Movement with Wazuh
* **Focus:** Blue Team Monitoring, Log Analysis, Threat Detection
* **Overview:** Deployed an open-source Wazuh SIEM server on Ubuntu alongside Windows 10/11 endpoints with Sysmon to detect failed RDP/SMB logins and privilege escalation.
