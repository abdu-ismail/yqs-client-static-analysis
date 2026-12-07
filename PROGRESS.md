# YQS Client analysis progress

Last updated December 7, 2026.

## Completed

| Work | Result |
|---|---|
| Static file inventory | Recorded 491 client files and one downloaded archive with SHA-256, sizes, UTC timestamps, and name-based purpose inferences. [File inventory](analysis/YQS-file-inventory.csv) |
| Packaging comparison | Read the 7z and confirmed that all 491 member files match the client folder by SHA-256. [Archive manifest](analysis/YQS-archive-manifest.csv) |
| Binary and product analysis | Parsed 63 EXEs and DLLs. Decompressed five temporary copies to read additional resources and exports. Documented signatures, architecture, configuration formats, menus, and inferred features. [Static analysis](analysis/YQS-Client-Static-Analysis.md) |
| Sign-in storage | Traced the local administrator-setting write to `barclient.ini` and documented the separate evidence for server-side member accounts and Windows automatic sign-in. [Sign-in storage](analysis/YQS-Login-Storage.md) |
| Server software and traffic | Located the official server and client listing. Documented the activity indicated by the files and the limits of static evidence. [Café-server requests](analysis/YQS-Cafe-Server-Requests.md) |
| Local removal | Wrote a PowerShell preview, reversible quarantine, and explicit purge flow. The project version uses the inventory to move matching client files individually, preserving the reports and other project files. [Removal script](analysis/Remove-YQSClient.ps1) |
| Project layout | Moved the 491 client files under [client/](client/) and removed the payload rules from .gitignore. Updated the inventory and the removal script's default location. Git attributes preserve the payload's original line endings. |
| Project README | Reorganized the front page using the supplied README as a layout reference. Added quick navigation, a product overview, the main findings, a lab walkthrough, and a topic-by-topic research library. [README](README.md) |
| Customer guide | Reviewed the 131-page PDF, translated its written walkthrough and key screenshot labels, and compared its account, workstation, database, and payment flows with the static file evidence. [English translation](analysis/YQS-Customer-Guide-Translation.md) · [Summary and analysis](analysis/YQS-Customer-Guide-Summary.md) |
| VM observation | Prepared a [VM run sheet](analysis/lab/README.md), [guest state collector](analysis/lab/Collect-YQSState.ps1), and a verified read-only input ISO under `analysis/local/lab/`. The VMware console showed Windows 11 running. SmartScreen stopped an observed launch attempt of `yqsclient.exe`. The guest baseline was later imported. Network isolation and a paired runtime trace remain unverified. |
| VM startup troubleshooting | Compared baseline, first launch, and after exit. The literal `*yqsclient` value appeared in both machine-wide 32-bit Run and RunOnce after launch and persisted after exit. Guest Registry queries confirmed both called `yqslauncher.exe` with `yqsclient.exe` as its argument. During the later reboot investigation, the operator found no active YQS startup value. [VM comparison](analysis/evidence/vm/YQS-First-Run-Comparison.md) · [Startup recovery steps](analysis/lab/README.md#recover-if-yqs-starts-at-windows-sign-in) |
| Security review | Correlated the client files, vendor guide, and VM evidence. Verified offline Authenticode for three top-level executables and the embedded x64 resource. Documented observed risks and prioritized client and server patches. [Security review and patch plan](analysis/YQS-Security-Review.md) |
| Online downloads | Inventoried 309 client files and 261 server files. Compared the two packages and checked the downloaded client against the previously reviewed build. [Folder outline and comparison](analysis/YQS-Online-Download-Comparison.md) |
| Server static review | Identified the VB6 console, SQL Server installer, screen viewer, network helpers, and device components. Matched the date-format popup to `coinserver.exe` and recorded the evidence and limits of the permissions review. [Server static review](analysis/YQS-Server-Static-Review.md) |
| Offline follow-up | Hashed both download trees, reviewed the three server batch scripts, and checked 120 executable headers and 48 readable settings or script files. Identified a plain HTTP executable reference in a helper common to both clients and documented external service and workstation status evidence. [Offline follow-up](analysis/YQS-Offline-Follow-Up.md) |
| Client restart trace | Confirmed a Safe Mode shutdown branch, an uninstall prompt that advertises a five-minute restart, and a separate forced-reboot routine in both main client executables. [Client restart trace](analysis/YQS-Client-Restart-Trace.md) |
| Driver analysis | Matched the guest `p2prt.sys` to `drvdec.exe` resource 131 in both packages by SHA-256, verified the lab copy's embedded signature, and traced its 300-second reboot countdown. [Driver analysis](analysis/YQS-P2PRT-Driver-Analysis.md) |
| VM restart investigation | Compared Windows and VMware logs, recovered the boot capture, and read six Prefetch files. Guest queries confirmed a system-start driver survived folder deletion. The operator reported that the resets stopped after removal. [Investigation and recovery](analysis/YQS-Five-Minute-Restart-Investigation.md) |
| Package archive | Organized the existing 491-file client, the additional 309-file client, and 251 server files under an indexed package listing with a disclaimer. Checked the published copies against the source inventories and listed 10 server file exclusions. [Package index](packages/README.md) |
| CoinRiver SQL setup | Attached `wbgl2015` on the lab VM's SQL Server 2005 SP4 instance and restored database access. Traced Windows Authentication to the bare computer name, verified the 32-bit alias through `127.0.0.1:14330`, and received confirmation that the operator reached the console. [Working setup and evidence](analysis/YQS-Server-SQL-Setup-Troubleshooting.md) |
| Two-VM pairing and network observation | Documented the private LAN, server and client IPs, client administrator settings, installer share, and Wireshark filters. The operator reported that the pairing worked. The exact client build and a paired traffic capture remain unverified. [Lab run sheet](analysis/lab/README.md#pair-a-client-vm-with-coinriver) |
| Saved server address | Checked the supplied client folders and both main executables. Both builds contain a `ServerIP` setting. The files and VM snapshots available for the earlier run do not identify a previously configured server IP. [Network evidence](analysis/YQS-Cafe-Server-Requests.md) |
| CoinRiver table directory | Matched all 130 visible application tables. Read 85 table schemas from the original database catalog and reconstructed the other 45 from application SQL. Recorded 860 base columns and 27 schema-change references, with confidence labels on table purposes. [English table and column maps](analysis/coinriver-table-catalog/README.md) |
| CoinRiver account and installer findings | Recorded the lab operator row and its permission and status codes, checked customer account field types, and verified the bundled SQL helper's authentication and network setup flags. Credential validity and the operator code-to-role mapping remain unverified. [Account fields](analysis/coinriver-table-catalog/README.md#customer-account-and-operator-fields) · [Server findings](analysis/YQS-Server-Static-Review.md#security-and-reliability-findings) |

The reports use project-relative file references where possible. The [published evidence](analysis/evidence/) includes the static inspection records, a redacted copy of the vendor manual, the three VM snapshots with machine-specific details masked, and the offline signature checks.

## Verification

- Matched the project inventory to all 491 archive file hashes and checked the evidence ZIP and report links.
- Verified that the client files and publication copies of the evidence are eligible for Git.
- Tested the project version of the removal script with a disposable copy. Quarantine moved the matching binaries and preserved both a project document and a modified client file. A `-WhatIf` check verified the purge destination without deleting it.
- Tested the VM collector with mock observations and checked its syntax in Windows PowerShell. Verified the input ISO contains the original 491 client files and the collector through the embedded ZIP's SHA-256.

## Still open

- The publisher's installer was listed publicly. Compatibility with this inspected client build remains unverified.
- The archive leaves the actual café server, live requests, and site-specific sign-in settings unverified. Existing logs or vendor documentation from an authorized installation could narrow those questions.
- Live removal remains a user action. Quarantine is optional, and the script requires an explicit confirmation for permanent deletion.

Add new findings here with a date, the source artifact, and the verification result.
