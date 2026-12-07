# YQS Internet Café Management Software

## English translation of the customer guide

Source · `摇钱树网吧管理软件.pdf`, 131 PDF pages. The page numbers below are PDF page numbers. The PDF metadata records September 7, 2026 as the creation date. Source SHA-256 is `8d37330ddcc9ed2f0eec80d1b2336b12992d5279be431495c7d8154f63d8e0ac`.

This translation follows the written instructions page by page, consolidates the repeated contents entries and wording, and translates selected screenshot labels where they add information. Privileged workstation controls are summarized at the feature level. Example credentials and site-specific values are omitted. The screenshots illustrate the vendor's workflow. See the [summary and analysis](YQS-Customer-Guide-Summary.md) for comparison with the inspected client.

## Pages 1–4 · Contents

| PDF pages | English section title |
|---|---|
| 5 | Product introduction and server console |
| 6–16 | Daily operations |
| 17–42 | System settings |
| 43–59 | Merchandise management and Douyin group-buying vouchers |
| 60–65 | Membership management |
| 66–69 | Recharge cards |
| 70–81 | Reports and record lookups |
| 82–87 | Database backup, recovery, and cloud storage |
| 88–99 | Utilities, announcements, and self-service payment setup |
| 99–102 | Entertainment and prize draws |
| 102–105 | Help, activation, and updates |
| 106–108 | Self-service payments and exception handling |
| 108–110 | Live reporting |
| 110–125 | Workstation menu on the server |
| 126–131 | Customer workstation client and advanced settings |

## Product introduction and server console

- **Page 5.** YQS Internet Café Management Software is a billing and management product for small, medium, and large cafés, with support for chains. The publisher says it is used in cafés, computer rooms, and hotels, and offers localized editions including English, French, Japanese, Turkish, and Spanish. It describes its Malaysian B3 edition as officially designated for that market and identifies the company as Zhengzhou Yuetai Zhiyuan Technology Co., Ltd. At the server sign-in window, the operator enters a username and password. The console includes Daily Operations, System Settings, Merchandise, Membership, Recharge Cards, Reports, Database Management, Utilities, Entertainment, and Help.

## Daily operations

- **Page 6.** Daily Operations includes individual and batch account creation, owner mode, operator changes, top-ups, checkout, rate activation, messages, shift handovers, console and Windows desktop locking, account and machine lookup, debts, other expenses and income, selection of the server's LAN address, and exit. For an individual account, choose temporary customer or member, enter account and customer information, opening credit, bonus credit, notes, and the billing and payment options. Fixed-window and flexible time packages require rates to be set first.
- **Page 7.** Batch account creation takes the user type, rate type, opening amount, bonus, password option, and number of accounts. Existing accounts are skipped. The guide describes a local text export for generated account details. Owner mode uses a separate owner password.
- **Page 8.** To change operators, select the incoming operator and authenticate. The new operator is shown on the console. For a top-up, look up an account, confirm that its details appear, and enter the amount.
- **Page 9.** A staff-started session can be topped up after the active workstation's balance is displayed. Select a payment method. For batch top-ups, select the account type and range, then enter the amount. The amount determines the bonus when bonus rules have been configured.
- **Page 10.** Timed accounts can be topped up singly or in batches. Look up the account, select the timed-account type, and enter the recharge amount. A top-up by workstation name requires an online, signed-in workstation.
- **Page 11.** At checkout for a temporary or staff-started session, calculate and display the charges, then end the session and collect payment. The option to transfer change can move the remaining amount to a selected online workstation. For notices, choose individual or multiple workstations or a zone, enter the message, and send immediately or schedule it. Existing messages can be cleared or deleted.
- **Page 12.** The shift-handover screen shows both total receipts and itemized income.
- **Page 13.** The console calculates the amount to hand over. A billing setting can reserve unsettled temporary customers' cash deposits so they stay with the next shift. Select the incoming cashier, authenticate, and confirm the handover.
- **Page 14.** A locked management console requires an operator password to reopen. Search for an account to find its active workstation, or search by machine name. To record a debt, identify the user or workstation and enter the customer's name, telephone, amount owed, guarantor, and reason.
- **Page 15.** Find a debt by date and other conditions in Reports and record repayment against the matching entry. Other income and expenses can be recorded separately.
- **Page 16.** If the server's private-network IP changes, select the new address at the server and point the clients to it so customers can sign in. Locking the Windows desktop requires an operator password to unlock. Exiting the server requires authentication. The guide says billing pauses while the server is closed if customers were left signed in, and calls attention to the client continuation duration.

