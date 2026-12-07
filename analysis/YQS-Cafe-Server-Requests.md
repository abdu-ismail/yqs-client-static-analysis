# YQS Client café-server traffic

Static product analysis of `yqsclient.exe` **26.5.8.0** and companion files. Each row describes a function indicated by files. The later VM session produced three snapshots of local state. The actual messages sent by the client, their order, and their destination on a deployed workstation remain unverified. [VM comparison](evidence/vm/YQS-First-Run-Comparison.md)

## What points to a café server

`yqsclient.exe` contains a `ServerIP` setting, Windows socket imports for connecting, sending, and receiving, and a group of account, workstation, and billing labels. It also imports browser and URL transfer functions. These are independent clues that the client can use a configured local server and make separate web requests. The downloaded archive contains neither a deployed `barclient.ini` nor a café-server address. Sources · `yqsclient.exe` decompressed import table and settings strings, `yqsclient.7z` member list.

The `ServerIP` label is visible in the unpacked 26.5.8.0 `yqsclient.exe` at file offset `0xE9110` and the 25.9.25.1030 `yqsclient.exe` at `0x11EA9E`. An ASCII and UTF-16LE scan found no literal private IPv4 address in either inspected executable. The supplied client folders contain no deployed `barclient.ini`. The [VM after-exit snapshot](evidence/vm/yqs-after-exit-20261206T100941Z-3e0dd39e.json) records `C:\Windows\barclient.ini` by path and size only. These artifacts do not identify a previously configured server address. The [lab address](lab/README.md#pair-a-client-vm-with-coinriver) was chosen during the separate two-VM setup.

## Activity indicated by the client files

| Possible activity | File evidence | What the evidence supports |
|---|---|---|
| Load site settings or shared resources | `yqsclient.exe` has configurable-host URL templates for `yqsdata.xml` and other files under a data directory. It names a temporary data file. | A configured site host may provide operational settings or assets. The URL templates contain a host placeholder. |
| Load product listings | `yqsclient.exe` references a commodity INI and a local temporary copy under `files\`. `xml\product.xml` and `xml\productdev.xml` show catalog and rental layouts. | A product or equipment catalog may be fetched and cached. The bundled `files\` folder is empty. |
| Check or manage member accounts | `yqsclient.exe` has account-check, creation, and password-change labels. `setup.xml` labels member registration. `xml\changepwd.xml` presents a password-change dialog. | Likely account operations handled by a server. The client files leave account storage and authentication details open. |
| Report workstation or session state | `yqsclient.exe` contains workstation and session labels. `res409.dll` menu 1001 includes status, standby, workstation change, sign-out, and rate changes. `xml\changehost.xml` shows a workstation list. | The client and server likely coordinate workstation availability and session changes. A label alone leaves direction and frequency open. |
| Look up balance and handle account charges | `res409.dll` menu 1001 contains balance, points, recharge, transfer, and rate options. `xml\deposit.xml` shows a recharge-card form and `yqsclient.exe` contains billing-related labels. | The client appears to request account summaries and initiate billable actions. A local cashier server and a payment provider could participate in different steps. |
| Place orders or request equipment | `xml\product.xml` has a cart and `xml\productdev.xml` lists selected rental equipment. `res409.dll` shows buy and leased-equipment actions. | Likely catalog selection and order activity, with request details unresolved. |
| Send messages or song requests | `xml\sendinfo.xml` has message content and prior calls. `xml\playsong.xml` shows a song-request list. `res409.dll` labels Call and Play Song. | A workstation likely communicates requests to staff. The eventual recipient and routing remain unknown. |
| Use face or QR sign-in | `facelogin.xml` shows camera instructions and `yqsclient.exe` imports OpenCV capture and Seeta face detection. `xml\viplogin.xml` labels member QR sign-in. | The files show possible sign-in flows. They leave open which images, face features, or identity fields ever leave the workstation. |

## Other network-related evidence

- **Publisher settings and QR transactions.** `yqsclient.exe` contains publisher configuration and QR payment URL references. `wedeposit.exe` and `yqsbrowser.exe` include QR web references and browser imports. These identify possible web-service interactions. The publisher lists self-service payment as a separate web offering. [Publisher downloads and web products](https://www.u7pk.cn/download.html)
- **Embedded browsing.** `yqsbrowser.exe` contains news, video, and apps labels beside public website strings. `libcef.dll` supports web requests for embedded views. These references provide no evidence for specific traffic sent to a café server.
- **Remote administration.** `barrms.exe` identifies itself as a YQSVNC server and has its own socket imports. `yqs_kmh.dll` identifies itself as a TightVNC input helper. The existence of these files does not establish whether remote assistance is enabled or which machines can connect to it.

## Coverage and home lab

A full list of observed traffic would need authorized server logs or captures from your own installation. The static archive leaves the actual configured host, request counts, retries, enabled features, server responses, and the details of any remote administration open. Existing server documentation or an exported test log would help settle those questions without running this copy.

The publisher’s `摇钱树网吧管理软件` listing provides a server download and a client download. Use those two publisher-listed packages in a home lab. The inspected archive’s compatibility with that server release is unverified. The direct installer could not be independently retrieved by the web tool, so this report links the publisher’s listing. [Official server and client listings](https://www.u7pk.cn/download.html)

For a home lab, create two Windows VMs on a private virtual switch. Install the server on one and the corresponding client on the other, then use the server VM’s private address and a test account you create. Add a second client VM if you want to see how the authorized console displays multiple registered workstations. Keep the lab traffic on the private switch. [Microsoft’s private virtual switch documentation](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/plan/plan-hyper-v-networking-in-windows-server)

For binary versions, file paths, and broader application context, see the [YQS Client static analysis](YQS-Client-Static-Analysis.md).

