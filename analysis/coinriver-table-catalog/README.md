# CoinRiver `wbgl2015` table directory

English names and descriptions for all **130 application tables** visible in the SQL Server Management Studio screenshot. The screenshot also shows the collapsed SQL Server **System Tables** folder.

- [tables.csv](tables.csv) lists the tables in screenshot order with their English names, contents, confidence, and source references.
- [columns.csv](columns.csv) lists 860 base column definitions and 27 `ALTER TABLE` field references, with SQL types and locations.

## How to read the evidence

- **Template catalog** comes from the original `database/wbgl2015_Data.MDF`. Its file format is SQL Server 2000 (`539`). The catalog supplies 85 table definitions. Sources identify the 8 KiB page number and the record offset within that page. The file SHA-256 is `45c42fad8619a12cf7b720d7c00c9173ddbaf8c6501c4fef8261b50de84c545b`. [Original download inventory](../evidence/YQS-online-download-inventory.csv) · [SQL Server page format and torn-page detection](https://learn.microsoft.com/en-us/troubleshoot/sql/database-engine/database-file-operations/logging-data-storage-algorithms) · [Reference MDF parser](https://github.com/pfak/mssql-mdf-parser)
- **Application CREATE** comes from SQL assembled by `coinserver.exe`. The code supplies definitions for the other 45 visible tables. `ADD` and `ALTER COLUMN` identify changes the executable can apply to the template, so the CSV can show a field at more than one schema version. Executable offsets are file offsets. SQL and language file numbers are line numbers. [CoinRiver executable](../../packages/coinriver-server/coinserver.exe) · [Language file](../../packages/coinriver-server/language.lpk)
- **Corroborated** descriptions have a related UI label or report and supporting schema (44 tables). **Inferred** descriptions rely on the table name, fields, or queries (72). **Tentative** descriptions give the supported fields and call out an uncertain purpose (14). [Translated product guide](../YQS-Customer-Guide-Translation.md)

The screenshot confirms that the table names were present in the lab installation. The template and application SQL establish field definitions. The directory describes what fields can hold. It contains schema metadata and code references only.

Common column names include `zh` (account), `xm` (name), `czydh` (operator ID), `sj` (time), `je` (amount), `fy` (fee), `zt` (status), and `bz` (notes). The precise meaning of a field can vary by table.

## Customer account and operator fields

- **`zhxx` is the customer account table.** Its catalog declares `kl` as `varchar(30)`. `readzhen.sql` returns the field with account details. The field type establishes storage capacity. The credential format remains unverified. The console labels identify `Zs` with bonuses, and the application can clear `zse` independently of `ye` (balance). This supports reading `zse` and `ljzse` as bonus and cumulative bonus amounts. [Column definitions](columns.csv) · [Account lookup procedure](../../packages/coinriver-server/readzhen.sql) · [UI labels](../../packages/coinriver-server/language.lpk)
- **`czyqx` is the CoinRiver operator table.** A read-only query in the VM found an `admin` row with `qx=3` and `zx=1`. The application filters operator records using both values. The UI offers **Shop assistant**, **Manager**, and **Boss** under **Power**. The exact code-to-role mapping remains unverified. The row establishes that this operator was present in the test database. The account's origin and whether it is a factory default remain unverified. [Column definitions](columns.csv) · [Operator setup labels](../../packages/coinriver-server/language.lpk)

## Accounts

| Table | English name | What it holds | Purpose evidence |
|---|---|---|---|
| `bdsjch` | Customer phone bindings | A mobile phone serial or device identifier linked to a customer account. The binding dialog labels both fields. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1ABF3C · [language.lpk](../../packages/coinriver-server/language.lpk):2530 |
| `buka` | Replacement card log | Old and new card references, the replacement fee, time, and operator. | Inferred · wbgl2015_Data.MDF page 8, record 0x760 |
| `khjxgmm` | Client password-change tracking | Account, try or change count, and timestamp. The schema contains event metadata. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B21B4 |
| `zdzh` | Automatic account numbers | Account tier code, status, and serial or counter value for automatic account numbering. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B4F6C |
| `zhsx` | Account attributes | Account, attribute value or label, operator, and time. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1C6384 |
| `zhxx` | Customer and member accounts | Account and member tier, name and ID fields, login credential field, balances and bonuses, points, status, validity, time-package settings, contact fields added by code, and operator. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x19EF4C · [changedata.exe](../../packages/coinriver-server/changedata.exe) @ 0x3044 · [cloudyclient.exe](../../packages/coinriver-server/cloudyclient.exe) @ 0x4108 · additional references in CSV |
| `zhzx` | Account closure records | Account, customer name, remaining balance, closure time, and operator. | Corroborated · [language.lpk](../../packages/coinriver-server/language.lpk):56 |

## Staff

| Table | English name | What it holds | Purpose evidence |
|---|---|---|---|
| `czyqx` | Operator accounts and permissions | Operator ID, display name, credential field, permissions, status, and a start time. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1A7DE4 · [changedata.exe](../../packages/coinriver-server/changedata.exe) @ 0x33C4 |
| `czyrz` | Operator activity log | Operator and related account, event time, and notes. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x19EC74 · [cloudyclient.exe](../../packages/coinriver-server/cloudyclient.exe) @ 0x4224 |
| `czysjch` | Manager app phone bindings | Manager app device identifier, enabled status, operator reference, and token field. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1AA2B0 · [language.lpk](../../packages/coinriver-server/language.lpk):2985 |
| `dqczy` | Current operator | A cashier or operator identifier used to represent the current operator. | Inferred · wbgl2015_Data.MDF page 8, record 0xA74 |
| `ghczy` | Operator shortcuts | Operator ID, menu and submenu values, and an optional display flag added by code. The schema suggests staff menu shortcuts or menu state. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B3618 · [changedata.exe](../../packages/coinriver-server/changedata.exe) @ 0x3430 |
| `jjdj` | Cash drop records | Operator, cash drop time, and amount turned in. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1DA830 |
| `liuyan` | Operator messages | Operator reference, time, message body, and message category. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B191C |
| `notebook` | Operator notebook | Operator reference, note text, and timestamp. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1CED80 |
| `xiaoxi` | System messages | Message text and timestamp. The console can query or remove individual messages. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1CDD38 |
| `yyyjb` | Cashier shift handovers | Cashier on duty, start and handover times, receipts, amount turned in, balances or retained cash, incoming cashier, and notes. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1AF89C · [cloudyclient.exe](../../packages/coinriver-server/cloudyclient.exe) @ 0x4604 · [language.lpk](../../packages/coinriver-server/language.lpk):1424 |
| `yyyjbmx` | Cashier shift itemized totals | Opening accounts, recharges, sales, refunds, card activity, debts, expenses, bonuses, and other amounts per cashier shift. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1D95AC · [cloudyclient.exe](../../packages/coinriver-server/cloudyclient.exe) @ 0x4658 · [language.lpk](../../packages/coinriver-server/language.lpk):1423 |
| `zddlczy` | Automatic operator sign-in settings | Operator identifier and credential field for the operator auto-login setting. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B7198 |

## Membership

| Table | English name | What it holds | Purpose evidence |
|---|---|---|---|
| `gjhy` | Membership tiers | Tier name, points threshold, upgrade bonus, and discount settings. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B5308 · [language.lpk](../../packages/coinriver-server/language.lpk):307 |
| `gjhyzs` | Membership-tier top-up bonuses | Category, recharge amount, bonus amount, and a flag. The tier setup form exposes bonus settings. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1EC230 · [language.lpk](../../packages/coinriver-server/language.lpk):332 |
| `hysjjl` | Membership upgrades | Account, points, bonus, remarks, event time, and cashier. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1AE1F0 · [cloudyclient.exe](../../packages/coinriver-server/cloudyclient.exe) @ 0x42C4 · [language.lpk](../../packages/coinriver-server/language.lpk):1600 |
| `jfdhbz` | Points redemption rules | Points required, payment or credit value, reward item, and redemption category. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1C8A20 |
| `jfdhjl` | Points redemption history | Member, points used, monetary value, cashier, time, remarks, and reward type. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B11B4 · [cloudyclient.exe](../../packages/coinriver-server/cloudyclient.exe) @ 0x439C |
| `jffbsz` | Points multiplier schedule | Rule type, date, and points multiplier. Queries look up a multiplier by date and type. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1C335C |
| `zshyr` | Member-day bonus rules | Member tier and rule type, weekday or date, top-up range, and bonus amount. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1C2E88 |
| `zssz` | Bonus thresholds | Member tier, rule type, lower and upper top-up amounts, and bonus amount. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1C2D94 |

## Sessions

| Table | English name | What it holds | Purpose evidence |
|---|---|---|---|
| `bscdzh` | Saved time-package accounts | Account, rate or area code, fee, session window, record time, and cashier for saved package sessions. The exact event that saves a row is unclear. | Tentative · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1A2568 |
| `bsdl` | Time-package sign-ins | Account, fee, and rate or area code for package sign-in or selection. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B8814 |
| `bsxj` | Time-package continuation | Account, fee, and start and end times held while a time-package session continues or is extended. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1AEF3C |
| `guajizh` | Suspended session accounts | Account, suspension credential field, display message, and suspension time. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1A1C8C |
| `hybsks` | Member package start times | Membership account and the start time of its package. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1AF1BC |
| `hybssc` | Member package time allowances | Member account, allowed duration, and an end time. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1AEEAC |
| `hyxxjl` | Member session history | Member and workstation, start and sign-in times, end time, duration, fee, rate, charging unit, and cashier. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1AF2B0 |
| `zjmzh` | Workstation session accounts | Workstation, customer and ID fields, deposit, running balance, timing and duration, account or session modes, cashier, promotional amounts, and settlement state. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x19E9B8 · [changedata.exe](../../packages/coinriver-server/changedata.exe) @ 0x3544 · [cloudyclient.exe](../../packages/coinriver-server/cloudyclient.exe) @ 0x478C · additional references in CSV |
| `zybsxj` | Flexible time-package continuation | Account, rate or area code, duration and price, remaining time, and the current package window. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1AEF78 |

## Rates

| Table | English name | What it holds | Purpose evidence |
|---|---|---|---|
| `bysz` | Monthly plan settings | Plan identifier, plan count, usage time allowance, fee, billing mode, and operator. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1CC9E0 |
| `flsz` | Billing rate schedules | Rate code, customer tier, label, day and time ranges, unit price, billing units, package marker, and change details. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B472C · [changedata.exe](../../packages/coinriver-server/changedata.exe) @ 0x3358 · [language.lpk](../../packages/coinriver-server/language.lpk):53 |
| `fqqbj` | Zone starting charges | Customer tier, zone, and initial session charge for temporary users. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1C2F98 · [language.lpk](../../packages/coinriver-server/language.lpk):2484 |
| `fqzxsf` | Zone minimum charges | Zone, customer type, and minimum fee. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1C3478 |
| `mfsjd` | Free-use time windows | Account and time-window configuration for free use. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1AF260 |
| `qydm` | Rate-area codes and machine ranges | Area or rate code, start and end workstation values, client message text, IP-based assignment flag, priority, description, update time, and operator. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1AA9DC · [changedata.exe](../../packages/coinriver-server/changedata.exe) @ 0x35EC |
| `zhfjf` | Account surcharge definitions | Charge name, unit price, and a quantity or category field. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x19F86C · [language.lpk](../../packages/coinriver-server/language.lpk):59 |
| `zybsfl` | Flexible time-package rates | Area or rate code, user tier, package duration, price, permitted start and end, and weekday field added by the app. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B24AC |

## Billing

| Table | English name | What it holds | Purpose evidence |
|---|---|---|---|
| `appglyfy` | Manager app fees | Account-linked app fees, fee type, cashier, and timestamp. The console totals these amounts in cashier reports. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1AA958 |
| `csfd` | Subcharge terminal settings | Maps a numbered subcharge terminal to a client computer IP address. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B4DBC · [language.lpk](../../packages/coinriver-server/language.lpk):2677 |
| `csffy` | Subcharge terminal transactions | Terminal number, customer account, opening and bonus amounts, operator, time, and a type code. Reports total opening and bonus amounts by type. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B4FB0 · [cloudyclient.exe](../../packages/coinriver-server/cloudyclient.exe) @ 0x4818 |
| `czkcz` | Prepaid card redemption | Card and receiving account, face value, price, redemption time, and operator. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B2A78 · [language.lpk](../../packages/coinriver-server/language.lpk):78 |
| `czkh` | Prepaid card inventory | Card code and credential field, value and price, status, issue and sale times, operators, and redemption account and time. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B2834 · [language.lpk](../../packages/coinriver-server/language.lpk):1232 |
| `czkxsmx` | Prepaid card sales and returns | Card code, transaction type, value, sale or return price, time, and cashier. Reports handle positive and negative prices separately. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1AFEA4 · [cloudyclient.exe](../../packages/coinriver-server/cloudyclient.exe) @ 0x45B0 · [language.lpk](../../packages/coinriver-server/language.lpk):1747 |
| `czmx` | Account top-up details | Customer, top-up amount, bonus amount, cashier, and time. Application updates add a workstation field. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1A1F84 · [cloudyclient.exe](../../packages/coinriver-server/cloudyclient.exe) @ 0x41D4 |
| `fjfjl` | Surcharge transactions | Account, charge name, unit price, quantity, total, time, and cashier. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1A23D0 · [cloudyclient.exe](../../packages/coinriver-server/cloudyclient.exe) @ 0x4274 · [language.lpk](../../packages/coinriver-server/language.lpk):59 |
| `hydkjz` | Member-account deductions at a device | Identifier, member account, amount deducted, time, and cashier. The stored fields do not identify a payment processor. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1D4938 |
| `hyzjfy` | Member surcharges over time | Member account, charge interval, fee, and a settlement marker. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1AE0EC |
| `hyzzmx` | Member credit transfers | Source and destination accounts, amount, transfer time, cashier, and transfer type. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B2AF0 · [cloudyclient.exe](../../packages/coinriver-server/cloudyclient.exe) @ 0x4318 · [language.lpk](../../packages/coinriver-server/language.lpk):1677 |
| `kafei` | Card fee setting | A single fee amount. The identifier suggests card fees, and the template supplies no further purpose or currency information. | Tentative · wbgl2015_Data.MDF page 8, record 0x1048 |
| `kqhjsf` | Special workstation charge records | Customer and tier, fee, machine, operator, time, and notes. The code looks these up by account. The fee trigger is unclear. | Tentative · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1C34B8 |
| `lszd` | Temporary-session current bills | Temporary user, account and workstation, sign-in and end times, elapsed use, rates, package and discount information, cashier, and settlement timing. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1A248C · [readlszd.sql](../../packages/coinriver-server/readlszd.sql):28 · [readzhen.sql](../../packages/coinriver-server/readzhen.sql):64 · additional references in CSV |
| `lxtk` | Temporary-session refunds | Account and customer, amount refunded, deposit and amount collected, time, cashier, and session transfer history. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1AA844 · [cloudyclient.exe](../../packages/coinriver-server/cloudyclient.exe) @ 0x4490 · [writezdadlyen.sql](../../packages/coinriver-server/writezdadlyen.sql):287 · additional references in CSV |
| `qzgl` | Debt and repayment ledger | Customer, contact and account references, debt or repayment amount, guarantor, operator, time, and notes. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1AFD60 · [changedata.exe](../../packages/coinriver-server/changedata.exe) @ 0x3688 · [cloudyclient.exe](../../packages/coinriver-server/cloudyclient.exe) @ 0x43F0 · additional references in CSV |
| `ssbz` | Checkout price adjustments | Customer and account, expected charge and actual charge, settlement time, explanation, and cashier. Page 78 of the manual describes recording checkout discounts. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1D4264 · [cloudyclient.exe](../../packages/coinriver-server/cloudyclient.exe) @ 0x44E0 · translated customer guide, p. 78 |
| `yajin` | Workstation deposits | Workstation, deposit amount, opening time, cashier, deposit type, and related bonus or credit. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1D9378 · [cloudyclient.exe](../../packages/coinriver-server/cloudyclient.exe) @ 0x443C · [writezdadlyen.sql](../../packages/coinriver-server/writezdadlyen.sql):641 · additional references in CSV |
| `zcfy` | Operating expenses | Expense amount, timestamp, notes, and cashier. The console totals expenses over time and by operator. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1AFA74 · [cloudyclient.exe](../../packages/coinriver-server/cloudyclient.exe) @ 0x46B4 |
| `zdmx` | Settled bill details | Customer and account, session and workstation, times and duration, prices and fees, remaining balance, discounts, cashier, and ID reference. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1AA7D0 · [cloudyclient.exe](../../packages/coinriver-server/cloudyclient.exe) @ 0x47C8 · [writezdadlyen.sql](../../packages/coinriver-server/writezdadlyen.sql):132 · additional references in CSV |
| `zhsxzsjl` | Account-attribute bonus history | Account and attribute, recharge amount, multiplier or ratio, bonus, cashier, and time. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1C63D0 |
| `zhyajin` | Account opening deposits | Account, amount deposited, bonus, opening time, operator, and deposit type. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1AA714 · [cloudyclient.exe](../../packages/coinriver-server/cloudyclient.exe) @ 0x4730 · [language.lpk](../../packages/coinriver-server/language.lpk):1948 |
| `zydejl` | Manual workstation openings and top-ups | Workstation, customer and ID reference, event type, deposit and bonus, opening and closing times, and operator. The matching report includes openings without a deposit. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B1224 · [language.lpk](../../packages/coinriver-server/language.lpk):1900 |

## Orders

| Table | English name | What it holds | Purpose evidence |
|---|---|---|---|
| `openorderid` | Workstation opening orders | Order ID, workstation and rate identifiers, session and package windows, prices, fees, flags, and timestamp. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1F203C |
| `payorderid` | Account and top-up payment orders | Order, account and name, rate and tier, recharge and bonus, identity and credential fields, package dates, payment or order type, and timestamp. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1F1F0C |
| `smspxd` | Scan-to-order merchandise | Order, workstation, product and quantity, account, account-deduction and payment status, cashier, and time. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1C4C20 |
| `sporderid` | Merchandise payment order items | Order number, product type and name, price, quantity, customer account, and timestamp. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1F1FC4 |
| `weixincharge` | WeChat account top-ups | Customer and tier, local and WeChat order IDs, user identity reference, amount recharged and bonus, time, and cashier. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B3728 · [language.lpk](../../packages/coinriver-server/language.lpk):2979 |
| `zhorderid` | Account order references | Order number, associated customer account, and timestamp. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1F1F78 |

## Workstations

| Table | English name | What it holds | Purpose evidence |
|---|---|---|---|
| `bgbkhjcx` | Programs allowed to stay open on lock | Client executable names exempted from the lock-state close policy, with the operator and entry time. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1AF4DC · [language.lpk](../../packages/coinriver-server/language.lpk):657 |
| `fqip` | Zone-to-IP assignments | Maps a named zone to workstation IP addresses. The supplied account-query procedure uses it to look up a workstation's zone. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1A16A0 · [readzhen.sql](../../packages/coinriver-server/readzhen.sql):57 |
| `fqmc` | Zone names and options | Zone names. An application schema update adds a private-room marker. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1A222C · [language.lpk](../../packages/coinriver-server/language.lpk):52 |
| `gbkhjcx` | Programs closed on lock | Executable names in the lock-state close list, with operator and timestamp. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1AF398 · [language.lpk](../../packages/coinriver-server/language.lpk):58 |
| `huanji` | Workstation changes and swaps | Guest workstation, source and destination machines, deposit, start or settlement time, and operator. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1A20E8 · [language.lpk](../../packages/coinriver-server/language.lpk):2643 |
| `jykhjcx` | Programs blocked during client use | Executable names in the client program restriction list, with operator and timestamp. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1AF414 · [language.lpk](../../packages/coinriver-server/language.lpk):58 |
| `khdxx` | Client messages | Workstation, timestamp, message type, and message text. The console displays them in its client message and reply view. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1C0DB4 · [language.lpk](../../packages/coinriver-server/language.lpk):2470 |
| `khdyjxx` | Client hardware inventory | Workstation name, CPU, memory, storage, graphics, display, network and audio devices, keyboard, mouse, and camera information. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x19F544 · [language.lpk](../../packages/coinriver-server/language.lpk):2498 |
| `khjtx` | Workstation reminders or status notes | Computer name, status, and note. The exact kind of reminder or state is unclear. | Tentative · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1A13D4 |
| `khzj` | Workstation directory and layout | Computer name, IP and MAC addresses, layout coordinates, and notes. Later schema changes add equipment, layout, and room fields. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x19E874 · [changedata.exe](../../packages/coinriver-server/changedata.exe) @ 0x34A0 · [language.lpk](../../packages/coinriver-server/language.lpk):55 |
| `mfxzjq` | Free-account workstation restrictions | Pairs free-use accounts with workstation names for machine-specific restrictions. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1AF200 · [language.lpk](../../packages/coinriver-server/language.lpk):2633 |
| `paidui` | Customer queue | Queue number, guest name, time, and operator. The console lists entries by time. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1C0A04 |
| `xzjq` | Per-workstation daily counters | Workstation, date, and count. The console totals the counts by date, and the exact counted event is unclear. | Tentative · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B2C54 |
| `zhhjjl` | Account workstation transfer history | Account, start and transfer times, workstation, and description of the move. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1A2034 |

## Rooms

| Table | English name | What it holds | Purpose evidence |
|---|---|---|---|
| `roomname` | Room directory | Room label, row identifier, and timestamp. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1F2548 |
| `roompc` | Workstations assigned to rooms | Room, workstation, state, duration, rate, and time. Application updates add an account and category. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1A165C |
| `roomrate` | Private-room rates | Room, duration, price, and timestamp. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1CCCBC |

## Devices

| Table | English name | What it holds | Purpose evidence |
|---|---|---|---|
| `dksb` | Switch controller inventory | Named devices and their IP addresses and switch counts. The schema does not identify the hardware model. | Tentative · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B665C |
| `kxwxdksb` | External switching endpoints | Device IP, port, and number of switches. The name and code suggest an alternate controller, and its exact hardware is unclear. | Tentative · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1C4FD8 |
| `sbczjl` | Equipment rental and return history | Equipment identifiers and type, rental window and state, deposit, rent, discount, customer identity/contact fields, operator, and notes. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B0088 · [language.lpk](../../packages/coinriver-server/language.lpk):911 |
| `sblx` | Equipment types | Equipment category name and an icon or image reference field. | Inferred · wbgl2015_Data.MDF page 8, record 0x13A4 |
| `sbxx` | Equipment inventory and status | Device type, identifier and label, rental start/end, status, rental type, operator, and notes. | Inferred · wbgl2015_Data.MDF page 8, record 0x13E0 |
| `tzkg` | Identifier-to-switch mapping | Feature identifier, device IP address, and switch number. The association with a particular device type is unclear. | Tentative · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B3B14 |
| `tzlbxx` | Feature identifier lists | Feature identifier and list ID. The exact role of the list is unclear. | Tentative · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1C0B38 |
| `wifizh` | Wi-Fi customer accounts | Account, customer and ID reference, paid amount, session allowance, creation time, cashier, and category. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B0010 · [language.lpk](../../packages/coinriver-server/language.lpk):994 |

## Inventory

| Table | English name | What it holds | Purpose evidence |
|---|---|---|---|
| `gyssz` | Supplier directory | Supplier name, phone, contact, address, and notes. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1DE460 |
| `pdjl` | Stocktake history | Product, category, barcode, recorded and counted stock, inventory variance, timestamp, and cashier. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1DE690 |
| `spcs` | Merchandise sales history | Account or cash sale, item IDs and names, unit price, quantity, total, account-deduction flag, cashier, and sale time. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1A243C · [cloudyclient.exe](../../packages/coinriver-server/cloudyclient.exe) @ 0x4560 · [language.lpk](../../packages/coinriver-server/language.lpk):64 |
| `spjhjl` | Stock purchase and movement history | Product category and name, price, quantity, movement type, time, and operator. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1DDD30 · [language.lpk](../../packages/coinriver-server/language.lpk):62 |
| `spkc` | Merchandise inventory | Item name, price, quantity, category, last update, and operator. Application updates include barcode and rental or sale pricing fields. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B23F8 · [language.lpk](../../packages/coinriver-server/language.lpk):60 |
| `splb` | Merchandise categories | Item category names. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1CE4A8 |
| `spzlfy` | Merchandise rental charges | Account, item name, order method, fee amount, payment type, order reference, charge type, cashier, and time. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1C601C · [language.lpk](../../packages/coinriver-server/language.lpk):3145 |
| `spzljl` | Merchandise rental transactions | Account and client, product, rental method and pricing, quantity, deposit and refund, fee, payment type, order, times, status, and cashier. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1A25F0 · [language.lpk](../../packages/coinriver-server/language.lpk):3122 |

## Entertainment

| Table | English name | What it holds | Purpose evidence |
|---|---|---|---|
| `bfgq` | Song playback requests | Song and artist names, a suffix marker, and the workstation that requested or played the song. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) CREATE @ 0x1BB8D0 |
| `cjjl` | Lucky Draw results | Prize name, category, draw time, cashier, and notes. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1E6684 · [language.lpk](../../packages/coinriver-server/language.lpk):2035 |
| `cjjp` | Lucky Draw prize settings | Prize names, categories, and prize quantities. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1E663C · [language.lpk](../../packages/coinriver-server/language.lpk):2071 |
| `gqlb` | Song catalog | Artist and song names, a file suffix, and an availability or status value. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B25F4 |
| `gszjm` | Artist list | An artist-name field used alongside the song catalog. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) CREATE @ 0x1BB4F8 |
| `mjjl` | Lucky Touch results | Prize name, event time, operator, and notes. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1E6948 · [language.lpk](../../packages/coinriver-server/language.lpk):120 |
| `mjjp` | Lucky Touch prizes | Prize name and category for the Lucky Touch tool. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1E4ECC · [language.lpk](../../packages/coinriver-server/language.lpk):2122 |
| `youxi` | Game activity records | Workstation, application and game names, timestamps, game-time value, and executable or library details. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1E9100 |
| `yxm` | Game names | Maps an application or executable name to the displayed game name. | Inferred · wbgl2015_Data.MDF page 8, record 0x1680 |