## System settings

- **Page 17.** System Settings covers operator permissions, free and timed accounts, zones, rates, general parameters, workstations, account status, client software maintenance, application restrictions, and surcharges. To add an operator, record the login name, real name, password, and assigned permissions. The guide also lists operator logs and mobile management account binding.
- **Page 18.** Select an existing operator to change their information and permissions. The startup options include running automatically under a selected operator.
- **Page 19.** Filter the operator log by date, criteria, and operator name. A free-use account can be restricted by daily duration, permitted time window, or designated workstation. The form includes account, name, ID number, and password fields.
- **Page 20.** Define a timed account or timed-account type with an identifier, optional day limit, price, and any applicable time limit.
- **Page 21.** Create a named zone, select one or more computers, and assign them to the zone. The interface has a list for computers awaiting assignment.
- **Page 22.** The zone then shows its assigned workstations. A batch-add option can also assign a group to a selected zone.
- **Page 23.** Batch workstation entry accepts the beginning and end of an IP range. Ordinary rates are configured by zone, time interval, and price. Use a weekday-specific entry when prices vary by day.
- **Page 24.** Fixed-window packages such as morning, afternoon, and overnight have a set interval and total charge. A setting permits overlapping fixed-window packages. A flexible package instead specifies zone, eligible user type, qualifying time window, package duration, and total price.
- **Page 25.** Activate the new rate schedule after configuring it. Parameters cover the server, client, billing, card readers, bonuses, time packages, account opening, top-ups, voice prompts, manual session starts, and merchandise. Server settings include low remaining-time alerts, shortcuts, and chain operation.
- **Page 26.** Client settings include when a locked, idle workstation should shut down and how many minutes it may keep running after the server is closed. Billing settings include a short-session grace period, minimum charging units for members and temporary customers, and cash to reserve at shift end.
- **Page 27.** The guide shows card-reader settings. Bonus credit must be enabled before configuring rules. The two modes are an exact top-up amount matched to an award, or a range of amounts mapped to an award limit.
- **Page 28.** Both modes support standard-day or member-day promotions. The first specifies the user category, top-up amount, and bonus amount. The second specifies the category, qualifying amount range, and maximum bonus.
- **Page 29.** Save the bonus rules. Merchandise settings can allow bonus credit to pay for products, which the guide says is off by default. The package settings also cover flexible time packages.
- **Page 30.** Account-opening and top-up settings include a member referral reward expressed as a percentage. A new account can be linked to an existing member.
- **Page 31.** Account lookup can display or set a member's referrer.
- **Page 32.** A qualifying recharge by the new member credits the referrer. Reports provide the referral reward records.
- **Page 33.** Voice prompt settings configure alert sounds. The guide also shows settings for staff-started sessions.
- **Page 34.** Merchandise settings control whether a product can be sold with zero stock. Workstation settings can discover powered-on clients or accept workstation information entered manually. Added computers appear in the server list.
- **Page 35.** One or more workstations can be removed from the console list. The guide lists central installation and upgrades and a hardware inventory that includes the motherboard, graphics card, mouse, and keyboard. Account controls cover closure and disabling member or free-use accounts. Client settings govern hardware alerts.
- **Page 36.** A disabled member or free-use account can be enabled again.
- **Page 37.** The server operator can deploy the client from a shared folder to selected or all managed workstations. Create the Windows share on the server and place the client installer there first. The **Shared name** and **Shared folders** columns list the shares CoinRiver detects on the server. Select the installer from that list. The setup distinguishes the server and workstation Windows administrator credentials and the client's uninstall and super-administrator passwords.
- **Page 38.** The console can upgrade selected or all connected workstations from the configured installer share. It can also update client super-administrator settings centrally. The guide says that changes require connected workstations and discusses persistence when disk restore protection is in use.
- **Page 39.** The console can update clients' server address before a server move or address change. It can also rename connected workstations, for example to organize their order. Renaming restarts the client computer, so the guide recommends doing it when the workstation is idle. Both changes are subject to restore protection.
- **Page 40.** The server can update client lock-screen and standby images. A workstation policy can block specified programs after a successful customer sign-in.
- **Page 41.** A separate lock-state policy lists programs that must close when the workstation is locked and programs that may keep running.
- **Page 42.** Define a surcharge by entering its name, price, and type.

