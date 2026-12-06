# YQS Client static product analysis

Inspection date · December 6, 2026 · Vancouver

**Summary.** The files identify YQS Client as the **CoinRiver Netcafe Management Client**. The main executable calls itself **barclient**, version **26.5.8.0**. The package contains a 32-bit native Windows client with Microsoft Foundation Classes (MFC), a custom SkinUI library, and an embedded Chromium browser. The visible interface suggests workstation sessions, member accounts, payment and recharge, face sign-in, purchases, and equipment rental. Sources · `error_en.htm`, `yqsclient.exe` version resource and imports, `res409.dll` menu 1001, `facelogin.xml` and `xml\productdev.xml`.

**Method.** I used the local `leanrea` skill. I recorded source file metadata, copied the files, and read the copies with PowerShell, Python, py7zr, pefile, and UPX. All YQS files stayed on disk throughout. I did not start the application or contact hosts found in its files. **Seen** marks artifact evidence. **Inference** marks a likely interpretation. **Unknown** marks a question the available artifacts leave open.

## 1. File inventory

**Seen.** The inspected payload is now in the project's [client folder](../client/). It contains **491 files totaling 160,346,045 bytes**, including 31 EXEs, 32 DLLs, 46 XML files, 32 HTML/HTM files, and 4 PAK files. The outside file identified by name was `%USERPROFILE%\Downloads\yqsclient.7z`, **90,951,211 bytes**. Artifact names in this report are relative to the client folder unless otherwise indicated.

[YQS-file-inventory.csv](YQS-file-inventory.csv) records all **492** files with project-relative client paths, file sizes, original UTC creation, modification and access timestamps, Windows attributes, SHA-256, and purpose inferences based on file names and locations. The Downloads archive uses a user-profile placeholder.

| Source file | Bytes | Original modification time, UTC | Name and location inference |
|---|---:|---|---|
| `yqsclient.exe` | 2,206,912 | 2026-05-28 05:38:37.966680 | Main client candidate |
| `yqslauncher.exe` | 1,860,800 | 2026-05-28 05:38:37.982300 | Launch helper candidate |
| `yqsbrowser.exe` | 291,008 | 2026-05-28 05:38:37.982300 | Browser helper candidate |
| `xml\setup.xml` | 5,807 | 2026-12-06 07:08:50.442342 | Setup or registration layout candidate |
| `%USERPROFILE%\Downloads\yqsclient.7z` | 90,951,211 | 2026-12-06 07:52:24.392890 | Downloaded YQS archive candidate |

**Scope.** The outside search checked common application, user data, Start Menu, Desktop, and Downloads folders by name with PowerShell `-Depth 2`. It recorded seven directory access errors. It also checked likely paths for `barclient.ini`, `Caption.ini`, `YqsIEHelper.dll`, and `IEAdhelper.dll`. Those exact probes did not find the files. The names came from `yqsclient.exe`, `baradsview.exe`, and `bartnoccp.exe`. The search paths and errors are in `outside-search.json` in the evidence bundle.

## 2. Packaging and signing

| Finding | Source and evidence |
|---|---|
| **Seen · 7z file package.** It uses solid LZMA2 and BCJ compression, with 491 files and 21 directory entries rooted at `yqsclient/`. | `yqsclient.7z` begins with `37 7A BC AF 27 1C`. The extracted file list and hashes are in `archive-manifest.csv`. |
| **Seen · Extraction output.** All 491 file paths and SHA-256 hashes match the inspected folder. The archive supplies the three YQS EXEs, their companion EXEs and DLLs, and the local assets. It contains zero standalone MSI, MSIX, CAB, or named setup/uninstall executables. | The archive member list and each matching file in the inventory. `setup.xml` opens with a `Window` layout and contains `会员注册`, meaning member registration. `xml\unsetup.xml` contains an uninstall dialog label. |
| **Inference · This copy is a folder distribution.** An installer or deployment process may exist elsewhere. The archive alone establishes what extraction writes. The original installation steps remain open. | `yqsclient.7z` and `xml\unsetup.xml`. |
| **Seen · Signing records are in the payload.** Forty-three of the 63 PE files have embedded certificate tables. The records in `yqsclient.exe`, `yqslauncher.exe`, and `yqsbrowser.exe` name `郑州月太智源科技有限公司` and use a SHA-256 digest. Other certificates in the package name Microsoft and other publishers. I read the embedded certificate records offline. Signature validity and trust were outside that check. | The PE certificate tables and `embedded-signers.csv`. The main EXE version is `26.5.8.0` and the browser helper version is `25.925.12.30`. No standalone archive signature was found in the collected paths. |

## 3. Binaries, resources, and strings

