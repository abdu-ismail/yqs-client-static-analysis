# YQS `p2prt.sys` driver analysis

**The driver recovered from the VM is the same driver packaged with both YQS clients.** Its code contains a 300-second countdown that can end in a Windows restart. The VM was loading that driver after the client folder was deleted. The operator reported that the resets stopped after removal. [Restart investigation](YQS-Five-Minute-Restart-Investigation.md)

## File identity

| Item | Evidence |
|---|---|
| Lab file | `p2prt.sys` from the VM's `C:\Windows\System32\drivers` directory. It is a 15,608-byte native 64-bit Windows driver. |
| Matching package file | Resource 131 in `drvdec.exe` from [YQS Client 26.5.8.0](../client/drvdec.exe) and [YQS Client 25.9.25.1030](../packages/yqs-client-25.9.25.1030/drvdec.exe). The lab file and the extracted resource have identical SHA-256 hashes. |
| Authenticode | Windows reported a valid embedded signature on the lab file. The signer is `郑州易灵信软件有限公司`. This is the signature verification result on the analysis machine. Driver-loading rules depend on the Windows installation. |
| SHA-256 of `p2prt.sys` | `742b11de1f49e482b928ca930d868e935c52f2fb9c389cd68854e930f65a95ed` |
| SHA-256 of both copies of `drvdec.exe` | `03c2fddf990b462053f94fdc9bfb9d3af800ef2e2113e9fe1079b8c3cce56ba0` |

## What the driver does

| Finding | Basis |
|---|---|
| **The driver can restart Windows on a five-minute countdown.** | In `p2prt.sys`, the initialization routine sets a counter to 300 and starts a system thread with `PsCreateSystemThread`. The thread waits in one-second intervals through `KeDelayExecutionThread`. The countdown path can reach `NtShutdownSystem` with the reboot action. This finding comes from following the code, including the call sites. |
| **It has code for mediating access to processes.** | `p2prt.sys` imports `PsProcessType`, `PsGetProcessId`, `ObRegisterCallbacks`, and `ObUnRegisterCallbacks` from `ntoskrnl.exe`. The driver calls the registration routine. This suggests a role in controlling what other programs can do to selected processes. Which protections were active in the VM remains unverified. |
| **Windows could load it after the program folder was deleted.** | The guest's driver listing showed `p2prt` running in System start mode from `C:\Windows\System32\drivers\p2prt.sys`. Windows loads drivers in that mode during system initialization, before desktop startup entries are processed. [Restart investigation](YQS-Five-Minute-Restart-Investigation.md#what-we-checked) |
| **The helper carries two other drivers.** | `drvdec.exe` contains resource 129, whose extracted binary contains the `DIRPRT` name and a file-system filter driver description, and resource 130, which identifies itself as the `kbdlck` keyboard locker. The guest listing also showed `dirprt` running. The verified countdown is in resource 131, `p2prt`. |

The driver explains why a reset could happen without a new YQS window or a `shutdown.exe` process. Its timing, loaded state, hash match, and the recovery result make it the best-supported cause for this VM. The trace ended before the reset, so it leaves the exact caller at that moment unrecorded. The driver analysis leaves open which client actions set or clear the countdown in normal operation. [VM timeline and evidence](YQS-Five-Minute-Restart-Investigation.md)

Both main client executables also implement a Safe Mode uninstall prompt and have their own Windows shutdown paths. Those are separate from the driver countdown. [Client restart trace](YQS-Client-Restart-Trace.md)
