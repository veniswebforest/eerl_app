# EERL project status

Tracks what is finished, what is in progress and what is pending, per project tag (see "Project tags" in `AGENTS.md`). Claude reads this at the start of each request and updates it when a functionality is finished, found broken or newly requested.

**Last updated:** 9 Dec 2026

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
| Profile: name centered | 4 Dec | tests | |
| Homes show zeros behind the sync cover | 4 Dec | tests | |

### In progress

None.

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