## Merchandise and Douyin vouchers

- **Page 43.** Merchandise tools cover stock, purchases, sales, sales history, mobile QR purchases, and Douyin group-buying vouchers. For incoming stock, enter a category, product name, price, and quantity. Equipment rentals must be enabled in product settings.
- **Page 44.** Rentals can charge by use or by the hour. Existing rental entries can be edited. The cashier can start a rental against an active workstation, and the customer can also start one at the client.
- **Page 45.** The cashier selects the item and collects a deposit. The rental starts after successful payment. On a workstation, customers open Equipment Rental.
- **Page 46.** Customers select the equipment and rental type and pay the deposit by QR code. The server displays a notice so staff can deliver the equipment.
- **Page 47.** Stocktaking records an inventory count for a selected product category and item. The console also shows past counts.
- **Page 48.** Supplier setup records the company name, phone, address, and contact person. Promotions include discounts, spend thresholds, gifts, bundles, and product recommendations. The discount example reduces a ¥10 item to ¥8.
- **Page 49.** A spend-threshold example deducts ¥1 from a purchase of at least ¥20 and displays that offer at checkout.
- **Page 50.** A gift example adds a lighter to a purchase above ¥15 and displays the gift at checkout.
- **Page 51.** A bundle combines items, such as milk and bread, into one offer displayed during a sale.
- **Page 52.** Products can be marked as recommendations and displayed at the point of sale.
- **Page 53.** Filter incoming stock by date and other criteria. For a sale, select the items and payment method and collect payment.
- **Page 54.** Confirm the completed sale. The cashier can charge the balance of a signed-in account.
- **Page 55.** Sales can be filtered by date and criteria or displayed for the current shift or across all records. A separate lookup searches mobile QR purchases by product information.
- **Page 56.** The Douyin tools show current synced vouchers and provide voucher settings.
- **Page 57.** The server lists client redemption exceptions. At the counter, scanning a redemption code can populate the amount when creating or topping up an account.
- **Page 58.** The cashier can also scan a voucher for a temporary customer's session. On the client, customers begin from the sign-in and recharge area.
- **Page 59.** Customers choose temporary use or account recharge and redeem the Douyin voucher. A successful redemption starts the session or credits the account. Reports include detailed voucher-redemption records.

## Membership, recharge cards, and reports

