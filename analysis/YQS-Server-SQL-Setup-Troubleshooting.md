# Running CoinRiver Server on the Windows 11 lab VM

**Confirmed on December 6, 2026.** The operator reached the CoinRiver console after attaching `wbgl2015` and routing the console's Windows Authentication connection to `SQLEXPRESS` through a 32-bit SQL client alias.

## Working configuration

| Component | What worked |
|---|---|
| Console | `C:\Program Files\coinserver\coinserver.exe`, run from its install directory. |
| SQL Server | SQL Server 2005 Express SP4, build `9.00.5000.00`, installed separately as `SQLEXPRESS`. |
| Database | `wbgl2015`, attached from working copies of `wbgl2015_Data.MDF` and `wbgl2015_Log.LDF`. SQL returned database ID `5` on this instance. |
| Authentication | `sqlconnect=0` in `[sourcedb]` in `database/myseting.ini`, with access for the VM Windows login. The SQL-mode value in the working INI was `sql=1`. |
| 32-bit client alias | The VM's bare computer name mapped to `127.0.0.1:14330` over TCP. `SQLEXPRESS` listened on that address. |

## Reproduce the setup on a lab VM

Start with the original CoinRiver server download and a running `MSSQL$SQLEXPRESS` service. The two database files and the original `database/myseting.ini` were kept out of the public package. [Package contents](../packages/README.md)

