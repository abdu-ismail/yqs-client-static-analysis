# YQS Client Static Analysis

Static analysis of **YQS Client 26.5.8.0**, a Windows desktop application branded as CoinRiver Netcafe Management Client. The project documents its packaging, native Windows components, configuration and sign-in storage, and likely interactions with a café server.

## Repository contents

| Path | Contents |
|---|---|
| [client/](client/) | Extracted Windows client. All 491 files match the inspected 7z archive by SHA-256. |
| [Static analysis](analysis/YQS-Client-Static-Analysis.md) | Application architecture, packaging, binary resources, dependencies, and inferred features. |
| [File inventory](analysis/YQS-file-inventory.csv) and [archive manifest](analysis/YQS-archive-manifest.csv) | File sizes, timestamps, hashes, and the archive-to-folder comparison. |
| [Sign-in storage](analysis/YQS-Login-Storage.md) | Evidence for local settings, member sign-in, and Windows automatic sign-in. |
| [Café-server requests](analysis/YQS-Cafe-Server-Requests.md) | Likely request categories, supporting evidence, and the publisher's server and client listings. |
| [Progress log](PROGRESS.md) | Verified results and open questions. |

The analysis used files on disk. The client stayed closed throughout. The reports label inferences about behavior and network activity.

## Local removal preview

From the repository root, run the [removal script](analysis/Remove-YQSClient.ps1) in PowerShell 7.

```powershell
pwsh -File ./analysis/Remove-YQSClient.ps1
```

The default mode previews the operation. `-Quarantine` moves inventory-matched client files to a reversible quarantine folder while preserving project documents and changed files.