- **Page 60.** Membership tools cover tiers, upgrade history, point redemption, and transfers. To create a tier, enable advanced membership and specify its name, points needed to qualify, upgrade bonus, and applicable discount. Tier-specific rates can instead be configured under Rate Settings.
- **Page 61.** Select an existing tier, edit the details, and save.
- **Page 62.** Define how much opening credit or recharge earns one point. Point multipliers can apply on weekdays or special dates. Enable point redemption to configure redemption options.
- **Page 63.** Set required points, reward category, and reward item. The configured reward appears in the list. Membership upgrades can be searched by date and criteria.
- **Page 64.** Enter an account to see its points, balance, and details. Select a reward. Accounts below the threshold cannot be added to that redemption. Multiple accounts can be processed together, and previous redemptions can be searched.
- **Page 65.** A transfer displays the sending member's balance and accepts a destination account and amount. Past transfers are searchable by date and criteria.
- **Page 66.** The recharge-card menu covers generating, selling, returning, and searching cards and their use history. To generate cards, enter a number prefix, a length of at least ten digits, face value, selling price, and quantity.
- **Page 67.** Confirm successful generation. For a sale, select the face value and an unsold card. The console shows the card number, face value, and price before sale.
- **Page 68.** Confirm the completed sale. A selected card can also be returned. The general card lookup supports date and search filters.
- **Page 69.** Separate reports show recharge-card sales, returns, and redemptions, with date and search filters.
- **Page 70.** Reports include owner accounts, usage charts, account and bill lookups, top-ups, temporary-user refunds, shift handovers, debts, custom-price sessions, surcharges, deposits, and temporary-user discounts. Owner reports show total and itemized charges by time range and operator.
- **Page 71.** Session counts can be viewed for all zones, for a specific zone, or per workstation.
- **Page 72.** Detailed self-service payment records can be viewed through the YQS WeChat official account. Session charts support zones and daily, weekly, monthly, or yearly totals by category.
- **Page 73.** Account search accepts a field and date range. Billing history can be filtered by sign-in or sign-out time and narrowed to the current shift.
- **Page 74.** The recharge report lists added credit in a chosen date range.
- **Page 75.** Temporary-user refund records can show actual payments, refunds, session start and end, transfers between machines, and operator. Shift logs include handover time, receipts, amount turned in, and the incoming cashier. Debt reports include customer and contact details, amount owed or repaid, time, reason, and operator.
- **Page 76.** A custom-price staff-started session allows the operator to set both price and duration separately from the scheduled rate. The guide shows the associated recharge and session records.
- **Page 77.** Surcharge records support filters or an all-records view. The account-opening deposit report can show records for the current cashier's shift or all records since installation.
- **Page 78.** The deposit lookup appears again. At temporary-user checkout, an operator with the assigned permission can apply a discount to the actual amount collected. The report lists these discounts by criteria and time range.
- **Page 79.** Three lookups cover temporary sessions paid for by a member account, rental transactions, and rental deposit or refund details. Each supports search criteria and a time range.
- **Page 80.** Further reports cover messages sent by workstations and bonuses earned through member referrals.
- **Page 81.** The voucher report can filter Douyin redemptions by conditions and date range.

## Database and cloud storage

- **Page 82.** The server offers backup, restore, cleanup, compression, and repair. On-demand and scheduled backups are local. The optional cloud service can synchronize operating data, workstation occupancy, and related information so the owner can view accounts remotely. The backup dialog shows a destination drive or a mapped network drive.
- **Page 83.** Scheduled backups can run once a day or at a chosen hour interval, as illustrated. A database log can be cleaned automatically after it exceeds a specified size. Other options include reminding the operator to back up at exit, forcing an exit backup, displaying a success notification, and setting scheduled-backup retention.
- **Page 84.** A restore can recover account information only, recover closed accounts, or restore the entire database, including member accounts and settings. Choose the appropriate restore mode, backup file, and data source. The pictured dialog warns that pre-2015 databases support account-only recovery. Before cleanup, the guide recommends taking a backup if there is any uncertainty, then selecting the date range and record categories to clear.
- **Page 85.** Compression or repair can be tried when the app reports database errors. The guide says repair may help if corruption is minor. The screen also offers a separate historical-ledger reset.
- **Page 86.** Resetting the historical ledger clears revenue records and their detail. Resetting account balances can include customers who are currently online. The heading also mentions changing all account passwords. Cloud download requires a registered edition and a provider account verified in the software.
- **Page 87.** Enable cloud service in the licensed-service portal and accept its agreement. A red status icon means the service is inactive. If the icon does not respond after activation, the guide suggests clearing the browser cache and retrying. The pictured cloud recovery screen lets the operator select account data and categories such as recharges, sessions, operator logs, debts, refunds, and sales. The example dialog says that account recovery is independent of the selected dates and other records are retained for only ten days.

