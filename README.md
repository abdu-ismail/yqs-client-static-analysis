# YQS Client and CoinRiver Server research

YQS is a Windows system for running an internet café. Customers use the client to sign in, check their balance, and manage a session. Café staff use CoinRiver Server to manage accounts, prices, payments, and connected workstations. This project compares two client builds and one server download using the program files, the vendor's 131-page manual, and evidence from a Windows 11 test VM.

**The five-minute restart loop was resolved on the test VM.** Deleting the program folder left `p2prt.sys` loaded from the Windows driver directory. Both clients ship the same driver, and its code can restart Windows after a 300-second countdown. The operator confirmed the resets stopped after removal. [Investigation and recovery](analysis/YQS-Five-Minute-Restart-Investigation.md) · [Driver analysis](analysis/YQS-P2PRT-Driver-Analysis.md)

> This is an independent research archive of third-party software. Both clients include a driver that can restart Windows. Use an isolated test VM you administer if you choose to run any of the files. See the [package disclaimer and inventory](packages/README.md).

## Start here

| If you want to know… | Read |
|---|---|
| What caused the five-minute Windows restarts and how we traced it | [Restart investigation](analysis/YQS-Five-Minute-Restart-Investigation.md) and [driver analysis](analysis/YQS-P2PRT-Driver-Analysis.md) |
| Where to find both clients and the server | [Package downloads and disclaimer](packages/README.md) |
| What the server contains and what staff can do from it | [Server static review](analysis/YQS-Server-Static-Review.md) |
| How CoinRiver got past the recurring database setup screen | [Working SQL setup on the Windows 11 VM](analysis/YQS-Server-SQL-Setup-Troubleshooting.md) |
| What each CoinRiver database table holds | [English table directory and column map](analysis/coinriver-table-catalog/README.md) |
| Which files and versions differ between the downloads | [Package comparison](analysis/YQS-Online-Download-Comparison.md) |
| Why YQS keeps starting with Windows | [VM comparison](analysis/evidence/vm/YQS-First-Run-Comparison.md) and [startup recovery](analysis/lab/README.md#recover-if-yqs-starts-at-windows-sign-in) |
| How a customer, cashier, or owner uses the system | [Manual summary](analysis/YQS-Customer-Guide-Summary.md) and [English translation](analysis/YQS-Customer-Guide-Translation.md) |
| What the security findings mean | [Client security review](analysis/YQS-Security-Review.md) and [server findings](analysis/YQS-Server-Static-Review.md#security-and-reliability-findings) |
| Which scripts run administrative tasks and what external services the files reference | [Offline follow-up](analysis/YQS-Offline-Follow-Up.md) and [download hash inventory](analysis/evidence/YQS-online-download-inventory.csv) |

## Packages reviewed

| Package | Version evidence | Contents |
|---|---|---|
| Original workstation client | `yqsclient.exe` reports **26.5.8.0**. | **491 files** in the [client folder](client/). Every file matched the original 7z archive by SHA-256. [Inventory](analysis/YQS-file-inventory.csv) · [Archive manifest](analysis/YQS-archive-manifest.csv) |
| Second workstation client | `yqsclient.exe` reports **25.9.25.1030**, an older-numbered build. | **309 files** in the [versioned client folder](packages/yqs-client-25.9.25.1030/). Of the paths shared with the original client, **174 files are identical** and **88 differ**, including the main executable and launcher. The embedded browser is identical. [Package comparison](analysis/YQS-Online-Download-Comparison.md#what-differs) |
| CoinRiver Server | `coinserver.exe` reports **1.00**. The bundled SQL installer reports **9.00.1399.06**. | **251 of 261 reviewed files** are in the [server folder](packages/coinriver-server/). It includes the 32-bit staff console, SQL Server installer, SQL scripts, and workstation and device helpers. The original database, setup logs, and selected settings and license files were excluded. [Package contents and exclusions](packages/README.md) |

The package comparison uses static inspection. The earlier VM snapshots cover the original client before launch, while it was open, and after exit. The restart investigation also draws on guest boot and launch records and VMware logs. The vendor manual describes product workflows that may differ between builds. [VM evidence](analysis/evidence/README.md#windows-test-machine) · [Manual summary](analysis/YQS-Customer-Guide-Summary.md)

**CoinRiver opened on the Windows 11 lab VM** with SQL Server 2005 Express SP4, the attached `wbgl2015` database, and a 32-bit alias routing the VM's computer name to `127.0.0.1:14330`. CoinRiver's Windows Authentication branch uses the computer name, which explains why an INI edit alone did not select the named SQL instance. [Reproduction steps and evidence](analysis/YQS-Server-SQL-Setup-Troubleshooting.md)

## How the client and server work together

- **Customer workstation.** The client presents member sign-in, balance, session controls, purchases, and help requests. The files include Windows programs, an embedded browser, and XML layouts for customer screens. [Client static analysis](analysis/YQS-Client-Static-Analysis.md) · [Manual, pages 126–131](analysis/YQS-Customer-Guide-Translation.md#customer-workstation-client)
- **Front desk.** The server console handles member records, rates, billing, and workstation status. The main executable imports the Visual Basic 6 runtime and references SQL Server. The package includes a database and transaction log, and the manual describes local and optional cloud backup. [Server architecture](analysis/YQS-Server-Static-Review.md#how-the-server-is-put-together) · [Manual summary](analysis/YQS-Customer-Guide-Summary.md)
- **Staff tools.** The manual describes viewing a connected workstation's screen, turning on interaction when permitted, sending notices, restarting workstations, and deploying updates. The package includes a VNC viewer and a separate remote administration utility. The permission checks behind those features remain unverified. [Workstation actions](analysis/YQS-Server-Static-Review.md#what-staff-can-do-to-workstations)
- **Network and devices.** Two server helpers import Windows functions for accepting network connections. MQTT components suggest optional messaging or device integrations. The files leave open which helpers start, what addresses they listen on, and how connections are authenticated. [Server architecture](analysis/YQS-Server-Static-Review.md#how-the-server-is-put-together)

The client is configured to use the café's front-desk server. A separate server installation has its own database and workstation setup. Café accounts and balances belong to the existing server's database. [Sign-in storage](analysis/YQS-Login-Storage.md) · [Café-server requests](analysis/YQS-Cafe-Server-Requests.md)

## Findings

| Finding | What we verified and why it matters |
|---|---|
| **Both clients ship a driver that can force a Windows restart.** | The lab copy matched the driver in both packages. Its 300-second countdown fits the restart interval seen after deleting the program folder. Windows was still loading it from the system driver directory. [Driver analysis](analysis/YQS-P2PRT-Driver-Analysis.md) |
| **The original client set itself to start with Windows.** | Two machine-wide startup entries appeared on launch and stayed after exit. One can run even in Safe Mode. [Before-and-after evidence](analysis/evidence/vm/YQS-First-Run-Comparison.md#startup-finding) |
| **The original client asks for administrator rights and includes old libraries.** | The signed main client and browser request administrator rights. The browser is based on a 2013-era Chromium build, and the bundled network library has published security issues. Administrator rights increase what a flaw in the app could affect. [Client findings](analysis/YQS-Security-Review.md#confirmed-and-conditional-findings) |
| **The server ships an unsupported database installer.** | The bundled SQL Server 2005 Express installer belongs to a product whose support ended in 2016. The package also includes a .NET 2.0 installer and an Internet Explorer 8 library. Which components a deployed server actually uses remains open. [Server findings](analysis/YQS-Server-Static-Review.md#security-and-reliability-findings) |
| **Several core server programs omit Windows protection flags.** | The main console and several helpers lack build flags for address randomization and marking data memory as non-executable. Windows policy may add protections at runtime. [Server findings](analysis/YQS-Server-Static-Review.md#security-and-reliability-findings) |
| **The documentation describes a shared initial operator login.** | Two server settings files have blank login fields. The files reviewed leave open whether this release accepts a shared login on first setup. [Default sign-in check](analysis/YQS-Online-Download-Comparison.md#default-sign-in-check) |
| **Some client web references use plain HTTP.** | The strings point to settings and QR-related features. The VM snapshots recorded brief views of local network state. Which requests were sent and whether they carried private data remain unknown. [Traffic evidence](analysis/YQS-Cafe-Server-Requests.md) |
| **A Windows settings file appeared after the client closed.** | The VM recorded a new 19-byte `barclient.ini`. The original client contains code that saves a workstation administrator setting. The snapshot leaves the file's contents and protections unknown. [Sign-in storage](analysis/YQS-Login-Storage.md) |
| **The server contains the date-format warning shown at startup.** | The exact warning and example are embedded in `coinserver.exe`. The example uses a numeric date and 24-hour time in the form `yyyy-MM-dd HH:mm:ss`. [Server findings](analysis/YQS-Server-Static-Review.md#security-and-reliability-findings) |
| **A helper in both client builds has code to download an executable over plain HTTP.** | The code passes the URL to the Windows download API. The conditions that trigger it and whether the downloaded file is verified or executed remain unknown. [External references](analysis/YQS-Offline-Follow-Up.md#external-references-worth-checking) |

The available evidence documents staff screen viewing and workstation management. Whether a customer can view someone else's screen, bypass billing, issue arbitrary commands, or gain staff access remains unverified. In particular, finding network and program-launch functions in the same file does not establish a path between them. [Server permission questions](analysis/YQS-Server-Static-Review.md#what-further-static-evidence-could-settle)

## Evidence and recovery

- [Evidence index](analysis/evidence/README.md) links all three VM snapshots, the static archive, and offline signature checks. Windows verified signatures for the original client, launcher, browser helper, and an embedded executable. The VM snapshots mask machine identifiers. [Signature notes](analysis/YQS-Security-Review.md#evidence-notes-and-next-validation)
- [Chinese manual PDF](analysis/evidence/YQS-Customer-Guide-public.pdf) retains all 131 pages, with two passages masked. The [English translation](analysis/YQS-Customer-Guide-Translation.md) follows the original page numbers.
- [Startup recovery](analysis/lab/README.md#recover-if-yqs-starts-at-windows-sign-in) explains how to identify the startup entries seen on the test machine. Check the executable path before changing an entry, especially on a different client build.
- [Five-minute restart investigation](analysis/YQS-Five-Minute-Restart-Investigation.md) documents a separate driver startup entry and the operator-confirmed recovery.
- [Local removal script](analysis/Remove-YQSClient.ps1) previews file removal by default. Its `-Quarantine` option moves matching files from the original, inventoried client package to a reversible quarantine folder.
- [Progress log](PROGRESS.md) records the sources examined, checks completed, and questions still open.
