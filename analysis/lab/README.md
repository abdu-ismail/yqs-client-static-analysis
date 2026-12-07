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

## Pair a client VM with CoinRiver

This setup uses two guests on the same VMware Workstation host. The CoinRiver console and its local SQL connection were verified separately. The user reported that pairing the two guests worked. The exact client build used for the successful run was not recorded.

1. Take a snapshot of each VM. On both VMs, open **VM Settings → Network Adapter → LAN Segment** and select the same new segment, such as `YQS-LAB`. Disconnect any other NAT or bridged adapters for this test. In each guest’s Windows IPv4 settings, use `192.168.77.20` for the server and `192.168.77.10` for the client, with subnet mask `255.255.255.0` and gateway and DNS fields left blank. [VMware Workstation User Guide](https://s3-us-west-1.amazonaws.com/ptab-filings%2FIPR2024-01191%2F1051#page=112)
2. Stage the [full 26.5.8.0 client folder](../../client/) on the second VM. If using the existing `YQS-VM-Input.iso` in the local lab evidence folder, mount it through **VM Settings → CD/DVD**, extract `YQSINPUT.ZIP` to `C:\YQSLab`, and detach the virtual disc. The archive contains `client\yqsclient.exe` and its companion files. This build has been launched by itself on a VM. The snapshot provides a recovery point if removal causes the [previously observed restart loop](../YQS-Client-Restart-Trace.md).
3. On the server VM, open CoinRiver and use **Daily Operations → Select Server LAN Address** to choose `192.168.77.20`. Keep the working SQL alias on `127.0.0.1:14330`. On the client VM, start `C:\YQSLab\client\yqsclient.exe`. At the YQS lock screen, leave the account field empty, enter the configured client administrator password, and sign in. If **Advanced Settings** (`高级设置`) stays closed after sign-in, right-click the YQS Client icon in the Windows notification area and select it. Choose the lab Ethernet adapter and enter `192.168.77.20` as the server IP. [Customer guide, pages 6, 16, 130 and 131](../YQS-Customer-Guide-Translation.md) · [SQL setup](../YQS-Server-SQL-Setup-Troubleshooting.md)
4. Check the CoinRiver workstation list for the second VM. If it needs to be added, use **System Settings → Client host setup** and add `192.168.77.10`. When it appears online, send a test notice to that workstation and check whether it arrives. [Server language file](../../packages/coinriver-server/language.lpk) · [Customer guide, pages 17, 23 and 117](../YQS-Customer-Guide-Translation.md)

For deployment from the console, **Install the client** lists Windows shares on the server VM. Put the installer in a server-side share such as `YQS-Install`, then check that File Explorer on the client VM can open `\\192.168.77.20\YQS-Install`. The installer path appears below the share list after selection. The form uses each VM's Windows administrator credentials and lets the operator choose the client Super Admin password during installation. [Customer guide, page 37](../YQS-Customer-Guide-Translation.md#system-settings)

If the workstation stays offline, confirm both guests’ IP addresses with `ipconfig`. Capture on the lab Ethernet adapter and apply `ip.addr == 192.168.77.10 && ip.addr == 192.168.77.20` in Wireshark while the client connects. Check the listening address and port in [TCPView](https://learn.microsoft.com/en-us/sysinternals/downloads/tcpview) on the server. If Windows Firewall is blocking the connection, scope an inbound allowance to the confirmed CoinRiver listener and the client’s lab IP.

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

### Traffic from the CoinRiver server

Capture inside the server VM on the interface that carries the test traffic. If the VPN runs inside the guest, check the VPN adapter for traffic before tunneling. Use `ipconfig` to find the server's address on the selected interface. Leave the capture filter blank and apply these display filters after starting the capture. In the examples, the server VM is `192.168.77.20`.

| Look for | Display filter |
|---|---|
| All IPv4 packets sent by the server VM | `ip.src == 192.168.77.20` |
| New TCP connections started by the server VM | `ip.src == 192.168.77.20 && tcp.flags.syn == 1 && tcp.flags.ack == 0` |
| DNS questions sent by the server VM | `ip.src == 192.168.77.20 && dns.flags.response == 0` |
| Visible HTTP requests | `ip.src == 192.168.77.20 && http.request` |
| TLS client handshakes sent by the server VM | `ip.src == 192.168.77.20 && tls.handshake.type == 1` |
| UDP traffic sent by the server VM | `ip.src == 192.168.77.20 && udp` |
| Local SQL connection on the verified lab setup | `tcp.port == 14330` on Npcap's **Adapter for loopback capture** |

For IPv6, use `ipv6.src` with the server's IPv6 address. A source-address filter includes replies sent by the VM. Use the new TCP connections filter to see which TCP conversations the VM initiated. Use **Statistics → Conversations** for a destination summary and **Follow TCP Stream** to inspect both directions of an individual flow. TLS captures provide connection metadata such as addresses, ports, and visible handshake fields. [Wireshark display filters](https://www.wireshark.org/docs/wsug_html_chunked/ChWorkBuildDisplayFilterSection.html) · [Npcap capture guide](https://npcap.com/guide/)

Use [TCPView](https://learn.microsoft.com/en-us/sysinternals/downloads/tcpview) in the VM alongside Wireshark. Match the local and remote addresses and ports at the same time to identify the process that owns a connection. Check `coinserver.exe` and any server helpers actually running. Record a short idle baseline and then one console action at a time so the event log can tie each conversation to a test. [Server components](../YQS-Server-Static-Review.md#how-the-server-is-put-together) · [Verified loopback SQL setup](../YQS-Server-SQL-Setup-Troubleshooting.md)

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
