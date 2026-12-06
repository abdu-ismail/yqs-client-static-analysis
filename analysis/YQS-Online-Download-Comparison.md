# YQS download comparison

Read-only inventory of the two folders in `online-download/`. Counts include nested files. I compared paths and selected file hashes, read Windows version records and executable headers, and left both packages closed.

See the [server static review](YQS-Server-Static-Review.md) for the database, network helpers, remote workstation features, and permission questions.

## Folder outline

| Package | Location | Contents |
|---|---|---|
| Client · 309 files, 133.5 MiB | `yqsclient/` | 53 root files, including the 32-bit `yqsclient.exe`, `yqslauncher.exe`, and the embedded browser `libcef.dll`. |
| | `images/`, `locales/`, `xml/` | 225 image assets, 3 locale files, and 28 XML files. Names such as `xml/standby.xml` and `xml/transfer.xml` suggest customer screens. |
| | `commoditypic/`, `files/` | Empty in this copy. |
| Server · 261 files, 181.3 MiB | `coinserver/` | 154 root files, including the 32-bit `coinserver.exe`, a bundled SQL Server 2005 Express installer (`setup.EXE`), SQL scripts, settings, and print templates such as `income.grf`. |
| | `database/` | `wbgl2015_Data.MDF`, its `wbgl2015_Log.LDF`, and `myseting.ini`. Their names and the bundled installer point to Microsoft SQL Server. The database contents and database version in use remain unverified. |
| | `install/`, `skin/`, `skinfile/`, `picture model/` | Two setup records, 42 files in each skin folder, and 13 picture assets. |
| | `crvdll/`, `dq502dll/`, `syndll/` | Five files across three component folders. |
| | `clientbmp/`, `commoditypic/`, `files/` | Empty in this copy. |

## What differs

- **Client versus server.** The client has customer-facing layouts and browser components. The server ships database files, SQL scripts, and print templates, consistent with front-desk recordkeeping. The only filename shared by both packages is `zlib1.dll`, and the two copies have different SHA-256 hashes.
- **Downloaded client versus the previously reviewed client.** The download's `yqsclient.exe` reports **25.9.25.1030**. The repository's `client/yqsclient.exe` reports **26.5.8.0**. By file-version numbering, the newly downloaded copy is the older-numbered build. Of 262 matching paths, 174 are byte-identical and 88 differ, including the main executable and launcher. The download has 47 paths unique to it, and the previously reviewed copy has 229 unique paths. `libcef.dll` is identical between the two.
- **Server version and compatibility.** `coinserver.exe` reports **1.00**. The SQL installer has its own version, **9.00.1399.06**. These fields give no reliable release pairing between this server and either client.

## Default sign-in check

- **Server.** `coinserver/database/myseting.ini` and `coinserver/mysetingmr.ini` both have empty `loginname` and `loginpw` settings. The vendor manual describes a shared initial operator login on page 5. Whether this server build accepts that login remains unverified. [Vendor manual](evidence/YQS-Customer-Guide-public.pdf#page=5)
- **Client.** `yqsclient/xml/login.xml`, `setup.xml`, `confirmpwd.xml`, and `changepwd.xml` contain password-related controls or text. A scan found no nonempty password attributes in the six client login and setup layouts checked. The manual describes a separate workstation administrator sign-in on pages 125–131. [English manual translation](YQS-Customer-Guide-Translation.md)

The check covered text settings and UI layouts. It did not read bundled database records, inspect executable logic for embedded credentials, or attempt sign-in.

## Low-cost follow-up

1. For the startup issue, compare just the downloaded and previously reviewed `yqslauncher.exe` and `yqsclient.exe`. Check their manifests, signatures, and embedded startup or uninstall text. A match in the files would still leave the cause of the Safe Mode reboot open.
2. For the server date-format error, check `coinserver.exe` resources for the popup text, then check the setup records for a release identifier and database prerequisites.
3. For the data model, start with SQL scripts and template filenames. Review table and field names before opening the bundled database or inspecting any records.
