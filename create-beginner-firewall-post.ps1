# Define Hugo post path and filename
$PostDir = "content\posts"
$FileName = "beginner-firewall-rules-guide.md"
$FullPath = Join-Path -Path $PostDir -ChildPath $FileName

# Create directory if it doesn't exist
if (-not (Test-Path -Path $PostDir)) {
    New-Item -ItemType Directory -Path $PostDir -Force | Out-Null
}

# Get current date in Hugo ISO 8601 format
$CurrentDate = (Get-Date).ToString("yyyy-MM-ddTHH:mm:sszzz")

# Blog post content with Hugo YAML Front Matter
$HugoContent = @"
---
title: "The Beginner IT Admin’s Guide to Writing Firewall Rules (Without Breaking Production)"
date: $CurrentDate
draft: false
description: "A practical, step-by-step guide for beginner IT admins on writing secure firewall rules, avoiding lockouts, and configuring pfSense, SonicWall, FortiGate, MikroTik, and Linux UFW."
tags: ["firewall", "cybersecurity", "sysadmin", "pfsense", "sonicwall", "fortigate", "mikrotik", "linux", "networking"]
categories: ["Network Security", "IT Administration"]
author: "IT Admin"
---

Editing firewall rules for the first time is nerve-wracking. One wrong click can lock you out of your own server, break a critical business app, or accidentally expose your internal network to automated bots scanning the internet.

Because of that fear, many admins take the "safe" route for uptime—leaving broad ``ALLOW ANY`` rules in place so nothing breaks. Unfortunately, what keeps things running smoothly today can become your biggest security nightmare tomorrow.

You don't need to be a senior network architect to build a rock-solid firewall. You just need a clear mental model, a few concrete templates, and a safety checklist so you never lock yourself out.

---

## How a Firewall Actually Reads Your Rules

Before writing a single rule, remember two golden mechanics that apply to almost every firewall (whether you are using FortiGate, pfSense, SonicWall, MikroTik, or Linux UFW):

1. **Top-to-Bottom Processing:** Your firewall reads rules from top to bottom like a checklist. The moment traffic matches a rule, **it stops reading** and applies that rule's action (``ALLOW`` or ``DENY``). If you put a broad ``DENY`` rule at the top, any ``ALLOW`` rule underneath it will never run.
2. **Implicit Deny at the Bottom:** Every good firewall ends with an invisible (or explicit) **Deny All** rule. If traffic doesn't match any of your ``ALLOW`` rules above, it gets dropped automatically. This means your job isn't to block every bad guy—it's to **only allow the exact traffic your network actually needs**.

---

## The 5-Part Anatomy of a Good Firewall Rule

Never write a vague rule. Every time you create an ``ALLOW`` rule, define these five fields as tightly as possible:

* **Direction / Interface:** Is traffic coming *into* your network (Inbound/Ingress) or leaving *out* (Outbound/Egress)?
* **Source:** Who is starting the connection? (Use a specific IP address or subnet like ``192.168.10.0/24``, never ``ANY`` unless it's a public website).
* **Destination:** Where is the traffic going? (A specific server IP like ``10.0.50.12``).
* **Service / Port:** Which door is it knocking on? (e.g., ``TCP 443`` for HTTPS, ``UDP 53`` for DNS).
* **Action & Logging:** ``ALLOW`` or ``DENY``, plus enabling logging so you can troubleshoot blocked traffic later.

---

## Concrete Firewall Rule Examples You Can Copy

Here is what real-world, secure firewall rules look like in practice—and the dangerous mistakes to avoid.

### Example 1: Allowing Staff to Access an Internal Web App
* **Bad Rule:** ``Source: ANY -> Dest: Internal_LAN -> Port: ANY -> Action: ALLOW`` *(Too broad—gives everyone access to every port on every server).*
* **Good Rule:** ``Source: 192.168.10.0/24 (Staff VLAN) -> Dest: 10.0.50.12 (HR Portal) -> Port: TCP 443 -> Action: ALLOW``

### Example 2: Remote Admin Access (SSH / RDP)
* **Bad Rule:** ``Source: 0.0.0.0/0 (The Entire Internet) -> Dest: 10.0.50.20 -> Port: TCP 3389 (RDP) -> Action: ALLOW`` *(Automated scanners will find and brute-force this within minutes).*
* **Good Rule:** ``Source: 10.8.0.0/24 (Admin VPN Subnet) -> Dest: 10.0.50.20 -> Port: TCP 3389 -> Action: ALLOW`` *(Forces admins to connect to the VPN first before touching remote desktop).*

### Example 3: Isolating Guest Wi-Fi
* **Good Rule #1 (Block Internal Access):** ``Source: 172.16.99.0/24 (Guest Wi-Fi) -> Dest: 192.168.0.0/16 (All Internal Subnets) -> Port: ANY -> Action: DENY``
* **Good Rule #2 (Allow Internet Only):** ``Source: 172.16.99.0/24 (Guest Wi-Fi) -> Dest: WAN / Internet -> Ports: TCP 80, TCP 443, UDP 53 -> Action: ALLOW``

### Example 4: Locking Down Outbound (Egress) Server Traffic
Admins often lock down inbound traffic and leave outbound traffic wide open. If a server gets infected, open outbound rules let malware reach attacker servers easily.

* **Good Rule:** ``Source: 10.0.50.12 (Database Server) -> Dest: 196.216.2.1 (Local NTP Time Server) -> Port: UDP 123 -> Action: ALLOW`` *(Followed by an outbound ``DENY ALL`` for that server so it cannot browse the open web).*

---

## Platform-Specific Implementation: GUI & CLI Snippets

Below is how to build **Example 1** (allowing **Staff VLAN ``192.168.10.0/24``** to reach the **HR Web Server ``10.0.50.12``** over **HTTPS ``TCP 443``**) across five common platforms.

### 1. pfSense
In pfSense, rules are placed on the **incoming interface** where traffic enters the firewall.

**GUI Steps:**
1. Go to **Firewall > Rules > STAFF_VLAN** and click **Add** (Up Arrow).
2. Set **Action:** ``Pass`` | **Protocol:** ``TCP``
3. Set **Source:** ``Network`` -> ``192.168.10.0 / 24``
4. Set **Destination:** ``Single host or alias`` -> ``10.0.50.12``
5. Set **Destination Port Range:** ``HTTPS (443)`` to ``HTTPS (443)``
6. Check **Log packets that are handled by this rule**, add a description, and click **Save > Apply Changes**.

**CLI Verification (SSH Shell):**
````bash
pfctl -sr | grep "10.0.50.12"
````

---

### 2. SonicWall (SonicOS 7)
SonicWall evaluates rules between **Security Zones** (e.g., ``LAN`` to ``DMZ``).

**GUI Steps:**
1. Navigate to **Policy > Rules and Policies > Access Rules** and click **+ Add**.
2. Set **Action:** ``Allow``
3. Set **Source Zone:** ``LAN`` | **Source Address:** ``Staff_Subnet_192.168.10.0``
4. Set **Destination Zone:** ``DMZ`` | **Destination Address:** ``HR_Server_10.0.50.12``
5. Set **Service:** ``HTTPS`` (TCP 443) and toggle **Enable Logging** ON.

**CLI Snippet (SSH):**
````text
configure
address-object ipv4 "Staff_Subnet" network 192.168.10.0 255.255.255.0 zone LAN
address-object ipv4 "HR_Server" host 10.0.50.12 zone DMZ
access-rule from LAN to DMZ action allow source address name "Staff_Subnet" destination address name "HR_Server" service "HTTPS"
    comment "Allow Staff VLAN to HR Portal - Ticket #402"
    logging
    exit
commit
````

---

### 3. FortiGate (FortiOS)
FortiGate binds incoming and outgoing interfaces together and requires **NAT to be disabled** for internal routing.

**GUI Steps:**
1. Go to **Policy & Objects > Firewall Policy > Create New**.
2. Set **Incoming Interface:** ``STAFF_VLAN`` | **Outgoing Interface:** ``SERVER_VLAN``
3. Set **Source:** ``192.168.10.0/24`` | **Destination:** ``10.0.50.12`` | **Service:** ``HTTPS``
4. Set **Action:** ``ACCEPT``, turn **NAT OFF**, and set **Log Allowed Traffic** to ``All Sessions``.

**CLI Snippet (SSH):**
````text
config firewall policy
    edit 0
        set name "Staff-to-HR-HTTPS"
        set srcintf "port2.10"
        set dstintf "port3.50"
        set action accept
        set srcaddr "Staff_Subnet"
        set dstaddr "HR_Web_Server"
        set schedule "always"
        set service "HTTPS"
        set logtraffic all
        set nat disable
    next
end
````

---

### 4. MikroTik RouterOS (WinBox & CLI)
MikroTik uses three main chains: ``input`` (traffic to the router itself), ``forward`` (traffic passing *through* the router between VLANs/WAN), and ``output`` (traffic from the router). Routed traffic between Staff and Servers uses the **``forward``** chain.

**WinBox GUI Steps:**
1. Open **IP > Firewall > Filter Rules** and click **+ (Add)**.
2. **General Tab:** Chain: ``forward`` | Src. Address: ``192.168.10.0/24`` | Dst. Address: ``10.0.50.12`` | Protocol: ``6 (tcp)`` | Dst. Port: ``443``
3. **Action Tab:** Action: ``accept`` | Check **Log** and set Log Prefix: ``STAFF-HR-HTTPS``
4. Drag the rule **above** your final ``drop all`` rule in the ``forward`` chain.

**CLI Snippet (RouterOS Terminal):**
````routeros
/ip firewall filter add chain=forward src-address=192.168.10.0/24 dst-address=10.0.50.12 protocol=tcp dst-port=443 action=accept log=yes log-prefix="STAFF-HR-HTTPS" comment="Allow Staff VLAN to HR Portal - Ticket #402"
````

---

### 5. Linux Server Host Firewall (UFW - Ubuntu/Debian)
If you are locking down the HR Web Server directly at the OS level, **UFW (Uncomplicated Firewall)** provides a clean host-based layer of defense.

**CLI Snippet (Bash):**
````bash
# 1. Set safe defaults (deny incoming, allow outgoing)
sudo ufw default deny incoming
sudo ufw default allow outgoing

# 2. Anti-lockout: Allow SSH ONLY from the Admin VPN subnet
sudo ufw allow from 10.8.0.0/24 to any port 22 proto tcp comment 'Admin VPN SSH'

# 3. Allow Staff VLAN to reach HTTPS (443)
sudo ufw allow from 192.168.10.0/24 to any port 443 proto tcp comment 'Staff VLAN HR Portal'

# 4. Enable logging and activate firewall
sudo ufw logging on
sudo ufw enable
sudo ufw status numbered
````

---

## The "Don't Break Production" Safety Checklist

Follow these five habits every time you touch a firewall rulebase:

