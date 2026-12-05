---
title: "Modern Mobile Money (MoMo) Attacks in Ghana: Civilian Defenses & Telco Responsibilities"
date: 2026-12-04T10:00:00Z
draft: false
author: "Patrick Kwakye"
description: "An analysis of evolving Mobile Money fraud vectors in Ghana—from SIM swaps and USSD call-forwarding exploits to regulatory and telco security responsibilities."
tags: ["Cybersecurity", "Mobile Money", "Ghana", "FinTech Security", "Fraud Prevention"]
categories: ["Threat Landscape & Awareness"]
---

Mobile Money (MoMo) is the backbone of everyday commerce in Ghana. However, as adoption has scaled, cybercriminals have moved far beyond simple "wrong transfer" phone calls into coordinated, tech-enabled fraud campaigns.

Between January and September 2026 alone, Ghana's Cyber Security Authority (CSA) recorded **GH¢209.7 million** in cyber-related financial losses—prompting tighter Bank of Ghana directives on transaction limits and real-time fraud monitoring.

In this breakdown, I examine how modern MoMo attacks work, the security responsibilities of Telcos and Payment Service Providers (PSPs), and how everyday users can lock down their wallets.

---

## 1. Anatomy of Modern MoMo Attacks

| Attack Vector | How the Exploit Works | Primary Weakness Exploited |
| :--- | :--- | :--- |
| **SIM Swap & Number Hijacking** | Attackers harvest a victim's Ghana Card details or personal info via phishing, then port the victim's phone number onto a blank SIM to intercept SMS OTPs and reset MoMo/bank PINs. | Weak agent KYC verification and over-reliance on SMS-based authentication. |
| **Malicious USSD & Call Forwarding** | Fraudsters pose as telco engineers or delivery riders and trick victims into dialing MMI codes (e.g., `*21*<attacker-number>#`) that silently divert calls and SMS codes. | Low user awareness of network-level USSD/MMI service codes. |
| **Live-Call Approval Distraction** | Scammers send a fake deposit SMS, then trigger a real debit/merchant approval prompt while keeping the victim talking on a live call so they enter their PIN blindly. | Social engineering and rushed USSD prompt confirmation. |
| **Malicious APKs & Phishing Links** | Fake job portals, loan apps, or parcel alerts trick Android users into installing side-loaded `.apk` spyware that reads SMS messages and overlays fake login screens. | Sideloading apps outside official app stores and granting SMS/Accessibility permissions. |
| **Mule Accounts & Merchant Collusion** | Compromised or unverified merchant SIMs are used to rapidly split and cash out stolen funds across multiple wallets before fraud teams freeze the account. | Gaps in real-time transaction velocity monitoring. |

---

## 2. Telco & Payment Service Provider (PSP) Responsibilities

Securing Ghana's digital financial ecosystem cannot rest solely on everyday users. Under the **Payment Systems and Services Act (Act 987)** and Bank of Ghana cybersecurity directives, Telcos and Electronic Money Issuers (EMIs) must enforce strong systemic controls:

* **Biometric SIM Swap & Cooling-Off Periods:** Requiring live biometric verification matched against the NIA (Ghana Card) database before approving any SIM replacement—paired with an automatic **24-to-48-hour freeze** on high-value MoMo transfers after a SIM swap.
* **Real-Time Behavioral & AI Fraud Detection:** Flagging anomalous behavior automatically—such as sudden SIM-to-IMEI device changes, rapid consecutive transfers to new numbers, or impossible travel/cell-tower jumps.
* **Strict Agent & Merchant Monitoring:** Auditing high-volume cash-out agents, enforcing device binding on merchant terminals, and immediately blacklisting SIMs linked to mule networks.
* **Clearer USSD & App Prompts:** Displaying clear, unmistakable transaction warnings (e.g., highlighting **YOU ARE SENDING MONEY** vs. receiving) and verifying recipient names before PIN entry.
* **Rapid Cross-Network Freezing:** Seamless API integration between Telcos, commercial banks, GhIPSS, and the Cyber Security Authority (CSA) so stolen funds moving across networks can be frozen in minutes, not days.

---

## 3. Practical Defense Checklist for Civilians

1. **Cancel Hidden Call Forwarding:** Dial **`##002#`** on your phone right now to erase all conditional and unconditional call/SMS forwarding rules.
2. **Enable a SIM Card PIN:** Go to your phone's **Settings → Security → SIM Card Lock** and set a custom 4-digit SIM PIN. If your phone is stolen, thieves cannot put your SIM into another phone to receive OTPs.
3. **Never Dial Unknown USSD Codes:** No legitimate telco agent, bank staff, or delivery rider will ever ask you to dial a code starting with `*21*`, `*61*`, or `*67*`.
4. **Use Official Apps with Biometrics:** Where possible, transact via official mobile apps secured with fingerprint/FaceID and device binding rather than plain USSD.
5. **Report Immediately:** If you suspect fraud, contact your network's fraud desk immediately and report the incident to the **Cyber Security Authority (CSA) via 292** (SMS/Call).