## Reports

| Table | English name | What it holds | Purpose evidence |
|---|---|---|---|
| `fqszl` | Hourly zone occupancy | Zone and date with 24 hourly slots used for zone utilization reporting. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B482C · [cloudyclient.exe](../../packages/coinriver-server/cloudyclient.exe) @ 0x5160 |
| `zxjq` | Online workstation snapshot | Zone, workstation name and IP, user type, and row ID. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B4D68 · [cloudyclient.exe](../../packages/coinriver-server/cloudyclient.exe) @ 0x51EC |
| `zxrs` | Online user counts | Overall, member, temporary, and package-user counts, plus shift or workstation totals and operator context. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B4CB4 · [cloudyclient.exe](../../packages/coinriver-server/cloudyclient.exe) @ 0x5218 |

## Receipts

| Table | English name | What it holds | Purpose evidence |
|---|---|---|---|
| `dyjbxx` | Receipt header fields | General receipt text or item names and a display flag. The console selects the entries enabled for display. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1DAD30 |
| `dyxx` | Receipt print fields | Receipt text or item names and display flags. The console can list and clear the configured items. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1CC86C |
| `lbkd` | Generic list layout | Ten numbered fields. The console reads the whole table. The meaning of each field is unclear. | Tentative · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1A07E0 |

