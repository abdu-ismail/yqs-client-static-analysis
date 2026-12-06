# YQS Client research

YQS Client, also called CoinRiver, manages Windows workstations at internet cafés. This project examines version **26.5.8.0** using the 491 files in its distribution, the vendor’s 131-page manual, and three snapshots from a Windows test machine.

## What we found

- **YQS set itself to start with Windows.** Two startup entries appeared when the client opened and stayed after it closed. One can run even in Safe Mode. [VM evidence](analysis/evidence/vm/YQS-First-Run-Comparison.md) · [How to turn off startup on your own machine](analysis/lab/README.md#recover-if-yqs-starts-at-windows-sign-in)
- **The client bundles old software and asks for administrator rights.** Its browser is based on a 2013-era Chromium build, and one of its network libraries has published security issues. Administrator rights increase what a flaw in the app could affect. [Security review](analysis/YQS-Security-Review.md#confirmed-and-conditional-findings)
- **Some web addresses in the client use unencrypted HTTP.** The files point to configuration and QR-code features. The VM snapshots captured connection details at three moments. What the app actually sent remains unknown. [Café-server requests](analysis/YQS-Cafe-Server-Requests.md)
- **A Windows settings file appeared after exit.** The client contains code that saves a workstation administrator setting, and the VM recorded a new 19-byte settings file. Its contents and protections remain unknown. The manual describes café member accounts as managed by the front-desk server. [Sign-in storage](analysis/YQS-Login-Storage.md) · [Manual summary](analysis/YQS-Customer-Guide-Summary.md)

The package includes a remote-access tool and a vendor-signed executable that uses the name of a Windows system file. The executable’s purpose and the test machine’s use of these tools remain unverified. The café server’s sign-in and billing checks also remain unverified. [Security review and possible fixes](analysis/YQS-Security-Review.md)

## Reports and evidence

- [Static analysis](analysis/YQS-Client-Static-Analysis.md) · [File inventory](analysis/YQS-file-inventory.csv) · [Archive manifest](analysis/YQS-archive-manifest.csv) · [Client files](client/)
- [English manual translation](analysis/YQS-Customer-Guide-Translation.md) · [Chinese manual, redacted PDF](analysis/evidence/YQS-Customer-Guide-public.pdf)
- [VM snapshots, signature checks, and static evidence](analysis/evidence/README.md) · [Progress log](PROGRESS.md)
- [Local removal script](analysis/Remove-YQSClient.ps1). The default run previews what would be removed. Use `-Quarantine` to move the matching files to a reversible quarantine folder.
