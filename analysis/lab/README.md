# YQS Windows VM observation

Use this run sheet to compare the [static findings](../YQS-Client-Static-Analysis.md) and the [customer guide](../YQS-Customer-Guide-Summary.md) with observed behavior. The first pass covers the supplied client by itself. A second pass with a matching server on a private lab network covers sign-in and the features that depend on a server.

## Prepare the guest

1. Open the disposable Windows guest in VMware Workstation. If VMware asks for the VM password, enter it in VMware.
2. For the first pass, disconnect the VM's network adapter in VMware. The Windows 11 x64 VM configuration lists a NAT adapter, and a VPN still permits outbound traffic. For a later two-VM run, put only the test server and client on a private LAN segment. [VMware Workstation networking documentation](https://s3-us-west-1.amazonaws.com/ptab-filings%2FIPR2024-01191%2F1051#page=112)
3. Copy the [client folder](../../client/) and [collector](Collect-YQSState.ps1) into `C:\YQSLab` in the guest. The original run staged these files on a read-only virtual disc. Disconnect any virtual disc and disable clipboard sharing, drag-and-drop, and shared folders before running the client. Take a clean VMware snapshot after staging the files.
4. If collecting a trace, stage the official Process Monitor utility before disconnecting and open it **in the guest**. Clear its display and start recording before launching YQS. Process Monitor records filesystem, Registry, and process activity, including activity that ends before a state snapshot. [Microsoft Process Monitor](https://learn.microsoft.com/en-us/sysinternals/downloads/procmon)

## First pass

Open 64-bit PowerShell in the guest. If Windows limits some observations to elevated sessions, use an administrator PowerShell window in the guest to run the collector. The collector reads the selected state and writes one JSON snapshot per invocation. The command below sets `RemoteSigned` for the new PowerShell process. If script execution is still blocked, use `Get-ExecutionPolicy -List` to check whether Group Policy is controlling it. [Microsoft execution policies](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_execution_policies?view=powershell-5.1)

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File C:\YQSLab\Collect-YQSState.ps1 -Phase baseline
```

From the VMware console, start `C:\YQSLab\client\yqsclient.exe` and record what happens, including the time, any Windows prompt, and the first screen or error. If Windows SmartScreen blocks the launch, record that as the result and handle the prompt manually. Once the first screen settles, collect another snapshot. Then close the app normally, if possible, and collect a third.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File C:\YQSLab\Collect-YQSState.ps1 -Phase first-launch
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File C:\YQSLab\Collect-YQSState.ps1 -Phase after-exit
```

Run the two collection commands at the corresponding points in the test. If a screen lock prevents returning to PowerShell, note what appeared and keep the trace if you can end the session normally. The VMware snapshot gives you a clean starting point for another run. Compare `yqslauncher.exe` in a separate run from that same starting state if you need to settle which entry point starts which processes.

Save the Process Monitor capture as a PML inside the guest. Use Process Tree to find the selected YQS executable and any child processes. For sharing, export a filtered CSV with time, process, PID, operation, path, and result. Omit event detail and command-line fields that may contain passwords or account data. Keep the raw PML private.

## Wireshark inside the guest

For a client/server pass, capture on the guest's Ethernet interface attached to the private lab segment. Start with the capture filter blank so that discovery and retries are available for review. Enter the expressions below in the **display filter** toolbar after starting the capture. Start with a short baseline, then record the time of each YQS action. If the virtual adapter is disconnected, an empty Ethernet capture is expected. Select the Npcap loopback interface separately to observe same-guest connections. [Wireshark display filters](https://www.wireshark.org/docs/wsug_html_chunked/ChWorkBuildDisplayFilterSection.html) · [Npcap loopback support](https://npcap.com/guide/npcap-devguide.html)

Replace `192.168.77.10` and `192.168.77.20` with the actual private client and server IPv4 addresses from your lab.

| Look for | Display filter |
|---|---|
| Traffic involving the client | `ip.addr == 192.168.77.10` |
| Traffic between the two lab guests | `ip.addr == 192.168.77.10 && ip.addr == 192.168.77.20` |
| TCP connections the client tries to open | `ip.src == 192.168.77.10 && tcp.flags.syn == 1 && tcp.flags.ack == 0` |
| Plain DNS questions from the client | `ip.src == 192.168.77.10 && dns.flags.response == 0` |
| TLS server names when visible | `ip.src == 192.168.77.10 && tls.handshake.extensions_server_name` |
| Resets, suspected retransmissions, or ICMP messages | `ip.addr == 192.168.77.10 && (tcp.flags.reset == 1 || tcp.analysis.retransmission || icmp)` |

See Wireshark's [TCP](https://www.wireshark.org/docs/dfref/t/tcp.html), [DNS](https://www.wireshark.org/docs/dfref/d/dns.html), and [TLS](https://www.wireshark.org/docs/dfref/t/tls.html) field references. Compare timestamps and local ports with the collector's process IDs. In **Statistics → Conversations**, limit the view to the display filter if needed. For the analysis log, record time, test action, destination IP and port, and whether the connection succeeded. Keep the raw capture in the ignored evidence folder because packet bodies can carry account data.

## Recover if YQS starts at Windows sign-in

In the first observed run, the client added a literal `*yqsclient` value under both machine-wide 32-bit `Run` and `RunOnce` keys. Both values were still present after exit. Look for these two values first. The snapshots recorded their names and did not include the commands stored in them.

From an administrator Command Prompt in the guest, query the two values:

```cmd
reg query "HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run" /v "*yqsclient" /reg:64
reg query "HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\RunOnce" /v "*yqsclient" /reg:64
```

After closing YQS, remove only the matching values that point to YQS, then restart and verify the result:

```cmd
reg delete "HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run" /v "*yqsclient" /reg:64
reg delete "HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\RunOnce" /v "*yqsclient" /reg:64
```

A leading asterisk on a `RunOnce` value allows it to run in Safe Mode. If these values are absent, use the checks below for other startup paths. [Microsoft Run and RunOnce behavior](https://learn.microsoft.com/en-us/windows/win32/setupapi/run-and-runonce-registry-keys) · [Microsoft reg delete reference](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/reg-delete)

1. In the guest, open **Task Manager → Startup apps**. Disable an entry if its executable is confirmed to be YQS. [Microsoft startup app settings](https://support.microsoft.com/en-us/windows/experience/startup-boot/configure-startup-applications-in-windows)
2. If nothing matches there, use Microsoft Sysinternals Autoruns and search for `yqsclient.exe` and `yqslauncher.exe`. For standalone startup entries, confirm the path leads to the YQS folder before unchecking the entry. Keep Windows's shared `Shell` and `Userinit` entries intact while diagnosing an unexpected reference. [Microsoft Autoruns](https://learn.microsoft.com/en-us/sysinternals/downloads/autoruns)
3. To inspect those two machine-wide Winlogon values from the guest's Command Prompt, run the read-only queries below. If either refers to YQS, record the exact result before attempting a repair.

```cmd
reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" /v Shell
reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" /v Userinit
```

After disabling a confirmed entry, restart the guest to verify the result before removing the YQS folder. If the app blocks the desktop, restore a known-clean VMware snapshot after exporting any evidence you want to keep. If the entry is absent and you still need Safe Mode to diagnose a different startup path, choose **Troubleshoot → Advanced options → Startup Settings → Restart → 4 (Safe Mode)** in Windows Recovery. [Microsoft Windows startup settings](https://support.microsoft.com/en-us/windows/experience/startup-boot/windows-startup-settings)

## Coverage to build out

| Pass | Scenario | Evidence to save |
|---|---|---|
| Client only | Launch disconnected, wait at sign-in, open accessible controls, and exit. | Screen result, process tree, file and Registry events, snapshot differences, and any connection attempts that appear in the trace. |
| Client only | Restart from the clean snapshot and test the alternate launcher. Reboot the guest only in a separate pass if checking what persists. | Executable path, process relationships, and whether services, scheduled tasks, or startup settings appear. |
| Private lab | With the matching official YQS server and a test account, observe sign-in, balance, standby/resume, workstation change, and sign-out. | Client and server timestamps, visible results, server-side log events, connection metadata, and resulting state changes. |
| Private lab | Exercise a test recharge, session rate change, cart or rental screen, and staff message using fictional balances and accounts. | One row per action with preconditions, outcome, file or Registry writes, and any matching server record. Payment-provider transactions require their own test environment. |

The collector records running processes, TCP connection and UDP listener metadata, default routes, services, tasks, selected Registry value names, and file sizes and modification times. State snapshots can miss fast activity and changes made and reverted between snapshots. The one-VM run can establish offline startup and failure behavior. Account and billing outcomes require the private server run.

## Bring back the results

Copy the JSON snapshots from `C:\YQSLab\evidence`, plus any filtered trace, screenshots, or timestamped run log. Review them for credentials and identifying details before publishing. The [published first-run comparison](../evidence/vm/YQS-First-Run-Comparison.md) links to the three snapshots from this project.

An analysis entry should give the client build, guest build, network mode, exact action and time, visible result, correlated process, matching file or Registry event, and the confidence in the association.