## Utilities, displays, and entertainment

- **Page 88.** Utilities include table lighting, voice announcements, songs, cloud speakers, a notepad, calculator, font size, operator password, skins, dual displays, and payment support. The guide shows lighting equipment from two suppliers for billiards or card tables.
- **Page 89.** Assign each table to a lighting switch circuit. The console can test switching it on or off and configure the selected controller's parameters.
- **Page 90.** Schedule voice announcements for events such as meals or the start of an overnight rate. The café supplies an audio file. The song console plays music at the venue and accepts requests from clients. The guide says the music library supports local files.
- **Page 91.** The screenshots show how music is added and where to bind a cloud speaker.
- **Page 92.** To send a speaker notice immediately, select its recipients and enter the message. Scheduled notices can go to active workstations or the hall. Set the message, delivery time, number of repetitions, and interval.
- **Page 93.** The graphical seating map is a separately charged module. Queue registration uses the customer's name and a registration action.
- **Page 94.** The notepad records requests or notes for the owner. The utilities also include a calculator and font size settings. Changing the current operator's password requires the old and new passwords.
- **Page 95.** Skins can be disabled or switched. The guide dates dual-display support to version 2016.8.1. The cashier and customer screens can show different content, and the customer screen can display layouts, checkout details, and announcements.
- **Page 96.** Detailed display settings include announcement content and QR images. A separate action restores the secondary window's startup position. Announcement management can add, delete, or edit notices.
- **Page 97.** Choose an announcement type and position, enter the text and any other needed fields, preview it, then confirm. Saved announcements appear in the list.
- **Page 98.** The announcement service can be started, reset, or stopped. A separate utility opens customer self-service payment and supports manual handling of its orders.
- **Page 99.** The payment utility can reconnect to the payment service after a problem. Accounts can also be checked through the YQS WeChat official account. Entertainment contains two distinct prize-draw tools.
- **Page 100.** In the first prize-draw tool, define the prizes in Settings, enter the entrant's information, and start the draw. The space bar can start it.
- **Page 101.** Previous draws can be looked up. The second draw tool has settings for prize categories, rewards, and rules.
- **Page 102.** In the second tool, the space bar starts and stops the draw. Detailed past outcomes appear in the results lookup. The Help section follows.

## Help, self-service payments, and live reporting

- **Page 103.** Help includes About, Open Installation Folder, Help Center, Activation, Online Update, and Feedback. About shows the version, project team, and release history, including improvements and new features.
- **Page 104.** Open Installation Folder goes directly to the app's installed location. Help Center opens the vendor's support site with FAQs, self-service help, customer support, videos, and documentation. The guide also shows the product activation screen.
- **Page 105.** The guide describes buying a license through the company or its official Taobao shop, contacting support for activation, and entering the registered account's email. It quotes a five-to-ten-minute registration time after payment confirmation. It also describes a one-click update that downloads and applies a newer version, and lists a feedback option.
- **Page 106.** Self-Service Payments shows activation and orders, payment-service reconnection, paid but uncredited orders, and exceptions from scanner boxes or face payments. The status and orders action opens a browser portal for sign-in with the provider account. The guide also points owners to the official WeChat account for account lookup.
- **Page 107.** The portal shows the selected store's income. The server offers a reconnect action for payment interruptions and a report for paid orders that have not been credited.
- **Page 108.** Scanner-box and face-payment exceptions have a dedicated view. Live Data shows the current shift's sales total, seat occupancy, and product sales rankings.
- **Page 109.** The member overview shows total members, new members for the shift, and balances. Live usage includes the number of sessions and the share by customer type.
- **Page 110.** The server's workstation context menu shows common operations. Available actions differ according to whether the workstation is on.

## Workstation actions available to staff

