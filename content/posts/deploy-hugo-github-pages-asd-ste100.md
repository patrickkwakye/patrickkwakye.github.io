---
title: "SOP: Deploy a Hugo Blog to GitHub Pages on Windows (ASD-STE100 Format)"
date: 2026-12-05T14:15:00Z
draft: false
author: "Patrick Kwakye"
description: "A novice-friendly, step-by-step deployment procedure written in ASD-STE100 Simplified Technical English for installing Hugo and publishing a static site to GitHub Pages on Windows."
tags: ["Technical Writing", "ASD-STE100", "Hugo", "GitHub Pages", "Documentation"]
categories: ["Documentation & Guides"]
---

> **📥 Download the Full Printable SOP:** [Download Hugo-GitHub-Pages-Deployment-Guide-ASD-STE100.docx](/files/Hugo-GitHub-Pages-Deployment-Guide-ASD-STE100.docx)

---

## 1. Purpose and Scope
This procedure gives step-by-step instructions to install Hugo, create a local blog website, and publish the website to GitHub Pages on a Microsoft Windows computer. Follow these steps in the exact sequence to prevent path errors, Git identity errors, and submodule failures.

## 2. Safety Precautions and Warnings
* **WARNING:** **DO NOT RUN GIT OR HUGO COMMANDS IN THE `C:\WINDOWS\SYSTEM32` DIRECTORY.** Always run commands in your personal user profile directory (`C:\Users\<YourUsername>`).
* **CAUTION:** **DO NOT INITIALIZE A GITHUB REPOSITORY WITH A `README.MD` FILE.** If you add a `README.md` file on GitHub before you push your local files, Git rejects the initial push unless you force-overwrite the remote branch.

## 3. Troubleshooting Reference

| Fault / Symptom | Probable Cause | Corrective Action |
| :--- | :--- | :--- |
| `'hugo' is not recognized` | PowerShell was not restarted after `winget install`. | Close PowerShell, open a new PowerShell window, and run `hugo version`. |
| `detected dubious ownership in repository at 'C:/Windows/System32'` | Command ran inside the Windows system directory. | Delete `C:\Windows\System32\.git`, run `cd $env:USERPROFILE`, and repeat setup. |
| `module "PaperMod" not found` | The theme folder is empty or the Git submodule URL was incomplete. | Remove `themes\PaperMod` and clone `adityatelange/hugo-PaperMod.git` again. |
| `Author identity unknown` | Git `user.name` and `user.email` are not configured. | Run `git config --global user.name` and `user.email`, then run `git commit` again. |
| Published article does not appear on the website | `draft` is set to `true` or `date` is in the future (UTC). | Set `draft: false`, set `date:` to a past UTC time, and push again. |
