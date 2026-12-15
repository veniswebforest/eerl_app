# EERL project status

Tracks what is finished, what is in progress and what is pending, per project tag (see "Project tags" in `AGENTS.md`). Claude reads this at the start of each request and updates it when a functionality is finished, found broken or newly requested.

**Last updated:** 15 Dec 2026

## How to read the status

| Status | Meaning |
| --- | --- |
| Done | Written, `dart analyze` clean, tests pass |
| Done, not seen on phone | As Done, but not checked on a real phone or against the real server yet |
| In progress | Started, not finished |
| Pending | Asked for or known, not started |
| Problem | Does not work as it should; the cause is listed |

"Verified" says how far it was checked: `tests` (widget or unit tests), `phone` (run on the real phone), `server` (against the real API).

## How to keep this file

- After finishing a functionality, add or change its row: status, date, how it was verified, and the `@main` files that changed when a module task touched the database.
- Never write Done without a clean analyze and passing tests for it.
- A failing test that was already failing before the change goes under "Known problems", not under the feature.
- Move rows from Pending to Done; do not delete finished rows. Add new requests as Pending the moment they are asked.
- Git is done by the user, never by Claude. A row says "code written", not "committed".

---

## @main (`eerl_app`)

The real app: login, bootstrap sync, SQLite, router, collection agent and supervisor screens.

### Design prototypes

| Prototype | Date | Verified | Notes |
| --- | --- | --- | --- |
| [Collection Supervisor HTML](collection-supervisor.html) · SUP-M01 through SUP-M11 | 15 Dec 2026 | Firefox rendered 124 scenarios at 375 and 320 px with no detected horizontal overflow. All 163 workflow checks passed. | Standalone sample data based on the written brief. Original Figma frames unavailable for comparison. No Flutter or database changes. |

### Done

