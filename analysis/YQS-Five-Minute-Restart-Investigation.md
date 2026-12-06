# How we traced the YQS five-minute restart loop

**Resolved on the Windows 11 test VM on December 6, 2026.** Windows kept restarting after the YQS program folder was deleted. `p2prt.sys`, a driver from the client package, was still loaded from the Windows driver directory. Its code can request a restart after five minutes. The operator reported that the VM stopped restarting after the remaining installation was removed. [Static driver analysis](YQS-P2PRT-Driver-Analysis.md)

## What we checked

| Step | Evidence and result |
|---|---|
| **Separated the restart loop from the earlier sign-in issue.** | The original first-run snapshots showed YQS writing Run and RunOnce entries. During the later reboot investigation, the operator found no active YQS startup value. The driver was registered separately, so the desktop startup check could miss it. [Earlier first-run comparison](evidence/vm/YQS-First-Run-Comparison.md#startup-finding) |
| **Compared Windows and VMware logs.** | Windows Event 6008 recorded unexpected shutdowns about five minutes apart. The Event 1074 record in the supplied excerpt names the Windows Start menu for a manual restart. Wininit Event 19 reports that no new virtualization-based security timer was needed. `vmware.log` recorded repeated guest hard resets, generally about five minutes after a guest pending-reboot status marker. The marker provided a timing reference. |
| **Checked other likely sources.** | The VM still restarted after VMware Tools was stopped. `shutdown.exe /a` returned 1116, meaning Windows had no pending shutdown that the command could cancel. The service and process lists examined identified ordinary Windows services. The search found no YQS-named scheduled task, ordinary service, or service-crash event explaining the resets. |
| **Read the boot capture.** | `Bootlog.pml` had an incomplete index. Its readable portion contained 2,345,399 consecutive events, including 145 process creations. No YQS executable or `shutdown.exe` started in that roughly 46-second window. Windows queried old YQS paths during startup. The capture ended more than four minutes before the next reset. |
| **Reviewed six Windows Prefetch records.** | The files record launches of the client, launcher, both installers, `drvdec.exe`, and `shutdown.exe`. The `drvdec.exe` record shows the helper ran around three minutes after the client installer and referenced `dirprt.sys`, `kbdlck.sys`, and `p2prt.sys` under `Windows\System32\drivers`. The three `shutdown.exe` starts occurred in one reboot interval, consistent with the operator's abort attempts. Prefetch does not record the arguments or requester. |
| **Found the part that stayed installed.** | A `Win32_SystemDriver` query in the guest showed `dirprt` and `p2prt` both `Running` with `StartMode: System` from `C:\Windows\System32\drivers`. The lab copy of `p2prt.sys` matched the resource embedded in `drvdec.exe` from both clients. Its code supplies a five-minute reset mechanism consistent with the observed timing. [Driver analysis](YQS-P2PRT-Driver-Analysis.md) |

## Recovery and limits

The operator changed `p2prt` to `StartMode: Disabled`. Windows still showed it as `Running` at that point because changing the startup setting affects future boots and leaves the current driver loaded. The operator then confirmed removal and reported that the reboot loop had stopped. The exact final file and service inventory was outside the supplied results.

The file listing showed copies under a lab folder, Downloads, and `C:\yqsclient`. Their sizes were consistent with two client builds. The surviving system-start driver explains the reboot loop without evidence that YQS replicated its program folder. The repeated reset was diagnosed on the VM. The operator's report of a similar symptom on a café workstation remains unverified.

The raw Procmon capture, Prefetch files, driver copy, and host logs are retained as local evidence. The published record contains the observations above and the matching binary hashes. [Evidence index](evidence/README.md)