1. **Attach the database.** Copy [Attach-YQSDatabase.ps1](lab/Attach-YQSDatabase.ps1) to `C:\YQSLab` in the VM. Run the command in an administrator PowerShell using a Windows login with SQL database creation rights. The script copies the MDF and LDF before attaching them. [Microsoft database attach instructions](https://learn.microsoft.com/en-us/sql/relational-databases/databases/attach-a-database)

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:\YQSLab\Attach-YQSDatabase.ps1 -SourceFolder 'C:\Program Files\coinserver\database'
   ```

2. **Check access under the account that will launch CoinRiver.** Connect to `.\SQLEXPRESS` with Windows Authentication and query `SELECT HAS_DBACCESS(N'wbgl2015');`. A result of `1` confirms access. If SQL returns error 916, have a SQL administrator map the Windows login to the database. On this VM, the [database access repair script](lab/Repair-YQSDatabaseAccess.ps1) used SQL Server's single-user recovery mode to map the login and grant read access, then restarted the service normally. It requires a local Windows administrator account. Close the console and SQL viewer before using recovery mode. [Microsoft error 916 reference](https://learn.microsoft.com/en-us/sql/relational-databases/errors-events/mssqlserver-916-database-engine-error) · [Microsoft SQL administrator recovery instructions](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/connect-to-sql-server-when-system-administrators-are-locked-out)

   Copy the repair script into `C:\YQSLab` if it is needed. Run the command from an administrator PowerShell under the same Windows account that will launch CoinRiver. If the viewer uses a different account, supply that account name instead of `(whoami)`.

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:\YQSLab\Repair-YQSDatabaseAccess.ps1 -ViewerLogin (whoami)
   ```

3. **Route the computer name to SQL Express.** Check that `[sourcedb]` in `C:\Program Files\coinserver\database\myseting.ini` contains `sql=1` and `sqlconnect=0`. Back up the file before editing it. Copy [Set-CoinRiverTcpAlias.ps1](lab/Set-CoinRiverTcpAlias.ps1) to `C:\YQSLab` and run this in administrator PowerShell. With `-EnableLoopback`, the script sets up `127.0.0.1:14330` and restarts `SQLEXPRESS` if it finds no local TCP listener. It verifies the database through the alias before keeping the alias. [Microsoft TCP/IP settings](https://learn.microsoft.com/en-us/sql/tools/configuration-manager/tcp-ip-properties-ip-addresses-tab) · [Microsoft TCP alias settings](https://learn.microsoft.com/en-us/sql/tools/configuration-manager/creating-a-valid-connection-string-using-tcp-ip)

   ```powershell
   & "$env:WINDIR\SysWOW64\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File C:\YQSLab\Set-CoinRiverTcpAlias.ps1 -EnableLoopback
   ```

   The successful run reported that `SQLEXPRESS` was listening on `127.0.0.1:14330` and printed `CoinRiver startup connection verified` with `wbgl2015` ID `5`.

4. **Open the installed console.** Close any open `Choose Database` window and launch the console from its installation directory.

   ```powershell
   Start-Process -FilePath 'C:\Program Files\coinserver\coinserver.exe' -WorkingDirectory 'C:\Program Files\coinserver'
   ```

## Why the setup window kept returning

| Evidence | What it established |
|---|---|
| Windows Application log and SQL version query | The bundled SQL Server 2005 installer, build `9.00.1399.06`, logged a service-start failure with Windows error `0x42B` (`1067`). The separately installed engine answered queries as `9.00.5000.00`. [Microsoft SQL Server build history](https://learn.microsoft.com/en-us/sql/database-engine/install-windows/latest-updates-for-microsoft-sql-server#sql-server-2005) |
| `DB_ID(N'wbgl2015')`, `HAS_DBACCESS`, and the direct open attempt | The first connection could reach SQL Server, but the database ID came back blank. After attaching the files, the database was `ONLINE` and `MULTI_USER`, and the viewer got error `916`. Restoring database access fixed the viewer. |
| `language.lpk`, `MsdeSetup.exe`, `FrameWorkSetup.exe`, and the VM process list | The language file contains the waiting caption. `MsdeSetup.exe` contains the exact **No database is currently selected** text and the **I have installed SQL SERVER** button. The helper was the only related process still visible during the chooser. Its existing-server path writes `sql=1` to `database/myseting.ini`. The console can call `FrameWorkSetup.exe`, which references the chooser. |
| `coinserver.exe` and the installed INI | In the Windows Authentication branch (`sqlconnect=0`), the console skips `dbname`, calls `GetComputerNameA`, and uses the bare computer name as `Server=`. The branch that reads `dbname` requires `sqlconnect=1`. The startup check connects to `master` through `SQLOLEDB.1` and looks for `wbgl2015`. Editing `dbname` without changing authentication left the console using the bare computer name. |
| [32-bit diagnostic](lab/Test-CoinRiverStartup.ps1) and the alias tests | The installed INI had the expected settings, there was no per-user `VirtualStore` copy, and the legacy provider opened `wbgl2015` when given `.\SQLEXPRESS` directly. The Named Pipes route failed. The TCP alias made the computer-name connection reach the same database, and the operator confirmed the console opened. |

`coinserver.exe` was 33,447,936 bytes. The SHA-256 of the inspected copy is `51428f5aceefc5d159ea1cc9aa9fc0f5e06f857b740e3d8cec8e8b18b608f1e7`. Its Windows Authentication branch starts at preferred image address `0x1021029` and calls the computer-name routine at `0x10434A0`. [Download inventory](evidence/YQS-online-download-inventory.csv)

The successful run confirms that this console opened on the lab VM with the configuration above. The operator later reported a [successful connection from a separate client VM](lab/README.md#pair-a-client-vm-with-coinriver). The exact client build used for that pairing, a clean install from the public archive, and support for newer SQL Server versions remain unverified.

## SQL administrator access on the lab VM

The viewer could open `wbgl2015` even though SQL reported `IsSqlAdmin=0`. The instance also reported `WindowsOnly=1` and `sa` as enabled. Windows-only authentication blocks SQL password sign-in under that configuration. If an instance administrator account is unavailable, [Restore-CoinRiverSqlAdmin.ps1](lab/Restore-CoinRiverSqlAdmin.ps1) uses SQL Server's local single-user recovery mode, disables the built-in SQL login, and grants SQL administrator rights to the Windows administrator running the script. It verifies the result after restarting normally. Its restart and cleanup paths were tested with simulated service and SQL calls. A VM run of this script remains unverified. [Microsoft's administrator recovery guidance](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/connect-to-sql-server-when-system-administrators-are-locked-out)