**Seen · Binary format.** All 63 EXE/DLL files parse as Windows PE files. There are 60 x86 files and three x64 files, `barrms.exe`, `drvdec.exe`, and `msgtip.exe`. All 63 have empty CLR directory entries. The manifests in `yqsclient.exe`, `yqsbrowser.exe`, and `yqslauncher.exe` request administrator rights.

| Source | What the file contains |
|---|---|
| `yqsclient.exe` | Imports from `mfc110.dll`, `MSVCP110.dll`, `MSVCR110.dll`, `SkinUI.dll`, `libcef.dll`, `LIBCURL.DLL`, `jsoncpp.dll`, Win32 libraries, OpenCV DLLs, and the three face DLLs. The decoded export table has 39 names, mostly `CxImage` and `CxFile` family symbols plus two `seeta` class symbols. The PE resource directory contains 49 dialogs, 36 entries named as XML resources, two version records, icons, bitmaps, images, and EXE resource 239. |
| `yqsbrowser.exe` | Imports `mfc110.dll`, `SkinUI.dll`, and `libcef.dll`. Its string table contains English and Chinese labels. Its debug record names `D:\client\yqsbrowser\Release\yqsbrowser.pdb`. |
| `SkinUI.dll` | Named exports include `CSkinDialog`, `CSkinMenu`, `CSkinTabCtrl`, and `CXmlManager` symbols. It imports MFC, GDI, and GDI+. |
| `libcef.dll` | Reports Chromium Embedded Framework `1.1364.1123`. Exports include `cef_initialize`, `cef_browser_create`, `cef_run_message_loop`, and `cef_shutdown`. Its PDB path contains `chromium_1364\src\cef1`. |
| `FaceDetection.dll`, `FaceAlignment.dll`, `Identification.dll` | Export `seeta` symbols for detection, landmark detection, feature extraction, and similarity. Their PDB paths name `SeetaFaceEngine-master`. |
| `yqsclient.exe` EXE resource 239 | Decodes to a 1,822,912-byte x64 PE with no file hash match in the archive. The version strings say `svchost.exe`, `10.0.22000.527`, and Microsoft Windows. The nested certificate record names `郑州月太智源科技有限公司` and has the same signer thumbprint as the outer YQS client. Its purpose remains open. |
| `yqsclient.exe`, `ShowTmoTip.exe`, `res404.dll`, `res409.dll`, `res804.dll` | Contain `UPX0`, `UPX1`, and `UPX!`. Static decompression succeeded for all five. It exposed the 39 main exports and restored readable menu, string-table, and dialog data. [UPX release used](https://github.com/upx/upx/releases/tag/v5.2.1) |

**Inference · Compiler and language.** The `11.00` PE linker fields, MSVC C++ name decoration, MFC imports, and the literal `Microsoft Visual Studio 11.0` include path point to native C++ built with the Visual Studio 2012 toolchain for the main UI. `yqslauncher.exe` has MFC source paths and the string `Hello from MFC!`, which suggests a statically linked MFC launcher. Sources · `yqsclient.exe`, `yqsbrowser.exe`, `SkinUI.dll`, and `yqslauncher.exe`.

### Notable paths, hosts, and keys

Offsets for decompressed files refer to the decompressed copies. URL query values are omitted. A string establishes a label or reference in the file.

| Source and offset | Seen | Inference |
|---|---|---|
| `yqsclient.exe`, `0xea2a4`, `0xea2c8`, `0xea2ec` | `d167.u7pk.cn/yqsconfig.xml`, `d168.u7pk.cn/yqsconfig.xml`, `download.u7pk.cn/yqsconfig.xml` | Candidate sources for a downloaded configuration file. |
| `yqsclient.exe`, `0xea5e4`, `0xea650`, `0xea674` | `http://%s/yqsdata/yqsdata.xml`, `http://%s:8670/temp/commodity.ini`, `files\commoditytmp.ini` | Site-specific data and product listings may be loaded from a configured host and staged in local files. The `%s` placeholders leave the actual host open. |
| `yqsclient.exe`, `0xebbf0`, `0xebdcc` and `yqsbrowser.exe`, `0x2b070` | `p.u7pk.cn` routes titled `QR_m_Member.aspx`, `QR_GoPay.aspx` and `:2016/qr.aspx` | Likely member and QR payment services, supported by `xml\gotopay.xml`. |
| `yqsclient.exe`, `0xe90e8` through `0xe93d4` and `yqsbrowser.exe`, `0x2ad18` | `Software\Lychee\barclient`, `barclient.ini`, and Windows `Run`, `RunOnce`, and `Winlogon` key names | Candidate application settings and Windows sign-in or startup integration. The strings leave key values and actual edits open. |
| `yqsclient.exe`, `0xe9044`, `0xea4f0`, `0xf0fb4` | `%s\webres.exe`, `https://localhost:47990/pin`, and `UMServer.log` | Possible helper, loopback-service, and log references. Their exact relationship remains open. |
| `yqsbrowser.exe`, `0x2af28` through `0x2af78` | `toutiao.com`, `caipiao.163.com`, `youku.com`, `shouji.baidu.com` | Likely destinations for the adjacent `News`, `Lottery`, `Videos`, and `Apps` labels. |
| `bartnoccp.exe`, `0x60980`, `0x60a10`, `0x60a40` | `ad.u7pk.cn` and two `C:\Windows\System32` DLL paths, `YqsIEHelper.dll` and `IEAdhelper.dll` | An older browser add-on integration is plausible. The exact path probes did not find either DLL. |

## 4. Config and data formats

| Source | Seen | Inference or limit |
|---|---|---|
| `setup.xml`, `xml\setup.xml`, `facelogin.xml`, `yqsbrowser.xml` | UTF-8 layout files with a `Window` root and elements such as `Font`, `String`, `Image`, `Button`, and `Edit`. Control attributes carry IDs, text and relative image paths. Six of the 36 decoded XML resources in `yqsclient.exe` have a byte-for-byte match to at least one disk XML file. | These are chiefly interface definitions. The precedence of embedded and external copies is unknown. |
| `login.xml`, `xml\transfer.xml`, `xml\productdevdetail.xml` | The strict XML parser rejected these three on specific lines. Their plaintext still exposes layout markup and labels. `yqsclient.exe` resource 203 matches `login.xml`. | The app’s handling of the malformed markup is unknown. |
| `err_needacc.html`, `err_notmpdepo.html`, `error_en.htm` | Local HTML presents prompts for a missing account, a self-payment restriction, and an English branded 404 page. | Likely browser error templates. |
| `locales\en-US.pak`, `locales\zh-CN.pak`, `locales\zh-TW.pak`, `devtools_resources.pak` | Version 4 indexed resource bundles. The three locale packs have 159 entries apiece and the developer-tools pack has 186. The offset tables are ordered and end at the file length. | Their placement alongside `libcef.dll` suggests Chromium resources. |
| `popupinfo.bak`, `popupinfo.xml`, `originalwp.save`, `seeta_fd_frontal_v1.0.bin` | The backup and XML contain window markup. `originalwp.save` begins with a JPEG/Exif header. The `seeta` file is a 1,209,904-byte binary. | The backup is a popup-layout variant, the JPEG is likely a saved wallpaper based on its name, and the `seeta` binary is likely a face model based on its name and the face DLL exports. |
| `yqsclient.7z` directory entries `files/`, `face/`, `commoditypic/` and `yqsclient.exe` strings | The directories are empty both in the archive and in the workspace. The EXE refers to `barclient.ini`, `yqsconfig.xml`, `yqsdata.xml`, `yqsdatatmp.xml`, `configx.xml`, `files\commodity.ini`, `files\commoditytmp.ini`, and `UMServer.log`. None of those names occurs as an inventoried file. | The likely settings, log, and data formats beyond the visible templates need an actual specimen. The inspected file set contains no identified session database, browser profile, or runtime log. |

## 5. Architecture and version lineage

- **Inference · Native UI with embedded web views.** The main desktop UI uses MFC and SkinUI controls. The client and the separately packaged browser helper create or initialize CEF browser objects. Sources · `yqsclient.exe` and `yqsbrowser.exe` imports, `SkinUI.dll` exports, and `libcef.dll` exports.
- **Seen · DLL layout and links.** The native client, helpers, and bundled DLLs share the install root. The main EXE imports JsonCpp, libcurl, OpenCV core/highgui/imgproc, and Seeta face libraries. `opencv_core2410.dll` contains `opencv-2.4.10` and `LIBCURL.DLL` reports `7.13.0`. `FaceDetection.dll` imports `VCOMP110.DLL` and `libcef.dll` lists `ffmpegsumo.dll` as a delayed import. The archive contains neither of those two DLLs.
- **Inference · Separate helpers for specific actions.** `devices.exe`, `buy.exe`, and `changehost.exe` share a `D:\client\shortcut\Release\shortcut.pdb` debug path. They likely belong to a small launcher family. `barrms.exe` reports `YQSVNC Server` version `2.1.10.9` and a `tightvnc-2.8.8` debug path. `yqs_kmh.dll` reports `TightVNC - YQS_KMH` and exports input-related functions. Those files suggest a separately packaged remote-assistance component. Its activation and configuration remain open.
- **Seen · Different component generations.** PE header timestamps report 2013 for `libcef.dll`, 2019 for the three Seeta DLLs, 2023 for `SkinUI.dll`, September 2025 for `yqslauncher.exe`, April 2026 for `yqsbrowser.exe`, and May 2026 for `yqsclient.exe` and `res409.dll`. Version resources in `mfc100.dll` and `mfc110.dll` identify two MFC generations. The primary client has version `26.5.8.0` in both fixed version records. The launcher has no readable version resource. These are file header and resource values. They do not establish publication dates or a verified update history.

## 6. Feature map

Every feature in this table is an **inference** from labels, symbols, or resources.

| Inferred feature | Specific evidence |
|---|---|
| Member registration, account sign-in, and identity entry | `setup.xml` contains `会员注册`, `login.xml` contains `LOGIN`, and `xml\verifyid.xml` has an ID number field. |
| Face sign-in and face enrollment | `facelogin.xml` contains face sign-in and camera-position instructions. `yqsbrowser.xml` contains face registration. `yqsclient.exe` imports OpenCV `VideoCapture` and `FaceDetection.dll` exports `Detect`. |
| QR workstation sign-in and mobile companion app | `xml\viplogin.xml` labels QR sign-in for members. `phonescanqr.xml` names WeChat and Alipay scanning. `downapp.xml` describes mobile account binding and finding nearby cafés. |
| Balance, points, deposits, transfers, and recharge | `res409.dll` menu 1001 contains `Account balance`, `Accumulated points`, `Deposit`, and `Transfer`. `xml\deposit.xml` labels recharge cards. `wedeposit.xml` and `xml\gotopay.xml` show self-service recharge and QR payment options. |
| Workstation sessions and rates | `res409.dll` menu 1001 contains status, workstation change, standby, member logoff, `Time Pass`, and `Free Pass`. `xml\changehost.xml` shows a workstation list and `xml\standbyset.xml` includes password and message controls. |
| Purchases and equipment rentals | `xml\product.xml` contains shopping-cart markup and `xml\productdev.xml` labels device rentals and selected devices. `res409.dll` labels `Buy` and `Leased Equipment`. |
| Staff calls, song requests, and end-of-session notices | `xml\sendinfo.xml` contains staff-call and message labels, `xml\playsong.xml` labels song requests, and `yqsclient.exe` dialog 208 is titled `下机提示`, an end-of-session notice. |
| News, lottery, video, and app shortcuts | `yqsbrowser.exe` string table IDs 146–149 and its nearby URL strings. |
| Local administration and remote assistance | `res409.dll` menu 1001 has advanced settings, reboot, and power-off labels. `barrms.exe` identifies itself as a YQSVNC server, and `yqs_kmh.dll` exports keyboard and mouse functions. |

## 7. Open questions

| Unknown | Static artifact that could narrow it |
|---|---|
| Which executable starts first and what is configured at sign-in? | An original shortcut, vendor installer, deployment script, task export, or saved registry export for the `Software\Lychee\barclient` and startup keys referenced by `yqsclient.exe`. |
| Which configuration wins, and what is specific to an individual café? | A deployed `barclient.ini`, `yqsconfig.xml`, `configx.xml`, `yqsdata.xml`, or `files\commodity.ini` specimen, or vendor documentation for the paths in `yqsclient.exe`. |
| Which features actually appear for a particular role, and do payment, face sign-in, or remote assistance complete? | Saved site configuration or an existing test record keyed to labels in `res409.dll`, `yqsbrowser.xml`, and `facelogin.xml`. A live result is outside this static inspection. |
| What is EXE resource 239 used for? | A source or build manifest for `yqsclient.exe`, or a focused static trace of references to resource ID 239. Its version labels and certificate record establish identifying clues. |
| Where are profiles, logs, and cache data kept, and what fields do they store? | A preserved profile, pre-existing `UMServer.log`, data-directory copy, or relevant config from an installed workstation. The empty `files/`, `face/`, and `commoditypic/` archive entries establish what was shipped here. |
| Which upstream release or installer produced this archive? | The original vendor download, a signed manifest, matching published checksums, or a second versioned package. `yqsclient.7z` and the individual PE versions establish the copy inspected here. |

## Evidence files

- [File inventory](YQS-file-inventory.csv) · one row per source file, with original metadata, SHA-256, and a name-and-location inference.
- [Archive manifest](YQS-archive-manifest.csv) · entries, CRC32, SHA-256, and comparison to the folder.
- [Static evidence bundle](local/YQS-static-evidence.zip) · PE tables and versions, signer records, decoded menu and dialog text, XML structure, selected strings with offsets, and outside-search results. It contains machine-specific inspection records and stays local to the workspace.