## Integrations

| Table | English name | What it holds | Purpose evidence |
|---|---|---|---|
| `lstxzbh` | Venue passport reference | A central account or pass identifier, venue number, and timestamp. The issuer and use are unclear from the available code. | Tentative · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1BF9A8 |
| `pcyhbs` | User identifier mapping | Links a feature identifier to a user identifier, with time and operator. The identity provider is unclear. | Tentative · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1A259C |
| `yztxz` | Passport account registry | Pass or account identifier, credential field, timestamp, and state. The associated identity service is unclear. | Tentative · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1A64A0 |

## Configuration

| Table | English name | What it holds | Purpose evidence |
|---|---|---|---|
| `ckdxwz` | Window size and position | Stored window height, width, left and top coordinates, and window state. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B2F28 |
| `fwdipdk` | Server IP and port settings | Internal and external address and port settings with a row identifier. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1D97BC · [cloudyclient.exe](../../packages/coinriver-server/cloudyclient.exe) @ 0x51BC |
| `kjaj` | Keyboard shortcuts | Shortcut index, key name and key code, and shortcut status. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1B1C5C · [language.lpk](../../packages/coinriver-server/language.lpk):2527 |
| `sjsz` | Software update settings | Download location, version, file name, size, release notes, and minimum or required version field. | Corroborated · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1AB52C · [language.lpk](../../packages/coinriver-server/language.lpk):3003 |
| `yybb` | Version or report entries | Date or time, name, suffix marker, and status. There is no matching UI label to distinguish release metadata from report metadata. | Tentative · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) CREATE @ 0x1BB30C |
| `zcxx` | Software registration state | Registration code, registration dates, type, sign-in time, and last verification time. | Inferred · [coinserver.exe](../../packages/coinriver-server/coinserver.exe) @ 0x1A01A4 |
