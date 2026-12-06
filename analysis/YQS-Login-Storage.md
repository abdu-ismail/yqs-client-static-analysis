# YQS Client sign-in storage

These findings come from the inspected client files. The app stayed closed.

| Kind of sign-in | Finding | File evidence |
|---|---|---|
| Café member | **Inference.** The café server likely checks member accounts. The inspected folder and archive contain no identified member credential database. | `yqsclient.exe` contains account-check and password-change labels. `login.xml` defines the sign-in interface. See the [archive manifest](YQS-archive-manifest.csv) for the file coverage. |
| Local workstation administration | **Seen.** A call in the decompressed `yqsclient.exe` writes a password-related setting in the `[yqs]` section of `barclient.ini`. The file was absent at the checked client-folder and Windows-directory paths. | The call in `yqsclient.exe` passes the bare filename to `WritePrivateProfileStringA`. Windows normally resolves such a filename in the Windows directory, subject to INI mapping. [Microsoft’s INI documentation](https://learn.microsoft.com/windows/win32/api/winbase/nf-winbase-writeprivateprofilestringa) |
| Windows automatic sign-in | **Seen.** The executable references Windows Winlogon automatic sign-in settings. **Unknown.** Whether this machine has those settings enabled. | Winlogon key references in the decompressed `yqsclient.exe`. |