- **Page 111.** Staff can start a session using a standard rate, flexible time package, or fixed charge. For a fixed time window, the dialog calculates the deposit through the end of the window. A member can also sign in or reserve a seat through the server using their account credentials and an applicable rate.
- **Page 112.** The workstation menu can create a member or temporary account with customer and identity fields, opening credit, and bonus credit. Temporary customers can be configured to use the workstation first and pay later. Package settings govern automatic conversion. Checkout displays the user, deposit, elapsed time, and change due.
- **Page 113.** Staff can close sessions for members, super-administrators, and free-use accounts. The account recharge screen first looks up the account and then displays any configured bonus for the amount.
- **Page 114.** To recharge a manually started session, select the workstation and view the balance. Batch recharge accepts an account category, account range, and amount.
- **Page 115.** Timed-account recharges support single or batch operation. A top-up by workstation name requires the workstation to be online and signed in, so the operator can see the user's details and balance.
- **Page 116.** Staff can move a customer's session to another workstation. Dragging the workstation icon is another way to move it. Current-session history shows the sign-in and workstation-change times.
- **Page 117.** Staff can convert a session to a configured fixed-window rate. The manual describes remote monitoring of connected client screens when permitted by the server settings. The view initially opens in read-only mode and authorized operators can enable interaction. Staff can also send notices to workstations.
- **Page 118.** Flexible packages must be configured before converting a session. Shutdown options cover individual or multiple workstations, unsigned-in workstations, or all managed workstations.
- **Page 119.** Restart is available for selected or all workstations. The guide describes a server-initiated uninstall for a connected, locked client that presents a confirmation on the workstation. Staff can start and end free-use sessions for selected or all workstations.
- **Page 120.** The server can release a user's standby lock, change workstation volume, and request remote startup for selected or all workstations. Hardware inventory includes the machine name, CPU, memory, storage, graphics, display, network and sound adapters, keyboard, mouse, and camera.
- **Page 121.** A surcharge must first be configured before staff can apply it to a selected workstation. A merchandise purchase can be charged to the account or workstation session.
- **Page 122.** The cart shows product details. Payment defaults to the current account when charging a session. Staff can also view or cancel surcharge and merchandise deductions.
- **Page 123.** Select a rental item, choose per-use or hourly rental, and collect payment. Rental return is a separate settlement action.
- **Page 124.** The console can display processes running on a selected managed workstation and record a fault reminder for an affected machine.
- **Page 125.** The guide lists a permission-dependent server-side workstation super-administrator action for maintenance. It also lists door and light controls for one or more devices.

## Customer workstation client

- **Page 126.** Members sign in with an account and password. The workstation also has a distinct super-administrator sign-in. The customer menu offers balance, standby, help, conversion to a time package, sign-out, and More. To top up, specify the account, recharge type, and amount. Balance shows the account, session start and duration, remaining credit, paid credit, and bonus credit.
- **Page 127.** Standby locks the session with a customer-set password and optional message. Enter that standby password to resume. Conversion to a time package must be enabled in the server's package settings.
- **Page 128.** More offers purchases, workstation changes, recharge-card top-ups, transfers, password changes, loyalty points, flexible packages, and song requests. Merchandise can be paid for from an account balance or by scanning a payment QR code.
- **Page 129.** A customer in a manually started session can choose a replacement workstation. To redeem a recharge card, enter the receiving account and card number.
- **Page 130.** To switch to a flexible package, choose the desired package and confirm. The account needs enough credit. To sign in as the client administrator, leave the Account field empty on the client lock screen, enter the configured client administrator password in the Password field, and select Sign In. Advanced Settings should open automatically. If it stays closed after sign-in, right-click the YQS Client icon in the Windows notification area and select **Advanced Settings** (`高级设置`).
- **Page 131.** Screenshot-only page. **Advanced Settings** shows controls for the client administrator and uninstall passwords, network-adapter selection, the server IP, Windows automatic sign-in, lock-screen image, sign-in window placement, and desktop shortcuts. It also shows options for client uninstall, quick shutdown, the system Task Manager, the client taskbar icon, and dual lock screens. Shortcut choices include sign-in, standby, checkout, help, purchases, balance, packages, transfers, workstation changes, password changes, and recharge.
