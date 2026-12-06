# YQS Client analysis progress

Last updated December 6, 2026.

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
| Project README | Added a [README](README.md) with the analysis scope, links to the evidence, and the removal preview command. |

The reports use project-relative file references where possible. The published inventory uses `client/` paths and a Downloads placeholder in place of machine-specific absolute paths. Full-path inventory records, the evidence bundle, and working inspection scripts are saved under the Git-ignored `analysis/local/` folder.

## Verification

- Matched the project inventory to all 491 archive file hashes and checked the evidence ZIP and report links.
- Verified that the client files are eligible for Git and that local analysis evidence is still ignored.
- Tested the project version of the removal script with a disposable copy. Quarantine moved the matching binaries and preserved both a project document and a modified client file. A `-WhatIf` check verified the purge destination without deleting it.

## Still open

- The publisher's installer was listed publicly. Compatibility with this inspected client build remains unverified.
- The archive leaves the actual café server, live requests, and site-specific sign-in settings unverified. Existing logs or vendor documentation from an authorized installation could narrow those questions.
- Live removal remains a user action. Quarantine is optional, and the script requires an explicit confirmation for permanent deletion.

Add new findings here with a date, the source artifact, and the verification result.
