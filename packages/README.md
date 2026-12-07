# YQS and CoinRiver packages

> These are third-party Windows programs archived for independent research. Their publishers retain their rights, and this project has no affiliation with or endorsement from them. The files are provided as-is. Use an isolated test VM you administer if you choose to run them. Both client packages include a driver that can restart Windows, and the server bundles obsolete dependencies. [Driver analysis](../analysis/YQS-P2PRT-Driver-Analysis.md) · [Server findings](../analysis/YQS-Server-Static-Review.md#security-and-reliability-findings)

| Package | Published files | Version evidence |
|---|---:|---|
| [YQS Client 26.5.8.0](../client/) | 491 | `yqsclient.exe` file version. All 491 files match the [original archive manifest](../analysis/YQS-archive-manifest.csv). |
| [YQS Client 25.9.25.1030](yqs-client-25.9.25.1030/) | 309 | `yqsclient.exe` file version. The folder contains the whole inventoried download. |
| [CoinRiver Server](coinriver-server/) | 251 | `coinserver.exe` reports `1.00`. The SQL Server installer reports `9.00.1399.06`. The folder includes the console, helpers, resources, installer components, and SQL scripts. |

SHA-256 hashes and byte counts for the second client and server are in the [download inventory](../analysis/evidence/YQS-online-download-inventory.csv). Every published package file was checked against its inventory. The server's 10 excluded files are listed below. Setting up a working server may require a clean database and fresh configuration. The operator reported [a working two-VM setup](../analysis/lab/README.md#pair-a-client-vm-with-coinriver). Compatibility of each archived build with a fresh server install remains unverified.

| Excluded server files | Basis |
|---|---|
| `database/wbgl2015_Data.MDF`, `database/wbgl2015_Log.LDF` | Database and transaction log that could contain prior installation data. |
| `database/myseting.ini`, `mysetingmr.ini`, `uninstall.ini` | Settings and uninstall metadata with login fields or machine-specific paths. |
| `install/NewEnglishsetup.ci`, `install/NewEnglishsetup.log` | Installer state and log. |
| `CVR100.lic`, `termb.lic`, `Test mail.txt` | License files and mail test data. |
