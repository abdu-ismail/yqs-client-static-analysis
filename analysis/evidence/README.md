# YQS research evidence

## Windows test machine

The [first-run comparison](vm/YQS-First-Run-Comparison.md) connects the three snapshots to the findings. It includes the Windows startup commands the operator confirmed in the guest.

| Phase | Evidence |
|---|---|
| Before opening YQS | [Baseline snapshot](vm/yqs-baseline-20261206T095804Z-0c30a17f.json) |
| While YQS was open | [First-launch snapshot](vm/yqs-first-launch-20261206T100316Z-5ef134da.json) |
| After YQS closed | [After-exit snapshot](vm/yqs-after-exit-20261206T100941Z-3e0dd39e.json) |

The collector recorded selected processes, ports, file metadata, Windows startup entry names, services, and tasks at three moments. It did not collect packet contents, passwords, or registry value data. The public snapshots replace guest IP addresses, account identifiers, and personal paths with placeholders. The same identifier has the same placeholder across all three snapshots. Local wildcard and loopback addresses are preserved.

The later [restart investigation](../YQS-Five-Minute-Restart-Investigation.md) summarizes the guest shutdown events, VMware log, incomplete boot capture, six Prefetch records, and driver query. The [driver analysis](../YQS-P2PRT-Driver-Analysis.md) records the hash that ties the recovered driver to both packages. Raw restart evidence is stored locally.

## Files and signatures

- The [online-download inventory](YQS-online-download-inventory.csv) records the package-relative paths, byte sizes, and SHA-256 hashes for all 570 files reviewed in the two downloads. [Offline follow-up](../YQS-Offline-Follow-Up.md)
- The [static evidence archive](YQS-static-evidence.zip) contains 18 records covering the original distribution, file versions, Windows executables, certificates, text strings, and UI resources. The public copy masks personal paths and URL query values.
- [Windows signature verification](security/winverifytrust-offline.json) records the operating system’s offline verification results. [Executable layout](security/pe-layout-check.json) and [other static checks](security/defensive-static-checks.json) record the underlying file evidence.
- The [initial signature comparison](security/signature-integrity.json) includes a digest mismatch for embedded resource 239. That calculation counted overlapping bytes twice. The corrected digest and Windows verification agreed. See the [signature notes](../YQS-Security-Review.md#evidence-notes-and-next-validation).

## Vendor manual

The [Chinese PDF](YQS-Customer-Guide-public.pdf) retains all 131 pages. Page 5 masks the shared setup login. Page 125 masks a privileged workstation recovery procedure. Both pages were rendered into images so the covered content cannot be extracted from the public copy. The [English translation](../YQS-Customer-Guide-Translation.md) follows the original page numbers, and the [summary](../YQS-Customer-Guide-Summary.md) connects the manual to the client files.

The source PDF was named `摇钱树网吧管理软件.pdf`. Its SHA-256 was `8d37330ddcc9ed2f0eec80d1b2336b12992d5279be431495c7d8154f63d8e0ac`.
