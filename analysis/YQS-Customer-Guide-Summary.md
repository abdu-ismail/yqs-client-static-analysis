# YQS customer guide summary and analysis

Page references follow the 131-page Chinese vendor guide. The [English translation](YQS-Customer-Guide-Translation.md) covers the written walkthrough and selected screenshot labels. [Chinese PDF](evidence/YQS-Customer-Guide-public.pdf)

## Summary

YQS is a café point-of-sale and workstation management system. **The front-desk server is where the café runs accounts, prices, billing, and daily operations. The workstation client is where a customer signs in, uses their session, and requests services.** The manual covers the server console on pages 5–125 and the workstation client on pages 126–131.

| Who | What the manual shows |
|---|---|
| **Customer at a workstation** | Sign in as a member, check paid and bonus credit, top up, request help, lock the current session in standby, change workstations or rates where enabled, redeem a recharge card, buy goods, or request a song. Equipment rental can be started at the workstation with a QR-paid deposit. *Pages 44–46, 126–130.* |
| **Cashier or operator** | Create temporary and member accounts, start or reserve a session, handle charges and refunds, sell merchandise, issue recharge cards, collect rental deposits, and reconcile shifts. Permissions limit specific actions such as discounts. *Pages 6–15, 43–69, 75–78, 110–123.* |
| **Owner or administrator** | Configure users and roles, seat zones, rates, workstation policies, and backups. Inspect operator logs, occupancy, sales, debts, and payments. Manage enrolled workstations and use optional vendor services for remote reporting and payments. *Pages 17–42, 70–87, 106–125.* |

From a customer's perspective, a session starts with a member sign-in or a cashier-created temporary session. The customer sees the running session time and balance, and can recharge or move to an available workstation when the café allows it. The cashier can settle a temporary session, refund or transfer remaining credit, and record the transaction in the shift ledger. The guide distinguishes a **fixed-window price** such as an overnight block from a **flexible-duration package** that must be configured for the zone and customer type. *Pages 6, 11–13, 23–25, 111–116, 126–130.*

## What the manual clarifies

| Question from the static analysis | What the guide adds |
|---|---|
| **Where do member accounts live?** | The server's database restore offers account-only recovery and a full restore that includes member accounts and parameters. The customer client accepts a member login. This strengthens the earlier inference that the server holds account records. The engine, schema, and password storage format are still unspecified. *Pages 82–86, 126.* [Prior sign-in analysis](YQS-Login-Storage.md) |
| **What does the client connect to?** | The guide says the client points to the front-desk server's private-network IP and sign-in fails if that address changes without updating clients. The client Advanced Settings screenshot shows a dedicated server IP field. The pictured value is an illustration from the guide. This aligns with the `ServerIP` string in `yqsclient.exe`. *Pages 16, 39, 131.* [Prior network analysis](YQS-Cafe-Server-Requests.md) |
| **Which settings belong to the workstation?** | The screenshot places client administrator and uninstall settings, server address, Windows automatic sign-in, and lock-screen options together. Member sign-in, the local client administrator, the cashier operator, and Windows automatic sign-in are separate roles in the guide. The screenshot does not establish their storage locations on a deployed machine. *Pages 5, 17–19, 37–40, 126, 130–131.* [Prior sign-in analysis](YQS-Login-Storage.md) |
| **What can the server do to connected clients?** | The guide describes central deployment and upgrades, workstation settings, status and hardware views, notices, and power controls. It also documents a monitoring view for connected clients. The view starts read-only and can allow interaction when enabled and permitted. This makes the role of the remote-assistance files in the archive more plausible. The manual does not tie that UI to a specific bundled DLL or executable. *Pages 34–42, 110–125.* [Prior binary analysis](YQS-Client-Static-Analysis.md#3-binaries-resources-and-strings) |
| **What is local and what is cloud-based?** | The guide documents a local server database with manual and scheduled backups. The optional cloud feature can synchronize and recover selected data. An illustrated recovery screen includes account information and other record categories. Its ten-day wording applies to non-account records in that example. Separately, self-service payment opens a vendor portal and has reports for paid orders that were not credited and for scanner or face-payment exceptions. *Pages 82–87, 98–99, 106–108.* |

## What stays open

- The guide explains what customers and staff can do. A deployed workstation's actual settings, enabled modules, network requests, and server responses remain unverified.
- The database backup and recovery screens establish that the server stores accounts and operating data. The guide does not identify the database engine, active file paths, or how passwords are represented. *Pages 82–87.*
- The guide describes roles and permission-dependent controls. The exact permission matrix and release compatibility with the archived client version remain open. *Pages 17–19, 37–42, 117, 125.*

For file-level evidence, see the [static product analysis](YQS-Client-Static-Analysis.md) and [file inventory](YQS-file-inventory.csv).
