# YQS Client first-run comparison

December 6, 2026 · Vancouver time. Sources are the three guest snapshots from this run.

| Phase | Snapshot time (PST) | YQS process | `*yqsclient` in machine-wide 32-bit Run and RunOnce |
|---|---|---|---|
| [Baseline](yqs-baseline-20261206T095804Z-0c30a17f.json) | 01:58:04 | No matching process | Absent in both |
| [First launch](yqs-first-launch-20261206T100316Z-5ef134da.json) | 02:03:16 | `C:\YQSLab\client\yqsclient.exe`, PID 6244, parent `explorer.exe` | Present in both |
| [After exit](yqs-after-exit-20261206T100941Z-3e0dd39e.json) | 02:09:41 | No matching process | Present in both |

## Startup finding

The two new Registry values explain why YQS can reappear at sign-in. Both sit under `HKLM\Software\WOW6432Node\Microsoft\Windows\CurrentVersion`, one in `Run` and one in `RunOnce`. The user queried them in the guest and confirmed each is a `REG_SZ` containing `"C:\YQSLab\client\yqslauncher.exe" yqsclient.exe`. The startup entries therefore target the launcher and pass the client executable name as an argument. The first-launch snapshot separately captured `explorer.exe` as the parent of the running `yqsclient.exe`. The Winlogon value-name list stayed the same. Existing value data, including `Shell` and `Userinit`, was outside the collector's scope. The snapshots showed no new identifiable YQS service or scheduled task. One unrelated-looking SoftLanding task appeared after exit, and its action was outside the collector's scope.

**Guest recovery.** Close YQS, then check the two values from an administrator Command Prompt **inside the VM**. The commands use the exact value name, including its leading asterisk.

```cmd
reg query "HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run" /v "*yqsclient" /reg:64
reg query "HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\RunOnce" /v "*yqsclient" /reg:64
```

For each value whose command points to the YQS client, delete just that value and confirm at the prompt. Skip any value already absent and investigate any unexpected command before deleting it.

```cmd
reg delete "HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run" /v "*yqsclient" /reg:64
reg delete "HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\RunOnce" /v "*yqsclient" /reg:64
```

Run the queries again, then restart the guest and verify that YQS stays closed. The leading asterisk on the observed `RunOnce` value means Safe Mode alone may still run it. A clean VMware snapshot is another recovery option if the desktop is blocked, after saving any evidence you need from the current guest. [Microsoft Run and RunOnce behavior](https://learn.microsoft.com/en-us/windows/win32/setupapi/run-and-runonce-registry-keys) · [Microsoft reg delete reference](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/reg-delete)

## Other changes observed

- **Files.** Five client XML entries had newer modification times by first launch. `login.xml` grew from 5,373 to 5,392 bytes and `loginback.xml` grew from 547 to 548 bytes. `xml\facelogin.xml`, `xml\logoff.xml`, and `xml\setup.xml` kept the same sizes. By after-exit, `C:\Windows\barclient.ini` had appeared at 19 bytes and `C:\YQSLab\client\debug.log` at zero bytes. These are file metadata observations. The snapshots contain no file contents or hashes.
- **Network.** At first launch, PID 6244 owned a UDP endpoint at `0.0.0.0:2468` and a TCP record on local port `55122` with remote address `0.0.0.0` and remote port `0`. This snapshot captured no established TCP peer for YQS. The guest had an IPv4 default route in all three snapshots. These are point-in-time records, so short connections and packet contents require a separate trace. [Microsoft TCP snapshot documentation](https://learn.microsoft.com/en-us/powershell/module/nettcpip/get-nettcpconnection)

Removal has not yet been verified in a post-cleanup reboot.
