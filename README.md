# IsInGroup

A lightweight, multi-domain Active Directory auditing utility engineered to verify security group compliance for bulk sets of user accounts across an entire AD Forest. 

The script ingests target accounts via a temporary notepad scratchpad, evaluates explicit group memberships across all forest domain controllers, and serializes the structural audit trail into an Excel-ready CSV report.

## Features
* **Notepad Intake Automation:** Launches a secure temporary file instance in Notepad to act as a localized scratchpad for pasting target user identities (usernames or emails).
* **Cross-Forest Evaluation:** Iterates dynamically through all trusted domains inside the discovered network schema (`Get-ADForest`) to locate users wherever their parent object resides.
* **Pre-flight Group Verification:** Validates the existence of the target permission group within Active Directory before running user checks, preventing wasted runtime execution overhead.
* **Dual-Property Identity Matching:** Intelligently checks inputs on the fly to narrow down objects by corporate SMTP mail mappings or raw `SamAccountName` attributes.
* **Structured CSV Serialization:** Compiles audit results into custom .NET runtime objects (`[PSCustomObject]`) and exports them cleanly using standard UTF-8 CSV formatting, opening the final matrix spreadsheet instantly for review.

## Prerequisites
* **Windows OS** with PowerShell 5.1+
* **RSAT Active Directory Tools** installed (`ActiveDirectory` module).
* Local write permissions to `C:\Users\Public\Downloads` to export the report.

## Usage
1. Open an elevated console terminal window and execute the script.
2. In the text staging area that appears, paste your list of target user identifiers (one per line), then save and close Notepad.
3. Supply the exact identity string of the AD permission group you want to audit.
4. The tool will trace the forest infrastructure, verify memberships, compile an inventory sheet, and automatically launch your spreadsheet viewer targeting `AD_Group_Membership_Report.csv`.