| Functionality | Date | Verified | Notes |
| --- | --- | --- | --- |
| Expense subcategories (1 Dec 2026 doc): table `expense_subcategories`, `expenses.subcategory_id`, database version 17 with one scope reset, bootstrap storage, optional second picker on Log expense, "Fuel › Diesel" display | 3 Dec | tests | Not seen on phone or server. `docs/project-context` not updated |
| First-login "Syncing data..." cover over the whole dashboard and its bottom bar, 95% white | 3-4 Dec | tests | Used by `@main`, `@driver-ps` and the Supervisor home |
| Driver and Pickup Supervisor login shows the same sync cover; the home shows zeros behind it, never sample data | 3 Dec | tests | `lib/shared/widgets/initial_login_sync_overlay.dart` |
| Language change: dates follow the chosen language (`Intl.defaultLocale`), about 45 hardcoded English texts translated (en, gu, hi) | 4 Dec | tests | Gujarati and Hindi wording needs a human read |
| Profile screen: name under the photo centered | 4 Dec | tests | |
| Outbound queries added for `@driver-ps`: team of a trip with busy people, the route's own team, extra pickup address | 3 Dec | tests | `lib/features/outbound/data/outbound_queries.dart` |
| Route sync trail: records what each sync and scope reset did to `pickup_routes` | 7 Dec | tests | `lib/core/local_database/outbound/route_sync_trail.dart`; read from `sync_meta` key `diag_route_sync_trail` |
| Full local data wipe: Android backup is now off on the application (it was on the activity, where Android ignores it), plus Android 12+ rules that exclude everything from Google backup and phone-to-phone transfer, so an uninstall and reinstall no longer brings back the login or the database. Logout also removes every saved preference except language and theme (session, app lock, last printer, a waiting camera result) | 14 Dec | tests, manifest build | `AndroidManifest.xml`, `res/xml/data_extraction_rules.xml`, `auth_session_storage.dart`, `auth_repository.dart`, `auth_provider.dart`; test `test/core/local_database/logout_wipe_test.dart` (every table empty after logout). Not seen on phone. A phone that already restored old data needs one uninstall of the new build |
| Collection slip printing on Bluetooth, Wi-Fi and USB printers of any company: the slip had no cut command and went to Bluetooth printers slowly. Now it ends with a feed and the chosen cut (partial, full or none), the blank tail of the picture is not sent, the slip goes as raster bands built off the main thread, and a Bluetooth printer is written to on its own write characteristic, without an answer to every piece unless Safe is chosen. Printer settings sheet (paper 58 or 80 mm, auto cut, speed Safe, Normal or Fast, blank lines before the cut) in the print picker, saved on the phone and kept on logout | 14 Dec | tests | Not seen on a real printer. `lib/core/services/thermal_printer_service.dart`, `thermal_printer_settings.dart`, `lib/features/collection/widgets/printer_settings_sheet.dart`. A printer with no cutter needs "No cutter"; if the print is garbled choose Safe, if still slow choose Fast |
| Collection slip: one new design everywhere. The old on-screen card is gone; the screen shows the slip exactly as it prints (monospace preview, 80 mm by default: 48 letters wide, a four-column item table), the printer gets that text, and Share sends a picture of it. Marks like "·" and "–" are made plain so a name such as "Webforest Test · Agent" no longer pushes the slip back to the old picture; a line in Gujarati or Hindi is drawn in its place as a small picture while the rest stays text. Paper size now defaults to 80 mm | 14 Dec | tests | Not seen on a real printer. `thermal_slip_text.dart`, `thermal_slip_raster.dart`, `slip_preview.dart`, `collection_receipt_screen.dart`. Cause of the old design on the phone: the saved agent and centre names contain "·", so the slip was judged not printable as text |
| Compact slip and setup for any printer: the slip can use the printer's small font (B) with tight lines (Compact is an option, off by default; the default slip is the normal one again), joins what fits on one line (slip no and date, agent and type, the three totals) and drops lines that only repeat, so it is about 22 lines instead of 35. Printer settings now also have: the name at the top (show or hide, and change it, default "EERL"), Compact or Normal, and a side margin (none, small, medium, large) that is sent to the printer (left margin and print width) so the text is not cut off at the side; the preview shrinks a line to fit instead of clipping on a phone. Default feed before the cut is 4 lines, side margin none | 14 Dec | tests | Not seen on a real printer. The blank strip at the top of a slip is the paper between the print head and the cutter, which most printers leave; it is explained in the settings sheet and cannot be removed by the app |
| Printed slip checked on a real 80 mm printer (photo, 14 Dec): text, table, totals and the cut all print correctly. Bold text added (every line in the printer's emphasised mode, on by default, a switch in Printer settings) because the thermal print was thin. The blank strip above the slip is the paper between the print head and the cutter (about 14 mm on this printer); a printer without a paper retract cannot remove it, so it is not changed | 14 Dec | tests, phone (photo of a print) | `boldText` in `thermal_printer_settings.dart`; the picture lines of other scripts are bold too |
| Blank space above the first line of a slip (CN811-UWB-19E4, 80 mm): the user reports very little blank paper below the last line, so the gap is not the head-to-cutter distance. Added a test print of five strips (no setup, reset, reset and font, plus margins, plus the title) that shows which start command leaves the gap; a switch "Print 5 test strips" in the print picker | 14 Dec | tests | In progress: waiting for the photo of the five printed strips, then the command that causes the gap is dropped for this printer. `lib/core/services/thermal_test_print.dart` |
| Printer choice sheet overflowed by 50 px on a short screen after the test-strip switch was added: moved to its own scrolling widget `PrinterTransportSheet` | 14 Dec | `dart analyze` clean, widget test on a 360x420 screen, collection tests pass | `lib/features/collection/widgets/printer_transport_sheet.dart` |
| Slip layout (14 Dec), the format the user pasted: title, "Collection slip" (bold), slip no, "Collection details" (Date, Centre, Agent, Type, Supervisor, Given by, Labour), "Items (n)" table with a long name wrapped and its numbers on the last line, "Quantity summary" with weight and pieces side by side (stacked on 58 mm), payment, TOTAL, footer; bold only on headings, Difference and TOTAL. Names in other scripts and the cut still work. Bold text switch defaults off; "Center the print" button in Printer settings | 14 Dec | `dart analyze` clean, slip text / bytes / raster / preview / collection tests pass | Not yet seen on the printer. `thermal_slip_text.dart` |
| Printer settings: third slip style "Table": the slip drawn as boxed tables in an Arial-like font (Arimo, bundled with its OFL licence), like the client's printed bill: MRF / Ramp / D2D tick boxes, boxed details, items grouped by unit (Weight (KG), then Pieces (PCS)) with bold totals when a slip has both, Total Collection; sent as an ESC/POS raster (`GS v 0`) over Bluetooth, USB or Wi-Fi. With Table chosen, the receipt screen shows the same boxed slip picture right above Share slip and Print slip (and Share sends it); the printer hint is under the buttons. Table is the default style for a phone that has not chosen one; a saved choice is kept. 14 Dec: it now shows everything the Text slip shows: Type, item count, quantity with its unit, a Quantity summary with Collected, Verified and Difference on a separate row for KG and for PCS, Payment by, a large TOTAL, Collected by and System generated slip. The slip date (Text and Table) reads `14-12-26 12:55PM`. Faster printing (14 Dec): the Table slip goes straight from the drawing to printer bytes (no PNG step), runs of blank paper are sent as `ESC J` feeds (also for the Picture style), and Bluetooth asks for a 512 connection and sends pieces of up to 244 (Normal) or 509 (Fast) bytes instead of 180 / 240: an 80 mm slip went from 50 KB to 43 KB and about 280 to 175 Bluetooth writes. 14 Dec: printed on the real printer, user confirmed the format is final and the print is fast | 14 Dec | tests | `thermal_slip_table.dart` (new), `thermal_printer_settings.dart`, `thermal_slip_text.dart`, `collection_receipt_screen.dart`, `printer_settings_sheet.dart`, `main.dart` (licence), `pubspec.yaml`, `assets/font/Arimo.ttf`, `table_slip_preview.dart` (new), l10n en/gu/hi; tests `test/core/thermal_slip_table_test.dart`, `test/features/collection/table_slip_preview_test.dart`. Not printed on a real printer yet. Gujarati and Hindi labels need a human read |
| iOS minimum raised to 15.6 (all Xcode targets and the Podfile), so the Swift package Flutter generates asks for 15.6 and `flutter_thermal_printer` and `universal_ble` (need 13.1) build | 15 Dec | iPad simulator | `ios/Runner.xcodeproj/project.pbxproj`, `ios/Podfile`. Debug build for the simulator passes; the app opens to the login screen on an iPad Air 11-inch (iOS 26.5). Not run on a real iPad; login and printing not tried on iOS |

### Problems

| Problem | Status | Notes |
| --- | --- | --- |
| Routes disappear from the phone on a normal app open; logout and login brings them back | Open, cause not proven | Nothing in the app deletes routes by date. Likely the server sends `pickup_routes.deletes` on a later sync. Wait for the sync trail, then check it before logging out |
| Access token is printed to the console on app open and resume (`main.dart`) | Open | Remove before release |
| Vehicle picker failed on vivo Android 11 because its SQLite has no JSON1 `json_each` table | Fixed on phone; full-suite verification blocked by existing failures | 8 Dec: assignment zone JSON is decoded in Dart for vehicles, zone names, MRF labour and ragpickers. Vehicle plates shown on vivo; focused tests pass and `dart analyze` is clean. Full `flutter test` still has the known migration/widget failures below. `lib/features/local_data/data/eerl_local_data_source.dart` |

### Pending

| Item | Notes |
| --- | --- |
| Online `GET /pickup-trips/{id}/free-staff` | Phone only sees the supervisor's own trips, so busy people on other supervisors' trips show as free |
| Server error messages (auth, bootstrap) are still English | They are produced outside the screens |
| Update `docs/project-context` for the 1 Dec expense subcategories and 3 Dec warehouse notes | Only when asked |

### Known problems (already failing before our changes)

- `test/widget_test.dart`: 32 failing
- `test/core`: version 10, 11 and 13 migration tests failing
- `test/features/notifications/empty_notifications_view_test.dart`, `test/features/tasks/task_closed_status_test.dart`: failing

---

## @driver-ps (`pickup_supervisor`)

Driver and Pickup Supervisor screens. The database is `@main`'s; this module has screens and live-data classes only.

### Done

| Functionality | Date | Verified | Notes |
| --- | --- | --- | --- |
| Trip details, Map tab: Google map, numbered pins, lines, tap a pin opens the stop; Map or Satellite switch | 2-3 Dec | tests, phone | Map key restriction still to set (see Pending) |
| Unassigned sources: "No data found" with icon on Add to route; extra pickups show the address; source detail "Pickup Status" matches the list card | 2-3 Dec | tests | |
| Change for this trip: live team, busy people greyed but selectable with a clash warning, "On the route" shows the route's own team, "Changed for today" status with reason after saving | 3-4 Dec | tests | No vehicle field (removed on request) |
| Route opened with no trip: real next 7 days, only Ask the Collection Head and Switch off | 3 Dec | tests | |
| Add New Driver and Add New Labour: Warehouse dropdown (plain text when one or on Edit), list shows code and warehouse, labourer deactivate sends no body, the route popup saves online to the Step 1 warehouse | 3 Dec | tests | Not run against the real server |
| Language change reloads live screens; weekdays translated | 4 Dec | tests | |
| Driver role on phone and iPad: one shared page width (`lib/core/layout/driver_layout.dart`) for every Driver screen and the Driver profile: phones unchanged (up to 480), iPad up to 720 standing and 840 lying down, centred; the Driver home header's green reaches both screen edges | 15 Dec | tests | The Driver overflow test now also runs at 820 x 1180 and 1180 x 820 in en, gu and hi (465 pass); `test/core/driver_layout_test.dart`. Popups keep their phone size. No `@main` file changed. Not yet seen with a Driver login on a real iPad |
| Profile: name centered | 4 Dec | tests | |
| Homes show zeros behind the sync cover | 4 Dec | tests | |

### In progress

None.

### Known problems (already failing before our changes)

- 15 Dec: 4 Pickup Supervisor tests fail and use no Driver code: `test/widget_test.dart` (no "Welcome back" on the dashboard), `route_detail/trip_live_flow_test.dart` (trip details, and its tearDownAll), `route_actions/change_team_live_test.dart` (busy warns, free until)

### Pending

| Item | Notes |
| --- | --- |
| Warehouse pin, solid and dashed lines and "Next: … km" on the trip map | Needs the warehouse `lat` and `lng` from the server; they are null for both warehouses |
| Restrict the Google Maps key (Android package and SHA-1, Maps SDK for Android only) | The key appeared in chat and logs |
| Tabs other than Home (Sources, Routes, reports) still show design sample data if there is no session | Only matters when the first sync failed |
| ID proof photo in the route Add driver popup | The directory form has both photos; the popup has only the profile photo |
| Check all of the above on the real phone | Last phone check was 2 Dec |

---

## @iec (`iec_executive`)

IEC Executive screens. Not yet on live data.

### Done

| Functionality | Date | Verified | Notes |
| --- | --- | --- | --- |
| Dashboard shell with drawer, Home screen, Inbox screen, placeholder screens | before 7 Dec | not recorded | All on mock data (`iec_home_mock_data.dart`, `iec_inbox_mock_data.dart`) |
| Schedule, location and person request screens, Decline with reply sheet, Request approved popup | 7 Dec | tests | Mock data, nothing is saved |
| My pickup points, with empty state | 7 Dec | tests | Mock data |
| Ask for approval form and Request sent popup (Home › New request) | 7 Dec | tests | Mock data, nothing is sent. Shared widgets added in `lib/shared/widgets/dashboard/`. Gujarati and Hindi need a human read |
| My requests with status filters, Follow up (once while open), Escalate after 3, and its empty state | 7 Dec | tests | Mock data. Opens from Home, the drawer and Request sent. Gujarati and Hindi need a human read |
| Log Visit: My visits tab (search, All / Follow-ups due / Closed, empty state), Log a visit steps 1-3, Visit saved popup | 7 Dec | tests | Mock data; a saved visit stays only while the app is open. The location pin is a sample, no GPS. Photo uses the app camera (not tried on a phone). Gujarati and Hindi need a human read. Empty state rechecked against Figma 7717:2437 (illustration colour, spacing, bottom shade, bell) |
| Lead detail (open and closed), Update follow-up, follow-up date picker, Not interested, Reopen | 7 Dec | tests | Mock data, changes stay only while the app is open. Call and View on map say coming soon |
| Register a source form (weekly, one time, daily, on call; payment; documents) and Sent for approval popup | 7 Dec | tests | Mock data, nothing is sent or kept. Map is a drawing, pin is a sample, agreement upload is a stand-in. A submitted source does not mark its lead Converted. Gujarati and Hindi need a human read |
| Registration: My registrations tab (search, five filters, empty state), registration in four states, Delete draft, Edit / resubmit / continue draft | 7 Dec | tests | Mock data, kept only while the app is open. Editing a sample registration refills business, person and area only. Empty state checked against Figma 7717:2637; bottom bar labels are now Activity and Register as in Figma |
| Source detail (full and new source), Cancel a pickup with popup, photo viewer | 7 Dec | tests | Opens from My pickup points and approved registrations. Change schedule, Pause, payment Edit and Call say coming soon (no frames). Rechecked against Figma 7058:3555, 7724:2748, 7058:3689, 7058:3756 (tags, rows, option cards, icons); static data. Not reachable with a real login until it has live data |
| IEC Profile module: Profile tab, sync popups, both Log out popups, Notifications (+empty), Help & support, Delete account with code screen | 7 Dec | tests | Mock data: sync and delete do nothing real, any 6 digits pass, call and chat say coming soon. End My Day frames are marked not used for the IEC. Gujarati and Hindi need a human read |
| Live data, step 1: Home counts, My visits, lead detail, Log a visit, follow-up, close and reopen read and write the phone's database (row + outbox); Sync sends it. `@main` files: `outbound_queries.dart` (`iecLeadCards`, `iecAllLeadVisits`, `iecMyAreaNames`), `app_router.dart` (`live: true`) | 7 Dec | tests | Not run on phone or server. In the app the screens not joined yet show empty lists, and their writes say coming soon |
| Live data, step 2: My registrations list and detail, Register a source and Edit and resubmit read and write the database (`PUT /outbound-sources/{id}`); Profile shows the real session date and unsent count. `@main` file: `outbound_queries.dart` (`iecRegistration*`, `iecRegistered*`) | 7 Dec | tests | Not run on phone or server. With server data: no Save as draft, no agreement upload, no per-item rates, only Weekly, One time, Daily and On call |
| Language selector on the IEC Profile header (the app's `AppLanguageSelector`) | 7 Dec | tests | Server text (schedule and payment summaries, area names) shows as stored |
| My visits and My registrations show the Figma no-data view (same title and message) whenever the list is empty: no data, or an empty filter or search | 7 Dec | tests | |
| Call buttons (Home, lead detail, source detail, My pickup points) open the dialer; Help calls and WhatsApps the office numbers from the server | 7 Dec | tests | Uses `@main`'s `PhoneDialer`. Not tried on phone |
| Language, empty states and sync cover as in `@driver-ps`: checked 9 Dec, already in place (same "Syncing data..." cover on the IEC route, zeros behind it, en/gu/hi texts, dates in the chosen language, empty states on the lists). Fixed: on a first login Home and the lists stayed empty after the cover until the next sync or write; the shell now reads the database when the session appears | 9 Dec | tests | `iec_dashboard_shell.dart`; test `test/features/iec_executive/iec_first_login_test.dart`. No `@main` file changed. Not seen on phone |

### Pending

| Item | Notes |
| --- | --- |
| Live data, step 3: My pickup points, Source detail and its writes, Ask for approval and My requests, Notifications | Queries and writes mostly exist in `@main` |
| Open questions on registration | No table for drafts; agreement upload and schedule preview are online calls not built; event + One time has no end date although the doc asks one for events |
| Open questions on leads | `source_leads` has no contact role or recommended-by column; no PIN-code geocoder, so the area is picked by hand; lead photos are uploaded but not shown back |
| Inbox on live data | Same |
| Empty states of the Inbox tabs other than To approve | Not checked on 9 Dec |
