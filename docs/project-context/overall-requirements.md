# EERL Mobile — Offline Data Guide

> Local context snapshot from [EERL-DOCS `fixed-point/offline-data-guide.md`](https://github.com/WebforestAgency/EERL-DOCS/blob/main/fixed-point/offline-data-guide.md) (commit a7c0139, 30 Dec 2026), captured on 30 Dec 2026. Before 18 Dec the doc lived at [this Claude Docs artifact](https://claude.ai/artifact/PyiXRt2UzSPbCu2ejoCjEu#2c3cabed-28bc.mqr00mm7t5y.3325~the-response), no longer updated. Update only when the user explicitly requests it.

Oct 8, 2026 · @Chintan Adhvaryu

## How it fits together

The app reads only from its own SQLite database. The network has two jobs, and they have fixed names:

- **Bootstrap** — server → phone. `GET /bootstrap` brings the server's data down into SQLite.
- **Sync** — phone → server. The outbox sends the user's writes up. The Sync Status screen means this direction.

The active role never changes what is stored. It only decides which screens exist and how they query SQLite.

*Diagram: Screens read SQLite; Bootstrap fills it, Sync empties the outbox (how data moves · Bootstrap down, Sync up)*

Bootstrap runs on open, on reconnect, after Sync, on pull-to-refresh, and (29 Dec 2026) when the server's **live signal** arrives while the app is open: a Socket.IO connection that carries only "something changed". See the 29 Dec 2026 entry at the end.

**In Swagger** (`/docs/mobile`) every call the app makes sits in a named group, in the order the app meets them: Auth, Bootstrap, then the outbox writes by area. The reads that `/bootstrap` replaced are kept together in the last group, **Not used by the app**: don't build against them. Every response has named examples, one per shape it can answer, taken from real responses and checked against the schema, so the keys shown are exactly the keys sent.

## Login and the first download

The first download fills SQLite once. After it, the app works fully with no signal.

1. `POST /auth/send-otp` with the phone number.
2. `POST /auth/verify-otp` → store `accessToken` and the session expiry.
3. `GET /bootstrap` with **no** `since`. Apply the response (see the contract below) and save its `cursor`.
4. While `hasMore` is `true`, call `GET /bootstrap?since=<cursor>` and apply each page. Show a progress bar: a supervisor's first download can take several pages.
5. Save `me.roles` into `my_roles`, `me.centers` into `my_centers`, and `me.scopeKey` into `sync_meta`.
6. More than one role in `me.roles` → show the role picker. One role → go straight in. Save the choice as `active_role` in `sync_meta`.

The first download contains:

- Every reference table in full: items, rates, item order, vehicles, MRF people, ragpickers, external labour, expense categories.
- Records from the last **7 days**, or **30 days** if the user also holds the supervisor role.
- Anything still open however old: submitted collections, pending expenses and cash requests, open tasks and requests, transfers not yet received.
- The user's own drafts.

A user holding both roles gets the supervisor's wider set once. Agent mode then narrows it with a query; nothing is downloaded again.

## Every app open

On every open the app makes one call, `GET /bootstrap?since=<cursor>`. There is no separate "has anything changed?" check: this call is the check. When nothing changed, the answer is a few hundred bytes.

1. Show the screen from SQLite straight away. Never wait for the network to show data.
2. In the background, send the outbox first (see Sync). Your own writes should be on the server before you ask what changed.
3. Call `GET /bootstrap?since=<cursor>`, apply it, and repeat while `hasMore` is `true`.
4. If `me.scopeKey` differs from the one you stored, do a reset (see Edge cases).

Run the same steps on each of these:

| Trigger | Why |
| --- | --- |
| App opened, or brought back from the background | The user may have been away for hours |
| Network comes back | Changes piled up while offline |
| The outbox finishes sending | Picks up the server's version of what you just sent |
| Pull-to-refresh | The user asked |
| The live signal: the `sync` event on the Socket.IO connection, and each time that connection connects (29 Dec 2026 entry) | Something changed on the server while the app is open |

Never run two at once. If one is already running when a trigger fires, set a flag and run once more when it finishes.

## The /bootstrap contract

One endpoint, two behaviours: no `since` returns everything, `since` returns only what changed after it.

```http
GET /api/v1/mobile/bootstrap?since=48213
Authorization: Bearer <accessToken>
```

No role header. Dart's HTTP client asks for gzip and unpacks it on its own, so nothing is needed for compression.

Two more query keys go on every call. `appBuild` (20 Nov 2026) is the app's version and build. `schema` (30 Dec 2026) is the date, `YYYYMMDD`, of the newest entry in these docs whose tables and columns the build includes, e.g. `schema=20261230`: a key added to a row after the app's release is sent only to an app whose `schema` has reached that key's date, because a key the phone has no column for made build 1.0.0 (35) drop the whole answer. Without `schema` the rows arrive as they were before 30 Dec 2026.

### The cursor

A change number, sent as a string. Every row the app cares about gets the next number from one counter each time it is created, changed or deleted. The cursor is simply the highest number you have seen.

| Situation | Request | Response `cursor` |
| --- | --- | --- |
| First open ever | `GET /bootstrap` | `"48213.f20260926"` |
| Nothing of yours changed | `GET /bootstrap?since=48213.f20260926` | `"48213.f20260926"` or a little higher, `tables` empty |
| A rate changed, two slips approved | `GET /bootstrap?since=48213.f20260926` | `"48216.f20260926"`, the reference set + 2 collections |
| Middle of a big first download | `GET /bootstrap?since=48213.f20260926.p3.9f1b…` | `"48213.f20260926.p5.2c4a…"`, `hasMore: true` |
| A cursor this server did not issue | `GET /bootstrap?since=nonsense` | `400 INVALID_CURSOR`: drop it, download again |

The `.f20260926` part is the first day of the phone's history window (IST) when it was last brought up to date. On the first sync after midnight the server sends `deletes` for closed records that aged out since, and moves the day on: `48216.f20260926` comes back as `48217.f20260927`. A phone away for weeks gets those deletes over a few pages with `hasMore: true`. The app does nothing special: it stores the cursor and applies the deletes.

Store it as it comes and send it back as it comes. Never parse it or do maths on it.

### The response

Below is one page carrying **every table and every key** the app can receive (with `schema=20261230`; `wallet_entries.counts_on` is left out for an app that sends no `schema`): a sync where reference data changed (so the `replace` tables arrive whole) along with record changes and one delete. It was checked key for key against the server's schema. A real response carries only the tables with something to report, and `center_people` and `destinations` only reach someone who holds a supervisor role. Ids and photo URLs are shortened here.

```json
{
  "data": {
    "cursor": "48216",
    "hasMore": false,
    "full": false,
    "serverTime": "2026-10-01T12:00:00.000Z",
    "me": {
      "scopeKey": "ac53f9332a9694f4",
      "user": {"id": "06562e20…", "name": "Mitesh Dave", "phone": "+919812345678", "photoUrl": null},
      "roles": [
        {"key": "AGENT", "name": "Collection Point Agent",
         "modules": ["HOME", "COLLECTION", "RECORDS", "PROFILE", "TRANSFERS", "WALLET", "MATERIAL_CONFIG", "RAGPICKERS", "TASKS_REQUESTS", "TASKS", "REQUESTS", "SYNC_STATUS", "NOTIFICATIONS", "HELP"]},
        {"key": "SUPERVISOR", "name": "Collection Supervisor",
         "modules": ["HOME", "VERIFICATION", "PENDING_VERIFICATION", "VERIFIED_ENTRIES", "STOCK", "TRANSFERS", "PROFILE", "TASKS_REQUESTS", "TASKS", "REQUESTS", "EXPENSE_APPROVALS", "MRF_PEOPLE", "D2D_VEHICLES", "RAGPICKERS", "AGENT_STATUS", "SYNC_STATUS", "NOTIFICATIONS", "HELP"]}
      ],
      "centers": [
        {"id": "15c937a9…", "isPrimary": true, "agentNumber": 1, "slipCounter": {"date": "2026-10-01", "lastCount": 12}}
      ],
      "supervisor": {"name": "Mahesh Chaudhary", "phone": "+919876500002", "photoUrl": "https://…/profile/….jpg"},
      "session": {"expiresAt": "2026-10-08T12:00:00.000Z"}
    },
    "tables": {
      "centers": {"replace": [
        {"id": "15c937a9…", "name": "MRF Station Aanjana", "code": "AAN", "address": "Udhna, Sardar Market, Surat", "eod_lock_time": "18:30:00"}
      ]},
      "items": {"replace": [
        {"id": "23b26006…", "name": "Cardboard", "category_name": "CAT-4 Other", "material_type": "NON_PLASTIC", "colour": "#7A5BA6", "image_url": "https://…/EERL/items/….jpg", "hsn_code": null, "unit_code": "KG", "unit_name": "Kilogram", "is_active": 1}
      ]},
      "center_channels": {"replace": [
        {"center_id": "15c937a9…", "channel": "D2D", "show_price": 1, "takes_payment": 1,
         "giver_name_required": 1, "photos_required": 1, "weight_gap_percent": null}
      ]},
      "center_items": {"replace": [
        {"center_id": "15c937a9…", "channel": "D2D", "item_id": "23b26006…", "is_selected": 1, "sort_order": 0, "rate": 18.5}
      ]},
      "vehicles": {"replace": [
        {"id": "09133617…", "number": "SUR-VEH-0001", "center_id": "15c937a9…", "plate_number": "GJ-05-BX-1234", "driver_name": "Kiran Rathod", "is_active": 1}
      ]},
      "mrf_people": {"replace": [
        {"id": "84802d0d…", "number": "AAN-MRF-0001", "center_id": "15c937a9…", "name": "Hardik Pandya", "phone": "+919700000002", "alt_phone": null, "alt_phone_relation": null, "id_number": null, "photo_url": null, "is_active": 1, "role": "LABOUR"}
      ]},
      "ragpickers": {"replace": [
        {"id": "f58554b7…", "number": "AAN-RPK-0002", "center_id": "15c937a9…", "name": "Ramesh Kumar", "phone": "9700000009", "alt_phone": "9700000109", "alt_phone_relation": "SON", "id_number": "XXXX-XXXX-9012", "photo_url": null, "is_active": 1}
      ]},
      "external_labour": {"replace": [
        {"id": "8b1f6c2e…", "number": "AAN-EXL-0001", "center_id": "15c937a9…", "name": "Mahesh Parmar", "phone": "9700000031", "alt_phone": "9700000131", "alt_phone_relation": "BROTHER", "id_number": "XXXX-XXXX-4410", "photo_url": null, "is_active": 1, "contractor": "Shree Labour Suppliers"}
      ]},
      "expense_categories": {"replace": [
        {"id": "bc86f715…", "center_id": "15c937a9…", "name": "Food / Refreshment", "is_active": 1}
      ]},
      "center_people": {"replace": [
        {"user_id": "e876c78e…", "center_id": "15c937a9…", "name": "Amit Sharma", "phone": "+919876543210", "is_agent": 1}
      ]},
      "destinations": {"replace": [
        {"id": "ed6cf8f9…", "name": "Bhatar Recycling Plant"}
      ]},
      "transfer_vehicles": {"replace": [
        {"id": "acacacac…", "number": "GJ-05-EE-1001", "ownership": "COMPANY", "transporter_name": null, "vehicle_type": "Tata 407", "capacity_kg": 3000}
      ]},
      "collections": {
        "upserts": [
          {"id": "a95407d7…", "center_id": "15c937a9…", "agent_id": "e876c78e…", "agent_name": "Amit Sharma", "channel": "RAMP", "status": "APPROVED", "slip_number": "AAN-260925-01-001", "collected_at": "2026-09-25T04:10:00.000Z", "vehicle_id": null, "mrf_person_id": null, "ragpicker_id": "f58554b7…", "given_by_name": null, "handed_over_by": "Suresh Bhai", "paid_by": "CASH", "takes_payment": 1, "total_amount": 1145.7, "handover_photo_urls": "[\"https://…/collections/handover/….png\"]", "rejection_reason": null, "verified_by_name": "Mitesh Dave", "verified_at": "2026-09-30T10:34:16.702Z", "updated_at": "2026-09-30T10:34:16.703Z"}
        ],
        "deletes": ["aa5eaa56…"]
      },
      "collection_items": {
        "upserts": [
          {"id": "a1c31955…", "collection_id": "a95407d7…", "item_id": "23b26006…", "qty": 42.5, "verified_qty": 41, "rate": 18.5, "amount": 758.5, "photo_urls": "[\"https://…/collections/items/….png\"]", "sort_order": 0}
        ],
        "deletes": []
      },
      "expenses": {
        "upserts": [
          {"id": "f6705961…", "center_id": "15c937a9…", "user_id": "e876c78e…", "user_name": "Amit Sharma", "category_id": "bc86f715…", "amount": 600, "note": "Two loaders for the Tuesday truck", "status": "REJECTED", "number": "AAN-EXP-260927-001", "receipt_photo_urls": "[\"https://…/expenses/….png\"]", "decided_by_name": "Priya Admin", "decision_reason": "Loaders are paid by the contractor, not from the float.", "created_at": "2026-09-30T10:34:20.168Z", "updated_at": "2026-09-30T10:34:20.193Z"}
        ],
        "deletes": []
      },
      "cash_requests": {
        "upserts": [
          {"id": "0eece32c…", "number": "AAN-CSH-260930-001", "center_id": "15c937a9…", "requested_by": "e876c78e…", "requested_by_name": "Amit Sharma", "amount": 20000, "reason": "Opening float for the week", "status": "APPROVED", "decided_by_name": "Priya Admin", "decision_note": null, "created_at": "2026-09-30T10:34:15.868Z", "updated_at": "2026-09-30T10:34:15.888Z"}
        ],
        "deletes": []
      },
      "category_requests": {
        "upserts": [
          {"id": "d9a98075…", "number": "AAN-CAT-260930-001", "center_id": "15c937a9…", "requested_by": "e876c78e…", "requested_by_name": "Amit Sharma", "name": "Tyre puncture", "reason": "Happens every week on the D2D round", "status": "PENDING", "decided_by_name": null, "decided_at": null, "decision_reason": null, "created_at": "2026-09-30T10:34:20.687Z"}
        ],
        "deletes": []
      },
      "transfers": {
        "upserts": [
          {"id": "4a0c550b…", "center_id": "15c937a9…", "type": "STOCK_TRANSFER", "status": "RECEIVED", "number": "AAN-TRF-260930-001", "destination_id": "ed6cf8f9…", "destination_name": "Bhatar Recycling Plant", "truck_expected_at": "2026-09-30T05:30:00.000Z", "dispatch_note": "Load the dry bales first.", "transfer_vehicle_id": null, "planned_vehicle_number": "GJ-05-AV-2290", "planned_vehicle_ownership": "HIRED", "transporter_name": "Shree Ram Transport", "transfer_fee": 1800, "fixed_qty": null, "estimated_expense": 1500, "vehicle_plate": "GJ-05-AV-2290", "driver_name": "Salim Shaikh", "requested_by": "e876c78e…", "requested_by_name": "Amit Sharma", "requested_at": "2026-09-30T10:34:19.245Z", "decided_by_name": "Mitesh Dave", "approved_at": "2026-09-30T10:34:19.269Z", "rejection_reason": null, "handed_over_at": "2026-09-30T10:34:19.297Z", "dispatched_weight": 100, "bale_count": 12, "vehicle_photo_urls": "[\"https://…/transfers/….png\"]", "weighbridge_photo_urls": "[\"https://…/transfers/….png\"]", "vehicle_differs": 0, "updated_at": "2026-09-30T10:34:19.560Z"}
        ],
        "deletes": []
      },
      "transfer_items": {
        "upserts": [
          {"id": "1153182a…", "transfer_id": "4a0c550b…", "item_id": "23b26006…", "qty": 100, "dispatched_qty": 100}
        ],
        "deletes": []
      },
      "tasks": {
        "upserts": [
          {"id": "b8066bc4…", "number": "AAN-TSK-261001-002", "center_id": "15c937a9…", "assigned_to": "e876c78e…", "assigned_to_name": "Amit Sharma", "assigned_by": "06562e20…", "assigned_by_name": "Mitesh Dave", "title": "Clear the ramp before the Tuesday truck", "description": "Tell me if anything looks wrong.", "priority": "NORMAL", "status": "COMPLETED", "due_at": "2026-10-02T11:30:00.000Z", "completed_at": "2026-10-01T11:56:26.428Z", "photo_urls": "[\"https://…/tasks/….png\"]", "created_at": "2026-10-01T11:56:24.492Z"}
        ],
        "deletes": []
      },
      "requests": {
        "upserts": [
          {"id": "f6cbe81f…", "number": "AAN-REQ-261001-001", "center_id": "15c937a9…", "created_by": "e876c78e…", "created_by_name": "Amit Sharma", "body": "The weighing scale at Ramp B is broken and needs replacing.", "priority": "HIGH", "status": "CLOSED", "follow_up_at": "2026-10-02T09:30:00.000Z", "answer": "New scale ordered, arrives Thursday.", "answered_at": "2026-10-01T11:56:26.835Z", "photo_urls": "[\"https://…/requests/….png\"]", "created_at": "2026-10-01T11:56:26.810Z"}
        ],
        "deletes": []
      },
      "wallet_entries": {
        "upserts": [
          {"id": "ff3ea2ba…", "center_id": "15c937a9…", "kind": "COLLECTION_PAYMENT", "amount": -1145.7, "note": null, "collection_id": "a95407d7…", "expense_id": null, "confirmed_at": "2026-09-30T10:34:16.672Z", "created_at": "2026-09-30T10:34:16.672Z", "counts_on": "2026-09-30"}
        ],
        "deletes": []
      },
      "day_closes": {
        "upserts": [
          {"id": "7d2e4c10…", "center_id": "15c937a9…", "date": "2026-09-29", "closed_by_name": "Amit Sharma", "closed_at": "2026-09-29T13:05:44.000Z"}
        ],
        "deletes": []
      },
      "notifications": {
        "upserts": [
          {"id": "43768da3…", "type": "COLLECTION_VERIFIED", "title": "Collection approved", "body": "AAN-260925-01-001 was approved by Mitesh Dave.", "deep_link": "eerl://collections/a95407d7…", "created_at": "2026-09-30T10:34:16.710Z", "read_at": null}
        ],
        "deletes": []
      },
      "center_balances": {
        "upserts": [
          {"center_id": "15c937a9…", "balance": 14564, "updated_at": "2026-09-30T10:34:20.661Z"}
        ],
        "deletes": []
      },
      "stock": {
        "upserts": [
          {"id": "469d6235…", "center_id": "15c937a9…", "item_id": "23b26006…", "stage": "RM", "qty": 12}
        ],
        "deletes": []
      }
    }
  }
}
```

### Applying it

- **`me`** arrives on every call, whole. Replace `my_roles` and `my_centers` with it.
- **`tables`** lists only tables with something to report. A table that is missing has no changes.
- **Row keys are exactly the SQLite column names** in the SQLite Schema & Queries doc, so a row can be inserted as it arrives.
- **Reference tables arrive as `replace`.** They are small, so when anything in them changes the whole set is sent. Delete that table's rows where `sync_state = 'synced'`, then `INSERT OR IGNORE` the new rows. Your own unsent rows survive. A table without a sync\_state column is simply emptied first.
- **Record tables arrive as `upserts` and `deletes`.** `INSERT OR REPLACE` each upsert by primary key, and delete each id in `deletes`. Skip an upsert whose local row has `sync_state = 'pending'`, and skip a delete for such a row too: your version is on its way, and the server's copy comes back after it lands. Deleting a collection or transfer deletes its items and photos with it. Some deletes are records that simply aged out of the 7- or 30-day window; they are handled the same way.
- **Child rows come as a complete set.** When a `collections` row arrives, its `collection_items` in the same response are all of them: delete that collection's existing items, then insert. Same for `transfer_items`.
- **One page = one SQLite transaction**, and save the new `cursor` inside it. A crash halfway leaves the old data and the old cursor, and the next call repeats the page safely.
- **`full: true`** means this page is part of a download from scratch.

### Errors

| Answer | Meaning | Do |
| --- | --- | --- |
| `401` | Session expired | Go to login. Keep SQLite and the outbox; resume after login |
| `403 ACCOUNT_SUSPENDED` | Account switched off | Show the message; block the app |
| `409 NO_CENTER_ASSIGNED` | Account not set up, or (30 Dec 2026) the person's centre is closed for now: the message says which, and `details` then carries `CENTRE_NOT_ACTIVE` with the centre's name | Show the message; nothing to do until the office fixes it. Try `/bootstrap` again on Sync Data and when the app opens |
| `400 INVALID_CURSOR` | Cursor not recognised | Drop the cursor and do a reset |
| `5xx`, timeout | Temporary | Keep the old data; try again on the next trigger |

## Roles and switching

The active role changes two things only: which screens exist, and the `WHERE` clause each screen uses. It never changes what is in SQLite, and switching needs no network.

- **The server does not know or care which role is active.** There is no role header. A write is allowed if any role the user holds allows it.
- **So the app must hide actions that don't belong to the active role.** No Approve button in agent mode, even though the server would accept it.
- **Switching** = update `active_role` in `sync_meta`, rebuild the bottom nav and drawer, re-run the screen queries. Instant, offline.
- **Menus are drawn by the app.** Show an entry only if its module key is in the active role's `modules` in `my_roles`.

| Role | Module keys |
| --- | --- |
| Agent | `HOME`, `COLLECTION`, `RECORDS`, `WALLET`, `TRANSFERS`, `MATERIAL_CONFIG`, `RAGPICKERS`, `TASKS_REQUESTS`, `TASKS`, `REQUESTS`, `PROFILE`, `SYNC_STATUS`, `NOTIFICATIONS`, `HELP` |
| Supervisor | `HOME`, `VERIFICATION`, `PENDING_VERIFICATION`, `VERIFIED_ENTRIES`, `STOCK`, `EXPENSE_APPROVALS`, `MRF_PEOPLE`, `D2D_VEHICLES`, `AGENT_STATUS`, `RAGPICKERS`, `TASKS_REQUESTS`, `TASKS`, `REQUESTS`, `PROFILE`, `SYNC_STATUS`, `NOTIFICATIONS`, `HELP` |

The same table, two queries:

The query behind each of these lists is in Doc: Agent screens → Records and Tasks, Supervisor screens → Verification and Tasks.

The 7 and 30 days are measured on IST calendar days, the same as today's API. The server keeps the phone inside them: older records arrive as deletes once they are closed, so the database never grows past the window. Someone with both roles keeps 30 days; agent screens still show 7.

## Sync — sending your changes

Every write goes to SQLite first, then into the outbox, and the outbox is sent in order whenever the phone is online.

1. Write the row with `sync_state = 'pending'`. The screen updates at once.
2. Add an outbox row: method, path, body, the entity and its id, the ids it refers to, and the photos it waits for.
3. In the body, refer to photos by their **local photo id**, not a URL. The URL doesn't exist yet.
4. The sender runs when a write is queued, when the network returns and when the app opens. **One item at a time, oldest first.**
5. Just before sending, swap each photo id in the body for that photo's uploaded URL.
6. Handle the answer as below.

| Answer | Meaning | Do |
| --- | --- | --- |
| `2xx` | It landed | Write the response over the row, set `synced`, delete the outbox item |
| `409` with `NOT_PENDING` or `ALREADY_CLOSED` | It already landed on an earlier try, or someone else decided it first | Same as `2xx`. The next `/bootstrap` shows the final state |
| 409 CANCELLED (task complete), DRAFT\_DISCARDED (draft save), ALREADY\_SUBMITTED (draft save or discard), REJECTED (transfer handover) | Someone closed the record while this waited; /bootstrap skipped that change because the row was pending, and will not send it again | Not failed: drop the write, take the server's state, tell the agent why (16 Oct 2026 entry) |
| Any other `4xx`, including `409 DUPLICATE_REQUEST` and `409 ALREADY_RAISED` | The server refused it; retrying won't help | Mark the item and the row `failed`, show the message in Sync Status, carry on with the rest |
| `401` | Session expired | Stop. Resume after login |
| `5xx`, timeout, no network | Temporary | Stop. Retry after 5 s, 30 s, 2 min, then every 10 min |

### Rules that keep the order safe

- **An item waits while anything it refers to has failed.** A collection naming a ragpicker created offline refers to that ragpicker's id; if the ragpicker failed, the collection waits instead of failing too. Store these ids in `outbox.refs` when queueing.
- **An item waits for its photos.** It is not sent until every photo in `outbox_photos` is uploaded.
- **Sync Status shows every failed item** with the server's message, and two buttons: retry, or discard my change.
- **Discarding a failed change** marks the row so the next `/bootstrap` puts the server's version back. Simplest: delete the local row if it was never on the server; otherwise set `sync_state = 'synced'` and let the next page overwrite it.

### Merging queued writes

- A **draft save** for an id that already has an unsent draft save: replace the queued body instead of adding a second item.
- A **submit** is queued: drop any unsent draft saves for that id.
- A **discard** is queued and the draft was never sent: drop both. Nothing reaches the server.

### Ids and reference numbers

Every record has two identities, and the app treats them differently.

- **`id`** is a uuid v4 **the app makes** the moment it creates anything, online or not, and sends in the URL (`PUT /…/{id}`). Use it for every link between rows, photos and outbox items straight away. Never wait for the server to give an id: a record made offline (say a new ragpicker) has to be usable at once (picked in a collection made offline), and a retried `PUT` with the same id lands on the same record instead of making a second one.
- **`number`** is what people read out, write down and search by. Only the collection slip number is built on the phone, because the slip prints with no signal. Every other number comes from the server.

| Record | Number | Made by |
| --- | --- | --- |
| Collection | `AAN-261005-07-012`: centre, IST day, your agent number at the centre, your count that day | **The app**, at submit (`slip_number`) |
| Expense | `AAN-EXP-261005-001` | Server |
| Transfer, sale | `AAN-TRF-261005-001`, `AAN-SEL-261005-001` | Server |
| Cash request | `AAN-CSH-261005-001` | Server |
| Category request | `AAN-CAT-261005-001` | Server |
| Task | `AAN-TSK-261005-001` | Server |
| Agent request | `AAN-REQ-261005-001` | Server |
| Ragpicker | `AAN-RPK-0001` | Server |
| MRF person | `AAN-MRF-0001` | Server |
| Vehicle | `SUR-VEH-0001` (the company's code: a van can move between centres) | Server |

A server number arrives in the write's response, and in the `number` column of that row on the next `/bootstrap`. Until then the column is `null`: show **Not synced yet** where the number goes, and never make up a placeholder number on the phone. Numbers are unique within the company and never reused, so it is safe to search and link by them.

### Slip numbers

The collection slip number is the only reference number the app makes, because the slip is printed or shared with the giver the moment Submit is pressed, usually with no signal. The server checks it when the collection arrives.

| Part of `AAN-261008-07-012` | Means | The app takes it from |
| --- | --- | --- |
| `AAN` | The centre's code | `centers.code` (set by the admin) |
| `261008` | The IST day Submit was pressed, `YYMMDD` | The same instant as `collectedAt`, in IST whatever the phone's time zone |
| `07` | This agent's number at this centre, 01–99 | `me.centers[].agentNumber`, given by the server when the user is placed there |
| `012` | This agent's count at this centre that IST day, 001–999 | `me.centers[].slipCounter.lastCount` + this phone's own slips today |

- **Unique offline.** Two agents differ in agent number, one agent's count only goes up, and the date separates days. The count starts again at 001 at midnight IST.
- **Made once, at the first Submit.** A draft has none, so a discarded draft uses none. Retries, reprints and the resubmit of a rejected collection keep the same number and `collectedAt` (`SLIP_NUMBER_CHANGED` otherwise). A refused submit keeps its number too: the count never goes back.
- **Reinstalls and new phones.** `slipCounter` is the highest count the server holds for this agent today. The app keeps the higher of that and its own, so a reinstalled phone carries on from 013, never back to 001.
- **The one repeat.** The same agent offline on two phones the same day can print one number twice. The server accepts both and flags the second for the admin; keep one phone per agent.
- **Block Submit and say why** when the centre has no code, the agent has no number at the centre, or the day's count would pass 999.
- **Server checks** (`422`, field `slipNumber`, each an app bug): `INVALID_SLIP_NUMBER`, `SLIP_CENTER_MISMATCH`, `SLIP_AGENT_MISMATCH`, `SLIP_DATE_MISMATCH`.

The SQL that builds it inside the Submit transaction, and the test cases the backend also runs, are under *Agent screens → Slip numbers* in Doc.

### The writes

The app makes every id with `uuid v4` (see *Ids and reference numbers* above), so sending the same request twice never creates two records.

| Action | Call | Role |
| --- | --- | --- |
| Save a draft collection | `PUT /collections/{id}` | Agent |
| Submit or resubmit a collection | `POST /collections/{id}/submit` | Agent |
| Discard a draft | `DELETE /collections/{id}` | Agent |
| Approve / reject a collection | `POST /collections/{id}/approve`, `/reject` | Supervisor |
| Approve several collections at once (18 Dec 2026) | `POST /collections/approve` | Supervisor |
| Pay a collection marked Pending (18 Dec 2026) | `POST /collections/{id}/pay` | Agent (own), Supervisor (any at their centres) |
| Report a print of a slip (18 Dec 2026) | `PUT /collection-prints/{id}` | Agent, Supervisor |
| Log an expense | `PUT /expenses/{id}` | Agent |
| Decide an expense | `POST /expenses/{id}/decide` | Supervisor |
| Ask for cash | `PUT /cash-requests/{id}` | Agent |
| Decide a cash request | `POST /cash-requests/{id}/decide` | Supervisor |
| Ask for a new expense category | `PUT /expense-categories/requests/{id}` | Agent |
| Decide a category request | `POST /expense-categories/requests/{id}/decide` | Supervisor |
| Confirm cash received | `POST /wallet/entries/{id}/confirm` | Agent |
| Raise a transfer | `PUT /transfers/{id}` | Agent |
| Dispatch a transfer (Submit Transfer, both screens in one call) | `POST /transfers/{id}/handover` | Agent |
| Approve / refuse a transfer | `POST /transfers/{id}/approve`, `/reject` | Supervisor |
| Assign a task | `PUT /tasks/{id}` | Supervisor |
| Complete a task | `POST /tasks/{id}/complete` | Agent |
| Cancel a task | `POST /tasks/{id}/cancel` | Supervisor |
| Raise a request | `PUT /requests/{id}` | Agent |
| Answer a request | `POST /requests/{id}/answer` | Supervisor |
| Add / edit / switch off a ragpicker | `PUT`, `PATCH /ragpickers/{id}`, `POST …/status` | Both |
| Add / edit / switch off an external labourer (24 Dec 2026) | `PUT`, `PATCH /external-labour/{id}`, `POST …/status` | Both |
| Add / edit / switch off an MRF person | `PUT`, `PATCH /mrf-people/{id}`, `POST …/status` | Supervisor |
| Add / edit / switch off a vehicle | `PUT`, `PATCH /vehicles/{id}`, `POST …/status` | Supervisor |
| Save item order for a centre | `PUT /item-config` | Agent |
| Mark a notification read | `POST /notifications/{id}/read` | Both |
| Mark every notification read | `POST /notifications/read-all` | Both |
| Register the handset for push, or refresh its token | `POST /devices` | Both |
| Stop push to this handset (on sign-out) | `DELETE /devices/{token}` | Both |
| Sign out (online; the app forgets its token either way) | `POST /auth/logout` | Both |

**Approving a transfer:** pick the destination from the `destinations` table, leaving out the transfer's own `center_id`, and send `destinationFacilityId` plus an optional `vehicleArrivalTime`. Until the answer lands, show the transfer as approved locally. Refusing takes a `reason` of at least 3 characters, which the agent sees as written.

**Close the day is the one exception:** `POST /centers/{id}/day-close` is online-only, and only when the outbox is empty. Show `GET /centers/{id}/day-close` first: it says whether the day can close, and why not (`BEFORE_LOCK_TIME`, `ALREADY_CLOSED`; open drafts no longer stop it, 30 Oct 2026). It checks today's collections, so it must see all of them.

## Photos

A photo is saved on the phone the moment it is taken, uploaded separately, and the record that uses it waits in the outbox until it is up.

### Taking a photo

1. **Compress at capture.** Longest side 1600 px, JPEG quality 70. A 3–4 MB camera photo becomes roughly 200–400 KB, which is what makes uploads on field networks bearable.
2. **Save it to the app's documents folder** (`getApplicationDocumentsDirectory`), never the temp or cache folder: the OS may empty those without asking.
3. **Add a `photos` row**: a new `uuid`, the file path, `status = 'local'`, what it belongs to (`owner_table`, `owner_id`, `field`), and when and where it was taken (`captured_at`, `gps_lat`, `gps_lng`, `gps_accuracy_m`; 23 Dec 2026). The time and place are those of the capture; with no location fix they stay null, and the camera never waits for one.
4. The record points at the photo by that local id until it is uploaded.

### Uploading

The uploader runs before the outbox sender, every time the sender runs.

1. Take up to 20 photos with `status` `local` or `failed`.
2. `POST /uploads/batch` once for all of them → an `uploadUrl` and a `fileUrl` for each, in the order sent.
3. `PUT` each file's bytes to its `uploadUrl`.
4. Mark each photo `uploaded` and store its `fileUrl` in `remote_url`.

**Ask for upload URLs just before uploading, never at capture.** They expire after 15 minutes.

Send the `purpose` that matches where the photo is used: `COLLECTION_LINE`, `COLLECTION_HANDOVER`, `RAGPICKER`, `MRF_PERSON`, `EXTERNAL_LABOUR`, `EXPENSE_RECEIPT`, `TASK_COMPLETION`, `REQUEST` or `TRANSFER_HANDOVER`. It decides the folder the photo is stored in.

### Showing a photo

Records from `/bootstrap` carry their photos as lists of URLs. For each URL:

- A `photos` row with that `remote_url` and a file still on disk → show the local file.
- Otherwise → load the URL through a disk image cache such as `cached_network_image`.

**Supervisors:** after each `/bootstrap`, pre-load the photos of collections waiting for verification at their centres. Those are the ones they must look at, possibly offline. Everything else loads when opened.

**Item pictures:** every row of `items` carries `image_url`, the picture an admin set for that material (or `null`). The collection screen shows it beside the item, and a tap opens it full size. Download each one after `/bootstrap` (again only when its URL changes) and show the saved file, so it works offline. With no picture, show the item's `colour`.

### Clean-up

Delete a local photo file 7 days after it was uploaded; the URL still works. **Never delete a photo that isn't uploaded yet.**

## Drafts

A draft is saved to SQLite on every change and backed up to the server in the background, so it survives a reinstall and comes back through `/bootstrap`.

- **Locally** a draft is a `collections` row with `status = 'DRAFT'`, plus its `collection_items`.
- **Backup** is an outbox item, `PUT /collections/{id}` with the draft so far. Queue one when the agent moves between steps and when the app goes to the background, not on every keystroke. Queued saves merge (see Sync), so there is never more than one waiting per draft.
- **Photos in a draft:** a draft save sends only photos already uploaded. It does not wait for the rest. The next save includes more as the uploader catches up. A photo that was never uploaded is lost if the app is removed first; nothing can prevent that.
- **Submit** is `POST /collections/{id}/submit` with the whole collection. It replaces any queued saves, and it does wait for every photo.
- **Discard** is `DELETE /collections/{id}`. If the draft never reached the server, just delete it locally and drop its queued saves.
- **After a reinstall** the first download returns the user's own drafts, photos as URLs. Nobody else ever sees a draft, supervisors included.
- **Slip numbers** are still built on the phone at submit, from `my_centers.agent_number` and `slip_last_count`, exactly as today.
- **A rejected collection** is edited and submitted again with the same id and slip number.

## Totals and counts

Counts are plain queries on SQLite. Money and stock start from a server figure and are adjusted for your own unsent writes, so they stay right offline.

### Counts — the home tiles

The count queries are in Doc: Agent screens → Home and Supervisor screens → Home. "Collected Today" and the supervisor's Agent status leave rejected collections out, as the server does (30 Dec 2026).

### Wallet balance

The server sends each center's balance in `center_balances`. An expense and a paid collection both take money out the moment they are submitted, so subtract the ones still in your outbox. A collection marked Pending takes nothing until it is paid; a payment still in the outbox is subtracted (18 Dec 2026):

The `balance_now` query is in Doc: Agent screens → Wallet.

The three "today" figures on the Wallet screen (cash in, paid out, spent) count each entry on the day the office counts it on, `wallet_entries.counts_on`, not on the time it was made (30 Dec 2026): after End My Day, later money shows in the balance at once and under "today" from the next day.

### Stock in hand

Same idea: the server's figure in `stock`, plus what your unsent collections brought in. A handover takes stock out the same way once it is recorded. A new transfer may ask only for what is free: that figure, less what the center's open transfers (waiting or approved) already ask for (Changelog, 8 Oct 2026 part 2).

The `qty_now` query is in Doc: Agent screens → Transfers.

`stock` holds no time, so show no "Just now" or other "updated" label beside a material (30 Dec 2026).

When anything is still pending, show a small "includes changes not yet synced" note under the figure. The server's exact number arrives with the next `/bootstrap` after the outbox empties.

## The SQLite schema

One set of tables serves every role. There is **no role column on any record**: the role lives only in the queries.

| Group | Tables | How `/bootstrap` sends them |
| --- | --- | --- |
| Who I am | `my_roles`, `my_centers` | Whole, from `me`, every call |
| Reference | `centers`, `items`, `center_channels`, `center_items`, `vehicles`, `mrf_people`, `ragpickers`, `external_labour`, `expense_categories`, `center_people`, `destinations` | `replace` — the whole set when anything in it changed |
| Records | `collections`, `collection_items`, `expenses`, `cash_requests`, `category_requests`, `transfers`, `transfer_items`, `tasks`, `requests`, `wallet_entries`, `day_closes`, `notifications`, `center_balances`, `stock` | `upserts` + `deletes` |
| Phone only | `sync_meta`, `photos`, `outbox`, `outbox_photos` | Never |

`center_people` comes only to someone who hands out tasks. Switched-off vehicles, people and categories are sent too, with `is_active = 0`: pickers show only active rows, the rosters' Deactivated tabs show the rest, and an old expense still names its category.

**The full schema now lives in Doc**: every `CREATE TABLE` and index, the queries that apply a `/bootstrap` page, the outbox and photo queries, and the query behind every agent, supervisor and common screen. Keep this guide for the why; use that doc for what to type.

These columns are exactly what `/bootstrap` sends: each table has a schema in Swagger under `GET /bootstrap`, and the server's tests check every row of a real response against it. A task has no completion-note column because the server does not store one yet (see the last section).

## Edge cases

| Case | What happens | App does |
| --- | --- | --- |
| A supervisor rejects a slip while the agent is offline | The next `/bootstrap` brings `REJECTED` and the reason | Nothing special. The server always wins on status |
| A supervisor approves something another supervisor already decided | `409 NOT_PENDING` | Treat as done; the next `/bootstrap` shows who decided |
| Two people edit the same ragpicker offline | The last one to reach the server wins | Nothing special. Rare for directory data |
| **Admin adds or removes a centre, or a role** | `me.scopeKey` changes | **Reset**: send the outbox, then empty every server table except rows that are `pending` or `failed`, delete the cursor, and do a first download |
| Session expires while offline | Nothing, until the phone is online | Keep working and queueing. On the next `401`, go to login; the outbox sends after login |
| The same user logs in again | — | Keep everything |
| **A different user logs in on this phone** | — | **Wipe everything**: all tables, the outbox, the photo files |
| Logout | — | Warn if the outbox isn't empty ("3 changes not yet synced will be lost"). Then wipe |
| App killed while sending | The request may or may not have landed | Resend on restart. Every write is safe to send twice |
| Upload URL expired | `PUT` to S3 fails with `403` | Set the photo back to `local`; the next run asks for a fresh URL |
| Disk filling up | — | Nothing to trim by date: the server sends closed records that aged out of the window as `deletes` (see The cursor). Only free photo files: an uploaded photo's local file can go once nothing in the outbox needs it. |
| Close the day with items still in the outbox | The server can't see them yet | Disable the button until the outbox is empty, and say why |

## What works today and what is coming

The outbox, photos and schema can be built now against endpoints that already exist. Only the new `/bootstrap` needs a stand-in until it ships.

| Piece | State | Until it ships |
| --- | --- | --- |
| Login: `send-otp`, `verify-otp` | Built | — |
| **`GET /bootstrap`**: change-number cursor, `me` block, the tables above | **Built** | — |
| Every write in the Sync table, each with an id the app makes | Built | — |
| `POST /uploads/batch` and the upload purposes | Built | — |
| No role header; each role with its own `modules` | Built | — |
| gzip on every response | Built | Nothing to do: Dart handles it |
| `/sync/changes` and the old nested `/bootstrap` | Removed | — |
| A task's completion note, stored on the task | Not yet: today it only reaches the supervisor's notification | Show the note from the notification |
| Supervisor transfer approve / reject on mobile | Built | — |
| The live signal while the app is open (Socket.IO, 29 Dec 2026 entry) | Built on the server; switched on after the next server release | Refresh on open, reconnect and pull-to-refresh, which all stay anyway |

Suggested order on the app side: schema and the apply logic first (against the fixture), then the outbox, then photos, then roles and switching.

## APIs by role

Every call the app makes falls in one of three groups. Swagger shows the same label in each operation's title, `[Agent API]`, `[Supervisor API]` or `[Common API]`, and in an `x-api-audience` field. Calls marked **Not used by the app** are left out here.

### Agent APIs

| Call | What it does |
| --- | --- |
| `PUT /item-config` | Save which items show on a channel, and their order |
| `PUT /collections/{id}` | Back up a draft collection |
| `POST /collections/{id}/submit` | Submit a collection, or resubmit a rejected one |
| `DELETE /collections/{id}` | Discard a draft |
| `POST /collections/{id}/pay` | Pay a collection marked Pending: Cash or UPI and when (18 Dec 2026) |
| `PUT /collection-prints/{id}` | Report a print of a slip; later prints say "Duplicate copy N" (18 Dec 2026) |
| `POST /wallet/entries/{id}/confirm` | Confirm cash sent to the center arrived |
| `PUT /expenses/{id}` | Log an expense |
| `PUT /cash-requests/{id}` | Ask for cash |
| `PUT /expense-categories/requests/{id}` | Ask for a new expense category |
| `GET /centers/{centerId}/day-close` | Can today be closed, and the day's summary (online) |
| `POST /centers/{centerId}/day-close` | Close the day (online) |
| `PUT /transfers/{id}` | Raise a stock transfer, up to the free stock (OVER\_STOCK above it) |
| `POST /transfers/{id}/handover` | Dispatch a transfer: vehicle number, driver, loaded weight, bales, vehicle and weighbridge photos, in one call |
| `POST /tasks/{id}/complete` | Mark a task done |
| `PUT /requests/{id}` | Ask the supervisor for something |

### Supervisor APIs

| Call | What it does |
| --- | --- |
| `POST /collections/{id}/approve` | Approve a collection |
| `POST /collections/approve` | Approve several collections at once, `{ ids }` (18 Dec 2026) |
| `POST /collections/{id}/pay` | Pay any collection marked Pending at their centres (18 Dec 2026) |
| `POST /collections/{id}/reject` | Reject a collection, with a reason |
| `POST /expenses/{id}/decide` | Approve or reject an expense |
| `POST /cash-requests/{id}/decide` | Send or refuse cash |
| `POST /expense-categories/requests/{id}/decide` | Approve or refuse a new category |
| `POST /transfers/{id}/approve` | Approve a transfer: destination and truck time. Can answer OVER\_STOCK when other open transfers already claim the stock |
| `POST /transfers/{id}/reject` | Refuse a transfer |
| `PUT /tasks/{id}` | Assign a task |
| `POST /tasks/{id}/cancel` | Call a task off |
| `POST /requests/{id}/answer` | Answer an agent's request |
| `PUT` / `PATCH /mrf-people/{id}` | Add or edit an MRF person |
| `POST /mrf-people/{id}/status` | Deactivate or reactivate an MRF person |
| `PUT` / `PATCH /vehicles/{id}` | Add or edit a D2D vehicle |
| `POST /vehicles/{id}/status` | Deactivate or reactivate a vehicle |

### Common APIs (both roles)

| Call | What it does |
| --- | --- |
| `POST /auth/send-otp` | Ask for a login code |
| `POST /auth/verify-otp` | Sign in with the code |
| `POST /auth/logout` | Sign out |
| `GET /bootstrap` | Download everything, then the changes |
| `POST /uploads/batch` | Upload URLs for waiting photos |
| `PUT` / `PATCH /ragpickers/{id}` | Add or edit a ragpicker |
| `POST /ragpickers/{id}/status` | Deactivate or reactivate a ragpicker |
| `PUT` / `PATCH /external-labour/{id}` | Add or edit an external labourer (24 Dec 2026) |
| `POST /external-labour/{id}/status` | Deactivate or reactivate an external labourer |
| `POST /notifications/{id}/read` | Mark one notification read |
| `POST /notifications/read-all` | Mark all notifications read |
| `POST /devices` | Register the handset for push |
| `DELETE /devices/{token}` | Stop push to this handset |

A person who holds both roles may call all three groups. The server judges each call on every role the account holds, so the label says which screens call it, not who is allowed.

## Supervisor transfer screens (copy the manager's CM-M03)

The supervisor approves and rejects transfers and arranges the truck. Copy the manager's **CM-M03 Transfer Requests** module into the supervisor app and make exactly the changes below; everything not mentioned stays as designed. Words in quotes are the exact text to show. Every list and form has its SQL in the SQLite doc (*Supervisor screens → Transfers*), and every write its transaction, body and answers under *8 Oct 2026 (part 4)* there. All of it is live in the API.

**Show it only when allowed.** The drawer entry and the home tile appear only when the active SUPERVISOR role's `roles[].modules` contains `TRANSFERS`.

### Screen 1 — Transfer Requests (from "CM-M03 Transfer Requests" and "… Empty")

- **Title:** "Transfer Requests" (keep).
- **Search** (placeholder "Search by number or name"): matches `transfers.number` or `requested_by_name`.
- **Chips, in this order:** "All" · "Pending" · "Approved" · "Dispatched" · "Closed". Open on **Pending**. Each chip shows its count. Pending = `REQUESTED`; Approved = `APPROVED`; Dispatched = `DISPATCHED`; Closed = `RECEIVED` and `REJECTED`; All = every status.
- **Card, top to bottom:**
  1. The number (`number`, e.g. "AAN-TRF-261008-001"), replacing "#TRF-2026-089". For a sale (`type = 'SELL_ITEM'`) add a grey "Sale" label beside it.
  2. "From : *centre name*" (keep).
  3. **Replace "Total : 1200.60 KG"** with the item and quantity: "*PET Bottles* · *270 KG*", the item name in its colour (`items.colour`).
  4. **"To : *destination\_name*" only when the status is Approved, Dispatched or Received.** Never on Pending or Rejected cards.
  5. Date and time raised (`requested_at`, IST, e.g. "22 Oct • 11:15 AM") (keep).
  6. **Status chip:** Pending (amber) · Approved (green) · Dispatched (blue) · Received (green) · Rejected (red). When `rejection_reason` starts with "Cancelled after approval:", show "Cancelled" (red) instead of Rejected.
  7. When `vehicle_differs = 1`: a small amber "Different truck" label under the status.
- **Tap a card:** Pending → Screen 2. Approved → Screen 7. Dispatched or Received → Screen 8. Rejected or Cancelled → Screen 9. A sale opens Screen 7 or 8 with no buttons.
- **Empty:** "No Transfer Request Found" (keep).

### Screen 2 — Transfer Request Details, pending (from "CM-M03 Transfer Requests Pending")

- **Request Information, in this order:**
  - "From Location": the centre name.
  - **"Available Stock" → "Stock in hand"**: `qty_now` with the unit.
  - **Add "Free to send"**: `qty_free` with the unit.
  - "Request Date & Time": `requested_at`.
  - "Requested By": `requested_by_name`.
  - **Add "Estimated trip cost"**: `estimated_expense` as "₹ 1,200". Leave the row out when it is null.
  - **"Request Status": "Waiting for your approval"** (amber), replacing "Waiting for Collection Manager".
- **Items to Transfer:** keep (item in its colour, quantity with unit). When the quantity is more than Free to send, show under it in red: "Other open transfers already claim this stock. Approving will be refused; reject one of them first."
- **Buttons: "Reject"** (keep) **and "Dispatch" → "Approve"**. Approve opens Screen 3; Reject opens Screen 6.

### Screen 3 — Select Destination, step 1 of approving (from "CM-M03 Transfer Requests Choose Destination")

- **Top card:** the centre's name and "Current Location", replacing "EERL - Surat East Zone".
- **"Where should this stock be transferred?"**: one card per row of `destinations`, leaving out the centre the stock leaves from. Each card shows **the name only: remove "12 KM away", "2 hours to reach" and their icons.**
- **Add under the list:**
  - "Truck expected": date and time picker, optional, IST. Helper: "Leave it empty if the trip is not booked yet."
  - "Note": optional, up to 255 characters.
- **Footer:** "*540.00 KG*" | "*₹1,960*" (keep): the quantity asked and the estimated trip cost (leave the amount out when null).
- **Buttons:** keep **"Arrange Vehicle"** as the only button, full width; **remove "Submit"**. It goes to Screen 4. With no destination picked: "Choose where the material is going."

### Screen 4 — Arrange Vehicle (from "CM-M03 Arrange Vehicle & Approve")

- **"Select Vehicle For Transfer \*"**: a dropdown of the `transfer_vehicles` rows, company trucks first. Each option reads "*GJ-05-EE-1001* · Company truck" or "*GJ-05-HR-2002* · Hired from *Shree Ram Transport*" ("· Hired" when there is no transporter). The last option is always **"Other hired truck"**. When the list is empty, only "Other hired truck" is offered.
- **Under the dropdown, by choice:**
  - **Company truck:** the line "Company truck: no fee." and "Capacity *3,000* KG" when known. No fee field.
  - **Hired truck from the list:** "Truck fee (₹) \*" (number, 0 or more, 2 decimals at most) and the capacity when known.
  - **Other hired truck:** "Vehicle number \*" (saved in capitals), "Transporter" (optional) and "Truck fee (₹) \*".
- **"Items to Transfer":** keep.
- **"Approve & Confirm":** checks, then queues the approval (SQLite doc, part 4 §3) and opens Screen 5. Messages: no truck → "Choose the truck that will take it."; no fee → "Enter the fee in rupees for this hired truck."; bad number → "Enter the number as on the plate."

### Screen 5 — Approved popup (from "CM-M03 Approved Success")

- **Title:** "#TRF-2026-089 Request Dispatched!" → "*AAN-TRF-261008-001* approved".
- **Text:** "Vehicle GJ-05-BX-1234 is in transit. Awaiting Response by Warehouse Supervisor." → "*Amit Sharma* will send it to *Bhatar Recycling Plant*. Truck *GJ-05-EE-1001*, expected *10 Oct, 10:00 AM*." With no truck time: "… Truck *GJ-05-EE-1001*; time to be told."
- **Offline** (the approval is still in the outbox): add the line "It will send when you're back online."
- **"Back to Requests":** keep.

### Screen 6 — Request Reject (from "CM-M03Transfer Request Reject Reason" and "… Fill Details")

- **Title:** "Request Reject" → "Reject transfer".
- **"Reason for Reject \*"** with the four boxes (keep): "No Vehicle Available", "Insufficient Yard Capacity", "Incorrect Material / Weight Details", "Other". Use the label "Reason for Reject \*" on both screens.
- **"Remarks"** (keep, max 150). **Replace the sample text** in the design: it talks about an expense.
- **Rule:** at least one box ticked; "Other" needs Remarks. Message: "Choose a reason, or write one under Remarks."
- **What is sent (23 Oct 2026):** `reason` = the ticked labels joined with ", ", e.g. "No Vehicle Available, Incorrect Material / Weight Details"; `remarks` = the Remarks box, apart, e.g. "All yard trucks are out, try after 2 PM.", or `null` when empty. Before 23 Oct the server refused `remarks` and they were joined into the reason.
- **"Confirm Rejection":** keep; queues the rejection (part 4 §4) and returns to Screen 1.
- **Toast:** "Collection Rejected! Collection #TRF-2026-089 rejected." → "Transfer rejected" / "*AAN-TRF-261008-001* rejected."

### Screen 7 — Transfer Request Details, approved (from "CM-M03 Transfer Requests Pending-1")

- **Request Information, in this order:**
  - **"Vehicle" → "Truck"**: `planned_vehicle_number`; second line "Company truck" or "Hired from *transporter\_name*"; third line "Capacity *3,000* KG" when the truck is in `transfer_vehicles` and has a capacity. Replaces "Truck (Capacity 3000 KG)".
  - **Add "Truck fee"**: "₹ *1,800*" (`transfer_fee`), or "No fee (company truck)".
  - **"From Location": the centre name**, replacing "National Highway 8, 24 KM away".
  - "To Location": `destination_name`.
  - **Add "Truck expected"**: `truck_expected_at`, or "Not booked yet".
  - **Remove "Available Stock"** on this screen.
  - "Request Date & Time", "Requested By": keep.
  - **Add "Approved by"**: "*decided\_by\_name* • *approved\_at*".
  - **"Request Status": "Vehicle Dispatched by Collection Manager" → "Approved: waiting for the truck"** (green).
- **No buttons.** Changes after approval (destination, time, truck, cancel) are made by the admin on the web.

### Screen 8 — Transfer Request Details, dispatched or received (from "CM-M03 Transfer Requests Approved By Warehouse Supervisor")

- **"Request Status": "Transfer Completed" → "Dispatched"** (blue) when `DISPATCHED`, **"Received"** (green) when `RECEIVED`.
- **Request Information:** as Screen 7 (Truck arranged, Truck fee, From, To, Truck expected, Requested, Approved by).
- **Items to Transfer:** add a right-hand column **"Loaded"**: `transfer_items.dispatched_qty`.
- **The cards under it:**
  - **"Vehicle number" → "Truck loaded"**: `vehicle_plate`, with an amber **"Different truck"** label when `vehicle_differs = 1`.
  - **"Driver Detail" → "Driver"**: `driver_name`.
  - **Add "Loaded weight"**: `dispatched_weight` KG. **Add "Bales / boris"**: `bale_count`, or "—". **Add "Loaded at"**: `handed_over_at`.
  - **"Vehicle Photo" → "Vehicle photos"**: every URL in `vehicle_photo_urls`.
  - **Add "Weighbridge photos"**: every URL in `weighbridge_photo_urls`; leave the card out when the list is empty.

### Screen 9 — Rejected summary (from "CM-M03 Transfer Requests Rejected Summary" and "… Rejected Summary In Closed")

- **"Request Status": "Rejected By Collection Manager" → "Rejected by *decided\_by\_name*"** (red). When `rejection_reason` starts with "Cancelled after approval:", show "Cancelled by *decided\_by\_name*" instead.
- **"Reason for Reject" card:** "Reason : *rejection\_reason*", then "Remarks : *rejection\_remarks*" on its own line when there are any (23 Oct 2026). Hide the Remarks line when it is empty.
- **On the list ("… In Closed"):** rejected cards show no "To" line (Screen 1, rule 4).

### Screen 10 — Home and drawer

- **Drawer:** add "Transfer Requests" directly under "Facility Stock".
- **Home:** add the tile "Pending Transfers *5*": the count of `REQUESTED` transfers at the supervisor's centres (*Supervisor screens → Home* in the SQLite doc). Tapping it opens Screen 1 on Pending.
- **Do not copy** the manager's OTP approval, Sales or zone selector: they are not the supervisor's.

### On the agent's side (AG-M06)

- **Approved card and detail:** add "Truck *GJ-05-EE-1001*" (`planned_vehicle_number`) beside the truck time. Never show a fee: it is null on the agent's phone.
- **Vehicle Details:** the vehicle number opens already filled with the arranged truck (query in part 4 §6). The agent changes it only if a different truck came; that is accepted and flagged for the supervisor.
- **No "Loaded at" time on the dispatch form (30 Dec 2026):** `handedOverAt` is the moment Submit Transfer is pressed. "Loaded at" is only the label on Transfer Request Details that shows `handed_over_at` afterwards.
- **Status text:** "Waiting for Collection Manager" → "Waiting for supervisor"; "Rejected By Collection Manager" / "Approved By Warehouse Supervisor" → "Rejected by *name*" / "Approved by *name*" (`decided_by_name`).

## Validation rules (28 Oct 2026)

Check a form before it saves, and before anything goes into the outbox, so the agent sees a problem at once instead of a refusal later. These tables are generated from the server's own request schemas (`npm run validation:mobile` in the backend), so they are the rules the server applies. They cover every fixed-point write.

Each API has up to three parts:

- **The table: field rules.** Required, type, length, range, decimal places, allowed values. Use them as form validators. Lengths count after spaces are trimmed from both ends. An optional field may be left out or sent as `null`; `null` never clears a value. "Required: Yes (choice 2)" means required when that shape is sent.
- **Check before saving: rules across fields.** Rules that depend on another field or on what is in SQLite: the collection type, prices and payment at the centre, the wallet balance, free stock. Check them before Save or Submit.
- **The server may still refuse it with:** refusals only the server can judge, such as a name someone else took or a record that moved on. Show `error.details[].message` against `details[].field` (`lines.2.amount` is the third line's amount); without `details`, show `error.message`.

Every API can also answer `400 VALIDATION_ERROR` (one `details` entry per field), `401` (sign in again), `403 ACCOUNT_SUSPENDED`, `409 NO_CENTER_ASSIGNED` and `500` (safe to retry); see **Errors** under *The /bootstrap contract*.

### Auth

#### `POST /auth/send-otp`

\[Common API\] Request a login OTP

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `phone` | Yes | Text | 10 digits starting 6–9, with or without `+91`; spaces are ignored. Stored and returned as `+919876543210`. |

**The server may still refuse it with:**

- **403** `ACCOUNT_SUSPENDED` — The account is suspended, or its phone app access is switched off (18 Dec 2026).
- **404** `PHONE_NOT_REGISTERED` — Nobody has this number, or it is in no company yet (18 Dec 2026). Show the message and stay on the number screen.
- **409** `NO_OTP_RECIPIENT` — No supervisor is set for this account, so no code can be sent.
- **429** `RATE_LIMIT_EXCEEDED` — Too many requests from this device. Wait and retry.

#### `POST /auth/verify-otp`

\[Common API\] Verify the OTP and start a session

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `phone` | Yes | Text | 10 digits starting 6–9, with or without `+91`; spaces are ignored. Stored and returned as `+919876543210`. |
| `otp` | Yes | Text; exactly 6 characters; must match `^\d{6}$` |  |

**The server may still refuse it with:**

- **401** `INVALID_OTP` — Wrong, expired or destroyed code. The same response for all three.
- **429** `RATE_LIMIT_EXCEEDED` — Too many sign-in attempts from this network (30 in 15 minutes). Wait and retry.

#### `POST /auth/logout`

\[Common API\] Log out

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `global` | No | `true` or `false`; left out: `false` |  |

### Bootstrap & Reference Data

#### `PUT /item-config`

\[Agent API\] Save which items show, and their order, for one collection type at one center

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `centerId` | Yes | UUID | The center selected in the app. One of the agent’s centers, else `403`. |
| `collectionChannel` | Yes | One of `MRF`, `D2D`, `RAMP` | Inbound channel handled by the collection point agent |
| `tab` | No | One of `PLASTIC`, `NON_PLASTIC` |  |
| `items` | Yes | List of entries; at least 1 |  |
| `items[].itemId` | Yes | UUID |  |
| `items[].isSelected` | Yes | `true` or `false` |  |
| `items[].sortOrder` | Yes | Whole number; at least 0 | 0-based position |

**Check before saving:**

- Send the whole tab: every item on it, each once, with `sortOrder` unique within the save.
- Every item must be on the `tab` being saved (Plastic or Non-Plastic, from `items.material_type`).

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **422** `DUPLICATE_SORT_ORDER` — Two items have the same `sortOrder`. `details[0].field` is `sortOrder`.
- **422** `INVALID_ITEMS` — None of the item ids exist for this company.
- **422** `WRONG_TAB` — An item sent is not on the `tab` being saved. `details[0].field` names it.

### Ragpicker Directory

#### `PUT /ragpickers/{id}`

\[Common API\] Add a ragpicker

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `centerId` | Yes | UUID | The center selected in the app. One of the agent’s centers, else `403`. |
| `name` | Yes | Text; 2–255 characters | Required, 2–255 characters. Unique per center: a duplicate is `409 DUPLICATE_NAME` with `details[0].field = "name"`. |
| `phone` | No | Text | Optional (23 Dec 2026). 10 digits starting 6–9. Left out or null: none on a new person, unchanged on one that exists. An empty string removes it. |
| `altPhone` | No | Text | Optional: a second number (a son’s, a wife’s). Needs `altPhoneRelation`; not the same as `phone`. Left out or null keeps it; an empty string removes it and the relationship. |
| `altPhoneRelation` | No | One of `WIFE`, `HUSBAND`, `SON`, `DAUGHTER`, `FATHER`, `MOTHER`, `BROTHER`, `SISTER`, `RELATIVE`, `FRIEND`, `OTHER` | Whose the alternative number is: `WIFE`, `HUSBAND`, `SON`, `DAUGHTER`, `FATHER`, `MOTHER`, `BROTHER`, `SISTER`, `RELATIVE` (other relative), `FRIEND` (friend or neighbour), `OTHER`. |
| `idNumber` | No | Text; up to 100 characters |  |
| `photoUrl` | No | URL |  |

**Check before saving:**

- The name must not already be listed at this centre (any `ragpickers` row with the same `center_id`, ignoring case).
- `photoUrl`: a `fileUrl` from `POST /uploads/batch`, uploaded by this user.
- No mobile is needed. `altPhone` and `altPhoneRelation` go together (both or neither), and `altPhone` must differ from `phone` (compare the last 10 digits).

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **409** `DUPLICATE_NAME` — Someone with this name is already listed at this center. `details[0].field` is `name`.
- **422** `RELATION_NEEDED` — `altPhone` without `altPhoneRelation` (`details[0].field = "altPhoneRelation"`).
- **422** `NUMBER_NEEDED` — `altPhoneRelation` without `altPhone` (`details[0].field = "altPhone"`).
- **422** `SAME_AS_MOBILE` — The alternative number is their own mobile (`details[0].field` = `altPhone`, or `phone` when only the mobile was sent).

#### `PATCH /ragpickers/{id}`

\[Common API\] Edit a ragpicker

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `name` | No | Text; 2–255 characters |  |
| `phone` | No | Text | Left out or null keeps it; an empty string removes it. |
| `altPhone` | No | Text | A second number (a son’s, a wife’s). Needs `altPhoneRelation`; not the same as `phone`. Left out or null keeps it; an empty string removes it and the relationship. |
| `altPhoneRelation` | No | One of `WIFE`, `HUSBAND`, `SON`, `DAUGHTER`, `FATHER`, `MOTHER`, `BROTHER`, `SISTER`, `RELATIVE`, `FRIEND`, `OTHER` | Whose the alternative number is: `WIFE`, `HUSBAND`, `SON`, `DAUGHTER`, `FATHER`, `MOTHER`, `BROTHER`, `SISTER`, `RELATIVE` (other relative), `FRIEND` (friend or neighbour), `OTHER`. |
| `idNumber` | No | Text; up to 100 characters |  |
| `photoUrl` | No | URL |  |

**Check before saving:**

- The name must not already be listed at this centre for someone else.
- After the edit, `altPhone` and `altPhoneRelation` are both set or both empty, and `altPhone` differs from `phone` (the last 10 digits). Emptying `altPhone` empties `altPhoneRelation`.

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — No ragpicker with that id at any of the agent’s centers.
- **409** `DUPLICATE_NAME` — Someone with this name is already listed at this center. `details[0].field` is `name`.
- **422** `RELATION_NEEDED` — `altPhone` without `altPhoneRelation` (`details[0].field = "altPhoneRelation"`).
- **422** `NUMBER_NEEDED` — `altPhoneRelation` without `altPhone` (`details[0].field = "altPhone"`).
- **422** `SAME_AS_MOBILE` — The alternative number is their own mobile (`details[0].field` = `altPhone`, or `phone` when only the mobile was sent).

#### `POST /ragpickers/{id}/status`

\[Common API\] Activate or deactivate a ragpicker

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `isActive` | Yes | `true` or `false` | false: deactivate. true: reactivate. |

**Check before saving:**

- Switching someone off is refused while they have a collection still open (draft or waiting for review).

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — No ragpicker with that id at any of the agent’s centers.
- **422** `UNPROCESSABLE` — The person has an open collection; the message names the document.

### External Labour

#### `PUT /external-labour/{id}`

\[Common API\] Add an external labourer

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `centerId` | Yes | UUID | The center selected in the app. One of the agent’s centers, else `403`. |
| `name` | Yes | Text; 2–255 characters | Required, 2–255 characters. Unique among the center’s external labour: a duplicate is `409 DUPLICATE_NAME` with `details[0].field = "name"`. |
| `phone` | No | Text | Optional (23 Dec 2026). 10 digits starting 6–9. Left out or null: none on a new person, unchanged on one that exists. An empty string removes it. |
| `altPhone` | No | Text | Optional: a second number (a son’s, a wife’s). Needs `altPhoneRelation`; not the same as `phone`. Left out or null keeps it; an empty string removes it and the relationship. |
| `altPhoneRelation` | No | One of `WIFE`, `HUSBAND`, `SON`, `DAUGHTER`, `FATHER`, `MOTHER`, `BROTHER`, `SISTER`, `RELATIVE`, `FRIEND`, `OTHER` | Whose the alternative number is: `WIFE`, `HUSBAND`, `SON`, `DAUGHTER`, `FATHER`, `MOTHER`, `BROTHER`, `SISTER`, `RELATIVE` (other relative), `FRIEND` (friend or neighbour), `OTHER`. |
| `idNumber` | No | Text; up to 100 characters |  |
| `photoUrl` | No | URL |  |
| `contractor` | No | Text; up to 120 characters | Who supplied them (a contractor or agency), up to 120 characters. Optional. Left out or null keeps it; an empty string removes it. |

**Check before saving:**

- The name must not already be listed among this centre’s external labour (any `external_labour` row with the same `center_id`, ignoring case). A ragpicker of the same name is fine.
- `photoUrl`: a `fileUrl` from `POST /uploads/batch` (purpose `EXTERNAL_LABOUR`), uploaded by this user.
- No mobile is needed. `altPhone` and `altPhoneRelation` go together (both or neither), and `altPhone` must differ from `phone` (compare the last 10 digits).

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **409** `DUPLICATE_NAME` — An external labourer with this name is already listed at this center (a ragpicker of the same name is fine). `details[0].field` is `name`.
- **422** `RELATION_NEEDED` — `altPhone` without `altPhoneRelation` (`details[0].field = "altPhoneRelation"`).
- **422** `NUMBER_NEEDED` — `altPhoneRelation` without `altPhone` (`details[0].field = "altPhone"`).
- **422** `SAME_AS_MOBILE` — The alternative number is their own mobile (`details[0].field` = `altPhone`, or `phone` when only the mobile was sent).

#### `PATCH /external-labour/{id}`

\[Common API\] Edit an external labourer

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `name` | No | Text; 2–255 characters |  |
| `phone` | No | Text | Left out or null keeps it; an empty string removes it. |
| `altPhone` | No | Text | A second number (a son’s, a wife’s). Needs `altPhoneRelation`; not the same as `phone`. Left out or null keeps it; an empty string removes it and the relationship. |
| `altPhoneRelation` | No | One of `WIFE`, `HUSBAND`, `SON`, `DAUGHTER`, `FATHER`, `MOTHER`, `BROTHER`, `SISTER`, `RELATIVE`, `FRIEND`, `OTHER` | Whose the alternative number is: `WIFE`, `HUSBAND`, `SON`, `DAUGHTER`, `FATHER`, `MOTHER`, `BROTHER`, `SISTER`, `RELATIVE` (other relative), `FRIEND` (friend or neighbour), `OTHER`. |
| `idNumber` | No | Text; up to 100 characters |  |
| `photoUrl` | No | URL |  |
| `contractor` | No | Text; up to 120 characters | Who supplied them (a contractor or agency), up to 120 characters. Optional. Left out or null keeps it; an empty string removes it. |

**Check before saving:**

- The name must not already be listed among this centre’s external labour for someone else.
- After the edit, `altPhone` and `altPhoneRelation` are both set or both empty, and `altPhone` differs from `phone` (the last 10 digits). Emptying `altPhone` empties `altPhoneRelation`.

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — No external labourer with that id at any of your centers.
- **409** `DUPLICATE_NAME` — An external labourer with this name is already listed at this center (a ragpicker of the same name is fine). `details[0].field` is `name`.
- **422** `RELATION_NEEDED` — `altPhone` without `altPhoneRelation` (`details[0].field = "altPhoneRelation"`).
- **422** `NUMBER_NEEDED` — `altPhoneRelation` without `altPhone` (`details[0].field = "altPhone"`).
- **422** `SAME_AS_MOBILE` — The alternative number is their own mobile (`details[0].field` = `altPhone`, or `phone` when only the mobile was sent).

#### `POST /external-labour/{id}/status`

\[Common API\] Activate or deactivate an external labourer

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `isActive` | Yes | `true` or `false` | false: deactivate. true: reactivate. |

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — No external labourer with that id at any of your centers.

### MRF People

#### `PUT /mrf-people/{id}`

\[Supervisor API\] Add an MRF person, or replace one (SUP-M08)

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `centerId` | Yes | UUID | The center selected in the app. One of the agent’s centers, else `403`. |
| `name` | Yes | Text; 2–255 characters | Required, 2–255 characters. Unique per center: a duplicate is `409 DUPLICATE_NAME` with `details[0].field = "name"`. |
| `phone` | No | Text | Optional for a labourer (23 Dec 2026); the SUPERVISOR needs one (`422 PHONE_NEEDED`). 10 digits starting 6–9, with or without `+91`; stored and returned as `+919876543210`. Left out or null: none on a new person, unchanged on one that exists. An empty string removes it. |
| `altPhone` | No | Text | A second number (a son’s, a wife’s). Needs `altPhoneRelation`; not the same as `phone`. Left out or null keeps it; an empty string removes it and the relationship. |
| `altPhoneRelation` | No | One of `WIFE`, `HUSBAND`, `SON`, `DAUGHTER`, `FATHER`, `MOTHER`, `BROTHER`, `SISTER`, `RELATIVE`, `FRIEND`, `OTHER` | Whose the alternative number is: `WIFE`, `HUSBAND`, `SON`, `DAUGHTER`, `FATHER`, `MOTHER`, `BROTHER`, `SISTER`, `RELATIVE` (other relative), `FRIEND` (friend or neighbour), `OTHER`. |
| `idNumber` | No | Text; up to 100 characters |  |
| `photoUrl` | No | URL |  |
| `role` | No | One of `SUPERVISOR`, `LABOUR`; left out: `"LABOUR"` | Omit for a labourer. Making somebody the SUPERVISOR while the center already has an active one is `409 SUPERVISOR_EXISTS` — deactivate the current one first. |

**Check before saving:**

- One active MRF supervisor per centre: adding a `SUPERVISOR` is refused while `mrf_people` has an active one at that centre.
- The name must not already be listed at this centre.
- A `SUPERVISOR` needs `phone`; a `LABOUR` person does not.
- `altPhone` and `altPhoneRelation` go together (both or neither), and `altPhone` must differ from `phone` (compare the last 10 digits).

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **409** `DUPLICATE_NAME` — Someone with this name is already listed at this center. `details[0].field` is `name`.
- **409** `SUPERVISOR_EXISTS` — That center already has an active MRF supervisor. Deactivate them, or make this person a labourer.
- **422** `PHONE_NEEDED` — The MRF supervisor needs a mobile: adding one without it, making a labourer without one the supervisor, or removing the supervisor’s (`details[0].field = "phone"`).
- **422** `RELATION_NEEDED` — `altPhone` without `altPhoneRelation` (`details[0].field = "altPhoneRelation"`).
- **422** `NUMBER_NEEDED` — `altPhoneRelation` without `altPhone` (`details[0].field = "altPhone"`).
- **422** `SAME_AS_MOBILE` — The alternative number is their own mobile (`details[0].field` = `altPhone`, or `phone` when only the mobile was sent).

#### `PATCH /mrf-people/{id}`

\[Supervisor API\] Edit an MRF person (SUP-M08)

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `name` | No | Text; 2–255 characters |  |
| `phone` | No | Text | Left out or null keeps it; an empty string removes it. The SUPERVISOR’s cannot be removed (`422 PHONE_NEEDED`). |
| `altPhone` | No | Text | A second number (a son’s, a wife’s). Needs `altPhoneRelation`; not the same as `phone`. Left out or null keeps it; an empty string removes it and the relationship. |
| `altPhoneRelation` | No | One of `WIFE`, `HUSBAND`, `SON`, `DAUGHTER`, `FATHER`, `MOTHER`, `BROTHER`, `SISTER`, `RELATIVE`, `FRIEND`, `OTHER` | Whose the alternative number is: `WIFE`, `HUSBAND`, `SON`, `DAUGHTER`, `FATHER`, `MOTHER`, `BROTHER`, `SISTER`, `RELATIVE` (other relative), `FRIEND` (friend or neighbour), `OTHER`. |
| `idNumber` | No | Text; up to 100 characters |  |
| `photoUrl` | No | URL |  |
| `role` | No | One of `SUPERVISOR`, `LABOUR` | `SUPERVISOR` is the center’s MRF supervisor — the "MRF Details" person on MRF step 1, and the name printed on the slip. `LABOUR` people work under them and are the ones an agent picks as "Given By". **A center has at most one active SUPERVISOR.** |

**Check before saving:**

- Making someone `SUPERVISOR` is refused while the centre has another active one.
- The `SUPERVISOR` keeps a mobile: making someone without one the supervisor, or emptying the supervisor’s `phone`, is refused.
- After the edit, `altPhone` and `altPhoneRelation` are both set or both empty, and `altPhone` differs from `phone` (the last 10 digits). Emptying `altPhone` empties `altPhoneRelation`.

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — No MRF person with that id at any of your centers.
- **409** `DUPLICATE_NAME` — Someone with this name is already listed at this center. `details[0].field` is `name`.
- **409** `SUPERVISOR_EXISTS` — That center already has an active MRF supervisor. Deactivate them, or make this person a labourer.
- **422** `PHONE_NEEDED` — The MRF supervisor needs a mobile: adding one without it, making a labourer without one the supervisor, or removing the supervisor’s (`details[0].field = "phone"`).
- **422** `RELATION_NEEDED` — `altPhone` without `altPhoneRelation` (`details[0].field = "altPhoneRelation"`).
- **422** `NUMBER_NEEDED` — `altPhoneRelation` without `altPhone` (`details[0].field = "altPhone"`).
- **422** `SAME_AS_MOBILE` — The alternative number is their own mobile (`details[0].field` = `altPhone`, or `phone` when only the mobile was sent).

#### `POST /mrf-people/{id}/status`

\[Supervisor API\] Activate or deactivate an MRF person (SUP-M08)

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `isActive` | Yes | `true` or `false` | false: deactivate. true: reactivate. |

**Check before saving:**

- Switching a supervisor back on is refused while the centre has another active one.

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — No MRF person with that id at any of your centers.
- **409** `SUPERVISOR_EXISTS` — That center already has an active MRF supervisor. Deactivate them, or make this person a labourer.

### Collections

#### `POST /uploads/batch`

\[Common API\] Get upload URLs for several photos in one call

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `photos` | Yes | List of entries; 1–20 of them | One entry per photo, up to 20. Answered in the same order. |
| `photos[].purpose` | Yes | One of `COLLECTION_LINE`, `COLLECTION_HANDOVER`, `RAGPICKER`, `MRF_PERSON`, `EXTERNAL_LABOUR`, `EXPENSE_RECEIPT`, `TASK_COMPLETION`, `REQUEST`, `TRANSFER_HANDOVER`, `LEAD_PHOTO`, `SOURCE_PHOTO` | Where the photo will be used, which decides the folder it is stored in. `COLLECTION_LINE`: an item photo on step 3. `COLLECTION_HANDOVER`: the vehicle or person photo on step 1. `RAGPICKER` / `MRF_PERSON` / `EXTERNAL_LABOUR`: a directory photo. `EXPENSE_RECEIPT`: a receipt for an expense. `TASK_COMPLETION`: a photo on a task, when assigning or completing it. `REQUEST`: a photo on a request. `TRANSFER_HANDOVER`: a weighbridge slip or load photo at the handover. `LEAD_PHOTO` / `SOURCE_PHOTO`: an IEC lead or outbound source. |
| `photos[].contentType` | Yes | One of `image/jpeg`, `image/png` |  |
| `photos[].sizeBytes` | Yes | Whole number; more than 0 | Size of the file about to be uploaded. At most 5 MB. |
| `photos[].capturedAt` | No | ISO 8601 date and time in UTC, ending in `Z` | When the camera took it (23 Dec 2026). `null` or left out when not known. |
| `photos[].gps` | No | Object (fields below), or `null` | Where it was taken (23 Dec 2026). `null` or left out when there was no fix. |
| `photos[].gps.lat` | Yes | Number; -90 to 90 |  |
| `photos[].gps.lng` | Yes | Number; -180 to 180 |  |
| `photos[].gps.accuracyM` | No | Number; 0 to 100,000 | The fix's accuracy in metres. |

**Check before saving:**

- Each photo at most 5 MB (`sizeBytes`), JPEG or PNG; up to 20 in one call.
- `capturedAt` and `gps` (23 Dec 2026) are the time and place of the capture, never of the upload. Send them only to a server that has the 23 Dec 2026 release on photos: an older one refuses them.
- Ask right before uploading: each `uploadUrl` expires 15 minutes after it is issued.

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **422** `FILE_TOO_LARGE` — A photo is larger than 5 MB. `details[0].field` names it, e.g. `photos.3.sizeBytes`.

#### `PUT /collections/{id}`

\[Agent API\] Save a draft (create or replace)

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `centerId` | Yes | UUID | One of the agent’s centers, else `403`. |
| `type` | Yes | One of `MRF`, `D2D`, `RAMP` | Inbound channel handled by the collection point agent |
| `vehicleId` | No | UUID |  |
| `givenByName` | No | Text; up to 255 characters |  |
| `mrfLabourId` | No | UUID |  |
| `ragpickerId` | No | UUID |  |
| `handoverPhotoUrls` | No | List of URLs; up to 10 | Uploaded so far. |
| `paidBy` | No | One of `CASH`, `UPI`, `PENDING` (18 Dec 2026) |  |
| `lines` | No | List of entries; up to 100 |  |
| `lines[].itemId` | Yes | UUID |  |
| `lines[].collectedQty` | No | Number; 0 to 999,999.999; at most 3 decimal places | As typed so far. |
| `lines[].verifiedQty` | No | Number; 0 to 999,999.999; at most 3 decimal places | As typed so far. |
| `lines[].rate` | No | Number; 0 to 99,999,999.99; at most 2 decimal places | Accepted but not kept: a draft always shows the center’s current rate. May be omitted. |
| `lines[].amount` | No | Number; 0 to 99,999,999.99; at most 2 decimal places | Accepted but not kept: worked out from the current rate. May be omitted. |
| `lines[].photoUrls` | No | List of URLs; up to 10 | Uploaded so far. |
| `gps` | No | Object (fields below) |  |
| `gps.lat` | Yes | Number; -90 to 90 |  |
| `gps.lng` | Yes | Number; -180 to 180 |  |

**Check before saving:**

- Only `centerId` and `type` are required. Nothing else is checked until Submit, so a draft can be saved at any step.
- Refused once the id is submitted (`ALREADY_SUBMITTED`) or discarded (`DRAFT_DISCARDED`).

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — No such collection for this agent (or it was discarded).
- **409** `ALREADY_SUBMITTED` — This id is already submitted, approved or rejected. A rejected collection is corrected through submit.
- **409** `DRAFT_DISCARDED` — This draft was discarded.

#### `DELETE /collections/{id}`

\[Agent API\] Discard a draft

No body.

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — No such collection for this agent (or it was discarded).
- **409** `ALREADY_SUBMITTED` — A submitted collection cannot be discarded.

#### `POST /collections/{id}/submit`

\[Agent API\] Submit a whole collection, or resubmit a rejected one. The same body sent again is the same send repeated and is answered with the collection as it stands, so a rejected collection must have something changed to go back to Pending (29 Dec 2026).

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `centerId` | Yes | UUID | The center selected in the app. One of the agent’s centers, else `403`. |
| `type` | Yes | One of `MRF`, `D2D`, `RAMP` | Inbound channel handled by the collection point agent |
| `slipNumber` | Yes | Text; must match `^([A-Z0-9]{2,6})-(\d{6})-(\d{2})-(\d{3})$` | The number printed on the slip, built by the shared rule. A resubmit sends the same number. |
| `collectedAt` | Yes | Date-time, UTC (ISO 8601) | UTC, when the agent pressed Submit on the phone. Its IST date must match the slip number. More than 10 minutes ahead of the server, or more than 7 days old when it arrives: still accepted, counted on the day it arrived (30 Dec 2026). |
| `vehicleId` | No | UUID |  |
| `givenByName` | No | Text; 1–255 characters | Door to door. Required when `center_channels.giver_name_required` is 1 for the signed-in agent; when 0 and left empty the phone sends `Driver <agent no>-<count>` from the slip number (23 Dec 2026). |
| `mrfLabourId` | No | UUID |  |
| `ragpickerId` | No | UUID |  |
| `handoverPhotoUrls` | No | List of URLs; up to 10 | Step 1 photo. Ramp: at least one (person), unless `photos_required` is 0 for the signed-in agent. D2D: optional (vehicle). MRF: none. |
| `paidBy` | No | One of `CASH`, `UPI`, `PENDING` | Required exactly when the type takes payment at this center; otherwise omit or send null. `PENDING` (18 Dec 2026): pay later, nothing leaves the wallet until `POST /collections/{id}/pay`. |
| `lines` | Yes | List of entries; 1–100 of them | In the order shown on step 3. Each item at most once. |
| `lines[].itemId` | Yes | UUID |  |
| `lines[].collectedQty` | Yes | Number; 0 to 999,999.999; at most 3 decimal places | Collection weight (or count), in the item’s unit. Greater than 0. |
| `lines[].verifiedQty` | Yes | Number; 0 to 999,999.999; at most 3 decimal places | Verified weight (or count) after weighing, in the item’s unit. 0 or more. |
| `lines[].rate` | Yes | Number; 0 to 99,999,999.99; at most 2 decimal places; may be `null` | The rate shown on step 3, per unit. `null` when prices are hidden or the item has no rate. |
| `lines[].amount` | Yes | Number; 0 to 99,999,999.99; at most 2 decimal places; may be `null` | `verifiedQty × rate`, rounded to paise. `null` when `rate` is null. |
| `lines[].photoUrls` | Yes | List of URLs; up to 10 | At least one, each a `fileUrl` from `POST /uploads`; may be empty where `photos_required` is 0 for the signed-in agent (18 Dec 2026; per agent from 23 Dec 2026). |
| `gps` | No | Object (fields below) |  |
| `gps.lat` | Yes | Number; -90 to 90 |  |
| `gps.lng` | Yes | Number; -180 to 180 |  |

**Check before saving:**

- By type: **D2D** needs `vehicleId`, and `givenByName` unless `center_channels.giver_name_required` is 0 for the signed-in agent (the phone then fills in `Driver <agent no>-<count>` when it is left empty; 23 Dec 2026); **MRF** needs `mrfLabourId` and takes no handover photo; **RAMP** needs `ragpickerId` and at least one `handoverPhotoUrls` (none needed where `photos_required` is 0). A key of another type is refused (`NOT_FOR_THIS_TYPE`).
- The vehicle, labourer or ragpicker must belong to this centre (`center_id`), or be a shared vehicle (`center_id` null). Switched-off ones are still accepted.
- MRF: print the centre's active MRF supervisor (`mrf_people` with `role = SUPERVISOR`, `is_active = 1`), and do not start an MRF collection while the phone has none. A collection made before the supervisor was removed is still accepted (since 30 Dec 2026; the server answered `409 NO_MRF_SUPERVISOR` before).
- `lines`: 1–100, each item at most once, each with at least one photo (unless `photos_required` is 0 for the signed-in agent). An item need not be ticked in the centre's list: the agent may add any active material on the items step (23 Dec 2026). `collectedQty` greater than 0; `verifiedQty` 0 or more.
- Weight gap (18 Dec 2026): where the type's `weight_gap_percent` is set, a line whose |collectedQty − verifiedQty| ÷ collectedQty × 100 is over it stops the save on the phone until a figure is corrected (23 Dec 2026; a warning before that). The server never refuses it: one that still arrives over the limit is flagged (`weight_gap`).
- Prices: where `center_channels.show_price = 1` for this centre and type, send each line's `rate` and `amount = round(verifiedQty × rate, 2)` (within ₹0.01). Where it is 0, send both as null.
- `paidBy` exactly when `center_channels.takes_payment = 1`; otherwise leave it out or send null. `PENDING` is accepted wherever Cash and UPI are (18 Dec 2026).
- `slipNumber` = `{centre code}-{YYMMDD}-{agent number, 2 digits}-{count, 3 digits}`: the centre code and agent number from `my_centers`, the IST date of `collectedAt`, the count after `slip_last_count`. A resubmit sends the same slip number and centre.
- Every photo URL must be a `fileUrl` issued to this user and actually uploaded (`PHOTO_NOT_ISSUED`, `PHOTO_NOT_UPLOADED`).
- The verified quantities of all lines together: at most 9,999,999.999 (`TOTAL_TOO_LARGE` on `lines`, 30 Dec 2026).
- Never refused, only flagged for the admin: a slip number already used, a phone time more than 10 minutes ahead of the server or more than 7 days old when it arrives (30 Dec 2026: such a slip counts on the day it arrived), a submit after the day closed, a weight gap over the centre's limit.
- Never refused either (since 30 Dec 2026): a collection made offline that only disagrees with a setting the office changed since. **Send it exactly as it was made and printed; do not change a waiting collection to fit the new settings.** That is: with its prices and `paidBy` although prices are now hidden, without them although they are now shown, without a photo or `givenByName` that is now asked for, with a vehicle removed since, or by an agent taken off the centre since (for a collection dated while they were there). The server keeps it as sent and flags it for the admin. What is wrong in itself is still refused: rates without `paidBy`, `paidBy` on MRF or without rates (`NO_PAYMENT_HERE`), `AMOUNT_MISMATCH`, a wrong slip number, another centre's vehicle or person, a photo that was not uploaded.

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — No such collection for this agent (or it was discarded).
- **409** `ALREADY_SUBMITTED` — The collection was already submitted (with different content, for a submit). Only a rejected one can change.
- **409** `CENTER_NOT_SET_UP` — The center has no code yet.
- **422** `INVALID_COLLECTION` — One or more fields are wrong; `details` lists each.

#### `POST /collections/{id}/approve`

\[Supervisor API\] Approve a collection (SUP-M02)

No body.

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — No such collection for this agent (or it was discarded).
- **409** `NOT_PENDING` — Not waiting for a decision: a draft, or already approved or rejected.

#### `POST /collections/approve`

\[Supervisor API\] Approve several collections at once (SUP-M02, 18 Dec 2026)

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `ids` | Yes | List of UUIDs; 1–200 of them | The ticked collections. Select all leaves out those with `weight_gap = 1` or `photo_away = 1`. |

**Not refused for one id:** each is approved on its own, and one that cannot be comes back in `skipped` (`NOT_PENDING`, `NOT_FOUND`) with the answer still `200`.

**The server may still refuse it with:**

- **400** `VALIDATION_ERROR` — No ids, more than 200, or one that is not a UUID.
- **403** `FORBIDDEN` — The role cannot approve collections.

#### `POST /collections/{id}/pay`

\[Agent and Supervisor API\] Pay a collection marked Pending (18 Dec 2026)

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `paidBy` | Yes | One of `CASH`, `UPI` |  |
| `paidAt` | Yes | UTC datetime | When it was paid: not before the collection, not more than 10 minutes ahead of the server. |

**The server may still refuse it with:**

- **404** `NOT_FOUND` — Not yours to pay (an agent paying another agent's), or not at your centres.
- **409** `NOT_PAY_LATER` — It was paid at the time. `ALREADY_PAID` — paid another way already. `NOT_PAYABLE` — a draft or rejected.
- **422** `IN_FUTURE` / `BEFORE_COLLECTION` on `paidAt`.

#### `PUT /collection-prints/{id}`

\[Agent and Supervisor API\] Report a print of a slip (18 Dec 2026)

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `collectionId` | Yes | UUID | A submitted collection you can see. |
| `printedAt` | Yes | UTC datetime | When it was printed. |

**The server may still refuse it with:**

- **404** `NOT_FOUND` — Not yours, or not at your centres.
- **409** `NOT_SUBMITTED` — The collection is still a draft on the server. `CONFLICT` — the id was used for another slip.

#### `POST /collections/{id}/reject`

\[Supervisor API\] Reject a collection, with a reason (SUP-M02)

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `reason` | Yes | Text; 3–1000 characters | The reasons ticked on Reject Collection. Shown to the agent on the collection. |
| `remarks` | No | Text; up to 1000 characters |  |

**Check before saving:**

- `reason` is required (the reasons ticked); `remarks` is optional, shown beside it.

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — No such collection for this agent (or it was discarded).
- **409** `NOT_PENDING` — Not waiting for a decision: a draft, or already approved or rejected.

### Wallet

#### `POST /wallet/entries/{id}/confirm`

\[Agent API\] Confirm the cash arrived

No body.

**Check before saving:**

- Only a top-up (`kind = TOP_UP`) is confirmed.

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — Not found
- **409** `NOT_A_TOP_UP` — Only cash sent to the center is confirmed.

#### `PUT /cash-requests/{id}`

\[Agent API\] Ask for cash for the center

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `centerId` | Yes | UUID |  |
| `amount` | Yes | Number; more than 0, at most 9,999,999; at most 2 decimal places | Rupees the agent is asking for. |
| `reason` | No | Text; up to 255 characters |  |
| `description` | No | Text; up to 255 characters | The Description box (2 Nov 2026). \`reason\` holds the Reason / Purpose picked; do not join the two. |

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — Not found
- **409** `ALREADY_RAISED` — This id was raised for a different amount.

### Expenses

#### `PUT /expenses/{id}`

\[Agent API\] Log an expense

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `centerId` | Yes | UUID | One of the agent’s centers, else `403`. |
| `categoryId` | Yes | UUID | From `bootstrap.centers[].expenseCategories`. A pending category cannot be used. |
| `amount` | Yes | Number; more than 0, at most 9,999,999; at most 2 decimal places | Rupees spent. More than the wallet holds is refused. |
| `spentAt` | Yes | Date-time, UTC (ISO 8601) | UTC, when the agent logged it on the phone. Works offline. More than 10 minutes ahead of the server, or more than 7 days old when it arrives: still accepted, counted on the day it arrived (30 Dec 2026). |
| `note` | No | Text; up to 255 characters |  |
| `collectionId` | No | UUID | When the cost belongs to one collection, e.g. its vehicle hire. Null or left out: none. |
| `photoUrls` | No | List of URLs; up to 5 |  |

**Check before saving:**

- `amount` greater than 0, at most the centre's wallet balance (`center_balances.balance`), else `OVER_BALANCE`.
- `categoryId` must be one of this centre's categories (`expense_categories.center_id`); show only active ones in the picker.
- `collectionId`, when sent, must be a collection at this centre.
- Up to 5 receipt photos, each a `fileUrl` this user uploaded.

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — Not found
- **409** `ALREADY_LOGGED` — This id was logged with different details.
- **422** `INVALID_EXPENSE` — Every problem at once in `details`: `amount`/`OVER_BALANCE`, `categoryId`/`CATEGORY_NOT_AT_CENTER`, `collectionId`/`COLLECTION_NOT_AT_CENTER`, `photoUrls.N`/`PHOTO_NOT_UPLOADED`.

#### `PUT /expense-categories/requests/{id}`

\[Agent API\] Ask for a new expense category

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `centerId` | Yes | UUID |  |
| `name` | Yes | Text; 2–100 characters |  |
| `reason` | No | Text; up to 255 characters |  |

**Check before saving:**

- The name must not match a category this centre already has, active or not, ignoring case (`CATEGORY_EXISTS`), nor an open request with the same name (`DUPLICATE_REQUEST`).

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — That id is a request somebody else raised.
- **409** `CATEGORY_EXISTS` — The center already has that category.
- **409** `DUPLICATE_REQUEST` — Someone at this center has already asked for this name.

#### `POST /expenses/{id}/decide`

\[Supervisor API\] Approve or reject an expense (SUP-M04)

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `outcome` | Yes | One of `APPROVED`, `REJECTED` |  |
| `reason` | No | Text; 3–1000 characters |  |
| `remarks` | No | Text; up to 1000 characters |  |

**Check before saving:**

- `reason` is required when `outcome` is `REJECTED`. `remarks` is kept only on a rejection.

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — Not found
- **409** `NOT_PENDING` — Not waiting for a decision: already approved, rejected or withdrawn.
- **422** `REASON_REQUIRED` — A reason is required for anything but an approval. The agent is shown it as written.

#### `POST /cash-requests/{id}/decide`

\[Supervisor API\] Answer a request for cash (SUP-M04)

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `outcome` | Yes | One of `APPROVED`, `REJECTED` |  |
| `amount` | No | Number; more than 0, at most 9,999,999 |  |
| `reason` | No | Text; 3–1000 characters |  |
| `remarks` | No | Text; up to 1000 characters |  |

**Check before saving:**

- Approving: `amount` may be left out (the amount asked); if sent, at most the amount asked (`cash_requests.amount`), else `MORE_THAN_ASKED`.
- `reason` is required when `outcome` is `REJECTED`. `remarks` is kept only on a rejection.

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — Not found
- **409** `NOT_PENDING` — Not waiting for a decision: already approved, rejected or withdrawn.
- **422** `REASON_REQUIRED` — A reason is required for anything but an approval. The agent is shown it as written.
- **422** `MORE_THAN_ASKED` — `amount`/`MORE_THAN_ASKED`: an approval cannot send more than was asked for (`cash_requests.amount`).

#### `POST /expense-categories/requests/{id}/decide`

\[Supervisor API\] Decide a new expense category an agent asked for (SUP-M04)

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `outcome` | Yes | One of `APPROVED`, `REJECTED` |  |
| `reason` | No | Text; 3–1000 characters |  |

**Check before saving:**

- `reason` is required when `outcome` is `REJECTED`.

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — Not found
- **409** `NOT_PENDING` — Not waiting for a decision: already approved, rejected or withdrawn.
- **422** `REASON_REQUIRED` — A reason is required for anything but an approval. The agent is shown it as written.

### Day close

#### `POST /centers/{centerId}/day-close`

\[Agent API\] Close the day

No body.

**Check before saving:**

- Online only, and only when the outbox is empty. Call `GET /centers/{centerId}/day-close` first: `canClose` and `blockedReason` say whether it can close.
- Refused before the centre's lock time (`centers.eod_lock_time`). Open drafts do not stop it (30 Oct 2026): submitted later, they count on the next open day.

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — Not found
- **409** `ALREADY_CLOSED` — Someone already closed this center today.
- **409** `BEFORE_LOCK_TIME` — The center’s lock time has not arrived.

### Transfers

#### `PUT /transfers/{id}`

\[Agent API\] Raise a stock transfer

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `centerId` | Yes | UUID | One of the agent’s centers, else `403`. |
| `items` | Yes | List of entries; 1–50 of them | Each item at most once. |
| `items[].itemId` | Yes | UUID |  |
| `items[].quantity` | Yes | Number; more than 0, at most 999,999.999; at most 3 decimal places | How much to send, in the item’s unit. Not more than the center holds. |
| `estimatedExpense` | No | Number; 0 to 9,999,999 | What the agent expects the trip to cost. |
| `note` | No | Text; up to 255 characters |  |

**Check before saving:**

- `items`: 1–50, each item at most once, `quantity` greater than 0.
- Each quantity at most the free stock: `stock.qty` for that item minus what other transfers not yet dispatched (`REQUESTED`, `APPROVED`) already ask for. The server has the last word (`OVER_STOCK`).

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — Not found
- **422** `INVALID_TRANSFER` — Every problem at once in `details`: `items.N.quantity`/`OVER_STOCK`, `items.N.itemId`/`DUPLICATE_ITEM`.

#### `POST /transfers/{id}/handover`

\[Agent API\] Dispatch: truck, driver, loaded weight and photos, in one call

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `centerId` | Yes | UUID |  |
| `handedOverAt` | Yes | Date-time, UTC (ISO 8601) | UTC, when the agent pressed Submit Transfer. Works offline. Dates the stock movement. |
| `vehicleNumber` | Yes | Text; 4–20 characters | The truck, typed by the agent. |
| `driverName` | Yes | Text; 1–255 characters | Typed by the agent. |
| `vehiclePhotoUrls` | Yes | List of URLs; 1–10 of them | Vehicle Details screen: photos of the truck before loading. 1–10, each a `fileUrl` from `POST /uploads` (purpose `TRANSFER_HANDOVER`). |
| `dispatchedWeight` | Yes | Number; more than 0, at most 999,999.999; at most 3 decimal places | Weighbridge screen: the loaded weight, in KG. Always required. |
| `baleCount` | No | Whole number; more than 0, at most 9,999 | Number of bales or boris. Optional: null or left out. |
| `weighbridgePhotoUrls` | No | List of URLs; 0–10 of them | Weighbridge screen: photos of the weighbridge slip. 0–10, optional. Same upload purpose. |
| `items` | No | List of entries; 1–50 of them | Null or leave out for a one-item transfer in KG: the loaded weight is the quantity. Required when the item is counted in pieces (how many pieces went), or when the transfer has more than one item. |
| `items[].itemId` | Yes | UUID |  |
| `items[].quantity` | Yes | Number; more than 0, at most 999,999.999; at most 3 decimal places | How much went on the truck, in the item’s own unit. |
| `note` | No | Text; up to 255 characters |  |
| `gps` | No | Object (fields below) | Where the truck was loaded, taken on the phone (works offline). Null or left out when there was no fix: never refused for that. |
| `gps.lat` | Yes | Number; -90 to 90 |  |
| `gps.lng` | Yes | Number; -180 to 180 |  |

**Check before saving:**

- Only an `APPROVED` transfer.
- `vehiclePhotoUrls` 1–10, `weighbridgePhotoUrls` 0–10, `dispatchedWeight` (KG) always.
- `items` may be left out only for a one-line transfer of a KG item (the weight becomes its quantity). Otherwise one entry per item on the transfer, each at most the stock in hand.

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — Not found
- **409** `NOT_APPROVED` — It is still waiting for a supervisor.
- **409** `REJECTED` — It was refused, so nothing can be handed over.
- **409** `ALREADY_DISPATCHED` — It already left with different details.
- **422** `INVALID_TRANSFER` — Every problem at once in `details`: `items`/`REQUIRED` (pieces, or more than one item), `dispatchedWeight`/`OVER_STOCK` (one KG item, no `items`), `items.N.quantity`/`OVER_STOCK`, `items.N.itemId`/`NOT_IN_REQUEST`, `vehiclePhotoUrls.N` or `weighbridgePhotoUrls.N`/`PHOTO_NOT_ISSUED` or `PHOTO_NOT_UPLOADED`.

#### `POST /transfers/{id}/approve`

\[Supervisor API\] Approve a stock transfer: where it goes and when the truck comes

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `destinationFacilityId` | No | UUID |  |
| `vehicleArrivalTime` | No | Date-time, UTC (ISO 8601) | UTC, when the truck is expected. The agent sees it as the dispatch instruction. |
| `vehicle` | No | Object, one of the choices below | Either `transferVehicleId` (from the list), or `vehicleNumber` + `transferFee` for a hired truck not in the list ("Other hired truck"). |
| `vehicle.transferVehicleId` | Yes (choice 1) | UUID | A truck from the Transfer Vehicles list. |
| `vehicle.transferFee` | No (choice 1) | Number; 0 to 9,999,999; at most 2 decimal places | Required for a hired truck from the list; ignored (0) for a company truck. |
| `vehicle.vehicleNumber` | Yes (choice 2) | Text; 4–20 characters | As on the plate. Stored in capitals. |
| `vehicle.transporterName` | No (choice 2) | Text; up to 255 characters |  |
| `vehicle.transferFee` | Yes (choice 2) | Number; 0 to 9,999,999; at most 2 decimal places | Required: a typed truck is always hired. |
| `note` | No | Text; up to 255 characters | For the agent who loads it ("Note" on Select Destination). Saved on the transfer and shown to the agent; null or left out for none. |

**Check before saving:**

- A stock transfer needs `destinationFacilityId` (not this centre) and `vehicle`. A sale takes neither.
- `vehicle` is either `{ transferVehicleId }` (a truck from `transfer_vehicles`; a hired one also needs `transferFee`) or `{ vehicleNumber, transporterName, transferFee }` for a hired truck typed in.
- Each item still has to fit the free stock (`OVER_STOCK`).

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — Not found
- **409** `NOT_PENDING` — Already decided, by you or someone else. From the outbox, treat it as done.
- **422** `DESTINATION_REQUIRED` — `destinationFacilityId`/`REQUIRED`: say where it is going.
- **422** `SAME_CENTER` — `destinationFacilityId`/`SAME_CENTER`: that is the center it leaves from.
- **422** `VEHICLE_REQUIRED` — `vehicle`/`REQUIRED`: arrange the truck that will take it.
- **422** `FEE_REQUIRED` — `vehicle.transferFee`/`FEE_REQUIRED`: a hired truck from the list needs its fee.
- **422** `VEHICLE_INACTIVE` — `vehicle.transferVehicleId`: that truck is switched off (or `VEHICLE_NOT_FOUND`). Refresh the list.
- **422** `OVER_STOCK` — `items.N.quantity`/`OVER_STOCK`: other open transfers already claim that stock. Show the message.

#### `POST /transfers/{id}/reject`

\[Supervisor API\] Refuse a stock transfer, with a reason

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `reason` | Yes | Text; 3–1000 characters | Shown to the agent as it is. |
| `remarks` | No | Text; up to 1000 characters |  |

**Check before saving:**

- `reason` is required; `remarks` is optional.

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — Not found
- **409** `NOT_PENDING` — Already decided, by you or someone else. From the outbox, treat it as done.

### Notifications

#### `POST /notifications/{id}/read`

\[Common API\] Mark one as read

No body.

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — Not found

#### `POST /notifications/read-all`

\[Common API\] Mark everything as read

No body.

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.

#### `POST /devices`

\[Common API\] Register this handset for push

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `token` | Yes | Text; 10–255 characters | The Firebase token for this handset. Send it again whenever it changes. |
| `deviceId` | No | Text; up to 255 characters |  |
| `platform` | Yes | One of `ANDROID`, `IOS` |  |
| `deviceModel` | No | Text; up to 120 characters |  |
| `deviceBrand` | No | Text; up to 80 characters |  |
| `osVersion` | No | Text; up to 60 characters |  |

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.

#### `POST /devices/test-push`

\[Common API\] Send a test notification to your own phones

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `token` | No | Text; 10–255 characters |  |

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — `token` is not a phone registered to you.

#### `DELETE /devices/{token}`

\[Common API\] Stop pushing to this handset

No body.

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.

### Tasks

#### `PUT /tasks/{id}`

\[Supervisor API\] Give an agent something to do (SUP-M05)

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `assignedToId` | Yes | UUID | The agent. Must work at the center given. |
| `centerId` | Yes | UUID |  |
| `title` | Yes | Text; 3–255 characters |  |
| `description` | No | Text; up to 2000 characters |  |
| `priority` | No | One of `HIGH`, `NORMAL`, `LOW`; left out: `"NORMAL"` |  |
| `dueDate` | No | Date-time, UTC (ISO 8601) |  |
| `photoUrls` | No | List of URLs; up to 5 | Reference photos (30 Oct 2026); sent back as `referencePhotoUrls`. |

**Check before saving:**

- The assignee must work at that centre (`center_people` for the same `center_id`), else `NOT_AT_CENTER`.
- Up to 5 reference photos, each uploaded by the supervisor sending the task (`INVALID_TASK`).

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **403** `FORBIDDEN` — That center is not one you hold.
- **404** `NOT_FOUND` — That id is a task somebody else assigned.
- **422** `NOT_AT_CENTER` — That person does not work at this center.
- **422** `INVALID_TASK` — `photoUrls.N`: a reference photo not uploaded by you (`PHOTO_NOT_ISSUED`), or not finished (`PHOTO_NOT_UPLOADED`).

#### `POST /tasks/{id}/complete`

\[Agent API\] Mark a task done

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `note` | No | Text; up to 255 characters |  |
| `photoUrls` | No | List of URLs; up to 5 |  |

**Check before saving:**

- Up to 5 photos. A task the supervisor cancelled is refused (`CANCELLED`): drop the write and show the cancellation.

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — Not found
- **409** `CANCELLED` — The supervisor called this task off.
- **422** `INVALID_TASK` — `photoUrls.N`/`PHOTO_NOT_UPLOADED` — a photo never finished uploading.

#### `POST /tasks/{id}/cancel`

\[Supervisor API\] Call a task off (SUP-M05)

No body.

**Check before saving:**

- Only a `PENDING` task.

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — Not found
- **409** `NOT_PENDING` — Already completed or already called off.

### Requests

#### `PUT /requests/{id}`

\[Agent API\] Ask the supervisor for something

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `centerId` | Yes | UUID |  |
| `body` | Yes | Text; 3–2000 characters |  |
| `priority` | No | One of `HIGH`, `NORMAL`, `LOW`; left out: `"NORMAL"` |  |
| `followUpAt` | Yes | Date-time, UTC (ISO 8601) | Required: "Next Follow-up Date & Time" on Raise Request, as UTC (shown in IST). The app stops a time already past; the server does not, since a request queued offline may arrive after it. |
| `photoUrls` | No | List of URLs; up to 5 |  |

**Check before saving:**

- `followUpAt` is required. Up to 5 photos.

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — Not found
- **422** `INVALID_REQUEST` — `photoUrls.N`/`PHOTO_NOT_UPLOADED` — a photo never finished uploading.

#### `POST /requests/{id}/answer`

\[Supervisor API\] Answer what an agent asked for (SUP-M06)

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `notes` | Yes | Text; 3–2000 characters | Shown to the agent as it is. Closing needs an answer. |
| `photoUrls` | No | List of URLs |  |

**Check before saving:**

- Only an open request. Proof photos must be uploaded by the person answering.

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **404** `NOT_FOUND` — Not found
- **409** `ALREADY_CLOSED` — This request is already closed.
- **422** `INVALID_REQUEST` — A proof photo was not uploaded by you (`photoUrls.N`).

### D2D Vehicles

#### `PUT /vehicles/{id}`

\[Supervisor API\] Add a vehicle, or replace one (SUP-M10)

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `centerId` | Yes | UUID | One of your centers, else `403`. |
| `plateNumber` | Yes | Text; must match `^[A-Z]{2}[-\s]?[0-9]{1,2}[-\s]?[A-Z]{1,2}[-\s]?[0-9]{4}$` | Stored uppercased, as typed. Punctuation is ignored when checking for a duplicate, so `gj05bx1234` and `GJ-05-BX-1234` cannot both exist. |
| `driverName` | No | Text; up to 100 characters |  |

**Check before saving:**

- The plate must not be on another vehicle in the company, however it is punctuated (`GJ-05-BX-1234` = `gj05bx1234`).

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **403** `SHARED_VEHICLE` — A shared-fleet vehicle (`centerId: null`). Only the admin panel changes it.
- **409** `DUPLICATE_PLATE` — Another vehicle already carries this number, however it is punctuated. `details[0].field = "plateNumber"`.

#### `PATCH /vehicles/{id}`

\[Supervisor API\] Edit a vehicle (SUP-M10)

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `plateNumber` | No | Text; must match `^[A-Z]{2}[-\s]?[0-9]{1,2}[-\s]?[A-Z]{1,2}[-\s]?[0-9]{4}$` | Stored uppercased, as typed. Punctuation is ignored when checking for a duplicate, so `gj05bx1234` and `GJ-05-BX-1234` cannot both exist. |
| `driverName` | No | Text; up to 100 characters |  |

**Check before saving:**

- Same plate rule as adding. A shared vehicle (`center_id` null) cannot be changed from the phone.

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **403** `SHARED_VEHICLE` — A shared-fleet vehicle (`centerId: null`). Only the admin panel changes it.
- **404** `NOT_FOUND` — No vehicle with that id at any of your centers.
- **409** `DUPLICATE_PLATE` — Another vehicle already carries this number, however it is punctuated. `details[0].field = "plateNumber"`.

#### `POST /vehicles/{id}/status`

\[Supervisor API\] Activate or deactivate a vehicle (SUP-M10)

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `isActive` | Yes | `true` or `false` | false: deactivate. true: reactivate. |

**Check before saving:**

- Switching off is refused while the vehicle is out on a transfer. A shared vehicle cannot be changed from the phone.

**The server may still refuse it with:**

- **403** `FORBIDDEN` — Not permitted: a center the agent is not assigned to, or an action the role lacks.
- **403** `SHARED_VEHICLE` — A shared-fleet vehicle (`centerId: null`). Only the admin panel changes it.
- **404** `NOT_FOUND` — No vehicle with that id at any of your centers.
- **422** `UNPROCESSABLE` — The vehicle is out on a transfer.

## Changelog

Every server change that touches the app, newest first. Each dated section in Doc has the full SQL for it.

| Date | Change | What the app does |
| --- | --- | --- |
| 30 Dec 2026 | After the test round, ten parts in one entry: `wallet_entries.counts_on` on `/bootstrap` and the Wallet's "today" figures by it; rejected collections left out of "Collected Today" and Agent status; the Verification search; no "Loaded at" time on the dispatch form; no "Just now" on Stock; a collection or expense made under an older setting is accepted; a phone date that cannot be right counts on the day it arrived; a centre closed for now is named in `409 NO_CENTER_ASSIGNED`; two sends of one new record at once both get the saved record; NUL dropped from text and `TOTAL_TOO_LARGE` for a slip over 9,999,999.999 | One new column on `wallet_entries` (no Scope reset), its insert, `schema=20261230` on every `/bootstrap` call (the key is sent only to an app that asks) and the *Today's movement* query; two count queries; two Verification queries; remove one field and one label. Nothing to change for parts 6, 7, 9 and 10. Part 8: show the server's sentence when a centre is closed for now. See the 30 Dec 2026 entry |
| 23 Dec 2026 | Photos: when and where each was taken. `capturedAt` and `gps` on each photo of `POST /uploads/batch`; `collections.photo_away` | Four phone-only columns on `photos` and one on `collections` (no Scope reset); record the time and location when the camera takes a photo and send them with the request for the upload link, only after the server release; show a "Photo away" flag to the supervisor and leave those out of Select all |
| 23 Dec 2026 | The driver's name and photos are required or optional per agent (same `center_channels` columns, now the signed-in agent's own values); an empty optional name becomes `Driver 07-012`; the weight gap stops the save; New collection without the “Select Waste Items” step. No new table, column or endpoint | Nothing for the per-agent values. Fill in the name at Submit and print it; disable Next and Submit while a line is over the weight gap; open the items step directly, with "Add another material" and remove on each line; Configure Material List opens from the home menu |
| 18 Dec 2026 | Sign-in: `POST /auth/send-otp` answers `404 PHONE_NOT_REGISTERED` or `403 ACCOUNT_SUSPENDED` for a number that cannot sign in, instead of `200` | Stay on the phone number screen and show `error.message` |
| 18 Dec 2026 | What each centre asks for: `center_channels.giver_name_required`, `photos_required`, `weight_gap_percent`, and `collections.weight_gap`; approving several collections at once, `POST /collections/approve` | Four columns and a Scope reset; the name and photos optional where set; the weight gap check; Select, Select all and Approve on SUP-M02 |
| 18 Dec 2026 | Pay later and the print count: `paidBy: PENDING` at submit, `collections.paid_at` and `print_count`, `POST /collections/{id}/pay`, `PUT /collection-prints/{id}` | A third payment choice, a To pay list and a Pay step; report every print and print "Duplicate copy N" from the second; see the 18 Dec 2026 entry "Pay later (Pending) and the print count". Today's app keeps working without it. |
| 1 Dec 2026 | Expense subcategories: a new reference table expense\_subcategories, expenses.subcategory\_id, and an optional subcategoryId on PUT /expenses | A second, optional picker on Log Expense; see the 1 Dec 2026 entry. Today's app keeps working without it. |
| 1 Dec 2026 | No new field, table or query. The office can switch off a person's phone app access on its own (beside Active). The server then answers 403 ACCOUNT\_SUSPENDED, with its own message, to every request from that phone, and sends no sign-in code to that number | Nothing new if the app already shows the server's message for ACCOUNT\_SUSPENDED and signs out; see the 1 Dec 2026 entry. |
| 26 Nov 2026 | The longer document numbers are always on: no company switch any more | Nothing to build; see the 26 Nov 2026 entry. |
| 24 Nov 2026 | No API change. Completes the 20 Nov update: the centre's material names on Stock and transfer lists; the document number card on collections from before the server update; when the new numbers appear | Show the centre's name with the standard name under it on Stock (SUP-M03), the supervisor's Stock list, the agent's Transfers and the supervisor's Transfer Requests, quantities still in the material's own unit; hide the Document number card when a synced collection has none. Full SQL in the SQLite doc's entry of the same date, and below |
| 20 Nov 2026 | Fixed-point update: each agent's collection types and zones (me.centers\[\].assignment, zones, zone\_id on givers); a centre's alias and counting unit per material (center\_items) and the unit a line was counted in; the server's document number on collections; the supervisor's Prices screen with price change requests (center\_prices, price\_requests, PUT /price-requests/{id}, PRICE\_REQUEST\_DECIDED); transfers to another LLP (company\_code, between\_llps); appBuild on /bootstrap; me in the verify-otp answer; longer document numbers once switched on | Four new tables, new columns and a Scope reset; offer only the agent's types and givers of their zones; aliases and centre units on the collection form; a Document number card; the new Prices screen; Select Destination with other LLPs. Full SQL in the SQLite doc's entry of the same date, and below |
| 20 Oct 2026 | Supervisor Stock screen (SUP-M03): the Figma frames show stages, bins and machines that do not exist. No API change | One screen: RM items of the active centre, totals per unit, Plastic and Non-plastic tabs, free to send. Layout and SQL in the SQLite Schema & Queries doc, entry of the same date |
| 20 Oct 2026 | Push notifications through Firebase: a push the moment a notification is made; role and center\_id on every notification; POST /devices/test-push. The notifications table stays the record | Add Firebase; ask permission after login; create three Android channels; send the token on every launch and on refresh, delete it at sign-out; banner when open, open the deep link on tap; two columns on notifications, list by active role. Details below |
| 16 Oct 2026 | No API change. What to do when a queued write is refused because the record moved on while it waited: a task cancelled by the supervisor (409 CANCELLED), a draft discarded at the office (409 DRAFT\_DISCARDED), a collection no longer a draft (409 ALREADY\_SUBMITTED), a transfer cancelled (409 REJECTED) | Take the server's state and drop the write instead of parking it as failed; tell the agent why. SQL for each case. Details below |
| 13 Oct 2026 | The supervisor's photo: me.supervisor.photoUrl on /bootstrap and /auth/me, for the Raise Request card and Contact Supervisor | One more sync\_meta key (supervisor\_photo\_url), no table change; show the photo, else initials. Details below |
| 12 Oct 2026 | The approval note reaches the agent: dispatch.note on transfers, dispatch\_note on transfers rows, "Note: …" in the notification; a sale's note arrives the same way; an admin's change replaces it | One column on transfers (and a Scope reset for notes already given); save the note when approving; show it to the agent and on the supervisor's detail. Details below |
| 12 Oct 2026 | Requests carry a required follow-up date and time (AG-M08 "Next Follow-up Date & Time"): followUpAt on PUT /requests/{id}, follow\_up\_at on requests rows | One column on requests, no Scope reset; the form field and followUpAt in the body; show it to the agent and supervisor, Overdue when open past it. Details below |
| 12 Oct 2026 | Materials carry is\_active: a material the admin switches off keeps arriving with 0 (and no center\_items rows) instead of vanishing | One column on items, no Scope reset; offer only is\_active = 1 where a material is picked, name any by id. Details below |
| 12 Oct 2026 | Ragpicker phones are stored and returned as the 10 digits, without +91 (MRF people and logins keep +91) | Nothing to build: the app may still send +91, and shows the number as it comes. Details below |
| 8 Oct 2026 (part 4) | Supervisor transfer screens (the manager's CM-M03, changed screen by screen); the truck is arranged at approval from the Transfer Vehicles list or typed in with its fee; TRANSFERS added to the supervisor's modules | New table transfer\_vehicles, six transfers columns, a Scope reset; approve sends vehicle; the agent's Vehicle Details is pre-filled with the arranged truck. Details below |
| 8 Oct 2026 (part 3) | Category requests carry who asked and the decision (who, when, why rejected); slip numbers explained in full (no rule change) | Four columns on category\_requests and a Scope reset; show the rejection reason to the agent and who asked to the supervisor. Details below |
| 8 Oct 2026 (part 2) | Free stock on raise and approve; approved transfers changed or cancelled from the web (cancelled = REJECTED with "Cancelled after approval:"); null accepted for every empty optional field | No migration. Cap the quantity at free stock; clear dispatch drafts of rejected transfers; on a dispatch answered 409 REJECTED, drop it and fetch the transfer. Details below |
| 8 Oct 2026 | Transfer dispatch: two screens, one call. The handover body takes `vehiclePhotoUrls`, `weighbridgePhotoUrls` and an always-required `dispatchedWeight`; `photoUrls`, `weighbridgeUsed`, `driverPhone` and `vehicleId` are gone | Five new `transfers` columns, a Scope reset, the new body. Details below |
| 8 Oct 2026 | Transfer request: design notes, no API change | One item, a quantity box, `estimatedExpense` once, "Stock in hand", no destination step |
| 6 Oct 2026 | Item pictures: `items.image_url` | One column, a Scope reset, show the picture else the colour |
| 6 Oct 2026 | Location on collection submit and transfer handover (`gps`) | Two columns on `collections` and `transfers`, send `gps` or `null` |
| 5 Oct 2026 | Reference numbers from the server (`number` columns) | Store `number`; show "Not synced yet" while null |

### 20 Oct 2026 — Push notifications (Firebase)

A notification can now reach the phone as a push the moment it is made, not only at the next sync. Nothing else about notifications changes: they still arrive in `/bootstrap` as the `notifications` table, which stays the record. A push only says "something new, sync now", so a lost push loses nothing. Every notification also carries the **role** it is for and the **centre** it is about. Until the server switches push on, `POST /devices` answers `pushWorking: false` and no push comes: build and ship this anyway, it starts working without another app release.

**1. Firebase in the app.**

- Packages: `firebase_core`, `firebase_messaging`, `flutter_local_notifications`.
- `google-services.json`: send us the Android package name (`applicationId`) and we send the file back. It is our development Firebase project for now. Before go-live the client's own project replaces it: the app is rebuilt with their file, nothing else in the code changes, and each phone registers its new token at its next launch.
- iOS: later (needs an Apple developer account and an APNs key). Nothing to do now.

**2. Permission.** Ask once, after the first successful login, not on the login screen: `FirebaseMessaging.instance.requestPermission()` (Android 13+ needs it at runtime). Refused: everything still works through sync; show "Notifications are off" on the notification screen with a button to the phone's settings. Do not ask again.

**3. Android channels, created at start-up.** Every push names one of these three. The user can mute each one on its own in the phone's settings.

| Channel id | Name to show | Importance | Used for |
| --- | --- | --- | --- |
| `login_codes` | Login codes | High | A login code someone asked for (supervisor) |
| `tasks_requests` | Tasks and requests | High | Task assigned, called off or done; request raised or answered; the test push |
| `approvals_money` | Approvals and money | Default | Collections, expenses, cash requests, transfers decided |

**4. The token.**

- **After login and on every app launch while signed in**: `getToken()`, then `POST /devices` with it, the same call and body as today (`token`, `platform`, `deviceId`, `deviceModel`, `deviceBrand`, `osVersion`). Sending the same token again is how the server knows the phone is still in use: a phone not registered for 60 days stops getting pushes.
- `onTokenRefresh`: `POST /devices` with the new token.
- No network: try again at the next launch. It is not a record, so no outbox item.
- **Sign-out**, while still signed in: `DELETE /devices/{token}`, then `FirebaseMessaging.instance.deleteToken()`, then clear the session. No network at sign-out: keep the token in shared preferences (signing out clears the tables) and call `deleteToken()` at the next launch that has a network. Firebase then refuses that token and the server forgets it at its next push.
- One phone, two people: the token belongs to whoever registered it last, so always register right after login.

**5. What a push carries.** All `data` values are strings; an empty string means none.

| Part | Content |
| --- | --- |
| `notification.title`, `notification.body` | What the phone shows. A login code reads "Login code requested" / "For Amit Sharma. Open the app to see the code.": the code itself is only in the list, inside the signed-in app |
| `data.notificationId` | `notifications.id`; empty for a test push |
| `data.type` | As `notifications.type`, or `TEST_PUSH` |
| `data.deepLink` | As `deep_link`; empty when there is nothing to open |
| `data.role` | `AGENT`, `SUPERVISOR`; empty when none |
| `data.centerId` | The centre it is about; empty when none |

Firebase keeps a push for a phone that is offline for 5 minutes (login codes: the code's own life), 1 day (tasks and requests) or 3 days (the rest). After that only the sync brings it.

**6. When it arrives.**

| The app is | The phone | The app does |
| --- | --- | --- |
| Open | Shows nothing by itself | `onMessage`: show an in-app banner with the title and body, and start a `/bootstrap` (at most one every 10 seconds). A tap on the banner counts as a tap on the notification |
| In the background or closed | Shows it on its channel | Nothing on arrival. Never show it again from the background handler (it would appear twice), and do not sync from there |
| Tapped | Opens the app | `onMessageOpenedApp` (was in the background) or `getInitialMessage()` (was closed): sync, mark it read, open `data.deepLink` (empty: the notification list). When `data.role` is not the active role, offer to switch first |

**7. Never twice.** The list is drawn only from the `notifications` table; a push is never inserted as a row. The push is the alert, the `/bootstrap` row is the entry, with the same id. A notification that came only by sync (push lost, phone off too long) simply appears in the list. A `TEST_PUSH` has no row: show it, store nothing.

**8. Several roles, one list.** Every notification of every role a person holds comes to each of their phones; the server keeps no active role. Show the active role's first, the others below marked "For your Supervisor role" (the role's name), and an unread count beside each other role on the role switcher. Nobody gets a notification about their own action.

**9. The SQL.** Once, the two columns (no Scope reset; older rows stay null and show under every role):

```sql
ALTER TABLE notifications ADD COLUMN role TEXT;                          -- AGENT | SUPERVISOR; null on rows before 20 Oct 2026
ALTER TABLE notifications ADD COLUMN center_id TEXT REFERENCES centers (id); -- the centre it is about; null when none
CREATE INDEX ix_notifications_role ON notifications (role, created_at);
```

Every `/bootstrap`, the whole `notifications` upsert:

```sql
INSERT INTO notifications (id, type, title, body, deep_link, role, center_id, created_at, read_at, sync_state)
VALUES (:id, :type, :title, :body, :deep_link, :role, :center_id, :created_at, :read_at, 'synced')
ON CONFLICT (id) DO UPDATE SET
  type = excluded.type, title = excluded.title, body = excluded.body,
  deep_link = excluded.deep_link,
  role = excluded.role, center_id = excluded.center_id,     -- new
  created_at = excluded.created_at, read_at = excluded.read_at,
  sync_state = 'synced'
WHERE notifications.sync_state = 'synced';
```

The list, the active role's first (`:active_role` is `sync_meta.active_role`; `for_role_name` labels the others):

```sql
SELECT n.*, r.role_name AS for_role_name,
  CASE WHEN n.role IS NULL OR n.role = :active_role THEN 0 ELSE 1 END AS other_role
FROM notifications n
LEFT JOIN my_roles r ON r.role_key = n.role
ORDER BY other_role, n.created_at DESC;
```

The bell, and the count per other role on the role switcher:

```sql
SELECT COUNT(*) FROM notifications
WHERE read_at IS NULL AND (role IS NULL OR role = :active_role);

SELECT role, COUNT(*) AS unread FROM notifications
WHERE read_at IS NULL AND role IS NOT NULL AND role <> :active_role
GROUP BY role;
```

A tapped push, after the sync (`:notification_id` is `data.notificationId`), plus `POST /notifications/{id}/read` in the outbox as today. No row changed means the sync has not landed yet: open `data.deepLink` anyway and mark it read after the next sync.

```sql
UPDATE notifications SET read_at = :now, sync_state = 'pending'
WHERE id = :notification_id AND read_at IS NULL;
```

**10. Checking it works.** `POST /devices/test-push` with `{}` sends "Test notification" to every phone the person is signed in on, and answers per phone: `platform`, `deviceModel`, `tokenEnd` (last six characters), `sent`, `error`. Send `{"token": "…"}` for one phone. Worth a "Send a test notification" button in Settings or a debug menu. `error: messaging/registration-token-not-registered` means Firebase no longer knows that token: the server has removed it, and the next launch registers a fresh one.

### 16 Oct 2026 — When the record moved on while your write was waiting

No API change; this is how the app should read four answers it can already get.

**Why it happens.** The agent acts offline (completes a task, saves a draft, dispatches a transfer), so the row is `pending` and its write waits in the outbox. Meanwhile someone else closes that record: the supervisor cancels the task, the office discards the draft, the admin cancels the transfer. The next `/bootstrap` brings that change, but **Step 4 never writes over a pending row**, so the phone skips it, and the cursor moves on: **that change will not be sent again**. When the queued write then reaches the server, it is refused with a `409` that says what happened.

The general rule ("any other 4xx: park it as failed") is wrong for these four: the write can never succeed, and the row would stay wrong for good. Instead, **take the server's state, drop the write, and tell the agent**.

| Answer | To | What happened | What the app does |
| --- | --- | --- | --- |
| `409 CANCELLED` | `POST /tasks/{id}/complete` | The supervisor called the task off first | Drop the item and its photos; the task becomes **Cancelled** (synced). Tell the agent: "This task was called off by *assigned\_by\_name*. Your update wasn't needed." |
| `409 DRAFT_DISCARDED` | `PUT /collections/{id}` (draft save) | The office discarded the draft in the panel | Drop the queued draft saves. If a **submit** for it is still queued, keep it and the draft: the submit goes through (it undoes the discard). Otherwise delete the draft, its lines and photos. Tell the agent: "This draft was discarded at the office." |
| `409 ALREADY_SUBMITTED` | `PUT /collections/{id}` (draft save) or `DELETE /collections/{id}` (discard) | The collection is no longer a draft: it was submitted (and may since be approved or rejected) | Drop that item, then `GET /collections/{id}` and write the answer onto the row as synced, as you write a submit's answer. A rejected one can then be corrected and resubmitted as usual |
| `409 REJECTED` | `POST /transfers/{id}/handover` | The transfer was refused, or cancelled after approval, before the dispatch arrived | Drop the dispatch and its photos; the transfer goes back to **Rejected** with the handover fields cleared; then `GET /transfers/{id}` for the reason |

Unchanged, for completeness: `409 NOT_PENDING` and `409 ALREADY_CLOSED` (someone already decided, answered or cancelled it) still mean **done**; the next `/bootstrap` shows the result.

**Still real refusals** (keep the "failed" handling and show the message): `409 ALREADY_SUBMITTED` on a **submit** (the same collection submitted earlier with different content), `ALREADY_LOGGED`, `ALREADY_DISPATCHED`, `ALREADY_RAISED`, `DUPLICATE_REQUEST`, and every `422`.

**The SQL, case by case** (`:seq` is the outbox item that was answered, `:id` its record):

```sql
-- 409 CANCELLED on POST /tasks/{id}/complete
BEGIN;
DELETE FROM outbox_photos WHERE outbox_seq = :seq;
DELETE FROM outbox WHERE seq = :seq;
DELETE FROM photos WHERE owner_table = 'tasks' AND owner_id = :id;   -- and their local files
UPDATE tasks SET status = 'CANCELLED', completed_at = NULL, photo_urls = '[]', sync_state = 'synced'
WHERE id = :id;
COMMIT;
```

```sql
-- 409 DRAFT_DISCARDED on PUT /collections/{id}
BEGIN;
DELETE FROM outbox_photos
WHERE outbox_seq IN (SELECT seq FROM outbox
                     WHERE entity = 'collections' AND entity_id = :id AND kind = 'draft_save');
DELETE FROM outbox WHERE entity = 'collections' AND entity_id = :id AND kind = 'draft_save';
-- A queued submit still goes through and undoes the discard: keep the draft for it.
-- With nothing else queued for it, the draft leaves the phone.
DELETE FROM photos
WHERE ((owner_table = 'collections' AND owner_id = :id)
    OR (owner_table = 'collection_items'
        AND owner_id IN (SELECT id FROM collection_items WHERE collection_id = :id)))
  AND NOT EXISTS (SELECT 1 FROM outbox WHERE entity = 'collections' AND entity_id = :id);
DELETE FROM collection_items
WHERE collection_id = :id
  AND NOT EXISTS (SELECT 1 FROM outbox WHERE entity = 'collections' AND entity_id = :id);
DELETE FROM collections
WHERE id = :id
  AND NOT EXISTS (SELECT 1 FROM outbox WHERE entity = 'collections' AND entity_id = :id);
COMMIT;
```

```sql
-- 409 ALREADY_SUBMITTED on PUT /collections/{id} or DELETE /collections/{id}
BEGIN;
DELETE FROM outbox_photos WHERE outbox_seq = :seq;
DELETE FROM outbox WHERE seq = :seq;
COMMIT;
-- Then GET /collections/{id}. If nothing else is queued for it
-- (SELECT 1 FROM outbox WHERE entity = 'collections' AND entity_id = :id returns no row),
-- write the answer onto the collections row and replace its collection_items, exactly as
-- for a submit's answer, with sync_state = 'synced'.
```

```sql
-- 409 REJECTED on POST /transfers/{id}/handover
BEGIN;
DELETE FROM outbox_photos WHERE outbox_seq = :seq;
DELETE FROM outbox WHERE seq = :seq;
DELETE FROM photos
WHERE owner_table = 'transfers' AND owner_id = :id AND field IN ('vehicle', 'weighbridge');
UPDATE transfer_items SET dispatched_qty = NULL WHERE transfer_id = :id;
UPDATE transfers
SET status = 'REJECTED', handed_over_at = NULL, vehicle_plate = NULL, driver_name = NULL,
    dispatched_weight = NULL, bale_count = NULL, gps_lat = NULL, gps_lng = NULL,
    sync_state = 'synced'
WHERE id = :id;
COMMIT;
-- Then GET /transfers/{id} and write the reason:
UPDATE transfers
SET rejection_reason = :reason,          -- data.rejection.reason
    decided_by_name  = :decided_by_name, -- data.rejection.by.name
    approved_at      = :decided_at       -- data.rejection.at
WHERE id = :id;
```

**Items already parked as failed** with one of these answers (for example a task completion that failed before this entry): apply the same handling once when the app updates, by reading `outbox` rows with `status = 'failed'` and `last_error` starting with `409 CANCELLED`, `409 DRAFT_DISCARDED`, `409 ALREADY_SUBMITTED` (draft save or discard only) or `409 REJECTED` (handover only).

### 13 Oct 2026 — The supervisor's photo (`me.supervisor.photoUrl`)

The supervisor block now carries their photo, for the "TO :" card on Raise Request (AG-M08) and for Contact Supervisor. It is the photo the supervisor set on their own profile. Additive: nothing that reads the old shape breaks.

| Where | Change |
| --- | --- |
| `GET /bootstrap`, `me.supervisor` | New `photoUrl`: a URL, or null when they have no photo. `name` and `phone` unchanged. |
| `GET /auth/me`, `supervisor` | The same new `photoUrl`. |
| `supervisor` itself | Still null when no reporting manager is set. It is the reporting manager whatever roles the user holds, so an agent who is also a supervisor sees their own manager. |

`me` is sent whole on every `/bootstrap`, so a new photo, or a new reporting manager, arrives on the next sync. No table changes and no Scope reset: it is one more `sync_meta` key.

**1. Every `/bootstrap`: store it.** The whole `sync_meta` write in Step 2, with the one new key:

```sql
INSERT OR REPLACE INTO sync_meta (key, value) VALUES
  ('user_id', :user_id), ('user_name', :user_name), ('user_phone', :user_phone),
  ('user_photo_url', :user_photo_url),
  ('supervisor_name', :supervisor_name), ('supervisor_phone', :supervisor_phone),  -- null when no supervisor
  ('supervisor_photo_url', :supervisor_photo_url),  -- new: null when no supervisor or no photo
  ('session_expires_at', :expires_at);
```

**2. Reading it.** The whole query, with the new key:

```sql
SELECT key, value FROM sync_meta
WHERE key IN ('user_name', 'user_phone', 'user_photo_url',
              'supervisor_name', 'supervisor_phone', 'supervisor_photo_url', 'session_expires_at');
```

**3. Showing it.**

- **Raise Request (AG-M08), the "TO :" card:** the photo, then "TO : {supervisor\_name}". Use the name as it comes; do not add "(Supervisor)" from the role, since for someone who is also a supervisor it is their manager.
- **Contact Supervisor:** the same photo beside the name and phone.
- **No photo, or offline before it was ever loaded:** a circle with their initials. Cache the image like other photos so it shows offline after the first load.
- **`supervisor_name` is null** (no reporting manager): "No supervisor set: ask your admin to set one." A request raised then still saves, but goes to nobody until an admin answers it from the panel.

### 12 Oct 2026 — Transfers carry the note for the agent (`dispatch_note`)

The note the supervisor types when approving ("Note" on Select Destination) now reaches the agent. Before, the server kept it only in its audit log. A sale's note from the sales team now arrives the same way.

| Where | Change |
| --- | --- |
| `POST /transfers/{id}/approve` (supervisor) | Body unchanged: `note`, up to 255 characters, null or left out for none. It is now saved on the transfer. |
| `GET /transfers`, `GET /transfers/{id}` | New `dispatch.note`: string, or null when there is none. |
| `GET /bootstrap`, `transfers` rows | New `dispatch_note`: string or null. On transfers and sales alike. |
| The agent's "Transfer approved" notification | Ends with "Note: …" when there is a note. |
| Admin changes an approved transfer on the web | A new note replaces the old one, and the agent gets "Transfer changed" ending "note: …". It arrives in the next `/bootstrap`; nothing for the app to do. |
| A sale | The sales team's note is the transfer's `dispatch_note`; a change to the sale replaces it. |

Transfers approved before 12 Oct 2026 get their note back from the server's log.

**1. Once: the column.** To get the notes of transfers already on the phone, run a **Scope reset** once after the upgrade, after the outbox has emptied: a transfer is only sent again when it changes.

```sql
ALTER TABLE transfers ADD COLUMN dispatch_note TEXT;
```

**2. Every `/bootstrap`: store it.** The whole `transfers` upsert, with the new column:

```sql
INSERT INTO transfers (id, center_id, type, status, number, destination_id, destination_name,
  truck_expected_at, dispatch_note, transfer_vehicle_id, planned_vehicle_number, planned_vehicle_ownership,
  transporter_name, transfer_fee, fixed_qty, estimated_expense, vehicle_plate, driver_name,
  requested_by, requested_by_name, requested_at, decided_by_name, approved_at, rejection_reason,
  handed_over_at, dispatched_weight, bale_count, vehicle_photo_urls, weighbridge_photo_urls,
  vehicle_differs, updated_at, sync_state)
VALUES (…, 'synced')
ON CONFLICT (id) DO UPDATE SET
  status = excluded.status, number = excluded.number,
  destination_id = excluded.destination_id, destination_name = excluded.destination_name,
  truck_expected_at = excluded.truck_expected_at,
  dispatch_note = excluded.dispatch_note,           -- new
  transfer_vehicle_id = excluded.transfer_vehicle_id,
  planned_vehicle_number = excluded.planned_vehicle_number,
  planned_vehicle_ownership = excluded.planned_vehicle_ownership,
  transporter_name = excluded.transporter_name, transfer_fee = excluded.transfer_fee,
  fixed_qty = excluded.fixed_qty, estimated_expense = excluded.estimated_expense,
  vehicle_plate = excluded.vehicle_plate, driver_name = excluded.driver_name,
  decided_by_name = excluded.decided_by_name, approved_at = excluded.approved_at,
  rejection_reason = excluded.rejection_reason, handed_over_at = excluded.handed_over_at,
  dispatched_weight = excluded.dispatched_weight, bale_count = excluded.bale_count,
  vehicle_photo_urls = excluded.vehicle_photo_urls,
  weighbridge_photo_urls = excluded.weighbridge_photo_urls,
  vehicle_differs = excluded.vehicle_differs, updated_at = excluded.updated_at,
  sync_state = 'synced'
WHERE transfers.sync_state = 'synced';
```

**3. Supervisor approves: save the note locally too.** The whole approve transaction, with the one new line. `:note` is the "Note" box on Select Destination, trimmed; NULL when empty. The design caps it at 150 characters; the server takes up to 255.

```sql
BEGIN;
UPDATE transfers
SET status = 'APPROVED',
    destination_id = :destination_id, destination_name = :destination_name,
    truck_expected_at = :truck_utc,                     -- NULL when left empty
    transfer_vehicle_id = :transfer_vehicle_id,         -- NULL for a hired truck typed in
    planned_vehicle_number = :number, planned_vehicle_ownership = :ownership,
    transporter_name = :transporter_name,               -- NULL for a company truck
    transfer_fee = :fee,                                -- 0 for a company truck
    dispatch_note = :note,                              -- new; NULL when left empty
    decided_by_name = :my_name, approved_at = :now_utc,
    sync_state = 'pending'
WHERE id = :id AND status = 'REQUESTED';

INSERT INTO outbox (method, path, body, entity, entity_id, kind, refs, status, created_at)
VALUES ('POST', '/transfers/' || :id || '/approve', :body_json, 'transfers', :id, 'approve', '[]', 'queued', :now_utc);
COMMIT;
```

The body (`:body_json`):

```json
{
  "destinationFacilityId": "ed6cf8f9…",
  "vehicleArrivalTime": "2026-10-23T04:30:00.000Z",
  "vehicle": { "transferVehicleId": "<company truck id>" },
  "note": "Load the dry bales first."
}
```

**4. Showing it.** Agent, approved transfer (AG-M06 "Scheduled"), the whole query with the new column:

```sql
SELECT number, destination_name, truck_expected_at, planned_vehicle_number,
       dispatch_note                                    -- new
FROM transfers WHERE id = :id;
```

Supervisor, approved and dispatched detail (SUP-M11), unchanged (`t.*` now includes `dispatch_note`):

```sql
SELECT t.*, ce.name AS center_name FROM transfers t JOIN centers ce ON ce.id = t.center_id
WHERE t.id = :id;
```

- **Agent:** under the truck and time, "Note from supervisor: …" (for a sale, "Note: …"). Hidden when `dispatch_note` is NULL.
- **Supervisor:** "Note for the agent: …" under "Approved by". Hidden when NULL.
- **Never on a pending or rejected transfer:** it is set only by approving or by a sale.
- **Figma:** neither screen has a place for it yet; the designer is adding one.

### 12 Oct 2026 — Requests carry a required follow-up date and time

Raise Request (AG-M08) has a required **Next Follow-up Date & Time**. `PUT /requests/{id}` now requires `followUpAt` (UTC); a body without it is refused with `400 VALIDATION_ERROR`, `details[0].field = "followUpAt"`. Every request comes back with `followUpAt`, and every `requests` row in `/bootstrap` with `follow_up_at`. Requests raised before 12 Oct 2026 have it null. The supervisor's "New request" notification ends with "Follow up by 16 Aug, 3:00 pm" (IST).

**1. Once: the column.** No Scope reset: older requests have no follow-up time on the server either.

```sql
ALTER TABLE requests ADD COLUMN follow_up_at TEXT;   -- UTC, e.g. 2026-08-16T09:30:00.000Z
```

**2. Every `/bootstrap`: store it.** The whole `requests` upsert, with the new column:

```sql
INSERT INTO requests (id, number, center_id, created_by, created_by_name, body, priority, status,
  follow_up_at, answer, answered_at, photo_urls, created_at, sync_state)
VALUES (:id, :number, :center_id, :created_by, :created_by_name, :body, :priority, :status,
  :follow_up_at, :answer, :answered_at, :photo_urls, :created_at, 'synced')
ON CONFLICT (id) DO UPDATE SET
  number = excluded.number, center_id = excluded.center_id,
  created_by_name = excluded.created_by_name, body = excluded.body,
  priority = excluded.priority, status = excluded.status,
  follow_up_at = excluded.follow_up_at,          -- new
  answer = excluded.answer, answered_at = excluded.answered_at,
  photo_urls = excluded.photo_urls, created_at = excluded.created_at,
  sync_state = 'synced'
WHERE requests.sync_state = 'synced';
```

**3. Raise Request: the form and the write.**

- **The field:** "Next Follow-up Date & Time \*", a date and time picker shown in IST, e.g. "16 Aug 2026, 03:00 PM". **Submit Request** stays disabled until it is filled.
- **Not in the past:** the picker cannot choose a time before now. The server does not check this, because a request queued offline may arrive after its follow-up time.
- **Stored and sent as UTC:** 16 Aug 2026, 03:00 PM IST is `2026-08-16T09:30:00.000Z`.

```sql
BEGIN;
INSERT INTO requests (id, center_id, created_by, created_by_name, body, priority, status,
  follow_up_at, photo_urls, created_at, sync_state)
VALUES (:id, :center_id, :me, :my_name, :body, :priority, 'OPEN',
  :follow_up_at_utc,                              -- new, required
  '[]', :now_utc, 'pending');
INSERT INTO outbox (method, path, body, entity, entity_id, kind, status, created_at)
VALUES ('PUT', '/requests/' || :id, :body_json, 'requests', :id, 'raise', 'queued', :now_utc);
-- plus one outbox_photos row per photo, as for any write with photos
COMMIT;
```

The body (`:body_json`):

```json
{
  "centerId": "15c937a9…",
  "body": "Weight scale calibrated using 10kg standard test weight. Zero-error verified.",
  "priority": "LOW",
  "followUpAt": "2026-08-16T09:30:00.000Z",
  "photoUrls": ["https://…/requests/….jpg"]
}
```

A request queued by an older build without `followUpAt` is refused with `400` and parks as `failed`; open it in the form so the agent can add the time, then queue it again.

**4. Showing it.** Agent, the requests list (unchanged query; show `follow_up_at` on each card):

```sql
SELECT * FROM requests WHERE created_by = :me ORDER BY created_at DESC;
```

Supervisor, requests to answer, with an overdue flag for a request still open past its follow-up time (`:now_utc` in the same `YYYY-MM-DDTHH:MM:SS.sssZ` form, so the strings compare in time order):

```sql
SELECT r.*,
       (r.follow_up_at IS NOT NULL AND r.follow_up_at < :now_utc) AS overdue   -- new
FROM requests r
WHERE r.center_id IN (SELECT center_id FROM my_centers) AND r.status = 'OPEN'
ORDER BY CASE r.priority WHEN 'HIGH' THEN 0 WHEN 'NORMAL' THEN 1 ELSE 2 END, r.created_at;
```

Show "Follow up by 16 Aug, 3:00 PM" on the card and on Resolve Request, and an "Overdue" chip when `overdue = 1`. A null `follow_up_at` (older requests) shows nothing. Answering is unchanged. The supervisor screens (SUP-M06) do not show this yet in Figma; the designer is adding it.

### 12 Oct 2026 — Materials carry `is_active`

Every `items` row in `/bootstrap` now has `is_active`. A material the admin switches off keeps arriving, with `0`, so old collections, transfers and stock keep its name. It has no `center_items` rows, so neither picker offers it; switching it back on brings back its rows with the place and tick it had. No endpoint changes.

**1. Once: the column.** No Scope reset: the default fills the rows already on the phone.

```sql
ALTER TABLE items ADD COLUMN is_active INTEGER NOT NULL DEFAULT 1;
```

**2. Every `/bootstrap`: store it.** The `items` insert in Step 3 takes the new column:

```sql
DELETE FROM items;
INSERT INTO items (id, name, category_name, material_type, colour, image_url,
                   hsn_code, unit_code, unit_name, is_active)
VALUES (…);                                                -- per row
```

**3. Collection form: offer only active materials.** The whole query, with the one new line:

```sql
SELECT i.id, i.name, i.unit_code, i.unit_name, i.colour, i.image_url, i.material_type,
       CASE WHEN ch.show_price = 1 THEN ci.rate END AS rate
FROM center_items ci
JOIN items i            ON i.id = ci.item_id
JOIN center_channels ch ON ch.center_id = ci.center_id AND ch.channel = ci.channel
WHERE ci.center_id = :center AND ci.channel = :channel AND ci.is_selected = 1
  AND i.is_active = 1                   -- new
ORDER BY ci.sort_order;
```

**4. Configure Material List: list and save only active materials.** A switched-off material is not shown, so it is not in the saved list either:

```sql
-- One tab: PLASTIC, or NON_PLASTIC (which also holds MIXED)
SELECT i.id, i.name, i.colour, ci.is_selected, ci.sort_order
FROM center_items ci JOIN items i ON i.id = ci.item_id
WHERE ci.center_id = :center AND ci.channel = :channel
  AND i.is_active = 1                   -- new
  AND (CASE WHEN :tab = 'PLASTIC' THEN i.material_type = 'PLASTIC'
            ELSE i.material_type IN ('NON_PLASTIC', 'MIXED') END)
ORDER BY ci.is_selected DESC, ci.sort_order;

-- Save the tab: every row shown above, in the order shown (unchanged)
UPDATE center_items SET is_selected = :sel, sort_order = :pos, sync_state = 'pending'
WHERE center_id = :center AND channel = :channel AND item_id = :item_id;   -- per item
-- outbox: PUT /item-config with centerId, collectionChannel, tab and items (the rows shown)
```

**5. Naming a material on old records: no change.** Collection history and detail, transfers and stock look a material up by `item_id`; those queries stay as they are and must not filter on `is_active`.

**6. Stock of a switched-off material: no query change.** Stock in hand and Free to send join `stock` to `items`. Until now a switched-off material had no `items` row, so its stock dropped out of both lists. It now shows, and can still be sent on a transfer: intended, since material on hand still has to leave.

**Order of work.** Add the column (step 1) before, or in the same release as, anything else: if the app inserts `items` rows with every key it receives, the insert fails until the column exists. Steps 2 to 4 can follow; until they ship, the pickers still cannot show a switched-off material, because it has no `center_items` rows.

### 12 Oct 2026 — Ragpicker phones are the 10 digits, without +91

A ragpicker's phone is stored and returned as the 10 digits the person gave (`9700000009`), never `+919700000009`. MRF people's and users' phones keep `+91`. No table, column or query changes.

- **Sending:** `PUT` and `PATCH /ragpickers/{id}` still accept `9700000009` or `+919700000009`; the server drops the +91 and answers with the 10 digits. Keep the row the answer returns.
- **Numbers already on the phone:** older numbers are cleaned once on the server after the release, and arrive with the next `/bootstrap` as a `ragpickers` `replace`. The usual Step 3 refreshes them:

```sql
DELETE FROM ragpickers WHERE sync_state = 'synced';
INSERT OR IGNORE INTO ragpickers (id, center_id, name, phone, id_number, photo_url, is_active)
VALUES (:id, :center_id, :name, :phone, :id_number, :photo_url, :is_active);          -- per row
```

- **Showing it:** show the number as stored. If a screen adds a prefix for display, add it only when the stored number has none.

### 8 Oct 2026 (part 4) — Supervisor transfer screens; the truck is arranged at approval

The supervisor now approves and rejects transfers in the app, and approving a stock transfer **requires the truck**: one from the company's Transfer Vehicles list (a hired one with its fee; a company truck is free), or a hired truck typed in with its fee. The agent sees the arranged truck, never the fee, and a different truck at dispatch is accepted and flagged.

1. **Once:** create `transfer_vehicles`, add six columns to `transfers`, then one Scope reset after the server release:

```sql
CREATE TABLE transfer_vehicles (
  id TEXT PRIMARY KEY, number TEXT NOT NULL, ownership TEXT NOT NULL,
  transporter_name TEXT, vehicle_type TEXT, capacity_kg REAL
);
ALTER TABLE transfers ADD COLUMN transfer_vehicle_id TEXT;
ALTER TABLE transfers ADD COLUMN planned_vehicle_number TEXT;
ALTER TABLE transfers ADD COLUMN planned_vehicle_ownership TEXT;
ALTER TABLE transfers ADD COLUMN transporter_name TEXT;
ALTER TABLE transfers ADD COLUMN transfer_fee REAL;
ALTER TABLE transfers ADD COLUMN vehicle_differs INTEGER NOT NULL DEFAULT 0;
```

2. **Every `/bootstrap`:** `transfer_vehicles` arrives as `replace` (supervisors only); the transfer upsert stores the six new columns.
3. **Supervisor:** build the screens exactly as in *Supervisor transfer screens* above. Approve sends `vehicle` (`transferVehicleId` \[+ `transferFee` for a hired one\], or `vehicleNumber` + `transporterName` + `transferFee`); undo the local approval on `422`.
4. **Agent:** show the arranged truck on the approved card; open Vehicle Details with `planned_vehicle_number` filled in.

The exact SQL (table, upsert, approve and reject transactions, the three bodies, the answers and the undo, the agent's queries) is under *8 Oct 2026 (part 4)* in Doc.

### 8 Oct 2026 (part 3) — Category requests: who asked and the decision; slip numbers explained

A rejected category request used to reach the agent with no reason, and the supervisor's list could not name who asked. The "Reason/Description" box is unchanged: it is `reason`.

1. **Once:** add four columns, then one Scope reset after the server release:

```sql
ALTER TABLE category_requests ADD COLUMN requested_by_name TEXT;
ALTER TABLE category_requests ADD COLUMN decided_by_name TEXT;
ALTER TABLE category_requests ADD COLUMN decided_at TEXT;
ALTER TABLE category_requests ADD COLUMN decision_reason TEXT;
```

2. **Every `/bootstrap`:** store `requested_by_name`, `decided_by_name`, `decided_at` and `decision_reason` with the rest of the row.
3. **Asking:** the body is unchanged. The answer adds `requestedBy` and `decision` (`by`, `at`, `reason`; `null` while pending).
4. **Showing:** the agent's rejected card shows `decision_reason`, by whom and when; the supervisor's card shows `requested_by_name` and `reason`.

**Slip numbers:** no change to the rule. The new *Slip numbers* section above (under *Ids and reference numbers*) explains every part, when the number is made, reinstalls and the server's checks.

The exact SQL is under *8 Oct 2026 (part 3)* in Doc.

### 8 Oct 2026 (part 2) — Free stock, transfers changed or cancelled after approval, null for empty fields

No table, column or migration changes, and the current app keeps working. Four behaviours change once the server is deployed:

| Change | What the phone sees | What the app does |
| --- | --- | --- |
| Empty optional fields | `null` is accepted wherever a key is optional. Before, it got `400 VALIDATION_ERROR` (e.g. `note` / `INVALID_TYPE` on the dispatch). | Nothing: send `null` or leave the key out |
| Free stock | Raising is refused with `OVER_STOCK` when other open transfers already claim the stock. A supervisor's approve can answer `422 OVER_STOCK` too. | Cap the quantity at `qty_free`; show the error's message, which gives the figures |
| Changed after approval | `destination_id`, `destination_name`, `truck_expected_at` change on the next sync; notification `TRANSFER_APPROVED` "Transfer changed" | Nothing: Step 4's upsert writes them |
| Cancelled after approval | `status = 'REJECTED'`, `rejection_reason` = "Cancelled after approval: \<reason>"; notification `TRANSFER_REJECTED` "Transfer cancelled". A queued dispatch gets `409 REJECTED`. | Clear its dispatch draft; drop the queued dispatch and fetch the transfer |

The optional keys that now take `null`: on the dispatch `baleCount`, `weighbridgePhotoUrls`, `items`, `note`, `gps`; on raising `estimatedExpense`, `note`; `note` on a supervisor's approve, on an expense and on completing a task.

Steps for the app:

1. **Free stock.** Show and cap at `qty_free` = stock in hand less what the center's open transfers (`REQUESTED` or `APPROVED`) ask for in `transfer_items`.
2. **After every `/bootstrap`:** delete the `dispatch_draft:<id>` keys in `sync_meta` and the not-yet-queued `vehicle` / `weighbridge` photos of transfers that are now `REJECTED`. Close Vehicle Details or Weighbridge if it is open for one.
3. **A dispatch answered `409 REJECTED`:** do not park it as failed. Delete the outbox item and its photos, set the transfer back to `REJECTED` with its handover fields cleared and `sync_state = 'synced'`, then call `GET /transfers/{id}` for the reason. The `/bootstrap` that brought the rejection while the dispatch was queued skipped the row, and will not send it again.
4. **Optional:** label a rejected card "Cancelled" when `rejection_reason` starts with "Cancelled after approval:".

The exact SQL for each step is under *8 Oct 2026 (part 2)* in Doc.

### 8 Oct 2026 — Transfer dispatch: vehicle and weighbridge photos, loaded weight

The agent fills **Vehicle Details** (vehicle number, driver, vehicle photos) and then **Weighbridge** (loaded weight, bales, weighbridge photos). *Start Loading* only moves between the screens; **Submit Transfer** queues one `POST /transfers/{id}/handover` with both. Ship the app update with this server release: the old body is refused from it.

1. **Once, on upgrade:** add the columns, then do one Scope reset after the server release is live.

```sql
ALTER TABLE transfers ADD COLUMN driver_name TEXT;
ALTER TABLE transfers ADD COLUMN dispatched_weight REAL;
ALTER TABLE transfers ADD COLUMN bale_count INTEGER;
ALTER TABLE transfers ADD COLUMN vehicle_photo_urls TEXT NOT NULL DEFAULT '[]';
ALTER TABLE transfers ADD COLUMN weighbridge_photo_urls TEXT NOT NULL DEFAULT '[]';
-- photo_urls is no longer sent: stop reading or writing it (leave the column).
```

2. **Vehicle Details:** no call. Keep the typed values in `sync_meta` (`dispatch_draft:<id>`) and each photo in `photos` with `owner_table = 'transfers'`, `field = 'vehicle'`, purpose `TRANSFER_HANDOVER`.
3. **Weighbridge:** each photo in `photos` with `field = 'weighbridge'`.
4. **Submit Transfer:** one transaction sets `status = 'DISPATCHED'`, `handed_over_at`, `vehicle_plate`, `driver_name`, `dispatched_weight`, `bale_count`, each line's `dispatched_qty`, queues the outbox item and ties every photo of both screens to it in `outbox_photos`.
5. **Every `/bootstrap`:** store the five new columns in Step 4's upsert; `photo_urls` is no longer in the rows.

The body, once photos are uploaded:

```json
{
  "centerId": "9f1c…",
  "handedOverAt": "2026-10-08T06:30:00.000Z",
  "vehicleNumber": "GJ-05-AB-1234",
  "driverName": "Pankaj Tripathi",
  "vehiclePhotoUrls": ["https://…/transfers/….jpg", "https://…/transfers/….jpg"],
  "dispatchedWeight": 900,
  "baleCount": 12,
  "weighbridgePhotoUrls": ["https://…/transfers/….jpg"],
  "gps": { "lat": 21.1702, "lng": 72.8311 }
}
```

| Key | Rule |
| --- | --- |
| `vehicleNumber`, `driverName` | Required, typed. No driver phone |
| `vehiclePhotoUrls` | 1–10 |
| `dispatchedWeight` | Required, KG, more than 0 |
| `baleCount` | Optional, 1–9999; leave out when empty |
| `weighbridgePhotoUrls` | Optional, 0–10 |
| `items` | Leave out for a one-item transfer in KG (the weight is the quantity). Send `[{ "itemId", "quantity" }]` with the pieces for a PCS item |

The screens: "Weighbridge Slip" becomes **Weighbridge photos** (several, optional); the KG/PCS toggle goes (**Loaded weight (KG)**, plus **Pieces loaded** for a PCS item); the driver is typed; after Submit show **Dispatched**, not "Transfer Completed". The SQL for every step, the upsert and the error answers are under *8 Oct 2026* in Doc.

## 21 Oct 2026 — Requests: proof photos when the supervisor answers (Resolve Request Proof)

**Why.** The Resolve Request screen (SUP-M06) lets the supervisor attach photos as proof that the thing was fixed ("Weight scale calibrated…" with a photo of the scale). Until now the answer call took only the text, so there was nowhere to send them. It now takes them, and the agent sees them under the answer.

**What the server sends.** Each `requests` row in `/bootstrap` gains `answer_photo_urls`: a JSON array of URLs, `'[]'` when there are none. It is a separate list from `photo_urls`:

| Column | Whose photos | Shown on |
| --- | --- | --- |
| `photo_urls` | The agent's, attached when raising the request | "Attachment from Collection Agent" |
| `answer_photo_urls` (new) | The supervisor's (or an admin's from the panel), attached with the answer | "Resolve Request Proof" on an answered request, for the supervisor and the agent |

**The write.** Resolved Request queues `POST /requests/{id}/answer` with `{ "notes", "photoUrls" }`, like any write with photos: each photo is uploaded first (`POST /uploads`, purpose `REQUEST`), and the answer waits in the outbox until every photo has uploaded. The SQL is in the SQLite doc's entry of the same date.

**Rules the app follows**

- Photos are optional, and there is **no limit** on how many. Keep "Capture Photo" available after each photo is added; each one has its X to remove it before sending.
- The Description stays required. The server takes 3 to 2000 characters; the screen may cap it at 150 as designed.
- Keep proof photos apart from the agent's: they are separate in the database (`photos.field = 'answer'` on the phone, `answer_photo_urls` from the server). Never show one list as the other.
- Answered offline: the request shows Closed with the local proof photos at once, and the answer goes when there is signal.
- `409 ALREADY_CLOSED`: someone (often the admin, from the panel) answered first. Drop the write and take the server's answer.
- `422 INVALID_REQUEST` naming `photoUrls.N`: that photo did not reach storage from this phone. Upload it again, then resend.
- The agent's notification is unchanged (`REQUEST_CLOSED`, the description as its text). The agent's request detail shows the proof photos under the answer.

**Older app builds** keep working: `photoUrls` is optional, and an answer without it closes the request as before.

What stays: raising a request and its photos, and everything from the earlier entries.

## 21 Oct 2026 — Rejecting with reasons and optional remarks (collections, expenses, cash requests)

**Why.** The reject screens (Reject Collection, SUP-M02; Reject Cash Request and the expense reject, SUP-M04) have the reasons ticked and a separate, optional Remarks box. Until now the reject calls took one text, `reason`, so the remarks had nowhere of their own. They now have a field: `remarks`.

**What to send.**

| Screen part | Field | Rule |
| --- | --- | --- |
| Reasons ticked (required, one or more) | `reason` | The labels joined with ", ": `"Sufficient Existing Balance, Exceeds Advance Limit"`. With Other ticked, put the words typed for Other in its place. At least 3 characters, so at least one reason must be ticked |
| Remarks (optional) | `remarks` | As typed, trimmed. Leave it out, or send `null`, when empty |

The calls: `POST /collections/{id}/reject`, `POST /expenses/{id}/decide` and `POST /cash-requests/{id}/decide` (the last two with `"outcome": "REJECTED"`). All are queued in the outbox as before; the SQL is in the SQLite doc's entry of the same date.

**What the server sends back.** Each record keeps the two apart: `rejection_reason` and `rejection_remarks` on `collections`; `decision_reason` and `decision_remarks` on `expenses`; `decision_note` and `decision_remarks` on `cash_requests`. In the answers: `review.remarks` (collection) and `decision.remarks` (expense, cash request).

**Showing it.** Wherever a rejected collection, expense or cash request shows its reason (the agent's record and the supervisor's), show the remarks below it on their own line when there are any. The agent's rejection notification ends with "Remarks: …".

**Rules the app follows**

- Confirm Rejection stays disabled until at least one reason is ticked. Remarks never block it.
- The server takes up to 1000 characters for each; the Remarks box may cap at 150 as designed.
- Approving is unchanged: no reasons, no remarks.
- Older app builds keep working: `remarks` is optional.

What stays: approving, raising, logging, and everything from the earlier entries.

## 23 Oct 2026 — Rejecting a transfer with optional remarks (SUP-M11)

**Why.** Reject Transfer (SUP-M11, Screen 6) has the reasons ticked and a separate, optional Remarks box, but `POST /transfers/{id}/reject` took one text, `reason`, and refused anything else with `400 UNRECOGNIZED_KEYS`. It now has a field for the remarks, as collections, expenses and cash requests have had since 21 Oct.

**The call.** `POST /transfers/{id}/reject` with `{ "reason", "remarks" }`, queued in the outbox as before:

- `reason` (3–1000 characters): the ticked labels joined with ", ", e.g. "No Vehicle Available, Incorrect Material / Weight Details".
- `remarks` (new, optional, up to 1000 characters): the Remarks box, trimmed. Leave it out, or send `null`, when empty. "Other" still needs Remarks.

Older builds keep working: `remarks` is optional. An outbox item that already failed with `400 UNRECOGNIZED_KEYS` can be sent again unchanged once the server release with this change is live.

**What the server sends back.** The transfer keeps the two apart: `rejection.remarks` in the answer, and a new column `rejection_remarks` on the `transfers` row of `/bootstrap` (`null` when none). The agent's "Transfer refused" notification ends with "Remarks: …" when there are any. A transfer the admin cancelled after approval still has "Cancelled after approval: …" in `rejection_reason` and no remarks.

**Showing it.** On the rejected summary (Screen 9) and the agent's rejected transfer: "Reason : *rejection\_reason*", then "Remarks : *rejection\_remarks*" on its own line when there are any.

The SQL, in full:

```sql
-- 1. The new column (no Scope reset: nothing rejected before today has remarks)
ALTER TABLE transfers ADD COLUMN rejection_remarks TEXT;

-- 2. Storing the row from /bootstrap, with the new column
INSERT INTO transfers (id, center_id, type, status, number, destination_id, destination_name,
  truck_expected_at, dispatch_note, transfer_vehicle_id, planned_vehicle_number, planned_vehicle_ownership,
  transporter_name, transfer_fee, fixed_qty, estimated_expense, vehicle_plate, driver_name,
  requested_by, requested_by_name, requested_at, decided_by_name, approved_at, rejection_reason,
  rejection_remarks, handed_over_at, dispatched_weight, bale_count, vehicle_photo_urls,
  weighbridge_photo_urls, vehicle_differs, updated_at, sync_state)
VALUES (:id, :center_id, :type, :status, :number, :destination_id, :destination_name,
  :truck_expected_at, :dispatch_note, :transfer_vehicle_id, :planned_vehicle_number, :planned_vehicle_ownership,
  :transporter_name, :transfer_fee, :fixed_qty, :estimated_expense, :vehicle_plate, :driver_name,
  :requested_by, :requested_by_name, :requested_at, :decided_by_name, :approved_at, :rejection_reason,
  :rejection_remarks, :handed_over_at, :dispatched_weight, :bale_count, :vehicle_photo_urls,
  :weighbridge_photo_urls, :vehicle_differs, :updated_at, 'synced')
ON CONFLICT (id) DO UPDATE SET
  status = excluded.status, number = excluded.number,
  destination_id = excluded.destination_id, destination_name = excluded.destination_name,
  truck_expected_at = excluded.truck_expected_at, dispatch_note = excluded.dispatch_note,
  transfer_vehicle_id = excluded.transfer_vehicle_id,
  planned_vehicle_number = excluded.planned_vehicle_number,
  planned_vehicle_ownership = excluded.planned_vehicle_ownership,
  transporter_name = excluded.transporter_name, transfer_fee = excluded.transfer_fee,
  fixed_qty = excluded.fixed_qty, estimated_expense = excluded.estimated_expense,
  vehicle_plate = excluded.vehicle_plate, driver_name = excluded.driver_name,
  decided_by_name = excluded.decided_by_name, approved_at = excluded.approved_at,
  rejection_reason = excluded.rejection_reason,
  rejection_remarks = excluded.rejection_remarks,   -- new
  handed_over_at = excluded.handed_over_at,
  dispatched_weight = excluded.dispatched_weight, bale_count = excluded.bale_count,
  vehicle_photo_urls = excluded.vehicle_photo_urls,
  weighbridge_photo_urls = excluded.weighbridge_photo_urls,
  vehicle_differs = excluded.vehicle_differs, updated_at = excluded.updated_at,
  sync_state = 'synced'
WHERE transfers.sync_state = 'synced';

-- 3. Confirm Rejection (Screen 6). :remarks is the Remarks box trimmed, or NULL when empty
--    (json_object then sends "remarks": null, which the server reads as not sent).
BEGIN;
UPDATE transfers
   SET status = 'REJECTED', rejection_reason = :reason, rejection_remarks = :remarks,
       decided_by_name = :my_name, approved_at = :now_utc, sync_state = 'pending'
 WHERE id = :id AND status = 'REQUESTED';
INSERT INTO outbox (method, path, body, entity, entity_id, kind, refs, status, created_at)
VALUES ('POST', '/transfers/' || :id || '/reject', json_object('reason', :reason, 'remarks', :remarks),
        'transfers', :id, 'reject', '[]', 'queued', :now_utc);
COMMIT;
-- body: {"reason": "No Vehicle Available", "remarks": "The Bhatar truck is booked till Friday."}

-- 4. Screen 9 and the agent's rejected transfer
SELECT rejection_reason, rejection_remarks, decided_by_name, approved_at
FROM transfers WHERE id = :id;
```

## 26 Oct 2026 — D2D vehicles: no capacity (SUP-M10)

*Later the same day the vehicle type was removed as well; the entry "D2D vehicles: no vehicle type" gives the final form and `vehicles` table.*

**Why.** D2D vehicles belong to the municipality (SMC). We record their plate, type and usual driver so the agent can pick the vehicle on a D2D collection. Nothing uses their capacity, so it is removed from the phone, the API and `/bootstrap`.

**The form.** On SUP-M10 Add Vehicle and Edit Vehicle, remove the Capacity field. The form keeps Plate number, Vehicle type and Driver name (optional).

**The calls.**

- `PUT /vehicles/{id}` (add): `{ "centerId", "plateNumber", "typeId", "driverName"? }`. Sending `capacityKg` is now refused: `400 VALIDATION_ERROR` with `UNRECOGNIZED_KEYS` on field `capacityKg`.
- `PATCH /vehicles/{id}` (edit): any of `plateNumber`, `typeId`, `driverName`. Left out or `null` keeps the value. `capacityKg` is refused the same way.
- The answers of `GET /vehicles`, `GET /vehicles/{id}`, `PUT`, `PATCH` and the status call no longer carry `capacityKg`.

**What the server sends.** `/bootstrap` rows of `vehicles` no longer carry `capacity_kg`. `transfer_vehicles` keeps its `capacity_kg` (the trucks a transfer is arranged with). No other table changes, and no Scope reset is needed.

**Showing it.** Remove capacity wherever a D2D vehicle is shown: the vehicle list, the vehicle detail and the D2D vehicle picker.

The SQL, in full:

```sql
-- 1. The table on a fresh install
CREATE TABLE vehicles (
  id TEXT PRIMARY KEY,
  number TEXT,                          -- SUR-VEH-0001
  center_id TEXT REFERENCES centers (id), -- null only on old shared-fleet rows
  plate_number TEXT NOT NULL,
  type_id TEXT NOT NULL REFERENCES vehicle_types (id),
  type_name TEXT NOT NULL,
  driver_name TEXT,
  is_active INTEGER NOT NULL,
  sync_state TEXT NOT NULL DEFAULT 'synced'
);
CREATE INDEX ix_vehicles_center ON vehicles (center_id, is_active);

-- 2. An install that has the old table (a database version bump): rebuild it, keeping every row
BEGIN;
CREATE TABLE vehicles_new (
  id TEXT PRIMARY KEY,
  number TEXT,
  center_id TEXT REFERENCES centers (id),
  plate_number TEXT NOT NULL,
  type_id TEXT NOT NULL REFERENCES vehicle_types (id),
  type_name TEXT NOT NULL,
  driver_name TEXT,
  is_active INTEGER NOT NULL,
  sync_state TEXT NOT NULL DEFAULT 'synced'
);
INSERT INTO vehicles_new (id, number, center_id, plate_number, type_id, type_name, driver_name, is_active, sync_state)
SELECT id, number, center_id, plate_number, type_id, type_name, driver_name, is_active, sync_state FROM vehicles;
DROP TABLE vehicles;
ALTER TABLE vehicles_new RENAME TO vehicles;
CREATE INDEX ix_vehicles_center ON vehicles (center_id, is_active);
COMMIT;

-- 3. Storing the /bootstrap rows (sent whole as replace)
DELETE FROM vehicles WHERE sync_state = 'synced';
INSERT OR IGNORE INTO vehicles (id, number, center_id, plate_number, type_id, type_name, driver_name, is_active)
VALUES (:id, :number, :center_id, :plate_number, :type_id, :type_name, :driver_name, :is_active);   -- per row

-- 4. Add a vehicle (then queue PUT /vehicles/{id}:
--    {"centerId": :center, "plateNumber": :plate_number, "typeId": :type_id, "driverName": :driver_name})
INSERT INTO vehicles (id, number, center_id, plate_number, type_id, type_name, driver_name, is_active, sync_state)
VALUES (:id, NULL, :center, :plate_number, :type_id, :type_name, :driver_name, 1, 'pending');

-- 5. Edit a vehicle (then queue PATCH /vehicles/{id} with only what changed)
UPDATE vehicles
SET plate_number = :plate_number, type_id = :type_id, type_name = :type_name,
    driver_name = :driver_name, sync_state = 'pending'
WHERE id = :id;
```

## 26 Oct 2026 — D2D vehicles: no vehicle type (SUP-M10)

**Why.** The approved SUP-M10 form asks for the **collection centre, the vehicle number and the driver name**. The API also asked for a vehicle type, which nothing uses: D2D vehicles belong to the municipality (SMC), and their type was only ever shown. So the type is removed from the phone, the API and `/bootstrap`, as the capacity was earlier today.

**The form.** On SUP-M10 Add Vehicle and Edit Vehicle, remove the Vehicle type picker. The form is: Collection centre, Vehicle number, Driver name (optional). The list (Active and Deactivated tabs) shows the plate, the driver name and the status.

**The calls.**

- `PUT /vehicles/{id}` (add): `{ "centerId", "plateNumber", "driverName"? }`. Sending `typeId` (or `capacityKg`) is refused: `400 VALIDATION_ERROR` with `UNRECOGNIZED_KEYS`.
- `PATCH /vehicles/{id}` (edit): `plateNumber` and `driverName`. Left out or `null` keeps the value.
- Answers no longer carry `type`: a vehicle is `{ id, number, centerId, plateNumber, driverName, isActive }`.
- `GET /vehicle-types` is removed (it answers `404`).

**What the server sends.** `/bootstrap` sends no `vehicle_types` table, and `vehicles` rows no longer carry `type_id` or `type_name`. `transfer_vehicles` keeps its own `vehicle_type` (a transfer truck's type, as text). No Scope reset is needed.

The SQL, in full:

```sql
-- 1. The table on a fresh install (and no vehicle_types table)
CREATE TABLE vehicles (
  id TEXT PRIMARY KEY,
  number TEXT,                          -- SUR-VEH-0001
  center_id TEXT REFERENCES centers (id), -- null only on old shared-fleet rows
  plate_number TEXT NOT NULL,
  driver_name TEXT,
  is_active INTEGER NOT NULL,
  sync_state TEXT NOT NULL DEFAULT 'synced'
);
CREATE INDEX ix_vehicles_center ON vehicles (center_id, is_active);

-- 2. An install that has the old tables (a database version bump): rebuild vehicles,
--    keeping every row, and drop vehicle_types. Works with or without capacity_kg.
BEGIN;
CREATE TABLE vehicles_new (
  id TEXT PRIMARY KEY,
  number TEXT,
  center_id TEXT REFERENCES centers (id),
  plate_number TEXT NOT NULL,
  driver_name TEXT,
  is_active INTEGER NOT NULL,
  sync_state TEXT NOT NULL DEFAULT 'synced'
);
INSERT INTO vehicles_new (id, number, center_id, plate_number, driver_name, is_active, sync_state)
SELECT id, number, center_id, plate_number, driver_name, is_active, sync_state FROM vehicles;
DROP TABLE vehicles;
ALTER TABLE vehicles_new RENAME TO vehicles;
CREATE INDEX ix_vehicles_center ON vehicles (center_id, is_active);
DROP TABLE IF EXISTS vehicle_types;
COMMIT;

-- 3. Storing the /bootstrap rows (sent whole as replace)
DELETE FROM vehicles WHERE sync_state = 'synced';
INSERT OR IGNORE INTO vehicles (id, number, center_id, plate_number, driver_name, is_active)
VALUES (:id, :number, :center_id, :plate_number, :driver_name, :is_active);   -- per row

-- 4. The list (SUP-M10 tabs)
SELECT id, number, center_id, plate_number, driver_name, is_active, sync_state
FROM vehicles
WHERE (center_id = :center OR center_id IS NULL) AND is_active = :active_tab
ORDER BY center_id IS NULL, plate_number;

-- 5. Add a vehicle (then queue PUT /vehicles/{id}:
--    {"centerId": :center, "plateNumber": :plate_number, "driverName": :driver_name})
INSERT INTO vehicles (id, number, center_id, plate_number, driver_name, is_active, sync_state)
VALUES (:id, NULL, :center, :plate_number, :driver_name, 1, 'pending');

-- 6. Edit a vehicle (then queue PATCH /vehicles/{id} with only what changed)
UPDATE vehicles
SET plate_number = :plate_number, driver_name = :driver_name, sync_state = 'pending'
WHERE id = :id;

-- 7. Scope reset: the same as before, without vehicle_types
BEGIN;
DELETE FROM my_roles; DELETE FROM my_centers;
DELETE FROM centers; DELETE FROM items; DELETE FROM center_channels; DELETE FROM center_items;
DELETE FROM vehicles; DELETE FROM mrf_people; DELETE FROM ragpickers;
DELETE FROM expense_categories; DELETE FROM center_people; DELETE FROM destinations;
DELETE FROM transfer_vehicles;
DELETE FROM collections; DELETE FROM collection_items; DELETE FROM expenses;
DELETE FROM cash_requests; DELETE FROM category_requests; DELETE FROM transfers;
DELETE FROM transfer_items; DELETE FROM tasks; DELETE FROM requests; DELETE FROM wallet_entries;
DELETE FROM day_closes; DELETE FROM notifications; DELETE FROM center_balances; DELETE FROM stock;
DELETE FROM photos WHERE status = 'uploaded';
DELETE FROM sync_meta WHERE key IN ('cursor', 'scope_key');
COMMIT;
```

## 28 Oct 2026 — Validation rules for every write (no API change)

A new section, **Validation rules**, just above this changelog: every fixed-point write, with its field rules (required, length, range, decimal places, allowed values), the rules across fields to check before Save or Submit (collection type, prices and payment, wallet balance, free stock), and the refusals only the server can give. Use it to validate forms on the phone, so nothing goes into the outbox that the server will refuse.

No endpoint, request or response changed. Two Swagger corrections came with it: `POST /cash-requests/{id}/decide` now lists `422 MORE_THAN_ASKED` (an approval above the amount asked, which the server already refused), and the D2D vehicle APIs no longer list `INVALID_TYPE` (vehicle types were removed on 26 Oct). Swagger also shows the decimal limits now (`multipleOf`: 3 places for quantities, 2 for money).

The section is generated from the server's own schemas and is refreshed whenever a request changes.

## 30 Oct 2026 — Wallet: "spent today" counts only today's activity

**The query in this entry was replaced on 30 Dec 2026** (the entry of that date, part 1: the same rule for refunds, on the day the office counts each entry on). Use that one.

**Why.** On a test centre the Wallet screen showed a negative "spent today". The supervisor had rejected expenses logged on an earlier day, and the query for *Today's movement* (SQLite doc, Agent screens → Wallet) counted each refund as negative spending today. Rejected collections from an earlier day did the same to "paid out". The mistake was in our query, not in the app.

**The rule.** "Spent today" shows how much has been spent so far today, so it counts only today's activity. A refund belongs to the day of the payment it undoes: a refund of something paid today lowers today's figure; a refund of something paid on an earlier day is left out. Neither figure goes below zero. The cash still comes back: the balance is unchanged by this.

**What the app does.** Replace the *Today's movement* query with this one. No new table, column, screen or call; nothing else on the Wallet screen changes.

```sql
-- Today's movement: only today's own activity. A refund counts today only when the
-- payment it undoes was also today (the latest payment for the same collection or
-- expense before the refund). Refunds of earlier days' payments are not counted.
SELECT
  COALESCE(SUM(CASE WHEN w.kind = 'TOP_UP' THEN w.amount END), 0)                                      AS cash_in,
  -COALESCE(SUM(CASE WHEN w.kind IN ('COLLECTION_PAYMENT','COLLECTION_REVERSAL') THEN w.amount END), 0) AS paid_out,
  -COALESCE(SUM(CASE WHEN w.kind IN ('EXPENSE','EXPENSE_REVERSAL') THEN w.amount END), 0)               AS spent
FROM wallet_entries w
WHERE w.center_id = :center
  AND w.created_at >= :today_start_utc
  AND (w.kind NOT IN ('COLLECTION_REVERSAL', 'EXPENSE_REVERSAL')
       OR (SELECT MAX(p.created_at) FROM wallet_entries p
           WHERE p.created_at <= w.created_at
             AND ((w.kind = 'COLLECTION_REVERSAL' AND p.kind = 'COLLECTION_PAYMENT' AND p.collection_id = w.collection_id)
               OR (w.kind = 'EXPENSE_REVERSAL'    AND p.kind = 'EXPENSE'            AND p.expense_id    = w.expense_id))
          ) >= :today_start_utc);
```

**The server follows the same rule** from its next release: the Close the day summary (`summary.wallet.expenses`, `summary.wallet.collectionPayments`) and `GET /centers/{id}/wallet` (`today`). Same fields, corrected values; the opening balance is still right. Nothing to change in the app for these.

What stays: the balance, the wallet history, Confirm, and everything from the earlier entries.

## 30 Oct 2026 — Close the day: open drafts no longer stop it

No table, column or SQL changes. The server stops refusing a close because of open drafts.

**What changes on the server.** `POST /centers/{id}/day-close` is refused only before the centre's lock time (`409 BEFORE_LOCK_TIME`) or when the day is already closed (`409 ALREADY_CLOSED`). It never answers `409 OPEN_DRAFTS` any more, and the preview `GET /centers/{id}/day-close` never sends `blockedReason: "OPEN_DRAFTS"`. `openDrafts` is still sent: how many drafts are open at the centre, across agents, for information.

**Why.** Any agent at the centre closes the centre's day. One agent's open drafts stopped every other agent from closing, and nobody else could clear them from the phone.

**What happens to the drafts.** They stay drafts on the phone that made them. Submitted after the close, they count on the next open day, like any collection that syncs late. Nothing is lost.

**What the app does.** Nothing has to change. If the Close the day screen stops the agent while they have drafts of their own (the "my own open drafts" query in the SQLite doc, Agent screens → Close the day), it may keep that as a reminder or let them close; the server accepts either. Older builds keep working: they simply never get `OPEN_DRAFTS`. The Validation rules section above is updated to match.

## 30 Oct 2026 — Tasks: the supervisor's reference photos (Attach Reference Photo)

**What changes.** On Assign New Task (SUP-M05) the supervisor attaches reference photos. `PUT /tasks/{id}` now takes them as `photoUrls`: optional, up to 5. Before this, the server refused that key (`400 VALIDATION_ERROR`, `UNRECOGNIZED_KEYS` on `photoUrls`), so a task with a photo never left the phone. Every task now comes back with `referencePhotoUrls`, and every `tasks` row in `/bootstrap` with a new column `reference_photo_urls`. The agent sees them under "Attachment from Supervisor" (Resolve Task, AG-M07); the supervisor sees them under "Attachment By you" (Task Details).

The agent's completion proof stays in `photo_urls` / `photoUrls` ("Task Completion Proof"); the two lists never mix. Tasks assigned before 30 Oct 2026 have `'[]'`. The Validation rules section above (`PUT /tasks/{id}`) is updated to match.

### 1. Once: the column

```sql
ALTER TABLE tasks ADD COLUMN reference_photo_urls TEXT NOT NULL DEFAULT '[]';  -- JSON array of URLs: the supervisor's reference photos
```

No Scope reset: older tasks have no reference photos on the server either.

### 2. Every `/bootstrap`: store it

The whole `tasks` upsert, with the new column. If your `tasks` table also keeps `note`, keep it in both column lists.

```sql
INSERT INTO tasks (id, number, center_id, assigned_to, assigned_to_name, assigned_by, assigned_by_name,
  title, description, priority, status, due_at, completed_at, photo_urls, reference_photo_urls,
  created_at, sync_state)
VALUES (:id, :number, :center_id, :assigned_to, :assigned_to_name, :assigned_by, :assigned_by_name,
  :title, :description, :priority, :status, :due_at, :completed_at, :photo_urls, :reference_photo_urls,
  :created_at, 'synced')
ON CONFLICT (id) DO UPDATE SET
  number = excluded.number, center_id = excluded.center_id,
  assigned_to = excluded.assigned_to, assigned_to_name = excluded.assigned_to_name,
  assigned_by = excluded.assigned_by, assigned_by_name = excluded.assigned_by_name,
  title = excluded.title, description = excluded.description,
  priority = excluded.priority, status = excluded.status,
  due_at = excluded.due_at, completed_at = excluded.completed_at,
  photo_urls = excluded.photo_urls,
  reference_photo_urls = excluded.reference_photo_urls,   -- new
  created_at = excluded.created_at,
  sync_state = 'synced'
WHERE tasks.sync_state = 'synced';
```

### 3. Supervisor, Assign New Task: the photos and the write

Each reference photo is uploaded with purpose `TASK_COMPLETION` (the tasks folder, the same purpose as the agent's completion photos). Keep it with `field = 'reference'` so it is never shown as the agent's proof.

```sql
-- Taken or picked under "Attach Reference Photo": keep the file, record it
INSERT INTO photos (id, owner_table, owner_id, field, purpose, content_type, local_path,
                    status, size_bytes, created_at)
VALUES (:photo_id, 'tasks', :task_id, 'reference', 'TASK_COMPLETION', 'image/jpeg',
        :path, 'local', :size, :now);

-- Removed with the X before sending
DELETE FROM photos WHERE id = :photo_id AND status = 'local';
```

Send Task:

```sql
BEGIN;
INSERT INTO tasks (id, number, center_id, assigned_to, assigned_to_name, assigned_by, assigned_by_name,
  title, description, priority, status, due_at, completed_at, photo_urls, reference_photo_urls,
  created_at, sync_state)
VALUES (:task_id, NULL, :center_id, :assigned_to, :assigned_to_name, :me, :my_name,
  :title, :description, :priority, 'PENDING', :due_at_utc, NULL, '[]', '[]',
  :now_utc, 'pending');
INSERT INTO outbox (method, path, body, entity, entity_id, kind, status, created_at)
VALUES ('PUT', '/tasks/' || :task_id, :body_json, 'tasks', :task_id,
        'assign', 'queued', :now_utc);
-- one row per reference photo, so the task waits until every photo has uploaded
INSERT INTO outbox_photos (outbox_seq, photo_id)
SELECT last_insert_rowid(), id FROM photos
 WHERE owner_table = 'tasks' AND owner_id = :task_id AND field = 'reference';
COMMIT;
```

The body (`:body_json`), photos as local photo ids until they upload, as for any write with photos. With no photos, send `"photoUrls": []` or leave it out:

```json
{
  "assignedToId": "e876c78e-0b1a-4c55-9d2e-3f6a7b8c9d01",
  "centerId": "15c937a9-6d2e-4f1b-8a3c-5e7f9a1b2c3d",
  "title": "Calibrate Bin Weighing Scale",
  "description": "Cross-check the scale against the 10 kg test weight.",
  "priority": "LOW",
  "dueDate": "2026-10-31T04:00:00.000Z",
  "photoUrls": ["https://…/tasks/….jpg", "https://…/tasks/….jpg"]
}
```

Each URL is exactly the `fileUrl` that `POST /uploads` returned, with nothing added after `.jpg`.

The answer is the whole task, with `referencePhotoUrls` holding the uploaded URLs. Write it like the next `/bootstrap` would, then clear the pending flag:

```sql
BEGIN;
DELETE FROM outbox WHERE seq = :seq;
UPDATE tasks
   SET number = :number,
       reference_photo_urls = :reference_photo_urls_json,   -- JSON of referencePhotoUrls
       sync_state = 'synced'
 WHERE id = :task_id
   AND NOT EXISTS (SELECT 1 FROM outbox WHERE entity = 'tasks' AND entity_id = :task_id);
COMMIT;
```

When it is refused:

- `422 INVALID_TASK`, `details[0].field = "photoUrls.N"`: that photo was not uploaded by this account (`PHOTO_NOT_ISSUED`), or never reached storage (`PHOTO_NOT_UPLOADED`). Upload it again (status back to `'failed'`) and resend.
- A task that failed before the server update with `400 UNRECOGNIZED_KEYS` on `photoUrls`: it can be sent again unchanged once the server is updated. Same id, so nothing is duplicated, and the agent is told once:

```sql
UPDATE outbox SET status = 'queued', attempts = 0, last_error = NULL, next_attempt_at = NULL
WHERE entity = 'tasks' AND method = 'PUT' AND status = 'failed'
  AND last_error LIKE '%UNRECOGNIZED_KEYS%';
```

### 4. Showing them

The agent, Resolve Task, "Attachment from Supervisor" (hide the block when the list is empty):

```sql
SELECT title, description, priority, due_at, assigned_by_name, reference_photo_urls
FROM tasks WHERE id = :task_id;
```

The supervisor, Task Details, "Attachment By you": once synced, `reference_photo_urls` from the query above. While the task is still pending on this phone, show the local photos:

```sql
SELECT id, COALESCE(local_path, remote_url) AS src FROM photos
WHERE owner_table = 'tasks' AND owner_id = :task_id AND field = 'reference'
ORDER BY created_at;
```

Unchanged: completing a task, its photos (`photo_urls`, "Task Completion Proof"), cancelling, and every other table.

## 2 Nov 2026 — Supervisor's category requests (SUP-M04): Pending and Closed

No server change, no table change, no new call. Until now the SQLite doc gave only the *Category requests waiting* query (under *Supervisor screens → Approvals and claims*), which serves the Pending tab alone. The queries below serve the whole Add Category Request screen: both tabs, their counts, and one request when a card is opened.

**Parameters.** `:center` = the centre chosen in the app, or `NULL` for every centre the supervisor holds. Pass the same centre as Home, so the Pending count matches the *Approvals & Claims* badge.

**What is on the phone.** `/bootstrap` already sends, in `category_requests`, every waiting request of the supervisor's centres whatever its age, and every decided one asked for in the last 30 days (the supervisor's history window). Nothing to add.

| On the card | Column |
| --- | --- |
| Who asked | `requested_by_name` |
| Their centre | `center_name` (joined from `centers`) |
| Category asked for | `name` |
| The text under it | `reason` (may be null) |
| Status | `status`: `PENDING`, `APPROVED` or `REJECTED` |
| Time | `created_at` (UTC; show in IST) |
| Decided requests also carry | `decided_by_name`, `decided_at`, `decision_reason` (why it was rejected; null when approved) |

**The SQL, in full:**

```sql
-- Tab counts: Pending (n) and Closed (n)
SELECT COALESCE(SUM(status = 'PENDING'), 0)                  AS pending,
       COALESCE(SUM(status IN ('APPROVED', 'REJECTED')), 0) AS closed
FROM category_requests
WHERE center_id IN (SELECT center_id FROM my_centers)
  AND (:center IS NULL OR center_id = :center);

-- Pending tab: waiting for a decision, oldest first
SELECT r.id, r.number, r.center_id, ce.name AS center_name,
       r.requested_by_name, r.name, r.reason, r.status, r.created_at
FROM category_requests r
JOIN centers ce ON ce.id = r.center_id
WHERE r.center_id IN (SELECT center_id FROM my_centers)
  AND (:center IS NULL OR r.center_id = :center)
  AND r.status = 'PENDING'
ORDER BY r.created_at, r.id;

-- Closed tab: approved and rejected, latest decision first
SELECT r.id, r.number, r.center_id, ce.name AS center_name,
       r.requested_by_name, r.name, r.reason, r.status,
       r.decided_by_name, r.decided_at, r.decision_reason, r.created_at
FROM category_requests r
JOIN centers ce ON ce.id = r.center_id
WHERE r.center_id IN (SELECT center_id FROM my_centers)
  AND (:center IS NULL OR r.center_id = :center)
  AND r.status IN ('APPROVED', 'REJECTED')
ORDER BY COALESCE(r.decided_at, r.created_at) DESC, r.id;

-- One request, when a card is opened
SELECT r.id, r.number, r.center_id, ce.name AS center_name,
       r.requested_by, r.requested_by_name, r.name, r.reason, r.status,
       r.decided_by_name, r.decided_at, r.decision_reason, r.created_at, r.sync_state
FROM category_requests r
JOIN centers ce ON ce.id = r.center_id
WHERE r.id = :id;
```

**Deciding one.** Unchanged since 8 Oct 2026 (part 3); repeated here so the screen's SQL is in one place. Write it locally, then queue `POST /expense-categories/requests/{id}/decide` with `{ "outcome": "APPROVED" }` or `{ "outcome": "REJECTED", "reason": "…" }` (`reason` 3–1000 characters, required when rejecting).

```sql
UPDATE category_requests
SET status = :outcome,                 -- APPROVED | REJECTED
    decided_by_name = :my_name, decided_at = :now_utc,
    decision_reason = :reason,         -- NULL when approving
    sync_state = 'pending'
WHERE id = :id;
```

The request moves from Pending to Closed at once; run the counts again. `409 NOT_PENDING` means someone decided first (often the admin, from the panel): treat it as done, and the next `/bootstrap` brings the decision that stands.

## 2 Nov 2026 — Cash requests: the reason and the description, kept apart (Request Cash)

**What changes.** Request Cash (AG-M02) has two fields: **Reason / Purpose** (Emergency Fuel, Daily Operational Advance, Bulk Material / Local Purchase) and **Description**. Until now `PUT /cash-requests/{id}` had one text field, `reason`, so the two were joined into it ("Emergency Fuel: Two vans on the night round") and the detail screens showed that text twice. The call now takes a second field, `description`:

| Field | Holds | Rule |
| --- | --- | --- |
| `reason` | The Reason / Purpose picked, e.g. `Emergency Fuel` | Optional on the server, up to 255 characters; the form requires it |
| `description` | The Description box, in the agent's words | **New.** Optional, up to 255 characters; `null` or left out = none |

`description` also comes back on every cash request answer and on `/bootstrap` (`cash_requests.description`). Nothing else on the call changes. **Stop joining the two into `reason`.**

### 1. Once: add the column

```sql
ALTER TABLE cash_requests ADD COLUMN description TEXT;
```

### 2. Every `/bootstrap`: store it

```sql
INSERT INTO cash_requests (id, number, center_id, requested_by, requested_by_name, amount, reason,
  description, status, decided_by_name, decision_note, decision_remarks, created_at, updated_at,
  sync_state)
VALUES (:id, :number, :center_id, :requested_by, :requested_by_name, :amount, :reason,
  :description, :status, :decided_by_name, :decision_note, :decision_remarks, :created_at, :updated_at,
  'synced')
ON CONFLICT (id) DO UPDATE SET
  number = excluded.number, center_id = excluded.center_id, requested_by = excluded.requested_by,
  requested_by_name = excluded.requested_by_name, amount = excluded.amount, reason = excluded.reason,
  description = excluded.description,                 -- new
  status = excluded.status, decided_by_name = excluded.decided_by_name,
  decision_note = excluded.decision_note, decision_remarks = excluded.decision_remarks,
  created_at = excluded.created_at, updated_at = excluded.updated_at, sync_state = 'synced'
WHERE cash_requests.sync_state = 'synced';
```

### 3. Request Cash: save it and queue it

```sql
BEGIN;
INSERT INTO cash_requests (id, number, center_id, requested_by, requested_by_name, amount, reason,
  description, status, created_at, updated_at, sync_state)
VALUES (:id, NULL, :center, :me, :my_name, :amount, :reason,
  :description,                                      -- NULL when the box is empty
  'PENDING', :now, :now, 'pending');

INSERT INTO outbox (method, path, body, entity, entity_id, kind, refs, status, created_at)
VALUES ('PUT', '/cash-requests/' || :id, :body_json, 'cash_requests', :id, 'create', '[]', 'queued', :now);
COMMIT;
```

The body (`:body_json`):

```json
{
  "centerId": "15c937a9-6f0e-4c39-9d43-2b1f7f6a8c10",
  "amount": 1000,
  "reason": "Emergency Fuel",
  "description": "Two vans on the night round"
}
```

On a 2xx, take the reference number from the answer:

```sql
UPDATE cash_requests
SET number = :number, description = :description, sync_state = 'synced'
WHERE id = :id
  AND NOT EXISTS (SELECT 1 FROM outbox WHERE entity = 'cash_requests' AND entity_id = :id);
```

A `400 VALIDATION_ERROR` with `field: "description"` means it is over 255 characters: the form's 150-character limit already prevents it.

### 4. Showing it

```sql
-- Agent: my cash requests (the Cash Request tab). Card title = reason.
SELECT id, number, amount, reason, description, status,
       decided_by_name, decision_note, decision_remarks, created_at
FROM cash_requests
WHERE requested_by = :me AND center_id = :center
ORDER BY created_at DESC;

-- Supervisor: cash requests waiting, with the centre's balance beside each
SELECT r.*, b.balance FROM cash_requests r
LEFT JOIN center_balances b ON b.center_id = r.center_id
WHERE r.center_id IN (SELECT center_id FROM my_centers) AND r.status = 'PENDING'
ORDER BY r.created_at;

-- One request: the agent's detail and the supervisor's Request detail
SELECT r.id, r.number, r.center_id, ce.name AS center_name, r.requested_by_name,
       r.amount, r.reason, r.description, r.status,
       r.decided_by_name, r.decision_note, r.decision_remarks, r.created_at
FROM cash_requests r
JOIN centers ce ON ce.id = r.center_id
WHERE r.id = :id;
```

| On screen | Column |
| --- | --- |
| Card title (agent's Cash Request list) | `reason` (an old row with none: "Cash request") |
| *Request Reason* (both detail screens) | `reason` |
| *Description* box (both detail screens) | `description`; hide the box when it is null |

### 5. Requests already saved

The server split the requests saved the old way: where `reason` was one of the three choices followed by ` :  `, the choice stays in `reason` and the rest moved to `description`. Other old rows keep their text in `reason`, with `description` null. After adding the column, run one **Scope reset** (under *Sync*), so every row on the phone comes again with `description` filled.

## 20 Nov 2026 — Fixed-point update: collection types and zones, aliases and units, document numbers, prices, transfers to another LLP

One app release for everything below. The screens are on the Figma page **"Design - Fixed-point update (Nov 2026)"** (copies labelled "Changed ·" or "New ·"; the original frames are untouched). Every change only adds tables and columns, so the server keeps today's app working until every phone has the new build.

| What | Server | The app |
| --- | --- | --- |
| Collection types and zones | `me.centers[].assignment`; a centre sends only the types it takes; `zones`; `zone_id` on vehicles, MRF people, ragpickers | Offer only the agent's types; narrow the giver lists to the agent's zones (a giver with no zone always shows) |
| Aliases and units | `local_name`, `unit_name`, `unit_factor` on `center_items`; a line's `unit` on submit and draft; unit columns on `collection_items` | Show the alias with the standard name under it; enter counts in the centre's unit; send kilos plus the counts |
| Document number | `reference_number` on `collections` | "Document number" under the slip number once synced; never printed |
| Prices (supervisor) | `center_prices`, `price_requests`, `PUT /price-requests/{id}`, `PRICE_REQUEST_DECIDED` | New Prices screen, Ask for a price change, the decision notification |
| Transfers to another LLP | `company_code` on `destinations`; `between_llps` on `transfers`; approve accepts another LLP's place | Show "Narol Warehouse (AHD)" in Select Destination and on the transfer |
| App build | `appBuild` on `/bootstrap` | Send the app's version and build on every call |
| Roles at sign-in | `me` in the `verify-otp` answer | Pick the agent or supervisor screens before `/bootstrap` loads |
| Longer numbers | Turned on per company once this build is out | Cash requests, tasks, requests, expenses, transfers and sales get numbers like `SUR-AAN-2627-EXP-0089` (about 22 characters): check every place a number is shown has room |

### 1. Once: the new tables and columns, then a Scope reset

Bump the app's database version and run this in the upgrade step. Fresh installs need the same lines added to their `CREATE TABLE` script.

```sql
-- What this user collects at each centre (from me.centers[].assignment). No rows for a centre = everything it shows.
CREATE TABLE IF NOT EXISTS my_assignments (
  center_id TEXT NOT NULL REFERENCES centers (id),
  channel   TEXT NOT NULL,                -- D2D | MRF | RAMP
  zone_ids  TEXT NOT NULL DEFAULT '[]',   -- JSON array of zone ids; [] = any zone
  PRIMARY KEY (center_id, channel)
);

-- Reference (sent whole as `replace`)
CREATE TABLE IF NOT EXISTS zones (
  id TEXT PRIMARY KEY,
  code TEXT NOT NULL,                     -- SE, S-A, E-B
  name TEXT NOT NULL,                     -- South East
  is_active INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS center_prices (  -- Collection Supervisor only
  center_id TEXT NOT NULL REFERENCES centers (id),
  item_id TEXT NOT NULL REFERENCES items (id),
  rate REAL,                              -- today's price in the item's own unit; null = no price
  from_name TEXT,                         -- where it comes from: TS-3 Bhestan, SMC; null = no price
  from_level TEXT,                        -- CENTRE | CHANNEL | PARTNER_CLUSTER | REGION | DISTRICT | ULB | MARKET
  own INTEGER NOT NULL,                   -- 1: set on the centre itself
  PRIMARY KEY (center_id, item_id)
);

-- Records (sent as `upserts` + `deletes`)
CREATE TABLE IF NOT EXISTS price_requests (  -- Collection Supervisor only: every request at their centres
  id TEXT PRIMARY KEY,
  center_id TEXT NOT NULL REFERENCES centers (id),
  item_id TEXT NOT NULL REFERENCES items (id),
  current_rate REAL,                      -- the price when it was asked for
  current_from_name TEXT,
  current_from_level TEXT,
  requested_rate REAL NOT NULL,
  reason TEXT NOT NULL,
  status TEXT NOT NULL,                   -- PENDING | APPROVED | REJECTED
  raised_by_id TEXT NOT NULL,             -- server user id
  raised_by_name TEXT NOT NULL,
  raised_at TEXT NOT NULL,
  decided_by_name TEXT,
  decided_at TEXT,
  rejection_reason TEXT,
  updated_at TEXT NOT NULL,
  sync_state TEXT NOT NULL DEFAULT 'synced'
);

ALTER TABLE center_items ADD COLUMN local_name TEXT;      -- the centre's alias for the item; null = none
ALTER TABLE center_items ADD COLUMN unit_name TEXT;       -- the unit the centre counts it in (Bag); null = the item's own unit
ALTER TABLE center_items ADD COLUMN unit_factor REAL;     -- how many of the item's own unit one holds (25)
ALTER TABLE vehicles ADD COLUMN zone_id TEXT REFERENCES zones (id);    -- null = no zone
ALTER TABLE mrf_people ADD COLUMN zone_id TEXT REFERENCES zones (id);  -- null = no zone
ALTER TABLE ragpickers ADD COLUMN zone_id TEXT REFERENCES zones (id);  -- null = no zone
ALTER TABLE destinations ADD COLUMN company_code TEXT;    -- null = this company; AHD = another LLP of the group
ALTER TABLE collections ADD COLUMN reference_number TEXT; -- the server's document number; null until synced
ALTER TABLE collection_items ADD COLUMN unit_name TEXT;   -- the centre unit counted in; null = the item's own unit
ALTER TABLE collection_items ADD COLUMN unit_factor REAL;
ALTER TABLE collection_items ADD COLUMN unit_qty REAL;           -- the count entered
ALTER TABLE collection_items ADD COLUMN unit_verified_qty REAL;  -- the verified count entered
ALTER TABLE transfers ADD COLUMN between_llps INTEGER NOT NULL DEFAULT 0; -- 1: to another LLP of the group
```

Then do one **Scope reset**, so collections and transfers already on the phone come back with `reference_number`, `destination_id` and `between_llps` filled.

### 2. Sign-in: roles before `/bootstrap`

`POST /auth/verify-otp` now answers `{ accessToken, sessionExpiresAt, me }`. `me` is the same block `GET /auth/me` gives (`user`, `roles[]` with `modules`, `centers[]`, `supervisor`, `setup`). Use `me.roles` to choose the agent or supervisor home while the first `/bootstrap` runs. Keep running Step 2 of every `/bootstrap` as today: it stays the record.

### 3. Every `/bootstrap`

**The call.** Add `appBuild` to the query on every call: the app's version and build, up to 40 characters, e.g. `GET /bootstrap?since=…&appBuild=1.4.0%2B42`. The panel's Users page shows it beside the last sync.

**Step 2, `me`: the assignment.** Inside the Step 2 transaction, after `my_centers`:

```sql
DELETE FROM my_assignments;
INSERT INTO my_assignments (center_id, channel, zone_ids)
VALUES (:center_id, :type, :zone_ids_json);   -- per me.centers[].assignment[] row; zone_ids_json = JSON array text
```

A centre with an empty `assignment` gets no rows: the user collects every type the centre shows, from any zone.

**Step 3, reference tables.** `center_channels` now holds only the types a centre takes (never none), so replace it as before. The tables below replace as follows; the ones with a `sync_state` column keep rows the phone has not sent yet.

```sql
DELETE FROM center_items WHERE sync_state = 'synced';
INSERT OR IGNORE INTO center_items (center_id, channel, item_id, is_selected, sort_order, rate,
  local_name, unit_name, unit_factor)
VALUES (:center_id, :channel, :item_id, :is_selected, :sort_order, :rate,
  :local_name, :unit_name, :unit_factor);                                              -- per row

DELETE FROM vehicles WHERE sync_state = 'synced';
INSERT OR IGNORE INTO vehicles (id, number, center_id, plate_number, driver_name, zone_id, is_active)
VALUES (:id, :number, :center_id, :plate_number, :driver_name, :zone_id, :is_active);   -- per row

DELETE FROM mrf_people WHERE sync_state = 'synced';
INSERT OR IGNORE INTO mrf_people (id, number, center_id, name, phone, id_number, photo_url, zone_id, is_active, role)
VALUES (:id, :number, :center_id, :name, :phone, :id_number, :photo_url, :zone_id, :is_active, :role); -- per row

DELETE FROM ragpickers WHERE sync_state = 'synced';
INSERT OR IGNORE INTO ragpickers (id, number, center_id, name, phone, id_number, photo_url, zone_id, is_active)
VALUES (:id, :number, :center_id, :name, :phone, :id_number, :photo_url, :zone_id, :is_active);       -- per row
-- From 23 Dec 2026 the mrf_people and ragpickers statements also carry alt_phone and alt_phone_relation.

DELETE FROM zones;
INSERT INTO zones (id, code, name, is_active) VALUES (:id, :code, :name, :is_active);   -- per row

DELETE FROM destinations;
INSERT INTO destinations (id, name, company_code) VALUES (:id, :name, :company_code);  -- per row

-- Only when `tables` has center_prices (a supervisor's phone):
DELETE FROM center_prices;
INSERT INTO center_prices (center_id, item_id, rate, from_name, from_level, own)
VALUES (:center_id, :item_id, :rate, :from_name, :from_level, :own);                  -- per row
```

**Step 4, records.** The changed upserts, in full:

```sql
INSERT INTO collections (id, center_id, agent_id, agent_name, channel, status, slip_number,
  reference_number, collected_at, vehicle_id, mrf_person_id, ragpicker_id, given_by_name,
  handed_over_by, paid_by, takes_payment, total_amount, handover_photo_urls, rejection_reason,
  rejection_remarks, verified_by_name, verified_at, updated_at, sync_state)
VALUES (:id, :center_id, :agent_id, :agent_name, :channel, :status, :slip_number,
  :reference_number, :collected_at, :vehicle_id, :mrf_person_id, :ragpicker_id, :given_by_name,
  :handed_over_by, :paid_by, :takes_payment, :total_amount, :handover_photo_urls, :rejection_reason,
  :rejection_remarks, :verified_by_name, :verified_at, :updated_at, 'synced')
ON CONFLICT (id) DO UPDATE SET
  center_id = excluded.center_id, agent_id = excluded.agent_id, agent_name = excluded.agent_name,
  channel = excluded.channel, status = excluded.status, slip_number = excluded.slip_number,
  reference_number = excluded.reference_number, collected_at = excluded.collected_at,
  vehicle_id = excluded.vehicle_id, mrf_person_id = excluded.mrf_person_id,
  ragpicker_id = excluded.ragpicker_id, given_by_name = excluded.given_by_name,
  handed_over_by = excluded.handed_over_by, paid_by = excluded.paid_by,
  takes_payment = excluded.takes_payment, total_amount = excluded.total_amount,
  handover_photo_urls = excluded.handover_photo_urls, rejection_reason = excluded.rejection_reason,
  rejection_remarks = excluded.rejection_remarks, verified_by_name = excluded.verified_by_name,
  verified_at = excluded.verified_at, updated_at = excluded.updated_at, sync_state = 'synced'
WHERE collections.sync_state = 'synced';

DELETE FROM collection_items
WHERE collection_id = :collection_id
  AND (SELECT sync_state FROM collections WHERE id = :collection_id) = 'synced';
INSERT OR REPLACE INTO collection_items (id, collection_id, item_id, qty, verified_qty, rate, amount,
  photo_urls, sort_order, unit_name, unit_factor, unit_qty, unit_verified_qty)
SELECT :id, :collection_id, :item_id, :qty, :verified_qty, :rate, :amount,
  :photo_urls, :sort_order, :unit_name, :unit_factor, :unit_qty, :unit_verified_qty
WHERE (SELECT sync_state FROM collections WHERE id = :collection_id) = 'synced';   -- per item

-- transfers: add the one column to the transfers upsert you have, in both the column
-- list and the SET list:
--   between_llps = excluded.between_llps
-- destination_id now arrives for a transfer to another LLP too (it used to be null).

INSERT INTO price_requests (id, center_id, item_id, current_rate, current_from_name,
  current_from_level, requested_rate, reason, status, raised_by_id, raised_by_name, raised_at,
  decided_by_name, decided_at, rejection_reason, updated_at, sync_state)
VALUES (:id, :center_id, :item_id, :current_rate, :current_from_name, :current_from_level,
  :requested_rate, :reason, :status, :raised_by_id, :raised_by_name, :raised_at,
  :decided_by_name, :decided_at, :rejection_reason, :updated_at, 'synced')
ON CONFLICT (id) DO UPDATE SET
  center_id = excluded.center_id, item_id = excluded.item_id,
  current_rate = excluded.current_rate, current_from_name = excluded.current_from_name,
  current_from_level = excluded.current_from_level, requested_rate = excluded.requested_rate,
  reason = excluded.reason, status = excluded.status, raised_by_id = excluded.raised_by_id,
  raised_by_name = excluded.raised_by_name, raised_at = excluded.raised_at,
  decided_by_name = excluded.decided_by_name, decided_at = excluded.decided_at,
  rejection_reason = excluded.rejection_reason, updated_at = excluded.updated_at, sync_state = 'synced'
WHERE price_requests.sync_state = 'synced';

DELETE FROM price_requests WHERE id IN (:deleted_ids) AND sync_state = 'synced';
```

### 4. Agent: only their collection types, and givers of their zones

The transfer station stays the boundary: the zone only narrows a list inside the centre. A giver with no zone always shows; an agent with no assignment sees everything, as today.

```sql
-- Home "Collection types" and the Collection screen: the types this agent collects here
SELECT ch.channel, ch.show_price, ch.takes_payment
FROM center_channels ch
WHERE ch.center_id = :center
  AND (NOT EXISTS (SELECT 1 FROM my_assignments a WHERE a.center_id = :center)
       OR ch.channel IN (SELECT a.channel FROM my_assignments a WHERE a.center_id = :center))
ORDER BY CASE ch.channel WHEN 'D2D' THEN 1 WHEN 'MRF' THEN 2 ELSE 3 END;

-- D2D step 1: the vans of this centre, narrowed to the agent's zones for D2D
SELECT v.id, v.plate_number, v.driver_name
FROM vehicles v
WHERE v.is_active = 1 AND (v.center_id = :center OR v.center_id IS NULL)
  AND (v.zone_id IS NULL
       OR NOT EXISTS (SELECT 1 FROM my_assignments a
                      WHERE a.center_id = :center AND a.channel = 'D2D' AND a.zone_ids <> '[]')
       OR v.zone_id IN (SELECT j.value FROM my_assignments a, json_each(a.zone_ids) j
                        WHERE a.center_id = :center AND a.channel = 'D2D'))
ORDER BY v.plate_number;

-- MRF step 1: the labourers for "Given by" (the MRF supervisor on the slip is not narrowed)
SELECT m.id, m.name, m.phone
FROM mrf_people m
WHERE m.center_id = :center AND m.is_active = 1 AND m.role = 'LABOUR'
  AND (m.zone_id IS NULL
       OR NOT EXISTS (SELECT 1 FROM my_assignments a
                      WHERE a.center_id = :center AND a.channel = 'MRF' AND a.zone_ids <> '[]')
       OR m.zone_id IN (SELECT j.value FROM my_assignments a, json_each(a.zone_ids) j
                        WHERE a.center_id = :center AND a.channel = 'MRF'))
ORDER BY m.name;

-- Ramp step 1: pick a ragpicker (search by name or phone)
SELECT r.id, r.name, r.phone, r.photo_url
FROM ragpickers r
WHERE r.center_id = :center AND r.is_active = 1
  AND (:q IS NULL OR r.name LIKE '%' || :q || '%' OR r.phone LIKE '%' || :q || '%')
  AND (r.zone_id IS NULL
       OR NOT EXISTS (SELECT 1 FROM my_assignments a
                      WHERE a.center_id = :center AND a.channel = 'RAMP' AND a.zone_ids <> '[]')
       OR r.zone_id IN (SELECT j.value FROM my_assignments a, json_each(a.zone_ids) j
                        WHERE a.center_id = :center AND a.channel = 'RAMP'))
ORDER BY r.name;

-- The hint under the field label: "Vehicles of your zones: South East"
SELECT group_concat(z.name, ', ') AS zone_names
FROM my_assignments a, json_each(a.zone_ids) j
JOIN zones z ON z.id = j.value
WHERE a.center_id = :center AND a.channel = :channel;
```

No hint when `zone_names` is null. The Configure Material List type picker uses the first query too. Collection History keeps all three types in its filter: past collections can be of any type.

A collection outside the assignment (a list changed while the phone was offline) is still accepted; the office sees it flagged. Nothing to handle on the phone.

### 5. Agent: the centre's alias and unit

**Names.** When `center_items.local_name` is set, show it as the main name and `items.name` small underneath (the supervisor matches on it); else `items.name` alone, as today. Print the main name on the slip. Search matches either.

**Units.** When `center_items.unit_name` is set (`Bag` with `unit_factor` 25 for a KG item), the agent enters counts in that unit: the input says `BAG`, the rate shows per bag as `rate × unit_factor`, and the line shows "1 Bag = 25 KG · 11 Bags = 275.00 KG". Stock, money and reports stay in the item's own unit.

```sql
-- Step 3 (items): the main name, the standard name, the unit and the rate per unit
SELECT i.id, i.name AS standard_name, COALESCE(ci.local_name, i.name) AS main_name,
       ci.local_name IS NOT NULL AS show_standard_name,
       i.unit_code, i.unit_name, ci.unit_name AS centre_unit, ci.unit_factor,
       i.colour, i.image_url, i.material_type,
       CASE WHEN ch.show_price = 1 THEN ci.rate END AS rate,
       CASE WHEN ch.show_price = 1 AND ci.unit_factor IS NOT NULL
            THEN ROUND(ci.rate * ci.unit_factor, 2) END AS rate_per_centre_unit
FROM center_items ci
JOIN items i            ON i.id = ci.item_id
JOIN center_channels ch ON ch.center_id = ci.center_id AND ch.channel = ci.channel
WHERE ci.center_id = :center AND ci.channel = :channel AND ci.is_selected = 1
  AND i.is_active = 1
  AND (:q IS NULL OR i.name LIKE '%' || :q || '%' OR ci.local_name LIKE '%' || :q || '%')
ORDER BY ci.sort_order;

-- Configure Material List: the same names
SELECT i.id, COALESCE(ci.local_name, i.name) AS main_name, i.name AS standard_name,
       ci.local_name IS NOT NULL AS show_standard_name, i.colour, ci.is_selected, ci.sort_order
FROM center_items ci JOIN items i ON i.id = ci.item_id
WHERE ci.center_id = :center AND ci.channel = :channel
  AND i.is_active = 1
  AND (CASE WHEN :tab = 'PLASTIC' THEN i.material_type = 'PLASTIC'
            ELSE i.material_type IN ('NON_PLASTIC', 'MIXED') END)
ORDER BY ci.is_selected DESC, ci.sort_order;
```

**Saving a line counted in the centre's unit** (Save a draft and Submit write lines the same way):

```sql
INSERT INTO collection_items (id, collection_id, item_id, qty, verified_qty, rate, amount,
  photo_urls, sort_order, unit_name, unit_factor, unit_qty, unit_verified_qty)
VALUES (:id, :collection_id, :item_id,
  ROUND(:count * :factor, 3),            -- qty in the item's own unit
  ROUND(:verified_count * :factor, 3),   -- verified_qty in the item's own unit
  :rate,                                 -- per the item's own unit, as before
  ROUND(ROUND(:verified_count * :factor, 3) * :rate, 2),
  :photo_urls, :sort_order,
  :unit_name, :factor, :count, :verified_count);   -- all four null for a line in the item's own unit
```

In the body of `PUT /collections/{id}` and `POST /collections/{id}/submit`, such a line also carries `"unit": { "name": "Bag", "factor": 25, "collectedQty": 11, "verifiedQty": 11 }`; `collectedQty`, `verifiedQty`, `rate` and `amount` stay in the item's own unit, as today. The server checks count × factor against the quantities (`422 UNIT_MISMATCH` on `lines.N.unit.collectedQty` or `verifiedQty`: a bug in the app, park it). A line in the item's own unit sends no `unit`.

The confirmation summary, the slip, Records and the supervisor's verification show the counts: `unit_qty`, `unit_verified_qty` and `unit_name` from `collection_items` when `unit_name` is set, else `qty`, `verified_qty` and `items.unit_code` as today.

### 6. Agent and supervisor: the document number

`collections.reference_number` (`SUR-AAN-2627-COL-0042`) is the server's number for the collection, given at the first submit. On the collection detail, show a "Document number" card under the slip number: the number once synced, "Given after sync" while it is null. It is never printed: the slip is printed before it exists. Lists keep showing the slip number.

```sql
SELECT c.slip_number, COALESCE(c.reference_number, 'Given after sync') AS document_number
FROM collections c WHERE c.id = :id;
```

### 7. Supervisor: Prices (new screen SUP-M12)

Sent only to a Collection Supervisor (`center_prices` and `price_requests` arrive only for them). The drawer gets a "Prices" item under "Stock".

```sql
-- The Prices screen: every material at the chosen centre, today's price and where it comes from
SELECT i.id, i.name, i.category_name, i.unit_code, p.rate, p.from_name, p.from_level, p.own,
       (SELECT r.requested_rate FROM price_requests r
        WHERE r.center_id = p.center_id AND r.item_id = p.item_id AND r.status = 'PENDING') AS waiting_rate
FROM center_prices p JOIN items i ON i.id = p.item_id
WHERE p.center_id = :center AND i.is_active = 1
ORDER BY i.category_name, i.name;
-- Below the price: "Its own price" when own = 1; "From SMC (Channel)" from from_name + from_level;
-- "No price" when rate is null. waiting_rate not null: "You asked for ₹48.00 · waiting".

-- "Your price requests: 1 waiting"
SELECT COUNT(*) FROM price_requests WHERE center_id = :center AND status = 'PENDING';

-- My price requests, newest first
SELECT r.*, i.name AS item_name, i.unit_code
FROM price_requests r JOIN items i ON i.id = r.item_id
WHERE r.center_id = :center
ORDER BY CASE r.status WHEN 'PENDING' THEN 0 ELSE 1 END, r.raised_at DESC;
```

**Ask for a price change.** Allowed when the material has no waiting request at this centre (`waiting_rate` is null); otherwise say "A change of this price is already waiting for a decision". The form: new price per the item's own unit (0 or more, two decimals) and a reason (1–1000 characters).

```sql
BEGIN;
INSERT INTO price_requests (id, center_id, item_id, current_rate, current_from_name,
  current_from_level, requested_rate, reason, status, raised_by_id, raised_by_name, raised_at,
  updated_at, sync_state)
SELECT :id, :center, :item_id, p.rate, p.from_name, p.from_level, :requested_rate, :reason,
  'PENDING', :me, :my_name, :now, :now, 'pending'
FROM center_prices p WHERE p.center_id = :center AND p.item_id = :item_id;
-- outbox: PUT /price-requests/{id}, body { centerId, materialItemId, requestedRate, reason }
COMMIT;
```

The answer is the request (`status`, `currentRate`, `currentFrom`, `requestedRate`, `reason`, `raisedBy`, `decidedBy`, `decidedAt`, `rejectionReason`); the next `/bootstrap` brings the row back as `synced`. A retry with the same id returns the same request. Refusals: `409 ALREADY_REQUESTED` (one already waits: drop the local row), `409 CENTRE_NOT_IN_TREE`, `422 UNKNOWN_MATERIAL`, `403` (not a supervisor of that centre): park them in Sync Status.

**The decision.** The Collection Head decides in the panel. Whoever asked gets a notification of type `PRICE_REQUEST_DECIDED` ("Price change approved: PET Bottles at TS-3 Bhestan is now ₹48.00/KG, from today." or "Price change rejected: … Reason: …"), deep link `eerl://price-requests/<id>`, on the `tasks_requests` push channel. Open the request on tap. An approved price reaches `center_prices` and `center_items` on the next sync.

### 8. Supervisor: transfers to another LLP

Select Destination now lists the group's other LLPs' places after the centre's own, each with its LLP's code.

```sql
SELECT id,
       CASE WHEN company_code IS NULL THEN name ELSE name || ' (' || company_code || ')' END AS label,
       company_code
FROM destinations
WHERE id <> :transfer_center_id
ORDER BY company_code IS NOT NULL, name;
```

Approve exactly as today (`POST /transfers/{id}/approve` with `destinationFacilityId`); save the shown label as `destination_name` on the local row. A transfer to another LLP comes back with `between_llps` = 1 and `destination_name` "Narol Warehouse (AHD)"; the answer's `dispatch.destination.companyCode` is `AHD`. Receiving and the invoice happen in the panel; the phone's flow is unchanged.

### 9. Notifications

One new type: `PRICE_REQUEST_DECIDED` (above). Its icon: the one for requests.

### 10. Errors that are new

| Code | When | The app |
| --- | --- | --- |
| `422 UNIT_MISMATCH` | A line's counts × factor do not give its quantities | A bug in the app: park it |
| `409 ALREADY_REQUESTED` | A price change for this material at this centre already waits | Drop the local request; show the waiting one |
| `409 CENTRE_NOT_IN_TREE` | The centre has no prices to change yet | Park it; the office places the centre |
| `422 UNKNOWN_MATERIAL` | The material is not the company's | Park it |

### 11. Validation rules: the new fields

| Request | Field | Required | Rule |
| --- | --- | --- | --- |
| `PUT /collections/{id}` | `lines[].unit` | No | Object; `name` (1–30 characters, required), `factor` (more than 0, at most 99,999, required), `collectedQty` and `verifiedQty` (0 to 999,999.999, at most 3 decimal places, optional) |
| `POST /collections/{id}/submit` | `lines[].unit` | No | Object; `name` (1–30 characters), `factor` (more than 0, at most 99,999, at most 4 decimal places), `collectedQty` and `verifiedQty` (0 to 999,999.999, at most 3 decimal places), all required when `unit` is sent |
| `PUT /price-requests/{id}` | `centerId` | Yes | UUID; one of the supervisor's centres |
| `PUT /price-requests/{id}` | `materialItemId` | Yes | UUID |
| `PUT /price-requests/{id}` | `requestedRate` | Yes | Number, 0 to 99,999,999.99, two decimals |
| `PUT /price-requests/{id}` | `reason` | Yes | Text, 1–1000 characters |
| `GET /bootstrap` | `appBuild` (query) | No | Text, 1–40 characters |

## 24 Nov 2026 — The centre's material names on Stock and transfers; when the new numbers appear

No server change, no new table or column, no Scope reset. This entry completes the 20 Nov 2026 "Fixed-point update" and goes in the same app release. Screens: Figma page **"Design - Fixed-point update (Nov 2026)"**, frames "Changed · SUP-M03 Facility Stock RM" and "Changed · SUP-M11 Transfer Requests Approved".

| What | The app |
| --- | --- |
| The centre's name on stock and transfer lists | Wherever a material is listed with stock or transfer quantities, show the centre's name with the standard name under it, as on the collection form. Quantities stay in the material's own unit |
| The document number on older collections | Hide the "Document number" card on a synced collection that has none (collections submitted before the server update never get one) |
| When the new numbers appear | Nothing to build: the server's settings decide (section 3) |

### 1. The centre's name on stock and transfer lists

**Rule.** When the centre has its own name for a material (`center_items.local_name`), show it as the main name and `items.name` small underneath; otherwise `items.name` alone, as today. The quantity stays in the material's own unit (`items.unit_code`, e.g. KG): a centre that counts PET in bags of 25 kg still sees "980.00 KG" here. Only the collection form counts in the centre's unit.

A centre's name is the same on every collection type, but the phone keeps it on each type's row of `center_items`, so every query below takes it once per centre and material (`MAX(local_name)` grouped by centre and material).

**Screens:** the supervisor's Stock (SUP-M03, both tabs) and their Stock list under *Supervisor screens*; the agent's Transfers (stock in hand, free to send, one transfer's lines); the supervisor's Transfer Requests list and detail. Each query below replaces the one named above it (all in the SQLite Schema & Queries doc).

**Supervisor: Stock (SUP-M03), the rows of one tab** (replaces "The rows of one tab" in the 20 Oct 2026 entry "Supervisor Stock screen (SUP-M03): build it like this"):

```sql
WITH in_hand AS (
  SELECT s.item_id,
         SUM(s.qty) + COALESCE((SELECT SUM(ci.verified_qty)
                                FROM collection_items ci JOIN collections c ON c.id = ci.collection_id
                                WHERE c.center_id = s.center_id AND ci.item_id = s.item_id
                                  AND c.sync_state = 'pending' AND c.status = 'SUBMITTED'), 0) AS qty_now
  FROM stock s
  WHERE s.center_id = :center AND s.stage = 'RM'
  GROUP BY s.item_id
), promised AS (
  SELECT ti.item_id, SUM(ti.qty) AS qty
  FROM transfer_items ti JOIN transfers t ON t.id = ti.transfer_id
  WHERE t.center_id = :center AND t.status IN ('REQUESTED', 'APPROVED')
  GROUP BY ti.item_id
), names AS (
  SELECT item_id, MAX(local_name) AS local_name
  FROM center_items WHERE center_id = :center
  GROUP BY item_id
)
SELECT i.id, COALESCE(n.local_name, i.name) AS main_name, i.name AS standard_name,
       n.local_name IS NOT NULL AS show_standard_name,
       i.image_url, i.colour, i.unit_code,
       h.qty_now,
       COALESCE(p.qty, 0) AS qty_promised,
       MAX(h.qty_now - COALESCE(p.qty, 0), 0) AS qty_free
FROM in_hand h
JOIN items i ON i.id = h.item_id
LEFT JOIN promised p ON p.item_id = h.item_id
LEFT JOIN names n ON n.item_id = h.item_id
WHERE h.qty_now > 0
  AND (CASE WHEN :tab = 'PLASTIC' THEN i.material_type = 'PLASTIC'
            ELSE i.material_type IN ('NON_PLASTIC', 'MIXED') END)
ORDER BY h.qty_now DESC;
```

The total line of that screen does not change (it shows units, not names).

**Supervisor: Stock list** (replaces the query under *Supervisor screens → Stock*):

```sql
WITH names AS (
  SELECT center_id, item_id, MAX(local_name) AS local_name
  FROM center_items GROUP BY center_id, item_id
)
SELECT ce.name AS center_name, i.id,
       COALESCE(n.local_name, i.name) AS main_name, i.name AS standard_name,
       n.local_name IS NOT NULL AS show_standard_name,
       i.unit_code, SUM(s.qty) AS qty
FROM stock s
JOIN items i    ON i.id = s.item_id
JOIN centers ce ON ce.id = s.center_id
LEFT JOIN names n ON n.center_id = s.center_id AND n.item_id = s.item_id
WHERE s.center_id IN (SELECT center_id FROM my_centers) AND s.stage = 'RM'
  AND (:center IS NULL OR s.center_id = :center)
GROUP BY s.center_id, s.item_id
ORDER BY ce.name, qty DESC;
```

**Agent: Transfers, stock in hand** (replaces "Stock in hand" under *Agent screens → Transfers*):

```sql
WITH names AS (
  SELECT item_id, MAX(local_name) AS local_name
  FROM center_items WHERE center_id = :center
  GROUP BY item_id
)
SELECT s.item_id, COALESCE(n.local_name, i.name) AS main_name, i.name AS standard_name,
       n.local_name IS NOT NULL AS show_standard_name, i.unit_code,
       SUM(s.qty) + COALESCE((SELECT SUM(ci.verified_qty)
                              FROM collection_items ci JOIN collections c ON c.id = ci.collection_id
                              WHERE c.center_id = s.center_id AND ci.item_id = s.item_id
                                AND c.sync_state = 'pending' AND c.status = 'SUBMITTED'), 0) AS qty_now
FROM stock s
JOIN items i ON i.id = s.item_id
LEFT JOIN names n ON n.item_id = s.item_id
WHERE s.center_id = :center AND s.stage = 'RM'
GROUP BY s.item_id ORDER BY qty_now DESC;
```

**Agent: Transfers, free to send** (replaces "Free to send" under *Agent screens → Transfers*; `qty_free` stays the most the agent can type, the server refuses more with `OVER_STOCK`):

```sql
WITH in_hand AS (
  SELECT s.item_id,
         SUM(s.qty) + COALESCE((SELECT SUM(ci.verified_qty)
                                FROM collection_items ci JOIN collections c ON c.id = ci.collection_id
                                WHERE c.center_id = s.center_id AND ci.item_id = s.item_id
                                  AND c.sync_state = 'pending' AND c.status = 'SUBMITTED'), 0) AS qty_now
  FROM stock s
  WHERE s.center_id = :center AND s.stage = 'RM'
  GROUP BY s.item_id
), promised AS (
  SELECT ti.item_id, SUM(ti.qty) AS qty
  FROM transfer_items ti JOIN transfers t ON t.id = ti.transfer_id
  WHERE t.center_id = :center AND t.status IN ('REQUESTED', 'APPROVED')
  GROUP BY ti.item_id
), names AS (
  SELECT item_id, MAX(local_name) AS local_name
  FROM center_items WHERE center_id = :center
  GROUP BY item_id
)
SELECT h.item_id, COALESCE(n.local_name, i.name) AS main_name, i.name AS standard_name,
       n.local_name IS NOT NULL AS show_standard_name, i.unit_code, h.qty_now,
       COALESCE(p.qty, 0) AS qty_promised,
       MAX(h.qty_now - COALESCE(p.qty, 0), 0) AS qty_free
FROM in_hand h
JOIN items i ON i.id = h.item_id
LEFT JOIN promised p ON p.item_id = h.item_id
LEFT JOIN names n ON n.item_id = h.item_id
ORDER BY h.qty_now DESC;
```

**Agent: one transfer, with its lines** (replaces "One transfer, with its lines" under *Agent screens → Transfers*):

```sql
SELECT ti.*, COALESCE(n.local_name, i.name) AS main_name, i.name AS standard_name,
       n.local_name IS NOT NULL AS show_standard_name, i.unit_code
FROM transfer_items ti
JOIN transfers t ON t.id = ti.transfer_id
JOIN items i     ON i.id = ti.item_id
LEFT JOIN (SELECT center_id, item_id, MAX(local_name) AS local_name
           FROM center_items GROUP BY center_id, item_id) n
       ON n.center_id = t.center_id AND n.item_id = ti.item_id
WHERE ti.transfer_id = :id;
```

**Supervisor: Transfer Requests list** (replaces the list query under *Supervisor screens → Transfers*; `:statuses` by tab as before: Pending `('REQUESTED')` · Approved `('APPROVED')` · Dispatched `('DISPATCHED')` · Closed `('RECEIVED','REJECTED')` · All, every status):

```sql
WITH names AS (
  SELECT center_id, item_id, MAX(local_name) AS local_name
  FROM center_items GROUP BY center_id, item_id
)
SELECT t.id, t.number, t.type, t.status, t.center_id, ce.name AS center_name,
       t.destination_name, t.truck_expected_at, t.requested_by_name, t.requested_at,
       t.planned_vehicle_number, t.vehicle_differs, t.rejection_reason,
       ti.item_id, COALESCE(n.local_name, i.name) AS item_name, i.name AS standard_name,
       n.local_name IS NOT NULL AS show_standard_name,
       i.unit_code, i.colour, ti.qty, ti.dispatched_qty
FROM transfers t
JOIN centers ce ON ce.id = t.center_id
LEFT JOIN transfer_items ti ON ti.transfer_id = t.id
LEFT JOIN items i ON i.id = ti.item_id
LEFT JOIN names n ON n.center_id = t.center_id AND n.item_id = ti.item_id
WHERE t.center_id IN (SELECT center_id FROM my_centers)
  AND t.status IN (:statuses)
  AND (:q IS NULL OR t.number LIKE '%' || :q || '%' OR t.requested_by_name LIKE '%' || :q || '%')
ORDER BY t.requested_at DESC;
```

**Supervisor: Transfer Request detail, its line** (replaces "Detail: the transfer and its line", second statement; "Stock in hand at the centre" on the detail shows the same name):

```sql
SELECT ti.*, COALESCE(n.local_name, i.name) AS main_name, i.name AS standard_name,
       n.local_name IS NOT NULL AS show_standard_name, i.unit_code, i.colour
FROM transfer_items ti
JOIN transfers t ON t.id = ti.transfer_id
JOIN items i     ON i.id = ti.item_id
LEFT JOIN (SELECT center_id, item_id, MAX(local_name) AS local_name
           FROM center_items GROUP BY center_id, item_id) n
       ON n.center_id = t.center_id AND n.item_id = ti.item_id
WHERE ti.transfer_id = :id;
```

### 2. The document number on older collections

Collections submitted before the server update have no document number and never get one; drafts get theirs at the first submit. So show the card only when there is something to say: the number; "Given after sync" while a submitted collection waits to sync; nothing (hide the card) otherwise. This replaces the query in the 20 Nov 2026 entry, section 6:

```sql
SELECT c.slip_number,
       CASE WHEN c.reference_number IS NOT NULL THEN c.reference_number
            WHEN c.status <> 'DRAFT' AND c.sync_state = 'pending' THEN 'Given after sync'
       END AS document_number          -- null: hide the card
FROM collections c WHERE c.id = :id;
```

### 3. When the new numbers appear (nothing to build)

- **Collections' document number** (`SUR-AAN-2627-COL-0042` in `reference_number`): on every collection submitted since the server update. Older ones stay null (section 2).
- **The longer numbers** of cash requests, category requests, tasks, requests, expenses, transfers and sales (`SUR-AAN-2627-EXP-0089`): only once the office ticks "Also number what the phone shows this way" for the company in the admin panel (Companies → Edit). That waits until this app build is on every phone. Until then the server keeps the day format (`AAN-EXP-261124-001`), so a test before the switch shows the old numbers: that is expected. Records numbered before the switch keep their numbers, so both formats can be on one phone.
- **The slip number** does not change: the app still makes and prints it.

## 26 Nov 2026 — The longer document numbers are always on

The server no longer waits for the company's "Also number what the phone shows this way" switch; the switch is gone from the admin panel. Every cash request, category request, task, request, expense, transfer and sale made from now on gets the financial-year number, for example `SUR-TS1-2627-CSH-0001` (no centre: `SUR-2627-TSK-0001`).

- **Nothing to build.** The numbers arrive in the same fields as before (`number` in the answers, `number` / `document_number` columns in `/bootstrap`) and the app only shows them. They are longer than the day format (`TS1-CSH-261126-001`), so check that no list cuts them off.
- **Older records keep their numbers.** Anything numbered before today, including numbers with the old centre code `AAN`, stays as it is; the app will show both formats side by side for a while.
- **Unchanged:** the collection's slip number is still made and printed by the app; the collection's document number (`reference_number`) is given by the server at the first submit, as in the 20 Nov 2026 entry.
- **When testing:** a record made after this server update with a day-format number would be a bug; send its screen and number.

## 1 Dec 2026 — Phone app access switched off by the office

No new table, column or query, and no Scope reset. The office can now switch off a person's **phone app access** without suspending them (their admin panel access is a separate switch).

- **Every request from that phone** (including `/bootstrap` and `/me`) answers `403 ACCOUNT_SUSPENDED`, the same code as a suspended account. The `message` is "Your phone app access is switched off. Ask your office to switch it on." and `details[0]` is `{ "field": "canUseApp", "code": "PHONE_ACCESS_OFF" }`.
- **Sign-in:** `send-otp` for that number answers the same 403 (since 18 Dec 2026; before then a generic 200 with nobody named), and no code goes out. `verify-otp` answers the same 403 as above.
- **What the app does:** what it already does for `ACCOUNT_SUSPENDED`: show the server's `message` as it is, keep the outbox on the phone, and go to the sign-in screen. Do not word the message on the phone, since it now has two meanings. Nothing else changes.

## 1 Dec 2026 — Expense subcategories (Log Expense)

The office can give a centre's expense category subcategories (one level, optional), for example Fuel › Diesel, Petrol. Today's app keeps working without this: it ignores the new table and column, and an expense without a subcategory is fine.

- **Log Expense:** after the category, show its active subcategories as a second picker, optional. Hide the picker when the category has none, and clear it when the category changes. Send the choice as `subcategoryId` in `PUT /expenses/{id}` (null or left out = none).
- **The server refuses** a subcategory of another category: `422 INVALID_EXPENSE`, `details[].code` `SUBCATEGORY_NOT_IN_CATEGORY`, field `subcategoryId`. Show it under the picker. (Corrected 30 Dec 2026: an expense written offline with a subcategory or category switched off since is accepted, not refused; keep offering only the active ones.)
- **The office may set or change it later** in the panel. The phone sees that on the next sync, in `expenses.subcategory_id`. Show the expense's category as "Fuel › Diesel" when it has one.
- **Sync:** `expense_subcategories` is a reference table, sent whole whenever any of it changes, like `expense_categories`. Switched-off rows are kept, because an old expense may name one.

Once after the upgrade, add the table and column, then do one **Scope reset** (under *Sync*) after the outbox has emptied:

```sql
CREATE TABLE expense_subcategories (
  id TEXT PRIMARY KEY,
  category_id TEXT NOT NULL REFERENCES expense_categories (id),
  name TEXT NOT NULL,
  is_active INTEGER NOT NULL
);
ALTER TABLE expenses ADD COLUMN subcategory_id TEXT REFERENCES expense_subcategories (id);
```

The picker and the queued write:

```sql
SELECT id, name FROM expense_subcategories
WHERE category_id = :category_id AND is_active = 1 ORDER BY name;

INSERT OR REPLACE INTO expenses (id, center_id, user_id, user_name, category_id, subcategory_id, amount,
  note, status, number, receipt_photo_urls, created_at, updated_at, sync_state)
VALUES (:id, :center, :me, :my_name, :category_id, :subcategory_id, :amount,
  :note, 'PENDING', NULL, '[]', :now, :now, 'pending');
```

Every `/bootstrap`: replace the reference table whole (also add `DELETE FROM expense_subcategories;` to the sign-out reset), store `subcategory_id` with the expenses, and show the name in the list:

```sql
DELETE FROM expense_subcategories;
INSERT INTO expense_subcategories (id, category_id, name, is_active)
VALUES (:id, :category_id, :name, :is_active);                                       -- per row

INSERT INTO expenses (id, center_id, user_id, user_name, category_id, subcategory_id, amount, note,
  status, number, receipt_photo_urls, decided_by_name, decision_reason, decision_remarks, created_at,
  updated_at, sync_state)
VALUES (:id, :center_id, :user_id, :user_name, :category_id, :subcategory_id, :amount, :note,
  :status, :number, :receipt_photo_urls, :decided_by_name, :decision_reason, :decision_remarks,
  :created_at, :updated_at, 'synced')
ON CONFLICT (id) DO UPDATE SET
  center_id = excluded.center_id, user_id = excluded.user_id, user_name = excluded.user_name,
  category_id = excluded.category_id, subcategory_id = excluded.subcategory_id,
  amount = excluded.amount, note = excluded.note, status = excluded.status, number = excluded.number,
  receipt_photo_urls = excluded.receipt_photo_urls, decided_by_name = excluded.decided_by_name,
  decision_reason = excluded.decision_reason, decision_remarks = excluded.decision_remarks,
  created_at = excluded.created_at, updated_at = excluded.updated_at, sync_state = 'synced'
WHERE expenses.sync_state = 'synced';

SELECT e.*, k.name AS category_name, s.name AS subcategory_name FROM expenses e
LEFT JOIN expense_categories k ON k.id = e.category_id
LEFT JOIN expense_subcategories s ON s.id = e.subcategory_id
WHERE e.user_id = :me AND e.center_id = :center
  AND (:status IS NULL OR e.status = :status)
ORDER BY e.created_at DESC;
```

## 3 Dec 2026 — One material list for every company; tabs from the material's group

Comes with the next server release (not live on 3 Dec). The office now keeps one material list shared by every group and company. On the phone nothing needs to change.

- **`items` now lists every material of the shared list**, not only your company's. The collection form and Configure Material List still offer only what `center_items` lists for the centre, so the screens show the same materials as before. Keep naming any material by its id from `items` (old records, transfers, stock).
- **`items.material_type` comes from the material's group** (Plastic, Non-plastic, or a group the office adds later). It is always `PLASTIC` or `NON_PLASTIC`, never `MIXED` any more. Your tab logic still works unchanged: `PLASTIC` goes on the Plastic tab, anything else on the Non-plastic tab. A group the office adds later lands on the tab it names, with no app change.
- **`items.category_name` is now the material type**: PET, LDPE, MLP, PP, HDPE, PVC, PE, HM, Polymer, HIPS or Other. Before, it was CAT-1 … CAT-4 or Mixed. Grouping by it on screen still works.
- **Price levels:** `center_prices.from_level` and `price_change_requests.current_from_level` are never `PARTNER_CLUSTER` any more (partner clusters left the structure). Where you show `REGION`, label it **"ULB Zone"** ("From Surat (ULB Zone)").
- **Data version:** when the office changes a material, category, unit or group, every company's data version moves once. Your next `/bootstrap` resends the reference tables (`replace`), as for any reference change. Expect one such reload after this release.

No table or statement changes.

## 18 Dec 2026 — What each centre asks for (driver's name, photos, weight gap), and approving several at once

Comes with the next server release (not live on 18 Dec). From the client's feedback of 9 Dec. The office now sets, per centre and collection type, three things the phone used to treat as fixed. Also, a supervisor can approve several collections at once on SUP-M02. **Changed on 23 Dec 2026** (corrected below): the driver's name and the photos settings are each agent's own, in the same columns; an empty optional name is filled in by the phone; the weight gap stops the save. Today's app keeps working without any of this: it still asks for the name and the photos, which the server always accepts, it ignores the new columns, and approving one by one works as before.

| What | Where the phone reads it | Default (no change at the centre) |
| --- | --- | --- |
| Door to door: is the driver's name required (from 23 Dec 2026: of the signed-in agent) | `center_channels.giver_name_required` (D2D row; always 1 on MRF and Ramp) | 1: required, as today |
| Are photos required: each line's photos, and Ramp's photo of the person (from 23 Dec 2026: of the signed-in agent) | `center_channels.photos_required` | 1: required, as today |
| The weight gap allowed between the declared and the weighed kg on a line, in % | `center_channels.weight_gap_percent` | `null`: no check |
| This collection had a line over the gap | `collections.weight_gap` | 0 |

### 1. Once: the new columns, then a Scope reset

```sql
ALTER TABLE center_channels ADD COLUMN giver_name_required INTEGER NOT NULL DEFAULT 1; -- D2D: 0 = the driver's name is optional
ALTER TABLE center_channels ADD COLUMN photos_required INTEGER NOT NULL DEFAULT 1;     -- 0 = line photos (and Ramp's person photo) optional
ALTER TABLE center_channels ADD COLUMN weight_gap_percent REAL;                        -- null = no check
ALTER TABLE collections ADD COLUMN weight_gap INTEGER NOT NULL DEFAULT 0;              -- 1 = a line over the centre's gap
```

Then do one **Scope reset** (under *Sync*) after the outbox has emptied, so collections already on the phone come back with `weight_gap`.

### 2. Every `/bootstrap`: store them

`center_channels` is a reference table: it comes whole (`replace`) whenever any of it changed, so a change the office makes reaches the phone on its next sync. In Step 3:

```sql
DELETE FROM center_channels;
INSERT INTO center_channels (center_id, channel, show_price, takes_payment,
  giver_name_required, photos_required, weight_gap_percent)
VALUES (:center_id, :channel, :show_price, :takes_payment,
  :giver_name_required, :photos_required, :weight_gap_percent);                        -- per row
```

The whole `collections` upsert in Step 4, with the new column:

```sql
INSERT INTO collections (id, center_id, agent_id, agent_name, channel, status, slip_number,
  reference_number, collected_at, vehicle_id, mrf_person_id, ragpicker_id, given_by_name,
  handed_over_by, paid_by, takes_payment, total_amount, handover_photo_urls, rejection_reason,
  rejection_remarks, verified_by_name, verified_at, weight_gap, updated_at, sync_state)
VALUES (:id, :center_id, :agent_id, :agent_name, :channel, :status, :slip_number,
  :reference_number, :collected_at, :vehicle_id, :mrf_person_id, :ragpicker_id, :given_by_name,
  :handed_over_by, :paid_by, :takes_payment, :total_amount, :handover_photo_urls, :rejection_reason,
  :rejection_remarks, :verified_by_name, :verified_at, :weight_gap, :updated_at, 'synced')
ON CONFLICT (id) DO UPDATE SET
  center_id = excluded.center_id, agent_id = excluded.agent_id, agent_name = excluded.agent_name,
  channel = excluded.channel, status = excluded.status, slip_number = excluded.slip_number,
  reference_number = excluded.reference_number, collected_at = excluded.collected_at,
  vehicle_id = excluded.vehicle_id, mrf_person_id = excluded.mrf_person_id,
  ragpicker_id = excluded.ragpicker_id, given_by_name = excluded.given_by_name,
  handed_over_by = excluded.handed_over_by, paid_by = excluded.paid_by,
  takes_payment = excluded.takes_payment, total_amount = excluded.total_amount,
  handover_photo_urls = excluded.handover_photo_urls, rejection_reason = excluded.rejection_reason,
  rejection_remarks = excluded.rejection_remarks, verified_by_name = excluded.verified_by_name,
  verified_at = excluded.verified_at,
  weight_gap = excluded.weight_gap,                    -- new
  updated_at = excluded.updated_at, sync_state = 'synced'
WHERE collections.sync_state = 'synced';
```

### 3. Agent, New collection: what to ask for

Read the type's settings once when the type is chosen (step 1):

```sql
SELECT channel, show_price, takes_payment, giver_name_required, photos_required, weight_gap_percent
FROM center_channels WHERE center_id = :center;
```

- **Door to door, the driver's name:** required when `giver_name_required = 1` (as today). When it is 0, show the same field marked "(optional)" and let the agent continue with it empty. At Submit the phone then fills in `Driver <agent no>-<count>` from the slip number (`PAL-260917-07-012` gives `Driver 07-012`), sends it as `givenByName` and prints it on the slip (23 Dec 2026; before that the name was sent empty). The vehicle stays required.
- **Photos:** when `photos_required = 0` for the type, keep the photo buttons but let the agent continue without any: a line may have no photos (`photoUrls: []`), and Ramp may go without the photo of the person (`handoverPhotoUrls: []`). Photos taken are still uploaded and sent as today. When it is 1, nothing changes (at least one per line, and Ramp's person photo).
- **The weight gap (step 3, items):** when `weight_gap_percent` is not null, work out each line's gap as the declared and weighed quantities typed: gap = |collected − verified| ÷ collected × 100, rounded to one decimal (no gap when collected is 0). When the gap is more than `weight_gap_percent`, show the reason under the line, for example: "100 kg declared, 92 kg weighed: 8 % apart. Up to 5 % is allowed here. Correct the declared or the weighed weight." **Next and Submit are disabled until a figure is corrected** (23 Dec 2026; before that the agent was only warned). The server still never refuses: a collection that arrives over the limit from an older build is accepted and flagged (`weight_gap = 1` comes back on the next sync).

The server refuses only what is still required of this agent: `422 INVALID_COLLECTION` with `details[].code` `REQUIRED` on `givenByName`, or `PHOTO_REQUIRED` on `lines.N.photoUrls` or `handoverPhotoUrls`, as today. Since the phone reads the same settings, it should never see them; if it does (the office changed a setting while the phone was offline), show them on the field as today. **Since 30 Dec 2026 the server no longer refuses these:** a collection made offline under the old setting is accepted as it was made and the office sees a "Setting changed" flag on it. Nothing changes on the phone.

### 4. Supervisor, SUP-M02: Select, Select all, Approve

A **Select** action on the pending list turns on ticks. **Select all** ticks every pending collection shown **except** those with `weight_gap = 1` (and, once the 23 Dec 2026 entry on photos is in the app, those with `photo_away = 1`): those are opened and approved one by one. A flagged one may still be ticked by hand after opening it. The bottom button reads "Approve (12)". Reject stays one at a time, because each needs its reasons.

```sql
-- The pending list, with the flag for the card ("Weight gap")
SELECT c.*, ce.name AS center_name FROM collections c JOIN centers ce ON ce.id = c.center_id
WHERE c.center_id IN (SELECT center_id FROM my_centers) AND c.status = 'SUBMITTED'
  AND (:center IS NULL OR c.center_id = :center) AND (:channel IS NULL OR c.channel = :channel)
ORDER BY c.collected_at;

-- Select all: the ids it ticks
SELECT c.id FROM collections c
WHERE c.center_id IN (SELECT center_id FROM my_centers) AND c.status = 'SUBMITTED'
  AND (:center IS NULL OR c.center_id = :center) AND (:channel IS NULL OR c.channel = :channel)
  AND c.weight_gap = 0;
```

Approve the ticked ones in one go, offline like any write. Up to 200 ids per call; more than 200 ticked: one outbox item per 200.

```sql
BEGIN;
UPDATE collections SET status = 'APPROVED', verified_by_name = :my_name, verified_at = :now_utc,
                       sync_state = 'pending'
WHERE id IN (SELECT value FROM json_each(:ids_json)) AND status = 'SUBMITTED';

INSERT INTO outbox (method, path, body, entity, entity_id, kind, refs, status, created_at)
VALUES ('POST', '/collections/approve', json_object('ids', json(:ids_json)), 'collections',
        :first_id, 'approve_many', :ids_json, 'queued', :now_utc);
COMMIT;
```

`POST /collections/approve` takes `{ "ids": ["…", "…"] }` (1–200, the supervisor's `collections/approve` capability, the same centres as one approve). Each is approved on its own, so one that cannot be does not stop the rest. It always answers `200`:

```json
{ "data": { "approved": [{ "id": "…", "slipNumber": "PAL-261218-07-012" }],
            "skipped":  [{ "id": "…", "code": "NOT_PENDING", "message": "This collection is already approved." }] } }
```

`NOT_PENDING`: already approved or rejected (by someone else, or an earlier try). `NOT_FOUND`: not at your centres. Treat both as done. When the call succeeds, mark every id it carried as synced; the next `/bootstrap` brings each one's real state (a skipped one may have been rejected in the panel meanwhile):

```sql
-- 200: done (delete the outbox item as for any write), then
UPDATE collections SET sync_state = 'synced'
WHERE id IN (SELECT value FROM json_each(:refs))      -- :refs = the outbox item's refs
  AND NOT EXISTS (SELECT 1 FROM outbox o WHERE o.entity = 'collections' AND o.entity_id = collections.id);

-- Any 4xx: park it as for any write, and mark the collections it carried
UPDATE outbox SET status = 'failed', last_error = :code_and_message WHERE seq = :seq;
UPDATE collections SET sync_state = 'failed' WHERE id IN (SELECT value FROM json_each(:refs));
```

Show "12 approved" and, when any were skipped, "2 were already decided". A `400 VALIDATION_ERROR` means an empty list or more than 200 ids; a `403` means the role cannot approve.

### 5. Notifications

Each agent gets one notification for all of theirs approved together: `COLLECTION_VERIFIED`, title "Collections approved", body "3 of your collections were approved, PAL-261218-07-012 to PAL-261218-07-014.", opening the first. One approved alone keeps "Collection approved".

## 18 Dec 2026 — Pay later (Pending) and the print count

Comes with the next server release (not live on 18 Dec). From the client's feedback of 9 Dec. Two changes to the collection:

- **Pending payment.** Where a type takes payment, the agent can choose **Pending** beside Cash and UPI. Nothing leaves the centre wallet at submit, and the slip prints "Payment: Pending". The collection then waits on a new **To pay** list until someone records how and when the giver was paid; only then does the amount leave the wallet. The agent pays their own; a supervisor can pay any at their centres; the office can pay any from the panel.
- **Print count.** The phone reports every print of a slip. Every print after the first says **"Duplicate copy N"**, where N is its copy number (the second print is "Duplicate copy 2"), on every phone of the centre.

Today's app keeps working without any of this: the server never sends `PENDING` for a collection the app submitted with Cash or UPI, and prints that are not reported are simply not counted. The new screens (the third payment choice, the To pay list, the pay step) are drawn in Figma on the page "Design - Fixed-point update (Nov 2026)", in the last row.

| What | Where the phone reads or sends it |
| --- | --- |
| Pending chosen at submit, not paid yet | `collections.paid_by = 'PENDING'`; send `paidBy: "PENDING"` on submit |
| Paid later: how and when | `collections.paid_by` (`CASH` / `UPI`) and `collections.paid_at` (null unless paid later) |
| Record the payment | `POST /collections/{id}/pay` |
| How many times the slip was printed | `collections.print_count` (0 = never) |
| Record a print | `PUT /collection-prints/{id}` |

### 1. Once: the new columns

```sql
ALTER TABLE collections ADD COLUMN paid_at TEXT;                         -- when a pay-later collection was paid (UTC); null otherwise
ALTER TABLE collections ADD COLUMN print_count INTEGER NOT NULL DEFAULT 0; -- prints the server has counted
```

No Scope reset is needed: nothing on the phone is pending yet, and prints before the release were never counted.

### 2. Every `/bootstrap`: store them

`collections.paid_by` may now be `PENDING`. The server keeps a collection that is still to pay on the phone however old it is, like a draft. The whole `collections` upsert in Step 4, with the new columns:

```sql
INSERT INTO collections (id, center_id, agent_id, agent_name, channel, status, slip_number,
  reference_number, collected_at, vehicle_id, mrf_person_id, ragpicker_id, given_by_name,
  handed_over_by, paid_by, paid_at, print_count, takes_payment, total_amount, handover_photo_urls,
  rejection_reason, rejection_remarks, verified_by_name, verified_at, weight_gap, updated_at, sync_state)
VALUES (:id, :center_id, :agent_id, :agent_name, :channel, :status, :slip_number,
  :reference_number, :collected_at, :vehicle_id, :mrf_person_id, :ragpicker_id, :given_by_name,
  :handed_over_by, :paid_by, :paid_at, :print_count, :takes_payment, :total_amount, :handover_photo_urls,
  :rejection_reason, :rejection_remarks, :verified_by_name, :verified_at, :weight_gap, :updated_at, 'synced')
ON CONFLICT (id) DO UPDATE SET
  center_id = excluded.center_id, agent_id = excluded.agent_id, agent_name = excluded.agent_name,
  channel = excluded.channel, status = excluded.status, slip_number = excluded.slip_number,
  reference_number = excluded.reference_number, collected_at = excluded.collected_at,
  vehicle_id = excluded.vehicle_id, mrf_person_id = excluded.mrf_person_id,
  ragpicker_id = excluded.ragpicker_id, given_by_name = excluded.given_by_name,
  handed_over_by = excluded.handed_over_by, paid_by = excluded.paid_by,
  paid_at = excluded.paid_at,                          -- new
  print_count = MAX(collections.print_count, excluded.print_count), -- new: never lower it
  takes_payment = excluded.takes_payment, total_amount = excluded.total_amount,
  handover_photo_urls = excluded.handover_photo_urls, rejection_reason = excluded.rejection_reason,
  rejection_remarks = excluded.rejection_remarks, verified_by_name = excluded.verified_by_name,
  verified_at = excluded.verified_at, weight_gap = excluded.weight_gap,
  updated_at = excluded.updated_at, sync_state = 'synced'
WHERE collections.sync_state = 'synced';
```

A collection with an unsent write keeps its own figures until that write is sent. Once the write is sent, the next sync brings the server's figures.

### 3. Agent, New collection: the third payment choice

Where `center_channels.takes_payment = 1` for the type, the payment step offers **Cash · UPI · Pending**. Send `paidBy: "PENDING"` on `POST /collections/{id}/submit`. The rules are otherwise unchanged: `paidBy` is required exactly where the type takes payment (`REQUIRED`, `NO_PAYMENT_HERE`).

The submit's update of the collection, with the payment (the rest of *Submit (prints the slip)* is unchanged):

```sql
UPDATE collections
SET status = 'SUBMITTED', slip_number = :slip_number, collected_at = :now_utc,
    total_amount = :total, paid_by = :paid_by,         -- CASH | UPI | PENDING, null where no payment
    paid_at = NULL,                                     -- a resubmit asks for the payment again
    rejection_reason = NULL, updated_at = :now_utc, sync_state = 'pending'
WHERE id = :id;
```

The slip prints "Payment: Pending" where it would print "Payment: Cash".

### 4. The wallet balance: Pending takes nothing until it is paid

The balance subtracts the paid collections still in the outbox. A Pending one is left out until it is paid. A collection paid later on this phone is taken off while its payment waits in the outbox. The whole query (it replaces the one in *Agent screens → Wallet*):

```sql
SELECT b.balance
  - COALESCE((SELECT SUM(amount) FROM expenses
              WHERE center_id = b.center_id AND sync_state = 'pending'), 0)
  - COALESCE((SELECT SUM(c.total_amount) FROM collections c
              WHERE c.center_id = b.center_id AND c.takes_payment = 1
                AND c.paid_by IN ('CASH', 'UPI')
                AND EXISTS (SELECT 1 FROM outbox o
                            WHERE o.entity = 'collections' AND o.entity_id = c.id
                              AND o.kind IN ('submit', 'pay') AND o.status IN ('queued', 'sending'))), 0)
    AS balance_now
FROM center_balances b WHERE b.center_id = :center;
```

### 5. The To pay list (agent and supervisor)

A **To pay** entry on the Wallet screen shows the count and the total. It opens the list: each collection with its slip number, date, giver, amount and status (a collection can be approved and still to pay). An agent sees their own; a supervisor sees every agent's at their centres, with the agent's name.

```sql
-- The entry: count and total
SELECT COUNT(*) AS to_pay, COALESCE(SUM(total_amount), 0) AS to_pay_amount
FROM collections
WHERE center_id = :center AND paid_by = 'PENDING' AND status IN ('SUBMITTED', 'APPROVED')
  AND (:is_supervisor = 1 OR agent_id = :me);

-- The list, oldest first
SELECT c.id, c.slip_number, c.collected_at, c.channel, c.status, c.total_amount, c.agent_name,
       COALESCE(c.given_by_name, c.handed_over_by) AS given_by
FROM collections c
WHERE c.center_id = :center AND c.paid_by = 'PENDING' AND c.status IN ('SUBMITTED', 'APPROVED')
  AND (:is_supervisor = 1 OR c.agent_id = :me)
ORDER BY c.collected_at;
```

A rejected one is not on the list: it cannot be paid. A collection's details show "Payment: Pending" with **Pay** while it is to pay, and "Paid later by Cash on 19 Dec 2026, 11:45 am" once `paid_at` is set.

### 6. Pay: record the payment

**Pay** opens a short step: **Cash** or **UPI**, and the day it was paid (today by default; no earlier than the collection's day, never after today). Send the moment of the tap for today, and the end of that day in IST (23:59) for an earlier day. Offline like any write:

```sql
BEGIN;
UPDATE collections SET paid_by = :method, paid_at = :paid_at_utc, sync_state = 'pending'
WHERE id = :id AND paid_by = 'PENDING' AND status IN ('SUBMITTED', 'APPROVED');
-- changes() = 0: it is no longer to pay; ROLLBACK and refresh the list

INSERT INTO outbox (method, path, body, entity, entity_id, kind, refs, status, created_at)
VALUES ('POST', '/collections/' || :id || '/pay',
        json_object('paidBy', :method, 'paidAt', :paid_at_utc),
        'collections', :id, 'pay', NULL, 'queued', :now_utc);
COMMIT;
```

`POST /collections/{id}/pay` takes `{ "paidBy": "CASH" | "UPI", "paidAt": "<UTC datetime>" }`. The amount leaves the centre wallet only now (`COLLECTION_PAYMENT`, counted on today or the next open day). The answer is the collection, as for submit. Collection answers (submit, pay, the lists, one collection) now also carry `paidLaterAt`: when a pay-later collection was paid, `null` otherwise. It is the same moment `/bootstrap` gives as `collections.paid_at`, so there is nothing more to store; make sure the app's model for a collection answer does not fail on the new key. Sending it again with the same `paidBy` is a replay, so a retry after a lost answer is safe.

```sql
-- 200: delete the outbox item as for any write, then
UPDATE collections SET sync_state = 'synced'
WHERE id = :id AND NOT EXISTS (SELECT 1 FROM outbox o WHERE o.entity = 'collections' AND o.entity_id = :id);

-- 409 ALREADY_PAID, NOT_PAYABLE or NOT_PAY_LATER: someone else decided it first. Treat it as done:
-- delete the outbox item, let the next /bootstrap bring the server's state, and say so
UPDATE collections SET sync_state = 'synced' WHERE id = :id;

-- 422 IN_FUTURE or BEFORE_COLLECTION (the phone's clock or the day chosen): put it back on the list,
-- delete the outbox item and show the server's message
UPDATE collections SET paid_by = 'PENDING', paid_at = NULL, sync_state = 'synced' WHERE id = :id;
```

What each refusal means: `ALREADY_PAID`, paid another way already (in the panel, or on another phone): "Already paid". `NOT_PAYABLE`, rejected meanwhile: "This collection was rejected, so it is not paid". `NOT_PAY_LATER`, it was paid at the time. `404`, not yours to pay (an agent paying another agent's).

### 7. Prints: report each one, and print "Duplicate copy N"

Every print of a submitted slip, the first included, is reported. Before printing, work out the copy number: the server's count, plus this slip's prints still in the outbox, plus one.

```sql
SELECT c.print_count
     + (SELECT COUNT(*) FROM outbox o
        WHERE o.entity = 'collection_prints' AND json_extract(o.body, '$.collectionId') = c.id)
     + 1 AS copy_number
FROM collections c WHERE c.id = :id;
```

When `copy_number` is 1, print the slip as today. When it is 2 or more, print **"Duplicate copy {copy_number}"** at the top of the slip. Then queue the print with a new uuid (the print's own id, not the collection's):

```sql
INSERT INTO outbox (method, path, body, entity, entity_id, kind, refs, status, created_at)
VALUES ('PUT', '/collection-prints/' || :print_id,
        json_object('collectionId', :collection_id, 'printedAt', :now_utc),
        'collection_prints', :print_id, 'print', json_array(:collection_id), 'queued', :now_utc);
```

The slip printed straight after Submit is copy 1. Queue its print after the submit's outbox item, so the server has the collection first. A print does not change the collection's `sync_state`.

`PUT /collection-prints/{id}` takes `{ "collectionId": uuid, "printedAt": "<UTC datetime>" }` and answers `{ "id", "collectionId", "copyNumber", "printCount" }`. A retry with the same id is a replay.

```sql
-- 200: delete the outbox item, then keep the count
UPDATE collections SET print_count = MAX(print_count, :printCount) WHERE id = :collectionId;
```

`409 NOT_SUBMITTED`: the server does not have the submit yet. Leave the item queued while this collection's submit is still in the outbox, and drop it once there is none. `409 CONFLICT` (the id was used for another slip) or `404` (not yours): drop it. The server numbers the copies in the order it receives them, so two phones printing offline at once may both print "Duplicate copy 2". The panel shows every copy with its time and who printed it.

### 8. Errors that are new

| Code | HTTP | Call | What to do |
| --- | --- | --- | --- |
| `NOT_PAY_LATER` | 409 | pay | It was paid at the time: treat as done |
| `ALREADY_PAID` | 409 | pay | Paid another way already: treat as done, "Already paid" |
| `NOT_PAYABLE` | 409 | pay | A draft or rejected: treat as done, "Rejected, so not paid" |
| `IN_FUTURE` | 422 | pay | `paidAt` more than 10 minutes ahead of the server (check the phone's clock) |
| `BEFORE_COLLECTION` | 422 | pay | `paidAt` before the collection |
| `NOT_SUBMITTED` | 409 | print | The submit has not arrived yet: retry after it |
| `CONFLICT` | 409 | print | The print id was used for another slip: drop it |

### 9. Validation rules: the new fields

| Call | Field | Required | Rule |
| --- | --- | --- | --- |
| `POST /collections/{id}/submit` | `paidBy` | Where the type takes payment | One of `CASH`, `UPI`, `PENDING` |
| `POST /collections/{id}/pay` | `paidBy` | Yes | One of `CASH`, `UPI` |
| `POST /collections/{id}/pay` | `paidAt` | Yes | UTC datetime; not before the collection, not more than 10 minutes ahead |
| `PUT /collection-prints/{id}` | `collectionId` | Yes | UUID of a submitted collection you can see |
| `PUT /collection-prints/{id}` | `printedAt` | Yes | UTC datetime |

## 18 Dec 2026 — Sign-in: an unregistered or switched-off number is told so

Until now `POST /auth/send-otp` answered **every** number with `200`, registered or not, so a person on an unregistered number went to the code screen and waited for a code that never came. From this release the server says why it sends no code. Nothing in SQLite changes.

| Case | Answer | `error.code` | `error.message` (show as is) |
|---|---|---|---|
| Nobody has this number, or the login was deleted | `404` | `PHONE_NOT_REGISTERED` | "This number is not registered with Ecovision. Ask your supervisor or the Ecovision office to add you." |
| The login exists but is in no company yet | `404` | `PHONE_NOT_REGISTERED` | "This number is not set up with a company yet. Ask the Ecovision office." |
| The account is suspended | `403` | `ACCOUNT_SUSPENDED` | "Your account has been suspended." |
| Phone app access is switched off in the panel | `403` | `ACCOUNT_SUSPENDED`, with `details[0].code` `PHONE_ACCESS_OFF` | the server's sentence |

The two `403`s are exactly what `verify-otp` already answers for those accounts; they now come one step earlier.

**What the app does:** on a `404` or `403` from `send-otp`, stay on the phone number screen and show `error.message` as it comes; do not open the code screen. Unchanged: `200` (the code went to the supervisor named in `supervisorName`, show the `message`), `409 NO_OTP_RECIPIENT`, `429 RATE_LIMIT_EXCEEDED`, and everything `verify-otp` answers.

## 23 Dec 2026 — Name and photos set per agent, a name the phone fills in, the weight gap stops the save, New collection without the “Select Waste Items” step

From the client's clarification of their 9 Dec feedback. Four changes to New collection. **Nothing changes in the SQLite schema and nothing new comes in `/bootstrap`:** no `ALTER TABLE`, no new column, no Scope reset. Every statement an agent's New collection runs after these changes is written out in full below.

| # | What | App work | Needs the server release? |
| --- | --- | --- | --- |
| 1 | The driver's name and the photos are required or optional **per agent**, no longer per centre | None. Same columns, read the same way | Yes: the values become per agent with the next server release (not live on 23 Dec) |
| 2 | Door to door: when the name is optional and left empty, the phone fills in `Driver 07-012` | Submit and the slip | No: today's server accepts it |
| 3 | The weight gap **stops** the save; until now it only warned | The items step | No |
| 4 | New collection has two steps, not three: the “Select Waste Items” step is gone. The items step opens with the centre's materials, and the agent adds or removes materials there | Step 1's Continue, the progress bar, and the items step (was Step 3, now the second and last) | No: the server already accepts any active material |

The Figma frames for 2, 3 and 4 are in the row “Name and photos per agent, New collection in two steps, the weight gap stop, Photo away (client notes 23 Dec 2026)” at the bottom of the page “Design - Fixed-point update (Nov 2026)”: Step 1 with the optional name, the items step with the weight gap that stops the save, “Add another material”, and the slip with a filled-in name.

### 1. The driver's name and photos: each agent's own setting (no app change)

On 18 Dec the office set "driver's name required" and "photos required" per centre and collection type. The client meant per agent, so the office now sets both per person at each centre (the centre's People tab in the panel).

The phone reads them exactly where it did:

```sql
SELECT channel, show_price, takes_payment, giver_name_required, photos_required, weight_gap_percent
FROM center_channels WHERE center_id = :center;
```

- `giver_name_required` (the Door to door row; always 1 on MRF and Ramp) and `photos_required` are now **the signed-in person's own values at that centre**. `/bootstrap` already answers per person, so the server puts that person's values in these columns. Two agents at one centre can get different values. `photos_required` is the same on all three rows of a centre.
- `show_price`, `takes_payment` and `weight_gap_percent` stay the centre's, per collection type.
- Defaults are unchanged: 1, 1 (both required).
- When the office changes a person's setting, `center_channels` comes whole (`replace`) on that phone's next sync, as for any reference change. Storing it is unchanged:

```sql
DELETE FROM center_channels;
INSERT INTO center_channels (center_id, channel, show_price, takes_payment,
  giver_name_required, photos_required, weight_gap_percent)
VALUES (:center_id, :channel, :show_price, :takes_payment,
  :giver_name_required, :photos_required, :weight_gap_percent);                        -- per row
```

- A phone that signs in as another person already downloads from scratch, so it never keeps the last person's values.
- The server checks the same per-person setting at submit (`422 INVALID_COLLECTION`, `details[].code` `REQUIRED` on `givenByName`, `PHOTO_REQUIRED` on `lines.N.photoUrls` or `handoverPhotoUrls`). The phone sees one only when the office changed the setting while the phone was offline; show it on the field as today. **Since 30 Dec 2026 the server no longer refuses these:** a collection made offline under the old setting is accepted as it was made and the office sees a "Setting changed" flag on it. Nothing changes on the phone.

### 2. Door to door: a name the phone fills in when none is typed

When `giver_name_required = 0` and the agent leaves the driver's name empty, the collection must still carry a name on the slip and in reports. The phone makes one from the slip number: the word `Driver`, a space, then the slip number's last two parts (the agent's number and the day's count).

| Slip number | Name filled in |
| --- | --- |
| `PAL-260917-07-012` | `Driver 07-012` |
| `AAN-260105-01-001` | `Driver 01-001` |
| `SRT01-271231-99-999` | `Driver 99-999` |

It is unique per centre and day, like the slip number it comes from.

**Rules**

- Only for Door to door, only when `giver_name_required = 0`, and only when the name box is empty (after trimming spaces) at Submit. A typed name is sent as typed. When `giver_name_required = 1` the field stays required as today.
- The name field keeps its "(optional)" mark and stays empty while the agent works: do not show the made-up name in the box, and do not save it on a draft (a draft has no slip number).
- Fill it inside the Submit transaction, right after the slip number is made. Send it as `givenByName` in the body of `POST /collections/{id}/submit`, and print it on the slip as the name, for example "Given by: Driver 07-012".
- A rejected collection that is resubmitted keeps its slip number, so an empty name is filled with the same words again.
- The server does the same for an empty name that still arrives (an older build), so the record always has a name. The office sees these with "name not entered" beside them; the phone shows the name as it is.

**The whole Submit transaction, with the new step 3:**

```sql
BEGIN;
-- 1. The next slip number. :now_utc is the instant Submit was pressed: the same value
--    goes in collected_at and the body's collectedAt.
SELECT c.code, m.agent_number,
       strftime('%Y-%m-%d', :now_utc, '+5 hours', '+30 minutes') AS today_ist,
       strftime('%y%m%d',   :now_utc, '+5 hours', '+30 minutes') AS yymmdd,
       CASE WHEN m.slip_date = strftime('%Y-%m-%d', :now_utc, '+5 hours', '+30 minutes')
            THEN m.slip_last_count + 1 ELSE 1 END AS next_count
FROM my_centers m JOIN centers c ON c.id = m.center_id
WHERE m.center_id = :center;
-- code NULL, agent_number NULL or next_count > 999: ROLLBACK and say why.
SELECT printf('%s-%s-%02d-%03d', :code, :yymmdd, :agent_number, :next_count) AS slip_number;

-- 2. Use the count up in the same transaction, so a crash can never hand it out twice
UPDATE my_centers SET slip_date = :today_ist, slip_last_count = :next_count
WHERE center_id = :center;

-- 3. NEW (23 Dec 2026). Door to door, the name optional and left empty: make one from the slip number
SELECT CASE
         WHEN :channel = 'D2D' AND TRIM(COALESCE(:typed_name, '')) = ''
              AND (SELECT giver_name_required FROM center_channels
                   WHERE center_id = :center AND channel = 'D2D') = 0
         THEN printf('Driver %02d-%03d', :agent_number, :next_count)
         ELSE NULLIF(TRIM(COALESCE(:typed_name, '')), '')
       END AS given_by_name;                              -- null on MRF and Ramp, as today

-- 4. The collection
UPDATE collections
SET status = 'SUBMITTED', slip_number = :slip_number, collected_at = :now_utc,
    given_by_name = :given_by_name,                       -- new: the typed or the made-up name
    total_amount = :total, paid_by = :paid_by,            -- CASH | UPI | PENDING
    paid_at = NULL, rejection_reason = NULL, updated_at = :now_utc, sync_state = 'pending'
WHERE id = :id;
-- lines rewritten as in Save a draft
-- outbox: POST /collections/{id}/submit, kind 'submit', waiting on every photo;
--         the body's givenByName is :given_by_name
COMMIT;
-- Print or share the slip only after COMMIT. Report each print (PUT /collection-prints/{id});
-- the second and later prints say "Duplicate copy N".
```

**Resubmitting a rejected collection** (it keeps its slip number and `collected_at`, so steps 1 and 2 are skipped): take the two numbers from the slip number it already has.

```sql
SELECT CASE
         WHEN c.channel = 'D2D' AND TRIM(COALESCE(:typed_name, '')) = ''
              AND (SELECT giver_name_required FROM center_channels
                   WHERE center_id = c.center_id AND channel = 'D2D') = 0
         THEN 'Driver ' || substr(c.slip_number, -6)       -- 'PAL-260917-07-012' gives 'Driver 07-012'
         ELSE NULLIF(TRIM(COALESCE(:typed_name, '')), '')
       END AS given_by_name
FROM collections c WHERE c.id = :id;
```

Add these to the app's tests beside the slip number cases: the three rows of the table above; a typed name `  Ramesh  ` is sent as `Ramesh`; with `giver_name_required = 1` an empty name stops Submit as today.

### 3. The weight gap stops the save

Until now a line over the centre's weight gap showed a warning and the agent could go on. From this change the agent **cannot continue** until a figure is corrected.

The limit is read as before (it stays the centre's, per collection type):

```sql
SELECT weight_gap_percent FROM center_channels
WHERE center_id = :center AND channel = :channel;       -- null = no check
```

- When `weight_gap_percent` is null: no check, as today.
- For each line, as the declared and the weighed quantities are typed: gap = |collected − verified| ÷ collected × 100, rounded to one decimal. No gap while collected is 0 or either box is empty. For a line counted in the centre's unit (bags), use the quantities in the item's own unit; the result is the same.
- A line is over the limit when its gap is **more than** `weight_gap_percent` (a gap equal to it passes).
- Under a line over the limit, show the reason in the error colour, for example: "100 kg declared, 92 kg weighed: 8 % apart. Up to 5 % is allowed here. Correct the declared or the weighed weight." Use the line's own unit in the words.
- While any line is over the limit, **Next and Submit are disabled**. Save draft stays allowed. Removing the line also clears it.
- The check runs again at Submit on the figures being sent, with the limit the phone holds then: a draft or a rejected collection made before the office set a limit is stopped the same way.

The server is unchanged: it never refuses a collection for its weight gap, and it still flags one that arrives over the limit (`collections.weight_gap = 1`), which now happens only from an older build or when the office lowered the limit while the phone was offline. Keep the "Weight gap" flag on the card and keep leaving those out of Select all on SUP-M02 (the entry on photos of the same date adds `photo_away` to this query):

```sql
SELECT c.id FROM collections c
WHERE c.center_id = :center AND c.status = 'SUBMITTED'
  AND c.weight_gap = 0;                                  -- Select all: never the flagged ones
```

### 4. New collection without the “Select Waste Items” step

**Before:** New collection had three steps: the hand-over details, “Select Waste Items” (where the agent ticked the materials for this collection), and the items step with the weights, photos and payment.

**Now:** two steps. Continue on Step 1 opens the items step, and the progress bar shows two steps; the “Select Waste Items” step is removed. The agent changes the list on the items step, for this collection only.

**4a. The items step opens with the centre's ticked materials** (unchanged query: `is_selected = 1`, the saved order):

```sql
SELECT i.id, i.name AS standard_name, COALESCE(ci.local_name, i.name) AS main_name,
       ci.local_name IS NOT NULL AS show_standard_name,
       i.unit_code, i.unit_name, ci.unit_name AS centre_unit, ci.unit_factor,
       i.colour, i.image_url, i.material_type,
       CASE WHEN ch.show_price = 1 THEN ci.rate END AS rate,
       CASE WHEN ch.show_price = 1 AND ci.unit_factor IS NOT NULL
            THEN ROUND(ci.rate * ci.unit_factor, 2) END AS rate_per_centre_unit
FROM center_items ci
JOIN items i            ON i.id = ci.item_id
JOIN center_channels ch ON ch.center_id = ci.center_id AND ch.channel = ci.channel
WHERE ci.center_id = :center AND ci.channel = :channel AND ci.is_selected = 1
  AND i.is_active = 1
  AND (:q IS NULL OR i.name LIKE '%' || :q || '%' OR ci.local_name LIKE '%' || :q || '%')
ORDER BY ci.sort_order;
```

**4b. "Add another material"** lists every other active material: the ones not ticked for this centre and type, and not already on this collection. `center_items` already holds a row for each of them, with the centre's alias, unit and rate, so nothing new is downloaded.

```sql
SELECT i.id, i.name AS standard_name, COALESCE(ci.local_name, i.name) AS main_name,
       ci.local_name IS NOT NULL AS show_standard_name,
       i.unit_code, i.unit_name, ci.unit_name AS centre_unit, ci.unit_factor,
       i.colour, i.image_url, i.material_type,
       CASE WHEN ch.show_price = 1 THEN ci.rate END AS rate,
       CASE WHEN ch.show_price = 1 AND ci.unit_factor IS NOT NULL
            THEN ROUND(ci.rate * ci.unit_factor, 2) END AS rate_per_centre_unit
FROM center_items ci
JOIN items i            ON i.id = ci.item_id
JOIN center_channels ch ON ch.center_id = ci.center_id AND ch.channel = ci.channel
WHERE ci.center_id = :center AND ci.channel = :channel AND ci.is_selected = 0
  AND i.is_active = 1
  AND ci.item_id NOT IN (:item_ids_on_this_collection)   -- the lines on screen now
  AND (CASE WHEN :tab = 'PLASTIC' THEN i.material_type = 'PLASTIC'
            ELSE i.material_type <> 'PLASTIC' END)
  AND (:q IS NULL OR i.name LIKE '%' || :q || '%' OR ci.local_name LIKE '%' || :q || '%')
ORDER BY i.name;
```

- A material picked here becomes a line of **this collection only**, added under the lines already there. Do **not** write `center_items` and do **not** queue `PUT /item-config`: the centre's list stays as it is.
- It behaves like any other line: its alias, its centre unit, its photos, and its rate. Where `rate` is null while prices are shown (the centre has no price for it), the line has no amount: send `rate` and `amount` as null, exactly as for a ticked material without a price today.

**4c. Removing a material.** Each line has a remove action. It takes the line off this collection only (its typed figures and photos go with it); the centre's list is not changed. A removed ticked material can be put back from "Add another material" for this collection: for that, also offer the ticked materials that are not on the collection now.

```sql
-- "Add another material", the full list: everything active that is not on the collection now
SELECT i.id, i.name AS standard_name, COALESCE(ci.local_name, i.name) AS main_name,
       ci.local_name IS NOT NULL AS show_standard_name,
       i.unit_code, i.unit_name, ci.unit_name AS centre_unit, ci.unit_factor,
       i.colour, i.image_url, i.material_type, ci.is_selected,
       CASE WHEN ch.show_price = 1 THEN ci.rate END AS rate,
       CASE WHEN ch.show_price = 1 AND ci.unit_factor IS NOT NULL
            THEN ROUND(ci.rate * ci.unit_factor, 2) END AS rate_per_centre_unit
FROM center_items ci
JOIN items i            ON i.id = ci.item_id
JOIN center_channels ch ON ch.center_id = ci.center_id AND ch.channel = ci.channel
WHERE ci.center_id = :center AND ci.channel = :channel
  AND i.is_active = 1
  AND ci.item_id NOT IN (:item_ids_on_this_collection)
  AND (CASE WHEN :tab = 'PLASTIC' THEN i.material_type = 'PLASTIC'
            ELSE i.material_type <> 'PLASTIC' END)
  AND (:q IS NULL OR i.name LIKE '%' || :q || '%' OR ci.local_name LIKE '%' || :q || '%')
ORDER BY ci.is_selected DESC, i.name;                    -- the centre's own first
```

Use this one query for the picker; 4b's is the same list without the removed ticked ones.

**4d. What is saved.** A line with no declared weight is left out: only lines with `collectedQty` greater than 0 are written and sent. Next is enabled once at least one line has a declared weight (and no line is over the weight gap, section 3). Saving a draft and Submit write the lines as before:

```sql
DELETE FROM collection_items WHERE collection_id = :id;
INSERT INTO collection_items (id, collection_id, item_id, qty, verified_qty, rate, amount,
  photo_urls, sort_order, unit_name, unit_factor, unit_qty, unit_verified_qty)
VALUES (:id, :collection_id, :item_id,
  ROUND(:count * :factor, 3),            -- qty in the item's own unit (:factor is 1 without a centre unit)
  ROUND(:verified_count * :factor, 3),   -- verified_qty in the item's own unit
  :rate,                                 -- per the item's own unit; null when hidden or not set
  ROUND(ROUND(:verified_count * :factor, 3) * :rate, 2),   -- null when :rate is null
  :photo_urls, :sort_order,
  :unit_name, :unit_factor, :unit_qty, :unit_verified_qty);   -- all four null for a line in the item's own unit
                                                              -- per line
```

**4e. Opening a draft or a rejected collection again.** Show the lines it has, whatever the centre's list says now, with the same names and units:

```sql
SELECT li.item_id, li.qty, li.verified_qty, li.rate, li.amount, li.photo_urls, li.sort_order,
       li.unit_name AS line_unit_name, li.unit_factor AS line_unit_factor,
       li.unit_qty, li.unit_verified_qty,
       i.name AS standard_name, COALESCE(ci.local_name, i.name) AS main_name,
       ci.local_name IS NOT NULL AS show_standard_name,
       i.unit_code, i.unit_name, ci.unit_name AS centre_unit, ci.unit_factor AS centre_unit_factor,
       i.colour, i.image_url, i.material_type
FROM collection_items li
JOIN items i ON i.id = li.item_id
LEFT JOIN center_items ci
       ON ci.center_id = :center AND ci.channel = :channel AND ci.item_id = li.item_id
WHERE li.collection_id = :id
ORDER BY li.sort_order;
```

**4f. Configure Material List does not change.** It is its own screen, opened as it is today; it was never a step of New collection. Its queries and `PUT /item-config` are unchanged. It decides which materials the items step opens with, and their order.

```sql
-- Configure Material List, one tab
SELECT i.id, COALESCE(ci.local_name, i.name) AS main_name, i.name AS standard_name,
       ci.local_name IS NOT NULL AS show_standard_name, i.colour, ci.is_selected, ci.sort_order
FROM center_items ci JOIN items i ON i.id = ci.item_id
WHERE ci.center_id = :center AND ci.channel = :channel
  AND i.is_active = 1
  AND (CASE WHEN :tab = 'PLASTIC' THEN i.material_type = 'PLASTIC'
            ELSE i.material_type <> 'PLASTIC' END)
ORDER BY ci.is_selected DESC, ci.sort_order;

-- Save the tab: every row of it, in the order shown
UPDATE center_items SET is_selected = :sel, sort_order = :pos, sync_state = 'pending'
WHERE center_id = :center AND channel = :channel AND item_id = :item_id;   -- per item
-- outbox: PUT /item-config with centerId, collectionChannel, tab and items (the rows shown)
```

**The server needs nothing for this.** A collection may carry any material of the list: the server checks each line's item exists, appears once, has its photos where photos are required, and that `amount = round(verifiedQty × rate, 2)` when a rate is sent. It does not check the centre's ticked list. Offering only active materials (`items.is_active = 1`) is the phone's job, as before.

### 5. Validation rules: what changed

| Field | Rule now |
| --- | --- |
| `givenByName` (Door to door) | Required when `center_channels.giver_name_required` is 1 for the signed-in agent. When 0 and left empty, the phone sends `Driver <agent no>-<count>` from the slip number. Up to 255 characters, as before. |
| `lines[].photoUrls`, `handoverPhotoUrls` (Ramp) | At least one unless `center_channels.photos_required` is 0 for the signed-in agent. |
| `lines[].collectedQty`, `lines[].verifiedQty` | Where the type's `weight_gap_percent` is set: \|collectedQty − verifiedQty\| ÷ collectedQty × 100 (to one decimal) must not be more than it. The phone stops the save; the server only flags. |
| `lines[].itemId` | Any active material (`items.is_active = 1`), each at most once; the phone no longer limits it to the materials ticked in the centre's list. |

### 6. Not in this entry

Each photo's time and location: they have their own entry of the same date, "Photos: when and where each was taken, and the "Photo away" flag". Send its new fields on `POST /uploads/batch` only once the server release it names is out: a server before it refuses fields it does not know.

## 23 Dec 2026 — Photos: when and where each was taken, and the "Photo away" flag

Comes with the next server release (not live on 23 Dec). From the client's notes: the office wants to know that a collection's photos were taken at the centre, and not added from somewhere else. So the phone now records the time and the location **at the moment the camera takes a photo**, and sends them when it asks for the photo's upload link. The server measures how far each collection photo was taken from the centre. A collection with a photo taken too far away is still saved, and is flagged "Photo away" for the supervisor and the office.

**Order of release.** The server must be released first. A server from before this change refuses the two new fields on `POST /uploads/batch` (400, `UNRECOGNIZED_KEYS`), and then no photo uploads. Put this in an app build that goes out after the server release is confirmed. Today's app keeps working without any of it: its photos simply arrive with no time and no location, and are never flagged.

| What | Where | Default |
| --- | --- | --- |
| When the photo was taken | `photos.captured_at` (phone only), sent as `photos[].capturedAt` | `null`: not known |
| Where it was taken | `photos.gps_lat`, `photos.gps_lng`, `photos.gps_accuracy_m` (phone only), sent as `photos[].gps` | `null`: no fix |
| A photo of this collection was taken further from the centre than the office allows | `collections.photo_away` (from the server) | 0 |

The distance allowed is set by the office per centre and stays on the server: the phone has no setting to read and nothing to work out. No new endpoint.

### 1. Once: add the columns

```sql
ALTER TABLE photos ADD COLUMN captured_at TEXT;        -- when the camera took it, ISO 8601 UTC; null = not known
ALTER TABLE photos ADD COLUMN gps_lat REAL;            -- where it was taken; null = no fix
ALTER TABLE photos ADD COLUMN gps_lng REAL;
ALTER TABLE photos ADD COLUMN gps_accuracy_m REAL;     -- the fix's accuracy in metres; null = not known
ALTER TABLE collections ADD COLUMN photo_away INTEGER NOT NULL DEFAULT 0;  -- 1 = a photo taken away from the centre
```

No Scope reset is needed: collections already on the phone have no photo away (0 is right for them), and photos already in the queue upload with no time and no location.

On a fresh install the `photos` table is created with the new columns:

```sql
CREATE TABLE photos (
  id TEXT PRIMARY KEY,                  -- uuid made on the phone
  -- owner_table + owner_id point at one row in one of several tables, so they
  -- cannot be a REFERENCES clause. Delete a row's photos when you delete the row.
  owner_table TEXT NOT NULL,            -- collections | collection_items | expenses | tasks | requests | transfers | ragpickers | mrf_people
  owner_id TEXT NOT NULL,
  field TEXT,                           -- which photo slot on the owner, e.g. handover; transfers: vehicle | weighbridge
  purpose TEXT NOT NULL,                -- the /uploads purpose: COLLECTION_LINE, COLLECTION_HANDOVER, …
  content_type TEXT NOT NULL,           -- image/jpeg | image/png
  local_path TEXT,
  remote_url TEXT UNIQUE,               -- the fileUrl, set once uploaded
  status TEXT NOT NULL,                 -- local | uploading | uploaded | failed
  size_bytes INTEGER,
  created_at TEXT NOT NULL,
  uploaded_at TEXT,
  captured_at TEXT,                     -- when the camera took it, ISO 8601 UTC; null = not known (23 Dec 2026)
  gps_lat REAL, gps_lng REAL,           -- where it was taken; null = no fix (23 Dec 2026)
  gps_accuracy_m REAL                   -- the fix's accuracy in metres; null = not known (23 Dec 2026)
);
```

and the `collections` table gains the line `photo_away INTEGER NOT NULL DEFAULT 0` after `weight_gap`.

### 2. Taking a photo: keep the time and the place

Do this for every photo the app takes with the camera, whatever it is for. The server uses the location of collection photos (`COLLECTION_LINE`, `COLLECTION_HANDOVER`) and only keeps it for the others.

- **Time:** the phone's clock when the shutter fires, as ISO 8601 in UTC with a `Z` (`2026-12-23T05:10:00.000Z`).
- **Place:** the location at that moment, with its accuracy in metres. Use a fix the phone already has if it is less than 2 minutes old; otherwise ask for one and wait a few seconds at most. **Never hold up the camera for it.** With no fix, save the photo with the three location columns null: a photo without a location is accepted and is never flagged.
- The time and place are those of the **capture**. Never fill them in later (at upload, at Submit, or when the app next has a fix somewhere else).
- If a photo is ever chosen from the gallery and not taken with the camera, leave all four columns null.

```sql
-- Taken: keep the file, record it, with when and where
INSERT INTO photos (id, owner_table, owner_id, field, purpose, content_type, local_path,
                    status, size_bytes, created_at, captured_at, gps_lat, gps_lng, gps_accuracy_m)
VALUES (:photo_id, 'collection_items', :line_id, 'item', 'COLLECTION_LINE', 'image/jpeg',
        :path, 'local', :size, :now, :now, :lat, :lng, :accuracy_m);   -- :lat, :lng, :accuracy_m null without a fix

-- A fix asked for at the shutter that arrives a few seconds later: fill it in, only while nothing was sent
UPDATE photos SET gps_lat = :lat, gps_lng = :lng, gps_accuracy_m = :accuracy_m
WHERE id = :photo_id AND status = 'local' AND gps_lat IS NULL;
```

### 3. Uploading: send them with the request for the link

`POST /uploads/batch` takes two new optional keys on each photo. The whole uploader, with the new columns:

```sql
-- Uploader: up to 20 waiting photos for one POST /uploads/batch
SELECT id, purpose, content_type, size_bytes, captured_at, gps_lat, gps_lng, gps_accuracy_m FROM photos
WHERE status IN ('local', 'failed') ORDER BY created_at LIMIT 20;
UPDATE photos SET status = 'uploading' WHERE id IN (:ids);

-- After each PUT of the bytes succeeds
UPDATE photos SET status = 'uploaded', remote_url = :file_url, uploaded_at = :now WHERE id = :id;
-- A PUT that failed, or an upload URL that expired: back in the queue
UPDATE photos SET status = 'failed' WHERE id = :id;
```

The body:

```json
{
  "photos": [
    {
      "purpose": "COLLECTION_LINE",
      "contentType": "image/jpeg",
      "sizeBytes": 412345,
      "capturedAt": "2026-12-23T05:10:00.000Z",
      "gps": { "lat": 21.1704, "lng": 72.8301, "accuracyM": 12.5 }
    },
    {
      "purpose": "COLLECTION_HANDOVER",
      "contentType": "image/jpeg",
      "sizeBytes": 398112,
      "capturedAt": "2026-12-23T05:12:30.000Z",
      "gps": null
    }
  ]
}
```

| Field | Required | Rule | Notes |
| --- | --- | --- | --- |
| `photos[].capturedAt` | No | ISO 8601 date and time in UTC, ending in `Z` | `photos.captured_at`. `null` or left out when not known. |
| `photos[].gps` | No | Object (fields below), or `null` | `null` or left out when `photos.gps_lat` is null. No other keys inside it. |
| `photos[].gps.lat` | Yes | Number; -90 to 90 | `photos.gps_lat` |
| `photos[].gps.lng` | Yes | Number; -180 to 180 | `photos.gps_lng` |
| `photos[].gps.accuracyM` | No | Number; 0 to 100,000 | `photos.gps_accuracy_m`, in metres. `null` or left out when not known. |

- A photo asked for again (its upload failed, or the link expired) sends the same time and place again: they are on its row.
- The answer is unchanged (`uploadUrl`, `fileUrl`, `expiresAt`, `maxBytes`), and so is everything after it: the PUT of the bytes, and the collection carrying each `fileUrl`. Nothing new is sent on Submit.
- `POST /uploads` (one photo, which the app does not use) takes the same two keys at the top level.

### 4. What the server does with them

Nothing for the phone to do here; this is so the flag makes sense. When a collection is submitted, the server measures each of its photos from the centre's location. Where the office has set a distance for the centre (for example 200 m), a photo taken further away than that, after allowing for the fix's own accuracy, marks the collection: `photo_away = 1`. The collection is **never refused** for it. A photo with no location is never counted as away. A resubmit is measured again.

### 5. Every `/bootstrap`: store the flag

`collections` rows carry `photo_away` (0 or 1). The whole `collections` upsert in Step 4 of the sync, with the new column:

```sql
INSERT INTO collections (id, center_id, agent_id, agent_name, channel, status, slip_number,
  reference_number, collected_at, vehicle_id, mrf_person_id, ragpicker_id, given_by_name,
  handed_over_by, paid_by, paid_at, print_count, takes_payment, total_amount, handover_photo_urls,
  rejection_reason, rejection_remarks, verified_by_name, verified_at, weight_gap, photo_away,
  updated_at, sync_state)
VALUES (:id, :center_id, :agent_id, :agent_name, :channel, :status, :slip_number,
  :reference_number, :collected_at, :vehicle_id, :mrf_person_id, :ragpicker_id, :given_by_name,
  :handed_over_by, :paid_by, :paid_at, :print_count, :takes_payment, :total_amount, :handover_photo_urls,
  :rejection_reason, :rejection_remarks, :verified_by_name, :verified_at, :weight_gap, :photo_away,
  :updated_at, 'synced')
ON CONFLICT (id) DO UPDATE SET
  center_id = excluded.center_id, agent_id = excluded.agent_id, agent_name = excluded.agent_name,
  channel = excluded.channel, status = excluded.status, slip_number = excluded.slip_number,
  reference_number = excluded.reference_number, collected_at = excluded.collected_at,
  vehicle_id = excluded.vehicle_id, mrf_person_id = excluded.mrf_person_id,
  ragpicker_id = excluded.ragpicker_id, given_by_name = excluded.given_by_name,
  handed_over_by = excluded.handed_over_by, paid_by = excluded.paid_by,
  paid_at = excluded.paid_at,
  print_count = MAX(collections.print_count, excluded.print_count),
  takes_payment = excluded.takes_payment, total_amount = excluded.total_amount,
  handover_photo_urls = excluded.handover_photo_urls, rejection_reason = excluded.rejection_reason,
  rejection_remarks = excluded.rejection_remarks, verified_by_name = excluded.verified_by_name,
  verified_at = excluded.verified_at, weight_gap = excluded.weight_gap,
  photo_away = excluded.photo_away,                    -- new
  updated_at = excluded.updated_at, sync_state = 'synced'
WHERE collections.sync_state = 'synced';
```

A collection the phone has just submitted keeps `photo_away = 0` until the next sync brings the server's row.

### 6. Supervisor, SUP-M02: show the flag, and leave it out of Select all

Show a "Photo away" flag on a pending collection's card and on its detail when `photo_away = 1`, in the same place and style as the "Weight gap" flag (a collection can have both). It is for the supervisor: the agent's own lists do not show it. The supervisor opens the collection, looks at the photos, and approves or rejects as usual; nothing is blocked.

Figma: the frame “Changed · SUP-M02 Pending Verification” in the row “Name and photos per agent, New collection in two steps, the weight gap stop, Photo away (client notes 23 Dec 2026)” at the bottom of the page “Design - Fixed-point update (Nov 2026)” (card 4).

**Select all** now leaves out a collection with either flag. One with a flag may still be ticked by hand after opening it.

```sql
-- The pending list, with the flags for the card ("Weight gap", "Photo away")
SELECT c.*, ce.name AS center_name FROM collections c JOIN centers ce ON ce.id = c.center_id
WHERE c.center_id IN (SELECT center_id FROM my_centers) AND c.status = 'SUBMITTED'
  AND (:center IS NULL OR c.center_id = :center) AND (:channel IS NULL OR c.channel = :channel)
ORDER BY c.collected_at;

-- Select all: the ids it ticks
SELECT c.id FROM collections c
WHERE c.center_id IN (SELECT center_id FROM my_centers) AND c.status = 'SUBMITTED'
  AND (:center IS NULL OR c.center_id = :center) AND (:channel IS NULL OR c.channel = :channel)
  AND c.weight_gap = 0 AND c.photo_away = 0;
```

### 7. Unchanged

The Scope reset (it already deletes uploaded photos), the outbox, the order of sending, how a photo is shown and cleaned up, the collection's own `gps` at Submit, and every other table and endpoint.

## 23 Dec 2026 — Ragpickers and MRF people: the mobile is optional, and an alternative number with whose it is

Comes with the next server release (not live on 23 Dec). From the client: many ragpickers have no phone of their own and are reached on a relative's. So a ragpicker's mobile number is no longer required, and a ragpicker or an MRF person can have a second number, the **alternative number**, kept together with **whose number** it is (son, wife, a neighbour).

**Order of release.** The server must be released first. A server from before this change still requires `phone` on `PUT /ragpickers/{id}` and `PUT /mrf-people/{id}` (it answers 400 without one) and silently drops the two new fields. Put this in an app build that goes out after the server release is confirmed. Today's app keeps working: it always sends a mobile and never sends the new fields. **One thing to check in today's app:** once the server is released, the office can add a ragpicker with no mobile from the panel, and that row arrives with `phone` null. The lists, the Ramp picker and the slip must show nothing in its place and must not fail.

**Screens.** Figma page “Design - Fixed-point update (Nov 2026)”, the row “Ragpickers and MRF people: mobile optional, and an alternative number with whose it is (client feedback 3 Dec 2026)” at the bottom of the page: the frames “Changed · SUP-M09 Add New Ragpicker”, “Changed · SUP-M09 Edit Ragpicker Information”, “Changed · SUP-M08 Add New MRF” and “Changed · SUP-M09 Ragpicker Information”. Each has a red note saying what changed; the original frames are untouched.

| What | Where | Default |
| --- | --- | --- |
| A ragpicker's mobile | `ragpickers.phone` | May be `null`: they have none |
| An MRF labourer's mobile | `mrf_people.phone` where `role = 'LABOUR'` | May be `null` |
| The MRF supervisor's mobile | `mrf_people.phone` where `role = 'SUPERVISOR'` | Still required |
| The alternative number | `ragpickers.alt_phone`, `mrf_people.alt_phone` | `null`: none |
| Whose number it is | `ragpickers.alt_phone_relation`, `mrf_people.alt_phone_relation` | `null`: none. Set exactly when `alt_phone` is |

`alt_phone` has the same form as the person's own `phone`: a ragpicker's is the 10 digits (`9876500011`), an MRF person's has `+91` (`+919876500011`).

`alt_phone_relation` is one of these codes. Show the words, send and store the code:

| Code | Show |
| --- | --- |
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

### 1. Once, on upgrade

```sql
ALTER TABLE ragpickers ADD COLUMN alt_phone TEXT;            -- a second number to reach them on; null = none
ALTER TABLE ragpickers ADD COLUMN alt_phone_relation TEXT;   -- whose it is: WIFE | HUSBAND | SON | DAUGHTER | FATHER | MOTHER | BROTHER | SISTER | RELATIVE | FRIEND | OTHER
ALTER TABLE mrf_people ADD COLUMN alt_phone TEXT;            -- a second number to reach them on; null = none
ALTER TABLE mrf_people ADD COLUMN alt_phone_relation TEXT;   -- whose it is, the same codes
```

`phone` is already a column that can be null in both tables, so nothing changes there.

### 2. Every `/bootstrap`: store the two new columns

The `ragpickers` and `mrf_people` rows carry `alt_phone` and `alt_phone_relation` (both `null`, or both set), and `phone` may be `null`. The whole Step 3 statements for the two tables:

```sql
DELETE FROM mrf_people WHERE sync_state = 'synced';
INSERT OR IGNORE INTO mrf_people (id, number, center_id, name, phone, alt_phone, alt_phone_relation,
  id_number, photo_url, zone_id, is_active, role)
VALUES (:id, :number, :center_id, :name, :phone, :alt_phone, :alt_phone_relation,
  :id_number, :photo_url, :zone_id, :is_active, :role);                                -- per row

DELETE FROM ragpickers WHERE sync_state = 'synced';
INSERT OR IGNORE INTO ragpickers (id, number, center_id, name, phone, alt_phone, alt_phone_relation,
  id_number, photo_url, zone_id, is_active)
VALUES (:id, :number, :center_id, :name, :phone, :alt_phone, :alt_phone_relation,
  :id_number, :photo_url, :zone_id, :is_active);                                       -- per row
```

A row as it arrives:

```json
{"id": "f58554b7…", "number": "AAN-RPK-0002", "center_id": "15c937a9…", "name": "Ramesh Kumar",
 "phone": null, "alt_phone": "9876500011", "alt_phone_relation": "SON",
 "id_number": "XXXX-XXXX-9012", "photo_url": null, "zone_id": null, "is_active": 1}
```

### 3. The forms

These screens change: Add and Edit ragpicker (the agent's and the supervisor's ragpicker directory, and "Add New Ramp Person" opened from Ramp step 1), and Add and Edit MRF person (the supervisor's MRF people list).

- **Mobile number.** On the ragpicker form it is no longer required: drop the `*` and let the agent save with it empty. On the MRF form it is optional while the role is Labour and required while the role is Supervisor. When filled it follows the same rule as today: 10 digits starting 6 to 9.
- **Alternative number** (new, optional), under the mobile: the same 10-digit rule.
- **Whose number** (new), beside or under it: a picker with the eleven choices above. It is required as soon as the alternative number has something in it, and cleared and disabled when the alternative number is empty.

Check before saving, so nothing goes into the outbox that the server will refuse:

| Check | Message to show |
| --- | --- |
| The alternative number is filled and whose number is not chosen | "Say whose the alternative number is (son, wife…)." under Whose number |
| The alternative number has the same last 10 digits as the mobile | "The alternative number is the same as their mobile. Enter a different one." under Alternative number |
| MRF form, role Supervisor, mobile empty | "The MRF supervisor needs a mobile number." under Mobile number |

Saving on the phone. A new ragpicker:

```sql
INSERT INTO ragpickers (id, number, center_id, name, phone, alt_phone, alt_phone_relation,
  id_number, photo_url, zone_id, is_active, sync_state)
VALUES (:id, NULL, :center, :name,
  :phone,               -- null when left empty
  :alt_phone,           -- null when left empty
  :alt_phone_relation,  -- null when alt_phone is null
  :id_number, :photo_url, NULL, 1, 'pending');
-- outbox: PUT /ragpickers/{id}
```

An edited ragpicker:

```sql
UPDATE ragpickers
SET name = :name, phone = :phone, alt_phone = :alt_phone, alt_phone_relation = :alt_phone_relation,
    id_number = :id_number, photo_url = :photo_url, sync_state = 'pending'
WHERE id = :id;
-- outbox: PATCH /ragpickers/{id}
```

A new MRF person:

```sql
INSERT INTO mrf_people (id, number, center_id, name, phone, alt_phone, alt_phone_relation,
  id_number, photo_url, zone_id, is_active, role, sync_state)
VALUES (:id, NULL, :center, :name,
  :phone,               -- null when left empty (never for a SUPERVISOR)
  :alt_phone, :alt_phone_relation,
  :id_number, :photo_url, NULL, 1, :role, 'pending');
-- outbox: PUT /mrf-people/{id}
```

An edited MRF person:

```sql
UPDATE mrf_people
SET name = :name, phone = :phone, alt_phone = :alt_phone, alt_phone_relation = :alt_phone_relation,
    id_number = :id_number, photo_url = :photo_url, role = :role, sync_state = 'pending'
WHERE id = :id;
-- outbox: PATCH /mrf-people/{id}
```

### 4. What to send

Three keys on `PUT` and `PATCH /ragpickers/{id}` and `PUT` and `PATCH /mrf-people/{id}`: `phone` (now optional), `altPhone` and `altPhoneRelation` (new, optional). Send a number as typed, 10 digits; `+91` in front is also accepted.

**Keeping and removing a number.** On these endpoints, as on every other, a key left out or sent as `null` means "not sent": the server keeps what it has. To take a number off, send it as **an empty string**. This is the only place in the app where an empty string means "remove", and it applies only to `phone` and `altPhone`.

| The agent did this | Send |
| --- | --- |
| Left the mobile empty on a new person | Leave `phone` out |
| Typed or changed the mobile | `"phone": "9876504321"` |
| Cleared a mobile that was saved | `"phone": ""` |
| Typed or changed the alternative number | `"altPhone": "9876500011"` and `"altPhoneRelation": "SON"` together |
| Changed only whose number it is | `"altPhoneRelation": "BROTHER"` |
| Cleared an alternative number that was saved | `"altPhone": ""` (the server removes whose number it is as well; do not send `altPhoneRelation`) |
| Did not touch a number on an edit | Leave its key out |

Add a ragpicker who has no phone and is reached on their wife's:

```json
PUT /ragpickers/{id}
{
  "centerId": "15c937a9-…",
  "name": "Umesh Yadav",
  "altPhone": "9700000209",
  "altPhoneRelation": "WIFE"
}
```

Every field:

```json
PUT /ragpickers/{id}
{
  "centerId": "15c937a9-…",
  "name": "Ramesh Kumar",
  "phone": "9700000009",
  "altPhone": "9700000109",
  "altPhoneRelation": "SON",
  "idNumber": "XXXX-XXXX-9012",
  "photoUrl": "https://…/ragpickers/3f2a9c1e-photo.jpg"
}
```

Take the mobile off someone on an edit, and the alternative number off someone else:

```json
PATCH /ragpickers/{id}
{ "phone": "" }

PATCH /ragpickers/{id}
{ "altPhone": "" }
```

`PUT` and `PATCH /mrf-people/{id}` take the same three keys in the same way, beside `role`.

### 5. The answer

The answer is the whole person, with `phone`, `altPhone` and `altPhoneRelation` (each `null` when empty). Write it over the row, as today, with the two new columns:

```sql
UPDATE ragpickers
SET number = :number, name = :name, phone = :phone, alt_phone = :alt_phone,
    alt_phone_relation = :alt_phone_relation, id_number = :id_number, photo_url = :photo_url,
    is_active = :is_active, sync_state = 'synced'
WHERE id = :id
  AND NOT EXISTS (SELECT 1 FROM outbox WHERE entity = 'ragpickers' AND entity_id = :id);

UPDATE mrf_people
SET number = :number, name = :name, phone = :phone, alt_phone = :alt_phone,
    alt_phone_relation = :alt_phone_relation, id_number = :id_number, photo_url = :photo_url,
    is_active = :is_active, role = :role, sync_state = 'synced'
WHERE id = :id
  AND NOT EXISTS (SELECT 1 FROM outbox WHERE entity = 'mrf_people' AND entity_id = :id);
```

```json
{
  "data": {
    "id": "f58554b7-…", "number": "AAN-RPK-0002", "centerId": "15c937a9-…", "name": "Ramesh Kumar",
    "phone": null, "altPhone": "9700000109", "altPhoneRelation": "SON",
    "idNumber": "XXXX-XXXX-9012", "photoUrl": null, "isActive": true
  },
  "meta": { "dataVersion": 412 }
}
```

The server may refuse a write with these. Each names the field in `details[0].field`; show `error.message` under that field, and treat the outbox item like any other refused write.

| Answer | Field | When |
| --- | --- | --- |
| `422 RELATION_NEEDED` | `altPhoneRelation` | An alternative number without whose it is |
| `422 NUMBER_NEEDED` | `altPhone` | Whose number it is without the number |
| `422 SAME_AS_MOBILE` | `altPhone`, or `phone` when only the mobile was sent | The alternative number is the person's own mobile |
| `422 PHONE_NEEDED` | `phone` | MRF only: a supervisor added without a mobile, a labourer without one made the supervisor, or the supervisor's mobile removed |

### 6. Showing a person, and search

- Where a person's mobile is shown or printed (the directory, the person's details, the Ramp picker, the MRF pickers, the slip), show nothing when `phone` is null. No "null", no dash of zeros.
- Under the mobile, show the alternative number with whose it is: "Son: 98765 00011". When there is no mobile, it is the only number shown.
- Search finds a person by either number.

The ragpicker directory, the whole query:

```sql
SELECT * FROM ragpickers
WHERE center_id = :center AND is_active = :active_tab          -- 1 Active, 0 Deactivated
  AND (:q IS NULL OR name LIKE '%' || :q || '%' OR phone LIKE '%' || :q || '%'
       OR alt_phone LIKE '%' || :q || '%')
ORDER BY name;
```

Ramp step 1, pick a ragpicker, the whole query:

```sql
SELECT r.id, r.name, r.phone, r.alt_phone, r.alt_phone_relation, r.photo_url
FROM ragpickers r
WHERE r.center_id = :center AND r.is_active = 1
  AND (:q IS NULL OR r.name LIKE '%' || :q || '%' OR r.phone LIKE '%' || :q || '%'
       OR r.alt_phone LIKE '%' || :q || '%')
  AND (r.zone_id IS NULL
       OR NOT EXISTS (SELECT 1 FROM my_assignments a
                      WHERE a.center_id = :center AND a.channel = 'RAMP' AND a.zone_ids <> '[]')
       OR r.zone_id IN (SELECT j.value FROM my_assignments a, json_each(a.zone_ids) j
                        WHERE a.center_id = :center AND a.channel = 'RAMP'))
ORDER BY r.name;
```

The MRF person list reads `SELECT *`, so it already has the two columns:

```sql
SELECT * FROM mrf_people
WHERE center_id = :center AND is_active = :active_tab
ORDER BY CASE role WHEN 'SUPERVISOR' THEN 0 ELSE 1 END, name;
```

### 7. Validation rules: what changed

| Endpoint | Field | Rule now |
| --- | --- | --- |
| `PUT /ragpickers/{id}` | `phone` | Optional. 10 digits starting 6 to 9 when sent. Left out or `null`: none on a new person |
| `PATCH /ragpickers/{id}` | `phone` | Left out or `null` keeps it; `""` removes it |
| `PUT /mrf-people/{id}` | `phone` | Required when `role` is `SUPERVISOR`; optional for `LABOUR` |
| `PATCH /mrf-people/{id}` | `phone` | Left out or `null` keeps it; `""` removes it, never for the supervisor; needed in the same edit that makes someone without one the supervisor |
| All four | `altPhone` | Optional. 10 digits starting 6 to 9. Not the same last 10 digits as `phone`. Left out or `null` keeps it; `""` removes it and `altPhoneRelation` |
| All four | `altPhoneRelation` | One of `WIFE`, `HUSBAND`, `SON`, `DAUGHTER`, `FATHER`, `MOTHER`, `BROTHER`, `SISTER`, `RELATIVE`, `FRIEND`, `OTHER`. Sent with `altPhone`; after the write both are set or both are empty |

### 8. Unchanged

A person's name, ID number, photo and zone; switching someone off and on; the reference numbers (`AAN-RPK-0001`, `AAN-MRF-0001`); one active MRF supervisor per centre; what a collection stores about its giver; every other table and endpoint. D2D vehicles have no alternative number.

## 24 Dec 2026 — External labour: a second list in the Ragpicker Directory, kept for record only

Comes with the next server release (not live on 24 Dec). From the client: a centre also hires **outside workers**, usually through a contractor, and wants them on record: who they are, how to reach them, who supplied them. They are called **external labour**. They are **not ragpickers**: they give no material, so they are never the giver of a collection, they have no zone, and nothing is paid to them through the app. The agent and the supervisor both keep the list, exactly as both keep the ragpickers.

**Order of release.** The server must be released first. A server from before this change sends no `external_labour` table and answers `404` to every `/external-labour` call, so a write would sit in the outbox. Put this in an app build that goes out after the server release is confirmed. Today's app needs no change: it ignores a table it does not know, and external labour never appear in its `ragpickers` table.

**Screens.** Figma page “Design - Fixed-point update (Nov 2026)”, the row “External labour: a second list in the Ragpicker Directory, for record only (24 Dec 2026)” at the bottom of the page: the frames “Changed · SUP-M09 Ragpicker Directory”, “New · External Labour list”, “New · Add External Labour”, “New · Edit External Labour” and “New · External Labour Information”. Each has a red note saying what changed or what it was built from; the original frames are untouched. The agent's ragpicker directory changes the same way as the supervisor's.

| What | Where | Note |
| --- | --- | --- |
| The list | The new table `external_labour`, from `/bootstrap` | Everyone at the user's centres, switched-off people too |
| Reference number | `external_labour.number` | `AAN-EXL-0001`, given by the server; `null` until it answers |
| Who supplied them | `external_labour.contractor` | Free text up to 120 characters; `null`: not given |
| Their mobile | `external_labour.phone` | Optional. 10 digits (`9876500031`), or `null` |
| A second number and whose it is | `external_labour.alt_phone`, `external_labour.alt_phone_relation` | Both `null`, or both set. The same eleven choices as a ragpicker's |
| Zone | None | There is no `zone_id` on this table |
| Menu | The Ragpicker Directory entry (module key `RAGPICKERS`) | No new module key |

`alt_phone_relation` is one of these codes. Show the words, send and store the code:

| Code | Show |
| --- | --- |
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

### 1. Once, on upgrade

```sql
CREATE TABLE external_labour (
  id TEXT PRIMARY KEY,                  -- uuid made on the phone when the form opens
  number TEXT,                          -- AAN-EXL-0001, from the server; null until it answers
  center_id TEXT NOT NULL REFERENCES centers (id),
  name TEXT NOT NULL,
  phone TEXT,                           -- 10 digits; null = none
  alt_phone TEXT,                       -- a second number to reach them on; null = none
  alt_phone_relation TEXT,              -- whose it is: WIFE | HUSBAND | SON | DAUGHTER | FATHER | MOTHER | BROTHER | SISTER | RELATIVE | FRIEND | OTHER
  id_number TEXT,                       -- Aadhaar or Voter ID; null = none
  photo_url TEXT,
  contractor TEXT,                      -- who supplied them (a contractor or agency); null = not given
  is_active INTEGER NOT NULL,           -- 1 Active, 0 Deactivated
  sync_state TEXT NOT NULL DEFAULT 'synced'
);
CREATE INDEX ix_external_labour_center ON external_labour (center_id, is_active, name);
```

`photos.owner_table` takes one more value, `external_labour` (the column is plain text, so nothing to alter). `outbox.entity` likewise.

### 2. Every `/bootstrap`: the new reference table

`tables.external_labour` arrives as `{"replace": [rows]}` like the other reference tables, only when something in the reference set changed. Handle it in Step 3, as `ragpickers`: rows the phone changed and has not sent (`sync_state = 'pending'`) survive.

```sql
DELETE FROM external_labour WHERE sync_state = 'synced';
INSERT OR IGNORE INTO external_labour (id, number, center_id, name, phone, alt_phone, alt_phone_relation,
  id_number, photo_url, contractor, is_active)
VALUES (:id, :number, :center_id, :name, :phone, :alt_phone, :alt_phone_relation,
  :id_number, :photo_url, :contractor, :is_active);                                    -- per row
```

A row as it arrives:

```json
{"id": "8b1f6c2e…", "number": "AAN-EXL-0001", "center_id": "15c937a9…", "name": "Mahesh Parmar",
 "phone": "9700000031", "alt_phone": "9700000131", "alt_phone_relation": "BROTHER",
 "id_number": "XXXX-XXXX-4410", "photo_url": null, "is_active": 1,
 "contractor": "Shree Labour Suppliers"}
```

Wherever the app empties `ragpickers` (the scope reset, and a different person signing in), empty this table in the same transaction:

```sql
DELETE FROM external_labour;
```

### 3. The directory: two lists

The Ragpicker Directory opens as today, with two chips at the top: **Ragpickers** (chosen at first: the screen exactly as it is now) and **External labour**. Under External labour the screen is the same shape: the Active and Deactivated tabs, the search box, the list, the add button ("Add External Labour"). A row is a ragpicker's row (the name, the mobile, the alternative number in small text under it), with one more small line when there is a contractor: "Contractor: Shree Labour Suppliers".

The list, the whole query:

```sql
SELECT * FROM external_labour
WHERE center_id = :center AND is_active = :active_tab          -- 1 Active, 0 Deactivated
  AND (:q IS NULL OR name LIKE '%' || :q || '%' OR number LIKE '%' || :q || '%'
       OR phone LIKE '%' || :q || '%' OR alt_phone LIKE '%' || :q || '%'
       OR contractor LIKE '%' || :q || '%')
ORDER BY name;
```

One person (External Labour Information: photo, name, number, mobile, alternative number with whose it is, ID, contractor, Active or Deactivated, with Edit and Deactivate or Activate):

```sql
SELECT * FROM external_labour WHERE id = :id;
```

**Never a giver.** No collection form reads this table. Ramp step 1's "Given By" stays on `ragpickers` only, and "Add New Ramp Person" still adds a ragpicker.

### 4. The form (Add and Edit External Labour)

The ragpicker form with the zone left out and one more field:

- **Photo** (optional).
- **Name** `*`: 2 to 255 characters.
- **Mobile number** (optional): 10 digits starting 6 to 9.
- **Alternative number** (optional): the same rule. **Whose number**: the picker with the eleven choices; required as soon as the alternative number has something in it, cleared and disabled when it is empty.
- **Aadhaar or Voter ID** (optional): up to 100 characters.
- **Contractor** (optional): who supplied them, free text up to 120 characters. Helper text: "The contractor or agency that supplied them. Leave it empty if the centre hired them itself."

Check before saving, so nothing goes into the outbox that the server will refuse:

| Check | Message to show |
| --- | --- |
| The name is already on another external labourer at this centre | "Someone with this name is already listed here." under Name |
| The alternative number is filled and whose number is not chosen | "Say whose the alternative number is (son, wife…)." under Whose number |
| The alternative number has the same last 10 digits as the mobile | "The alternative number is the same as their mobile. Enter a different one." under Alternative number |

```sql
-- Name already used among this centre's external labour? A ragpicker of the same name is fine.
SELECT 1 FROM external_labour
WHERE center_id = :center AND name = :name AND id <> :id;
```

Saving on the phone, each with its outbox item in the same transaction. A new person:

```sql
INSERT INTO external_labour (id, number, center_id, name, phone, alt_phone, alt_phone_relation,
  id_number, photo_url, contractor, is_active, sync_state)
VALUES (:id, NULL, :center, :name,
  :phone,               -- null when left empty
  :alt_phone,           -- null when left empty
  :alt_phone_relation,  -- null when alt_phone is null
  :id_number, :photo_url,
  :contractor,          -- null when left empty
  1, 'pending');
INSERT INTO outbox (method, path, body, entity, entity_id, kind, refs, status, created_at)
VALUES ('PUT', '/external-labour/' || :id, :body_json, 'external_labour', :id, 'create', :refs_json, 'queued', :now);
```

An edited person:

```sql
UPDATE external_labour
SET name = :name, phone = :phone, alt_phone = :alt_phone, alt_phone_relation = :alt_phone_relation,
    id_number = :id_number, photo_url = :photo_url, contractor = :contractor, sync_state = 'pending'
WHERE id = :id;
INSERT INTO outbox (method, path, body, entity, entity_id, kind, refs, status, created_at)
VALUES ('PATCH', '/external-labour/' || :id, :body_json, 'external_labour', :id, 'update', :refs_json, 'queued', :now);
```

A photo is queued as a ragpicker's is, with this table's name and its own purpose, and the outbox item waits for it:

```sql
INSERT INTO photos (id, owner_table, owner_id, field, purpose, content_type, local_path,
                    status, size_bytes, created_at, captured_at, gps_lat, gps_lng, gps_accuracy_m)
VALUES (:photo_id, 'external_labour', :id, 'photo', 'EXTERNAL_LABOUR', 'image/jpeg',
        :path, 'local', :size, :now, :now, :lat, :lng, :accuracy_m);
INSERT INTO outbox_photos (outbox_seq, photo_id) VALUES (:outbox_seq, :photo_id);   -- the seq of the outbox item above
```

`EXTERNAL_LABOUR` is a new `purpose` on `POST /uploads/batch`; the `fileUrl` it returns goes into `photoUrl`.

### 5. What to send

`PUT /external-labour/{id}` adds a person at an id the app made (sending it again writes the same person, so a queued add is safe to replay). `PATCH /external-labour/{id}` changes one. Keys: `centerId` (PUT only), `name`, `phone`, `altPhone`, `altPhoneRelation`, `idNumber`, `photoUrl`, `contractor`. Only `centerId` and `name` are required.

**Keeping and removing.** A key left out or sent as `null` means "not sent": the server keeps what it has. To take a value off, send **an empty string**. That works on `phone`, `altPhone` and `contractor` only.

| The user did this | Send |
| --- | --- |
| Left the mobile or the contractor empty on a new person | Leave the key out |
| Typed or changed the mobile | `"phone": "9876504321"` |
| Cleared a mobile that was saved | `"phone": ""` |
| Typed or changed the alternative number | `"altPhone": "9876500011"` and `"altPhoneRelation": "SON"` together |
| Changed only whose number it is | `"altPhoneRelation": "BROTHER"` |
| Cleared an alternative number that was saved | `"altPhone": ""` (the server removes whose number it is as well; do not send `altPhoneRelation`) |
| Typed or changed the contractor | `"contractor": "Jay Ambe Manpower"` |
| Cleared a contractor that was saved | `"contractor": ""` |
| Did not touch a field on an edit | Leave its key out |

Only what is required:

```json
PUT /external-labour/{id}
{
  "centerId": "15c937a9-…",
  "name": "Dinesh Vasava"
}
```

Every field:

```json
PUT /external-labour/{id}
{
  "centerId": "15c937a9-…",
  "name": "Mahesh Parmar",
  "phone": "9700000031",
  "altPhone": "9700000131",
  "altPhoneRelation": "BROTHER",
  "idNumber": "XXXX-XXXX-4410",
  "photoUrl": "https://…/external-labour/7c4d2e9a-photo.jpg",
  "contractor": "Shree Labour Suppliers"
}
```

Change the contractor on an edit, and take it off someone else:

```json
PATCH /external-labour/{id}
{ "contractor": "Jay Ambe Manpower" }

PATCH /external-labour/{id}
{ "contractor": "" }
```

### 6. The answer

The answer to every write is the whole person. Write it over the row once nothing else for it is waiting:

```sql
UPDATE external_labour
SET number = :number, name = :name, phone = :phone, alt_phone = :alt_phone,
    alt_phone_relation = :alt_phone_relation, id_number = :id_number, photo_url = :photo_url,
    contractor = :contractor, is_active = :is_active, sync_state = 'synced'
WHERE id = :id
  AND NOT EXISTS (SELECT 1 FROM outbox WHERE entity = 'external_labour' AND entity_id = :id);
```

```json
{
  "data": {
    "id": "8b1f6c2e-…", "number": "AAN-EXL-0001", "centerId": "15c937a9-…", "name": "Mahesh Parmar",
    "phone": "9700000031", "altPhone": "9700000131", "altPhoneRelation": "BROTHER",
    "idNumber": "XXXX-XXXX-4410", "photoUrl": null, "isActive": true,
    "contractor": "Shree Labour Suppliers"
  },
  "meta": { "dataVersion": 412 }
}
```

The server may refuse a write with these. Each names the field in `details[0].field`; show `error.message` under that field, and treat the outbox item like any other refused write.

| Answer | Field | When |
| --- | --- | --- |
| `409 DUPLICATE_NAME` | `name` | Another external labourer at the centre has the name |
| `409 CENTER_CHANGED` | | A `PUT` naming another centre for a person who exists: nobody moves centre |
| `422 RELATION_NEEDED` | `altPhoneRelation` | An alternative number without whose it is |
| `422 NUMBER_NEEDED` | `altPhone` | Whose number it is without the number |
| `422 SAME_AS_MOBILE` | `altPhone`, or `phone` when only the mobile was sent | The alternative number is the person's own mobile |
| `403 FORBIDDEN` | | A centre the user is not at |
| `404 NOT_FOUND` | | No such person at the user's centres |

### 7. Deactivate and activate

Always allowed: unlike a ragpicker, nothing points at an external labourer, so there is no open-collection check. The person stays in the table and moves to the other tab.

```sql
UPDATE external_labour SET is_active = :is_active, sync_state = 'pending' WHERE id = :id;   -- 0 or 1
INSERT INTO outbox (method, path, body, entity, entity_id, kind, refs, status, created_at)
VALUES ('POST', '/external-labour/' || :id || '/status', :body_json, 'external_labour', :id, 'status', '[]', 'queued', :now);
```

```json
POST /external-labour/{id}/status
{ "isActive": false }
```

The answer is the whole person again; apply it with the statement in section 6.

### 8. Validation rules

| Endpoint | Field | Rule |
| --- | --- | --- |
| `PUT /external-labour/{id}` | `centerId` | Required. One of the user's centres |
| `PUT` | `name` | Required. 2 to 255 characters. Not already used among the centre's external labour |
| `PATCH` | `name` | Optional. The same rule when sent |
| Both | `phone` | Optional. 10 digits starting 6 to 9 (`+91` in front is accepted). Left out or `null` keeps it; `""` removes it |
| Both | `altPhone` | Optional. The same form. Not the same last 10 digits as `phone`. Left out or `null` keeps it; `""` removes it and `altPhoneRelation` |
| Both | `altPhoneRelation` | One of `WIFE`, `HUSBAND`, `SON`, `DAUGHTER`, `FATHER`, `MOTHER`, `BROTHER`, `SISTER`, `RELATIVE`, `FRIEND`, `OTHER`. Sent with `altPhone`; after the write both are set or both are empty |
| Both | `idNumber` | Optional. Up to 100 characters |
| Both | `photoUrl` | Optional. A `fileUrl` from `POST /uploads/batch` with purpose `EXTERNAL_LABOUR`, uploaded by this user |
| Both | `contractor` | Optional. Up to 120 characters. Left out or `null` keeps it; `""` removes it |
| `POST /external-labour/{id}/status` | `isActive` | Required. `true` or `false` |

### 9. Unchanged

Ragpickers, MRF people and D2D vehicles, their tables, forms and endpoints; every collection form and what a collection stores about its giver; the menus and module keys (the directory is still the `RAGPICKERS` entry, for the agent and the supervisor); every other table and endpoint. External labour have no zone, no totals, no payments and no slips.

## 29 Dec 2026 — Live signal: the server tells an open app to sync (Socket.IO)

**New, and nothing existing changes.** While the app is open, the server can now tell it that something changed, so the app syncs straight away instead of waiting for the next open or a pull-to-refresh. Example: a supervisor approves a record, and the open app of the person who made it shows that a few seconds later, untouched. The server sends only a **signal**, never data: the app answers with the same `GET /bootstrap?since=<cursor>` it already makes. **No new table, no new column, no SQL statement changes, and no API answer changes.**

**When it works:** now. It is switched on on production (`https://api.eco-vision.in`) since 29 Dec 2026. The code in section 3 was run exactly as written, with `socket_io_client` 3.1.6, against the server: a refused token, connecting, a signal after a change, a quiet minute without a drop, reconnecting by itself after the server restarts, and the end of a session all behave as described here. An app build without this code works as it does today.

### 1. The package

```yaml
dependencies:
  socket_io_client: ^3.1.6
```

It must be **3.x**. The server runs Socket.IO 4.8; version 2.x of the Dart package speaks only to older servers and would never connect.

### 2. The connection

| | |
|---|---|
| Server address | The API's origin only: `https://api.eco-vision.in`. **Do not add `/api/v1/mobile` to it.** Socket.IO reads a path in the address as a "namespace", and the server refuses it. |
| Path | `/api/v1/mobile/live/`, given with `setPath` |
| Transport | WebSocket only: `setTransports(['websocket'])`. The server refuses anything else. |
| Sign-in | The access token the app already holds (from `verify-otp` or `verify-email-code`), in Socket.IO's `auth`: `{'token': accessToken}`. Not in a header and not in the address. |
| The app sends | Nothing, ever. The server listens for no events. |
| How many | One connection for the whole app, whichever role is on screen. |

### 3. Code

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

### 4. What the server sends

| Event | Data | What the app does |
|---|---|---|
| `sync` | `{ "reason": "RECORDS", "at": "2026-12-29T10:15:02.000Z" }` | Calls `bootstrapIfIdle()`. Shows nothing and stores nothing from the event. `reason` is `RECORDS`, `NOTIFICATION`, `REFERENCE` or `SCOPE`; **do the same for all four**, it is there for your logs only. |
| `session_ended` | `{ "code": "TOKEN_REVOKED", "message": "…" }` | The person's session is over (the token ran out, the office signed them out everywhere, switched them off, or took them off their only centre). Handle `code` as in section 6. The server disconnects right after, and the library does **not** reconnect by itself after this. |

Ignore any other event name; more may be added later.

### 5. When to connect, when to disconnect, and `bootstrapIfIdle()`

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

### 6. A refused connection and the end of a session

The codes are the ones the API itself answers with, so the app already knows what each means:

| `code` | Means | Do |
|---|---|---|
| `MISSING_TOKEN`, `TOKEN_INVALID`, `TOKEN_EXPIRED`, `TOKEN_REVOKED` | As a `401` from the API: the session is over | Go to login. Keep SQLite and the outbox; the outbox sends after the next sign-in. |
| `ACCOUNT_SUSPENDED` | As the `403` from the API: the account is suspended, or phone app access is switched off | What the app does for that `403` today. |
| `NO_CENTER_ASSIGNED`, `NO_WAREHOUSE_ASSIGNED`, `FORBIDDEN` | As the same code from `/bootstrap`: the person is not set up to use the app | What the app does for that answer from `/bootstrap` today. |

**The short way:** `handleSessionCode()` may simply stop the socket and run one `/bootstrap`. The API answers that call with the same code, and the handling the app already has takes over. Then there is nothing new to map.

After a refusal or a `session_ended` the socket stays closed. Connect again only after the next successful sign-in, with the new token. This holds for `ACCOUNT_SUSPENDED` too (made clearer 30 Dec 2026): the app shows the server's `message` and goes to the sign-in screen, so the person no longer counts as signed in for the table in section 5, and coming back to the foreground must not connect again. When the office switches the access back on, the person signs in again and the connection starts with that sign-in; no restart of the app is needed.

### 7. Who is told about what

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

### 8. Rules

- **The signal is only a hint.** Keep every sync the app does today: on opening, on coming back from the background, when the network returns, after the outbox empties, on pull-to-refresh. If the socket never connects, nothing breaks.
- Show nothing to the user when a signal arrives: no toast, no spinner. The screens change because SQLite changed.
- Never send anything over the socket.
- Do not log the access token.
- One person can hold up to 5 connections (5 phones); a 6th closes the oldest.

### 9. How to test

1. Sign in as an agent and leave the app open on a list (say, My Collections) with a submitted record on it.
2. From the admin panel, or from a second phone signed in as that centre's supervisor, approve the record.
3. Without touching the first phone, within about 3 seconds its log shows one `GET /bootstrap` and the record's status changes on screen.
4. In the panel switch that person's "Phone app" access off: the open app gets `session_ended` with `ACCOUNT_SUSPENDED` and behaves as it does on that `403`.
5. Put the app in the background: the connection closes. Bring it back: it connects again and syncs once.

## 29 Dec 2026 — A rejected collection sent again must have something changed

**A server fix, with one thing for the app to know.** When the phone repeats a submit because it never got the reply, and the supervisor rejected the collection in between, the server used to take the repeat as a correction: the collection went back to Pending and was paid and stocked a second time. From the next server release, a `POST /collections/{id}/submit` whose body is exactly what was sent before is always the same send repeated. It is answered `200` with the collection as it stands, also when that is `REJECTED`. No table, no column and no SQL statement changes.

What it means for the app:

- **A rejected collection sent again with nothing changed stays rejected.** The answer is `200` with `status: "REJECTED"`, `review.status: "REJECTED"` and the same `review.reason`. Write the answer into SQLite as always; the row stays rejected and the agent still sees the reason.
- **So offer "Resubmit" only once something is different from the rejected version**: a quantity, an amount, a photo, the giver, a note, the payment choice. Any field counts.
- Everything else about a resubmit is as before: the same `id`, the same slip number (`SLIP_NUMBER_CHANGED` otherwise), the same centre (`CENTER_CHANGED` otherwise), the stored `collected_at` and location sent again.
- An outbox retry needs no change: sending the same body again is what the server now handles correctly in every state.

## 30 Dec 2026 — After the test round: the Wallet's "today", Collected Today, the Verification search, "Loaded at", the stock label

Everything from the 29–30 Dec test round that touches the app's tables, queries or screens, in one entry. It goes live with one server release. Each part below stands on its own, with every statement in full.

| Part | What changes | For you |
| --- | --- | --- |
| 1 | The Wallet's "today" figures follow the day the office counts each entry on. `/bootstrap` `wallet_entries` rows gain `counts_on` | **Change the app:** one new column, the insert, `schema=20261230` on the `/bootstrap` call, one query |
| 2 | "Collected Today" on Home and the supervisor's Agent status leave rejected collections out | **Change the app:** two queries |
| 3 | The search on the supervisor's Verification screen covers the slip number, the document number, the agent, who handed it over and the vehicle | **Change the app:** two queries |
| 4 | Dispatching a transfer: there is no "Loaded at" time to fill in | **Change the app:** remove one field from the dispatch form |
| 5 | Stock: no "Just now" beside each material | **Change the app:** remove one label |
| 6 | A collection or expense made under a setting the office changed since is accepted, not refused | Nothing to change |
| 7 | A phone date that cannot be right (ahead of the server, or more than 7 days old) no longer decides the day a collection or expense counts on | Nothing to change |
| 8 | A person whose centre is closed for now is told so, by its name (same `409 NO_CENTER_ASSIGNED`) | **Check the app:** show the server's sentence (build 1.0.0 (35) does not) |
| 9 | The same new record sent twice at the same moment: the second send gets the saved record, not `409 CONFLICT` | Nothing to change |
| 10 | The NUL character in a text is dropped; a slip adding up past 9,999,999.999 is refused with a clear message | Nothing to change |

Parts 2 to 5 correct the SQLite doc or the screens; the server does not change for them. Parts 6 to 10 are server changes that add nothing to the phone's tables. Only part 1 adds something to `/bootstrap`, and only for an app that asks for it (`schema`, in part 1), so the build in use today keeps working after the server release.

### Part 1 — The Wallet's "today" figures count each entry on the office's day

**What was wrong.** *Today's movement* took every wallet entry **made** today. The office, the Day Book and the server count an entry on the day it **counts on**, which is a different day in two cases:

- After End My Day, cash sent or money spent counts for the next day. The phone still showed it under today.
- A collection or expense made yesterday and synced today counts for yesterday while yesterday is still open. The phone showed it under today.

The balance was right all along; only the three "today" figures differed. The mistake was in the SQLite doc's query, not in the app.

**What the server sends.** Every `wallet_entries` row in `/bootstrap` gains one key, sent only to an app that asks for it (see "Asking for it" below):

| Key | Type | Meaning |
| --- | --- | --- |
| `counts_on` | text, `YYYY-MM-DD` | The IST day the office counts this entry on. Never null. Usually the day it was made; the next open day when it was made after that day was closed; the collection's or expense's own day when it synced late and that day was still open. |

```json
{"id": "ff3ea2ba…", "center_id": "15c937a9…", "kind": "TOP_UP", "amount": 377, "note": null, "collection_id": null, "expense_id": null, "confirmed_at": null, "created_at": "2026-12-29T13:42:10.118Z", "counts_on": "2026-12-30"}
```

(Sent at 7:12 pm on 29 Dec, after that day was closed: it counts on 30 Dec.)

**Asking for it: `schema` on the `/bootstrap` call.** The build in use today, 1.0.0 (35), inserts each row as it arrives. When we tried the new key on it, a wallet row carrying a key the phone has no column for made the app drop the whole `/bootstrap` answer: nothing was stored, the cursor did not move, and Home still said "Data Already Synced". So the server holds the key back until the app says its tables are ready for it:

```http
GET /api/v1/mobile/bootstrap?since=…&appBuild=…&schema=20261230
```

| Query key | Required | Format | Meaning |
| --- | --- | --- | --- |
| `schema` | No | 8 digits, `YYYYMMDD` | The date of the newest entry in these docs whose tables and columns this build includes. Sent on every `/bootstrap` call, like `appBuild`. |

- **Without `schema`, or with a date before `20261230`,** wallet rows arrive exactly as they do today, without `counts_on`. Today's build keeps working after the server release, and the release does not wait for the app.
- **With `schema=20261230` or later,** every wallet row carries `counts_on`.
- **From now on every key we add to a `/bootstrap` row works this way.** Its entry in these docs gives the date, and the server sends the key only to an app whose `schema` has reached that date. Raise the number in the same build that adds the columns, never before.
- Anything that is not 8 digits is refused with `400 VALIDATION_ERROR`.
- Worth doing in the app as well, whatever the server sends: build each insert from the columns the table has and skip a key it does not know, so one unexpected key can never stop the sync; and when applying a `/bootstrap` answer fails, do not show "Data Already Synced".

Do part 1 in one build, in this order: the column, the insert, `schema=20261230` on the call, the query.

**The table.** One new column. For phones that already have the app:

```sql
ALTER TABLE wallet_entries ADD COLUMN counts_on TEXT; -- the IST day the office counts it on (30 Dec 2026)
```

The table in full, for a fresh install:

```sql
CREATE TABLE wallet_entries (
  id TEXT PRIMARY KEY,
  center_id TEXT NOT NULL REFERENCES centers (id),
  kind TEXT NOT NULL,                   -- TOP_UP | COLLECTION_PAYMENT | COLLECTION_REVERSAL
                                        -- | EXPENSE | EXPENSE_REVERSAL | ADJUSTMENT
  amount REAL NOT NULL,                 -- signed: + in, - out
  note TEXT,
  collection_id TEXT REFERENCES collections (id), -- what it paid for, when a collection
  expense_id TEXT REFERENCES expenses (id),       -- what it paid for, when an expense
  confirmed_at TEXT,                    -- top-ups: when the agent confirmed receipt
  created_at TEXT NOT NULL,
  counts_on TEXT,                       -- the IST day the office counts it on, YYYY-MM-DD (30 Dec 2026);
                                        -- null only on rows synced before this column existed
  sync_state TEXT NOT NULL DEFAULT 'synced'
);
```

No Scope reset is needed. Rows the phone stored before it sent `schema` have no `counts_on` until the server sends them again; the query below reads the IST day of `created_at` for those, which is what the app does today, and they leave the phone with the history window. (If you would rather have every row filled at once, a Scope reset after adding the column does it.)

**Applying `/bootstrap`.** Store the key with the others:

```sql
INSERT INTO wallet_entries (id, center_id, kind, amount, note, collection_id, expense_id,
  confirmed_at, created_at, counts_on, sync_state)
VALUES (:id, :center_id, :kind, :amount, :note, :collection_id, :expense_id,
  :confirmed_at, :created_at, :counts_on, 'synced')
ON CONFLICT (id) DO UPDATE SET
  center_id = excluded.center_id, kind = excluded.kind, amount = excluded.amount,
  note = excluded.note, collection_id = excluded.collection_id, expense_id = excluded.expense_id,
  confirmed_at = excluded.confirmed_at, created_at = excluded.created_at,
  counts_on = excluded.counts_on, sync_state = 'synced'
WHERE wallet_entries.sync_state = 'synced';
```

The phone never creates a wallet row itself (Confirm only updates one), so nothing else writes this column.

**The query, in full.** It replaces *Today's movement* under Agent screens → Wallet. `:center` as before; `:today` is today's IST date as `YYYY-MM-DD` (it takes the place of `:today_start_utc` in this query).

```sql
-- Today's movement: the entries the office counts on today. A refund counts today only
-- when the payment it undoes also counts on today (the latest payment for the same
-- collection or expense before the refund). Rows synced before counts_on existed fall
-- back to the IST day they were made.
SELECT
  COALESCE(SUM(CASE WHEN w.kind = 'TOP_UP' THEN w.amount END), 0)                                       AS cash_in,
  -COALESCE(SUM(CASE WHEN w.kind IN ('COLLECTION_PAYMENT','COLLECTION_REVERSAL') THEN w.amount END), 0) AS paid_out,
  -COALESCE(SUM(CASE WHEN w.kind IN ('EXPENSE','EXPENSE_REVERSAL') THEN w.amount END), 0)               AS spent
FROM wallet_entries w
WHERE w.center_id = :center
  AND COALESCE(w.counts_on, date(w.created_at, '+330 minutes')) = :today
  AND (w.kind NOT IN ('COLLECTION_REVERSAL', 'EXPENSE_REVERSAL')
       OR (SELECT COALESCE(p.counts_on, date(p.created_at, '+330 minutes'))
           FROM wallet_entries p
           WHERE p.created_at <= w.created_at
             AND ((w.kind = 'COLLECTION_REVERSAL' AND p.kind = 'COLLECTION_PAYMENT' AND p.collection_id = w.collection_id)
               OR (w.kind = 'EXPENSE_REVERSAL'    AND p.kind = 'EXPENSE'            AND p.expense_id    = w.expense_id))
           ORDER BY p.created_at DESC
           LIMIT 1) = :today);
```

`date(x, '+330 minutes')` is the IST day of a UTC time. The rule for refunds is the one of 30 Oct 2026, on the counting day instead of the clock: a refund of something that counted on an earlier day takes nothing off today, so no figure goes below zero. The query returns 0, never null, on a day with no entries.

**What the agent sees.**

| What happened | Before | Now |
| --- | --- | --- |
| The day was closed at 6 pm; ₹377 cash was sent at 7 pm | "Cash in" today rises by 377 | Today's figures stay as the day was closed. The balance rises at once; the 377 shows under "today" tomorrow |
| A ₹500 expense was written yesterday offline and synced today; yesterday was not closed | "Spent" today 500 | Not in today's "spent" (it counts on yesterday). The balance is lower by 500 |
| The same, but yesterday had been closed | "Spent" today 500 | "Spent" today 500 (it counts on today, the next open day) |
| A ₹500 expense of an earlier day is rejected today | 0 (since 30 Oct) | 0 |

**What stays.** The balance, the history list (still ordered and shown by `created_at`), cash to confirm and Confirm. Do not show `counts_on` anywhere. The server runs this same query against its own "today" figures in its tests, so the phone and the office give the same numbers.

### Part 2 — "Collected Today" and Agent status leave rejected collections out

**What was wrong.** The SQLite doc's Home query and the supervisor's Agent status query counted every collection that is not a draft, rejected ones too. A rejected collection has given its stock and its payment back, so the server and the office do not count it until it is resubmitted (it is then Pending again and counts). No server change.

**Home (agent), in full.** Replaces "Today's collections and weight" under Agent screens → Home:

```sql
-- Today's collections and weight at this center (mine); rejected ones are left out
SELECT COUNT(DISTINCT c.id) AS collections,
       COALESCE(SUM(CASE WHEN i.unit_code = 'KG' THEN ci.verified_qty END), 0) AS kg
FROM collections c
LEFT JOIN collection_items ci ON ci.collection_id = c.id
LEFT JOIN items i ON i.id = ci.item_id
WHERE c.agent_id = :me AND c.center_id = :center
  AND c.status NOT IN ('DRAFT', 'REJECTED') AND c.collected_at >= :today_start_utc;
```

The second Home query (open tasks, drafts, rejected collections to fix) does not change: the rejected ones are still counted there, under `to_fix`.

**Agent status (supervisor), in full.** Replaces the query under Supervisor screens → Agent status:

```sql
SELECT p.user_id, p.name, p.phone, ce.name AS center_name,
       COUNT(c.id)                         AS collections_today,
       MAX(c.collected_at)                 AS last_collection_at,
       SUM(c.status = 'SUBMITTED')         AS waiting_review
FROM center_people p
JOIN centers ce ON ce.id = p.center_id
LEFT JOIN collections c ON c.agent_id = p.user_id AND c.center_id = p.center_id
                        AND c.status NOT IN ('DRAFT', 'REJECTED')
                        AND c.collected_at >= :today_start_utc
WHERE p.is_agent = 1 AND (:center IS NULL OR p.center_id = :center)
GROUP BY p.user_id, p.center_id
ORDER BY ce.name, p.name;
```

The only change in both is `c.status <> 'DRAFT'` becoming `c.status NOT IN ('DRAFT', 'REJECTED')`.

### Part 3 — The search on the supervisor's Verification screen

**What was missing.** The SQLite doc gave the two Verification lists no search, so the app has one of its own (slip number and agent's name). The rule, for both lists: the text typed is looked for in the **slip number**, the **document number**, the **agent's name**, the name of **who handed it over** (the ragpicker, the MRF labourer or the driver) and the **vehicle's number**. Any part of the word matches, in capitals or small letters. No server change, no new column.

`:q` is the text typed, trimmed; pass null when the box is empty.

**Pending verification, in full:**

```sql
-- Pending verification, oldest first
SELECT c.*, ce.name AS center_name FROM collections c JOIN centers ce ON ce.id = c.center_id
WHERE c.center_id IN (SELECT center_id FROM my_centers) AND c.status = 'SUBMITTED'
  AND (:center IS NULL OR c.center_id = :center) AND (:channel IS NULL OR c.channel = :channel)
  AND (:q IS NULL
       OR c.slip_number      LIKE '%' || :q || '%'
       OR c.reference_number LIKE '%' || :q || '%'
       OR c.agent_name       LIKE '%' || :q || '%'
       OR c.handed_over_by   LIKE '%' || :q || '%'
       OR c.given_by_name    LIKE '%' || :q || '%'
       OR EXISTS (SELECT 1 FROM vehicles v
                  WHERE v.id = c.vehicle_id AND v.plate_number LIKE '%' || :q || '%'))
ORDER BY c.collected_at;
```

**Verified entries, in full:**

```sql
-- Verified entries: approved and rejected, last 30 days
SELECT c.* FROM collections c
WHERE c.center_id IN (SELECT center_id FROM my_centers) AND c.status IN ('APPROVED','REJECTED')
  AND c.collected_at >= :month_start
  AND (:q IS NULL
       OR c.slip_number      LIKE '%' || :q || '%'
       OR c.reference_number LIKE '%' || :q || '%'
       OR c.agent_name       LIKE '%' || :q || '%'
       OR c.handed_over_by   LIKE '%' || :q || '%'
       OR c.given_by_name    LIKE '%' || :q || '%'
       OR EXISTS (SELECT 1 FROM vehicles v
                  WHERE v.id = c.vehicle_id AND v.plate_number LIKE '%' || :q || '%'))
ORDER BY c.verified_at DESC;
```

`handed_over_by` is the giver's name as the server stored it: the ragpicker's, the MRF labourer's, or the driver's name on a D2D collection. `reference_number` is the server's document number (the column added on 20 Nov 2026). The "one collection" query and Approve / Reject do not change.

### Part 4 — Dispatching a transfer: no "Loaded at" time to fill in

The dispatch form (Vehicle Details, then Weighbridge) has no time for the agent to enter. The current build shows a "Loaded at" date and time on it; **remove that field.**

- `handedOverAt` in the body of `POST /transfers/{id}/handover` is the moment **Submit Transfer** is pressed, from the phone's clock in UTC, online or offline. The same value goes into `transfers.handed_over_at` in the same transaction. The app already sends this; keep it.
- "Loaded at" is only a label on Transfer Request Details once the transfer is dispatched or received, showing `handed_over_at`.
- Do not send a time the agent picked: this time dates the stock leaving the centre, so a wrong pick would move stock on another day.

No server change, no SQL.

### Part 5 — Stock: no "Just now" beside each material

The stock list shows "Just now" under every material. The phone's `stock` table holds no time (`id`, `center_id`, `item_id`, `stage`, `qty`), so the label cannot be right: it says "Just now" for stock that last moved days ago. **Remove the label.** Nothing replaces it; no column is added. No server change, no SQL.

### Part 6 — A collection or expense made under an older setting is accepted (nothing to change)

A server change for you to know about. A collection made offline is no longer refused only because the office changed a setting before it synced. From this release the server keeps it exactly as it was made and tells the office with a "Setting changed" flag. That covers a collection:

- with prices and `paidBy` although the centre now hides prices, or without them although it now shows them;
- without a photo, or without the driver's name, that the agent is now asked for;
- MRF, made before the centre's MRF supervisor was removed (the server answered `409 NO_MRF_SUPERVISOR` before);
- with a D2D vehicle removed since;
- by an agent taken off the centre since, for a collection dated while they were there (their agent number is kept and comes back if they are placed there again).

And an expense whose category or subcategory was switched off since.

**The one rule for the app: send a waiting record exactly as it was made and printed. Do not rewrite it to fit today's settings.** The phone sees none of this: no new column, no new key in any answer; the answer to such a submit is the ordinary one.

What is wrong in itself is still refused, as before: rates without `paidBy`, `paidBy` where no payment is taken (`NO_PAYMENT_HERE`), `AMOUNT_MISMATCH`, a wrong slip number, another centre's vehicle or person, a photo that was not uploaded, a subcategory of another category (`SUBCATEGORY_NOT_IN_CATEGORY`).

### Part 7 — A date on the phone that cannot be right (nothing to change)

A server change for you to know about. A collection's `collectedAt` and an expense's `spentAt` come from the phone's clock, and the server used that day to decide which day the money and the stock count on. A phone with a wrong date could so put them on any day.

From this release the server does not use the phone's time for that when it cannot be right:

| The phone's time is | The server |
| --- | --- |
| more than 10 minutes ahead of the server | accepts the record, keeps the time as sent, counts it on the day it arrived, and flags it for the office |
| more than 7 days before the day it arrives (India time) | the same |
| anything else, such as a slip made offline three days ago | as before: it counts on its own day, or on the next open day if that day was closed |

- The answer to the phone is the ordinary one in every case. Nothing is refused, and no column or key is added.
- `collections.collected_at`, the slip number and an expense's `spent_at` stay exactly what the phone sent.
- The wallet entry's `counts_on` (part 1) carries the day it counts on, so the *Today's movement* query of part 1 already shows it on the right day.
- A collection sent again after a rejection follows its first sending: it does not start counting on another day because the correction came later.

**The rule for the app is unchanged: send the time the record was made, from the phone's clock in UTC. Do not replace it with the time of sending.** A record that waits on a phone for more than 7 days is still accepted; it counts on the day it arrives.

### Part 8 — A centre that is closed for now: the server says so (show its sentence)

A person placed at a centre the office has suspended was answered "This account is not assigned to any collection center…", which is not true. From this release the status and the code are the same, and the sentence and `details` say what happened:

```json
{
  "error": {
    "code": "NO_CENTER_ASSIGNED",
    "message": "Udhna Transfer Station is closed for now (suspended). You can use the app again when your office reopens it.",
    "details": [
      { "field": "center", "code": "CENTRE_NOT_ACTIVE", "message": "Udhna Transfer Station" }
    ]
  }
}
```

| The person's centre | `message` | `details` |
| --- | --- | --- |
| Suspended | "<centre> is closed for now (suspended). You can use the app again when your office reopens it." | one entry, code `CENTRE_NOT_ACTIVE`, its `message` is the centre's name |
| Under maintenance | "<centre> is closed for now (under maintenance). You can use the app again when your office reopens it." | the same |
| Closed for good | "<centre> has been closed. Ask your office to place you at another centre." | the same |
| No centre at all | "This account is not assigned to any collection center. An administrator needs to assign one before the app can be used." (as before) | empty |

It is still `409 NO_CENTER_ASSIGNED`, from `/bootstrap`, from every other call, and as the live signal's refusal, so the handling you have keeps working. A person with several centres is answered this way only when none of them is open.

**What to check in the app.** The rule was already "show the message". Build 1.0.0 (35) does not: after such an answer Home stays as it was, or opens empty after a sign-in (zeros, "Collection center"), with "You're Online. Data Already Synced", and Sync Data says "Data Already Synced" without calling the server. Show `error.message` as it comes, and try `/bootstrap` again when the person presses Sync Data or opens the app, so the app works again once the office reopens the centre (it needs no new sign-in). At sign-in the app can know before it calls `/bootstrap`: the answer of `POST /auth/verify-otp` and of `GET /auth/me` carries `me.setup`, which for such a person is `{ "complete": false, "issue": "<the same sentence>" }`. When `complete` is false, show `issue` instead of opening Home.

### Part 9 — The same new record sent twice at the same moment (nothing to change)

Every create is a `PUT` with an id the phone made, and sending it again later has always returned the saved record. Two sends of the same new record at the very same moment were different: the second was answered `409 CONFLICT` "This already exists. Refresh to see it.", although the record was saved once.

From this release the second send is answered like any later repeat, `200` with the saved record, for: tasks, requests, cash requests, category requests, ragpickers, MRF people, outside workers and D2D vehicles. Collections, expenses and transfers already behaved this way. Nothing changes in the app; if it ever sends in parallel, it no longer sees an error.

### Part 10 — Two inputs that ended in a server error (nothing to change)

- **The NUL character (U+0000) in a text.** The database cannot store it, so a name or a note containing it failed with `500`. The server now drops this character from every text it receives and saves the rest. A text that was nothing but this character is judged as empty (`400 VALIDATION_ERROR` where the field is required). Nobody types it; it can arrive from a paste or a scanner.
- **A slip that adds up to more than 9,999,999.999.** A collection's lines may hold up to 999,999.999 each, but the slip's total is one figure of at most 9,999,999.999. A slip over it failed with `500`; it is now refused with `422 INVALID_COLLECTION`:

```json
{
  "error": {
    "code": "INVALID_COLLECTION",
    "message": "This slip adds up to more than 9,999,999.999. Check the quantities.",
    "details": [
      { "field": "lines", "code": "TOTAL_TOO_LARGE", "message": "This slip adds up to more than 9,999,999.999. Check the quantities." }
    ]
  }
}
```

No real slip reaches this (it is ten thousand tonnes). The app's handling of `INVALID_COLLECTION` covers it; you may also stop the save on the form when the verified quantities add up past 9,999,999.999.
