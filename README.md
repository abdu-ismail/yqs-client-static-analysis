<h1 align="center">YQS Client &amp; CoinRiver Server</h1>

<p align="center"><strong>An independent look at the Windows software behind an internet café.</strong></p>

<p align="center">
  <a href="#what-yqs-does">What YQS does</a> ·
  <a href="#main-findings">Findings</a> ·
  <a href="#packages">Packages</a> ·
  <a href="#windows-lab">Windows lab</a> ·
  <a href="#research-library">Research library</a> ·
  <a href="#contributing">Contributing</a>
</p>

---

YQS (摇钱树网吧管理软件) manages internet café computers. Customers use **YQS Client** to sign in, check their balance and manage a session. Staff use **CoinRiver Server** to handle accounts, rates, payments and workstations.

This project compares **two client builds and one server package**, translates the **131-page vendor guide**, and records what happened in a Windows 11 lab. It includes a [directory of all 130 application database tables](analysis/coinriver-table-catalog/README.md) with English descriptions and column maps.

> **If Windows restarts about every five minutes after you delete YQS**, start with the [restart investigation and recovery](analysis/YQS-Five-Minute-Restart-Investigation.md#recovery-and-limits). On the test VM, a YQS driver remained loaded after the program folder was deleted. The operator reported that the restarts stopped after removal.

## What YQS does

| Area | What the guide and files show |
| --- | --- |
| Customer sessions | Sign in, check time and balance, put a session on standby, change workstations, request help and check out. |
| Front-desk billing | Create temporary or member accounts, top up balances, set rates by zone or time, and reconcile payments at shift handover. |
| Workstation management | See which stations are online, send notices, deploy client updates and restart workstations. The guide also describes screen viewing by staff and an option for authorized interaction. |
| Shop and reports | Manage merchandise and rentals, record inventory changes, print receipts and review sales and shift reports. |
| Optional integrations | The manual describes QR payments, face sign-in and cloud reporting. The files also contain components for device and speaker integrations. |

[Customer guide summary](analysis/YQS-Customer-Guide-Summary.md) · [English translation](analysis/YQS-Customer-Guide-Translation.md) · [Original Chinese guide, public copy](analysis/evidence/YQS-Customer-Guide-public.pdf)

<details>
<summary>See the CoinRiver balance top-up screen</summary>

![CoinRiver balance top-up dialog with account, balance and payment fields](images/Screenshot%202026-12-06%20171234.png)

</details>

## Main findings

| Finding | What the evidence shows |
| --- | --- |
| **Windows restarted every five minutes after folder deletion.** | Windows was still loading `p2prt.sys` from the system driver directory. The copy from the VM matches the driver in both client packages, and the driver's code can request a restart after 300 seconds. The operator reported that the loop ended after removal. [Investigation](analysis/YQS-Five-Minute-Restart-Investigation.md) · [Driver analysis](analysis/YQS-P2PRT-Driver-Analysis.md) |
| **The original client set itself to start with Windows.** | Two Windows startup entries appeared during the first launch and remained after exit. One is marked to run even in Safe Mode. The five-minute restart involved a separate driver entry. [Before-and-after evidence](analysis/evidence/vm/YQS-First-Run-Comparison.md#startup-finding) · [Startup recovery](analysis/lab/README.md#recover-if-yqs-starts-at-windows-sign-in) |
| **Core programs rely on old Windows components.** | The client requests administrator rights and includes a Chromium browser from the 2013 era. The server ships a SQL Server 2005 installer and other legacy components. Several server programs were built without standard Windows memory protections enabled in their files. [Client findings](analysis/YQS-Security-Review.md#confirmed-and-conditional-findings) · [Server findings](analysis/YQS-Server-Static-Review.md#security-and-reliability-findings) |
| **One helper can download a program over unencrypted HTTP.** | The same helper in both client builds contains a download call. When it runs, whether it checks the downloaded file and what it does next remain open. The packages also reference external services for possible payments, settings and face processing. [Scripts and external references](analysis/YQS-Offline-Follow-Up.md#external-references-worth-checking) |
| **Accounts and settings live in different places.** | CoinRiver stores membership, billing and operator records in its database. The manual describes an initial operator login. The client's code saves a workstation administrator setting, and a settings file appeared on the VM after exit. Its contents were outside the capture. [Sign-in storage](analysis/YQS-Login-Storage.md) · [Initial sign-in check](analysis/YQS-Online-Download-Comparison.md#default-sign-in-check) · [Account table fields](analysis/coinriver-table-catalog/README.md#customer-account-and-operator-fields) |
| **The client packages have a server IP setting.** | Both builds contain a `ServerIP` label. The supplied copies had no saved site address that could be recovered from the available files. The lab used a private address chosen during setup. [Server address and traffic evidence](analysis/YQS-Cafe-Server-Requests.md) |
| **Two startup prompts are documented.** | The date-format warning in the server executable shows a numeric date and a 24-hour clock. The recurring database chooser on the lab VM cleared after the database was attached and the old console was pointed at the running SQL instance. [Date-format finding](analysis/YQS-Server-Static-Review.md#security-and-reliability-findings) · [Working database setup](analysis/YQS-Server-SQL-Setup-Troubleshooting.md) |

**What remains open.** The files show staff management features and possible connections. The checks have yet to establish whether a customer can perform staff actions, what the optional services actually send, or how every client/server version combination behaves. [Permissions review](analysis/YQS-Server-Static-Review.md#what-further-static-evidence-could-settle) · [Defensive patch plan](analysis/YQS-Security-Review.md#confirmed-and-conditional-findings)

## Packages

| Package | What is included |
| --- | --- |
| [YQS Client 26.5.8.0](client/) | **491 files**, matched byte for byte against the original 7z archive. This is the client used in the first-run VM snapshots. |
| [YQS Client 25.9.25.1030](packages/yqs-client-25.9.25.1030/) | **309 files** from the second download. The main program and launcher differ from 26.5.8.0, and the embedded browser matches. |
| [CoinRiver Server](packages/coinriver-server/) | **251 of 261 reviewed files**, including the staff console, installer components, SQL scripts and workstation helpers. The identity of the 10 excluded files, including the original database and some settings, is in the package index. |

[Package index and disclaimer](packages/README.md) · [Version comparison](analysis/YQS-Online-Download-Comparison.md) · [Original client archive hashes](analysis/YQS-archive-manifest.csv) · [Second client and server inventory](analysis/evidence/YQS-online-download-inventory.csv)

## Windows lab

The lab operator reported a working CoinRiver console and a second VM connected as a client. The exact client build used for that pairing was not recorded. Use disposable Windows VMs you administer, take snapshots and connect them on a private network.

1. **Start the server.** The working lab used SQL Server 2005 Express SP4 with the `wbgl2015` database attached. A local connection setting routed the old console to the SQL instance on the same VM. The original database files are outside the published package. [Working setup and troubleshooting](analysis/YQS-Server-SQL-Setup-Troubleshooting.md)
2. **Connect a client.** Put both VMs on the same private VMware LAN segment. The lab used `192.168.77.20` for CoinRiver and `192.168.77.10` for the workstation. Set CoinRiver's LAN address and enter the server IP in the client's **Advanced Settings**, then check the workstation list. The run sheet explains the client administrator sign-in and a test notice. [Two-VM pairing](analysis/lab/README.md#pair-a-client-vm-with-coinriver)
3. **Collect evidence.** Use the state collector for before-and-after observations and Wireshark on the lab adapter for traffic. The guide includes filters for the client/server pair and how to match connections to a Windows process. [VM run sheet](analysis/lab/README.md) · [Wireshark filters](analysis/lab/README.md#wireshark-inside-the-guest)
4. **Recover the VM if needed.** The [startup notes](analysis/lab/README.md#recover-if-yqs-starts-at-windows-sign-in) cover automatic launch. The [restart investigation](analysis/YQS-Five-Minute-Restart-Investigation.md#recovery-and-limits) covers the separate driver problem. The [PowerShell removal helper](analysis/Remove-YQSClient.ps1) previews matching client files by default and can move them to a reversible quarantine.

## Research library

| Topic | Where to look |
| --- | --- |
| **What the software is made of** | The client includes Windows programs, an embedded browser and screen layouts stored in XML files. CoinRiver uses a Visual Basic 6 console and a SQL Server database. [Client files](analysis/YQS-Client-Static-Analysis.md) · [Server components](analysis/YQS-Server-Static-Review.md) · [File inventory](analysis/YQS-file-inventory.csv) |
| **What the database stores** | [All 130 table descriptions and column maps](analysis/coinriver-table-catalog/README.md). The catalog draws 85 table layouts from the database and reconstructs 45 from SQL embedded in the programs. |
| **Restart and recovery evidence** | [Five-minute restart investigation](analysis/YQS-Five-Minute-Restart-Investigation.md) · [Client restart and Safe Mode analysis](analysis/YQS-Client-Restart-Trace.md) · [Driver analysis](analysis/YQS-P2PRT-Driver-Analysis.md) |
| **Traffic, scripts and permissions** | [What the client files suggest about server requests](analysis/YQS-Cafe-Server-Requests.md) · [Script and external-service review](analysis/YQS-Offline-Follow-Up.md) · [Client security review and patch plan](analysis/YQS-Security-Review.md) |
| **Raw material behind the reports** | [Evidence index](analysis/evidence/README.md) · [Three VM snapshots](analysis/evidence/README.md#windows-test-machine) · [Signature checks and static evidence archive](analysis/evidence/README.md#files-and-signatures) · [Progress log](PROGRESS.md) |

The public evidence contains the vendor guide with two passages masked, offline signature checks and VM snapshots with machine-specific details masked. The reports identify which findings came from files on disk, the manual or an actual lab run.

## Contributing

[Open an issue](https://github.com/abdu-ismail/yqs-client-static-analysis/issues/new) with the build, Windows version, what you observed and the file or log that supports it. Remove account details, private paths and credentials from screenshots and logs before posting.

## Third-party software

This is an independent research archive. YQS and CoinRiver belong to their respective publishers, and the archived files are provided as-is. See the [package disclaimer](packages/README.md) before running any of the software.
