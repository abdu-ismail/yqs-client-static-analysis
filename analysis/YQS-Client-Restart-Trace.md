# YQS client restart trace

I compared downloaded YQS Client **25.9.25.1030** with the repository client **26.5.8.0**. I disassembled selected routines and decoded the language resources from copies on disk. UPX unpacked copies of the repository executable and resource libraries. Neither client was run.

## Confirmed behavior in both builds

| Finding | Evidence |
|---|---|
| **The client checks for Safe Mode at startup.** | `yqsclient.exe` calls `GetSystemMetrics(SM_CLEANBOOT)` and checks for ordinary Safe Mode. I traced the branch into the Safe Mode uninstall flow in both builds. [Microsoft system metrics](https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-getsystemmetrics) |
| **Declining the initial Safe Mode uninstall prompt can power off Windows.** | The Safe Mode path loads the uninstall confirmation from string 72. When the confirmation is declined, both builds reach a native shutdown routine that requests power-off. That matches an abrupt shutdown after declining the prompt. Power-off and reboot are distinct actions. |
| **The uninstall flow advertises an immediate or five-minute restart.** | String 348 in both copies of English `res409.dll` and Simplified Chinese `res804.dll` tells the user that choosing Yes requests an immediate restart and choosing No forces one after five minutes. The client loads string 348 after the user confirms the initial uninstall. The five-minute wording belongs to this second prompt. |
| **The uninstaller creates and launches a cleanup batch file.** | The two executables contain a template for `selfdel.bat`. The code records the restart-prompt choice and selects one of two templates. The immediate-restart template calls Windows shutdown with a three-second delay. The other template contains cleanup steps and no shutdown command. The notice alone does not identify the code responsible for the five-minute branch. |
| **Both builds have a separate forced-reboot routine.** | The executable can request a native Windows reboot, with an `ExitWindowsEx` forced-reboot path also present. These calls establish that YQS can restart Windows. I did not establish a caller that reaches this routine every five minutes after the process is stopped or the installation folder is deleted. [Microsoft shutdown flags](https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-exitwindowsex) |

## What this explains

The Safe Mode prompt and shutdown are implemented in the client. The five-minute interval also appears explicitly in its uninstall UI. I did not find evidence that deleting the folder necessarily queues that uninstall workflow or that the client copies itself. A remaining helper, generated cleanup script, startup registration, or a separately configured workstation policy would need evidence from the affected VM to connect the repeated hard resets to YQS.

I checked two competing leads. The `barrms.exe` service installation code configures recovery to restart its own service after five seconds, as opposed to rebooting Windows after five minutes. The decimal value `300000` appears in initialization routines in the repository launcher and `drvdec.exe`. The surrounding code resembles MFC application recovery setup. I found no connection between either occurrence and an operating system restart. [MFC application recovery](https://learn.microsoft.com/en-us/cpp/mfc/reference/cwinapp-class)

## Artifact references

The values below are preferred image addresses in the disassembly. The repository executable's locations are from its unpacked analysis copy.

| Artifact | Safe Mode check | Decline calls native shutdown | Separate Windows reboot call |
|---|---|---|---|
| Downloaded `yqsclient.exe` 25.9.25.1030 | `0x40755D` | `0x40A261` | `0x446856` |
| Repository `yqsclient.exe` 26.5.8.0 | `0x407C94` | `0x4098D2` | `0x45E55C` |

## Five-minute countdown in the bundled driver

Both packages contain the same `drvdec.exe` by SHA-256. Its resource 131 embeds a native Windows driver that identifies itself as `p2prt`. Disassembly shows that driver initialization sets a countdown to **300** and starts a kernel thread. The thread waits one second per iteration and can call `NtShutdownSystem` with the reboot action when the countdown expires. The embedded driver SHA-256 is `742b11de1f49e482b928ca930d868e935c52f2fb9c389cd68854e930f65a95ed`.

The affected VM reported `p2prt.sys` and `dirprt.sys` active with system-start registration after the client folder was deleted. The guest's `p2prt.sys` exactly matches the embedded driver. The operator reported that the resets stopped after removal. The loaded driver is the best-supported cause of the repeated five-minute hard resets. [Driver analysis](YQS-P2PRT-Driver-Analysis.md) · [VM investigation and recovery](YQS-Five-Minute-Restart-Investigation.md)
