# EERL Outbound — Offline Data Guide

> Local context snapshot from [EERL-DOCS `outbound/offline-data-guide.md`](https://github.com/WebforestAgency/EERL-DOCS/blob/main/outbound/offline-data-guide.md) (commit a7c0139, 30 Dec 2026), captured on 30 Dec 2026. Covers the Driver and Pickup Supervisor (outbound) module. Before 18 Dec the doc lived at [this Claude Docs artifact](https://claude.ai/artifact/K1WFqnaaAuULY786jWCuoE#5a529cb4-c448), no longer updated. Update only when the user explicitly requests it.

Oct 14, 2026 · @Chintan Adhvaryu

Outbound collection runs in the same EERL app as fixed-point collection, on the same sync model. This guide is for the Flutter developer: who does what, what the phone downloads, how its changes reach the server, the rules the screens follow, the notifications, every screen and every field rule. It covers only outbound; the fixed-point docs (Offline Data Guide, SQLite Schema & Queries) still apply to the agent and supervisor screens. Every table and SQL statement is in **EERL Outbound — SQLite Schema & Queries**; this guide names the section there to read.

**New to outbound? Start with [How It Works, in Pictures](how-it-works.md):** the whole flow in diagrams.

## How outbound fits together

Four staff roles take a source from first visit to the warehouse's approval, and the customer at the pickup point has a role of its own. The admin approves sources and answers requests in the web panel.

| Role | Works at | What they do on the phone |
| --- | --- | --- |
| IEC Executive | Their areas; no centre or warehouse | Finds places (leads and visits), registers sources with their schedule and payment terms, changes schedules, pauses pickups, asks for extra pickups, records a pickup the source called off, asks the supervisor or Collection Head for approvals |
| Pickup Supervisor | The areas they cover; no centre or warehouse | Gets the approved sources of their areas, sets up routes once (the server makes the trips), changes a trip for its day or cancels it, decides extra pickups and drivers' corrections, skips and moves pickups, handles issues and flags, adds drivers and labour, pays sources from their cash, reads the collection report and trips plan |
| Driver | A warehouse | Drives the trips they are given: starts the trip, records each stop, raises issues, asks for a correction, hands over at the warehouse |
| Warehouse Incharge | One or more warehouses | Sees the trips coming to their warehouses, completes stops left at the gate, records the weighbridge, approves a trip into stock or sends it back |
| Source (the customer) | Its own pickup point | Sees its pickups, their weights and My collection; asks for extra pickups, schedule changes, pauses and changes to its details; reports a mistake, complains, recommends a business |

Nothing about how the app talks to the server changes for outbound:

- **Sign-in** is the same phone + login code, sent to the person's reporting manager. The customer may also sign in by email; its code by phone goes to the IEC who looks after its pickup point (changelog, 4 Dec 2026).
- **`GET /bootstrap`** is still the one read: reference tables are replaced, records come as upserts and deletes, and `me` comes on every call.
- **Writes** still go through the outbox as `PUT` to an id the app makes; actions are `POST`s that are safe to repeat.
- **`null`** on an optional field still means "not sent" and never clears anything.
- **One account may hold several roles**, fixed-point and outbound alike. The app switches between them on screen, as it does today for agent and supervisor; the server judges every request on all the roles held.

**Menus.** Each role in `me.roles` carries its `modules`: the menu entries it may open. Draw each outbound role's menu from them, exactly as for the agent and supervisor, and hide an entry whose key is missing. A user with an outbound role and a fixed-point role switches between them in the same role switcher.

| Role | `role_key` | Menu entries (`modules`) besides the shared ones |
| --- | --- | --- |
| Pickup Supervisor | `PICKUP_SUPERVISOR` | `OB_TODAY` Today, `OB_ROUTES` Routes, `OB_FLAGS` Flags, `OB_SOURCES` Sources, `OB_PICKUP_REQUESTS` Extra Pickup Requests (opens Approval requests on To approve), `OB_ISSUES` Issues |
| Driver | `DRIVER` | `OB_TRIP` Today's Trip, `OB_ISSUES` Issues |
| IEC Executive | `IEC` | `OB_LEADS` Leads, `OB_SOURCES` Sources |
| Warehouse Incharge | `WAREHOUSE` | `OB_ARRIVING` Arriving Today, `OB_APPROVED_TRIPS` Approved Trips |
| Source (the customer) | `SOURCE` | `SRC_PICKUPS` My pickups, `SRC_COLLECTION` My collection, `SRC_REQUESTS` My requests, `SRC_PICKUP_POINT` My pickup point |
| Every outbound role (shared) |  | `HOME` Home, `PROFILE` Profile, `SYNC_STATUS` Sync Status, `NOTIFICATIONS` Notifications, `HELP` Help & Support |

**Offline or online.** Every screen reads SQLite, and every record write is queued, so a role can work all day without signal. A few things need the network:

| Needs the network | Offline instead |
| --- | --- |
| Sign-in, `/bootstrap`, photo and voice uploads | Keep working; the outbox waits |
| The agreement file at registration (three calls) | Upload it once the source save is answered |
| Adding, editing, deactivating and reactivating drivers and labour | The buttons say "Needs a connection" |
| Who is free for a trip (`GET /pickup-trips/{id}/free-staff`) | Work it out from `pickup_trips` (SQLite doc, Pickup Supervisor screens) |
| The trips plan beyond tomorrow (`GET /trips-plan`) | Today and Tomorrow come from `pickup_trips` |
| The collection report and its PDF (`GET /collection-report`) | The Home collection summary comes from `pickup_trips` and `trip_stops` |
| A schedule's next visits (`POST /schedules/preview`) | Work them out with the rules in "Pickups from schedules" below |

## Login and the first download

Sign-in is the fixed-point flow: the phone number, a login code sent to the person's reporting manager, then `POST /auth/verify-otp`, whose answer already carries `me` so the app can pick the role's screens before `/bootstrap` loads. Then the first `/bootstrap`, page after page until `hasMore` is false. What is different for outbound:

| What | Meaning | The app does |
| --- | --- | --- |
| `me.roles[].key` | `PICKUP_SUPERVISOR`, `DRIVER`, `IEC` or `WAREHOUSE`, alone or beside fixed-point roles | Draw each role's menu from its `modules` |
| `me.centers` | Empty for someone who holds only outbound roles | Do not block: a Pickup Supervisor or IEC Executive has no centre and no warehouse, they work by area |
| `me.warehouses[]` (`id`, `isPrimary`) | The warehouses a Driver or Warehouse Incharge is placed at, primary first. Empty for every other role | Store them on every call (`my_warehouses`, SQLite doc "The schema"); the names come from the `warehouses` table |
| `409 NO_WAREHOUSE_ASSIGNED` on any call | A Driver or Warehouse Incharge placed at no warehouse | As `NO_CENTER_ASSIGNED`: show `error.message`; nothing else works until an admin places them. `/auth/me` still answers `200`, with `setup.complete: false` and the same message in `setup.issue` |
| `me.scopeKey` | Also covers the user's warehouses, and an outbound part that moves when records leave the user (below) | A new value means the usual scope reset: send the outbox, empty the server tables except `pending` and `failed` rows, drop the cursor, download again |
| `me.outbound` | The settings the phone works with offline, and a Pickup Supervisor's cash (next section) | Keep it in `sync_meta` on every call; remove the keys when it is `null` |

**When the scope key changes for outbound.** A delta cannot say "this is no longer yours", so the server changes the key and the phone downloads again:

- a Driver or Warehouse Incharge is placed at another warehouse, or taken off one;
- an area (or a whole city) a Pickup Supervisor covered moves to another supervisor, or the admin moves a source to another supervisor: its sources, pickups and route stops leave them;
- the admin hands a source to another IEC Executive: the former one, if they did not register it, loses it;
- a driver is taken off a trip (Change for today, or a route edit that gives its trips another driver);
- a role is added or removed, as for fixed-point.

**The daily roll.** The first sync of an IST day by anyone in the company with an outbound role makes the day's work before it answers: visits 14 days ahead from every schedule, sources Paused or Active again as pauses begin and end, event points ended the day after their schedule's end date, and today's and tomorrow's trips made from the routes. It runs once a day per company, so that first sync of the morning can take a few seconds longer. The phone does nothing: the changes come in the same answer.

**Every app open** is as for fixed-point: `GET /bootstrap?since=<cursor>` on opening, on reconnecting, after the outbox empties, on pull-to-refresh, when a push arrives, and (29 Dec 2026) when the server's live signal arrives while the app is open (a Socket.IO connection that carries only "something changed"; see the 29 Dec 2026 entry in the Changelog).

## What /bootstrap sends

Outbound tables reach only someone who holds an outbound role, so a fixed-point phone's answer is unchanged. Reference tables come whole, as `replace`, whenever any row in them changes. Records come as `upserts` and `deletes`, each with all its children: replace the children every time the parent arrives. How to apply each table: SQLite doc, "Sync: applying /bootstrap".

### Reference tables

The admin keeps all of these in the panel; the phone only reads them.

| Table | Pickup Supervisor | IEC Executive | Driver | Warehouse Incharge | Source |
| --- | --- | --- | --- | --- | --- |
| `warehouses` (name, code, address, pin, in-charge name and phone) | Every active warehouse with a code | Every active warehouse with a code | Their own | Their own | — |
| `warehouse_shifts` (e.g. Morning 06:00–14:00; a night shift ends the next day) | Every warehouse's | — | Their warehouses' | Their warehouses' | — |
| `outbound_vehicles`, `warehouse_drivers`, `warehouse_labour` | Every warehouse's | — | — | — | — |
| `cities` | Active ones | Active ones | — | — | Active ones |
| `areas` (PIN codes, the supervisor who covers each) | The ones they cover | Every active one | — | — | Every active one, without the supervisor |
| `source_categories` (Shop, Society, Office…) | — | Active ones | — | — | Active ones |
| `items` | As for every role | As for every role | As for every role | As for every role | As for every role |

- A warehouse appears only once the admin has given it a code: its trip, driver and labour numbers start with it.
- A rented truck is never in `outbound_vehicles`; the supervisor types it on the route. The D2D `vehicles` table never holds a pickup van.
- An area can share a PIN code with another, so the PIN lookup can return several.
- The Mixed waste item (`me.outbound.mixedItemId`) is in `items` so its name shows, but never in an agent's material lists.

**`warehouse_drivers.is_active`**: 1 = placed at that warehouse. 0 = a driver taken off one of the supervisor's warehouses (Deactivate) and placed nowhere since, listed under the warehouse they left. Offer only `is_active = 1` drivers in route and trip pickers; the 0 rows feed the Deactivated Driver Directory and Reactivate.

### Records

| Table (children) | Pickup Supervisor | IEC Executive | Driver | Warehouse Incharge | Source | Kept however old |
| --- | --- | --- | --- | --- | --- | --- |
| `outbound_sources` (`outbound_source_items`, `pickup_schedules`, `source_payment_terms`, `source_item_rates`, `source_pauses`) | The approved sources assigned to them: Active, Paused, Ended | The sources they registered or look after, every status | — | — | — | Waiting for approval, Active, Paused, Rejected |
| `source_leads` (`lead_visits`) | — | Their own | — | — | — | New, Follow-up, Interested |
| `due_pickups` | Pickups of the sources assigned to them | Pickups of the sources they registered or look after | — | — | — | Due in the window or later |
| `pickup_routes` (`pickup_route_stops`) | Their routes, on and off | — | — | — | — | Always |
| `pickup_trips` (`trip_stops`) | The trips of their routes | — | The trips they drive | The trips to their warehouses | — | Trip day in the window or later |
| `trip_issues` | The issues they handle | — | The issues they raised | — | — | Open and escalated |
| `supervisor_flags` | Their own | — | — | — | — | Open |
| `supervisor_cash_book` | Their own | — | — | — | — | Only lines inside the window |
| `supervisor_cash_requests` | Their own | — | — | — | — | Pending |
| `source_payments` | Their own | — | — | — | — | Only payments dated inside the window |
| `source_pickups` (`source_pickup_items`) | — | — | — | — | Its own pickup point's | Due in the window or later |
| `outbound_requests` | Raised by them or sent to them | Raised by them or sent to them | Raised by them | — | Raised by it | Waiting |
| `notifications` | Their own | Their own | Their own | Their own | Its own | Unread |

- **History window:** 7 days for a Driver, 30 for every other outbound role; the longest window of the roles held wins. Closed rows that age out arrive as `deletes`; the phone never trims by date itself, and never overwrites a `pending` or `failed` row.
- **The customer's phone** holds its pickup point as one row from `me.source` (`source_profile`) and its pickups in `source_pickups`, never `outbound_sources` or `due_pickups`.
- **A trip carries its names.** A trip row has the route, warehouse, shift, van or rented truck, driver and labourer by name, and each stop carries the pickup's copy of the source (name, address, pin, the person there, Sorted or Mixed with its items). A Driver's and an Incharge's phone has no sources, routes, vans or labour, so never join to them on those phones.
- **A stop carries its record.** Once recorded, a stop holds what was entered (outcome, items, weight, photos, note, voice note, GPS, who and when, driver or gate), and the trip holds the start, the hand-over, the weighbridge, the difference and the approval. The columns are in the SQLite doc, "The schema".
- A trip's stops never include pickups the system cancelled; a pickup the source called off stays on its trip only when the driver recorded it at the stop.

### me.outbound

Sent on every call to anyone with an outbound role, `null` for everyone else. Keep each field in `sync_meta` (key names in the SQLite doc, "Conventions").

| Field | Default | Meaning | Used on |
| --- | --- | --- | --- |
| `gpsRadiusM` | 100 | A stop matches when the phone is within this many metres of its pin (admin range 20–1000) | Driver: finding the stop |
| `tolerancePct` | 3 | How far, in percent, the weighbridge may differ from the entries before a trip is flagged (0–50) | Incharge: Check and approve |
| `speedKmh` | 20 | Straight-line speed between stops (5–80) | Route estimates |
| `minutesPerStop` | 10 | Time spent at each stop (1–120) | Route estimates |
| `offRouteKm` | 2 | A stop that adds more than this to the route is off the route (0.5–50) | Route estimates |
| `supportPhone`, `supportWhatsapp` | `null` | Help & Support's "Call the EERL office" and "Message the office on WhatsApp" | Help & Support: hide a button whose number is `null` |
| `mixedItemId` | `null` | The item a Mixed source's pickup is weighed as. While `null`, a Mixed stop is refused (`409 MIXED_ITEM_NOT_SET`) | Mixed forms |
| `driverCode` | `null` | The caller's own driver code, e.g. `SUR-DRV-0007`; `null` for anyone who is not a driver | Driver: Profile |
| `collectionHead` | `null` | `{userId, name, phone}`: the caller's reporting manager when they have an active one, else the Collection Head of their city, else the company's first. Requests sent to the Collection Head go to this same person | Call the Collection Head; hide it when `null` |
| `cash` | `null` | Pickup Supervisor only, worked out on every call: `balance` (rupees in hand) and `dues[]`, one per source with payment terms: `sourceId`, `earned`, `paid`, `balance` (owed now, carried over), `nextDueOn` (the next payment day, today or later), `lastPaidOn` | Cash & Payments, Pickup Point Detail |

### me.supervisor

`{name, phone, photoUrl}`: the person's reporting manager, or `null` when none is set. For a Driver it is the supervisor who added them: Call and Message on Home, and where an issue not about a trip goes. For a Pickup Supervisor and an IEC Executive, name and call the Collection Head from `me.outbound.collectionHead` instead: that is the person their requests to the Collection Head go to. `photoUrl` `null`: show their initials.

## Sending your changes

The outbox works as for fixed-point (Offline Data Guide, "Sync — sending your changes"): every write goes to SQLite first with `sync_state = 'pending'`, then into the outbox, which sends one item at a time, oldest first, whenever the phone is online. Request bodies use the API's camelCase fields, never the SQLite row; `null` on an optional field means "not sent" and never clears anything. The queued statements are in the SQLite doc, "Outbox and uploads".

### Ids, numbers and replays

- **The app makes every id**: a uuid v4 the moment a record is created, sent in the path (`PUT /…/{id}`). Leads, visits, sources, schedule and payment terms versions (their ids go inside the source body), agreements, pauses, extra pickups, routes, entries, issues, requests, cash requests, payments, drivers and labour. Use the id at once for every link on the phone.
- **Numbers come from the server**: sources `SUR-SRC-0001`, trips `{warehouse code}-TRP-YYMMDD-NNN`, drivers `SUR-DRV-0001`, labour `{warehouse code}-LAB-0001`. Show them once they arrive; never build one on the phone.
- **Every write is safe to send twice.** The same id again answers the saved record (an entry is never changed by a replay); an action already done (accept, skip, start, hand over, approve) answers the record as it stands.
- **`409 ID_IN_USE`**: the id belongs to another record (another source's schedule, another person's request). Refused; with fresh uuids it never happens.

### Reading the answer

| Answer | Means | Do |
| --- | --- | --- |
| `2xx` | It landed | Write the answer over the row, set `synced`, delete the outbox item |
| `409 WRONG_STATE` or `409 DATE_PASSED` on a pickup decision or a trip change | Someone acted first, or the day passed | Not a failure to fix: drop the write, sync, show the record as it is now and say why |
| `409 NOT_READY` on approve | The server has not reached Checking (a stop or a weight it has not got yet) | Drop the write, sync, show the trip as it is |
| `422` with `details` | A field is refused | Mark the row and the item `failed`; show each `details[].message` on its field (`details[].field`, e.g. `schedule.weekdays`, `sourceIds.3`, `lines.0.quantity`) |
| Any other `4xx` | Refused; retrying will not help | `failed`, shown in Sync Status with Retry and Discard |
| `401`, `5xx`, no signal | As for fixed-point | Sign in again; retry later |

### Order and merging

- **An item waits for what it refers to.** A visit waits for its lead; a schedule change, payment terms, a pause, an extra pickup or a cancellation waits for its source; an entry waits for its photos and voice note; a gate entry or weighbridge save waits for its photos.
- **One trip's writes go in the order they were made**: Start trip, the entries, the hand-over. An approve goes after that trip's gate entries and weighbridge saves.
- **A trip stays `pending`** while any of its entries is queued; set it back to `synced` only when none is left.
- **The agreement file** is uploaded once the source save has been answered (it needs the network).
- **Merging:** a whole-record `PUT` still queued for the same id (source, lead, route, payment terms) is replaced by the newer body; so is a queued Change for today for the same trip and a gate entry for the same stop. Two queued weighbridge saves for one trip merge into one body, the later fields winning. Entries are never merged: one per stop, read-only once sent.
- **Answers that carry more than the record:** a route save returns `warnings`, Change for today its own `warnings`, an extra pickup a `warning`, Move stops `{from, to}` (write both trips). Show warnings after saving; they are never errors.

### The writes, by role

IEC Executive.

| Screen action | Call | Queued | What the server does | Who is told |
| --- | --- | --- | --- | --- |
| Add or edit a lead | `PUT /source-leads/{id}` | Yes | Saves the lead. It becomes Converted when a source is submitted with its `leadId` | — |
| Log a visit | `PUT /source-leads/{id}/visits/{visitId}` | Yes | The latest visit sets the lead's status and next follow-up; answers the lead with its visits | — |
| Register, edit or resubmit a source | `PUT /outbound-sources/{id}` | Yes | New: Waiting for approval, numbered. Waiting: the content is replaced. Rejected: resubmitted. Approved: the details change; the pin, area, warehouse, Sorted/Mixed and event flag are the admin's. `agreement` opens a draft agreement | On the admin's decision: the IEC (Source approved / Source not approved) and the supervisor (New source in your area) |
| Attach the agreement file | `POST /source-agreements/{id}/upload-url`, `PUT` the file, `POST /source-agreements/{id}/files` | No | The agreement goes to the office for approval | — |
| New payment terms from a date | `PUT /outbound-sources/{id}/payment-terms/{termsId}` | Yes | A new version from `effectiveFrom`; a version starting that day is replaced | — |
| Change the schedule | `PUT /outbound-sources/{id}/schedules/{scheduleId}` | Yes | From `startsOn`; replaces versions starting that day or later; open pickups are made again | The supervisor gets a Schedule changed flag |
| Pause, or end a pause | `PUT /source-pauses/{id}`, `POST /source-pauses/{id}/cancel` | Yes | Pickups inside the pause are cancelled; the source is Paused while a pause covers today; ending one under way ends it yesterday | The supervisor gets a Paused flag |
| Ask for an extra pickup | `PUT /due-pickups/{id}` | Yes | Requested, waiting for the supervisor | Supervisor: Extra pickup requested |
| Cancel a pickup for the source | `POST /due-pickups/{id}/cancel-by-source` | Yes | Cancelled by source; it leaves its trip | — |
| Ask for approval | `PUT /outbound-requests/{id}` | Yes | Waiting, with the supervisor or the Collection Head | The one it goes to: New request |
| Follow up, escalate | `POST /outbound-requests/{id}/follow-up`, `/escalate` | Yes | A follow-up once a day; after 3, a request to a supervisor can go to your reporting manager | Whoever has it: Follow-up on a request; on escalation: Request escalated to you |
| Approve, decline or answer what a customer sent (Inbox) | `POST /outbound-requests/{id}/decide` | Yes | An approved schedule change, pause or pickup point change is applied by the server; a complaint is answered | The customer: Request approved / declined, or Complaint answered |
| Preview a schedule | `POST /schedules/preview` | No | Saves nothing; answers the next visits | — |

Pickup Supervisor.

| Screen action | Call | Queued | What the server does | Who is told |
| --- | --- | --- | --- | --- |
| Add an extra pickup | `PUT /due-pickups/{id}` | Yes | Due at once; a source on no route raises an Unassigned extra pickup flag | — |
| Accept or decline an extra pickup | `POST /due-pickups/{id}/accept`, `/decline` | Yes | Requested → Due, or Declined with the reason | Whoever asked, the customer or the IEC: Extra pickup accepted / declined |
| Skip, undo skip, move | `POST /due-pickups/{id}/skip`, `/unskip`, `/move` | Yes | Skipped (it leaves its trip), Due again, or due another day | — |
| Cancelled by source | `POST /due-pickups/{id}/cancel-by-source` | Yes | Cancelled by source; it leaves its trip | — |
| Save a route | `PUT /pickup-routes/{id}` | Yes | Today's and tomorrow's trips not changed for today follow at once; answers `warnings`; raises or closes Time clash and Off the route flags | — |
| Switch a route off or on | `POST /pickup-routes/{id}/deactivate`, `/activate` | Yes | Off: its trips not started are cancelled ("Route switched off"), their pickups go back to Unassigned. On: the team is checked again, trips come back | — |
| Change for today | `POST /pickup-trips/{id}/change-for-today` | Yes | The trip keeps this team and these stops for its day; stops left out go back to Unassigned | Driver: Trip changed; a new driver: New trip for you; a driver taken off: Taken off a trip |
| Move stops | `POST /pickup-trips/{id}/move-stops` | Yes | The stops go to the end of the other trip; both are changed for today; moving every stop cancels this trip | The other trip's driver: Stops added; this trip's driver, when different: Trip changed (Trip cancelled when all moved) |
| Cancel a trip | `POST /pickup-trips/{id}/cancel` | Yes | Cancelled for its day, pickups back to Unassigned; the server never brings it back | Driver: Trip cancelled |
| Complete for the driver | `POST /pickup-trips/{id}/complete-for-driver` | Yes | Stops not visited go back to Unassigned, the rest wait for the gate; the trip is At the warehouse | Incharges: Trip at the warehouse |
| Mark a flag done | `POST /supervisor-flags/{id}/done` | Yes | The flag closes | — |
| Resolve or escalate an issue | `POST /trip-issues/{id}/resolve`, `/escalate` | Yes | Resolved with a note, or Escalated (the office sees it in the panel) | Resolve: the driver (Issue resolved). Escalate: the pickup point's IEC (Issue escalated) |
| Ask the Collection Head | `PUT /outbound-requests/{id}` | Yes | Waiting, with the Collection Head in `me.outbound.collectionHead` (none at all: the office) | They get New request |
| Approve or decline a request | `POST /outbound-requests/{id}/decide` | Yes | An approved pause is added to the pickup point; an approved correction changes the stop's record; a complaint is answered (`ANSWER`); other kinds are answered only | The asker: Request approved / declined, or Complaint answered |
| Follow up a request | `POST /outbound-requests/{id}/follow-up` | Yes | Counted, once a day | Whoever has it |
| Ask for cash | `PUT /supervisor-cash-requests/{id}` | Yes | Pending; the office approves (possibly for less) or rejects | Later: Cash approved / Cash request rejected |
| Pay a source | `PUT /source-payments/{id}` | Yes | Cash in hand goes down by the amount; a line in the cash book | — |
| Add, edit, deactivate, reactivate a driver or labourer | `PUT /warehouse-drivers/{id}`, `PUT /warehouse-labour/{id}`, `POST …/deactivate`, `/activate` | No | A new driver is a new login with you as reporting manager; the lists come back as reference tables | — |

Driver.

| Screen action | Call | Queued | What the server does | Who is told |
| --- | --- | --- | --- | --- |
| Start trip | `POST /pickup-trips/{id}/start` | Yes | Planned → On route with `started_at` (today's trips only) | Incharges: Trip started |
| Record a stop | `PUT /pickup-entries/{id}` | Yes | The stop becomes Collected, 0 kg, At the gate or Cancelled by source. The first entry starts a Planned trip of today | Incharges, when it starts the trip: Trip started |
| Raise an issue | `PUT /trip-issues/{id}` | Yes | Open, with the trip's supervisor (no trip: your reporting manager) | Supervisor: Issue raised |
| Ask supervisor to correct | `PUT /outbound-requests/{id}` (`ENTRY_CORRECTION`) | Yes | Waiting with the trip's supervisor; the stop shows Correction requested | Supervisor: New request |
| Follow up a correction | `POST /outbound-requests/{id}/follow-up` | Yes | Counted, once a day | The supervisor |
| Hand over at the warehouse | `POST /pickup-trips/{id}/hand-over` | Yes | On route → At the warehouse; stops not recorded go to the gate team; the trip is read-only for the driver after it | Incharges: Trip at the warehouse |

Warehouse Incharge.

| Screen action | Call | Queued | What the server does | Who is told |
| --- | --- | --- | --- | --- |
| Complete a stop at the gate | `PUT /pickup-trips/{id}/gate-entries/{duePickupId}` | Yes | The stop becomes Collected or 0 kg, entered at the gate (sending again changes it). A Checking trip goes back to At the warehouse first | — |
| Save the weighbridge | `PUT /pickup-trips/{id}/weighbridge` | Yes | The fields sent replace; the difference is worked out once both weights are in | The first time both weights are in: the driver and supervisor (Received at the warehouse) |
| Approve | `POST /pickup-trips/{id}/approve` | Yes | Approved and final: the entries' weights go into the warehouse's stock and count towards what sources are owed | Driver and supervisor: Trip approved |
| Send back | `POST /pickup-trips/{id}/send-back` | Yes | Back to At the warehouse with the note; checked again after the next gate entry or weighbridge save | Driver and supervisor: Trip sent back |

Source (the customer).

| Screen action | Call | Queued | What the server does | Who is told |
| --- | --- | --- | --- | --- |
| Ask for an extra pickup | `PUT /due-pickups/{id}` | Yes | Requested, waiting for its Pickup Supervisor (in their Approval requests) | Supervisor: Extra pickup requested |
| Change the schedule, pause, change the pickup point's details | `PUT /outbound-requests/{id}` (`SCHEDULE_CHANGE`, `PAUSE_PICKUPS`, `PICKUP_POINT_CHANGE`) | Yes | Waiting with the IEC who looks after it (in their Inbox); none: the office | The IEC: New request |
| Report a mistake in a collected pickup | `PUT /outbound-requests/{id}` (`ENTRY_CORRECTION`) | Yes | Waiting with the trip's supervisor | Supervisor: New request |
| Send a complaint | `PUT /outbound-requests/{id}` (`COMPLAINT`) | Yes | Waiting with the one the customer chose, the supervisor or the IEC | That person: New complaint |
| Follow up, escalate | `POST /outbound-requests/{id}/follow-up`, `/escalate` | Yes | A follow-up once a day; after 3 it can go to the city's Collection Head | Whoever has it: Follow-up on a request; on escalation: Request escalated to you |
| Recommend a business | `PUT /source/recommendations/{id}` (`409 NO_IEC`: nobody to send it to; show "Please call your Ecovision contact") | No | A new lead for an IEC Executive (the answer names them) | That IEC: New lead from a customer |

## Photos, files and voice notes

Photos and voice notes work as for fixed-point (Offline Data Guide, "Photos"): ask `POST /uploads/batch` for upload links (1–20 per call), `PUT` each file to its `uploadUrl` with the same Content-Type within 15 minutes of asking, then put its `fileUrl` in the record. Every file is at most 5 MB (`422 FILE_TOO_LARGE` on `photos.N.sizeBytes`, the whole batch refused). A record may carry only files its own author was issued and has uploaded: otherwise `422 INVALID_PHOTO` (on a source or lead: `INVALID_SOURCE` / `INVALID_LEAD` with `PHOTO_NOT_ISSUED` on the field). Files already on a record are kept without a check.

| Purpose | Who | Goes in | Types |
| --- | --- | --- | --- |
| `LEAD_PHOTO` | IEC Executive | A lead's `photoUrls` (up to 10) | `image/jpeg`, `image/png` |
| `SOURCE_PHOTO` | IEC Executive | A source's `photoUrls` (up to 10) | `image/jpeg`, `image/png` |
| `SOURCE_REQUEST` | Source | A photo with a complaint or a mistake report (`photoUrl`, online) | `image/jpeg`, `image/png` |
| `WAREHOUSE_PERSON` | Pickup Supervisor | A driver's or labourer's `photoUrl` (profile) and `idProofUrl` (ID proof), two separate photos | `image/jpeg`, `image/png` |
| `PICKUP_PHOTO` | Driver; Warehouse Incharge at the gate | An entry's `photoUrls` (up to 10; at least one when the driver records Collected) and a line's `photoUrl`; a gate entry's photos (optional) | `image/jpeg`, `image/png` |
| `PICKUP_VOICE` | Driver | An entry's `voiceUrl`: a voice note of up to a minute | `audio/mp4` (m4a), `audio/aac`, `audio/mpeg` only. A photo type for it, or audio for any other purpose, is refused (`422 WRONG_TYPE`) |
| `WEIGHBRIDGE_SLIP` | Warehouse Incharge | The weighbridge's `slipPhotoUrls` (up to 10) | `image/jpeg`, `image/png` |
| `PAYMENT_RECEIPT` | Pickup Supervisor | A source payment's `photoUrl` (the receipt, or the UPI screen) | `image/jpeg`, `image/png` |

**The agreement file** (IEC Executive, optional at registration) is private and goes another way, online only, after the source save carrying `agreement {id, endsOn}` has been answered:

1. `POST /source-agreements/{id}/upload-url` with `fileName` and `contentType` (`application/pdf`, `image/jpeg` or `image/png`). The answer: `uploadUrl`, `key`, `expiresAt`, `maxBytes` (10 MB).
2. `PUT` the file to `uploadUrl` with the same Content-Type, within 15 minutes.
3. `POST /source-agreements/{id}/files` with the `key`, the same `fileName` and `contentType`. A draft or sent-back agreement goes to the office for approval; the same key again adds nothing.

Only the office opens the file, and every opening is logged. The source then shows `agreement_status` and `agreement_ends_on` ("Rules the app follows", below).

## Rules the app follows

The server is the judge of every rule below. The phone applies the same rules so that screens show the right thing offline and forms are refused before they are queued; the server's answer always wins.

### Sources and leads

| Source `status` | Show it as | How it gets there |
| --- | --- | --- |
| `PENDING_APPROVAL` | Waiting for approval | The IEC submits it (a resubmission too) |
| `ACTIVE` | Active | The admin approves it; a pause ends |
| `PAUSED` | Paused till … (or until resumed) | A pause covers today |
| `REJECTED` | Not approved, with `rejection_reason` | The admin rejects it. The IEC edits and resubmits it with the same id |
| `ENDED` | Ended | The admin ends it; an event point ends by itself the day after its schedule's end date |

| Lead `status` | Show it as |
| --- | --- |
| `NEW`, `FOLLOW_UP`, `INTERESTED`, `NOT_INTERESTED` | New, Follow-up, Interested, Not interested. Set by the IEC; the latest visit's outcome sets it |
| `CONVERTED` | Converted: set by the server when a source is submitted with the lead's id. Never sent by the phone |

- **The pin** is what the driver's GPS is matched against: it must sit at the pickup spot (the gate, not the main road). Ask for it on the spot, with the map.
- **Area from the pin**: turn the pin into a PIN code with the phone's own reverse geocoder (no extra service or key), then look it up in `areas.pin_codes`. One area: fill it in. None, several, or no PIN code (no signal, geocoder unavailable): let the IEC pick from the list. The IEC can always change it; the server keeps what is sent. On approval the source goes to the supervisor who covers that area (none: the admin assigns one).
- **After approval** the IEC may still change the person at the pickup point, photos, items and notes, and add payment terms from a date. The pin, area, warehouse, Sorted/Mixed and event flag are the admin's: show them read-only (`FIELD_LOCKED` otherwise). The schedule then changes only through the schedule screen (`SCHEDULE_LOCKED` if a new schedule id is sent in the source body).
- **The IEC owner** (`iec_owner_id`, `iec_owner_name`, `iec_owner_phone`) is the IEC who looks after the source: the one who registered it, until the admin hands it to another. An IEC sees and edits the sources they registered or look after; "My pickup points" lists the ones they look after.
- **Kg on the IEC's screens** (the last pickup on My pickup points, recent pickups and kg this month on the source detail): `due_pickups.approved_kg`, the weight the warehouse approved. It is set when the pickup's trip is approved (0 for a 0 kg stop). Before that, show the pickup's outcome without kg ("Collected · weighing"). Kg this month = the sum of `approved_kg` of the source's pickups due this month. Never show the driver's figure to the IEC.
- **Pickup category** (`pickup_category`) is worked out by the server from the schedule in force today: `DAILY` (five or more days a week, and alternate days), `WEEKLY`, `BI_WEEKLY` (a fortnight), `MONTHLY` (longer, and month dates), `ON_CALL` (on demand), `ONE_TIME`. Show it, never edit it. The phone's schedule presets map to patterns: Weekdays = Weekly Monday to Saturday, Alternate days = every 2 days.
- **Summaries**: every schedule and payment terms version carries a `summary` in words ("Every Mon and Thu, 08:00–10:00", "Paid ₹12 per kg, every Monday, in cash"). Show it as it is; while a version waits in the outbox, build a similar line on the phone.
- **The agreement** (`agreement_status`, `agreement_ends_on`: the latest one not ended): `DRAFT` opened, no file yet (upload it); `PENDING_APPROVAL` with the office; `SENT_BACK` the office wants another file (upload again); `ACTIVE` show "Agreement till {date}"; `EXPIRED` past its end date. `null`: none.

### Pickups from schedules

The server turns every approved source's schedule into **pickups** (`due_pickups`): one per visit, on a date, in a time window, 14 days ahead, kept right as schedules, pauses and warehouse holidays change. The phone never makes scheduled pickups itself; it receives them. Each pickup carries a copy of the source (name, address, pin, the person there, Sorted or Mixed and its items) that the server keeps up to date.

| Pickup `status` | Show it as | Who moves it there |
| --- | --- | --- |
| `DUE` | Due; **Missed** by the rule below | The server, from the schedule; the supervisor (an extra pickup, accepting a request, undoing a skip, taking it off a trip) |
| `REQUESTED` | Requested, waiting for the supervisor | The IEC or the Source asks for an extra pickup |
| `DECLINED` | Declined, with `decline_reason` | The supervisor |
| `PLANNED` | On a trip (`trip_id`, `stop_order`); off the trip it is Due again | The server, from the route; the supervisor's trip changes |
| `AT_GATE` | At the gate | The driver's "Gate team will enter", the hand-over (stops not recorded), Complete for the driver |
| `COLLECTED` | Collected | The driver's entry, or the gate's |
| `NOT_COLLECTED` | 0 kg | The driver's entry, or the gate's |
| `SKIPPED` | Skipped, with the reasons joined ("Source closed, Holiday"), then `skip_note` | The supervisor |
| `CANCELLED` | Hide it, or show `cancel_reason` greyed (Schedule changed, Paused, Warehouse holiday, Source ended, Event over). Never "Skipped" | The server |
| `SOURCE_CANCELLED` | Cancelled by source, with the reason, note, who and when (`source_cancel_*`) | The IEC or supervisor ahead of time; the driver at the stop |

**How pickups are made** (for an offline preview of a schedule being entered):

- The schedule version in force on a day is the latest one whose `effective_from` is on or before it.
- Each time window is its own pickup (`slot_index` 0, 1, …); no window means one pickup, any time.
- A monthly date missing from a month (the 31st in a 30-day month) falls on the month's last day.
- "Every N days" and "every N weeks" count from the schedule's start date.
- On a warehouse holiday: **Skip** drops the pickup; **Next working day** moves it to the next day that is not a holiday, and if that day already has the pickup, there is still only one.
- Inside a pause there are no pickups.
- When online, `POST /schedules/preview` answers the next dates exactly; offline, work them out with these rules.

* **Next working day** looks at most 14 days ahead. A visit someone acted on (skipped, moved, requested, accepted, on a trip) is never changed by a schedule change; past visits are never touched.

**Missed** is worked out on the phone, never sent: a pickup that is `DUE` or `PLANNED` and either its `due_date` is before today, or its trip is `AT_WAREHOUSE`, `CHECKING` or `APPROVED` (neither the driver nor the gate recorded it). It is never carried forward by itself: the supervisor moves or skips it.

**Extra pickups**

- Today or later, at most 60 days ahead. Not on a warehouse holiday (`422 WAREHOUSE_CLOSED` on `date`) or inside a pause (`422 SOURCE_PAUSED`); show the message on the date field.
- A time window has both ends or neither (any time). The expected kg is optional.
- From the customer or the IEC it is Requested; from the supervisor it is Due at once.
- **Where the supervisor sees it:** a Requested one in **Approval requests › To approve** (also Home's Approvals count and the drawer's "Extra pickup requests"). Once accepted, the server puts it on that day's trip when its pickup point is on a route. On no route, it is in Unassigned › Extra pickups when it is for today or tomorrow; for a later day only the "Unassigned extra pickup" flag shows until then.
- The source already has a pickup that day: the answer carries `warning` ("Already has a pickup on Thu 22 Oct, 08:00–10:00."). Show it; it is not an error.
- When the schedule in force says no extra pickups (`pickup_schedules.allows_extra = 0`), hide the IEC's button for that source (`409 EXTRA_NOT_ALLOWED` otherwise). The Source's Extra pickup card is hidden too, and while the pickup point is paused (409 SOURCE\_PAUSED). The supervisor can still add one.
- Accepting after the day passed: `409 DATE_PASSED`; decline it instead. The server leaves an unanswered one Requested: once its day is past, the supervisor's card says "The day has passed" with only Decline, and the customer's says "Not answered".

**Skip, undo skip, move** (the source's Pickup Supervisor only)

- Skip asks one or more reasons as tick boxes: Source closed, Holiday, Source asked, Vehicle unavailable, Capacity full at warehouse, Not enough time in shift, Other (needs a note). A missed pickup may be skipped too.
- Undo skip only while its day has not passed.
- Move: a new day (today or later) and, optionally, a new window; left out, the window stays. Not onto a holiday or a paused day. Show "Moved from Wed 21 Oct" from `moved_from`; the schedule never makes it again on the old day.
- Skip and move also work on a Planned pickup of a trip not started: it leaves the trip. On a started trip the driver records what happens at the stop.

**Schedule changes and pauses** (the IEC who registered or looks after the source)

- A schedule change starts on its start date (today or later) and replaces every version starting that day or later. Pickups already skipped, moved, requested or accepted stay: say so on the screen. Only on an approved source (`409 NOT_APPROVED` before: edit the source instead).
- A pause: from today or later, to a date or "until resumed", with a reason. While it covers today the source shows **Paused**. Pauses cannot overlap (`422 PAUSE_OVERLAP`); a pause under way keeps its start (`422 PAUSE_STARTED`).
- Ending a pause: not begun, it never applies; under way, it ends yesterday, so pickups start again today; over, it stays in the history (`409 PAUSE_OVER`). A supervisor cannot end a pause: they ask through a request.

**Cancelled by source** (the IEC who registered or looks after the source, or its supervisor; the driver records it at the stop instead)

- Reasons: Closed that day (`CLOSED`), No material (`NO_MATERIAL`), Holiday (`HOLIDAY`), Moved to another day (`SHIFTED`), Other (`OTHER`, with a note).
- From Requested, Due, or Planned on a trip not started; today or later (`409 DATE_PASSED`; otherwise `409 WRONG_STATE`).
- It leaves its trip and cannot be undone. It is not a skip, and later pickups stay as planned.

### Routes and trips

The Pickup Supervisor sets up **routes** once; every day the server makes a **trip** from each active route for today and tomorrow, holding that day's pickups of the route's sources in the route's order. The phone never makes trips; it receives them.

- **A route** is a warehouse (active, with a code), one of its shifts, our van with an app driver placed at that warehouse **or** a rented truck (number, transporter, driver name and phone, capacity in kg optional; no driver app, so its stops are entered at the gate), one labourer (optional), and its sources in pickup order. A source is on one route at a time: putting it on a route takes it off the other. There are no running days: a route runs on any day its sources have pickups; two visits of one source that day go in window order.
- **Own or contract**: `vehicle_kind` on routes and trips is `OWN` (our van) or `CONTRACT` (a rented truck). Show it as a chip; set it on a route row the phone saves, before the answer comes.
- **A route save never refuses for a clash.** Its answer carries `warnings`, each with `code`, `sourceId` (or null) and a `message` ready to show:

| Warning | Means |
| --- | --- |
| `OUTSIDE_SHIFT` | A source's time window is outside the shift's hours |
| `VAN_CLASH`, `DRIVER_CLASH`, `LABOUR_CLASH` | The same van, driver or labourer is on another active route in this shift |
| `OTHER_WAREHOUSE` | A source normally sends to another warehouse |
| `MOVED_FROM_ROUTE` | A source was moved here from another route |
| `TIME_CLASH`, `OFF_ROUTE` | The route reaches a source after its windows close, or the source is far off the route ("Route estimates", below) |

**How trips follow** (the rules behind what arrives):

- A trip is one active route on one day, made only when it has a stop. Its pickups are `PLANNED`; off the trip they are `DUE` again.
- A route edit (team, van, sources, order) reaches today's and tomorrow's trips at once, unless the trip was changed for today. A source taken off a route goes back to Unassigned.
- A trip changed for today (`changed_for_today` = 1) keeps its team and stops; a pickup that becomes due later (an extra accepted, a schedule change) joins at the end.
- A stop the supervisor removed, or a trip they cancelled, stays that way: the server does not bring it back.
- A trip left with no stops (a pickup skipped, a pause) is cancelled by the server with "No pickups"; switching a route off cancels its trips not started with "Route switched off". Those two come back by themselves when pickups return or the route is switched on.
- **Unassigned** (worked out on the phone): the supervisor's Active and Paused sources with no stop on an active route, and Due pickups of today or tomorrow with no `trip_id`.

| Trip `status` | Show it as | Who moves it there |
| --- | --- | --- |
| `PLANNED` | Planned | The server makes it |
| `ON_ROUTE` | On route; "Started 8:05 am" from `started_at` | The driver's Start trip, or their first entry |
| `AT_WAREHOUSE` | At the warehouse; the stops at the gate counted | The driver's hand-over; the supervisor's Complete for the driver; the incharge's send back |
| `CHECKING` | Being checked | The server, once every stop is recorded and both weights are in |
| `APPROVED` | Approved: final, nothing changes after | The incharge |
| `CANCELLED` | Cancelled, with `cancel_reason` (the supervisor's reason, "No pickups", "Route switched off", "Stops moved to …") | The supervisor or the server |

**How a stop shows** on a trip (worked out on the phone from `trip_stops`, `due_pickups` and `outbound_sources`; the server's trip answers carry the same as `displayState`, `cancelledBySource`, `inactive` and `counts`):

| State | When |
| --- | --- |
| Pending | Not visited yet. The first pending stop after the last recorded one is the **Next stop** |
| At the gate | Left for the gate team (`AT_GATE`) |
| Collected | `COLLECTED`; tagged **Entered at gate** when `entry_method` is `GATE` |
| 0 kg | `NOT_COLLECTED`: visited, nothing taken |
| Cancelled by source | The driver recorded it at the stop, or (listed under the stops) the route's pickups that day the source called off ahead of time; those have left the trip |
| Missed | By the Missed rule above |
| Inactive | Listed under the stops: the route's sources that are paused ("Paused till …") or ended |

The filter chips carry the counts of each state.

**Changing one trip** (the trip's supervisor, a Planned trip of today or tomorrow):

- **Change for today** sends the team and `stopIds`, the due pickups in order. The picker offers the Due pickups of that day (Unassigned ones too) and stops on the supervisor's other Planned trips that day (taking one moves it). At least one stop: removing the last one is not allowed, offer Cancel trip instead. A stop left out goes back to Unassigned.
- **Why the team changed**: when the van, rented truck, driver or labourer differs from the trip's, ask a reason before queuing: Absent, Breakdown, Vehicle not available, Other (with a note). A reorder or a stop change alone needs none. Without it: `422 REASON_REQUIRED` on `reason`. The trip keeps it (`change_reason`, `change_note`): show it under "Changed for today". The answer carries its own `warnings` (`VAN_CLASH`, `DRIVER_CLASH`, `LABOUR_CLASH`: the same one on another trip in this shift that day).
- **Move stops**: tick stops of the trip and choose another of your Planned trips of the same day and warehouse, with a reason (always). They go to the end of that trip in the order ticked; both trips show "Changed for today". Moving every stop cancels the first trip ("Stops moved to …"). The answer is `{from, to}`: write both trips.
- **Who is free**: the driver and labour pickers list the warehouse's active vans, drivers and labour, marking (greyed) those on another trip that is not cancelled in the same shift that day; the trip's own team is listed too. Online, `GET /pickup-trips/{id}/free-staff` (it sees other supervisors' trips too); offline, the query in the SQLite doc.
- **Cancel this trip** (that day only, a reason required): its pickups go back to Unassigned for the day and the trip stays cancelled. **Switch off the route** is different: no trips until it is switched on, and its sources stay on it but count as Unassigned.
- `409 WRONG_STATE` (the trip started or was cancelled) or `409 DATE_PASSED` (its day passed): drop the write and sync.

### Route estimates

**Time clash and off the route** (Add to a route; Flags). Saving a route answers with warnings `TIME_CLASH` and `OFF_ROUTE`, and raises (or closes) the matching flags. Before saving, the phone shows the same warnings by running these steps on the route's stops with the new pickup point last:

1. Start at the warehouse's pin at the shift's start time.
2. For each stop in order: add the straight-line distance from where you are, at `outbound_speed_kmh` (20); that is the arrival.
3. Early at the stop: wait until its next pickup window opens. Past every window of the day: **Time clash** ("Adajan Morning reaches ABC Textile Mills at about 1:30 pm, after its 8–10 am window."). No windows: any time.
4. Add `outbound_minutes_per_stop` (10) for the stop; move on.
5. **Off the route**: going via a stop adds more than `outbound_off_route_km` (2) against going straight from the stop before (or the warehouse) to the stop after (or the warehouse). Say it as "4.2 km off the route: about 13 min more on each trip" (the extra km at the same speed).
6. A stop without a pin gets no estimate and does not move the clock.

Round times to 5 minutes when shown ("about 1:30 pm"). The Flags screens for Time clash and Off the route show the route, the pickup window and the arrival from these same steps; the flag's `message` is the server's sentence.

The server runs the same steps when the route is saved, with the schedule in force today, and keeps the Time clash and Off the route flags in line: raised on an active route, rewritten on each save, closed when the clash or detour is gone or the source leaves the route.

### Flags

Flags are the supervisor's to-do list (`supervisor_flags`). Show them open first, newest first, each with Mark done, and their count in "Needs your attention". `message` is ready to show. There is one open flag per type and source (or pickup): a new event rewrites it.

| `type` | Show it as | Raised when | Closes by itself when |
| --- | --- | --- | --- |
| `SCHEDULE_CHANGED` | Schedule changed | The IEC changes a source's schedule | — (Mark done after checking the route) |
| `SOURCE_PAUSED` | Paused | The IEC pauses a source | — |
| `UNASSIGNED_SOURCE` | Unassigned source | A source is approved for you, or comes off a route | It is put on an active route |
| `UNASSIGNED_EXTRA` | Unassigned extra pickup | An extra pickup is added or accepted for a source on no route | Its source is put on an active route |
| `SOURCE_REASSIGNED` | Source moved to you | An area or source moves to you from another supervisor | — |
| `TIME_CLASH` | Time clash | A route is saved and reaches the source after its windows close | The route is saved without the clash, or the source leaves it |
| `OFF_ROUTE` | Off the route | A route is saved and the source adds more than `offRouteKm` | The route is saved without the detour, or the source leaves it |

A source that moves to another supervisor closes the old supervisor's flags about it.

### The driver at a stop

- **Finding the stop.** Compare the phone's location with the pin of each stop on the trip (`trip_stops.lat`, `lng`) within `gpsRadiusM`. Exactly one: open that stop's form. Several: let the driver pick among them. None, or location off or no fix: "You're not at a stop on this trip" with Try again, pick the stop by hand from this trip's stops (send `pickedByHand: true`), or Gate team will enter. GPS is slow on a cold start: show "Finding your location" while waiting.
- **Stops open in turn.** A later stop's Enter collection opens only when the stop before it is done, or GPS shows the driver at that stop. A stop recorded when not there (from the trip list) sends `recordedLater: true`. Always send `lat` and `lng` when the phone has them.
- **The server never refuses for location or order.** It works out `distance_m` from the pin, `gps_matched` (within the radius) and `out_of_order` (an earlier stop still Planned), and shows them to the supervisor and the incharge.
- **Outcomes:**

| Outcome | Screen | The driver gives |
| --- | --- | --- |
| `COLLECTED` | Sorted form or Mixed form, then Pickup successful | Sorted: each item of the source (the stop's `items`, in the order the IEC set) with a quantity in its unit and an optional photo per item. Mixed: one weight (`totalKg`), weighed as the Mixed waste item. At least one material and scale photo |
| `ZERO_KG` | Nothing to collect | A reason: Closed, No material today, Refused to give, Not reachable, Vehicle full, Other (with a note) |
| `GATE` | Gate team will enter | An optional rough weight (`totalKg`). The stop waits for the gate |
| `SOURCE_CANCELLED` | Cancelled by source | A reason: Closed that day, No material, Holiday, Moved to another day, Other (with a note) |

- A note (up to 150 characters) and a voice note (up to a minute) are optional on every outcome.
- **Once sent, read-only.** An entry is never changed afterwards; a second entry for the same stop is refused (`409 ALREADY_RECORDED`: reload). A mistake goes through **Ask supervisor to correct** ("Requests", below).
- **Start trip** shows on the trip card until the trip is started. The driver taps it when leaving the warehouse; it sends the phone's `lat`/`lng` and is queued offline like entries. Today's trips only (`409 NOT_TODAY`). If the driver forgets, the first entry starts the trip.
- After the hand-over the driver records nothing more (`409 WRONG_STATE`). A stop moved off the trip, or a cancelled trip, answers the same: sync.

### Driver not using app

**"Driver not using app"** (Pickup Supervisor, trip card and trip page). Worked out on the phone; the server sends no flag. Show it when all of these hold:

- `pickup_trips.trip_date` is today and `vehicle_kind = 'OWN'` (a contract truck has no driver app);
- the shift started at least 30 minutes ago (`shift_start`);
- the trip is not started: `status = 'PLANNED'` and `started_at` is null.

The banner offers **Call the driver** and **Complete trip for the driver** (`POST /pickup-trips/:id/complete-for-driver`, allowed on a Planned or On route trip). After completion the visited stops show **At gate** and the ones in `notVisited` leave the trip. Once the trip is started (Start trip, or a first stop), the supervisor's trip page shows **Started** with `started_at`.

### At the warehouse

- **Hand over** (the driver; On route only, `409 NOT_STARTED` while Planned): the count by item from the stops (KG items, then pieces), the warehouse, and the **number of bags** (required). After it the trip is read-only for the driver; stops not recorded go to the gate team.
- **Waiting for the warehouse** shows while `weighed_at` is empty; **Received** once it is set: gross, empty and net weight, bags received, "Your count vs the weighbridge" (`driver_kg`, `net_kg`, `variance_kg`, `variance_pct`) and who received it (`weighed_by_name`).
- **A stop at the gate** (the incharge): a stop `AT_GATE` (the driver chose "Gate team will enter", or did not record it), or one the gate already recorded (`entry_method = 'GATE'`, changeable until the trip is approved). Collected: the stop's items and quantities (Sorted) or one weight (Mixed), photos optional; or 0 kg with a reason. Show the driver's rough figure (`driver_estimate_kg`, or `total_kg` before the gate records it). A stop the driver recorded is not editable here (`409 RECORDED_BY_DRIVER`): a change comes as the driver's correction.
- **The weighbridge**: the loaded weight first, the empty weight after unloading, bags received, slip photos, unloading start and end. Each save sends only what was entered; a weight sent without its time takes the server's now. Empty must be less than loaded (`422 EMPTY_NOT_LESS` on `emptyKg`).
- **The difference**: `driver_kg` is the KG lines of the collected entries (pieces never count). Once both weights are in, `variance_kg` = net − `driver_kg` and `variance_pct` is that as a percentage of `driver_kg` (`null` when `driver_kg` is 0). The trip is **flagged** (`variance_flagged`) when the percentage is more than `tolerancePct` either way, or, with `driver_kg` 0, when there is any difference.
- **Being checked**: the server moves the trip to `CHECKING` once every stop is recorded and both weights are in; a gate entry on a Checking trip moves it back to At the warehouse first.
- **Approve** (Checking only, else `409 NOT_READY`): a note is required when flagged (`422 NOTE_REQUIRED`). The entries' weights go into the warehouse's stock (a Mixed entry as the Mixed waste item), the trip is final, and what its sources are owed now counts it.
- **Send back** (Checking only): always with a note. The trip shows the note and is checked again after the next gate entry or weighbridge save (a weighbridge save with nothing changed is enough).

### Issues

- The driver raises one at any time: one or more types (Vehicle breakdown, Accident, Source problem, Other with remarks), remarks up to 150 characters, optionally the trip (one they drive) and the pickup point.
- It goes to the trip's Pickup Supervisor, or to the driver's reporting manager when it is about no trip.

| Issue `status` | Show it as | Next |
| --- | --- | --- |
| `OPEN` | Open | The supervisor resolves it (with a note) or escalates it |
| `ESCALATED` | Escalated: with the pickup point's IEC and the office | The supervisor can still resolve it |
| `RESOLVED` | Resolved, with `resolution_note` | — |

Open and escalated issues count in the supervisor's "Needs your attention". A decision already taken answers `409 WRONG_STATE`: sync.

### Requests

One `outbound_requests` table for everything that needs a yes.

**Who asks whom.**

| Who asks | What | Goes to | Answered |
| --- | --- | --- | --- |
| Pickup Supervisor (Ask the Collection Head) | Vehicle, Labour (a route or trip, dates); Pickup point change, Start, Stop or Pause pickups (a pickup point, dates) | The Collection Head in `me.outbound.collectionHead`: your reporting manager, else your city's Collection Head; none at all: the office | In the web panel |
| IEC (Ask for approval) | Start pickups, Schedule change, Pause pickups, Route or vehicle, Other (a pickup point, a date) | The pickup point's Pickup Supervisor, or the Collection Head (you choose) | The supervisor in the app; the Collection Head in the panel |
| Driver (correction) | A collected stop's items or weight, as they should read, and why | The trip's supervisor | In the app (Approval requests) |
| Source | Schedule change, Pause pickups, Pickup point change | The IEC who looks after the pickup point (none: the office) | In the app (the IEC's Inbox) |
| Source | A mistake in a collected pickup | The trip's supervisor | In the app (Approval requests) |
| Source | A complaint | The supervisor or the IEC (the customer chooses) | In the app, with a reply |

| Request `status` | Show it as |
| --- | --- |
| `WAITING` | Waiting, with who has it (`assignee_*`; `null` = the office), the follow-ups and the last one |
| `APPROVED` | Approved, with `reply`, who decided and when |
| `DECLINED` | Declined, with `reply` (always given) |
| `ANSWERED` | Answered, with `reply`: a complaint only |

- **What each kind needs.** Pickup Supervisor: Vehicle or Labour need their route or trip and a from date (to date optional); Pickup point change, Start, Stop or Pause pickups need one of their pickup points, and a from date except for a pickup point change. IEC Executive: whom to send it to, the pickup point (registered or looked after by them) and a from date. Driver: the entry and the correction. Source: a reason (schedule change, pause, complaint, mistake report), the whole new schedule (schedule change), what changes (pickup point change), the pickup (mistake report), and whom a complaint goes to. Every request has details (up to 500 characters). Missing: `422 REQUIRED` naming the field.
- **What approval does.** An approved pause is added to the pickup point by the server. An approved correction replaces the stop's record (the old figures kept as `previous`) and a trip being checked at the warehouse is checked again. An approved schedule change that carries a whole schedule becomes the new schedule from its start date (the customer's `me.source.schedule` reads the old one until that day), and an approved pickup point change changes the pickup point's details. A Source's mistake report changes the record only while the warehouse has not approved the trip. A complaint is answered, not approved. Every other kind is only answered: the approver makes the change (routes, vans, labour, starting or stopping a pickup point). The reply shows on the request.
- **Corrections** (driver): only a collected stop the driver recorded (`422 NOT_CORRECTABLE`), only one waiting per stop (`409 ALREADY_ASKED`), and only until the warehouse approves the trip (`409 TRIP_APPROVED`, also when the supervisor decides after it). A Sorted stop sends every item as it should read; a Mixed stop the weight. Show before → after per item (`previous`, `proposed`). While it waits the stop shows "Correction requested".
- **A pause asked for** starts today or later (`422 DATE_PASSED`). An IEC asking its supervisor about a pickup point that has none: `422 NO_SUPERVISOR` (ask the Collection Head).
- **Follow up** once a day on a waiting request (`409 TOO_SOON` otherwise). An IEC's request to a supervisor shows **Escalate** after 3 follow-ups (`409 NOT_YET` before; `409 NOT_ALLOWED` for a request to the Collection Head); it goes to the IEC's reporting manager. The customer has the same button on its requests and complaints; it goes to its city's Collection Head. The person it left can no longer answer it (`404`): from the server release after 25 Dec 2026 their scope key changes and the row goes with the Scope reset.
- **Decline** needs a reply. A request already decided answers `409 WRONG_STATE`: sync.
- The supervisor's **Approval requests** list holds the corrections, IEC requests, and the Source's complaints and mistake reports sent to them, together with the extra pickups the customer or the IEC asked for (those are answered with the pickup's accept or decline). The IEC's **Inbox** (IEC-M05) holds what the Source sends to them (`send_to` = `'IEC'`; changelog, 4 Dec 2026).

### Cash and what sources are owed

- **Cash in hand** is `me.outbound.cash.balance`; it is never below zero. The book (`supervisor_cash_book`) holds signed lines: + cash received on an approved request, − a payment, each with `balance_after`.
- **Cash requests**: an amount and one reason. `PENDING` (Waiting), then `APPROVED` (with `approved_amount`, which may be less than asked; that amount is added to the cash) or `REJECTED` (with `rejection_reason`). The answer comes as a notification.
- **What a source is owed** (`dues`, one per source) is worked out by the server on every sync, never stored. Per kg: every collected stop of a trip the warehouse approved, valued at the payment terms in force on the stop's day (one rate × kg, or each item's rate × its kg). Fixed: the fixed amount on each payment day (the weekday, or the month date, -1 = the last day) from the version's start to today or the next version. No payment: nothing. `balance` = earned − paid, all time, so an unpaid amount carries over. Sources whose terms were never more than No payment are left out. It moves only after the warehouse approves a trip.
- **Next payment day** is `nextDueOn` (today or later). "Pickup points to pay" filters All and Due today (`nextDueOn` is today); there is no Overdue filter, because the server does not send what is overdue.
- **Paying a source**: one of the supervisor's own pickup points, never more than the cash in hand or what it is owed: check both before queuing (the server refuses the same: `422 NOT_ENOUGH_CASH`, `422 MORE_THAN_DUE`). Cash, UPI or Bank; a reference for UPI and bank (hide it for cash); paid on today or earlier; a receipt photo and a note optional. Until it lands, take a queued payment off the cash in hand and the owed amount shown.

### Help & Support and calls

| Button | Number from | When it shows |
| --- | --- | --- |
| Call the EERL office | `me.outbound.supportPhone` | Only when set |
| Message the office on WhatsApp | `me.outbound.supportWhatsapp` | Only when set |
| Call / Message the supervisor (Driver Home) | `me.supervisor.phone` | When `me.supervisor` is set |
| Call the Collection Head | `me.outbound.collectionHead.phone` | When set |
| Call warehouse (Driver) | `warehouses.in_charge_phone` of the trip's warehouse | When set |
| Call the IEC (Pickup Point Detail) | `outbound_sources.iec_owner_phone` | When set |
| Call the driver (supervisor's trip) | `pickup_trips.driver_phone`, or `rented_driver_phone` for a rented truck | When set |
| Call the person at the pickup point | `contact_phone` on the source, pickup or stop | When set |

Calls open the phone's dialer, and Message opens WhatsApp or SMS: there is no chat in the app.

## Notifications

Outbound notifications work like the fixed-point ones (Offline Data Guide, "Push notifications"): the row arrives in `notifications` through `/bootstrap`, and a push only says "something new, sync now". Each carries `type`, `title`, `body` (ready to show), `deep_link` and `role`. Nobody is told about their own action.

- **Tapped:** sync, mark it read, open `deep_link`. When the record it points at is not on this phone (an IEC's escalated issue: issues are not sent to the IEC), show the notification's words in the list instead.
- **Role:** when `role` is not the active role, offer to switch first. Each notification carries the role of the person it was sent to (Received, Approved and Sent back go to the driver as DRIVER and to the supervisor as PICKUP\_SUPERVISOR).
- **Push channel:** every outbound type below uses `tasks_requests` (high priority, kept for a day for an offline phone), except the three source decisions and the cash decision, which use `approvals_money` (normal, kept 3 days).
- **No notification** when a route edit, a switched-off route or the server's own rules change a driver's trip: the change arrives with the next sync.

| `type` | Title (body) | Who gets it | Opens |
| --- | --- | --- | --- |
| `SOURCE_APPROVED` | Source approved ("Shree Sai Dairy is approved.") | The IEC who registered it | `eerl://outbound-sources/<id>` |
| `SOURCE_REJECTED` | Source not approved ("{source}: {reason}") | The IEC who registered it | `eerl://outbound-sources/<id>` |
| `SOURCE_ASSIGNED` | New source in your area ("{source} ({area}) is yours. Put it on a route."); Source assigned to you, when the admin assigns it later | The Pickup Supervisor | `eerl://outbound-sources/<id>` |
| `PICKUP_REQUESTED` | Extra pickup requested ("{source}, {day}, {window}.") | The source's Pickup Supervisor | `eerl://due-pickups/<id>` |
| `PICKUP_REQUEST_DECIDED` | Extra pickup accepted ("{source}, {day}.") / Extra pickup declined ("{source}, {day}: {reason}") | Whoever asked: the IEC or the customer | `eerl://due-pickups/<id>` |
| `TRIP_CHANGED` | Trip changed ("{route}, {day}: stops or team changed."); New trip for you ("{route}, {day}."); Stops added ("{route}, {day}: stops moved from {route}."); Trip changed ("…: stops moved to {route}.") | The trip's driver | `eerl://pickup-trips/<id>` |
| `TRIP_CANCELLED` | Trip cancelled ("{route}, {day}: {reason}"); Taken off a trip ("{route}, {day}: someone else drives it.") | The trip's driver; a driver taken off | `eerl://pickup-trips/<id>` |
| `TRIP_STARTED` | Trip started ("{route}, {driver} is on the way.") | The warehouse's incharges | `eerl://pickup-trips/<id>` |
| `TRIP_HANDED_OVER` | Trip at the warehouse ("{route} has handed over with {n} bags.") | The warehouse's incharges; also after Complete for the driver | `eerl://pickup-trips/<id>` |
| `TRIP_RECEIVED` | Received at the warehouse ("{route}: weighbridge net {n} kg.") | The driver and the supervisor | `eerl://pickup-trips/<id>` |
| `TRIP_APPROVED` | Trip approved ("{route} was approved at the warehouse.") | The driver and the supervisor | `eerl://pickup-trips/<id>` |
| `TRIP_SENT_BACK` | Trip sent back ("{route}: {note}") | The driver and the supervisor | `eerl://pickup-trips/<id>` |
| `ISSUE_RAISED` | Issue raised ("{driver}: {types} ({route}).") | The supervisor who handles it | `eerl://trip-issues/<id>` |
| `ISSUE_RESOLVED` | Issue resolved ("{note}") | The driver who raised it | `eerl://trip-issues/<id>` |
| `ISSUE_ESCALATED` | Issue escalated ("{source}: {types}.") | The pickup point's IEC | `eerl://trip-issues/<id>` (not on the IEC's phone) |
| `LEAD_RECOMMENDED` | New lead from a customer ("{source} recommends {name}, {area}.") | The IEC who gets the lead | `eerl://source-leads/<id>` |
| `OUTBOUND_REQUEST_RAISED` | New request ("{name} asks for {kind}."); New complaint, from a customer; Request escalated to you ("A request for {kind} had no answer after {n} follow-ups.") | Whoever it goes to | `eerl://outbound-requests/<id>` |
| `OUTBOUND_REQUEST_DECIDED` | Request approved / Request declined ("Your request for {kind} was approved: {reply}"); Complaint answered ("Your complaint was answered: {reply}") | The asker | `eerl://outbound-requests/<id>` |
| `OUTBOUND_REQUEST_FOLLOWED_UP` | Follow-up on a request ("Still waiting for your answer on {kind} (follow-up {n}).") | Whoever has it | `eerl://outbound-requests/<id>` |
| `CASH_REQUEST_DECIDED` | Cash approved ("₹5,000 added to your cash.") / Cash request rejected ("₹5,000: {reason}") | The Pickup Supervisor | `eerl://supervisor-cash-requests/<id>` |

The customer also gets `SOURCE_PICKUP_ON_THE_WAY`, `SOURCE_PICKUP_MOVED`, `SOURCE_PICKUP_SKIPPED`, `SOURCE_PICKUP_COLLECTED`, `SOURCE_WEIGHT_CORRECTED` and `SOURCE_MILESTONE`: their words and what they open are in the changelog, 4 Dec 2026 ("the Source app: notifications").

`{route}` is the route's name (the trip number when there is none); `{kind}` reads "a vehicle", "labour", "a pickup point change", "starting pickups", "stopping pickups", "a pause", "a schedule change", "a route or vehicle change", "an approval" or "a correction".

## Pickup Supervisor screens

Screen names are the Figma frame names. The table is the summary; each module below says what its screens show and from where, what each action sends, and the empty and error states. The SQL behind each screen is in the SQLite doc, "Pickup Supervisor screens".

Pickup Supervisor. "Tables" are SQLite tables; calls marked online need the network, every other write is queued.

| Module | Screens | Reads | Writes and calls |
| --- | --- | --- | --- |
| Home Dashboard | Home (Today, Yesterday), Side drawer | `pickup_trips`, `trip_stops`, `outbound_requests`, `trip_issues`, `supervisor_flags`, `outbound_sources`, `areas` | — |
| Home Dashboard | Collection Report, Pick Dates, Stops to Look At, PDF Preview | — | `GET /collection-report` (online), `&format=pdf` |
| Home Dashboard | Approval Requests, Decline a Request, Request Approved | `outbound_requests` (to me), `due_pickups` (`REQUESTED`) | `POST /outbound-requests/{id}/decide`, `POST /due-pickups/{id}/accept` \| `/decline` |
| Home Dashboard | My Requests to the Collection Head, Ask the Collection Head | `outbound_requests` (mine) | `PUT /outbound-requests/{id}`, `/follow-up`, `/escalate` |
| Home Dashboard | My Pickup Points, Pickup Point Detail | `outbound_sources`, `pickup_schedules`, `source_payment_terms`, `due_pickups`, `trip_stops`, `outbound_requests`, `me.outbound.cash` | — |
| Unassigned sources | Sources, Extra Pickups, Detail (Sorted, Mixed, Extra), Empty | `outbound_sources` on no active route, `due_pickups` (`EXTRA`, `DUE`, no trip) | — |
| Unassigned sources | Add to a route, Assigned | `pickup_routes`, the route estimate | `PUT /pickup-routes/{id}` (warnings back) |
| Issues | Issues, Overview (Open, Resolved, Escalated), Mark Resolved, Escalate | `trip_issues`, `outbound_sources.iec_owner_name` | `POST /trip-issues/{id}/resolve` (note ≤ 150) \| `/escalate` |
| Routes 1–2 | Your routes, Add a new route (steps 1–2, vehicle sheet, summary) | `pickup_routes`, `warehouses`, `warehouse_shifts`, `outbound_vehicles`, `warehouse_drivers`, `warehouse_labour` | `PUT /pickup-routes/{id}`; a hired truck sends `rented` (number, transporter, driver name and phone, capacity), no `driverId` |
| Routes 1–2 | Add New Driver, Add New Labour, Deactivate | — | `PUT /warehouse-drivers/{id}` \| `/warehouse-labour/{id}`, `/deactivate` (online) |
| Route 3 | Trips plan: Today, Tomorrow | `pickup_trips`, `trip_stops` | — |
| Route 3 | This week, Expected day, Pick dates, Chosen dates, No trips | — | `GET /trips-plan` (online) |
| Route 4 | Trip lists (On route, Planned, Approved), Map, Next 7 Days, Actions sheet | `pickup_trips`, `trip_stops`, `due_pickups`, `source_pauses` | — |
| Route 6 | Stop details (Collected, at the gate, 0 kg, Missed, Cancelled, Inactive), Add an Extra Pickup | `trip_stops`, `due_pickups`, `outbound_sources` | `PUT /due-pickups/{id}` (extra) |
| Route 7 | Pending stop, Next stop, Skip | `trip_stops` | `POST /due-pickups/{id}/skip` |
| Route 8 | Change Driver or Labour, Move Stops, Stops Moved | `pickup_trips`, `GET /pickup-trips/{id}/free-staff` (online; offline from `pickup_trips`) | `POST /pickup-trips/{id}/change-for-today` \| `/move-stops` |
| Route 9 | Driver not using app, Complete Trip for the Driver | `pickup_trips` (`started_at` NULL 30 min after the shift starts) | `POST /pickup-trips/{id}/complete-for-driver` |
| Route 10 | Cancel trip, Switch off, Switch on | `pickup_trips`, `pickup_routes` | `POST /pickup-trips/{id}/cancel`, `POST /pickup-routes/{id}/deactivate` \| `/activate` |
| Drivers & labour | Directory, Information, Add, Edit, Deactivate, Reactivate | `warehouse_drivers`, `warehouse_labour` | `PUT /warehouse-drivers/{id}` \| `/warehouse-labour/{id}`, `/deactivate` \| `/activate` (online) |
| Flags | Flags, each flag's detail, Flag marked done, Empty | `supervisor_flags`, `outbound_sources`, `pickup_schedules`, `source_pauses`, `due_pickups`, the route estimate | `POST /supervisor-flags/{id}/done` |
| Profile | Profile, Sync, Logout, Notifications, Help & Support | `notifications`, the outbox, `sync_meta` | — |
| Cash & Payments | Cash & Payments (both tabs), Request cash, Pickup points to pay, Pay (Cash, UPI), Payment recorded | `me.outbound.cash`, `supervisor_cash_book`, `supervisor_cash_requests`, `source_payments`, `source_payment_terms` | `PUT /supervisor-cash-requests/{id}`, `PUT /source-payments/{id}` |

### Home Dashboard

- **Home (Today, Yesterday).** *Needs your attention*: Approvals (waiting requests sent to me plus extra pickups `REQUESTED`), Issues (open and escalated), Flags (open), My requests (my waiting ones); each opens its list. *Collection summary* with Today, Yesterday, Week and Month chips: kg and pieces collected and the stops by outcome, worked out offline from `pickup_trips` and `trip_stops`; it can be hidden. Today's trips, each with Call driver. Pickup points by category (`pickup_category`). **View full report** opens the Collection Report; **Call the Collection Head** uses `me.outbound.collectionHead` (hidden when null).
- **Side drawer**: the menu from `modules`, plus Cash & payments; "Extra pickup requests" opens **Approval requests on To approve**, where the extra pickups waiting for an answer are (Unassigned › Extra pickups holds only accepted ones).
- **Collection Report, Pick Dates, Stops to Look At, Collection Report · PDF Preview.** Online only: `GET /collection-report?from=&to=` (IST days, at most 366). It counts the supervisor's visits due in the period, except skipped, declined, requested and system-cancelled ones: `totals` (`kg`, `pcs`, `stopsDue` = collected + 0 kg + missed + cancelled by source + at the gate + pending, and `trips`), `byRoute` (heaviest first: vehicle kind and vehicle, trips, stops, collected, kg), `byCategory` and `stopsToLookAt` (tabs Missed, Cancelled, 0 kg; each card opens its stop detail). Show a missed stop's `reason` in these words: `NOT_RECORDED` "Not recorded by the driver or the gate", `TRIP_CANCELLED` "Its trip was cancelled", `TAKEN_OFF` "Taken off the trip and not put on another", `NO_TRIP` "No route that day"; a cancelled or 0 kg one shows its reason from `detail`. **Share**: the same call with `&format=pdf` answers a one-page A4 PDF (not JSON): save it to a temporary file, show it in a PDF viewer (PDF Preview), and share the file through the share sheet. Offline: "Needs a connection"; the Home summary still shows. `422 INVALID_PERIOD`: the first day is after the last, or more than 366 days.
- **Approval Requests, Decline a Request, Request Approved.** Corrections (before → after per item, from `previous` and `proposed`) and IEC requests sent to me (`outbound_requests`), together with the extra pickups the customer or the IEC asked for (`due_pickups` `REQUESTED`): the card shows the pickup point, who asked, the day, the window, the expected kg and the note; once its day is past, "The day has passed" and only Decline. Approve: `POST /outbound-requests/{id}/decide` (`APPROVE`), or `POST /due-pickups/{id}/accept` for an extra pickup, which then opens "Assign source to a route" when its source is on no route. Decline: a reply is required (`DECLINE` with `reply`, or `/decline` with `reason`). A customer's complaint has only Answer (`ANSWER` with `reply`). The Done tab shows decided ones with their reply (not the extra pickups the supervisor added themselves). Empty when nothing waits.
- **My Requests to the Collection Head, Ask the Collection Head.** Tabs All, Waiting, Approved, Declined; each card shows who has it, the follow-ups and the reply, and **Follow up** once a day on a waiting one. The form groups the kinds (for a trip: Vehicle, Labour; for a pickup point: change, start, stop, pause), a For list (the route or trip, or the pickup point), the dates (Pick dates) and details; `PUT /outbound-requests/{id}`. The form says who gets it ("Goes to Arvind Desai (Collection Head)") from `me.outbound.collectionHead`. Also opened from a trip's actions.
- **My Pickup Points, Pickup Point Detail.** The supervisor's sources (`outbound_sources`) grouped by area, with the schedule summary in force today, category, route (or "Not on a route"), the last pickup and the missed count. Detail: the pickup point card, the schedule and payment terms in force, the next pickups (`due_pickups`), recent stops with their outcome (`trip_stops`), waiting requests, a Payment card (owed, next payment day, Pay, from `me.outbound.cash.dues`), Call the person, and Call the IEC (`iec_owner_phone`).

### Unassigned sources

- **Sources, Extra Pickups, Detail (Sorted, Mixed, Extra), Empty.** Sources tab: the supervisor's Active and Paused sources on no active route. Extra Pickups tab: Due pickups of today and tomorrow on no trip (an extra one shows "Extra"); one still waiting for an answer is in Approval requests instead. The detail shows the pickup point, schedule, Sorted items or Mixed, and the person there. Empty: every pickup point is on a route (the Empty frame).
- **Add to a route, Assigned.** The supervisor's routes of that warehouse (`pickup_routes`). Before saving, run the route estimate with the new pickup point last and show Time clash or Off the route on the route's card. Save sends the whole route with the source added at the end (`PUT /pickup-routes/{id}`); show the answer's `warnings`, then the Assigned popup. An unassigned extra pickup goes on a trip with **Add to today's trip** (Change for today with the pickup added at the end).

### Issues

- **Issues, Issue Overview (Open, Resolved, Escalated), Mark Resolved, Escalate.** `trip_issues` the supervisor handles, by status tab. The overview shows the types and the driver's note, the driver and their phone, the trip (route, vehicle) and the pickup point, when it was raised, and the pickup point's IEC (`outbound_sources.iec_owner_name`). **Mark resolved** (Open or Escalated) asks what was done, up to 150 characters: `POST /trip-issues/{id}/resolve`; only the driver is told. **Escalate** (Open only): `POST /trip-issues/{id}/escalate`; the IEC is told and the office sees it. Toasts "Issue Resolved!" and "Issue Escalated!". A tab with no issues shows its empty state.

### Routes 1–10

- **Your routes (Routes 1–2).** One card per route (`pickup_routes`): name; warehouse · shift; our van or the rented truck with the Own or Contract chip; driver; labourer; how many sources; Off when switched off. With no routes, only Add a new route shows.
- **Add a new route (steps 1–2, vehicle sheet, summary).** Step 1: name, warehouse (`warehouses`), shift (`warehouse_shifts` of that warehouse). Step 2: the vehicle sheet offers our vans (`outbound_vehicles`) with a driver (`warehouse_drivers`) of that warehouse, or a hired truck typed in (number, transporter, driver name and phone, capacity in kg) with no app driver; a labourer (optional, `warehouse_labour`); the sources in order (drag to reorder). Summary, then **Save route**: `PUT /pickup-routes/{id}` with the whole route; show the `warnings`. Add New Driver and Add New Labour open from the sheet (online), for the route's warehouse: no warehouse field, and the title names it ("Add driver to Adajan Central Warehouse").
- **Trips plan (Route 3).** Today and Tomorrow from `pickup_trips` (offline). This week, an Expected day, Pick dates and Chosen dates call `GET /trips-plan?from=&to=` (today or later, up to 14 days ahead, at most 31 days; online). Each day: `totals` (trips, stops, own, contract, extra pickups, paused sources), `holidays` and `trips`. A day after tomorrow has no trips yet: each active route with pickups that day comes back as `status: EXPECTED` with no `tripId` ("Trips are made the day before"). A warehouse holiday: "No trips · warehouse holiday". A card opens the Planned trip's details, or the route's next 7 days for an expected one. `422 INVALID_PERIOD`: a past day, beyond the horizon, or more than 31 days.
- **Trip lists (On route, Planned, Approved), Trip details, Next 7 Days, Actions sheet (Route 4).** Trip details: the team, the status with "Started 8:05 am", "Changed for today" with its reason, the stops with their states and filter chips, and on a trip at or past the warehouse an "At the warehouse" card (weighbridge, difference, bags, approved by). Next 7 days: the route's pickup points with their next visits (`due_pickups`). The "⋮" sheet: on a Planned trip, Change driver or labour, Move stops, Cancel this trip, Switch off the route, Ask the Collection Head; on an On route trip, Complete trip for the driver and Ask the Collection Head; none on an approved trip. Add sources only on Planned and Next 7 days. A List / Map switch opens the map:

**The trip map** (Pickup Supervisor, the trip's *Map* tab). Everything it needs is already on the phone; nothing new comes from the server.

- **Map:** `google_maps_flutter` (a Maps API key for Android and iOS) or `flutter_map` with a paid tile provider. Without the internet the tiles are blank, but the pins and lines still draw.
- **Pins:** one per stop from `trip_stops.lat` / `lng` (the pickup point's pin), numbered by `stop_order`, coloured by the state the list already shows (Collected, 0 kg, Cancelled by source, Pending, Paused or ended, Next stop). The warehouse pin comes from `warehouses.lat` / `lng`. Tapping a pin opens the same stop screen as the list.
- **Lines:** straight lines between the pins in stop order, not roads (road routes would need Google's paid Directions API). Solid from the warehouse through the stops already recorded; dashed from the next stop through the rest and back to the warehouse.
- **"1.2 km from the last stop":** the straight-line distance from the pin of the last recorded stop (the warehouse before the first) to the next stop's pin, worked out on the phone. The driver's live position is not tracked, so never say "away".

* **Stop details: Collected, At the gate, 0 kg, Missed, Cancelled, Inactive; Add an Extra Pickup (Route 6).** Every stop screen is the pickup point card (name and category tag, address, schedule, route, the person there, the IEC), an outcome card coloured by result, then actions. Collected shows the record: items and quantities or the Mixed weight, photos, note, voice note, "GPS location · 18 m from the pickup point" with View on map (`entry_lat`, `entry_lng`, `distance_m`), "Location not matched" when picked by hand, Recorded later, Out of order, "Data entry … · 2:08 pm" from `entered_at` (`recorded_at` is the phone's or the slip's time), and the tag Entered in the app or Entered at gate. Missed shows why. **Add an Extra Pickup** (from 0 kg, Missed and Cancelled): date, window, expected kg, note; `PUT /due-pickups/{id}`.
* **Pending stop, Next stop, Skip (Route 7).** On a Planned trip, **Skip this pickup** offers the seven reasons as tick boxes: `POST /due-pickups/{id}/skip`; the toast shows on the trip without the stop. On a started trip there is no Skip: "The trip has started. The driver records what happens at this stop."
* **Change Driver or Labour, Move Stops, Stops Moved (Route 8).** Two dropdowns (free first, busy greyed: "Who is free" above) and the reason when the team changes; Save sends Change for today and returns to the trip with a "changed for today" toast. Move stops: tick the stops, choose another Planned trip of the day, a reason (Absent, Breakdown, Vehicle not available, Other); `POST /pickup-trips/{id}/move-stops`; the Stops moved popup.
* **Driver not using app, Complete Trip for the Driver (Route 9).** The banner by the rule above, with Call the driver. Complete: confirm the call, tick the stops the vehicle visited (the others are sent as `notVisited`), a note (up to 500 characters); `POST /pickup-trips/{id}/complete-for-driver`. The trip then shows "Completed by supervisor · gate entry pending".
* **Cancel trip, Switch off, Switch on (Route 10).** Cancel this trip (that day only, a reason required): `POST /pickup-trips/{id}/cancel`, then the cancelled trip. Switch off the route: `POST /pickup-routes/{id}/deactivate` and its popup; the switched-off route shows that its pickup points stay on it. Switch on: `/activate`.

### Drivers & labour

- **Directory, Information, Add, Edit, Deactivate, Reactivate.** Drivers (`warehouse_drivers`) and Labour (`warehouse_labour`) tabs, each person with their photo (initials when none), name, code under it (`number`, e.g. SUR-DRV-0012) and phone. The form: name, phone (a driver's is their login; a labourer's is optional), for a labourer an alternative number with whose it is (Wife, Son, Friend or neighbour…; 23 Dec 2026: shown under the phone, or in its place when they have none), ID number (Aadhaar or Voter ID), and two separate photo fields, profile photo and ID proof (upload first, purpose `WAREHOUSE_PERSON`). Every write here is online: `PUT /warehouse-drivers/{id}` or `/warehouse-labour/{id}`, `POST …/deactivate` or `/activate` with `warehouseId`. A new driver gets a login with the supervisor as reporting manager, so their login code comes to the supervisor. A labourer's deactivate and activate take no body; a driver's take warehouseId. Every person belongs to one warehouse, sent as warehouseId (3 Dec 2026): from the route form it is the route's warehouse, with no field (the title names it); from Drivers and labour the first field is Warehouse \* (plain text when the phone has one warehouse); Edit shows it as plain text and sends the row's own warehouse\_id. The list covers every warehouse, each row showing its warehouse name under the code.
- Errors: `409 PHONE_IN_USE` ("Someone already has this mobile. Ask the admin."), `409 NOT_A_DRIVER` (the person has other roles), `409 NO_DRIVER_ROLE`, `409 DUPLICATE_NAME` (labour), `422 OTHER_WAREHOUSE`, `WAREHOUSE_CODE_MISSING`. Deactivate is refused while the person is on an active route or a coming trip there: `409 IN_USE`, whose `details` name the routes; show "Can't deactivate yet" with them. Deactivating takes a driver off that warehouse; with no warehouse left their app stops signing in.
  - **Deactivated Driver Directory, Deactivated Driver Information, Reactivate.** Drivers with `is_active = 0`, under the warehouse they left. Reactivate sends `POST /warehouse-drivers/{id}/activate` with that `warehouseId` (online); the row comes back with `is_active = 1` on the next sync.

### Flags

- **Flags, each flag's detail, Flag marked done, Empty.** The list (`supervisor_flags`, open first, newest first) names the pickup point, with an icon per type. Each detail has the type as its title, the pickup point, "What happened" (the `message`), "What to do", a main action and **Mark done** (`POST /supervisor-flags/{id}/done`). Time clash and Off the route show the route, the pickup window and the arrival from the route estimate steps. Main actions: Unassigned source, Add to a route; Unassigned extra pickup, Add to today's trip; Schedule changed, Paused and Source moved to you, open the route. No open flags: the Empty frame.

### Profile

- **Profile, Sync, Logout, Notifications, Help & Support.** Profile from `me.user`. Sync shows the outbox and the last sync (`sync_meta`). Logout warns when the outbox is not empty ("3 changes not sent yet: sync first"). Notifications: the supervisor's list. Help & Support: the buttons in "Help & Support and calls". There is no End My Day for outbound roles.

### Cash & Payments

- **Cash & Payments (Cash and Payments tabs).** Cash in hand (`me.outbound.cash.balance`), the pickup points to pay (dues with a balance), and the cash requests (`supervisor_cash_requests`): Waiting, Approved (an approval for less shows the approved amount), Rejected (with the office's reason). The Payments tab lists `source_payments`.
- **Request cash** (amount, one reason up to 300 characters): `PUT /supervisor-cash-requests/{id}`, then its popup.
- **Pickup points to pay** (All, Due today): each with the amount owed and the next payment day. **Pay (Cash, UPI)**: amount, method, reference (hidden for cash), paid on (a date field with a calendar, today or earlier), receipt photo, note: `PUT /source-payments/{id}`, then the Payment recorded popup and the list after the payment.

## Driver screens

The driver's phone holds only their trips (`pickup_trips`, `trip_stops`), their issues and correction requests, the reference tables of their warehouse, `me.supervisor` and `me.outbound`. The SQL is in the SQLite doc, "Driver screens".

Driver.

| Module | Screens | Reads | Writes and calls |
| --- | --- | --- | --- |
| Home | Home (trip not started, later in the day, no trip, offline) | `pickup_trips`, `trip_stops`, `me.supervisor`, the outbox | `POST /pickup-trips/{id}/start` (Start trip) |
| Trip | Trip stops, Finding your location, Nearby, Several stops nearby, Not at a stop, Location is off | `trip_stops`, `outbound_gps_radius_m` | — |
| Trip | Stop detail, Sorted and Mixed forms, Nothing collected, Gate team will enter, Pickup successful | `trip_stops`, `items` | `PUT /pickup-entries/{id}` |
| Trip | Collection record, Ask supervisor to correct, Correction sent | `trip_stops` | `PUT /outbound-requests/{id}` (`ENTRY_CORRECTION`) |
| Trip | Raise an issue | — | `PUT /trip-issues/{id}` |
| Warehouse | Trip summary, Hand over, Waiting, Received | `pickup_trips`, `trip_stops`, `warehouses` (Call warehouse) | `POST /pickup-trips/{id}/hand-over` |
| Profile | Profile, Sync, Logout | `sync_meta` (`outbound_driver_code`), the outbox | — |

### Home

- **Home (trip not started, later in the day, no trip, offline).** Today's trips, the day's totals above them. Each trip card: shift time, stops, vehicle, destination warehouse, counts (collected, pending, 0 kg, cancelled) and the kg so far. The current trip shows in full with its next stop (**Enter collection**) and the stops after it; earlier trips shrink to one line (delivered, with the net weight), later ones too (starts at). A trip not started shows **Start trip** (`POST /pickup-trips/{id}/start` with `lat`/`lng`, queued). Call and Message the supervisor from `me.supervisor`. No trip today: the no-trip state (tomorrow's trips arrive a day ahead). Offline: a banner and the outbox count; everything still works.
- A trip changed or cancelled by the supervisor updates on the next sync (a push says so). A trip given to another driver leaves this phone through the scope reset.

### Trip

- **Trip stops.** The stops in order: name, address, window, the person there with Call, the state. Opening the trip or tapping Enter collection starts the stop search ("The driver at a stop").
- **Finding your location, Nearby, Several stops nearby, Not at a stop, Location is off.** Finding: while the phone gets a fix. Nearby: one stop matched, its form opens. Several: pick one. Not at a stop: Try again, pick the stop by hand (`pickedByHand`), or Gate team will enter. Location is off: open the settings, or pick by hand.
- **Stop detail, Sorted and Mixed forms, Nothing collected, Gate team will enter, Pickup successful.** Sorted lists the stop's items (`items`, in the IEC's order) with their unit; Mixed takes one weight (blocked with "Ask the office" while `mixedItemId` is null). At least one material and scale photo for Collected; a note (150 characters) and a voice note (a minute) optional everywhere. Save sends `PUT /pickup-entries/{id}` (queued, app-made id). Pickup successful shows the next stop with **Go to next stop**; after the last stop it points to the trip's warehouse and the trip summary.
- **Collection record, Ask supervisor to correct, Correction sent.** A saved stop is read-only: items, weights, time, photos. Until the warehouse approves the trip, **Ask supervisor to correct** sends what it should read (every item, or the weight) with a note: `PUT /outbound-requests/{id}` (`ENTRY_CORRECTION`). The stop then shows "Correction requested"; only one can wait per stop.
- **Raise an issue.** One or more types, remarks (150 characters, required with Other), the trip and the pickup point when it is about one: `PUT /trip-issues/{id}`. The Issues menu lists the driver's issues with their status and the supervisor's resolution note.

### Warehouse

- **Trip summary.** Collected, 0 kg, cancelled and to enter at the gate; totals by item (KG items, then pieces); **Reached warehouse**.
- **Hand over.** The count by item, the warehouse, **Number of bags** (required): `POST /pickup-trips/{id}/hand-over`. **Waiting** while `weighed_at` is empty; **Received** after it ("At the warehouse" rules). **Call warehouse** dials `warehouses.in_charge_phone` (hidden when null).
- Errors: `409 NOT_STARTED` (nothing recorded yet: the trip is still Planned), `409 WRONG_STATE` (cancelled or already handed over: sync).

### Profile

- **Profile, Sync, Logout.** Name, phone and photo from `me.user`, the driver code (`me.outbound.driverCode`), the warehouse (`my_warehouses` with `warehouses`). Sync and Logout as for every role.

## IEC Executive screens

The IEC's phone holds their leads, the sources they registered or look after (with their schedules, payment terms and pauses), those sources' pickups, their requests, and the reference tables (warehouses, cities, every active area, source categories). It holds no routes or trips. The SQL is in the SQLite doc, "IEC Executive screens".

| Module | Screens | Reads | Writes and calls |
| --- | --- | --- | --- |
| Home | IEC-M01 Home, Side drawer, Inbox | `source_leads`, `outbound_sources`, `due_pickups`, `outbound_requests`, `me.outbound.collectionHead` | Inbox: `POST /outbound-requests/{id}/decide` |
| Log Visit | Leads list, lead form, visit log | `source_leads`, `lead_visits`, `source_categories`, `areas` | `PUT /source-leads/{id}`, `PUT /source-leads/{id}/visits/{visitId}` |
| Registration | Registration forms (regular, one-time, event), Registrations list, Registration details | `outbound_sources` and children, `items`, `warehouses`, `areas`, `source_categories` | `PUT /outbound-sources/{id}`; agreement upload (online); `POST /schedules/preview` (online) |
| Registration | Source detail, Cancel a pickup, Pickup cancelled; schedule change, pause, payment terms, extra pickup | `outbound_sources`, `pickup_schedules`, `source_pauses`, `source_payment_terms`, `due_pickups`, `outbound_requests` | `PUT …/schedules/{scheduleId}`, `PUT /source-pauses/{id}`, `POST /source-pauses/{id}/cancel`, `PUT …/payment-terms/{termsId}`, `PUT /due-pickups/{id}`, `POST /due-pickups/{id}/cancel-by-source` |
| My pickup points | My pickup points | `outbound_sources` (`iec_owner_id` = me), `due_pickups` | — |
| Requests | Ask for approval, My requests | `outbound_requests`, `outbound_sources` | `PUT /outbound-requests/{id}`, `/follow-up`, `/escalate` |
| Profile | Profile, Sync, Logout, Notifications, Help & Support | `notifications`, the outbox, `sync_meta` | — |

### Home

- **IEC-M01 Home.** The day's visits and leads, registrations waiting and rejected, the Inbox card, the Collection Head with Call (`me.outbound.collectionHead`), and Add lead (opens the lead form).
- **Inbox** (Figma: IEC-M05 Inbox; from Home's Inbox card and the side drawer) holds what the Source sends to the IEC (since 4 Dec 2026): `outbound_requests` with `send_to` = `'IEC'` and `assignee_id` = me. **To approve**: waiting schedule changes, pauses and pickup point changes (person, address, pin, area). **Complaints**: waiting `COMPLAINT` rows, answered with a reply. **Recommendations**: leads a customer recommended (`source_leads.recommended_by_source_id` is set), until the first visit. **Done**: the decided ones. **Escalations**: nothing arrives for it yet; show its empty state. Approve, Decline (a reply is required) and Answer: `POST /outbound-requests/{id}/decide`. The queries are in the SQLite doc, "IEC Executive screens", Inbox; what each card shows is in the changelog, 4 Dec 2026 ("what the customer asks", step 7). The Inbox card's "missed pickups at your sources" count: Missed pickups (`due_pickups`) of the IEC's sources.

### Log Visit

- **Lead form**: name (required), type (`source_categories`), the person and phone, pin, address, area, notes, photos (`LEAD_PHOTO`), status: `PUT /source-leads/{id}`, saved offline.
- **Visit log**: when, where the lead stands now (New, Follow-up, Interested, Not interested), a note, the next follow-up date: `PUT /source-leads/{id}/visits/{visitId}`. **Register as source** carries the lead's id (`leadId`).

### Registration

- **Registration forms**, in steps: details and type; **Person at the pickup point** (name, role, mobile, email: they will log in to the Source app with either); **Location** (the pin on the gate, Use current location, the area from the pin with Change); **Material**: Sorted (pick the items, KG items only, in the order the driver's form will list them) or Mixed; the default warehouse; the **schedule** (Daily, Weekdays, Alternate days, Weekly, Bi-weekly, Monthly, On call, One time, with "Category: … (from the schedule)", up to 4 time windows, the holiday rule, extra pickups allowed); an **event point** needs an end date at most 60 days after the start; **payment terms** with their read-back sentence at the bottom ("Paid ₹12 per kg, every Monday, in cash"); an optional **agreement** (end date, then the file); the phone of the person who will use the Source app. Submit sends `PUT /outbound-sources/{id}` and the source shows Waiting for approval.
- Presets to patterns: Daily `DAILY`; Weekdays `WEEKLY` Monday to Saturday; Alternate days `EVERY_N_DAYS` 2; Weekly `WEEKLY` with the days; Bi-weekly `EVERY_N_WEEKS` 2 with the days; Monthly `MONTHLY_DATES` (or `MONTHLY_NTH_WEEKDAY` for "2nd Saturday"); On call `ON_DEMAND` (no windows); One time `ONE_TIME`.
- **Registrations list, Registration details**: each source with its status; a rejected one shows the reason and Edit and resubmit (the same id).
- **Source detail**: status, category, material, area, schedule summary, agreement till, the person there and the Pickup Supervisor with Call (`pickup_supervisor_name`, `pickup_supervisor_phone`), recent pickups with their outcome (collected, 0 kg, missed, cancelled, from `due_pickups`), waiting requests. The IEC's phone has no trips, so route, vehicle and kg collected are not on it: leave those lines out until the server sends them. Actions: change the schedule, pause or end a pause, new payment terms, ask for an extra pickup (hidden when the schedule takes none), cancel a pickup.
- **Cancel a pickup, Pickup cancelled**: which pickup (the source's Requested, Due or Planned ones, today or later), the reason, a note: `POST /due-pickups/{id}/cancel-by-source`; the popup. The supervisor and the driver see it as Cancelled by source.
- Errors show on their fields (`422 INVALID_SOURCE` with `details`); an approved source's locked fields are read-only.

### My pickup points

- The sources the IEC looks after, each with status, category, material, area, the last pickup and what needs attention (a waiting request, a missed pickup); each opens the Source detail. Call the person there and its Pickup Supervisor from each card.

### Requests

- **Ask for approval**: to the Pickup Supervisor or the Collection Head; what for (Start pickups, Schedule change, Pause pickups, Route or vehicle, Other), the pickup point, from when, details: `PUT /outbound-requests/{id}`.
- **My requests**: tabs All, Waiting, Approved, Declined; follow-ups and the reply on each. Follow up once a day; **Escalate** after 3 follow-ups on a request to a supervisor.

### Profile

- **Profile, Sync, Logout, Notifications, Help & Support**, as for every role. The server has no End My Day for outbound roles.

## Warehouse Incharge screens

The incharge's screens are not drawn in Figma yet. The server and the phone data are ready; this is what they support, by menu entry. The incharge's phone holds the trips to their warehouses (`pickup_trips`, `trip_stops`) and their warehouses' reference rows. The SQL is in the SQLite doc, "Warehouse Incharge screens".

| Menu entry | Screen | Reads | Writes |
| --- | --- | --- | --- |
| `OB_ARRIVING` Arriving Today | Trips: Arriving (today's, Planned or On route), At the warehouse (At the warehouse or Being checked, with the stops at the gate counted) | `pickup_trips`, `trip_stops`, `my_warehouses` | — |
| `OB_ARRIVING` | Trip at the warehouse: the driver's count by item, bags, every stop with its state, location and order notes | `pickup_trips`, `trip_stops` | — |
| `OB_ARRIVING` | A stop at the gate | `trip_stops` (items, `driver_estimate_kg`) | `PUT /pickup-trips/{id}/gate-entries/{duePickupId}` |
| `OB_ARRIVING` | Weighbridge | `pickup_trips` | `PUT /pickup-trips/{id}/weighbridge` |
| `OB_ARRIVING` | Check and approve (at Being checked): the driver's count against the net, the difference in kg and %, flagged above `me.outbound.tolerancePct` | `pickup_trips`, `trip_stops`, `me.outbound` | `POST /pickup-trips/{id}/approve`, `/send-back` |
| `OB_APPROVED_TRIPS` Approved Trips | Approved trips: net, difference, approved by and when, the note | `pickup_trips` | — |

- Pushes: Trip started (a trip to their warehouse is on the way) and Trip at the warehouse (handed over, or completed by the supervisor).
- A sent-back trip shows its note until it is checked again; an approved trip is read-only.

## Validation rules

Every field of every outbound write, as the server checks it. Check the same on the phone before queuing, and show a refusal's `details[].message` on the field `details[].field` names.

**Shared rules.** Bodies are strict: an unknown key is `400 VALIDATION_ERROR`. `null` on an optional field means "not sent" (to take a labourer's `phone` or `altPhone` off, send an empty string, 23 Dec 2026). Ids are uuids. A **day** is `YYYY-MM-DD`, an IST calendar day; "today" is today in IST. A **clock** time is 24-hour `HH:MM`. A **time** is ISO 8601 (`2026-11-24T09:12:00Z` or with an offset). A **phone** is 10 to 15 digits, an optional leading +, spaces allowed (a driver's login phone is an Indian mobile: `9876543210` or `+919876543210`). **Money** and **weights** take at most 2 decimals. Text is trimmed; "1–255" counts characters after trimming. Any call can also answer `401`, `403 FORBIDDEN` (the role may not do this), `409 NO_WAREHOUSE_ASSIGNED` and `500` (safe to retry).

### IEC Executive

#### `PUT /source-leads/{id}`

| Field | Required | Rule |
| --- | --- | --- |
| `name` | Yes | Text, 1–255 |
| `categoryId` | No | A row of `source_categories` (`UNKNOWN_CATEGORY`) |
| `contactName` | No | Text, 1–255 |
| `contactPhone` | No | Phone |
| `contactRole` | No | Text, 1–100 (Owner, Manager, Secretary…). Copy it into the registration form when the lead is registered |
| `lat`, `lng` | No | Both or neither (`PIN_INCOMPLETE`); −90 to 90, −180 to 180 |
| `address` | No | Text, 1–500 |
| `areaId` | No | A row of `areas` (`UNKNOWN_AREA`) |
| `notes` | No | Text, up to 2000 |
| `photoUrls` | No | Up to 10 URLs, your `LEAD_PHOTO` uploads |
| `status` | No | `NEW`, `FOLLOW_UP`, `INTERESTED`, `NOT_INTERESTED` |
| `nextFollowUpOn` | No | Day |

Refused: `422 INVALID_LEAD` (`details`: `UNKNOWN_CATEGORY`, `UNKNOWN_AREA`, `PIN_INCOMPLETE`, `LEAD_CONVERTED`, `PHOTO_NOT_ISSUED`), `404` another IEC's lead.

#### `PUT /source-leads/{id}/visits/{visitId}`

| Field | Required | Rule |
| --- | --- | --- |
| `visitedAt` | Yes | Time (the phone's) |
| `outcome` | Yes | `NEW`, `FOLLOW_UP`, `INTERESTED`, `NOT_INTERESTED` |
| `note` | No | Text, up to 2000 |
| `nextFollowUpOn` | No | Day |

Refused: `404` another IEC's lead, `409 ID_IN_USE` (the visit id is another lead's).

#### `PUT /outbound-sources/{id}`

| Field | Required | Rule |
| --- | --- | --- |
| `name` | Yes | Text, 1–255 |
| `categoryId` | Yes | A type for pickup points (`UNKNOWN_CATEGORY`) |
| `contactName` | No | Text, 1–255: the person at the pickup point |
| `contactPhone` | No | Phone |
| `contactRole` | No | Text, 1–100 (Owner, Manager, Watchman…) |
| `contactEmail` | No | An email, up to 255; stored lower-case |
| `gstin` | No | Only if the business has one: 15 characters, e.g. 24ABCDE1234F1Z5; stored upper-case |
| `pan` | No | Only if the business has one: 5 letters, 4 digits and a letter, e.g. ABCDE1234F; stored upper-case. With a GSTIN too, it must be characters 3 to 12 of the GSTIN (`GSTIN_PAN_MISMATCH`) |
| `address` | No | Text, 1–500 |
| `lat`, `lng` | Yes | −90 to 90, −180 to 180 |
| `areaId` | Yes | An active area (`UNKNOWN_AREA`) |
| `warehouseId` | Yes | An active warehouse with a code (`WAREHOUSE_INACTIVE`, `WAREHOUSE_CODE_MISSING`) |
| `materialMode` | Yes | `SORTED` or `MIXED` |
| `itemIds` | Sorted: yes. Mixed: leave out | 1–50, each once, active items weighed in KG, in the pickup form's order (`REQUIRED`, `DUPLICATE`, `UNKNOWN_ITEM`, `ITEM_INACTIVE`, `NOT_WEIGHED`; on a Mixed source `NOT_FOR_MIXED`) |
| `isEvent` | No | true for a temporary event point |
| `notes` | No | Text, up to 2000 |
| `photoUrls` | No | Up to 10 URLs, your `SOURCE_PHOTO` uploads |
| `sourceUserPhone` | No | Phone: who will use the Source app |
| `schedule` | Yes | The schedule below |
| `paymentTerms` | Yes | The payment terms below |
| `leadId` | No | One of your leads, not yet converted (`UNKNOWN_LEAD`, `LEAD_CONVERTED`) |
| `agreement` | No | `{id, endsOn}`: an app-made id and a day, today or later (`ENDS_IN_PAST`) |

**The schedule** (also the body of `PUT /outbound-sources/{id}/schedules/{scheduleId}` without `id`, and of the preview):

| Field | Required | Rule |
| --- | --- | --- |
| `id` | Yes | App-made; a new id is a new version |
| `pattern` | Yes | `ONE_TIME`, `DAILY`, `WEEKLY`, `EVERY_N_DAYS`, `EVERY_N_WEEKS`, `MONTHLY_DATES`, `MONTHLY_NTH_WEEKDAY`, `ON_DEMAND` |
| `intervalN` | Every N days or weeks | 2–60 days; 2–12 weeks (`TOO_LARGE`) |
| `weekdays` | Weekly, every N weeks | 1–7 (1 = Monday), each once, at least one |
| `exceptWeekdays` | No (Daily only) | Up to 6 days; at least one day must be left (`NO_DAYS_LEFT`) |
| `monthDays` | Monthly dates | 1–31 or −1 (the last day), each once, at least one; a date missing from a month falls on its last day |
| `nthWeekdays` | Monthly nth weekday | Up to 10 `{n, weekday}`, `n` 1–4 or −1 (the last), at least one |
| `slots` | No | Up to 4 `{start, end}` clock times, end after start, not overlapping (`OVERLAP`); empty = any time; none for On demand |
| `startsOn` | Yes | Day, today or later (`DATE_IN_PAST`) |
| `endsOn` | No | Day after `startsOn` (`BEFORE_START`); none for One time. An event point needs one, at most 60 days after the start (`EVENT_TOO_LONG`), and cannot be On demand (`NOT_FOR_EVENT`) |
| `holidayRule` | No | `SKIP` (left out) or `NEXT_WORKING_DAY` |
| `allowsExtra` | No | Left out: true |

A field the pattern does not use: `NOT_FOR_PATTERN`; one it needs: `REQUIRED`.

**The payment terms** (also the body of `PUT /outbound-sources/{id}/payment-terms/{termsId}`, without `id` and with `effectiveFrom`, a day today or later):

| Field | Required | Rule |
| --- | --- | --- |
| `id` | Yes | App-made; a new id is a new version |
| `type` | Yes | `NONE`, `PER_KG`, `FIXED` |
| `perKgMode` | Per kg | `ONE_RATE`, or `PER_ITEM` (Sorted only: `SORTED_ONLY`) |
| `ratePerKg` | One rate | Rupees, more than 0, up to 10,000 |
| `itemRates` | Per item | Up to 100 `{itemId, ratePerKg}`: one for every item the source gives, each once (`MISSING_RATE`, `NOT_AN_ITEM`, `DUPLICATE`) |
| `fixedAmount` | Fixed | Rupees, more than 0, up to 1,00,00,000 |
| `period` | Not for No payment | `WEEKLY` or `MONTHLY` |
| `dueWeekday` | Weekly | 1–7 |
| `dueMonthDay` | Monthly | 1–28, or −1 for the last day |
| `method` | Not for No payment | `CASH`, `UPI`, `BANK` |
| `upiId` | UPI | `name@bank` |
| `accountName`, `accountNumber`, `ifsc` | Bank | 1–255; 6–20 digits; like `SBIN0001234` |
| `bankName` | No | 1–100 |

A field the type does not use: `NOT_FOR_TYPE`. Items changed on an approved per-item source: `RATES_FOR_ITEMS` (send new terms with a rate per item).

Refused: `422 INVALID_SOURCE` with one `details` entry per field (the codes above, and `FIELD_LOCKED`, `SCHEDULE_LOCKED`, `PHOTO_NOT_ISSUED`), `422 NO_AGREEMENT_TYPE` (the office has no agreement type for this kind of source), `404` (another IEC's source), `409 SOURCE_ENDED`, `409 ID_IN_USE` (a schedule, terms or agreement id of another record). The schedule change also: `409 NOT_APPROVED` (before approval: edit the source).

#### `PUT /source-pauses/{id}`, `POST /source-pauses/{id}/cancel`

| Field | Required | Rule |
| --- | --- | --- |
| `sourceId` | Yes | One of your approved sources |
| `from` | Yes | Day, today or later for a new pause (`DATE_IN_PAST`); a pause under way keeps its start (`PAUSE_STARTED`) |
| `to` | No | Day, on or after `from`; left out: until resumed |
| `reason` | Yes | Text, 3–500 |

Refused: `422 PAUSE_OVERLAP`, `409 PAUSE_CANCELLED`, `409 NOT_APPROVED`, `404`. Cancel has no body; `409 PAUSE_OVER` once the pause is over.

#### `POST /schedules/preview` (online)

`schedule` (as above, without `id`), `warehouseId` (optional: its holidays apply), `count` (1–30, left out: 5). Saves nothing; answers `summary` and `visits[]` (`dueDate`, `scheduledFor`, `windowStart`, `windowEnd`).

#### The agreement file (online)

`POST /source-agreements/{id}/upload-url`: `fileName` (1–255), `contentType` (`application/pdf`, `image/jpeg`, `image/png`). `POST /source-agreements/{id}/files`: the same two and `key` (1–500). Refused: `404` (not an agreement of your sources), `409 DOCUMENT_ENDED`, `422 NOT_ISSUED` (the key is not this agreement's), `422 FILE_NOT_UPLOADED`, `422 FILE_TOO_LARGE` (over 10 MB), `422 WRONG_FILE_TYPE`.

### IEC Executive and Pickup Supervisor

#### `PUT /due-pickups/{id}` (an extra pickup; also the Source)

| Field | Required | Rule |
| --- | --- | --- |
| `sourceId` | Yes | One of your sources, active or paused |
| `date` | Yes | Day, today to 60 days ahead (`DATE_IN_PAST`, `TOO_FAR`); not a warehouse holiday (`WAREHOUSE_CLOSED`) or a paused day (`SOURCE_PAUSED`) |
| `windowStart`, `windowEnd` | No | Clock times, both or neither, end after start |
| `expectedQtyKg` | No | More than 0, up to 100,000 |
| `note` | No | Text, 1–1000 |

Refused: those `422`s on `date`, `409 EXTRA_NOT_ALLOWED` (the IEC or the Source, when the schedule takes no extras), 409 SOURCE\_PAUSED (the Source, while paused), `409 SOURCE_NOT_ACTIVE`, `409 ID_IN_USE`, `404`.

#### `POST /due-pickups/{id}/cancel-by-source`

| Field | Required | Rule |
| --- | --- | --- |
| `reason` | Yes | `CLOSED`, `NO_MATERIAL`, `HOLIDAY`, `SHIFTED`, `OTHER` |
| `note` | With `OTHER` | Text, 1–500 |

Refused: `409 DATE_PASSED`, `409 WRONG_STATE` (not Requested, Due, or Planned on a trip not started), `404`.

#### `PUT /outbound-requests/{id}` (also the Driver and the Source)

| Field | Required | Rule |
| --- | --- | --- |
| `kind` | Yes | Supervisor: `VEHICLE`, `LABOUR`, `PICKUP_POINT_CHANGE`, `START_PICKUPS`, `STOP_PICKUPS`, `PAUSE_PICKUPS`. IEC: `START_PICKUPS`, `SCHEDULE_CHANGE`, `PAUSE_PICKUPS`, `ROUTE_OR_VEHICLE`, `OTHER`. Driver: `ENTRY_CORRECTION`. Source: SCHEDULE\_CHANGE, PAUSE\_PICKUPS, PICKUP\_POINT\_CHANGE, ENTRY\_CORRECTION, COMPLAINT (another kind: `403`) |
| `sendTo` | IEC; a Source's complaint | IEC: `SUPERVISOR` or `COLLECTION_HEAD`. Complaint: `SUPERVISOR` or `IEC` |
| `sourceId` | Pickup point kinds; IEC | One of your pickup points (`NOT_YOUR_SOURCE`). A Source may leave it out |
| `routeId` or `tripId` | Vehicle, Labour | Your route or trip |
| `entryId` | A driver's correction | Your entry |
| `duePickupId` | A Source's correction; a complaint: optional | One of its own pickups (`NOT_YOUR_PICKUP`); for a correction a collected one (`NOT_CORRECTABLE`) |
| `reason` | Source, except a pickup point change | Schedule change, pause: `BUSINESS_HOURS_CHANGED`, `MORE_WASTE`, `LESS_WASTE`, `CLOSED_OR_RENOVATION`, `FESTIVAL_OR_HOLIDAY`, `OTHER`. Complaint: `MISSED_PICKUP`, `STAFF_BEHAVIOUR`, `WRONG_WEIGHT`, `FEEDBACK`, `OTHER`. Correction: `WEIGHT`, `ITEM`, `DATE_OR_TIME`, `VEHICLE`, `OTHER` |
| `schedule` | A Source's schedule change | The whole new schedule, checked as on the IEC's schedule change (`INVALID_SCHEDULE`, details per `schedule.*`); `fromDate` is its `startsOn` |
| `pickupPoint` | A Source's pickup point change | At least one of `contactName`, `contactRole`, `contactPhone`, `contactEmail`, `address`, `lat` + `lng`, `areaId` (`UNKNOWN_AREA`) |
| `photoUrl` | No | A Source's complaint or correction: its `SOURCE_REQUEST` upload (`INVALID_PHOTO`) |
| `fromDate` | Every kind but Pickup point change, Correction, Complaint and a schedule change with `schedule` | Day; for a pause today or later (`DATE_PASSED`) |
| `toDate` | No | Day, on or after `fromDate` |
| `details` | Yes; optional with a schedule change's or pause's `reason`, and with `pickupPoint` | Text, 1–500 |
| `correction` | A driver's correction; a Source's: optional | `lines` (Sorted: 1–50 `{itemId, quantity}`, every item as it should read, more than 0, up to 100,000) or `totalKg` (Mixed) |
| `raisedAt` | Yes | Time |

Refused: `422 REQUIRED` (names the missing field), `422 NOT_YOUR_SOURCE`, `422 NO_SUPERVISOR`, `422 NOT_CORRECTABLE`, `422 INVALID_ENTRY`, `422 INVALID_SCHEDULE`, `422 UNKNOWN_AREA`, `422 NOT_YOUR_PICKUP`, `422 INVALID_PHOTO`, `422 DATE_PASSED`, `409 ALREADY_ASKED`, `409 TRIP_APPROVED`, `409 ID_IN_USE`, `403`.

#### `POST /outbound-requests/{id}/follow-up`, `/escalate`

Follow-up has no body: `404`, `409 WRONG_STATE` (decided), `409 TOO_SOON` (you followed up today). Escalate (the IEC and the Source): `details` optional, 1–500: `404`, `409 NOT_YET` (fewer than 3 follow-ups), `409 NOT_ALLOWED` (an IEC's: not a request to a Pickup Supervisor; a Source's: already with the Collection Head or the office).

#### `POST /outbound-requests/{id}/decide` (whoever it was sent to: the Pickup Supervisor or the IEC)

| Field | Required | Rule |
| --- | --- | --- |
| `decision` | Yes | `APPROVE` or `DECLINE`; a complaint takes only `ANSWER` (`NOT_FOR_KIND` otherwise) |
| `reply` | To decline or answer | Text, 1–500; the asker sees it |

Refused: `404` (not sent to you, or escalated past you), `409 WRONG_STATE` (decided), `422 NOT_FOR_KIND`, `409 TRIP_APPROVED` (a driver's correction whose trip was approved since), `409 DATE_PASSED` (the new schedule's first day has gone: decline it), `409 AREA_INACTIVE`, `409 SOURCE_ENDED`.

### Pickup Supervisor

#### `POST /due-pickups/{id}/accept | decline | skip | unskip | move`

| Call | Field | Required | Rule |
| --- | --- | --- | --- |
| `accept` | — | — | No body. The day passed: `409 DATE_PASSED` |
| `decline` | `reason` | Yes | Text, 3–500 |
| `skip` | `reasons` | Yes | 1–7 of `SOURCE_CLOSED`, `HOLIDAY`, `SOURCE_ASKED`, `VEHICLE_UNAVAILABLE`, `CAPACITY_FULL`, `NOT_ENOUGH_TIME`, `OTHER`, each once |
| `skip` | `note` | With `OTHER` | Text, 1–500 |
| `unskip` | — | — | No body. The day passed: `409 DATE_PASSED` |
| `move` | `date` | Yes | Day, today or later (`DATE_IN_PAST`); not a holiday (`WAREHOUSE_CLOSED`) or a paused day (`SOURCE_PAUSED`) |
| `move` | `windowStart`, `windowEnd` | No | Both or neither, end after start; left out, the window stays |

All: `404` (not a pickup of your sources), `409 WRONG_STATE` (not in a state this applies to).

#### `PUT /pickup-routes/{id}`

| Field | Required | Rule |
| --- | --- | --- |
| `name` | Yes | Text, 1–100 |
| `warehouseId` | Yes | An active warehouse with a code |
| `shiftId` | Yes | A shift of that warehouse, active (`NOT_FOUND`, `SHIFT_INACTIVE`) |
| `vehicleId` | Our van | A van of that warehouse, switched on (`NOT_FOUND`, `VEHICLE_INACTIVE`). Exactly one of `vehicleId` and `rented` ("Choose our van or a rented truck") |
| `driverId` | With our van; never with a rented truck | A driver placed at that warehouse, active (`NOT_A_DRIVER_HERE`, `USER_SUSPENDED`) |
| `rented.vehicleNumber` | With a rented truck | 4–20 characters, stored upper-case |
| `rented.transporterName`, `rented.driverName` | No | Text, 1–255 |
| `rented.driverPhone` | No | Phone |
| `rented.capacityKg` | No | More than 0, up to 100,000 |
| `labourId` | No | A labourer of that warehouse, active (`NOT_FOUND`, `LABOUR_INACTIVE`) |
| `sourceIds` | Yes | Up to 200, each once, in pickup order: your Active or Paused sources (`NOT_YOUR_SOURCE` on `sourceIds.N`) |

Refused: those `422`s on their fields, `409 ID_IN_USE`, `404` (another supervisor's route). `/deactivate` and `/activate` take no body; activate checks the team again (the same `422`s).

#### `POST /pickup-trips/{id}/change-for-today`

| Field | Required | Rule |
| --- | --- | --- |
| `vehicleId`, `rented`, `driverId`, `labourId` | As for a route | As for a route |
| `stopIds` | Yes | 1–200 due pickup ids in order, each once: Due pickups of yours that day or stops of your other Planned trips that day (`NOT_AVAILABLE` on `stopIds.N`) |
| `reason` | When the van, truck, driver or labourer changes | `ABSENT`, `BREAKDOWN`, `VEHICLE_UNAVAILABLE`, `OTHER` (`REASON_REQUIRED`) |
| `note` | With `OTHER` | Text, 1–500 |

Refused: `409 WRONG_STATE` (cancelled or started), `409 DATE_PASSED`, the team's `422`s, `404`.

#### `POST /pickup-trips/{id}/move-stops`

| Field | Required | Rule |
| --- | --- | --- |
| `toTripId` | Yes | Another of your Planned trips, the same day and warehouse (`SAME_TRIP`, `NOT_FOUND`, `NOT_AVAILABLE`, `OTHER_WAREHOUSE`) |
| `duePickupIds` | Yes | 1–200, each once: stops of this trip (`NOT_AVAILABLE` on `duePickupIds.N`) |
| `reason` | Yes | `ABSENT`, `BREAKDOWN`, `VEHICLE_UNAVAILABLE`, `OTHER` |
| `note` | With `OTHER` | Text, 1–500 |

Refused: those `422`s, `409 WRONG_STATE`, `409 DATE_PASSED`, `404`.

#### `POST /pickup-trips/{id}/cancel`, `/complete-for-driver`

| Call | Field | Required | Rule |
| --- | --- | --- | --- |
| `cancel` | `reason` | Yes | Text, 1–500. A Planned trip of today or later (`409 WRONG_STATE`, `409 DATE_PASSED`) |
| `complete-for-driver` | `notVisited` | No | Up to 200 due pickup ids: open stops of this trip (`NOT_AVAILABLE` on `notVisited.N`); left out: none |
| `complete-for-driver` | `note` | No | Text, 1–500 |

Complete for the driver: a Planned or On route trip, not of a later day (`409 WRONG_STATE`, `409 NOT_TODAY`). Both: `404` (not your trip).

#### Reads: `GET /pickup-trips/{id}/free-staff`, `GET /trips-plan`, `GET /collection-report`

| Call | Query | Rule |
| --- | --- | --- |
| `free-staff` | — | `404` when not your trip |
| `trips-plan` | `from`, `to` | Days: `from` today or later, `to` at most 14 days ahead, at most 31 days (`422 INVALID_PERIOD`) |
| `collection-report` | `from`, `to`, `format` | Days, `from` not after `to`, at most 366 days (`422 INVALID_PERIOD`); `format` `json` (left out) or `pdf` (`400 VALIDATION_ERROR` otherwise) |

Both reports: `403` for anyone but a Pickup Supervisor.

#### `POST /supervisor-flags/{id}/done`, `POST /trip-issues/{id}/resolve | escalate`

Mark done and escalate take no body. Resolve: `note` required, 1–150. Refused: `404` (not yours), `409 WRONG_STATE` (an issue already resolved; escalate only from Open).

#### `PUT /supervisor-cash-requests/{id}`, `PUT /source-payments/{id}`

| Call | Field | Required | Rule |
| --- | --- | --- | --- |
| Cash request | `amount` | Yes | Rupees, more than 0, up to 1,00,00,000 |
| Cash request | `reason` | Yes | Text, 1–300 |
| Payment | `sourceId` | Yes | One of your pickup points now (`NOT_YOUR_SOURCE`) |
| Payment | `amount` | Yes | Rupees, more than 0; not more than your cash (`NOT_ENOUGH_CASH`) or what the source is owed (`MORE_THAN_DUE`) |
| Payment | `method` | Yes | `CASH`, `UPI`, `BANK` |
| Payment | `reference` | No | Text, 1–100: the UPI or bank reference |
| Payment | `photoUrl` | No | Your `PAYMENT_RECEIPT` upload: the receipt or UPI screen (`INVALID_PHOTO`) |
| Payment | `note` | No | Text, 1–300 |
| Payment | `paidOn` | Yes | Day, today or earlier (`DATE_IN_FUTURE`) |

Both: `403` for anyone but a Pickup Supervisor, `409 ID_IN_USE`.

#### Drivers and labour (online)

| Call | Field | Required | Rule |
| --- | --- | --- | --- |
| `PUT /warehouse-drivers/{id}` | `warehouseId` | Yes | On add, the warehouse picked, or the route's; on edit, the person's own (another one places them there too). A switched-on warehouse of the company with a code (`WAREHOUSE_CODE_MISSING`) |
|  | `name` | Yes | Text, 2–100 |
|  | `phone` | Yes | Indian mobile, their login, belonging to nobody else (`409 PHONE_IN_USE`) |
| `PUT /warehouse-labour/{id}` | `warehouseId` | Yes | On add, the warehouse picked, or the route's; on edit, the person's own: a labourer stays at the warehouse they were added to (`422 OTHER_WAREHOUSE`; `WAREHOUSE_CODE_MISSING`) |
|  | `name` | Yes | Text, 1–255; not a name already at that warehouse (`409 DUPLICATE_NAME`) |
|  | `phone` | No | Phone. `""` removes it (23 Dec 2026) |
|  | `altPhone` | No | Phone: a second number to reach them on (23 Dec 2026). Needs `altPhoneRelation` (`422 RELATION_NEEDED`); not the same as `phone`, last 10 digits compared (`422 SAME_AS_MOBILE`). `""` removes it and the relationship |
|  | `altPhoneRelation` | With `altPhone` | Whose it is: `WIFE`, `HUSBAND`, `SON`, `DAUGHTER`, `FATHER`, `MOTHER`, `BROTHER`, `SISTER`, `RELATIVE`, `FRIEND`, `OTHER`; only with an alternative number (`422 NUMBER_NEEDED`) |
| Both | `idNumber` | No | Text, 1–100: Aadhaar or Voter ID |
| Both | `photoUrl`, `idProofUrl` | No | Your `WAREHOUSE_PERSON` uploads (`INVALID_PHOTO`) |
| `POST …/deactivate`, `/activate` | `warehouseId` | Yes | Drivers only: the warehouse to take them off or put them back on (the row's warehouse\_id). A labourer's deactivate and activate take no body |

Refused: `409 NOT_A_DRIVER` (the person has other roles), `409 NO_DRIVER_ROLE` (no Driver role set up), `409 IN_USE` on deactivate (on an active route or a coming trip there; `details` name the routes), `409 ID_IN_USE`, `404`.

### Driver

#### `PUT /pickup-entries/{id}`

| Field | Required | Rule |
| --- | --- | --- |
| `duePickupId` | Yes | A stop of a trip you drive (`404 NOT_FOUND`) |
| `outcome` | Yes | `COLLECTED`, `ZERO_KG`, `GATE`, `SOURCE_CANCELLED` |
| `lines` | Collected, Sorted | 1–50 `{itemId, quantity, photoUrl}`: the stop's items each once (`NOT_AN_ITEM_HERE`, `DUPLICATE_ITEM`), quantity in the item's unit, more than 0, up to 100,000; `photoUrl` optional. Only for Collected; never for Mixed (`NOT_FOR_MIXED`) |
| `totalKg` | Collected, Mixed | More than 0, up to 100,000. For Gate team will enter: the optional rough weight. Not for a Sorted collection (`NOT_FOR_SORTED`) |
| `photoUrls` | At least one for Collected | Up to 10, your `PICKUP_PHOTO` uploads (`PHOTO_REQUIRED`) |
| `zeroKgReason` | 0 kg | `CLOSED`, `NO_MATERIAL`, `REFUSED`, `NOT_REACHABLE`, `VEHICLE_FULL`, `OTHER`; only for 0 kg |
| `sourceCancelReason` | Cancelled by source | `CLOSED`, `NO_MATERIAL`, `HOLIDAY`, `SHIFTED`, `OTHER`; only for that outcome |
| `note` | With an `OTHER` reason | Text, 1–150 |
| `voiceUrl` | No | Your `PICKUP_VOICE` upload |
| `lat`, `lng` | No | Both or neither |
| `pickedByHand`, `recordedLater` | No | true or false |
| `recordedAt` | Yes | Time (the phone's) |

Refused: `422 INVALID_ENTRY` (`details`: `PHOTO_REQUIRED`, `REQUIRED`, `NOT_AN_ITEM_HERE`, `DUPLICATE_ITEM`, `NOT_FOR_MIXED`, `NOT_FOR_SORTED`), `422 INVALID_PHOTO`, `409 ALREADY_RECORDED`, `409 WRONG_STATE` (the trip cancelled or handed over, or the stop left it), `409 NOT_TODAY` (the first entry of a trip not of today), `409 MIXED_ITEM_NOT_SET`, `409 ID_IN_USE`, `404`.

#### `POST /pickup-trips/{id}/start`, `/hand-over`

| Call | Field | Required | Rule |
| --- | --- | --- | --- |
| `start` | `lat`, `lng` | No | Where the phone is |
| `hand-over` | `bags` | Yes | Whole number, 0–10,000 |

Start: today's trips only (`409 NOT_TODAY`), not a cancelled one (`409 WRONG_STATE`). Hand over: `409 NOT_STARTED` (still Planned), `409 WRONG_STATE` (cancelled). Both: `404` (not a trip you drive).

#### `PUT /trip-issues/{id}`

| Field | Required | Rule |
| --- | --- | --- |
| `types` | Yes | 1–4 of `VEHICLE_BREAKDOWN`, `ACCIDENT`, `SOURCE_PROBLEM`, `OTHER`, each once |
| `note` | With `OTHER` | Text, 1–150: the remarks |
| `tripId` | No | A trip you drive |
| `sourceId` | No | A pickup point |
| `raisedAt` | Yes | Time |

Refused: `422 NOT_FOUND` (on `tripId` or `sourceId`), `409 ID_IN_USE`.

A correction request is `PUT /outbound-requests/{id}` with `kind: ENTRY_CORRECTION`, `entryId` and `correction` (above).

### Warehouse Incharge

#### `PUT /pickup-trips/{id}/gate-entries/{duePickupId}`

| Field | Required | Rule |
| --- | --- | --- |
| `outcome` | Yes | `COLLECTED` or `ZERO_KG` |
| `lines` | Collected, Sorted | As for the driver's entry |
| `totalKg` | Collected, Mixed | More than 0, up to 100,000 |
| `photoUrls` | No | Up to 10, your uploads |
| `zeroKgReason` | 0 kg | As for the driver's entry |
| `note` | With `OTHER` | Text, 1–300 |

Refused: `409 RECORDED_BY_DRIVER`, `409 WRONG_STATE` (not at the warehouse, approved or cancelled), `409 MIXED_ITEM_NOT_SET`, `422 INVALID_ENTRY`, `422 INVALID_PHOTO`, `404` (not a trip of your warehouses).

#### `PUT /pickup-trips/{id}/weighbridge`

Every field optional; the ones sent replace.

| Field | Rule |
| --- | --- |
| `grossKg`, `emptyKg` | More than 0, up to 100,000; empty less than gross (`422 EMPTY_NOT_LESS`) |
| `grossAt`, `emptyAt`, `unloadingStartedAt`, `unloadingDoneAt` | Times; a weight sent without its time takes the server's now |
| `bagsReceived` | Whole number, 0–10,000 |
| `slipPhotoUrls` | Up to 10, your `WEIGHBRIDGE_SLIP` uploads (`INVALID_PHOTO`) |

Refused also: `409 WRONG_STATE`, `404`.

#### `POST /pickup-trips/{id}/approve`, `/send-back`

| Call | Field | Required | Rule |
| --- | --- | --- | --- |
| `approve` | `note` | When the difference is flagged | Text, 1–500 (`422 NOTE_REQUIRED`) |
| `send-back` | `note` | Yes | Text, 1–500 |

Both need a trip Being checked (`409 NOT_READY`); an approved trip: `409 WRONG_STATE`. `404` for a trip not of your warehouses.

### Uploads

`POST /uploads/batch`: `photos[]` 1–20, each `{purpose, contentType, sizeBytes}`; the purposes and types are in "Photos, files and voice notes". Refused: `422 FILE_TOO_LARGE` (over 5 MB, on `photos.N.sizeBytes`), `422 WRONG_TYPE` (audio for a photo purpose, or a photo for `PICKUP_VOICE`).

## Edge cases

The fixed-point edge cases still apply (Offline Data Guide, "Edge cases": session expiry, app killed while sending, upload links expiring, logout, another user on the phone). These are the outbound ones, as the server handles them.

| Case | What happens | The app does |
| --- | --- | --- |
| A driver works all day offline | Today's and tomorrow's trips are already on the phone; Start trip, entries and the hand-over queue in order | Keep working; show the outbox count. Missed and "next stop" are worked out on the phone |
| The phone's clock is wrong | The server judges every date in IST (`NOT_TODAY`, `DATE_PASSED`, today or later); `recorded_at` keeps the phone's time, `entered_at` the server's | Compare with `serverTime` and warn when they differ by more than a few minutes; use the IST date for "today" everywhere |
| A started trip runs past midnight | Entries and the hand-over are still accepted (only starting a Planned trip must be today) | Nothing special |
| A trip never started and its day passed | It stays Planned; its stops show Missed. The supervisor can still Complete it for the driver so the gate can enter what was collected | Show Missed; offer Complete trip for the driver on the supervisor's trip |
| A rented-truck trip | It has no driver app, so nobody starts it; the Driver not using app banner is for our vans only | The supervisor uses Complete trip for the driver from the trip's sheet; the gate enters every stop |
| The supervisor cancels a trip while the driver is offline | Only a Planned trip can be cancelled; the driver's queued Start trip or entries answer `409 WRONG_STATE` | Drop them, sync, show the trip as cancelled with its reason. Tell the driver to call the supervisor if they collected anything |
| A trip is changed for today while the driver is offline | The new team and stops arrive with the next sync | A stop moved off the trip answers `409 WRONG_STATE` on its entry: drop it and sync |
| The driver is taken off a trip | Their scope key changes; queued writes for that trip answer `404` | After the scope reset, mark those items failed with "This trip is no longer yours: call your supervisor" |
| A source moves to another supervisor (its area moved, or the admin moved it) | It leaves the old supervisor's routes and trips; their scope key changes; the new supervisor gets a Source moved to you flag | Reset as usual; the old supervisor's queued writes on it answer `404`: show them as failed |
| An IEC edits a source the admin approved meanwhile | A locked field answers `422 INVALID_SOURCE` with `FIELD_LOCKED`; a new schedule id `SCHEDULE_LOCKED` | Show the fields read-only; send the schedule change through its own screen |
| A source is rejected while the IEC is offline | The row arrives `REJECTED` with the reason | Show Not approved; Edit and resubmit with the same id |
| The IEC changes a schedule or pauses a source | The server remakes the pickups and today's and tomorrow's trips, and flags the supervisor | Nothing: both phones get the changes on their next sync |
| A pickup's day passes before the supervisor accepts it | `409 DATE_PASSED`; it stays Requested | Drop the write; offer only Decline ("The day has passed"). The customer's phone shows "Not answered" |
| Two people act on the same pickup, request or issue | The second gets `409 WRONG_STATE` | Treat it as done: drop the write, sync, show who decided |
| The warehouse sends a trip back | The trip is At the warehouse again with `sent_back_note`; the driver and supervisor are told | The incharge fixes a gate entry or saves the weighbridge again (nothing changed is enough); the driver's figures change only through a correction, until approval |
| A correction is approved while the trip is being checked | The stop's record changes and the trip is checked again | Nothing: the new figures and status arrive on sync |
| A payment queued offline no longer fits | The cash or the owed amount changed on the server: `422 NOT_ENOUGH_CASH` or `MORE_THAN_DUE` | Mark it failed with the message; the next sync brings the real figures |
| The Mixed waste item is not set | A Mixed stop's entry answers `409 MIXED_ITEM_NOT_SET` | Block the Mixed form while `mixedItemId` is null; say "Ask the office" |
| A driver or incharge loses their last warehouse | Every call answers `409 NO_WAREHOUSE_ASSIGNED` | Show the setup message; keep the outbox, do not discard it |
| A notification points at something not on the phone | An IEC is told of an escalated issue, but issues reach only the driver and supervisor | Show the notification's words; do not open an empty screen |
| The first sync of the day is slow | It runs the day's pickup and trip roll before answering | Keep the sync spinner; nothing else |

## Changelog

Newest first. The tables and statements behind each change are in the SQLite doc.

### 30 Dec 2026: `schema` on the `/bootstrap` call: new keys reach only an app that asks

**Nothing changes in the outbound tables or queries.** One query key is added to the `/bootstrap` call, which the whole app shares; this entry is here so that this document is complete on its own.

**Why.** The app inserts each `/bootstrap` row as it arrives. On build 1.0.0 (35) a row carrying a key the phone has no column for made the app drop the whole answer: nothing was stored and the cursor did not move. So from this server release a key added to a row after the app's release is sent only to an app that says its tables are ready for it.

```http
GET /api/v1/mobile/bootstrap?since=…&appBuild=…&schema=20261230
```

| Query key | Required | Format | Meaning |
| --- | --- | --- | --- |
| `schema` | No | 8 digits, `YYYYMMDD` | The date of the newest entry in the Flutter docs (fixed-point and outbound) whose tables and columns this build includes. Sent on every `/bootstrap` call, like `appBuild`. |

- Without `schema` the rows arrive as they were before 30 Dec 2026, so today's build keeps working.
- The first key that needs it is in the fixed-point docs (the entry of 30 Dec 2026, part 1: `wallet_entries.counts_on`, from `schema=20261230`). **No outbound key needs it yet.** From now on, every entry here that adds a key to a `/bootstrap` row gives the date to reach.
- Raise the number in the same build that adds the columns, never before. Anything that is not 8 digits is refused with `400 VALIDATION_ERROR`.
- Worth doing in the app as well: build each insert from the columns the table has and skip a key it does not know, so one unexpected key can never stop the sync.

No SQL changes with this entry.

### 29 Dec 2026: live signal: the server tells an open app to sync (Socket.IO)

**New, and nothing existing changes.** While the app is open, the server can now tell it that something changed, so the app syncs straight away instead of waiting for the next open or a pull-to-refresh. Example: an IEC asks for an extra pickup, and the Pickup Supervisor's open app shows the request a few seconds later, untouched. The server sends only a **signal**, never data: the app answers with the same `GET /bootstrap?since=<cursor>` it already makes. **No new table, no new column, no SQL statement changes, and no API answer changes.**

**When it works:** now. It is switched on on production (`https://api.eco-vision.in`) since 29 Dec 2026. The code in section 3 was run exactly as written, with `socket_io_client` 3.1.6, against the server: a refused token, connecting, a signal after a change, a quiet minute without a drop, reconnecting by itself after the server restarts, and the end of a session all behave as described here. An app build without this code works as it does today.

**1. The package**

```yaml
dependencies:
  socket_io_client: ^3.1.6
```

It must be **3.x**. The server runs Socket.IO 4.8; version 2.x of the Dart package speaks only to older servers and would never connect.

**2. The connection**

| | |
|---|---|
| Server address | The API's origin only: `https://api.eco-vision.in`. **Do not add `/api/v1/mobile` to it.** Socket.IO reads a path in the address as a "namespace", and the server refuses it. |
| Path | `/api/v1/mobile/live/`, given with `setPath` |
| Transport | WebSocket only: `setTransports(['websocket'])`. The server refuses anything else. |
| Sign-in | The access token the app already holds (from `verify-otp` or `verify-email-code`), in Socket.IO's `auth`: `{'token': accessToken}`. Not in a header and not in the address. |
| The app sends | Nothing, ever. The server listens for no events. |
| How many | One connection for the whole app, whichever role is on screen. |

**3. Code**

```dart
import 'package:socket_io_client/socket_io_client.dart' as io;

io.Socket? _live;

/// Call after sign-in and whenever the app comes back to the foreground.
void connectLive(String accessToken) {
  disconnectLive();

  final socket = io.io(
    'https://api.eco-vision.in', // the origin only, no path here
    io.OptionBuilder()
        .setPath('/api/v1/mobile/live/')
        .setTransports(['websocket'])
        .setAuth({'token': accessToken})
        .disableAutoConnect()
        .enableForceNew() // a new sign-in must never reuse the old connection and its token
        .enableReconnection()
        .setReconnectionDelay(1000) // first retry after 1 second
        .setReconnectionDelayMax(30000) // growing to 30 seconds at most
        .build(),
  );

  // Connected, the first time and after every reconnect: pick up what was missed.
  socket.onConnect((_) => bootstrapIfIdle());

  // Something changed on the server.
  socket.on('sync', (_) => bootstrapIfIdle());

  // The server is ending this session; it disconnects right after.
  socket.on('session_ended', (data) {
    final code = (data is Map) ? data['code'] : null;
    disconnectLive();
    if (code is String) handleSessionCode(code, data['message']);
  });

  // Refused by the server, or the network failed.
  socket.onConnectError((err) {
    // Refused: err is a Map like
    //   {message: ..., data: {code: TOKEN_REVOKED, message: ...}}
    // A network failure gives something else (a string or an exception, no data.code):
    // leave that alone, the library retries by itself.
    final data = (err is Map) ? err['data'] : null;
    if (data is Map && data['code'] is String) {
      disconnectLive();
      handleSessionCode(data['code'], data['message']);
    }
  });

  socket.connect();
  _live = socket;
}

/// Call when the app goes to the background and at sign-out.
void disconnectLive() {
  _live?.dispose(); // dispose, not close: it also removes the listeners
  _live = null;
}
```

`bootstrapIfIdle()` and `handleSessionCode()` are the app's own; sections 5 and 6 say what they do.

**4. What the server sends**

| Event | Data | What the app does |
|---|---|---|
| `sync` | `{ "reason": "RECORDS", "at": "2026-12-29T10:15:02.000Z" }` | Calls `bootstrapIfIdle()`. Shows nothing and stores nothing from the event. `reason` is `RECORDS`, `NOTIFICATION`, `REFERENCE` or `SCOPE`; **do the same for all four**, it is there for your logs only. |
| `session_ended` | `{ "code": "TOKEN_REVOKED", "message": "…" }` | The person's session is over (the token ran out, the office signed them out everywhere, switched them off, or took them off their only centre). Handle `code` as in section 6. The server disconnects right after, and the library does **not** reconnect by itself after this. |

Ignore any other event name; more may be added later.

**5. When to connect, when to disconnect, and `bootstrapIfIdle()`**

| Moment | Do |
|---|---|
| Signed in (after `verify-otp` or `verify-email-code` succeeds, or the app opens with a stored session) | `connectLive(accessToken)` |
| The app goes to the background (`AppLifecycleState.paused`) | `disconnectLive()` |
| The app comes back to the foreground (`AppLifecycleState.resumed`) and is signed in | `connectLive(accessToken)` |
| Sign-out | `disconnectLive()` |
| The phone is offline | Nothing. The library retries on its own (after 1 second, growing to 30) and connects when the network is back. |

`bootstrapIfIdle()` is the sync the app already runs on opening and on pull-to-refresh, with the rule it already follows:

1. Send the outbox first, so the app's own writes are on the server before it asks what changed.
2. Call `GET /bootstrap?since=<cursor>`, apply the answer, and repeat while `hasMore` is `true`.
3. **Never run two at once.** If a sync is already running when a signal (or any other trigger) arrives, set a flag and run once more when the running one finishes. Ten signals during one sync still mean one more sync, not ten.

Opening the app and connecting will both ask for a sync at almost the same moment; with rule 3 that is one sync, or two small ones.

**6. A refused connection and the end of a session**

The codes are the ones the API itself answers with, so the app already knows what each means:

| `code` | Means | Do |
|---|---|---|
| `MISSING_TOKEN`, `TOKEN_INVALID`, `TOKEN_EXPIRED`, `TOKEN_REVOKED` | As a `401` from the API: the session is over | Go to login. Keep SQLite and the outbox; the outbox sends after the next sign-in. |
| `ACCOUNT_SUSPENDED` | As the `403` from the API: the account is suspended, or phone app access is switched off | What the app does for that `403` today. |
| `NO_CENTER_ASSIGNED`, `NO_WAREHOUSE_ASSIGNED`, `FORBIDDEN` | As the same code from `/bootstrap`: the person is not set up to use the app | What the app does for that answer from `/bootstrap` today. |

**The short way:** `handleSessionCode()` may simply stop the socket and run one `/bootstrap`. The API answers that call with the same code, and the handling the app already has takes over. Then there is nothing new to map.

After a refusal or a `session_ended` the socket stays closed. Connect again only after the next successful sign-in, with the new token. This holds for `ACCOUNT_SUSPENDED` too (made clearer 30 Dec 2026): the app shows the server's `message` and goes to the sign-in screen, so the person no longer counts as signed in for the table in section 5, and coming back to the foreground must not connect again. When the office switches the access back on, the person signs in again and the connection starts with that sign-in; no restart of the app is needed.

**7. Who is told about what**

So you know what to expect while testing. The signal goes out about **2 seconds** after the change, and one connection gets at most **one signal every 5 seconds**: several changes in a row arrive as one.

| What changed on the server | Whose open app gets `sync` |
|---|---|
| A record at a collection centre: a collection, an expense, a cash request, a category request, the wallet, a transfer, a task, a request, stock, a day close | Everyone placed at that centre |
| Outbound work: pickup points, leads, pickups, routes, trips, flags, trip issues, the supervisor's cash, payments to pickup points, requests | Everyone in the company with an outbound role (IEC, Pickup Supervisor, Driver, Warehouse Incharge, the customer's login) |
| Reference data: materials, prices, settings, ragpickers and MRF people, vehicles, who works where | Everyone in the company |
| A notification | The person it is for |
| A person's phone access, sign-out everywhere, or what they collect | That person (or `session_ended`) |
| A role or its phone menu | Everyone |

The person who made the change gets the signal too; their next `/bootstrap` is small. A signal can also arrive for something the person may not see; then `/bootstrap` simply answers with nothing new.

**8. Rules**

- **The signal is only a hint.** Keep every sync the app does today: on opening, on coming back from the background, when the network returns, after the outbox empties, on pull-to-refresh. If the socket never connects, nothing breaks.
- Show nothing to the user when a signal arrives: no toast, no spinner. The screens change because SQLite changed.
- Never send anything over the socket.
- Do not log the access token.
- One person can hold up to 5 connections (5 phones); a 6th closes the oldest.

**9. How to test**

1. Sign in as a Pickup Supervisor and leave the app open on Approval requests.
2. From a second phone signed in as an IEC of the same company, ask for an extra pickup at one of that supervisor's pickup points (or change something in the admin panel: a route, a trip, a pickup point).
3. Without touching the first phone, within about 3 seconds its log shows one `GET /bootstrap` and the new request appears on screen.
4. In the panel switch that person's "Phone app" access off: the open app gets `session_ended` with `ACCOUNT_SUSPENDED` and behaves as it does on that `403`.
5. Put the app in the background: the connection closes. Bring it back: it connects again and syncs once.

### 25 Dec 2026: extra pickup requests: where the Pickup Supervisor sees them (correction)

**A correction to this documentation; the server does not change.** When a customer (or an IEC) asks for an extra pickup, it reaches the Pickup Supervisor's phone in `due_pickups` with `status` = `'REQUESTED'`. The place for it is **Approval requests › To approve**, beside the other requests. It does **not** appear under Unassigned › Extra pickups: that tab holds only pickups already accepted. The two docs said different things about the drawer's "Extra pickup requests": it opens **Approval requests on To approve**.

| Where the pickup is | When | `due_pickups` |
| --- | --- | --- |
| **Approval requests › To approve** (also Home's Approvals count, and the drawer's "Extra pickup requests") | The customer or the IEC asked; you have not answered | `status` = `'REQUESTED'` |
| **Approval requests › Done** | You accepted or declined it | `decided_at` is set |
| Its trip | Accepted, and its pickup point is on a route: the server puts it on that day's trip | `trip_id` is set |
| **Unassigned › Extra pickups** | Accepted (or added by you), on no trip, for today or tomorrow | `status` = `'DUE'`, `trip_id` NULL |
| **Flags** ("Unassigned extra pickup") | Accepted, for a later day, and its pickup point is on no route. It joins the Extra pickups tab the day before | a `supervisor_flags` row, `UNASSIGNED_EXTRA` |

What changes on the Approval requests screen:

- The list now carries what an extra pickup's card shows: who asked, the day (`from_date`), the time window ("Any time" when NULL), the expected kg and the note. When the customer asked, `raised_by_name` is the pickup point's name.
- **Done** no longer lists the extra pickups the supervisor added themselves.
- `day_passed` = 1: the day went by before anyone answered. Show "The day has passed" and offer only Decline (accepting answers `409 DATE_PASSED`).
- An accepted extra pickup whose pickup point is on no route opens "Assign source to a route", as before.

No table changes, and nothing changes in how `/bootstrap` is saved: requests already on the phone show as soon as the screen reads them. `:me` is `me.user.id`; `:today` and `:tomorrow` are IST days.

```sql
-- Home, Approvals: everything waiting for you, extra pickups included
SELECT
  (SELECT COUNT(*) FROM outbound_requests WHERE assignee_id = :me AND send_to = 'SUPERVISOR' AND status = 'WAITING')
  + (SELECT COUNT(*) FROM due_pickups WHERE pickup_supervisor_id = :me AND status = 'REQUESTED') AS approvals;

-- To approve and Done, in one list. :tab = 'TO_APPROVE' | 'DONE'
SELECT * FROM (
  SELECT 'REQUEST' AS what, r.id, r.kind, r.reason, r.source_id, r.source_name, r.trip_number, r.details,
    r.proposed, r.proposed_summary, r.photo_url, r.due_pickup_id, r.from_date, r.to_date,
    NULL AS window_start, NULL AS window_end, NULL AS expected_qty_kg,
    r.raised_by_name, r.raised_as, r.raised_at AS sent_at, r.status, r.reply, r.decided_at,
    0 AS day_passed, r.sync_state
  FROM outbound_requests r
  WHERE r.assignee_id = :me AND r.send_to = 'SUPERVISOR' AND (:tab = 'TO_APPROVE') = (r.status = 'WAITING')
  UNION ALL
  SELECT 'EXTRA_PICKUP', p.id, 'EXTRA_PICKUP', NULL, p.source_id, p.source_name, NULL, p.note,
    NULL, NULL, NULL, NULL, p.due_date, NULL,
    p.window_start, p.window_end, p.expected_qty_kg,
    p.requested_by_name, NULL, p.updated_at,
    CASE p.status WHEN 'REQUESTED' THEN 'WAITING' WHEN 'DECLINED' THEN 'DECLINED' ELSE 'APPROVED' END,
    p.decline_reason, p.decided_at,
    p.due_date < :today, p.sync_state
  FROM due_pickups p
  WHERE p.pickup_supervisor_id = :me AND p.origin = 'EXTRA'
    AND CASE :tab WHEN 'TO_APPROVE' THEN p.status = 'REQUESTED'
                  ELSE p.status <> 'REQUESTED' AND p.decided_at IS NOT NULL END   -- not the ones you added yourself
)
ORDER BY COALESCE(decided_at, sent_at) DESC;

-- Only the extra pickups waiting for you, by day
SELECT p.id, p.source_id, p.source_name, p.due_date, p.window_start, p.window_end,
       p.expected_qty_kg, p.note, p.requested_by_name, p.due_date < :today AS day_passed, p.sync_state
FROM due_pickups p
WHERE p.pickup_supervisor_id = :me AND p.status = 'REQUESTED'
ORDER BY p.due_date, p.window_start;

-- Accept
BEGIN;
UPDATE due_pickups SET status = 'DUE', decided_at = :now, sync_state = 'pending', updated_at = :now
WHERE id = :id AND status = 'REQUESTED';
INSERT INTO outbox (method, path, body, entity, entity_id, kind, refs, status, created_at)
VALUES ('POST', '/due-pickups/' || :id || '/accept', '{}', 'due_pickups', :id, 'accept', '[]', 'queued', :now);
COMMIT;

-- Decline. body_json: {"reason"}, 3 to 500 characters; the one who asked sees it
BEGIN;
UPDATE due_pickups SET status = 'DECLINED', decline_reason = :reason, decided_at = :now, sync_state = 'pending',
  updated_at = :now
WHERE id = :id AND status = 'REQUESTED';
INSERT INTO outbox (method, path, body, entity, entity_id, kind, refs, status, created_at)
VALUES ('POST', '/due-pickups/' || :id || '/decline', :body_json, 'due_pickups', :id, 'decline', '[]', 'queued', :now);
COMMIT;
-- 409 DATE_PASSED (accept after the day): decline it. 409 WRONG_STATE: already answered. Drop the write and sync.

-- Accepted (or added by you), due today or tomorrow, on no trip
SELECT p.id, p.source_id, p.source_name, p.due_date, p.window_start, p.window_end, p.origin
FROM due_pickups p
WHERE p.pickup_supervisor_id = :me AND p.status = 'DUE' AND p.trip_id IS NULL
  AND p.due_date IN (:today, :tomorrow)
ORDER BY p.due_date, p.window_start IS NULL, p.window_start, p.source_name;
```

**On the customer's phone** the same request is a `source_pickups` row (`state` = `'REQUESTED'`), under Upcoming and in My requests. When its day goes by unanswered, show **"Not answered"** instead of "Waiting":

```sql
-- Extra pickups waiting or declined, for the same list (an accepted one shows under Upcoming).
-- words = 'Not answered' once the day has gone by.
SELECT p.id, p.due_date, p.window_start, p.window_end, p.expected_qty_kg, p.note, p.decline_reason, p.state,
  CASE WHEN p.state = 'REQUESTED' AND p.due_date < :today THEN 'Not answered'
       WHEN p.state = 'REQUESTED' THEN 'Waiting' ELSE 'Declined' END AS words,
  p.sync_state, p.updated_at
FROM source_pickups p WHERE p.origin = 'EXTRA' AND p.state IN ('REQUESTED', 'DECLINED')
ORDER BY p.updated_at DESC;

-- The Past tab: everything before today, and today's once recorded or called off, newest first.
-- "words" is set for a day that went by: a requested one nobody answered, a scheduled one nobody recorded.
SELECT p.*, (SELECT COUNT(*) FROM source_pickup_items i WHERE i.pickup_id = p.id) AS item_count,
  CASE WHEN p.due_date < :today AND p.state = 'REQUESTED' THEN 'Not answered'
       WHEN p.due_date < :today AND p.state = 'SCHEDULED' THEN 'Not collected' END AS words
FROM source_pickups p
WHERE p.due_date < :today OR p.state NOT IN ('SCHEDULED', 'REQUESTED')
ORDER BY p.due_date DESC, p.window_start DESC;
```

### 25 Dec 2026: the IEC, the customer and the Pickup Supervisor: corrections after a full check

We ran every flow of these three roles against the server with new users and compared each step with these docs. Below is what was wrong or missing here. **Steps 1 to 4 need no server release.** Step 5 needs the next one.

**1. IEC: a lead a customer recommended (please check your code).** The main text saved `source_leads` without `recommended_by_source_id` and `recommended_by_name`, so the Inbox's **Recommendations** tab stays empty. Use this statement for every `source_leads` row in `upserts`:

```sql
-- source_leads: per row in upserts
INSERT INTO source_leads (id, name, category_id, contact_name, contact_phone, contact_role, lat, lng, address,
  area_id, notes, photo_urls, status, next_follow_up_on, converted_source_id, recommended_by_source_id,
  recommended_by_name, created_at, updated_at, sync_state)
VALUES (:id, :name, :category_id, :contact_name, :contact_phone, :contact_role, :lat, :lng, :address,
  :area_id, :notes, :photo_urls, :status, :next_follow_up_on, :converted_source_id, :recommended_by_source_id,
  :recommended_by_name, :created_at, :updated_at, 'synced')
ON CONFLICT (id) DO UPDATE SET
  name = excluded.name, category_id = excluded.category_id, contact_name = excluded.contact_name,
  contact_phone = excluded.contact_phone, contact_role = excluded.contact_role,
  lat = excluded.lat, lng = excluded.lng,
  address = excluded.address, area_id = excluded.area_id, notes = excluded.notes,
  photo_urls = excluded.photo_urls, status = excluded.status,
  next_follow_up_on = excluded.next_follow_up_on, converted_source_id = excluded.converted_source_id,
  recommended_by_source_id = excluded.recommended_by_source_id,
  recommended_by_name = excluded.recommended_by_name,
  created_at = excluded.created_at, updated_at = excluded.updated_at, sync_state = 'synced'
WHERE source_leads.sync_state = 'synced';
```

Editing a lead on the phone also wiped those two columns, and `converted_source_id`, until the next sync. The lead's save is now:

```sql
BEGIN;
INSERT INTO source_leads (id, name, category_id, contact_name, contact_phone, contact_role, lat, lng,
  address, area_id, notes, photo_urls, status, next_follow_up_on, created_at, updated_at, sync_state)
VALUES (:id, :name, :category_id, :contact_name, :contact_phone, :contact_role, :lat, :lng,
  :address, :area_id, :notes, :photo_urls, :status, :next_follow_up_on, :now, :now, 'pending')
ON CONFLICT (id) DO UPDATE SET      -- an edit: keeps who recommended it, the pickup point it became and its first date
  name = excluded.name, category_id = excluded.category_id, contact_name = excluded.contact_name,
  contact_phone = excluded.contact_phone, contact_role = excluded.contact_role,
  lat = excluded.lat, lng = excluded.lng, address = excluded.address, area_id = excluded.area_id,
  notes = excluded.notes, photo_urls = excluded.photo_urls, status = excluded.status,
  next_follow_up_on = excluded.next_follow_up_on, updated_at = excluded.updated_at, sync_state = 'pending';
UPDATE outbox SET body = :body_json
 WHERE entity = 'source_leads' AND entity_id = :id AND kind = 'lead_save' AND status = 'queued';
INSERT INTO outbox (method, path, body, entity, entity_id, kind, refs, status, created_at)
SELECT 'PUT', '/source-leads/' || :id, :body_json, 'source_leads', :id, 'lead_save', '[]', 'queued', :now
WHERE changes() = 0;
COMMIT;
```

A lead already saved without the two columns gets them the next time the server sends it, or at once with a full download (drop the saved cursor). To see which leads the phone knows as recommended:

```sql
SELECT id, name, recommended_by_name, status FROM source_leads WHERE recommended_by_source_id IS NOT NULL;
```

**2. The customer (role key `SOURCE`) is now in the main text**, not only in the changelog: its menu, what it downloads, its three tables, its sync statements, its writes and its screens. If you built it from the 4 Dec 2026 entries, there is nothing to change. The Scope reset must also empty its tables:

```sql
DELETE FROM source_profile;
DELETE FROM source_pickup_items;
DELETE FROM source_pickups;
```

**3. Rules that were missing**

| Call | What was missing |
| --- | --- |
| `POST /outbound-requests/{id}/decide` | The **IEC** uses it too, for what is sent to them. `decision` is `APPROVE`, `DECLINE` or `ANSWER`: a complaint takes only `ANSWER`, everything else only the other two (`422 NOT_FOR_KIND`). `reply` is required to decline and to answer. Also refused: `409 DATE_PASSED` (the new schedule's first day has gone: decline it), `409 AREA_INACTIVE`, `409 SOURCE_ENDED` |
| `PUT /outbound-requests/{id}` from a customer | `reason`, `schedule`, `pickupPoint`, `duePickupId`, `photoUrl`, and `sendTo` for a complaint. `details` may be left out when there is a `reason` on a schedule change or a pause, and on a pickup point change |
| `POST /outbound-requests/{id}/escalate` | The **customer** may use it too, after 3 follow-ups: it goes to its city's Collection Head |
| `PUT /source-leads/{id}` | `PIN_INCOMPLETE`: `lat` without `lng`, or the other way round |

Notifications: `LEAD_RECOMMENDED` was missing ("New lead from a customer", to the IEC, opens `eerl://source-leads/<id>`). `PICKUP_REQUEST_DECIDED` goes to whoever asked, the customer or the IEC. A complaint arrives as "New complaint" and its answer as "Complaint answered", with the types `OUTBOUND_REQUEST_RAISED` and `OUTBOUND_REQUEST_DECIDED`.

**4. An approved schedule change starts on its start date.** Until that day the customer's `me.source.schedule` (`source_profile.schedule_summary`) still reads the old schedule. In between, show the approved request's words with its date:

```sql
SELECT proposed_summary, from_date FROM outbound_requests
WHERE raised_by_id = :me AND kind = 'SCHEDULE_CHANGE' AND status = 'APPROVED' AND from_date > :today
ORDER BY from_date LIMIT 1;
```

**5. After the next server release: a request escalated past you leaves your phone.** When the customer or an IEC escalates a request, the supervisor or IEC who had it can no longer answer it (`404`). Today the row stays on their phone as Waiting. From the next release their `me.scopeKey` changes, so the app does its usual Scope reset and downloads again without it. There is nothing to build if the Scope reset works. If an answer was still queued, it comes back `404`: drop it and sync.

### 25 Dec 2026: the IEC's Inbox: show what the customer sends (correction)

**A correction to this documentation; the server does not change.** The Offline Data Guide said the server sends nothing for the IEC's Inbox (IEC-M05) and that its tabs show their empty states. That stopped being true on 4 Dec 2026: a customer's schedule change, pause, pickup point change or complaint reaches the IEC's phone in `outbound_requests` with `send_to` = `'IEC'` and `assignee_id` = the IEC's user id. If the Inbox was built as an empty screen, connect it now.

**Nothing changes in the tables or in how `/bootstrap` is saved.** The columns it reads (`reason`, `photo_url` and `proposed_summary` on `outbound_requests`; `recommended_by_source_id` and `recommended_by_name` on `source_leads`) were added in the 4 Dec 2026 entry, and rows already on the phone show up as soon as the screen reads them.

| Tab (Figma: IEC-M05 Inbox) | What it lists | Buttons |
| --- | --- | --- |
| To approve | Waiting schedule changes, pauses and pickup point changes (person, address, pin, area) | Approve, Decline (a reply is required) |
| Complaints | Waiting complaints | Answer (a reply is required) |
| Recommendations | Leads a customer suggested, until the first visit | Opens the lead |
| Done | What was approved, declined or answered | None |
| Escalations | Nothing arrives for it yet | Its empty state |

`:me` is the signed-in user's id (`me.user.id`). An **extra pickup** the customer asks for does not come here: it goes to the Pickup Supervisor's Approval requests.

```sql
-- Home: the Inbox card's number (everything waiting for this IEC)
SELECT COUNT(*) AS approvals
FROM outbound_requests
WHERE assignee_id = :me AND send_to = 'IEC' AND status = 'WAITING';

-- The number on each tab
SELECT
  (SELECT COUNT(*) FROM outbound_requests
    WHERE assignee_id = :me AND send_to = 'IEC' AND status = 'WAITING' AND kind <> 'COMPLAINT') AS to_approve,
  (SELECT COUNT(*) FROM outbound_requests
    WHERE assignee_id = :me AND send_to = 'IEC' AND status = 'WAITING' AND kind = 'COMPLAINT')  AS complaints,
  (SELECT COUNT(*) FROM source_leads
    WHERE recommended_by_source_id IS NOT NULL AND status = 'NEW')                              AS recommendations,
  (SELECT COUNT(*) FROM outbound_requests
    WHERE assignee_id = :me AND send_to = 'IEC' AND status <> 'WAITING')                        AS done;

-- To approve, Complaints and Done. :tab = 'TO_APPROVE' | 'COMPLAINTS' | 'DONE'
SELECT r.id, r.kind, r.reason, r.source_id, r.source_name, r.details, r.proposed_summary, r.from_date, r.to_date,
  r.photo_url, r.due_pickup_id, r.raised_by_name, r.raised_by_phone, r.raised_at AS sent_at, r.follow_ups,
  r.status, r.reply, r.decided_at, r.sync_state
FROM outbound_requests r
WHERE r.assignee_id = :me AND r.send_to = 'IEC'
  AND CASE :tab
    WHEN 'TO_APPROVE' THEN r.status = 'WAITING' AND r.kind <> 'COMPLAINT'
    WHEN 'COMPLAINTS' THEN r.status = 'WAITING' AND r.kind = 'COMPLAINT'
    WHEN 'DONE'       THEN r.status <> 'WAITING'
  END
ORDER BY COALESCE(r.decided_at, r.raised_at) DESC;

-- Recommendations: businesses a customer suggested that nobody has visited yet. A card opens the lead.
SELECT id, name, contact_name, contact_phone, address, recommended_by_name, created_at
FROM source_leads
WHERE recommended_by_source_id IS NOT NULL AND status = 'NEW'
ORDER BY created_at DESC;

-- A request's screen, "Now": a schedule change
SELECT summary FROM pickup_schedules
WHERE source_id = :source_id AND effective_from <= :today
ORDER BY effective_from DESC LIMIT 1;

-- "Now": a pickup point change
SELECT contact_name, contact_role, contact_phone, contact_email, address, area_name, lat, lng
FROM outbound_sources WHERE id = :source_id;

-- A complaint's pickup, when due_pickup_id is set
SELECT due_date, window_start, window_end, status FROM due_pickups WHERE id = :due_pickup_id;

-- Approve, Decline, Answer. :status = 'APPROVED' | 'DECLINED' | 'ANSWERED'
BEGIN;
UPDATE outbound_requests SET status = :status, reply = :reply, decided_by_name = :my_name, decided_at = :now,
  sync_state = 'pending', updated_at = :now
WHERE id = :id;
INSERT INTO outbox (method, path, body, entity, entity_id, kind, refs, status, created_at)
VALUES ('POST', '/outbound-requests/' || :id || '/decide', :body_json, 'outbound_requests', :id, 'decide', '[]',
  'queued', :now);
COMMIT;
-- body: {"decision": "APPROVE" | "DECLINE" | "ANSWER", "reply"}. A reply is required to decline or answer.
-- A COMPLAINT takes only ANSWER; anything else APPROVE or DECLINE (else 422 NOT_FOR_KIND).
-- 409 DATE_PASSED: the new schedule's first day has gone; decline it. 409 AREA_INACTIVE, 409 SOURCE_ENDED: decline.
```

### 23 Dec 2026: labourers: an alternative number with whose it is

Many labourers have no phone of their own, or one that is often switched off: the number that reaches them is a son's or a wife's. A labourer (`warehouse_labour`) can now carry a second number and whose it is. Their own mobile was already optional and stays so. Drivers do not change (a driver's phone is their login). Only the Pickup Supervisor's phone is affected: the Drivers and labour screens and the Add labour popup in the route form.

**Order of release.** The server goes first. Until then do not send the new keys: the body of `PUT /warehouse-labour/{id}` is strict, so an older server refuses `altPhone` or `altPhoneRelation` with `400 VALIDATION_ERROR` (`UNRECOGNIZED_KEYS`). A phone that has not been updated keeps working against the new server: it sends neither key, and a labourer's alternative number is left as it is.

**Screens.** Figma page “Design - Outbound”, the row “Labourers: an alternative number with whose it is (client feedback 3 Dec 2026)” at the bottom of the page: the frames “Changed · PS-M05 Add New Labour”, “Changed · PS-M05 Edit Labour Information” and “Changed · PS-M05 Labour Information”. Each has a red note saying what changed; the original frames are untouched. The Add labour popup in the route form (PS-M04 Add New Labour) gets the same two fields under its Mobile Number and is not drawn again.

**Whose number: the codes and the words to show**

| Code | Show |
|---|---|
| `WIFE` | Wife |
| `HUSBAND` | Husband |
| `SON` | Son |
| `DAUGHTER` | Daughter |
| `FATHER` | Father |
| `MOTHER` | Mother |
| `BROTHER` | Brother |
| `SISTER` | Sister |
| `RELATIVE` | Other relative |
| `FRIEND` | Friend or neighbour |
| `OTHER` | Other |

The list is fixed in the app (it is not synced). Show the code as it is for one the app does not know.

**1. Local table: two new columns** (run once, in a schema migration)

```sql
ALTER TABLE warehouse_labour ADD COLUMN alt_phone TEXT;            -- the second number, as typed
ALTER TABLE warehouse_labour ADD COLUMN alt_phone_relation TEXT;   -- WIFE, SON, … ; null when there is no second number
```

The table after the change:

```sql
CREATE TABLE warehouse_labour (            -- loaders who ride on trips; not app users
  id                 TEXT PRIMARY KEY,
  number             TEXT,                        -- SCH-LAB-0001
  warehouse_id       TEXT NOT NULL REFERENCES warehouses (id),
  name               TEXT NOT NULL,
  phone              TEXT,                        -- their own mobile; may be null
  alt_phone          TEXT,                        -- a second number to reach them on (23 Dec 2026)
  alt_phone_relation TEXT,                        -- whose it is: WIFE, HUSBAND, SON, DAUGHTER, FATHER, MOTHER, BROTHER, SISTER, RELATIVE, FRIEND, OTHER
  id_number          TEXT,                        -- Aadhaar or Voter ID, as typed
  photo_url          TEXT,                        -- profile photo
  id_proof_url       TEXT,                        -- ID proof photo
  is_active          INTEGER NOT NULL DEFAULT 1   -- 0: deactivated; still listed
);
```

**2. Sync: `/bootstrap` sends the two columns on every `warehouse_labour` row** (both null for a labourer without a second number). The reference-table step becomes:

```sql
DELETE FROM warehouse_labour;
INSERT INTO warehouse_labour (id, number, warehouse_id, name, phone, alt_phone, alt_phone_relation, id_number, photo_url, id_proof_url, is_active)
VALUES (:id, :number, :warehouse_id, :name, :phone, :alt_phone, :alt_phone_relation, :id_number, :photo_url, :id_proof_url, :is_active);   -- per row
```

A row from the server:

```json
{ "id": "6f1c…", "number": "SCH-LAB-0005", "warehouse_id": "9b2e…", "name": "Ramesh Vasava",
  "phone": null, "alt_phone": "9876500011", "alt_phone_relation": "SON",
  "id_number": null, "photo_url": null, "id_proof_url": null, "is_active": true }
```

**3. The form (Add labour, Edit labour, and the Add labour popup in the route form).** Under Phone, two new fields:

- **Alternative number** (optional): a phone number, 10 to 15 digits, an optional leading +, spaces allowed; the same rule as Phone.
- **Whose number** (a list of the eleven choices above): shown as required once an alternative number is typed; cleared and hidden or disabled when the alternative number is empty.

Check before sending, so the server's refusals are rare: an alternative number needs "Whose number"; "Whose number" needs an alternative number; the alternative number is not the labourer's own phone (compare the last 10 digits of each).

**4. What to send.** `PUT /warehouse-labour/{id}` (online only, as before) takes two more optional keys:

```json
{ "warehouseId": "9b2e…", "name": "Ramesh Vasava", "phone": "9876500010",
  "altPhone": "9876500011", "altPhoneRelation": "SON",
  "idNumber": "1234 5678 9012", "photoUrl": "https://…", "idProofUrl": "https://…" }
```

How each of `phone`, `altPhone` and `altPhoneRelation` is read:

| You send | The server |
|---|---|
| The key left out, or `null` | Keeps what is saved (as for every optional key) |
| A value | Saves it |
| `""` (an empty string), on `phone` or `altPhone` | **Removes it.** These are the only two keys that can be emptied this way. Removing `altPhone` removes the relationship with it, so send just `"altPhone": ""` |

So on Edit: send `altPhone` and `altPhoneRelation` when the person has them; when the user clears the alternative number send `"altPhone": ""`; when the user clears the labourer's own phone send `"phone": ""`.

**5. The answer** is the labourer with the two new keys, and the table comes back whole on the next `/bootstrap` as before:

```json
{ "data": { "id": "6f1c…", "number": "SCH-LAB-0005", "warehouseId": "9b2e…", "name": "Ramesh Vasava",
    "phone": "9876500010", "altPhone": "9876500011", "altPhoneRelation": "SON",
    "idNumber": "1234 5678 9012", "photoUrl": "https://…", "idProofUrl": "https://…", "isActive": true },
  "meta": { "dataVersion": 412 } }
```

New refusals, each with `error.details[0].field` naming the field to mark; show `error.message` as it is:

| Answer | Field | When | Message |
|---|---|---|---|
| `422 RELATION_NEEDED` | `altPhoneRelation` | An alternative number without whose it is | "Say whose the alternative number is (son, wife…)." |
| `422 NUMBER_NEEDED` | `altPhone` | Whose number without an alternative number | "Enter the alternative number, or leave "whose number" empty too." |
| `422 SAME_AS_MOBILE` | `altPhone` (or `phone`, when only the phone was sent) | The alternative number is the labourer's own phone | "The alternative number is the same as their mobile. Enter a different one." |
| `400 VALIDATION_ERROR` | `altPhone` / `altPhoneRelation` | Not a phone number; not one of the eleven codes | as sent |

**6. Showing it.** Wherever a labourer's phone shows (the directory row, Labour Information, the labourer pickers of the route form and Change driver or labour), show the alternative number under it with whose it is, e.g. "98765 00011 · Son". In the lists, a labourer with no phone of their own shows the alternative number in the phone's place. On Labour Information the two are separate rows: Mobile number shows a dash when there is none, and the Alternative number row is hidden when there is none. Both numbers can be tapped to call.

Drivers & Labour directory, the Labour tab:

```sql
SELECT l.id, l.number, l.name, l.phone, l.alt_phone, l.alt_phone_relation, l.is_active,
  l.id_number, l.photo_url, l.id_proof_url, l.warehouse_id,
  w.name AS warehouse_name
FROM warehouse_labour l JOIN warehouses w ON w.id = l.warehouse_id
WHERE (:filter = 'ALL' OR l.is_active = (:filter = 'ACTIVE'))
ORDER BY l.is_active DESC, l.name;
```

The route form's labourer list (Add a new route, Step 2):

```sql
SELECT id, number, name, phone, alt_phone, alt_phone_relation, id_number, photo_url, id_proof_url
FROM warehouse_labour
WHERE warehouse_id = :warehouse_id AND is_active = 1
ORDER BY name;
```

Change driver or labour (a trip's labourers free in that shift):

```sql
SELECT l.id, l.name, l.phone, l.alt_phone, l.alt_phone_relation
FROM pickup_trips t
JOIN warehouse_labour l ON l.warehouse_id = t.warehouse_id AND l.is_active = 1
WHERE t.id = :trip_id
  AND l.id NOT IN (SELECT o.labour_id FROM pickup_trips o
                   WHERE o.trip_date = t.trip_date AND o.shift_id = t.shift_id
                     AND o.status <> 'CANCELLED' AND o.id <> t.id AND o.labour_id IS NOT NULL)
ORDER BY l.name;
```

**7. Validation rules for `PUT /warehouse-labour/{id}`, in full**

| Field | Required | Rule |
|---|---|---|
| `warehouseId` | Yes | On add, the warehouse picked, or the route's; on edit, the person's own: a labourer stays at the warehouse they were added to (`422 OTHER_WAREHOUSE`; `WAREHOUSE_CODE_MISSING`) |
| `name` | Yes | Text, 1–255; not a name already at that warehouse (`409 DUPLICATE_NAME`) |
| `phone` | No | Phone. `""` removes it |
| `altPhone` | No | Phone; needs `altPhoneRelation` (`422 RELATION_NEEDED`); not the same as `phone`, last 10 digits compared (`422 SAME_AS_MOBILE`). `""` removes it and the relationship |
| `altPhoneRelation` | With `altPhone` | One of `WIFE`, `HUSBAND`, `SON`, `DAUGHTER`, `FATHER`, `MOTHER`, `BROTHER`, `SISTER`, `RELATIVE`, `FRIEND`, `OTHER`; only with an alternative number (`422 NUMBER_NEEDED`) |
| `idNumber` | No | Text, 1–100: Aadhaar or Voter ID |
| `photoUrl`, `idProofUrl` | No | Your `WAREHOUSE_PERSON` uploads (`INVALID_PHOTO`) |

**Unchanged:** drivers (`warehouse_drivers`, `PUT /warehouse-drivers/{id}`), a labourer's deactivate and activate, every other table and call. Trips still carry the labourer by name only.

### 18 Dec 2026: sign-in: an unregistered or switched-off number or email is told so

Until now `POST /auth/send-otp` and `POST /auth/send-email-code` answered **every** number and email with `200`, registered or not, so someone on an unregistered number went to the code screen and waited for a code that never came. From this release the server says why it sends no code. This applies to every outbound role (IEC Executive, Pickup Supervisor, Driver, Warehouse Incharge) and the Source app. Nothing in SQLite changes.

**`send-otp` `{ phone }`:**

| Case | Answer | `error.code` | `error.message` (show as is) |
|---|---|---|---|
| Nobody has this number, or the login was deleted | `404` | `PHONE_NOT_REGISTERED` | "This number is not registered with Ecovision. Ask your supervisor or the Ecovision office to add you." |
| The login exists but is in no company yet | `404` | `PHONE_NOT_REGISTERED` | "This number is not set up with a company yet. Ask the Ecovision office." |
| The account is suspended | `403` | `ACCOUNT_SUSPENDED` | "Your account has been suspended." |
| Phone app access is switched off in the panel | `403` | `ACCOUNT_SUSPENDED`, with `details[0].code` `PHONE_ACCESS_OFF` | the server's sentence |

**`send-email-code` `{ email }` (Source logins only):**

| Case | Answer | `error.code` | `error.message` (show as is) |
|---|---|---|---|
| Nobody has this email, or it is a staff login's email (staff sign in by mobile) | `404` | `EMAIL_NOT_REGISTERED` | "This email is not registered for sign-in. Sign in with your mobile number, or ask your Ecovision contact." |
| The login is suspended or its phone app access is off | `403` | `ACCOUNT_SUSPENDED` (with `PHONE_ACCESS_OFF` for the second) | the server's sentence |
| The code was emailed | `200`, `supervisorName` null | — | "A sign-in code has been sent to your email. Check your inbox." (was "If this email is registered, …") |

The `403`s are exactly what `verify-otp` and `verify-email-code` already answer for those logins; they now come one step earlier.

**What the app does:** on a `404` or `403` from either call, stay on the number or email screen and show `error.message` as it comes; do not open the code screen. Unchanged: a `200` that names a person (show the `message`, with Call on `supervisorPhone`), `409 NO_OTP_RECIPIENT`, `429 RATE_LIMIT_EXCEEDED`, and everything the verify calls answer.

### 4 Dec 2026: the Source app: notifications

The Source login now gets its own notifications, as a push and as rows in the `notifications` table through `/bootstrap`, exactly like every other notification. No new endpoints, tables or columns. Every row the Source gets has `role` = `SOURCE` and `center_id` = NULL. A pickup point whose app access is switched off gets nothing. The push `data` carries `notificationId`, `type`, `deepLink`, `role` (`SOURCE`) and `centerId` (empty). Pick the icon from `type`, never from the wording.

| `type` | When | Example title / body | `deep_link` | Opens |
| --- | --- | --- | --- | --- |
| `SOURCE_PICKUP_ON_THE_WAY` | The trip carrying the pickup starts (once per pickup) | "Pickup on its way" / "Your pickup today (08:00–10:00) is on its way: van GJ05AB1234, driver Ramesh Patel." | `eerl://due-pickups/{id}` | The pickup record |
| `SOURCE_PICKUP_MOVED` | Moved to another day or time | "Pickup moved" / "Your pickup on Thu 22 Oct has moved to Sat 24 Oct, 11:00–13:00." | `eerl://due-pickups/{id}` | The pickup record |
| `SOURCE_PICKUP_SKIPPED` | Skipped by us, with the reasons | "Pickup skipped" / "We will not come for your pickup on Thu 22 Oct: no vehicle is available. Driver on leave." | `eerl://due-pickups/{id}` | The pickup record |
| `SOURCE_PICKUP_COLLECTED` | Recorded as collected (by the driver, or weighed at the warehouse gate) | "Pickup collected" / "Your pickup today was collected: 18.5 kg. This weight can still change until our warehouse approves it." | `eerl://due-pickups/{id}` | The pickup record |
| `SOURCE_WEIGHT_CORRECTED` | The kg changed after that | "Weight corrected" / "The weight of your pickup today was corrected to 20.5 kg (it was 18.5 kg)." | `eerl://due-pickups/{id}` | The pickup record |
| `SOURCE_MILESTONE` | The approved total passes 100, 250, 500 kg, 1, 2, 5, 10, 25, 50 or 100 tonnes (once each; several at once come as one, the highest) | "Milestone reached" / "You have now given 250 kg of waste for recycling. Thank you!" | `eerl://source-collection` | My collection, where the milestone card can be shared |
| `PICKUP_REQUEST_DECIDED` | The extra pickup it asked for is accepted or declined | "Extra pickup accepted" / "Your extra pickup on Thu 22 Oct is confirmed." · "Extra pickup declined" / "Your extra pickup on Thu 22 Oct was declined: The van is full that day." | `eerl://due-pickups/{id}` | The pickup record |
| `OUTBOUND_REQUEST_DECIDED` | Its request is approved or declined, or its complaint answered | "Request approved" / "Your request for a pause was approved: …" · "Complaint answered" / "Your complaint was answered: …" | `eerl://outbound-requests/{id}` | That request in My requests |

- In the Source app, `eerl://due-pickups/{id}` means the `source_pickups` row with that `id` (the same id as the server's pickup).
- After a notification arrives, sync, so the pickup's state, kg, van and driver are current before the screen opens. If the row is not on the phone (outside the history window), open Home.
- Android channels: `SOURCE_PICKUP_ON_THE_WAY`, `SOURCE_PICKUP_MOVED`, `SOURCE_PICKUP_SKIPPED`, `PICKUP_REQUEST_DECIDED` and `OUTBOUND_REQUEST_DECIDED` use `tasks_requests` (high priority); `SOURCE_PICKUP_COLLECTED`, `SOURCE_WEIGHT_CORRECTED` and `SOURCE_MILESTONE` use `approvals_money` (normal priority).
- A rented truck's trip is not started in the app, so its pickups get no "on its way"; they get "collected" when weighed at the gate. Nothing is sent for an undone skip, a 0 kg visit, or a cancellation by a pause or a warehouse holiday.

```sql
-- The Source's inbox, newest first
SELECT id, type, title, body, deep_link, created_at, read_at
FROM notifications
WHERE role = 'SOURCE'
ORDER BY created_at DESC;

-- The unread count for the bell
SELECT COUNT(*) AS unread FROM notifications WHERE role = 'SOURCE' AND read_at IS NULL;

-- Opening eerl://due-pickups/{id}: the pickup and its kg by item
SELECT id, source_id, origin, state, due_date, scheduled_for, window_start, window_end,
  moved_from, expected_qty_kg, note, decline_reason, skip_reasons, skip_note,
  cancel_reason, source_cancel_reason, source_cancel_note, vehicle_number,
  driver_name, driver_phone, collected_at, total_kg, weight_approved,
  zero_kg_reason, photo_urls, updated_at
FROM source_pickups
WHERE id = :id;

SELECT spi.item_id, i.name, spi.quantity, spi.unit
FROM source_pickup_items spi
LEFT JOIN items i ON i.id = spi.item_id
WHERE spi.pickup_id = :id
ORDER BY spi.sort_order;

-- Opening eerl://outbound-requests/{id}
SELECT * FROM outbound_requests WHERE id = :id;
```

### 4 Dec 2026: the Source app: what the customer asks

The Source (customer) can now ask for an extra pickup; a schedule change, a pause, or a change to its pickup point details (person, address, pin, area); send a complaint; report a mistake in a collected pickup; and recommend a business. Its asks appear in My requests with status, who has it, follow-ups and the reply. The **IEC Executive** now answers what is sent to them (`send_to` = `'IEC'`): they appear in the IEC's **Inbox** (Figma: IEC-M05 Inbox). The **Pickup Supervisor** gets the Source's complaints and mistake reports in the Approval requests list it already has. Works with the server release that carries it.

**1. Once: schema**

```sql
ALTER TABLE outbound_requests ADD COLUMN reason TEXT;            -- why / the complaint's type / the mistake (codes below)
ALTER TABLE outbound_requests ADD COLUMN photo_url TEXT;         -- a Source's photo with a complaint or mistake report
ALTER TABLE outbound_requests ADD COLUMN proposed_summary TEXT;  -- the proposed schedule or pickup point change in words: show as is
ALTER TABLE source_leads ADD COLUMN recommended_by_source_id TEXT;  -- a customer recommended it: its pickup point
ALTER TABLE source_leads ADD COLUMN recommended_by_name TEXT;       -- "Recommended by …"
ALTER TABLE source_pickups ADD COLUMN sync_state TEXT NOT NULL DEFAULT 'synced';  -- an extra pickup the Source asked for offline
```

New values:

| Column | New value | Meaning |
| --- | --- | --- |
| `outbound_requests.kind` | `COMPLAINT` | A complaint |
| `outbound_requests.raised_as` | `SOURCE` | Asked by the customer |
| `outbound_requests.send_to` | `IEC` | The IEC who looks after the pickup point answers |
| `outbound_requests.status` | `ANSWERED` | A complaint replied to |
| `outbound_requests.due_pickup_id` | (wider meaning) | Also the pickup a complaint or mistake report is about (a `source_pickups.id` on the Source's phone, a `due_pickups.id` on staff phones) |

`reason` codes and their words:

| Used with | Codes and words |
| --- | --- |
| `SCHEDULE_CHANGE`, `PAUSE_PICKUPS` | `BUSINESS_HOURS_CHANGED` "Business hours changed", `MORE_WASTE` "More waste", `LESS_WASTE` "Less waste", `CLOSED_OR_RENOVATION` "Closed or renovation", `FESTIVAL_OR_HOLIDAY` "Festival or holiday", `OTHER` "Other" |
| `COMPLAINT` | `MISSED_PICKUP` "Missed pickup", `STAFF_BEHAVIOUR` "Staff behaviour", `WRONG_WEIGHT` "Wrong weight", `FEEDBACK` "Feedback or suggestion", `OTHER` "Other" |
| A Source's `ENTRY_CORRECTION` | `WEIGHT` "Weight", `ITEM` "Item", `DATE_OR_TIME` "Date or time", `VEHICLE` "Vehicle", `OTHER` "Other" |

**2. Every `/bootstrap`, every outbound role: `outbound_requests` (replaces the earlier upsert)**

```sql
-- outbound_requests: per row in upserts
INSERT INTO outbound_requests (id, kind, raised_by_id, raised_by_name, raised_by_phone, raised_as, send_to,
  assignee_id, assignee_name, assignee_phone, source_id, source_name, route_id, route_name, trip_id, trip_number,
  entry_id, due_pickup_id, from_date, to_date, details, reason, photo_url, proposed, proposed_summary, previous,
  status, reply, decided_by_name, decided_at, applied_at, follow_ups, last_follow_up_at, escalated_at, raised_at,
  updated_at, sync_state)
VALUES (:id, :kind, :raised_by_id, :raised_by_name, :raised_by_phone, :raised_as, :send_to,
  :assignee_id, :assignee_name, :assignee_phone, :source_id, :source_name, :route_id, :route_name, :trip_id,
  :trip_number, :entry_id, :due_pickup_id, :from_date, :to_date, :details, :reason, :photo_url, :proposed,
  :proposed_summary, :previous, :status, :reply, :decided_by_name, :decided_at, :applied_at, :follow_ups,
  :last_follow_up_at, :escalated_at, :raised_at, :updated_at, 'synced')
ON CONFLICT (id) DO UPDATE SET
  kind = excluded.kind, raised_by_id = excluded.raised_by_id, raised_by_name = excluded.raised_by_name,
  raised_by_phone = excluded.raised_by_phone, raised_as = excluded.raised_as, send_to = excluded.send_to,
  assignee_id = excluded.assignee_id, assignee_name = excluded.assignee_name,
  assignee_phone = excluded.assignee_phone, source_id = excluded.source_id, source_name = excluded.source_name,
  route_id = excluded.route_id, route_name = excluded.route_name, trip_id = excluded.trip_id,
  trip_number = excluded.trip_number, entry_id = excluded.entry_id, due_pickup_id = excluded.due_pickup_id,
  from_date = excluded.from_date, to_date = excluded.to_date, details = excluded.details,
  reason = excluded.reason, photo_url = excluded.photo_url, proposed = excluded.proposed,
  proposed_summary = excluded.proposed_summary, previous = excluded.previous, status = excluded.status,
  reply = excluded.reply, decided_by_name = excluded.decided_by_name, decided_at = excluded.decided_at,
  applied_at = excluded.applied_at, follow_ups = excluded.follow_ups,
  last_follow_up_at = excluded.last_follow_up_at, escalated_at = excluded.escalated_at,
  raised_at = excluded.raised_at, updated_at = excluded.updated_at, sync_state = 'synced'
WHERE outbound_requests.sync_state = 'synced';

-- per id in deletes (a decided request that aged out of the history window)
DELETE FROM outbound_requests WHERE id = :id AND sync_state = 'synced';
```

**3. Every `/bootstrap`, IEC: `source_leads` (replaces the earlier upsert)**

```sql
-- source_leads: per row in upserts
INSERT INTO source_leads (id, name, category_id, contact_name, contact_phone, contact_role, lat, lng, address,
  area_id, notes, photo_urls, status, next_follow_up_on, converted_source_id, recommended_by_source_id,
  recommended_by_name, created_at, updated_at, sync_state)
VALUES (:id, :name, :category_id, :contact_name, :contact_phone, :contact_role, :lat, :lng, :address,
  :area_id, :notes, :photo_urls, :status, :next_follow_up_on, :converted_source_id, :recommended_by_source_id,
  :recommended_by_name, :created_at, :updated_at, 'synced')
ON CONFLICT (id) DO UPDATE SET
  name = excluded.name, category_id = excluded.category_id, contact_name = excluded.contact_name,
  contact_phone = excluded.contact_phone, contact_role = excluded.contact_role,
  lat = excluded.lat, lng = excluded.lng,
  address = excluded.address, area_id = excluded.area_id, notes = excluded.notes,
  photo_urls = excluded.photo_urls, status = excluded.status,
  next_follow_up_on = excluded.next_follow_up_on, converted_source_id = excluded.converted_source_id,
  recommended_by_source_id = excluded.recommended_by_source_id,
  recommended_by_name = excluded.recommended_by_name,
  created_at = excluded.created_at, updated_at = excluded.updated_at, sync_state = 'synced'
WHERE source_leads.sync_state = 'synced';
-- its visits: replace them, unless the lead is pending
DELETE FROM lead_visits WHERE lead_id = :lead_id
  AND (SELECT sync_state FROM source_leads WHERE id = :lead_id) = 'synced';
INSERT OR REPLACE INTO lead_visits (id, lead_id, visited_at, outcome, note, next_follow_up_on)
SELECT :id, :lead_id, :visited_at, :outcome, :note, :next_follow_up_on
WHERE (SELECT sync_state FROM source_leads WHERE id = :lead_id) = 'synced';

-- source_leads: per id in deletes (a closed lead aged out of the window)
DELETE FROM lead_visits WHERE lead_id = :id;
DELETE FROM source_leads WHERE id = :id AND sync_state = 'synced';
```

A lead with `recommended_by_name` shows "Recommended by {name}" in Leads and on the lead's page. It arrives as NEW and the IEC works it like any other lead. Its notification type is `LEAD_RECOMMENDED`.

**4. Every `/bootstrap`, Source: more reference tables (sent whole as `replace`)**

The Source now gets `cities`, `areas` and `source_categories` as well as `items`. On a Source's phone `pickup_supervisor_id` and `pickup_supervisor_name` are always NULL.

```sql
DELETE FROM cities;
INSERT INTO cities (id, name) VALUES (:id, :name);                                   -- per row

DELETE FROM areas;
INSERT INTO areas (id, city_id, name, pin_codes, pickup_supervisor_id, pickup_supervisor_name)
VALUES (:id, :city_id, :name, :pin_codes, :pickup_supervisor_id, :pickup_supervisor_name); -- per row

DELETE FROM source_categories;
INSERT INTO source_categories (id, name) VALUES (:id, :name);                        -- per row
```

The Source's sign-out reset is now:

```sql
DELETE FROM source_profile;
DELETE FROM source_pickup_items;
DELETE FROM source_pickups;
DELETE FROM outbound_requests;
DELETE FROM cities;
DELETE FROM areas;
DELETE FROM source_categories;
```

**5. Source writes**

**Extra pickup.** Show the card only when `source_profile.allows_extra = 1 AND source_profile.status = 'ACTIVE'`.

```sql
BEGIN;
INSERT INTO source_pickups (id, source_id, origin, state, due_date, scheduled_for, window_start, window_end,
  moved_from, expected_qty_kg, note, decline_reason, skip_reasons, skip_note, cancel_reason, source_cancel_reason,
  source_cancel_note, vehicle_number, driver_name, driver_phone, collected_at, total_kg, weight_approved,
  zero_kg_reason, photo_urls, updated_at, sync_state)
SELECT :id, p.id, 'EXTRA', 'REQUESTED', :date, :date, :window_start, :window_end,
  NULL, :expected_qty_kg, :note, NULL, '[]', NULL, NULL, NULL,
  NULL, NULL, NULL, NULL, NULL, NULL, 0,
  NULL, '[]', :now, 'pending'
FROM source_profile p;
INSERT INTO outbox (method, path, body, entity, entity_id, kind, refs, status, created_at)
VALUES ('PUT', '/due-pickups/' || :id, :body_json, 'source_pickups', :id, 'extra', '[]', 'queued', :now);
COMMIT;
-- body: {"sourceId": source_profile.id, "date" (today to 60 days ahead), "windowStart", "windowEnd" (both or
--   neither), "expectedQtyKg" (kg; Small / Medium / Large only fill it in), "note"}.
-- 2xx: the answer may carry "warning" (already a pickup that day): show it. Then:
UPDATE source_pickups SET sync_state = 'synced' WHERE id = :id;
-- (the next /bootstrap brings the server's row)
-- Refused: 409 EXTRA_NOT_ALLOWED, 409 SOURCE_PAUSED, 422 DATE_IN_PAST / TOO_FAR / WAREHOUSE_CLOSED / SOURCE_PAUSED
--   (field "date"). Park it and show the message:
UPDATE source_pickups SET sync_state = 'failed' WHERE id = :id;
-- Discard a failed one:
DELETE FROM source_pickups WHERE id = :id AND sync_state = 'failed';
```

**A photo** with a complaint or a mistake report needs the network: `POST /uploads {"purpose": "SOURCE_REQUEST", "contentType": "image/jpeg", "sizeBytes"}`, PUT the bytes, then the returned `fileUrl` goes in `:photo_url` and `photoUrl`.

**Ask (schedule change, pause, pickup point change, report a mistake, complaint).** `:send_to`: `'IEC'` for SCHEDULE\_CHANGE, PAUSE\_PICKUPS and PICKUP\_POINT\_CHANGE; `'SUPERVISOR'` for ENTRY\_CORRECTION; the one the customer picked (`'SUPERVISOR'` or `'IEC'`) for COMPLAINT. Until the server's row arrives the phone shows who has it from `source_profile`; if that person is NULL, show "our office" (the server sends it there). `:details_shown`: the note if any, else the reason's words (SCHEDULE\_CHANGE, PAUSE\_PICKUPS), else "Change the pickup point details" (PICKUP\_POINT\_CHANGE); the server stores the same text.

```sql
BEGIN;
INSERT INTO outbound_requests (id, kind, raised_by_id, raised_by_name, raised_by_phone, raised_as, send_to,
  assignee_id, assignee_name, assignee_phone, source_id, source_name, route_id, route_name, trip_id, trip_number,
  entry_id, due_pickup_id, from_date, to_date, details, reason, photo_url, proposed, proposed_summary, status,
  follow_ups, raised_at, updated_at, sync_state)
SELECT :id, :kind, :me, :my_name, :my_phone, 'SOURCE',
  CASE WHEN (CASE :send_to WHEN 'IEC' THEN p.iec_name ELSE p.supervisor_name END) IS NULL
       THEN 'COLLECTION_HEAD' ELSE :send_to END,
  NULL,
  CASE :send_to WHEN 'IEC' THEN p.iec_name ELSE p.supervisor_name END,
  CASE :send_to WHEN 'IEC' THEN p.iec_phone ELSE p.supervisor_phone END,
  p.id, p.name, NULL, NULL, NULL, NULL,
  NULL, :due_pickup_id, :from_date, :to_date, :details_shown, :reason, :photo_url, :proposed_json,
  :summary_made_on_phone, 'WAITING', 0, :now, :now, 'pending'
FROM source_profile p;
INSERT INTO outbox (method, path, body, entity, entity_id, kind, refs, status, created_at)
VALUES ('PUT', '/outbound-requests/' || :id, :body_json, 'outbound_requests', :id, 'outbound_request', '[]',
  'queued', :now);
COMMIT;
```

Bodies (every one carries `"kind"` and `"raisedAt"`; `"sourceId"` may be left out, it is always the Source's own):

| Kind | Body fields | Local `from_date` / `proposed` / `proposed_summary` |
| --- | --- | --- |
| SCHEDULE\_CHANGE | `"reason"` (required), `"details"` (optional note), `"schedule"`: the same object as the IEC's schedule change body (`pattern`, `intervalN`, `weekdays`, `exceptWeekdays`, `monthDays`, `nthWeekdays`, `slots`, `startsOn`, `endsOn`, `holidayRule`, `allowsExtra`) | `from_date` = startsOn; `proposed` = `{"schedule": …}`; `proposed_summary` = the phone's own summary of it |
| PAUSE\_PICKUPS | `"fromDate"` (today or later), `"toDate"` (left out: until resumed), `"reason"` (required), `"details"` (optional) | — |
| PICKUP\_POINT\_CHANGE | `"pickupPoint"`: `{"contactName", "contactRole", "contactPhone", "contactEmail", "address", "lat" + "lng", "areaId"}` (only what changes, at least one; `areaId` from `areas`), `"details"` (optional) | `proposed` = `{"pickupPoint": …}` |
| ENTRY\_CORRECTION | `"duePickupId"` (a COLLECTED `source_pickups.id`), `"reason"` (required), `"details"` (required: the right value and a note), `"correction"` (optional, the stop's figures: `{"lines": [{"itemId", "quantity"}]}` Sorted, or `{"totalKg"}` Mixed), `"photoUrl"` (optional) | — |
| COMPLAINT | `"sendTo"` (`"SUPERVISOR"` or `"IEC"`), `"reason"` (required), `"details"` (required), `"duePickupId"` (optional), `"photoUrl"` (optional) | — |

Errors: 422 REQUIRED (`reason`, `schedule`, `pickupPoint`, `sendTo` or `fromDate` missing), 422 INVALID\_SCHEDULE (details per `schedule.*` field), 422 UNKNOWN\_AREA, 422 DATE\_PASSED (a pause starting before today), 422 NOT\_YOUR\_PICKUP, 422 NOT\_CORRECTABLE (not collected), 409 ALREADY\_ASKED (a mistake in this pickup already reported), 422 INVALID\_PHOTO, 403 (a kind the Source may not ask). Park and discard a refused ask:

```sql
UPDATE outbound_requests SET sync_state = 'failed' WHERE id = :id;
DELETE FROM outbound_requests WHERE id = :id AND sync_state = 'failed';
```

**Follow up** (once an IST day, else 409 TOO\_SOON):

```sql
BEGIN;
UPDATE outbound_requests SET follow_ups = follow_ups + 1, last_follow_up_at = :now, sync_state = 'pending',
  updated_at = :now
WHERE id = :id AND status = 'WAITING';
INSERT INTO outbox (method, path, body, entity, entity_id, kind, refs, status, created_at)
VALUES ('POST', '/outbound-requests/' || :id || '/follow-up', '{}', 'outbound_requests', :id, 'follow_up', '[]',
  'queued', :now);
COMMIT;
```

**Escalate.** A Source's request or complaint to its supervisor or IEC, after 3 follow-ups, goes to the Collection Head of its city (409 NOT\_YET, 409 NOT\_ALLOWED):

```sql
BEGIN;
UPDATE outbound_requests SET send_to = 'COLLECTION_HEAD',
  assignee_id = (SELECT value FROM sync_meta WHERE key = 'outbound_collection_head_id'),
  assignee_name = (SELECT value FROM sync_meta WHERE key = 'outbound_collection_head_name'),
  escalated_at = :now, sync_state = 'pending', updated_at = :now
WHERE id = :id;
INSERT INTO outbox (method, path, body, entity, entity_id, kind, refs, status, created_at)
VALUES ('POST', '/outbound-requests/' || :id || '/escalate', :body_json, 'outbound_requests', :id, 'escalate',
  '[]', 'queued', :now);
COMMIT;
-- body: {"details"} (optional: what is still wrong)
```

**Recommend a business.** Online only, not kept on the phone: `PUT /source/recommendations/{id}` with an id the app made (a retry with the same id answers the saved one). Body: `{"name", "contactPhone", "areaId"}` required; `"contactName"`, `"categoryId"` (from `source_categories`), `"address"`, `"notes"` optional. Answer: `{id, name, contactName, contactPhone, area, category, address, notes, iec: {name, phone}, createdAt}`: show "{iec.name} from our team will contact them." Errors: 422 UNKNOWN\_AREA, 422 UNKNOWN\_CATEGORY, 409 NO\_IEC (show "Please call your Ecovision contact").

**6. Source screens**

```sql
-- My requests: requests and complaints, waiting first. Who has it: assignee_name, NULL = "our office".
SELECT r.*,
  CASE r.status WHEN 'WAITING' THEN 'Waiting' WHEN 'APPROVED' THEN 'Approved' WHEN 'DECLINED' THEN 'Declined'
    WHEN 'ANSWERED' THEN 'Answered' END AS status_words,
  (r.status = 'WAITING' AND r.sync_state = 'synced' AND (r.last_follow_up_at IS NULL OR
    date(r.last_follow_up_at, '+5 hours', '+30 minutes') < date('now', '+5 hours', '+30 minutes'))) AS can_follow_up,
  (r.status = 'WAITING' AND r.send_to IN ('SUPERVISOR', 'IEC') AND r.follow_ups >= 3) AS can_escalate
FROM outbound_requests r
WHERE r.raised_by_id = :me AND (:tab = 'ALL' OR r.status = :tab)
ORDER BY r.status = 'WAITING' DESC, r.raised_at DESC;

-- Extra pickups waiting or declined, for the same list (an accepted one shows under Upcoming)
SELECT p.id, p.due_date, p.window_start, p.window_end, p.expected_qty_kg, p.note, p.decline_reason, p.state,
  p.sync_state, p.updated_at
FROM source_pickups p WHERE p.origin = 'EXTRA' AND p.state IN ('REQUESTED', 'DECLINED')
ORDER BY p.updated_at DESC;

-- A pickup's record: its complaints and mistake reports, with their replies
SELECT id, kind, reason, details, status, reply, decided_by_name, raised_at
FROM outbound_requests WHERE due_pickup_id = :pickup_id ORDER BY raised_at DESC;

-- Report a mistake: only on state = 'COLLECTED', hidden while one is waiting
SELECT NOT EXISTS (SELECT 1 FROM outbound_requests WHERE due_pickup_id = :pickup_id AND kind = 'ENTRY_CORRECTION'
  AND raised_as = 'SOURCE' AND status = 'WAITING') AS can_report;

-- Area picker (pickup point change, Recommend a business)
SELECT a.id, a.name, c.name AS city_name, a.pin_codes FROM areas a JOIN cities c ON c.id = a.city_id
ORDER BY c.name, a.name;

-- Type of business
SELECT id, name FROM source_categories ORDER BY name;
```

- A schedule change, pause or pickup point change is with the IEC (`source_profile.iec_name`): "{name} from our team will check it and let you know. Until then, your pickups stay as they are."
- An approved one is already applied by the server: the next `/me` and `/bootstrap` bring the new schedule, the pause or the new details in `source_profile`, and the visits in `source_pickups`.
- An approved mistake report changes the pickup's kg only if the warehouse had not yet approved it; otherwise the supervisor's `reply` is the answer.

**7. The IEC Executive's phone (new): the Inbox, IEC-M05 (`send_to = 'IEC'`)**

```sql
-- the Home count
SELECT COUNT(*) AS approvals FROM outbound_requests WHERE assignee_id = :me AND send_to = 'IEC' AND status = 'WAITING';

-- the list; :tab = 'TO_APPROVE' | 'DONE'
SELECT r.id, r.kind, r.reason, r.source_id, r.source_name, r.details, r.proposed_summary, r.from_date, r.to_date,
  r.photo_url, r.due_pickup_id, r.raised_by_name, r.raised_as, r.raised_at AS sent_at, r.follow_ups, r.status, r.reply
FROM outbound_requests r
WHERE r.assignee_id = :me AND r.send_to = 'IEC' AND (:tab = 'TO_APPROVE') = (r.status = 'WAITING')
ORDER BY r.raised_at DESC;

-- a pickup point change: what it reads now, beside proposed_summary
SELECT contact_name, contact_role, contact_phone, contact_email, address, area_name, lat, lng
FROM outbound_sources WHERE id = :source_id;

-- a complaint's pickup, if any
SELECT due_date, window_start, window_end, status FROM due_pickups WHERE id = :due_pickup_id;

-- decide (the same statement serves the Pickup Supervisor). :status = 'APPROVED' | 'DECLINED' | 'ANSWERED'
BEGIN;
UPDATE outbound_requests SET status = :status, reply = :reply, decided_by_name = :my_name, decided_at = :now,
  sync_state = 'pending', updated_at = :now
WHERE id = :id;
INSERT INTO outbox (method, path, body, entity, entity_id, kind, refs, status, created_at)
VALUES ('POST', '/outbound-requests/' || :id || '/decide', :body_json, 'outbound_requests', :id, 'decide', '[]',
  'queued', :now);
COMMIT;
-- body: {"decision": "APPROVE" | "DECLINE" | "ANSWER", "reply"}. A reply is required to decline or answer.
-- A COMPLAINT takes only ANSWER; anything else APPROVE or DECLINE (else 422 NOT_FOR_KIND).
-- 409 DATE_PASSED: the new schedule's first day has gone; decline it. 409 AREA_INACTIVE, 409 SOURCE_ENDED: decline.
```

| Kind | The card shows | Buttons |
| --- | --- | --- |
| SCHEDULE\_CHANGE | `proposed_summary`, the reason in words, the note (`details`), "from {from\_date}" | Approve ("The new schedule starts on {from\_date}"), Decline |
| PAUSE\_PICKUPS | `from_date` to `to_date` ("until resumed" if NULL), the reason | Approve ("The pause is added"), Decline |
| PICKUP\_POINT\_CHANGE | `proposed_summary` (Person, Address, Area, Pin) beside the current values | Approve ("The details change. A new area moves it to that area's Pickup Supervisor"), Decline |
| COMPLAINT | the type in words, `details`, the pickup's date if `due_pickup_id` is set, the photo | Answer only (reply required) |
| Lead (Leads screen) | "Recommended by {recommended\_by\_name}" | — |

Approved changes arrive by `/bootstrap` (the pickup point, its schedules and pauses).

**8. The Pickup Supervisor's phone**

- Approval requests (`send_to = 'SUPERVISOR'`) now also holds a Source's COMPLAINT and ENTRY\_CORRECTION. With `raised_as = 'SOURCE'`, show the pickup point's name as the asker and the reason in words.
- A COMPLAINT has Answer only (reply required), decided with the statement in section 7, `:status = 'ANSWERED'`.
- A Source's ENTRY\_CORRECTION shows the mistake type, the details, the photo, and the figures if `proposed` has `lines` or `totalKg`. On Approve say: "If the warehouse has not approved this trip yet, the record changes; after that, your approval is your answer and nothing changes."
- Extra pickups the Source asked for arrive in `due_pickups` as REQUESTED, with `requested_by_name` = the pickup point's name; accept or decline them as for the IEC's.

### 4 Dec 2026: the Source app: sign-in and what it reads

The customer at a pickup point can now sign in to the app with its own login: role key `SOURCE`, one login per pickup point, made when the office approves the pickup point (from the "person who will log in" phone, else the contact's mobile, and the contact's email). This first part is read only: My pickup point, its pickups (upcoming and past), My collection, and My requests (empty until the next part). A phone signed in as any other role is unchanged. A Source's session lasts 90 days.

**1. Sign-in**

- **By phone:** `POST /auth/send-otp` `{ phone }` and `POST /auth/verify-otp` `{ phone, otp }`, as today. For a Source the code goes to the IEC Executive who looks after its pickup point (else whoever registered it, else its Pickup Supervisor). `supervisorName` and `supervisorPhone` name that person: show "Ask Nisha Mehta for your code" with Call. Nobody set up: `409 NO_OTP_RECIPIENT` (show its `message`).
- **By email (new):** `POST /auth/send-email-code` `{ "email": "manager@shreesaidairy.in" }` answers in the same shape as `send-otp`. `supervisorName` null: the code was emailed; show the `message` ("A sign-in code has been sent to your email. Check your inbox."). An unknown or staff email is `404 EMAIL_NOT_REGISTERED` (18 Dec 2026): show its `message` and stay on the email screen. Not null: the code went to that person; show it as for the phone. Then `POST /auth/verify-email-code` `{ "email": "manager@shreesaidairy.in", "code": "482913" }` answers exactly as `verify-otp`. Errors as for the phone (`send-otp` itself answers `404 PHONE_NOT_REGISTERED` for an unknown number since 18 Dec 2026): `401 INVALID_OTP`, `401 OTP_BURNT` (5th wrong code: ask for a new one), `403 ACCOUNT_SUSPENDED`, `429 RATE_LIMIT_EXCEEDED`.
- While testing, the test code that works on the phone sign-in also works on the email sign-in.
- `me.signedInWith` is `PHONE` or `EMAIL`; Profile's "Signed in with" shows `me.user.phone` or `me.source.loginEmail`.
- `409 NO_PICKUP_POINT` on any call: the pickup point is no longer active. Show the message and sign out.

**2. Once: the new tables**

`items` and `outbound_requests` already exist in the app and do not change. Add:

```sql
CREATE TABLE IF NOT EXISTS source_profile (      -- one row: me.source
  id TEXT PRIMARY KEY,                           -- the pickup point
  number TEXT,
  name TEXT NOT NULL,
  status TEXT NOT NULL,                          -- ACTIVE | PAUSED
  category TEXT,
  pickup_category TEXT,                          -- DAILY | WEEKLY | BI_WEEKLY | MONTHLY | ON_CALL | ONE_TIME
  material_mode TEXT,                            -- SORTED | MIXED
  items TEXT NOT NULL,                           -- JSON [{itemId, name}]
  schedule_summary TEXT,                         -- e.g. "Every Mon, Wed and Fri, 08:00–10:00": show as is
  schedule_slots TEXT,                           -- JSON [{start, end}]
  schedule_starts_on TEXT,
  allows_extra INTEGER NOT NULL,                 -- 0/1
  pause_from TEXT, pause_to TEXT, pause_reason TEXT,  -- the pause covering today; pause_to NULL = until resumed
  city TEXT, area TEXT, zone TEXT,
  address TEXT, lat REAL, lng REAL,
  contact_name TEXT, contact_role TEXT, contact_phone TEXT, contact_email TEXT,
  login_email TEXT,
  registered_on TEXT,
  agreement_ends_on TEXT,
  iec_name TEXT, iec_phone TEXT,
  supervisor_name TEXT, supervisor_phone TEXT,
  route_name TEXT, vehicle_number TEXT, driver_name TEXT, warehouse_name TEXT,  -- the usual vehicle; all NULL = on no route
  signed_in_with TEXT                            -- PHONE | EMAIL, from the /auth answers
);

CREATE TABLE IF NOT EXISTS source_pickups (
  id TEXT PRIMARY KEY,
  source_id TEXT NOT NULL,
  origin TEXT NOT NULL,                          -- SCHEDULE | EXTRA
  state TEXT NOT NULL,                           -- SCHEDULED | REQUESTED | DECLINED | COLLECTED | NOTHING_COLLECTED
                                                 -- | SKIPPED | CANCELLED | CANCELLED_BY_SOURCE
  due_date TEXT NOT NULL,
  scheduled_for TEXT NOT NULL,
  window_start TEXT, window_end TEXT,            -- HH:MM; both NULL = any time
  moved_from TEXT,
  expected_qty_kg REAL,
  note TEXT,
  decline_reason TEXT,
  skip_reasons TEXT NOT NULL,                    -- JSON array: SOURCE_CLOSED, HOLIDAY, SOURCE_ASKED, VEHICLE_UNAVAILABLE,
                                                 --   CAPACITY_FULL, NOT_ENOUGH_TIME, OTHER
  skip_note TEXT,
  cancel_reason TEXT,                            -- CANCELLED only: 'Paused' | 'Warehouse holiday'
  source_cancel_reason TEXT,                     -- CLOSED | NO_MATERIAL | HOLIDAY | SHIFTED | OTHER
  source_cancel_note TEXT,
  vehicle_number TEXT, driver_name TEXT, driver_phone TEXT,  -- once on a trip; NULL = "shown the day before"
  collected_at TEXT,
  total_kg REAL,                                 -- 0 for NOTHING_COLLECTED
  weight_approved INTEGER NOT NULL,              -- 1 once the warehouse approved
  zero_kg_reason TEXT,                           -- CLOSED | NO_MATERIAL | REFUSED | NOT_REACHABLE | VEHICLE_FULL | OTHER
  photo_urls TEXT NOT NULL,                      -- JSON array
  updated_at TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS source_pickups_due ON source_pickups (due_date);

CREATE TABLE IF NOT EXISTS source_pickup_items (
  id TEXT PRIMARY KEY,
  pickup_id TEXT NOT NULL REFERENCES source_pickups (id),
  item_id TEXT NOT NULL,
  quantity REAL NOT NULL,
  unit TEXT NOT NULL,                            -- KG, PCS…
  sort_order INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS source_pickup_items_pickup ON source_pickup_items (pickup_id);
```

A phone that signs in as a Source gets a new `me.scopeKey` on its first `/bootstrap`, so it does a Scope reset and a full download, as for any new role.

**3. Every `/me`, verify answer and `/bootstrap`: the pickup point**

`me.source` comes on every call (NULL for every other role). Replace the one row:

```sql
DELETE FROM source_profile;
INSERT INTO source_profile (id, number, name, status, category, pickup_category, material_mode, items,
  schedule_summary, schedule_slots, schedule_starts_on, allows_extra, pause_from, pause_to, pause_reason,
  city, area, zone, address, lat, lng, contact_name, contact_role, contact_phone, contact_email, login_email,
  registered_on, agreement_ends_on, iec_name, iec_phone, supervisor_name, supervisor_phone,
  route_name, vehicle_number, driver_name, warehouse_name, signed_in_with)
VALUES (:id, :number, :name, :status, :category, :pickupCategory, :materialMode, :items_json,
  :schedule_summary, :schedule_slots_json, :schedule_startsOn, :allowsExtra, :pause_from, :pause_to, :pause_reason,
  :city, :area, :zone, :address, :lat, :lng, :contact_name, :contact_role, :contact_phone, :contact_email, :loginEmail,
  :registeredOn, :agreementEndsOn, :iec_name, :iec_phone, :pickupSupervisor_name, :pickupSupervisor_phone,
  :usualVehicle_routeName, :usualVehicle_plateNumber, :usualVehicle_driverName, :usualVehicle_warehouseName,
  :signed_in_with);
-- :signed_in_with: me.signedInWith on the /auth answers. /bootstrap's me has none: read the stored
--   value before the DELETE and write it back here.
```

**4. Every `/bootstrap`: the tables a Source gets**

`items` comes as `{ "replace": [rows] }`, as for every role:

```sql
DELETE FROM items;
INSERT INTO items (id, name, category_name, material_type, colour, image_url, hsn_code, unit_code, unit_name, is_active)
VALUES (:id, :name, :category_name, :material_type, :colour, :image_url, :hsn_code, :unit_code, :unit_name, :is_active);
```

`source_pickups` comes as `{ upserts, deletes }`; each upserted pickup's items come in `source_pickup_items` on the same page:

```sql
INSERT INTO source_pickups (id, source_id, origin, state, due_date, scheduled_for, window_start, window_end,
  moved_from, expected_qty_kg, note, decline_reason, skip_reasons, skip_note, cancel_reason, source_cancel_reason,
  source_cancel_note, vehicle_number, driver_name, driver_phone, collected_at, total_kg, weight_approved,
  zero_kg_reason, photo_urls, updated_at)
VALUES (:id, :source_id, :origin, :state, :due_date, :scheduled_for, :window_start, :window_end,
  :moved_from, :expected_qty_kg, :note, :decline_reason, :skip_reasons, :skip_note, :cancel_reason, :source_cancel_reason,
  :source_cancel_note, :vehicle_number, :driver_name, :driver_phone, :collected_at, :total_kg, :weight_approved,
  :zero_kg_reason, :photo_urls, :updated_at)
ON CONFLICT (id) DO UPDATE SET
  source_id = excluded.source_id, origin = excluded.origin, state = excluded.state, due_date = excluded.due_date,
  scheduled_for = excluded.scheduled_for, window_start = excluded.window_start, window_end = excluded.window_end,
  moved_from = excluded.moved_from, expected_qty_kg = excluded.expected_qty_kg, note = excluded.note,
  decline_reason = excluded.decline_reason, skip_reasons = excluded.skip_reasons, skip_note = excluded.skip_note,
  cancel_reason = excluded.cancel_reason, source_cancel_reason = excluded.source_cancel_reason,
  source_cancel_note = excluded.source_cancel_note, vehicle_number = excluded.vehicle_number,
  driver_name = excluded.driver_name, driver_phone = excluded.driver_phone, collected_at = excluded.collected_at,
  total_kg = excluded.total_kg, weight_approved = excluded.weight_approved, zero_kg_reason = excluded.zero_kg_reason,
  photo_urls = excluded.photo_urls, updated_at = excluded.updated_at;

-- An upserted pickup brings all its items: per upserted pickup, before its items
DELETE FROM source_pickup_items WHERE pickup_id = :id;
-- per row of source_pickup_items
INSERT INTO source_pickup_items (id, pickup_id, item_id, quantity, unit, sort_order)
VALUES (:id, :pickup_id, :item_id, :quantity, :unit, :sort_order);

-- per id in deletes: a pickup that left the window, or one the customer is no longer shown
DELETE FROM source_pickup_items WHERE pickup_id = :id;
DELETE FROM source_pickups WHERE id = :id;
```

`outbound_requests` comes as `{ upserts, deletes }` with the same statements as for the other outbound roles. For a Source these are its own requests: none until the next part.

```sql
-- outbound_requests: per row in upserts
INSERT INTO outbound_requests (id, kind, raised_by_id, raised_by_name, raised_by_phone, raised_as, send_to,
  assignee_id, assignee_name, assignee_phone, source_id, source_name, route_id, route_name, trip_id, trip_number,
  entry_id, due_pickup_id, from_date, to_date, details, proposed, previous, status, reply, decided_by_name,
  decided_at, applied_at, follow_ups, last_follow_up_at, escalated_at, raised_at, updated_at, sync_state)
VALUES (:id, :kind, :raised_by_id, :raised_by_name, :raised_by_phone, :raised_as, :send_to,
  :assignee_id, :assignee_name, :assignee_phone, :source_id, :source_name, :route_id, :route_name, :trip_id,
  :trip_number, :entry_id, :due_pickup_id, :from_date, :to_date, :details, :proposed, :previous, :status, :reply,
  :decided_by_name, :decided_at, :applied_at, :follow_ups, :last_follow_up_at, :escalated_at, :raised_at,
  :updated_at, 'synced')
ON CONFLICT (id) DO UPDATE SET
  kind = excluded.kind, raised_by_id = excluded.raised_by_id, raised_by_name = excluded.raised_by_name,
  raised_by_phone = excluded.raised_by_phone, raised_as = excluded.raised_as, send_to = excluded.send_to,
  assignee_id = excluded.assignee_id, assignee_name = excluded.assignee_name,
  assignee_phone = excluded.assignee_phone, source_id = excluded.source_id, source_name = excluded.source_name,
  route_id = excluded.route_id, route_name = excluded.route_name, trip_id = excluded.trip_id,
  trip_number = excluded.trip_number, entry_id = excluded.entry_id, due_pickup_id = excluded.due_pickup_id,
  from_date = excluded.from_date, to_date = excluded.to_date, details = excluded.details,
  proposed = excluded.proposed, previous = excluded.previous, status = excluded.status, reply = excluded.reply,
  decided_by_name = excluded.decided_by_name, decided_at = excluded.decided_at, applied_at = excluded.applied_at,
  follow_ups = excluded.follow_ups, last_follow_up_at = excluded.last_follow_up_at,
  escalated_at = excluded.escalated_at, raised_at = excluded.raised_at, updated_at = excluded.updated_at,
  sync_state = 'synced'
WHERE outbound_requests.sync_state = 'synced';

-- per id in deletes
DELETE FROM outbound_requests WHERE id = :id AND sync_state = 'synced';
```

Add to the sign-out reset:

```sql
DELETE FROM source_profile;
DELETE FROM source_pickup_items;
DELETE FROM source_pickups;
```

**5. The screens' queries**

```sql
-- Home "Next pickup" and the Upcoming tab (today and later), soonest first
SELECT * FROM source_pickups
WHERE state IN ('SCHEDULED', 'REQUESTED') AND due_date >= :today
ORDER BY due_date, window_start;

-- The Past tab: everything before today, and today's once recorded or called off, newest first
SELECT p.*, (SELECT COUNT(*) FROM source_pickup_items i WHERE i.pickup_id = p.id) AS item_count
FROM source_pickups p
WHERE p.due_date < :today OR p.state NOT IN ('SCHEDULED', 'REQUESTED')
ORDER BY p.due_date DESC, p.window_start DESC;
-- A SCHEDULED pickup with due_date before today: show "Not collected".

-- Home "Last pickup"
SELECT * FROM source_pickups WHERE state = 'COLLECTED' ORDER BY due_date DESC, collected_at DESC LIMIT 1;

-- One pickup's record: kg by item, with the names
SELECT i.quantity, i.unit, m.name AS item_name
FROM source_pickup_items i LEFT JOIN items m ON m.id = i.item_id
WHERE i.pickup_id = :pickup_id ORDER BY i.sort_order;

-- My pickup point, the Home header, the Extra pickup card
SELECT * FROM source_profile LIMIT 1;
-- allows_extra = 0 or status = 'PAUSED': hide Extra pickup, show "Call your Pickup Supervisor for an extra pickup".

-- My requests
SELECT * FROM outbound_requests WHERE raised_by_id = :me ORDER BY raised_at DESC;
```

- Vehicle and driver: `vehicle_number` NULL on an upcoming pickup → "Vehicle and driver: shown the day before"; once set, show them with Call on `driver_phone`.
- A skipped pickup: no driver contact; show the reasons and `skip_note`.
- A cancelled pickup: "Cancelled · Paused" or "Cancelled · Warehouse holiday".
- `total_kg` is the warehouse-approved figure once `weight_approved` = 1.

**6. My collection (online): `GET /source/collection?period=today|yesterday|week|month|year`**

Answers `{ period, from, to, totalKg, pickups, previous {from, to, totalKg}, changePct, chart [{label, from, to, kg}], byItem [{itemId, name, kg}], milestones {totalKg, since, reached [{kg, label}], next {kg, label, toGoKg} | null} }`.

- Only pickups the warehouse approved, by the pickup's day, in kg.
- The chart: empty for today and yesterday; week by day (Mon–Sun); month by 1–7, 8–14, 15–21, 22–28, 29 to the end; year by month.
- `changePct` is against the whole period before; NULL when that period had nothing.
- Milestones: 100, 250, 500 kg, then 1, 2, 5, 10, 25, 50, 100 tonnes, counted since the first pickup.
- `403 FORBIDDEN` when the caller is not a Source. Nothing is stored: show "You're offline" without a connection.

### 3 Dec 2026: one material list for every company

Comes with the next server release (not live on 3 Dec). The office now keeps one material list shared by every group and company. No app change.

- **`items` lists every material of the shared list**, not only your company's. What a stop offers is unchanged: the pickup point's own items in `outbound_source_items`, and the Mixed waste item for a Mixed pickup point. Keep naming items by id from `items`.
- **`items.material_type` is always `PLASTIC` or `NON_PLASTIC`**, from the material's group, never `MIXED` (the pickup point's own `material_mode` `MIXED` is unchanged). **`items.category_name` is the material type** (PET, LDPE, MLP, PP, Other…).
- **Data version:** a change to a material, category, unit or group moves every company's data version once, so the reference tables come again on the next `/bootstrap`.

No table or statement changes.

### 3 Dec 2026: the warehouse on the driver and labour forms

A Pickup Supervisor works with every warehouse of the company, so the phone must say which warehouse a new driver or labourer belongs to. `PUT /warehouse-drivers/{id}` and `PUT /warehouse-labour/{id}` both require `warehouseId` in the body; the server never fills it in. No server change: this is how the API already works. The Figma frames (Drivers and labour list, Add and Edit driver and labourer, the Add popups in the route form) are updated to match.

| Where the form opens | Warehouse on the form | `warehouseId` sent |
| --- | --- | --- |
| Add driver or Add labourer from the route form (Step 2, Save & Select) | No field. The title names it: "Add driver to Adajan Central Warehouse" | The warehouse chosen in Step 1 of the route |
| Add driver or Add labourer from Drivers and labour | First field, **Warehouse \***: a list of the phone's `warehouses` (query below). With only one warehouse on the phone, show it as plain text, already filled in | The warehouse picked |
| Edit driver or Edit labourer | Plain text under the title; it cannot be changed | The row's own `warehouse_id` (from the directory queries) |
| Deactivate or Reactivate a driver | None | `{"warehouseId": <the row's warehouse_id>}` |
| Deactivate or Reactivate a labourer | None | No body |

Bodies: driver `{warehouseId, name, phone, idNumber?, photoUrl?, idProofUrl?}`; labourer `{warehouseId, name, phone?, idNumber?, photoUrl?, idProofUrl?}`. Both writes are online.

The Drivers and labour list covers every warehouse in one list, so each row shows its warehouse name under the code (e.g. "SUR-DRV-0012 · Adajan Central Warehouse"). A driver placed at two warehouses is listed once for each.

Errors about the warehouse:

- Missing or not an id: `400 VALIDATION_ERROR` with `details[].field` = `warehouseId`. The app always sends one, so this is a bug.
- `422` on the field `warehouseId`: `NOT_FOUND` (not a warehouse of the company), `NOT_A_WAREHOUSE`, `WAREHOUSE_CODE_MISSING`, `WAREHOUSE_INACTIVE` ("Sachin Warehouse is switched off."). Show the message under the Warehouse field, or as a message on forms without one, then sync: the warehouse list has changed.
- Editing a labourer with another warehouse: `422 OTHER_WAREHOUSE` ("This person works at another warehouse.").
- Editing a driver with another warehouse is not refused: it places the driver at that warehouse as well. Always send the row's own `warehouse_id` on Edit.
- Deactivating or reactivating a driver at an unknown warehouse: `404 NOT_FOUND` or one of the `422`s above.

SQL, new: the warehouse list for Add from Drivers and labour.

```sql
SELECT id, name, code
FROM warehouses
ORDER BY name;
```

SQL, changed: the labour directory now returns `warehouse_id`, sent on Edit.

```sql
SELECT l.id, l.number, l.name, l.phone, l.is_active, l.id_number, l.photo_url, l.id_proof_url,
  l.warehouse_id, w.name AS warehouse_name
FROM warehouse_labour l JOIN warehouses w ON w.id = l.warehouse_id
WHERE (:filter = 'ALL' OR l.is_active = (:filter = 'ACTIVE'))
ORDER BY l.is_active DESC, l.name;
```

### Earlier changes

| Date | Change | Phone work |
| --- | --- | --- |
| 26 Nov 2026 | Matched to the 26 Nov Figma: collection report with a PDF, trips plan, time-clash and off-route warnings and flags, Missed once a trip reaches the warehouse, Help & Support numbers, Call warehouse, the driver's code, where and when a stop was entered | Two online calls, a route estimate run on the phone, seven new columns and six sync\_meta keys (in the SQLite doc), and the screen map. |
| 20 Oct 2026 | Routes set up once; the server makes trips from them for today and tomorrow; Unassigned; change a trip for its day or cancel it; flags; the supervisor adds, edits and deactivates drivers and labour; the Driver sees their own trips (read-only) | Five tables, two new pickup columns, five queued writes, two online-only screens (drivers, labour), the supervisor's Routes, Today and Flags lists, the driver's Today. |
| 20 Oct 2026 | Pickups made from schedules (14 days ahead); extra pickups (the IEC asks, the Pickup Supervisor accepts or declines, or adds one); skip, undo skip and move one pickup; pauses; schedule changes from a date; warehouse holidays applied | Two tables, seven writes, the supervisor's request, day and missed lists, the IEC's pause and schedule screens. |
| 15 Oct 2026 | IEC leads and visits, registering sources (with schedule and payment terms), approval by the admin, sources reaching their Pickup Supervisor | Eight tables, four writes, the area-from-pin step in registration, IEC Home and source screens. |
| 14 Oct 2026 | Warehouses, shifts, vans, drivers, labour, cities and areas arrive as reference tables; me.outbound carries the GPS radius, tolerance and Mixed waste item | Seven tables, three sync\_meta keys, area-from-PIN lookup. |
| 14 Oct 2026 | Outbound roles can sign in; `me.warehouses`; `409 NO_WAREHOUSE_ASSIGNED` | One table (`my_warehouses`), role menus, one error message. |
