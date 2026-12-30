# EERL Mobile — SQLite Schema & Queries

> Local context snapshot from [EERL-DOCS `fixed-point/sqlite-schema-and-queries.md`](https://github.com/WebforestAgency/EERL-DOCS/blob/main/fixed-point/sqlite-schema-and-queries.md) (commit a7c0139, 30 Dec 2026), captured on 30 Dec 2026. Before 18 Dec the doc lived at [this Claude Docs artifact](https://claude.ai/artifact/WEnT56TBowJyGgxjNvD3kD#1323c428-fc8e), no longer updated. Update only when the user explicitly requests it.

Oct 8, 2026 · @Chintan Adhvaryu

Every table the app keeps and every query it runs, screen by screen. The Offline Data Guide explains why the app works this way; this doc is what to type. Column names match the `/bootstrap` row keys exactly, so a row is inserted as it arrives.

## Conventions

| Thing | Rule |
| --- | --- |
| Ids | `TEXT` uuids. The app makes the id for everything it creates (`uuid v4`) and sends it in the URL, so a retry never creates a second record. |
| Booleans | `INTEGER` 1 / 0, as `/bootstrap` sends them. |
| Money and quantities | `REAL` rupees and units (KG to 3 decimals). Round money to paise only when showing it. |
| Times | `TEXT` ISO-8601 UTC (`2026-10-01T11:56:24.492Z`). IST days are `TEXT` `YYYY-MM-DD`. Convert to IST only on screen. |
| Photo lists | `TEXT` holding a JSON array of URLs, e.g. `["https://…/a.png"]`. Read with `json_each()`. |
| `sync_state` | `'synced'` = matches the server. `'pending'` = changed on the phone, waiting in the outbox. 'failed' = the server refused it; shown in Sync Status. Only on tables the phone writes to. |
| Parameters | `:me` = `me.user.id`. `:center` = the center chosen in the app. `:role` = the role on screen. `:today` = today's IST date. `:now` = current UTC time. |
| Transactions | Every write that touches two tables (a row plus its outbox item, a page of `/bootstrap`) runs in one SQLite transaction. |

Every link between tables is written into the schema as a `REFERENCES` clause, so the script below is the map of the data: Drift (or any ORM) can read the joins from it. Keep `PRAGMA foreign_keys = OFF;` (the SQLite default) all the same. The links are for reading, not for SQLite to enforce: a `/bootstrap` page can bring a row before the row it points at, a `replace` deletes and re-inserts a whole reference table, and some ids point at rows the phone may never hold (see *How the tables connect* below). The server guarantees the links; the phone never refuses a row because its parent is missing. In debug builds, `PRAGMA foreign_key_check;` after a full sync lists any row whose parent is absent, which is a quick way to spot a sync bug.

## The schema

Run this once on first launch. Four groups: bookkeeping and `me` (filled from every response), reference tables (arrive whole as `replace`), records (arrive as `upserts` + `deletes`), and phone-only tables the server never sees. Add a column only when `/bootstrap` adds a key; from 30 Dec 2026 the server sends a new key only once the app's `schema` on the call has reached that key's date (the entry of 30 Dec 2026, part 1).

```sql
-- Links are declared with REFERENCES and never enforced (foreign_keys stays OFF).
-- No ON DELETE CASCADE: with enforcement off it would not fire. The sync steps
-- below delete children themselves.
-- Columns marked "server user id" point at a person on the server. The phone has
-- no users table: the name travels beside the id (agent_name, user_name, …).
-- `number` columns hold the reference number the server gives (AAN-TSK-261005-001,
-- AAN-RPK-0001); null until the server has numbered the row, shown as "Not synced
-- yet". collections.slip_number is the one number the app makes itself.

-- ── Bookkeeping ──
CREATE TABLE sync_meta (
  key   TEXT PRIMARY KEY,
  value TEXT
);
-- keys: cursor, scope_key, user_id, active_role, last_bootstrap_at,
--       user_name, user_phone, user_photo_url,
--       supervisor_name, supervisor_phone, supervisor_photo_url (13 Oct 2026), session_expires_at

-- ── Who I am (replaced from `me` on every call) ──
CREATE TABLE my_roles (
  role_key  TEXT PRIMARY KEY,           -- AGENT | SUPERVISOR
  role_name TEXT NOT NULL,
  modules   TEXT NOT NULL               -- JSON array of module keys
);
CREATE TABLE my_centers (
  center_id       TEXT PRIMARY KEY REFERENCES centers (id),
  is_primary      INTEGER NOT NULL,
  agent_number    INTEGER,              -- my number at this center, for slip numbers
  slip_date       TEXT,                 -- YYYY-MM-DD, IST
  slip_last_count INTEGER NOT NULL DEFAULT 0
);

-- ── Reference (sent whole as `replace`) ──
CREATE TABLE centers (
  id TEXT PRIMARY KEY, name TEXT NOT NULL, code TEXT, address TEXT,
  eod_lock_time TEXT                    -- HH:MM:SS, IST; null = close any time
);
CREATE TABLE items (
  id TEXT PRIMARY KEY, name TEXT NOT NULL, category_name TEXT NOT NULL,
  material_type TEXT NOT NULL,          -- PLASTIC | NON_PLASTIC | MIXED (MIXED shows on the Non-Plastic tab)
  colour TEXT,
  image_url TEXT,                       -- the item's picture, set in admin; null: show the colour
  hsn_code TEXT,
  unit_code TEXT NOT NULL,              -- KG | PCS
  unit_name TEXT NOT NULL,
  is_active INTEGER NOT NULL DEFAULT 1  -- 0: switched off by the admin; name old records only (12 Oct 2026)
);
CREATE TABLE center_channels (
  center_id TEXT NOT NULL REFERENCES centers (id),
  channel TEXT NOT NULL,                -- D2D | MRF | RAMP
  show_price INTEGER NOT NULL,
  takes_payment INTEGER NOT NULL,
  giver_name_required INTEGER NOT NULL DEFAULT 1, -- D2D: 0 = the driver's name is optional; the signed-in agent's own value (23 Dec 2026)
  photos_required INTEGER NOT NULL DEFAULT 1,     -- 0 = line photos and Ramp's person photo optional; the signed-in agent's own value (23 Dec 2026)
  weight_gap_percent REAL,                        -- gap allowed, declared vs weighed kg; null = no check; over it the phone stops the save (23 Dec 2026)
  PRIMARY KEY (center_id, channel)
);
CREATE TABLE center_items (
  center_id TEXT NOT NULL REFERENCES centers (id),
  channel TEXT NOT NULL,
  item_id TEXT NOT NULL REFERENCES items (id),
  is_selected INTEGER NOT NULL,
  sort_order INTEGER NOT NULL,
  rate REAL,                            -- null when prices are hidden or not set
  sync_state TEXT NOT NULL DEFAULT 'synced',
  PRIMARY KEY (center_id, channel, item_id),
  FOREIGN KEY (center_id, channel) REFERENCES center_channels (center_id, channel)
);
CREATE TABLE vehicles (
  id TEXT PRIMARY KEY,
  number TEXT,                          -- SUR-VEH-0001 (company code: vans move)
  center_id TEXT REFERENCES centers (id), -- the center this D2D vehicle unloads at; null only on old shared-fleet rows (shown at every center)
  plate_number TEXT NOT NULL,
  driver_name TEXT,                     -- no capacity_kg or type since 26 Oct 2026
  is_active INTEGER NOT NULL,
  sync_state TEXT NOT NULL DEFAULT 'synced'
);
CREATE TABLE mrf_people (
  id TEXT PRIMARY KEY,
  number TEXT,                          -- AAN-MRF-0001
  center_id TEXT NOT NULL REFERENCES centers (id),
  name TEXT NOT NULL, phone TEXT, id_number TEXT, photo_url TEXT,  -- phone null: none (a labourer's is optional, 23 Dec 2026)
  alt_phone TEXT,                       -- a second number to reach them on; null = none (23 Dec 2026)
  alt_phone_relation TEXT,              -- whose it is: WIFE | HUSBAND | SON | DAUGHTER | FATHER | MOTHER | BROTHER | SISTER | RELATIVE | FRIEND | OTHER
  is_active INTEGER NOT NULL,
  role TEXT NOT NULL,                   -- SUPERVISOR (one active per center) | LABOUR
  sync_state TEXT NOT NULL DEFAULT 'synced'
);
CREATE TABLE ragpickers (
  id TEXT PRIMARY KEY,
  number TEXT,                          -- AAN-RPK-0001
  center_id TEXT NOT NULL REFERENCES centers (id),
  name TEXT NOT NULL, phone TEXT, id_number TEXT, photo_url TEXT,  -- phone null: none (optional since 23 Dec 2026)
  alt_phone TEXT,                       -- a second number to reach them on; null = none (23 Dec 2026)
  alt_phone_relation TEXT,              -- whose it is: WIFE | HUSBAND | SON | DAUGHTER | FATHER | MOTHER | BROTHER | SISTER | RELATIVE | FRIEND | OTHER
  is_active INTEGER NOT NULL,
  sync_state TEXT NOT NULL DEFAULT 'synced'
);
CREATE TABLE external_labour (          -- outside workers kept for record only, never a giver (24 Dec 2026)
  id TEXT PRIMARY KEY,
  number TEXT,                          -- AAN-EXL-0001
  center_id TEXT NOT NULL REFERENCES centers (id),
  name TEXT NOT NULL, phone TEXT, id_number TEXT, photo_url TEXT,
  alt_phone TEXT,                       -- a second number to reach them on; null = none
  alt_phone_relation TEXT,              -- whose it is: WIFE | HUSBAND | SON | DAUGHTER | FATHER | MOTHER | BROTHER | SISTER | RELATIVE | FRIEND | OTHER
  contractor TEXT,                      -- who supplied them (a contractor or agency); null = not given
  is_active INTEGER NOT NULL,
  sync_state TEXT NOT NULL DEFAULT 'synced'
);
CREATE TABLE expense_categories (
  id TEXT PRIMARY KEY,
  center_id TEXT NOT NULL REFERENCES centers (id),
  name TEXT NOT NULL,
  is_active INTEGER NOT NULL
);
CREATE TABLE center_people (            -- sent only to someone who hands out tasks
  user_id TEXT NOT NULL,                -- server user id
  center_id TEXT NOT NULL REFERENCES centers (id),
  name TEXT NOT NULL, phone TEXT NOT NULL,
  is_agent INTEGER NOT NULL,
  PRIMARY KEY (user_id, center_id)
);
CREATE TABLE destinations (             -- sent to everyone who sees transfers; only places still open (28 Oct 2026)
  id TEXT PRIMARY KEY, name TEXT NOT NULL,
  company_code TEXT                     -- NULL = this company; e.g. AHD = another LLP of the group
);
CREATE TABLE transfer_vehicles (       -- sent to everyone who sees transfers; only trucks still in use (8 Oct 2026, part 4; corrected 28 Oct 2026)
  id TEXT PRIMARY KEY,
  number TEXT NOT NULL,                 -- as on the plate, capitals
  ownership TEXT NOT NULL,              -- COMPANY (no fee) | HIRED (a fee per trip)
  transporter_name TEXT,                -- HIRED only
  vehicle_type TEXT, capacity_kg REAL
);

-- ── Records (sent as `upserts` + `deletes`) ──
CREATE TABLE collections (
  id TEXT PRIMARY KEY,
  center_id TEXT NOT NULL REFERENCES centers (id),
  agent_id TEXT NOT NULL,               -- server user id
  agent_name TEXT NOT NULL,
  channel TEXT NOT NULL,                -- D2D | MRF | RAMP
  status TEXT NOT NULL,                 -- DRAFT | SUBMITTED | APPROVED | REJECTED
  slip_number TEXT,                     -- null while a draft
  reference_number TEXT,                -- the server's document number; null until synced (20 Nov 2026)
  collected_at TEXT,
  vehicle_id TEXT REFERENCES vehicles (id),          -- D2D
  mrf_person_id TEXT REFERENCES mrf_people (id),     -- MRF
  ragpicker_id TEXT REFERENCES ragpickers (id),      -- RAMP
  given_by_name TEXT, handed_over_by TEXT,
  paid_by TEXT,                         -- CASH | UPI | PENDING (pay later, not paid yet; 18 Dec 2026)
  paid_at TEXT,                         -- when a pay-later collection was paid; null otherwise (18 Dec 2026)
  print_count INTEGER NOT NULL DEFAULT 0, -- prints of the slip the server counted (18 Dec 2026)
  takes_payment INTEGER,
  total_amount REAL,
  handover_photo_urls TEXT NOT NULL DEFAULT '[]',
  rejection_reason TEXT,
  rejection_remarks TEXT,               -- optional words beside the reason (21 Oct 2026)
  verified_by_name TEXT, verified_at TEXT,
  gps_lat REAL, gps_lng REAL,           -- where Submit was pressed; phone only, null: no fix (6 Oct 2026)
  weight_gap INTEGER NOT NULL DEFAULT 0, -- 1: a line over the centre's weight gap (18 Dec 2026)
  photo_away INTEGER NOT NULL DEFAULT 0, -- 1: a photo taken further from the centre than the office allows (23 Dec 2026)
  updated_at TEXT NOT NULL,
  sync_state TEXT NOT NULL DEFAULT 'synced'
);
CREATE TABLE collection_items (          -- replaced as a set with its collection
  id TEXT PRIMARY KEY,
  collection_id TEXT NOT NULL REFERENCES collections (id),
  item_id TEXT NOT NULL REFERENCES items (id),
  qty REAL NOT NULL, verified_qty REAL,
  rate REAL, amount REAL,
  photo_urls TEXT NOT NULL DEFAULT '[]',
  sort_order INTEGER NOT NULL
);
CREATE TABLE expenses (
  id TEXT PRIMARY KEY,
  center_id TEXT NOT NULL REFERENCES centers (id),
  user_id TEXT NOT NULL,                -- server user id: who spent it
  user_name TEXT,
  category_id TEXT NOT NULL REFERENCES expense_categories (id),
  amount REAL NOT NULL, note TEXT,
  status TEXT NOT NULL,                 -- PENDING | APPROVED | REJECTED
  number TEXT,                          -- given by the server; null until it lands
  receipt_photo_urls TEXT NOT NULL DEFAULT '[]',
  decided_by_name TEXT, decision_reason TEXT,
  decision_remarks TEXT,                -- optional words beside the reason (21 Oct 2026)
  created_at TEXT NOT NULL, updated_at TEXT,
  sync_state TEXT NOT NULL DEFAULT 'synced'
);
CREATE TABLE cash_requests (
  id TEXT PRIMARY KEY,
  number TEXT,                          -- AAN-CSH-261005-001
  center_id TEXT NOT NULL REFERENCES centers (id),
  requested_by TEXT NOT NULL,           -- server user id
  requested_by_name TEXT,
  amount REAL NOT NULL, reason TEXT,   -- reason = the Reason / Purpose picked
  description TEXT,                     -- the Description box (2 Nov 2026)
  status TEXT NOT NULL,                 -- PENDING | APPROVED | REJECTED
  decided_by_name TEXT, decision_note TEXT,
  decision_remarks TEXT,                -- optional words beside the reason (21 Oct 2026)
  created_at TEXT NOT NULL, updated_at TEXT,
  sync_state TEXT NOT NULL DEFAULT 'synced'
);
CREATE TABLE category_requests (
  id TEXT PRIMARY KEY,
  number TEXT,                          -- AAN-CAT-261005-001
  center_id TEXT NOT NULL REFERENCES centers (id),
  requested_by TEXT NOT NULL,           -- server user id
  requested_by_name TEXT,               -- who asked (8 Oct 2026, part 3)
  name TEXT NOT NULL,
  reason TEXT,                          -- the "Reason/Description" box on Request New Category
  status TEXT NOT NULL,                 -- PENDING | APPROVED | REJECTED
  decided_by_name TEXT, decided_at TEXT, -- who decided, when (8 Oct 2026, part 3)
  decision_reason TEXT,                 -- why it was rejected; null when approved (8 Oct 2026, part 3)
  created_at TEXT NOT NULL,
  sync_state TEXT NOT NULL DEFAULT 'synced'
);
CREATE TABLE transfers (
  id TEXT PRIMARY KEY,
  center_id TEXT NOT NULL REFERENCES centers (id),
  type TEXT NOT NULL,                   -- STOCK_TRANSFER | SELL_ITEM
  status TEXT NOT NULL,                 -- REQUESTED | APPROVED | DISPATCHED | RECEIVED | REJECTED
  number TEXT,
  destination_id TEXT REFERENCES destinations (id), -- set by the supervisor on approval; null for a sale
  destination_name TEXT,                -- show this: the destination may have closed since
  truck_expected_at TEXT,               -- the agent's dispatch instruction
  dispatch_note TEXT,                   -- the note for the agent: approval note or a sale's note; latest wins (12 Oct 2026)
  transfer_vehicle_id TEXT REFERENCES transfer_vehicles (id), -- the truck arranged; null for a hired truck typed in (part 4)
  planned_vehicle_number TEXT,          -- the truck arranged at approval; pre-fills Vehicle Details (part 4)
  planned_vehicle_ownership TEXT,       -- COMPANY | HIRED (part 4)
  transporter_name TEXT,                -- for a hired truck (part 4)
  transfer_fee REAL,                    -- rupees; approvers only, null on an agent's phone (part 4)
  fixed_qty REAL,                       -- a sale: what must be handed over
  estimated_expense REAL,
  vehicle_plate TEXT,                   -- the truck, typed at dispatch
  driver_name TEXT,                     -- typed at dispatch (8 Oct 2026)
  requested_by TEXT NOT NULL,           -- server user id
  requested_by_name TEXT NOT NULL,
  requested_at TEXT NOT NULL,
  decided_by_name TEXT,
  approved_at TEXT,                     -- when it was decided, approved or refused
  rejection_reason TEXT,
  rejection_remarks TEXT,               -- optional words beside the reason (23 Oct 2026)
  handed_over_at TEXT,
  gps_lat REAL, gps_lng REAL,           -- where the truck was loaded; phone only, null: no fix (6 Oct 2026)
  dispatched_weight REAL,               -- loaded weight in KG (8 Oct 2026)
  bale_count INTEGER,                   -- bales or boris; null when not given (8 Oct 2026)
  vehicle_photo_urls TEXT NOT NULL DEFAULT '[]',     -- JSON array: the truck before loading (8 Oct 2026)
  weighbridge_photo_urls TEXT NOT NULL DEFAULT '[]', -- JSON array: the weighbridge slip; may be [] (8 Oct 2026)
  vehicle_differs INTEGER NOT NULL DEFAULT 0,       -- 1: a different truck was loaded (8 Oct 2026, part 4)
  updated_at TEXT,
  sync_state TEXT NOT NULL DEFAULT 'synced'
);
CREATE TABLE transfer_items (            -- replaced as a set with its transfer
  id TEXT PRIMARY KEY,
  transfer_id TEXT NOT NULL REFERENCES transfers (id),
  item_id TEXT NOT NULL REFERENCES items (id),
  qty REAL NOT NULL, dispatched_qty REAL
);
CREATE TABLE tasks (
  id TEXT PRIMARY KEY,
  number TEXT,                          -- AAN-TSK-261005-001
  center_id TEXT REFERENCES centers (id),
  assigned_to TEXT NOT NULL,            -- server user id (center_people.user_id for a supervisor)
  assigned_to_name TEXT,
  assigned_by TEXT NOT NULL,            -- server user id
  assigned_by_name TEXT,
  title TEXT NOT NULL, description TEXT,
  priority TEXT NOT NULL,               -- LOW | NORMAL | HIGH
  status TEXT NOT NULL,                 -- PENDING | COMPLETED | CANCELLED
  due_at TEXT, completed_at TEXT,
  photo_urls TEXT NOT NULL DEFAULT '[]',           -- the agent's completion proof
  reference_photo_urls TEXT NOT NULL DEFAULT '[]', -- the supervisor's reference photos (30 Oct 2026)
  created_at TEXT NOT NULL,
  sync_state TEXT NOT NULL DEFAULT 'synced'
);
CREATE TABLE requests (
  id TEXT PRIMARY KEY,
  number TEXT,                          -- AAN-REQ-261005-001
  center_id TEXT REFERENCES centers (id),
  created_by TEXT NOT NULL,             -- server user id
  created_by_name TEXT,
  body TEXT NOT NULL,
  priority TEXT NOT NULL,               -- LOW | NORMAL | HIGH
  status TEXT NOT NULL,                 -- OPEN | CLOSED
  follow_up_at TEXT,                    -- when the agent wants it looked at again, UTC; null only before 12 Oct 2026
  answer TEXT, answered_at TEXT,
  photo_urls TEXT NOT NULL DEFAULT '[]',          -- the agent's photos
  answer_photo_urls TEXT NOT NULL DEFAULT '[]',   -- the supervisor's proof with the answer (21 Oct 2026)
  created_at TEXT NOT NULL,
  sync_state TEXT NOT NULL DEFAULT 'synced'
);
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
CREATE TABLE day_closes (
  id TEXT PRIMARY KEY,
  center_id TEXT NOT NULL REFERENCES centers (id),
  date TEXT NOT NULL,                   -- YYYY-MM-DD, IST
  closed_by_name TEXT, closed_at TEXT NOT NULL
);
CREATE TABLE notifications (            -- mine only; deep_link says what it is about
  id TEXT PRIMARY KEY,
  type TEXT NOT NULL, title TEXT NOT NULL, body TEXT,
  deep_link TEXT,
  role TEXT,                            -- AGENT | SUPERVISOR: the role it is for; null before 20 Oct 2026
  center_id TEXT REFERENCES centers (id), -- the centre it is about; null when none (20 Oct 2026)
  created_at TEXT NOT NULL, read_at TEXT,
  sync_state TEXT NOT NULL DEFAULT 'synced'
);
CREATE TABLE center_balances (           -- one row per center
  center_id TEXT PRIMARY KEY REFERENCES centers (id),
  balance REAL NOT NULL, updated_at TEXT
);
CREATE TABLE stock (
  id TEXT PRIMARY KEY,
  center_id TEXT NOT NULL REFERENCES centers (id),
  item_id TEXT NOT NULL REFERENCES items (id),
  stage TEXT NOT NULL,                  -- RM at a collection center
  qty REAL NOT NULL
);

-- ── Phone only ──
CREATE TABLE photos (
  id TEXT PRIMARY KEY,                  -- uuid made on the phone
  -- owner_table + owner_id point at one row in one of several tables, so they
  -- cannot be a REFERENCES clause. Delete a row's photos when you delete the row.
  owner_table TEXT NOT NULL,            -- collections | collection_items | expenses | tasks | requests | transfers | ragpickers | mrf_people | external_labour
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
CREATE TABLE outbox (
  seq INTEGER PRIMARY KEY AUTOINCREMENT, -- send order
  method TEXT NOT NULL,                 -- PUT | POST | PATCH | DELETE
  path TEXT NOT NULL,                   -- /collections/{id}/submit
  body TEXT,                            -- JSON, photos as local photo ids
  entity TEXT NOT NULL,                 -- table name: collections, expenses, …
  entity_id TEXT NOT NULL,              -- the row in that table (same pairing as photos.owner_*)
  kind TEXT,                            -- draft_save | submit | discard | … (for merging)
  refs TEXT,                            -- JSON array of ids this body refers to
  status TEXT NOT NULL,                 -- queued | sending | failed
  attempts INTEGER NOT NULL DEFAULT 0,
  last_error TEXT,
  next_attempt_at TEXT,
  created_at TEXT NOT NULL
);
CREATE TABLE outbox_photos (             -- which photos must upload before an outbox item sends
  outbox_seq INTEGER NOT NULL REFERENCES outbox (seq),
  photo_id TEXT NOT NULL REFERENCES photos (id),
  PRIMARY KEY (outbox_seq, photo_id)
);

-- ── Indexes the screens need ──
CREATE INDEX ix_collections_agent  ON collections (agent_id, status, collected_at);
CREATE INDEX ix_collections_review ON collections (center_id, status, collected_at);
CREATE INDEX ix_collection_items   ON collection_items (collection_id);
CREATE INDEX ix_center_items       ON center_items (center_id, channel, sort_order);
CREATE INDEX ix_ragpickers_center  ON ragpickers (center_id, is_active, name);
CREATE INDEX ix_external_labour_center ON external_labour (center_id, is_active, name);
CREATE INDEX ix_mrf_people_center  ON mrf_people (center_id, is_active, role);
CREATE INDEX ix_vehicles_center    ON vehicles (center_id, is_active);
CREATE INDEX ix_expenses_center    ON expenses (center_id, status, created_at);
CREATE INDEX ix_cash_requests      ON cash_requests (center_id, status);
CREATE INDEX ix_tasks_assignee     ON tasks (assigned_to, status);
CREATE INDEX ix_tasks_center       ON tasks (center_id, status);
CREATE INDEX ix_requests_center    ON requests (center_id, status);
CREATE INDEX ix_transfers_center   ON transfers (center_id, status, requested_at);
CREATE INDEX ix_transfer_items     ON transfer_items (transfer_id);
CREATE INDEX ix_wallet_center      ON wallet_entries (center_id, created_at);
CREATE INDEX ix_stock_center       ON stock (center_id, item_id);
CREATE INDEX ix_notifications_time ON notifications (created_at);
CREATE INDEX ix_notifications_role ON notifications (role, created_at);   -- 20 Oct 2026
CREATE INDEX ix_photos_owner       ON photos (owner_table, owner_id);
CREATE INDEX ix_photos_status      ON photos (status);
CREATE INDEX ix_outbox_status      ON outbox (status, seq);
CREATE INDEX ix_outbox_entity      ON outbox (entity, entity_id, status);
CREATE INDEX ix_outbox_photos      ON outbox_photos (photo_id);
```

### How the tables connect

An arrow reads "one parent row has many child rows"; the label is the child's column. `centers` is the hub: almost every row belongs to one center.

**Center setup** (reference tables, replaced whole on every sync):

```mermaid
erDiagram
  centers ||--o{ my_centers : "center_id"
  centers ||--o{ center_channels : "center_id"
  center_channels ||--o{ center_items : "center_id + channel"
  items ||--o{ center_items : "item_id"
  centers |o--o{ vehicles : "center_id (null = shared)"
  centers ||--o{ mrf_people : "center_id"
  centers ||--o{ ragpickers : "center_id"
  centers ||--o{ external_labour : "center_id"
  centers ||--o{ expense_categories : "center_id"
  centers ||--o{ center_people : "center_id"
```

**Records** (upserted and deleted row by row):

```mermaid
erDiagram
  centers ||--o{ collections : "center_id"
  vehicles |o--o{ collections : "vehicle_id (D2D)"
  mrf_people |o--o{ collections : "mrf_person_id (MRF)"
  ragpickers |o--o{ collections : "ragpicker_id (RAMP)"
  collections ||--|{ collection_items : "collection_id"
  items ||--o{ collection_items : "item_id"
  expense_categories ||--o{ expenses : "category_id"
  centers ||--o{ expenses : "center_id"
  centers ||--o{ transfers : "center_id"
  destinations |o--o{ transfers : "destination_id"
  transfers ||--|{ transfer_items : "transfer_id"
  items ||--o{ transfer_items : "item_id"
  centers ||--o{ wallet_entries : "center_id"
  collections |o--o{ wallet_entries : "collection_id"
  expenses |o--o{ wallet_entries : "expense_id"
  centers ||--o| center_balances : "center_id"
  centers ||--o{ stock : "center_id"
  items ||--o{ stock : "item_id"
```

`cash_requests`, `category_requests`, `day_closes`, `tasks` and `requests` hang off `centers` by `center_id` and nothing else (`tasks` and `requests` may have no center). `notifications` stands alone.

**Phone only:**

```mermaid
erDiagram
  outbox ||--o{ outbox_photos : "outbox_seq"
  photos ||--o{ outbox_photos : "photo_id"
```

`photos.owner_table` + `owner_id` and `outbox.entity` + `entity_id` name a row in whichever table the first column says. They are a pair, not a foreign key.

#### Links the phone cannot always follow

Every one of these is normal, not a sync error. Show the copied name and move on.

| Column | Why the parent may be missing | What to show |
| --- | --- | --- |
| `agent_id`, `user_id`, `requested_by`, `assigned_to`, `assigned_by`, `created_by` | They are people on the server. The phone keeps only you (`sync_meta.user_id`) and, for a supervisor, the people at their centers (`center_people`). | The `*_name` column beside it. |
| `transfers.destination_id` | `destinations` holds only places still open; a transfer can name one that has closed since. | `destination_name`. |
| `transfers.transfer_vehicle_id` | `transfer_vehicles` holds only trucks still in use; a transfer can name one switched off since. | `planned_vehicle_number`, `planned_vehicle_ownership`, `transporter_name`. |
| `collection_items.item_id`, `transfer_items.item_id`, `stock.item_id` | A material taken off the list stays on old records. | A name the app cached earlier, else "Removed item". |
| `wallet_entries.collection_id`, `expense_id` | The wallet is the whole centre's, but an agent is sent only their own collections and expenses, so every payment for another agent's collection or expense points at a row the phone never holds. The collection or expense may also be older than what the phone holds. Normal on every agent's phone: show the entry anyway (LEFT JOIN). | The entry's `note` and `kind`. |
| any `center_id` | A task, request or notification can be about a center you no longer work at. After the account moves to another center, that center's reference rows go at once; a scope reset (below) clears its records. | Nothing: the row is about to go. |

**These are the only links that can be missing (corrected 28 Oct 2026).** A missing parent on one of these columns is normal: log it as information, not a warning, and never refuse the row. A missing parent on any other column is a sync bug: report it with the table, the row id and the missing id.

Where a child must go with its parent, the sync steps below delete it themselves: `collection_items` with their collection, `transfer_items` with their transfer, a row's `photos` with the row, and `outbox_photos` with their outbox item.

## Sync: applying /bootstrap

One `/bootstrap` page is applied in **one transaction**, in the order below, and the new cursor is saved inside it. If the app dies halfway, nothing changes and the same page is fetched again.

### Before the call

```sql
-- What to send as ?since= (no row = first download, send no since)
SELECT value FROM sync_meta WHERE key = 'cursor';
-- Also on every call: appBuild (20 Nov 2026) and schema (30 Dec 2026), a constant of the build:
-- the date, YYYYMMDD, of the newest entry in this doc whose tables and columns the build has.
-- The server sends a key added after the app's release only to a schema that has reached it.

-- Send the outbox first (Outbox section), then call only when it is empty or blocked
SELECT COUNT(*) FROM outbox WHERE status IN ('queued', 'sending');
```

### Step 1 — the scope check (outside the transaction)

```sql
SELECT value FROM sync_meta WHERE key = 'scope_key';
```

If a stored value exists and differs from `me.scopeKey`, do not apply the page: run the **scope reset** below, then download again without `since`. Same for a `400 INVALID_CURSOR` answer.

### Step 2 — `me`

```sql
BEGIN;

DELETE FROM my_roles;
INSERT INTO my_roles (role_key, role_name, modules) VALUES (:key, :name, :modules_json);  -- per role

-- Centers: keep the higher slip count for the same day. A slip printed offline
-- today may not have reached the server yet.
INSERT INTO my_centers (center_id, is_primary, agent_number, slip_date, slip_last_count)
VALUES (:id, :is_primary, :agent_number, :slip_date, :last_count)
ON CONFLICT (center_id) DO UPDATE SET
  is_primary      = excluded.is_primary,
  agent_number    = excluded.agent_number,
  slip_last_count = CASE
    WHEN my_centers.slip_date = excluded.slip_date THEN MAX(my_centers.slip_last_count, excluded.slip_last_count)
    WHEN my_centers.slip_date > excluded.slip_date THEN my_centers.slip_last_count
    ELSE excluded.slip_last_count END,
  slip_date       = MAX(COALESCE(my_centers.slip_date, ''), excluded.slip_date);
DELETE FROM my_centers WHERE center_id NOT IN (:center_ids_from_me);

INSERT OR REPLACE INTO sync_meta (key, value) VALUES
  ('user_id', :user_id), ('user_name', :user_name), ('user_phone', :user_phone),
  ('user_photo_url', :user_photo_url),
  ('supervisor_name', :supervisor_name), ('supervisor_phone', :supervisor_phone),  -- null when no supervisor
  ('supervisor_photo_url', :supervisor_photo_url),  -- null when no supervisor or no photo (13 Oct 2026)
  ('session_expires_at', :expires_at);
```

### Step 3 — reference tables (`replace`)

Only for tables present in `tables`. Rows the phone changed and has not sent (`sync_state = 'pending'`) survive.

```sql
-- Tables with a sync_state column: center_items, vehicles, mrf_people, ragpickers, external_labour
DELETE FROM ragpickers WHERE sync_state = 'synced';
INSERT OR IGNORE INTO ragpickers (id, number, center_id, name, phone, alt_phone, alt_phone_relation,
  id_number, photo_url, zone_id, is_active)
VALUES (:id, :number, :center_id, :name, :phone, :alt_phone, :alt_phone_relation,
  :id_number, :photo_url, :zone_id, :is_active);                                       -- per row

-- Tables without one: centers, items, center_channels,
-- expense_categories, center_people, destinations, transfer_vehicles
DELETE FROM items;
INSERT INTO items (id, name, category_name, material_type, colour, image_url, hsn_code, unit_code, unit_name, is_active)
VALUES (…);                                                                          -- per row
```

### Step 4 — records (`upserts`, then `deletes`)

Insert or update by primary key, but **never over a pending row**: the phone's version is on its way and the server's copy comes back after it lands.

```sql
INSERT INTO collections (id, center_id, agent_id, agent_name, channel, status, slip_number,
  collected_at, vehicle_id, mrf_person_id, ragpicker_id, given_by_name, handed_over_by, paid_by,
  takes_payment, total_amount, handover_photo_urls, rejection_reason, verified_by_name,
  verified_at, updated_at, sync_state)
VALUES (…, 'synced')
ON CONFLICT (id) DO UPDATE SET
  status = excluded.status, slip_number = excluded.slip_number, /* …every column… */
  updated_at = excluded.updated_at, sync_state = 'synced'
WHERE collections.sync_state = 'synced';

-- Children arrive as a complete set with their parent: replace them, unless the parent is pending
DELETE FROM collection_items
WHERE collection_id = :collection_id
  AND (SELECT sync_state FROM collections WHERE id = :collection_id) = 'synced';
INSERT OR REPLACE INTO collection_items (id, collection_id, item_id, qty, verified_qty, rate,
  amount, photo_urls, sort_order)
SELECT :id, :collection_id, :item_id, :qty, :verified_qty, :rate, :amount, :photo_urls, :sort_order
WHERE (SELECT sync_state FROM collections WHERE id = :collection_id) = 'synced';
-- transfer_items under transfers: the same two statements

-- deletes: one id list per table. Never delete a row you have not sent yet.
-- (They include rows that aged out of the window: same handling.)
DELETE FROM photos           WHERE owner_table = 'collection_items' AND status = 'uploaded'
                               AND owner_id IN (SELECT ci.id FROM collection_items ci
                                 JOIN collections c ON c.id = ci.collection_id
                                 WHERE c.id IN (:deleted_ids) AND c.sync_state = 'synced');
DELETE FROM collection_items WHERE collection_id IN
                               (SELECT id FROM collections WHERE id IN (:deleted_ids) AND sync_state = 'synced');
DELETE FROM photos           WHERE owner_table = 'collections' AND owner_id IN (:deleted_ids)
                               AND status = 'uploaded';
DELETE FROM collections      WHERE id IN (:deleted_ids) AND sync_state = 'synced';
-- transfers: the same, with transfer_items; other tables: one line each
DELETE FROM expenses         WHERE id IN (:deleted_ids) AND sync_state = 'synced';
DELETE FROM center_balances  WHERE center_id IN (:deleted_ids);   -- its key is center_id
```

The same `ON CONFLICT … WHERE sync_state = 'synced'` shape serves every record table with a `sync_state` column. `transfer_items`, `day_closes`, `center_balances` and `stock` have none: use plain `INSERT OR REPLACE`.

### Step 5 — the cursor, then commit

```sql
INSERT OR REPLACE INTO sync_meta (key, value) VALUES
  ('cursor', :cursor), ('scope_key', :scope_key), ('last_bootstrap_at', :server_time);
COMMIT;
```

Then call again with the new cursor while `hasMore` is `true`.

### Scope reset

The account gained or lost a center or role (`scopeKey` changed), or the cursor was refused. Send the outbox until it is empty first, so nothing the agent did is lost.

```sql
BEGIN;
DELETE FROM my_roles; DELETE FROM my_centers;
DELETE FROM centers; DELETE FROM items; DELETE FROM center_channels; DELETE FROM center_items;
DELETE FROM vehicles; DELETE FROM mrf_people; DELETE FROM ragpickers; DELETE FROM external_labour;
DELETE FROM expense_categories; DELETE FROM center_people; DELETE FROM destinations;
DELETE FROM transfer_vehicles;
DELETE FROM collections; DELETE FROM collection_items; DELETE FROM expenses;
DELETE FROM cash_requests; DELETE FROM category_requests; DELETE FROM transfers;
DELETE FROM transfer_items; DELETE FROM tasks; DELETE FROM requests; DELETE FROM wallet_entries;
DELETE FROM day_closes; DELETE FROM notifications; DELETE FROM center_balances; DELETE FROM stock;
DELETE FROM photos WHERE status = 'uploaded';
DELETE FROM sync_meta WHERE key IN ('cursor', 'scope_key');
COMMIT;
-- then GET /bootstrap with no since
```

### Sign-out, and a different person signing in

```sql
-- Before signing out: warn when anything is unsent
SELECT COUNT(*) FROM outbox;

-- On sign-in, compare with the stored user
SELECT value FROM sync_meta WHERE key = 'user_id';
```

A different `user_id` than stored, or a confirmed sign-out: run the scope reset, then also `DELETE FROM outbox; DELETE FROM outbox_photos; DELETE FROM photos; DELETE FROM sync_meta;` and delete the local photo files.

### Ageing out: nothing to run

The server keeps the phone inside its window: 7 days of records for an agent and 30 with a supervisor role, plus whatever is still open. Once a day it sends closed rows that aged out as ordinary `deletes`. A closed row older than the window that changes also comes as a delete. The app runs **no clean-up by date**. Step 4 above already does everything: deletes skip unsent rows, and deleting a collection or transfer takes its items and photos with it.

## Outbox and photos

Every write the user makes lands in SQLite first, marked `pending`, with an outbox item in the **same transaction**. A sender drains the outbox one item at a time, oldest first. Photos upload on their own track; an item that needs photos waits for them.

### Queue a write

```sql
BEGIN;
-- 1. the row itself (any table), marked pending
INSERT OR REPLACE INTO expenses (id, center_id, user_id, user_name, category_id, amount, note,
  status, number, receipt_photo_urls, created_at, updated_at, sync_state)
VALUES (:id, :center, :me, :my_name, :category_id, :amount, :note,
  'PENDING', NULL, '[]', :now, :now, 'pending');

-- 2. the outbox item; photos in the body are local photo ids
INSERT INTO outbox (method, path, body, entity, entity_id, kind, refs, status, created_at)
VALUES ('PUT', '/expenses/' || :id, :body_json, 'expenses', :id, 'create', :refs_json, 'queued', :now);

-- 3. the photos it must wait for (skip for a draft save)
INSERT INTO outbox_photos (outbox_seq, photo_id) VALUES (last_insert_rowid(), :photo_id);
COMMIT;
```

### Merge before queueing a collection write

```sql
-- A draft save while an unsent one exists: replace its body instead of adding a second item
UPDATE outbox SET body = :body_json, created_at = created_at
WHERE entity = 'collections' AND entity_id = :id AND kind = 'draft_save' AND status = 'queued';
-- (changes() = 0 → insert a new draft_save item)

-- A submit: drop the unsent draft saves, then queue the submit
DELETE FROM outbox
WHERE entity = 'collections' AND entity_id = :id AND kind = 'draft_save' AND status = 'queued';

-- A discard: drop the unsent saves and queue DELETE /collections/{id}.
-- If the draft never reached the server the answer is still 204, so always sending it is safe.
DELETE FROM outbox
WHERE entity = 'collections' AND entity_id = :id AND kind = 'draft_save' AND status = 'queued';
```

### Send the next item

```sql
-- The oldest item. If it still waits for photos, stop: order matters more than speed.
SELECT o.*,
       (SELECT COUNT(*) FROM outbox_photos op JOIN photos p ON p.id = op.photo_id
        WHERE op.outbox_seq = o.seq AND p.status <> 'uploaded') AS photos_waiting
FROM outbox o
WHERE o.status = 'queued' AND (o.next_attempt_at IS NULL OR o.next_attempt_at <= :now)
ORDER BY o.seq
LIMIT 1;

UPDATE outbox SET status = 'sending' WHERE seq = :seq;

-- Swap local photo ids in the body for their URLs just before sending
SELECT id, remote_url FROM photos WHERE id IN (:photo_ids_in_body);
```

### Handle the answer

```sql
-- 2xx, or 409 NOT_PENDING / ALREADY_CLOSED (someone already did it): done
BEGIN;
DELETE FROM outbox_photos WHERE outbox_seq = :seq;
DELETE FROM outbox WHERE seq = :seq;
-- write what the server answered, then mark synced once nothing else for this
-- record is waiting. The answer's `number` is the reference number the server just
-- gave: copy it for expenses, cash_requests, category_requests, transfers, tasks,
-- requests, ragpickers, mrf_people and vehicles (the same UPDATE, that table's name).
-- If the answer is lost, the next /bootstrap brings the row with its number anyway.
UPDATE expenses SET number = :number, sync_state = 'synced'
WHERE id = :id
  AND NOT EXISTS (SELECT 1 FROM outbox WHERE entity = 'expenses' AND entity_id = :id);
COMMIT;

-- No network, timeout or 5xx: try again later (30 s, 2 min, 10 min, then every 30 min)
UPDATE outbox SET status = 'queued', attempts = attempts + 1,
                  last_error = :error, next_attempt_at = :next_try
WHERE seq = :seq;

-- 409 CANCELLED (task complete), DRAFT_DISCARDED (draft save), ALREADY_SUBMITTED (draft save
-- or discard) or REJECTED (transfer handover): the record moved on while this waited.
-- Not failed: take the server's state and drop the write (16 Oct 2026 entry).

-- Any other 4xx: it will never succeed as it is. Park it for the user.
UPDATE outbox SET status = 'failed', last_error = :code_and_message WHERE seq = :seq;
UPDATE expenses SET sync_state = 'failed' WHERE id = :id;   -- the record it belongs to
```

A failed item blocks the items after it **for the same record** only; others carry on:

```sql
SELECT o.* FROM outbox o
WHERE o.status = 'queued'
  AND NOT EXISTS (SELECT 1 FROM outbox f
                  WHERE f.status = 'failed' AND f.entity = o.entity AND f.entity_id = o.entity_id)
ORDER BY o.seq LIMIT 1;
```

### Photos

```sql
-- Taken: keep the file, record it, with when and where (23 Dec 2026; null without a fix)
INSERT INTO photos (id, owner_table, owner_id, field, purpose, content_type, local_path,
                    status, size_bytes, created_at, captured_at, gps_lat, gps_lng, gps_accuracy_m)
VALUES (:photo_id, 'collection_items', :line_id, 'item', 'COLLECTION_LINE', 'image/jpeg',
        :path, 'local', :size, :now, :now, :lat, :lng, :accuracy_m);
-- A fix asked for at the shutter that arrives a few seconds later: only while nothing was sent
UPDATE photos SET gps_lat = :lat, gps_lng = :lng, gps_accuracy_m = :accuracy_m
WHERE id = :photo_id AND status = 'local' AND gps_lat IS NULL;

-- Uploader: up to 20 waiting photos for one POST /uploads/batch; each goes with its capturedAt and gps
SELECT id, purpose, content_type, size_bytes, captured_at, gps_lat, gps_lng, gps_accuracy_m FROM photos
WHERE status IN ('local', 'failed') ORDER BY created_at LIMIT 20;
UPDATE photos SET status = 'uploading' WHERE id IN (:ids);

-- After each PUT of the bytes succeeds
UPDATE photos SET status = 'uploaded', remote_url = :file_url, uploaded_at = :now WHERE id = :id;
-- A PUT that failed, or an upload URL that expired: back in the queue
UPDATE photos SET status = 'failed' WHERE id = :id;

-- Show a photo: the local file while it exists, otherwise the URL
SELECT COALESCE(local_path, remote_url) FROM photos WHERE owner_table = :t AND owner_id = :id;

-- Clean-up: free the files of photos whose record is on the server
SELECT p.id, p.local_path FROM photos p
WHERE p.status = 'uploaded' AND p.local_path IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM outbox_photos op WHERE op.photo_id = p.id);
UPDATE photos SET local_path = NULL WHERE id IN (:ids);   -- after deleting the files
```

## Agent screens

Each screen reads SQLite only. Each action writes the row as `pending` and queues its outbox item (Outbox section), in one transaction. `:center` is the center picked in the app; `:week_start` is the start of the IST day 6 days ago, in UTC.

### Home

```sql
-- Today's collections and weight at this center (mine); rejected ones are left out (30 Dec 2026)
SELECT COUNT(DISTINCT c.id) AS collections,
       COALESCE(SUM(CASE WHEN i.unit_code = 'KG' THEN ci.verified_qty END), 0) AS kg
FROM collections c
LEFT JOIN collection_items ci ON ci.collection_id = c.id
LEFT JOIN items i ON i.id = ci.item_id
WHERE c.agent_id = :me AND c.center_id = :center
  AND c.status NOT IN ('DRAFT', 'REJECTED') AND c.collected_at >= :today_start_utc;

-- Open tasks, drafts, rejected collections to fix
SELECT (SELECT COUNT(*) FROM tasks       WHERE assigned_to = :me AND status = 'PENDING') AS tasks,
       (SELECT COUNT(*) FROM collections WHERE agent_id = :me AND status = 'DRAFT')      AS drafts,
       (SELECT COUNT(*) FROM collections WHERE agent_id = :me AND status = 'REJECTED')   AS to_fix;
```

Wallet balance: see Wallet below.

### New collection — step 1 (who handed it over)

```sql
-- Which channels this center runs, whether each shows prices and takes payment, and
-- whether this agent must give the D2D driver's name and photos (their own setting, 23 Dec 2026),
-- and the weight gap allowed (the centre's)
SELECT channel, show_price, takes_payment, giver_name_required, photos_required, weight_gap_percent
FROM center_channels WHERE center_id = :center;

-- D2D: this center's vans plus the shared fleet
SELECT id, plate_number, type_name, driver_name FROM vehicles
WHERE is_active = 1 AND (center_id = :center OR center_id IS NULL)
ORDER BY plate_number;

-- MRF: the MRF supervisor printed on the slip, and the labourers for "Given by"
SELECT id, name, phone FROM mrf_people
WHERE center_id = :center AND is_active = 1 AND role = 'SUPERVISOR';
SELECT id, name, phone FROM mrf_people
WHERE center_id = :center AND is_active = 1 AND role = 'LABOUR' ORDER BY name;

-- Ramp: pick a ragpicker (search by name or either number; phone may be null, 23 Dec 2026)
SELECT id, name, phone, alt_phone, alt_phone_relation, photo_url FROM ragpickers
WHERE center_id = :center AND is_active = 1
  AND (:q IS NULL OR name LIKE '%' || :q || '%' OR phone LIKE '%' || :q || '%'
       OR alt_phone LIKE '%' || :q || '%')
ORDER BY name;
```

No MRF supervisor row → do not start an MRF collection (the slip prints the supervisor); say so before the agent starts. A collection made before the supervisor was removed is still accepted by the server (since 30 Dec 2026; it answered `409 NO_MRF_SUPERVISOR` before).

### New collection — step 3 (items)

```sql
-- The items this center offers on this channel, in the saved order, with today's rate
SELECT i.id, i.name, i.unit_code, i.unit_name, i.colour, i.image_url, i.material_type,
       CASE WHEN ch.show_price = 1 THEN ci.rate END AS rate
FROM center_items ci
JOIN items i            ON i.id = ci.item_id
JOIN center_channels ch ON ch.center_id = ci.center_id AND ch.channel = ci.channel
WHERE ci.center_id = :center AND ci.channel = :channel AND ci.is_selected = 1
  AND i.is_active = 1                   -- never offer a switched-off material (12 Oct 2026)
ORDER BY ci.sort_order;
```

Line amount = `ROUND(verified_qty × rate, 2)`; `rate` and `amount` stay null when prices are hidden.

**Adding and removing materials on this step (23 Dec 2026).** New collection no longer has the “Select Waste Items” step. The step opens with the ticked materials above; "Add another material" offers every other active one, for this collection only (never write `center_items` or queue `PUT /item-config` from here); each line can be removed; a line with no declared weight is not saved.

```sql
-- "Add another material": everything active that is not on the collection now, the centre's own first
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
ORDER BY ci.is_selected DESC, i.name;
```

**The weight gap (23 Dec 2026).** Where `center_channels.weight_gap_percent` is set for the type, a line whose |collected − verified| ÷ collected × 100 (to one decimal) is more than it disables Next and Submit until a figure is corrected; Save draft stays allowed.

**Item pictures.** `image_url` is the picture an admin set for the item: show it as the small thumbnail beside the item name on this step, and open it full size on tap. It is a public link, so download it after each `/bootstrap` (again only when the URL changes) and show the saved copy, so it works offline. When `image_url` is `null`, show the item's `colour` instead.

### Save a draft

```sql
BEGIN;
INSERT OR REPLACE INTO collections (id, center_id, agent_id, agent_name, channel, status,
  vehicle_id, mrf_person_id, ragpicker_id, given_by_name, paid_by, takes_payment,
  total_amount, handover_photo_urls, updated_at, sync_state)
VALUES (:id, :center, :me, :my_name, :channel, 'DRAFT', :vehicle_id, :mrf_person_id,
  :ragpicker_id, :given_by_name, :paid_by, :takes_payment, :total, :handover_urls, :now, 'pending');
DELETE FROM collection_items WHERE collection_id = :id;
INSERT INTO collection_items (id, collection_id, item_id, qty, verified_qty, rate, amount,
  photo_urls, sort_order) VALUES (…);                                -- per line
-- outbox: PUT /collections/{id}, kind 'draft_save' (merge rule applies)
COMMIT;
```

### Slip numbers

The slip number is the one reference number the phone makes itself. The slip is printed or shared with the giver the moment Submit is pressed, usually with no signal, so its number cannot wait for the server. Every other number (`AAN-EXP-…`, `AAN-TRF-…`) comes from the server and reads "Not synced yet" until it arrives.

`AAN-261008-07-012`, read left to right:

| Part | Example | Comes from | Rule |
| --- | --- | --- | --- |
| Centre code | `AAN` | `centers.code` | 2–6 capital letters or digits, set by the admin. Null: the centre cannot record yet. |
| Date | `261008` | `collected_at` as an **IST** calendar day, `YYMMDD` | IST whatever the phone's time zone: 23:59 IST is still today, 00:00 IST starts a new day. |
| Agent number | `07` | `my_centers.agent_number` | Given by the server when the user is placed at the centre: 01–99, never reused, different at each centre. |
| Count | `012` | `my_centers.slip_last_count + 1` | This agent's slips at this centre that IST day, from 001 to 999. |

It is unique without the network: two agents at one centre differ in agent number, one agent's count only goes up, and the date separates the days.

**When it is made, and why it never changes**

- Made once, at the **first Submit**. Save draft makes none (`slip_number` stays null), so a discarded draft uses no number.
- Fixed from then on. An outbox retry resends the same number; a rejected collection is resubmitted with the same number and the same `collected_at` (the server refuses another: `SLIP_NUMBER_CHANGED`); a reprint shows the same.
- The count never goes back. If a submit is refused (a 4xx parked in the outbox), its number stays used: fix the collection and send it again with that number.
- One counter per centre: an agent at two centres has two agent numbers and two counts.

**Keeping the count across reinstalls.** `me.centers[].slipCounter` in `/bootstrap` (`date`, `lastCount`) is the highest count the server holds for this agent at that centre today. Step 2 stores it in `slip_date` / `slip_last_count`, keeping the higher of the phone's figure and the server's for the same day, because a slip printed offline may not have reached the server yet. A new or reinstalled phone therefore carries on at 013, not 001.

**The one repeat.** The same agent on two phones, both offline, on the same day, can print one number twice. The server accepts both and flags the second (`duplicateSlipNumber`) for the admin to look at. Keep one phone per agent.

**Block Submit, and say why, when:**

- `centers.code` is null: "This centre has no code yet. Ask the admin."
- `my_centers.agent_number` is null: "You are not set up to record at this centre yet. Ask the admin."
- the next count would be 1000: "999 slips is the daily limit at this centre."

**What the server checks** on a first submit: `422`, field `slipNumber`. Each one is a bug in the app, not something the agent can fix, so park it.

| Code | Means |
| --- | --- |
| `INVALID_SLIP_NUMBER` | Not in the `CODE-YYMMDD-NN-NNN` shape, or an impossible date |
| `SLIP_CENTER_MISMATCH` | The code is not this centre's |
| `SLIP_AGENT_MISMATCH` | The agent number is not this user's at this centre |
| `SLIP_DATE_MISMATCH` | The date is not `collectedAt`'s IST day: build both from the same instant |

**Test cases.** The backend runs the same ones (`docs/contracts/slip-number-vectors.json`); run them in the app's tests too.

| Inputs | Slip number |
| --- | --- |
| PAL, 17 Sep 2026, agent 7, count 12 | `PAL-260917-07-012` |
| AAN, 5 Jan 2026, agent 1, count 1 | `AAN-260105-01-001` |
| SRT01, 31 Dec 2027, agent 99, count 999 | `SRT01-271231-99-999` |
| Submit at `2026-09-17T18:29:59.999Z` (23:59:59 IST) | date `260917` |
| Submit at `2026-09-17T18:30:00.000Z` (00:00 IST) | date `260918`, count back to 001 |

Not valid: `PAL-260917-7-012` (agent needs two digits), `pal-260917-07-012` (capitals only), `PAL-261340-07-012` (no such date), `PAL-260917-00-012` (agents start at 01), `PAL-260917-07-000` (counts start at 001), `P-260917-07-012` (code is 2–6 characters).

### Submit (prints the slip)

```sql
BEGIN;
-- 1. The next slip number (rules under Slip numbers above). :now_utc is the instant
--    Submit was pressed: the same value goes in collected_at and the body's collectedAt.
SELECT c.code, m.agent_number,
       strftime('%Y-%m-%d', :now_utc, '+5 hours', '+30 minutes') AS today_ist,
       strftime('%y%m%d',   :now_utc, '+5 hours', '+30 minutes') AS yymmdd,
       CASE WHEN m.slip_date = strftime('%Y-%m-%d', :now_utc, '+5 hours', '+30 minutes')
            THEN m.slip_last_count + 1 ELSE 1 END AS next_count
FROM my_centers m JOIN centers c ON c.id = m.center_id
WHERE m.center_id = :center;
-- code NULL, agent_number NULL or next_count > 999: ROLLBACK and say why (Slip numbers).
SELECT printf('%s-%s-%02d-%03d', :code, :yymmdd, :agent_number, :next_count) AS slip_number;

-- 2. Use the count up in the same transaction, so a crash can never hand it out twice
UPDATE my_centers SET slip_date = :today_ist, slip_last_count = :next_count
WHERE center_id = :center;

-- 3. Door to door, the name optional for this agent and left empty: make one from the slip
--    number, 'Driver 07-012' (23 Dec 2026). Otherwise the typed name, trimmed.
SELECT CASE
         WHEN :channel = 'D2D' AND TRIM(COALESCE(:typed_name, '')) = ''
              AND (SELECT giver_name_required FROM center_channels
                   WHERE center_id = :center AND channel = 'D2D') = 0
         THEN printf('Driver %02d-%03d', :agent_number, :next_count)
         ELSE NULLIF(TRIM(COALESCE(:typed_name, '')), '')
       END AS given_by_name;

-- 4. The collection
UPDATE collections
SET status = 'SUBMITTED', slip_number = :slip_number, collected_at = :now_utc,
    given_by_name = :given_by_name,                     -- the typed or the made-up name (23 Dec 2026)
    total_amount = :total, paid_by = :paid_by,          -- CASH | UPI | PENDING (18 Dec 2026)
    paid_at = NULL, rejection_reason = NULL, updated_at = :now_utc, sync_state = 'pending'
WHERE id = :id;
-- lines rewritten as in Save a draft
-- outbox: POST /collections/{id}/submit, kind 'submit', waiting on every photo;
--         the body's givenByName is :given_by_name
COMMIT;
-- Print or share the slip only after COMMIT. Report each print (PUT /collection-prints/{id});
-- the second and later prints say "Duplicate copy N" (18 Dec 2026).
```

A rejected collection is resubmitted the same way, **keeping its slip number and `collected_at`**, and only once something in it was changed (29 Dec 2026: sent again unchanged it stays rejected): skip the slip query and the `my_centers` update. An empty optional name is made from the slip number it already has: `'Driver ' || substr(slip_number, -6)`.

### Records

```sql
-- History: last 7 days, newest first
SELECT c.*, (SELECT COUNT(*) FROM collection_items WHERE collection_id = c.id) AS lines
FROM collections c
WHERE c.agent_id = :me AND c.status <> 'DRAFT' AND c.collected_at >= :week_start
  AND (:channel IS NULL OR c.channel = :channel)
  AND (:q IS NULL OR c.slip_number LIKE '%' || :q || '%')
ORDER BY c.collected_at DESC;

-- Drafts
SELECT * FROM collections WHERE agent_id = :me AND status = 'DRAFT' ORDER BY updated_at DESC;

-- One collection, with its lines
SELECT * FROM collections WHERE id = :id;
SELECT ci.*, i.name, i.unit_code, i.unit_name
FROM collection_items ci JOIN items i ON i.id = ci.item_id
WHERE ci.collection_id = :id ORDER BY ci.sort_order;
```

Discard a draft: `DELETE` it and its lines locally, then queue `DELETE /collections/{id}`.

### Configure material list

Since 23 Dec 2026 this is its own screen, opened from the home menu, not a step of New collection. It decides which materials the items step opens with, and their order.

```sql
-- One tab: PLASTIC, or NON_PLASTIC (which also holds MIXED)
SELECT i.id, i.name, i.colour, ci.is_selected, ci.sort_order
FROM center_items ci JOIN items i ON i.id = ci.item_id
WHERE ci.center_id = :center AND ci.channel = :channel
  AND i.is_active = 1                   -- 12 Oct 2026
  AND (CASE WHEN :tab = 'PLASTIC' THEN i.material_type = 'PLASTIC'
            ELSE i.material_type IN ('NON_PLASTIC', 'MIXED') END)
ORDER BY ci.is_selected DESC, ci.sort_order;

-- Save the tab: every row of it, in the order shown
UPDATE center_items SET is_selected = :sel, sort_order = :pos, sync_state = 'pending'
WHERE center_id = :center AND channel = :channel AND item_id = :item_id;   -- per item
-- outbox: PUT /item-config with centerId, collectionChannel, tab and items (the whole list)
```

### Ragpicker directory

```sql
SELECT * FROM ragpickers
WHERE center_id = :center AND is_active = :active_tab          -- 1 Active, 0 Deactivated
  AND (:q IS NULL OR name LIKE '%' || :q || '%' OR phone LIKE '%' || :q || '%'
       OR alt_phone LIKE '%' || :q || '%')                      -- either number (23 Dec 2026)
ORDER BY name;

-- Name already used at this center? (the server refuses it with DUPLICATE_NAME)
SELECT 1 FROM ragpickers WHERE center_id = :center AND name = :name AND id <> :id;

-- Can it be deactivated? Not while a draft or rejected collection names them
SELECT 1 FROM collections WHERE ragpicker_id = :id AND status IN ('DRAFT', 'REJECTED');
```

Add or edit: `INSERT OR REPLACE` the row with `sync_state = 'pending'`, queue `PUT /ragpickers/{id}` (or `PATCH`). Since 23 Dec 2026 the mobile is optional and the form has an alternative number with whose it is (`alt_phone`, `alt_phone_relation`); a number is removed by sending it as an empty string. Deactivate: `UPDATE ragpickers SET is_active = 0, sync_state = 'pending'`, queue `POST /ragpickers/{id}/status`.

### External labour (24 Dec 2026)

The Ragpicker Directory's second list (the chip "External labour"): outside workers the centre hires, kept for record only. Never a giver: no collection form reads this table. No zone.

```sql
SELECT * FROM external_labour
WHERE center_id = :center AND is_active = :active_tab          -- 1 Active, 0 Deactivated
  AND (:q IS NULL OR name LIKE '%' || :q || '%' OR number LIKE '%' || :q || '%'
       OR phone LIKE '%' || :q || '%' OR alt_phone LIKE '%' || :q || '%'
       OR contractor LIKE '%' || :q || '%')
ORDER BY name;

-- Name already used among this centre's external labour? (the server refuses it with DUPLICATE_NAME)
SELECT 1 FROM external_labour WHERE center_id = :center AND name = :name AND id <> :id;
```

Add or edit: `INSERT OR REPLACE` the row with `sync_state = 'pending'`, queue `PUT /external-labour/{id}` (or `PATCH`). The form is the ragpicker's without a zone, plus `contractor` (who supplied them, up to 120 characters); the mobile, the alternative number and the contractor are removed by sending an empty string. Deactivate or activate: `UPDATE external_labour SET is_active = :is_active, sync_state = 'pending'`, queue `POST /external-labour/{id}/status`; never blocked, since nothing points at an external labourer. Everything in full is in the entry of 24 Dec 2026.

### Wallet

**"Today's movement" below is the query of 30 Dec 2026**: it counts each entry on the day the office counts it on (`counts_on`), and a refund only with the payment it undoes, so spent and paid out never go below zero. It replaced the query of 30 Oct 2026.

```sql
-- Balance now: the server's figure minus what the phone spent and has not sent yet
SELECT b.balance
  - COALESCE((SELECT SUM(amount) FROM expenses
              WHERE center_id = b.center_id AND sync_state = 'pending'), 0)
  - COALESCE((SELECT SUM(c.total_amount) FROM collections c          -- 18 Dec 2026: Pending left out
              WHERE c.center_id = b.center_id AND c.takes_payment = 1
                AND c.paid_by IN ('CASH', 'UPI')
                AND EXISTS (SELECT 1 FROM outbox o
                            WHERE o.entity = 'collections' AND o.entity_id = c.id
                              AND o.kind IN ('submit', 'pay') AND o.status IN ('queued', 'sending'))), 0)
    AS balance_now
FROM center_balances b WHERE b.center_id = :center;

-- Today's movement: the entries the office counts on today (30 Dec 2026). A refund counts
-- today only when the payment it undoes also counts on today. Rows synced before
-- counts_on existed fall back to the IST day they were made. :today = today's IST date.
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

-- History, with what each entry was for
SELECT w.*, c.slip_number, e.number AS expense_number
FROM wallet_entries w
LEFT JOIN collections c ON c.id = w.collection_id
LEFT JOIN expenses e    ON e.id = w.expense_id
WHERE w.center_id = :center ORDER BY w.created_at DESC;

-- Cash sent and not yet confirmed (show Confirm)
SELECT * FROM wallet_entries
WHERE center_id = :center AND kind = 'TOP_UP' AND confirmed_at IS NULL;
```

Confirm: `UPDATE wallet_entries SET confirmed_at = :now, sync_state = 'pending'`, queue `POST /wallet/entries/{id}/confirm`.

### Expenses, cash and categories

```sql
-- Categories to pick from (approved only)
SELECT id, name FROM expense_categories
WHERE center_id = :center AND is_active = 1 ORDER BY name;

-- Categories I asked for: waiting ones, and decided ones with who decided and why
SELECT name, reason, status, decided_by_name, decided_at, decision_reason, created_at
FROM category_requests WHERE center_id = :center AND requested_by = :me
ORDER BY created_at DESC;

-- My expenses
SELECT e.*, k.name AS category_name FROM expenses e
LEFT JOIN expense_categories k ON k.id = e.category_id
WHERE e.user_id = :me AND e.center_id = :center
  AND (:status IS NULL OR e.status = :status)
ORDER BY e.created_at DESC;

-- My cash requests
SELECT * FROM cash_requests WHERE requested_by = :me AND center_id = :center
ORDER BY created_at DESC;
```

Block an expense larger than `balance_now` before queueing it: the server refuses it (`OVER_BALANCE`). Log an expense → `PUT /expenses/{id}`; ask for cash → `PUT /cash-requests/{id}`; ask for a category → `PUT /expense-categories/requests/{id}`.

### Transfers

```sql
-- Stock in hand: server figure plus what the phone collected and has not sent
SELECT s.item_id, i.name, i.unit_code,
       SUM(s.qty) + COALESCE((SELECT SUM(ci.verified_qty)
                              FROM collection_items ci JOIN collections c ON c.id = ci.collection_id
                              WHERE c.center_id = s.center_id AND ci.item_id = s.item_id
                                AND c.sync_state = 'pending' AND c.status = 'SUBMITTED'), 0) AS qty_now
FROM stock s JOIN items i ON i.id = s.item_id
WHERE s.center_id = :center AND s.stage = 'RM'
GROUP BY s.item_id ORDER BY qty_now DESC;

-- Free to send (8 Oct 2026, part 2): in hand, less what this center's open transfers
-- (waiting or approved, not yet loaded) already ask for. The server refuses a request
-- above it with OVER_STOCK, so use qty_free as the most the agent can type.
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
)
SELECT h.item_id, i.name, i.unit_code, h.qty_now,
       COALESCE(p.qty, 0) AS qty_promised,
       MAX(h.qty_now - COALESCE(p.qty, 0), 0) AS qty_free
FROM in_hand h JOIN items i ON i.id = h.item_id
LEFT JOIN promised p ON p.item_id = h.item_id
ORDER BY h.qty_now DESC;

-- Transfer list, by tab
SELECT t.*, (SELECT COUNT(*) FROM transfer_items WHERE transfer_id = t.id) AS lines
FROM transfers t
WHERE t.center_id = :center AND t.status IN (:statuses)   -- e.g. ('APPROVED') for "Ready to send"
ORDER BY t.requested_at DESC;

-- One transfer, with its lines
SELECT ti.*, i.name, i.unit_code FROM transfer_items ti JOIN items i ON i.id = ti.item_id
WHERE ti.transfer_id = :id;

-- A dispatched transfer: what the agent recorded (see 8 Oct 2026 below)
SELECT vehicle_plate, driver_name, handed_over_at, dispatched_weight, bale_count,
       vehicle_photo_urls, weighbridge_photo_urls
FROM transfers WHERE id = :id;
```

Raise → `PUT /transfers/{id}`: one item, a quantity no more than `qty_now`, and `estimatedExpense` once for the request. Dispatch, once `APPROVED` → the agent fills **Vehicle Details** then **Weighbridge**, and **Submit Transfer** queues one `POST /transfers/{id}/handover`; locally set `status = 'DISPATCHED'`, `handed_over_at`, `vehicle_plate`, `driver_name`, `dispatched_weight`, `bale_count` and each line's `dispatched_qty`. The dispatch form has no time to fill in: `handed_over_at` (sent as `handedOverAt`) is the moment Submit Transfer is pressed, and "Loaded at" is only a label showing it afterwards (30 Dec 2026). The full steps and queries are under *8 Oct 2026* below.

**Free stock and changes after approval** (*8 Oct 2026, part 2* below). A request may ask for no more than `qty_free`; above it the server answers `OVER_STOCK` with the figures in the message. An approved transfer can still be changed (destination, truck time) or cancelled from the web until the truck is loaded: a cancelled one arrives as `REJECTED` with `rejection_reason` starting "Cancelled after approval:".

**The arranged truck** (*8 Oct 2026, part 4*). An approved transfer carries the truck the supervisor arranged: `planned_vehicle_number`, `planned_vehicle_ownership`, `transporter_name` (the agent's `transfer_fee` is always null). Show it on the approved card ("Truck GJ-05-EE-1001 expected 10 Oct, 10:00"), and open Vehicle Details with the number already filled in. The agent changes it if a different truck came: that is accepted and flagged (`vehicle_differs`).

### Tasks and requests

```sql
SELECT * FROM tasks WHERE assigned_to = :me
ORDER BY CASE status WHEN 'PENDING' THEN 0 ELSE 1 END,
         CASE priority WHEN 'HIGH' THEN 0 WHEN 'NORMAL' THEN 1 ELSE 2 END, created_at DESC;

SELECT * FROM requests WHERE created_by = :me ORDER BY created_at DESC;
```

Complete a task → `UPDATE tasks SET status = 'COMPLETED', completed_at = :now, sync_state = 'pending'`, queue `POST /tasks/{id}/complete`. Raise a request (with its required follow-up time, 12 Oct 2026) → insert with `status = 'OPEN'`, queue `PUT /requests/{id}`.

### Close the day

```sql
-- Already closed today?
SELECT closed_by_name, closed_at FROM day_closes WHERE center_id = :center AND date = :today;

-- Lock time and my own open drafts (a reminder only: drafts no longer stop the close, 30 Oct 2026)
SELECT eod_lock_time FROM centers WHERE id = :center;
SELECT COUNT(*) FROM collections WHERE center_id = :center AND agent_id = :me AND status = 'DRAFT';
```

Closing is online only: `GET /centers/{id}/day-close` for the summary, then `POST` to close.

## Supervisor screens

A supervisor sees everyone's records at their centers (never anyone's drafts). Every query is bound to `my_centers`; `:center` narrows to one when the screen has a center picker. `:month_start` is the start of the IST day 29 days ago, in UTC.

### Home

**Replaced by the entry of 29 Oct 2026**, which covers every tile on the screen and reads the active centre rather than all of `my_centers`. The queries below are kept only to show what changed.

```sql
-- Waiting for verification
SELECT COUNT(*) FROM collections
WHERE center_id IN (SELECT center_id FROM my_centers) AND status = 'SUBMITTED';

-- Approvals waiting: expenses, cash requests, category requests
SELECT (SELECT COUNT(*) FROM expenses          WHERE center_id IN (SELECT center_id FROM my_centers) AND status = 'PENDING')
     + (SELECT COUNT(*) FROM cash_requests     WHERE center_id IN (SELECT center_id FROM my_centers) AND status = 'PENDING')
     + (SELECT COUNT(*) FROM category_requests WHERE center_id IN (SELECT center_id FROM my_centers) AND status = 'PENDING');

-- Transfers waiting for a decision
SELECT COUNT(*) FROM transfers
WHERE center_id IN (SELECT center_id FROM my_centers) AND status = 'REQUESTED';

-- Transports today: received / raised
SELECT SUM(status = 'RECEIVED'), COUNT(*) FROM transfers
WHERE center_id IN (SELECT center_id FROM my_centers) AND requested_at >= :today_start_utc;

-- Open tasks and open requests
SELECT (SELECT COUNT(*) FROM tasks    WHERE center_id IN (SELECT center_id FROM my_centers) AND status = 'PENDING'),
       (SELECT COUNT(*) FROM requests WHERE center_id IN (SELECT center_id FROM my_centers) AND status = 'OPEN');
```

### Verification — pending and verified

The search (30 Dec 2026) looks for the text typed in the slip number, the document number, the agent's name, who handed it over and the vehicle's number. `:q` is that text, trimmed; null when the box is empty.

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

-- One collection: as for the agent, plus who handed it over
SELECT c.*, v.plate_number, m.name AS mrf_person_name, r.name AS ragpicker_name, r.photo_url
FROM collections c
LEFT JOIN vehicles v   ON v.id = c.vehicle_id
LEFT JOIN mrf_people m ON m.id = c.mrf_person_id
LEFT JOIN ragpickers r ON r.id = c.ragpicker_id
WHERE c.id = :id;
```

```sql
-- Approve
UPDATE collections SET status = 'APPROVED', verified_by_name = :my_name, verified_at = :now,
                       sync_state = 'pending'
WHERE id = :id;                                    -- outbox: POST /collections/{id}/approve
-- Several at once (Select / Select all): see the entry of 18 Dec 2026; Select all also leaves out
-- photo_away = 1 (entry of 23 Dec 2026 on photos)

-- Reject (reason of at least 3 characters; the agent sees it as written)
UPDATE collections SET status = 'REJECTED', rejection_reason = :reason, rejection_remarks = :remarks,
                       verified_by_name = :my_name, verified_at = :now, sync_state = 'pending'
WHERE id = :id;                                    -- outbox: POST /collections/{id}/reject
```

A rejection gives the stock and the payment back on the server; the next `/bootstrap` brings the new balance and stock.

### Approvals and claims (expenses, cash, categories)

```sql
-- Expenses waiting
SELECT e.*, k.name AS category_name, ce.name AS center_name
FROM expenses e
LEFT JOIN expense_categories k ON k.id = e.category_id
JOIN centers ce ON ce.id = e.center_id
WHERE e.center_id IN (SELECT center_id FROM my_centers) AND e.status = 'PENDING'
ORDER BY e.created_at;

-- Cash requests waiting, with the center's balance beside each
SELECT r.*, b.balance FROM cash_requests r
LEFT JOIN center_balances b ON b.center_id = r.center_id
WHERE r.center_id IN (SELECT center_id FROM my_centers) AND r.status = 'PENDING'
ORDER BY r.created_at;

-- Category requests waiting
SELECT * FROM category_requests
WHERE center_id IN (SELECT center_id FROM my_centers) AND status = 'PENDING';
```

| Action | Local write | Outbox |
| --- | --- | --- |
| Approve / reject an expense | `UPDATE expenses SET status = :outcome, decided_by_name = :my_name, decision_reason = :reason, decision_remarks = :remarks, sync_state = 'pending'` | `POST /expenses/{id}/decide` (reason required when rejecting) |
| Approve / refuse cash | `UPDATE cash_requests SET status = :outcome, decided_by_name = :my_name, decision_note = :reason, decision_remarks = :remarks, sync_state = 'pending'` | `POST /cash-requests/{id}/decide` (optional `amount` sent) |
| Approve / refuse a category | `UPDATE category_requests SET status = :outcome, sync_state = 'pending'` | `POST /expense-categories/requests/{id}/decide` |

### Transfers

```sql
-- Transfer Requests list: one row per transfer with its item (one item per transfer).
-- :statuses by tab: Pending ('REQUESTED') · Approved ('APPROVED') · Dispatched ('DISPATCHED')
--                   · Closed ('RECEIVED','REJECTED') · All (every status)
SELECT t.id, t.number, t.type, t.status, t.center_id, ce.name AS center_name,
       t.destination_name, t.truck_expected_at, t.requested_by_name, t.requested_at,
       t.planned_vehicle_number, t.vehicle_differs, t.rejection_reason,
       ti.item_id, i.name AS item_name, i.unit_code, i.colour, ti.qty, ti.dispatched_qty
FROM transfers t
JOIN centers ce ON ce.id = t.center_id
LEFT JOIN transfer_items ti ON ti.transfer_id = t.id
LEFT JOIN items i ON i.id = ti.item_id
WHERE t.center_id IN (SELECT center_id FROM my_centers)
  AND t.status IN (:statuses)
  AND (:q IS NULL OR t.number LIKE '%' || :q || '%' OR t.requested_by_name LIKE '%' || :q || '%')
ORDER BY t.requested_at DESC;

-- Tab counts
SELECT status, COUNT(*) AS n FROM transfers
WHERE center_id IN (SELECT center_id FROM my_centers) GROUP BY status;

-- Detail: the transfer and its line
SELECT t.*, ce.name AS center_name FROM transfers t JOIN centers ce ON ce.id = t.center_id
WHERE t.id = :id;
SELECT ti.*, i.name, i.unit_code, i.colour FROM transfer_items ti JOIN items i ON i.id = ti.item_id
WHERE ti.transfer_id = :id;

-- Detail: free stock for that item at that centre, leaving this transfer out of "promised".
-- :qty_now = the Stock in hand query (Agent screens -> Transfers) for :center = t.center_id.
WITH promised AS (
  SELECT COALESCE(SUM(ti.qty), 0) AS qty
  FROM transfer_items ti JOIN transfers t ON t.id = ti.transfer_id
  WHERE t.center_id = :center AND ti.item_id = :item
    AND t.status IN ('REQUESTED', 'APPROVED') AND t.id <> :id
)
SELECT MAX(:qty_now - promised.qty, 0) AS qty_free FROM promised;

-- Approve form: where it can go (never the centre it leaves from) ...
SELECT id, name FROM destinations WHERE id <> :transfer_center_id ORDER BY name;
-- ... and the trucks to pick from, company trucks first (8 Oct 2026, part 4)
SELECT id, number, ownership, transporter_name, vehicle_type, capacity_kg
FROM transfer_vehicles ORDER BY ownership, number;
```

Approve and reject: the exact steps, SQL, bodies and answers are under *8 Oct 2026 (part 4)* below. Approving needs a destination **and a truck**; it can answer `422 OVER_STOCK` when other open transfers already claim the stock, or `422 VEHICLE_REQUIRED` / `FEE_REQUIRED` / `VEHICLE_INACTIVE` for the truck. The screens to build are described screen by screen in the Offline Data Guide, *Supervisor transfer screens*.

### Stock

```sql
SELECT ce.name AS center_name, i.name, i.unit_code, SUM(s.qty) AS qty
FROM stock s JOIN items i ON i.id = s.item_id JOIN centers ce ON ce.id = s.center_id
WHERE s.center_id IN (SELECT center_id FROM my_centers) AND s.stage = 'RM'
  AND (:center IS NULL OR s.center_id = :center)
GROUP BY s.center_id, s.item_id
ORDER BY ce.name, qty DESC;
```

`stock` holds no time, so show no "Just now" or other "updated" label beside a material (30 Dec 2026).

### Tasks and requests

```sql
-- Everyone's tasks at my centers
SELECT * FROM tasks WHERE center_id IN (SELECT center_id FROM my_centers)
ORDER BY CASE status WHEN 'PENDING' THEN 0 ELSE 1 END, due_at;

-- Who a task can go to: agents at that center
SELECT user_id, name, phone FROM center_people
WHERE center_id = :center AND is_agent = 1 ORDER BY name;

-- Requests to answer
SELECT * FROM requests WHERE center_id IN (SELECT center_id FROM my_centers) AND status = 'OPEN'
ORDER BY CASE priority WHEN 'HIGH' THEN 0 WHEN 'NORMAL' THEN 1 ELSE 2 END, created_at;
```

Assign → insert into `tasks` with `status = 'PENDING'`, `assigned_by = :me`, queue `PUT /tasks/{id}`. Cancel a pending task → `status = 'CANCELLED'`, queue `POST /tasks/{id}/cancel`. Answer → `UPDATE requests SET status = 'CLOSED', answer = :notes, answered_at = :now`, queue `POST /requests/{id}/answer`.

### MRF person list

```sql
SELECT * FROM mrf_people
WHERE center_id = :center AND is_active = :active_tab
ORDER BY CASE role WHEN 'SUPERVISOR' THEN 0 ELSE 1 END, name;

-- Only one active MRF supervisor per center: check before making someone SUPERVISOR
SELECT id, name FROM mrf_people
WHERE center_id = :center AND role = 'SUPERVISOR' AND is_active = 1 AND id <> :id;
```

Writes: `PUT` / `PATCH /mrf-people/{id}`, `POST /mrf-people/{id}/status`, each with the row set `pending`. Since 23 Dec 2026 a labourer's mobile is optional (the supervisor's stays required) and the form has an alternative number with whose it is (`alt_phone`, `alt_phone_relation`).

### D2D vehicle list

```sql
-- This center's vans and the shared fleet (center_id null, managed on the web)
SELECT * FROM vehicles
WHERE (center_id = :center OR center_id IS NULL) AND is_active = :active_tab
ORDER BY center_id IS NULL, plate_number;

-- Plate already used? The server ignores spaces and hyphens
SELECT id FROM vehicles
WHERE REPLACE(REPLACE(UPPER(plate_number), '-', ''), ' ', '')
    = REPLACE(REPLACE(UPPER(:plate), '-', ''), ' ', '') AND id <> :id;
```

Writes: `PUT` / `PATCH /vehicles/{id}`, `POST /vehicles/{id}/status`.

### Agent status

```sql
SELECT p.user_id, p.name, p.phone, ce.name AS center_name,
       COUNT(c.id)                         AS collections_today,
       MAX(c.collected_at)                 AS last_collection_at,
       SUM(c.status = 'SUBMITTED')         AS waiting_review
FROM center_people p
JOIN centers ce ON ce.id = p.center_id
LEFT JOIN collections c ON c.agent_id = p.user_id AND c.center_id = p.center_id
                        AND c.status NOT IN ('DRAFT', 'REJECTED')   -- rejected left out (30 Dec 2026)
                        AND c.collected_at >= :today_start_utc
WHERE p.is_agent = 1 AND (:center IS NULL OR p.center_id = :center)
GROUP BY p.user_id, p.center_id
ORDER BY ce.name, p.name;
```

## Common screens

The same for both roles.

### Menu and role switch

```sql
-- Roles to switch between, and the menu of the one on screen
SELECT role_key, role_name, modules FROM my_roles ORDER BY role_key;
SELECT value FROM sync_meta WHERE key = 'active_role';
-- Show a menu entry only when its key is in that role's modules
SELECT 1 FROM my_roles, json_each(my_roles.modules)
WHERE role_key = :role AND json_each.value = :module_key;

-- Switching role: no call, just remember it
INSERT OR REPLACE INTO sync_meta (key, value) VALUES ('active_role', :role);
```

### Center picker

```sql
SELECT c.id, c.name, c.code, m.is_primary
FROM my_centers m JOIN centers c ON c.id = m.center_id
ORDER BY m.is_primary DESC, c.name;
```

### Notifications

```sql
-- The active role's first (20 Oct 2026); for_role_name labels the others
SELECT n.*, r.role_name AS for_role_name,
  CASE WHEN n.role IS NULL OR n.role = :active_role THEN 0 ELSE 1 END AS other_role
FROM notifications n
LEFT JOIN my_roles r ON r.role_key = n.role
ORDER BY other_role, n.created_at DESC;
SELECT COUNT(*) FROM notifications
WHERE read_at IS NULL AND (role IS NULL OR role = :active_role);   -- the bell's badge
SELECT role, COUNT(*) AS unread FROM notifications
WHERE read_at IS NULL AND role IS NOT NULL AND role <> :active_role
GROUP BY role;                                                     -- per other role, on the role switcher

-- Read one / read all
UPDATE notifications SET read_at = :now, sync_state = 'pending' WHERE id = :id AND read_at IS NULL;
UPDATE notifications SET read_at = :now, sync_state = 'pending' WHERE read_at IS NULL;
```

Outbox: `POST /notifications/{id}/read`, or one `POST /notifications/read-all`. Open `deep_link` (`eerl://collections/<id>` and the like) on tap.

### Profile

```sql
SELECT key, value FROM sync_meta
WHERE key IN ('user_name', 'user_phone', 'user_photo_url',
              'supervisor_name', 'supervisor_phone', 'supervisor_photo_url', 'session_expires_at');
```

### Sync status

```sql
-- Last successful sync
SELECT value FROM sync_meta WHERE key = 'last_bootstrap_at';

-- Waiting to send, and what failed (show the error, offer retry or discard)
SELECT status, COUNT(*) FROM outbox GROUP BY status;
SELECT seq, method, path, entity, entity_id, attempts, last_error FROM outbox
WHERE status = 'failed' ORDER BY seq;

-- Photos still to upload
SELECT COUNT(*) FROM photos WHERE status IN ('local', 'uploading', 'failed');

-- Retry a failed item
UPDATE outbox SET status = 'queued', next_attempt_at = NULL WHERE seq = :seq;
```

### Sign-out

Queue nothing: call `DELETE /devices/{token}` and `POST /auth/logout` if online, then wipe as in Sync → Sign-out.

## 6 Oct 2026 — Location on submit and handover, and item pictures

**What changes.** The phone now records where the agent is at two moments, and sends it with the request:

- when they press **Submit** on a collection;
- when they record a **truck handover** on a transfer.

Only latitude and longitude. GPS works with no signal, so the location is taken offline like everything else, kept in SQLite, and goes out with the outbox item. **Having no location never blocks anything**: GPS switched off, permission refused, or no fix in time all just send `null`, and the server accepts it.

| Step | How often |
| --- | --- |
| 1. Add two columns to `collections` and `transfers` | **Once**, when the app updates |
| 2. Take a fix and store it at Submit | **Every** collection submit |
| 3. Take a fix and store it at handover | **Every** handover |
| 4. Leave the columns alone during sync | **Every** `/bootstrap` (nothing to do, just don't overwrite) |

### 1. Once: add the columns

Bump the app's database version and run this once in its upgrade step. A fresh install gets the columns from the `CREATE TABLE` script above, which now includes them.

```sql
ALTER TABLE collections ADD COLUMN gps_lat REAL;
ALTER TABLE collections ADD COLUMN gps_lng REAL;
ALTER TABLE transfers   ADD COLUMN gps_lat REAL;
ALTER TABLE transfers   ADD COLUMN gps_lng REAL;
```

Rows already on the phone keep `NULL`: there is nothing to backfill. These columns are the phone's own; `/bootstrap` never sends them.

### 2. Every collection submit

When Submit is pressed, ask for one location fix. Wait a few seconds at most; if no fresh fix comes, use the last known one; if there is none, use `NULL`. Then store it in the same transaction as the rest of the submit (see **Submit** under Agent screens):

```sql
-- inside the submit transaction, beside the status / slip_number update
UPDATE collections
SET gps_lat = :lat, gps_lng = :lng            -- both NULL when there is no fix
WHERE id = :id;
```

Build the request body from the row, so a retry sends exactly what was stored:

```sql
SELECT gps_lat, gps_lng FROM collections WHERE id = :id;
```

```json
"gps": { "lat": 21.1702, "lng": 72.8311 }
```

or `"gps": null` when both are `NULL`. It goes in the body of `POST /collections/{id}/submit`, beside `lines`.

- **Resubmitting a rejected collection:** send the stored `gps_lat` / `gps_lng` again. Don't take a new fix: like `collected_at`, the location says where the collection happened, not where it was corrected.
- **Drafts:** no location. A draft save sends no `gps`.

### 3. Every transfer handover

The same at handover: one fix (or `NULL`), stored with the rest of the handover, then sent.

```sql
-- the handover transaction: what the doc already sets, plus the location
UPDATE transfers
SET status = 'DISPATCHED', handed_over_at = :at, vehicle_plate = :plate,
    gps_lat = :lat, gps_lng = :lng,           -- both NULL when there is no fix
    sync_state = 'pending'
WHERE id = :id;

-- building the request body
SELECT gps_lat, gps_lng FROM transfers WHERE id = :id;
```

The body of `POST /transfers/{id}/handover` gains `"gps": { "lat": …, "lng": … }` or `"gps": null`.

> **Timing:** the server accepts `gps` on handover only after the backend update that adds it is deployed. Until then that endpoint refuses fields it doesn't know (400), so leave `gps` out of the handover body until you are told it is live. Collection submit accepts `gps` already.

### 4. Every sync: leave the columns alone

`/bootstrap` does not send `gps_lat` / `gps_lng`. In Step 4, the `ON CONFLICT … DO UPDATE SET` for `collections` and `transfers` lists only the columns the server sends, so these two are never in it and a sync never wipes them. A record that arrives new from the server (made in the admin panel, or before the reinstall) simply has `NULL` there.

### What the server does with it

It stores the location on the collection and on the transfer's handover, and shows it to reviewers in the admin panel. Nothing is refused for a missing or odd location. The planned check that a collection is submitted *at* its centre (geofencing) will use these same fields; it is not built yet, and when it is, it will be announced here with what the app should show.

### Item pictures (`image_url`)

**What changes.** An admin can now give each material a picture in the admin panel. Every row of `items` from `/bootstrap` carries it as **`image_url`**: a public link to a small JPEG (at most 1024 px on its longer side), or `null` when no picture is set. The phone only shows it; it never changes it.

| Step | How often |
| --- | --- |
| 1. Add the column, then do one full download | **Once**, when the app updates |
| 2. Store `image_url` with each item | **Every** `/bootstrap` that sends `items` (already in Step 3) |
| 3. Download new or changed pictures, delete unused ones | **After every** `/bootstrap` that sends `items` |
| 4. Show the picture, or the colour | **Every** time items are listed on the collection screen |

#### 1. Once: add the column and refetch the items

```sql
ALTER TABLE items ADD COLUMN image_url TEXT;
```

Then, once after the upgrade, do a **Scope reset** (under *Sync*) so the next `/bootstrap` is a full download and `items` arrive again, this time with their pictures. As that section says, send the outbox until it is empty **first**: the reset deletes the synced data, so it must wait until nothing unsent is left (if the phone is offline at upgrade time, do it at the first moment it is online with an empty outbox). Without the reset, items already on the phone keep `image_url = NULL` until an admin next changes the item list, because `items` is only resent when it changes. (Clearing just the cursor is not enough: a full download sends no deletions, so rows removed on the server meanwhile would stay.)

**Order with the server update:** after the backend update is deployed, `/bootstrap` sends the new `image_url` key. If the app writes every key it receives straight into SQLite, add the column **before** that deploy, or the insert fails on an unknown column. If it maps columns one by one, either order is fine.

#### 2. Every `/bootstrap`: store it

Nothing new to write: Step 3's `INSERT INTO items` above already includes `image_url`.

#### 3. After every `/bootstrap` that sends `items`: keep the pictures on the phone

The picture has to show offline, so download it while there is signal and show the saved file. Key the saved file by its URL: a changed picture gets a new URL, so a URL already on disk never needs downloading again.

```sql
-- The pictures the phone should have
SELECT id, image_url FROM items WHERE image_url IS NOT NULL;
```

- For each URL with no saved file yet: download it and save it under a name made from the URL (for example its hash). A failed download is simply tried again after the next `/bootstrap`.
- Delete saved files whose URL is no longer in that list: the picture was replaced or removed.

#### 4. Showing it

- **New collection, step 3 (items):** the small thumbnail beside each item's name is the picture (`i.image_url` is already in that step's query). A tap opens it full size (Figma “Item Image”).
- **`image_url` is `NULL`, or its file isn't downloaded yet:** show the item's `colour` swatch in the same place.
- **Configure material list:** no picture there; it keeps the colour, as in Figma.

## 8 Oct 2026 — Transfer dispatch: vehicle and weighbridge photos, loaded weight

**What changes.** Dispatching a transfer is still **one call**, `POST /transfers/{id}/handover`, sent on **Submit Transfer**. Before it, the agent fills two screens: **Vehicle Details** (vehicle number, driver, vehicle photos; *Start Loading* only moves to the next screen) and **Weighbridge** (loaded weight, bales, weighbridge photos). The request body changes, and `transfers` gains five columns and stops using `photo_urls`. Ship the app update together with this server release: the old body is refused from it.

| Screen field | Request key | SQLite column | Rule |
| --- | --- | --- | --- |
| Vehicle number | `vehicleNumber` | `transfers.vehicle_plate` | Required, 4–20 characters, typed |
| Driver | `driverName` | `transfers.driver_name` (new) | Required, typed, not picked from a list |
| Vehicle photos | `vehiclePhotoUrls` | `transfers.vehicle_photo_urls` (new) | 1–10 photos |
| Loaded weight (KG) | `dispatchedWeight` | `transfers.dispatched_weight` (new) | Required, KG, more than 0 |
| Bales / boris | `baleCount` | `transfers.bale_count` (new) | Optional, 1–9999 |
| Weighbridge photos | `weighbridgePhotoUrls` | `transfers.weighbridge_photo_urls` (new) | Optional, 0–10 photos |
| Pieces loaded (a PCS item only) | `items[0].quantity` | `transfer_items.dispatched_qty` | Required when the item is counted in pieces |

Removed from the request, and from `handover` in every answer: `photoUrls`, `weighbridgeUsed`, `driverPhone`, `vehicleId`. Sending any of them now answers `400 VALIDATION_ERROR`. For a one-item transfer in KG leave `items` out: the loaded weight is the quantity taken off stock.

### 1. Once: add the columns, then a Scope reset

Bump the app's database version and run these in the upgrade step. Fresh installs get them from the `CREATE TABLE` script above.

```sql
ALTER TABLE transfers ADD COLUMN driver_name TEXT;
ALTER TABLE transfers ADD COLUMN dispatched_weight REAL;
ALTER TABLE transfers ADD COLUMN bale_count INTEGER;
ALTER TABLE transfers ADD COLUMN vehicle_photo_urls TEXT NOT NULL DEFAULT '[]';
ALTER TABLE transfers ADD COLUMN weighbridge_photo_urls TEXT NOT NULL DEFAULT '[]';
-- photo_urls is no longer sent. Leave the column on upgraded phones and stop
-- reading or writing it: DROP COLUMN needs SQLite 3.35, which older Android lacks.
```

Then do one **Scope reset** (under *Sync*), after the server release is live, so the next `/bootstrap` is a full one and transfers already on the phone come back with the new columns filled. Without it, old dispatched transfers keep empty photo lists and no weight until they change on the server.

### 2. Vehicle Details → Start Loading: keep the values, no call

Nothing is sent yet and the transfer stays `APPROVED`. Keep the typed values in `sync_meta` and the photos in `photos`, so the agent can close the app mid-loading and carry on. Do not write them on the `transfers` row yet: a `/bootstrap` in between would overwrite a `synced` row.

```sql
BEGIN;
INSERT OR REPLACE INTO sync_meta (key, value)
VALUES ('dispatch_draft:' || :id, json_object('vehicleNumber', :plate, 'driverName', :driver));

-- one row per vehicle photo, as it is taken
INSERT INTO photos (id, owner_table, owner_id, field, purpose, content_type, local_path, status, created_at)
VALUES (:photo_id, 'transfers', :id, 'vehicle', 'TRANSFER_HANDOVER', 'image/jpeg', :path, 'local', :now);
COMMIT;

-- reopening the screens
SELECT json_extract(value, '$.vehicleNumber') AS plate, json_extract(value, '$.driverName') AS driver
FROM sync_meta WHERE key = 'dispatch_draft:' || :id;
SELECT id, local_path FROM photos
WHERE owner_table = 'transfers' AND owner_id = :id AND field = 'vehicle' ORDER BY created_at;
```

Photos may start uploading straight away (purpose `TRANSFER_HANDOVER`), as under *Outbox → Photos*. A removed photo: `DELETE FROM photos WHERE id = :photo_id`.

### 3. Submit Transfer: one transaction, one outbox item

Weighbridge photos go into `photos` with `field = 'weighbridge'` as they are taken, like the vehicle photos. On Submit:

```sql
BEGIN;
UPDATE transfers
SET status = 'DISPATCHED', handed_over_at = :now_utc,
    vehicle_plate = :plate, driver_name = :driver,
    dispatched_weight = :weight_kg,
    bale_count = :bales,                  -- NULL when left empty
    gps_lat = :lat, gps_lng = :lng,       -- 6 Oct 2026; both NULL with no fix
    sync_state = 'pending'
WHERE id = :id AND status = 'APPROVED';

-- What left. A one-item transfer in KG: the loaded weight. A PCS item: the pieces typed.
UPDATE transfer_items SET dispatched_qty = :weight_kg_or_pieces WHERE transfer_id = :id;

INSERT INTO outbox (method, path, body, entity, entity_id, kind, refs, status, created_at)
VALUES ('POST', '/transfers/' || :id || '/handover', :body_json, 'transfers', :id, 'handover', '[]', 'queued', :now);
-- :seq = last_insert_rowid(), read once here

-- every photo of both screens must upload before it sends
INSERT INTO outbox_photos (outbox_seq, photo_id)
SELECT :seq, id FROM photos
WHERE owner_table = 'transfers' AND owner_id = :id AND field IN ('vehicle', 'weighbridge');

DELETE FROM sync_meta WHERE key = 'dispatch_draft:' || :id;
COMMIT;
```

The body, as queued (photos as local photo ids; the sender swaps in each `remote_url`):

```json
{
  "centerId": "9f1c…",
  "handedOverAt": "2026-10-08T06:30:00.000Z",
  "vehicleNumber": "GJ-05-AB-1234",
  "driverName": "Pankaj Tripathi",
  "vehiclePhotoUrls": ["<photo id>", "<photo id>"],
  "dispatchedWeight": 900,
  "baleCount": 12,
  "weighbridgePhotoUrls": ["<photo id>"],
  "gps": { "lat": 21.1702, "lng": 72.8311 }
}
```

- A PCS item adds `"items": [{ "itemId": "…", "quantity": 40 }]` (pieces). A KG item leaves `items` out.
- No bales typed: leave `baleCount` out. No weighbridge photos: send `[]` or leave the key out. Since part 2, null works for every optional key too.
- Building the two lists when sending:

```sql
SELECT field, remote_url FROM photos
WHERE owner_table = 'transfers' AND owner_id = :id AND field IN ('vehicle', 'weighbridge')
ORDER BY created_at;
```

### 4. Every `/bootstrap`: store the new columns

`transfers` rows now carry `driver_name`, `dispatched_weight`, `bale_count`, `vehicle_photo_urls` and `weighbridge_photo_urls`, and no `photo_urls`. Step 4's upsert for `transfers` becomes:

```sql
INSERT INTO transfers (id, center_id, type, status, number, destination_id, destination_name,
  truck_expected_at, fixed_qty, estimated_expense, vehicle_plate, driver_name, requested_by,
  requested_by_name, requested_at, decided_by_name, approved_at, rejection_reason, handed_over_at,
  dispatched_weight, bale_count, vehicle_photo_urls, weighbridge_photo_urls, updated_at, sync_state)
VALUES (…, 'synced')
ON CONFLICT (id) DO UPDATE SET
  status = excluded.status, number = excluded.number, /* …every column it sends… */
  vehicle_plate = excluded.vehicle_plate, driver_name = excluded.driver_name,
  dispatched_weight = excluded.dispatched_weight, bale_count = excluded.bale_count,
  vehicle_photo_urls = excluded.vehicle_photo_urls,
  weighbridge_photo_urls = excluded.weighbridge_photo_urls,
  updated_at = excluded.updated_at, sync_state = 'synced'
WHERE transfers.sync_state = 'synced';
```

`gps_lat` / `gps_lng` stay out of it, as on 6 Oct. Once the handover is answered, the photos of both screens are uploaded rows: the usual clean-up applies.

### 5. Showing a dispatched transfer, and the errors

```sql
SELECT number, destination_name, vehicle_plate, driver_name, handed_over_at,
       dispatched_weight, bale_count
FROM transfers WHERE id = :id;

SELECT value AS url FROM json_each((SELECT vehicle_photo_urls     FROM transfers WHERE id = :id));
SELECT value AS url FROM json_each((SELECT weighbridge_photo_urls FROM transfers WHERE id = :id));

-- before the server has answered: the copies on the phone
SELECT field, local_path FROM photos
WHERE owner_table = 'transfers' AND owner_id = :id AND field IN ('vehicle', 'weighbridge');
```

- The vehicle and driver belong under the agent's dispatch, not under "From Collection Manager": the manager gives only `truck_expected_at`.
- After Submit, show **Dispatched**. `RECEIVED` comes later, when the receiving site confirms on the web.

| Answer | When | What to show |
| --- | --- | --- |
| `422 INVALID_TRANSFER`, `items` / `REQUIRED` | A PCS item with no pieces, or more than one item | "Enter how many pieces went" |
| `422`, `dispatchedWeight` or `items.0.quantity` / `OVER_STOCK` | More than the center holds | The message, which gives the stock |
| `422`, `vehiclePhotoUrls.N` or `weighbridgePhotoUrls.N` / `PHOTO_NOT_UPLOADED` | A photo did not reach storage | Re-upload, then resend |
| `409 ALREADY_DISPATCHED` | Sent before with other details | Keep the server's version |
| `409 NOT_APPROVED` / `REJECTED` | Not ready, refused, or cancelled after approval (part 2) | As before |
| `400 VALIDATION_ERROR` | An old key sent (`photoUrls`, `weighbridgeUsed`, `driverPhone`, `vehicleId`) | A bug: fix the body |

### Design notes: where the Figma and the build differ

No API change for these; build them as written here, not as drawn.

**Dispatch (Vehicle Details and Weighbridge)**

- "Weighbridge Slip" becomes **Weighbridge photos**: several allowed, optional.
- Drop the KG/PCS toggle. Label the box **Loaxded weight (KG)**; for an item counted in pieces, add **Pieces loaded**.
- No "weighbridge used?" question: the weight is always asked, the slip photos when there are any.
- "Driver Detail — Select Driver Name" is a typed name. There is no driver phone.
- "Transfer Completed!" after Submit becomes **Dispatched**.

**Raising a request**

- One item per request (the radio buttons). Send `items: [{ "itemId", "quantity" }]` with one entry.
- Add a **quantity** box on the selected item, no more than `qty_now` (*Agent screens → Transfers*). The design has no box, but the API needs the quantity.
- **Estimated expense** once per request (`estimatedExpense`), not inside the item card. Required in the app.
- Label stock **Stock in hand** everywhere: no "Capacity", no "Total KG" bar.
- No destination step: the request has no destination field, and the supervisor or admin picks it on approval.
- After approval, show "Truck arrives …" from `truck_expected_at`, not "Estimate Time to Reach".

**D2D vehicles (since 6 Oct, no app change)**

- `vehicles` in `/bootstrap` are the municipal D2D vehicles of each center; new ones always have a `center_id`. A row with `center_id` null is an old shared one, shown at every center until an admin assigns it.
- Transfer trucks are never picked from `vehicles`: they are typed at dispatch.

## 8 Oct 2026 (part 2) — Free stock, transfers changed or cancelled after approval, null for empty fields

**What changes.** No table, column or migration changes: the current app keeps working against the new server. Four behaviours change; steps 2 and 4 below are what the app should add so the agent never meets a confusing error. Everything here is live once the server is deployed.

| Change | What the phone sees | App change |
| --- | --- | --- |
| Empty optional fields | `null` is accepted wherever a key is optional (list in step 1). Before, `null` got `400 VALIDATION_ERROR` (e.g. `note` / `INVALID_TYPE` on the dispatch). | None. Send `null` or leave the key out. |
| Free stock | Raising a transfer is refused with `OVER_STOCK` when other open transfers already claim the stock, even if stock in hand looks enough. A supervisor's approve can answer `422 OVER_STOCK` for the same reason. | Recommended: cap the quantity at `qty_free` (step 2). |
| Changed after approval | The admin can move the destination or the truck time until the truck is loaded. `destination_id`, `destination_name` and `truck_expected_at` change on the next sync, with a `TRANSFER_APPROVED` notification titled "Transfer changed". | None: Step 4's upsert already writes them. |
| Cancelled after approval | The admin can call off an approved transfer before loading. It arrives as `status = 'REJECTED'`, `rejection_reason` = "Cancelled after approval: \<reason>", with a `TRANSFER_REJECTED` notification titled "Transfer cancelled". No new status. A dispatch queued for it gets `409 REJECTED`. | Recommended: clear its dispatch draft and drop the queued dispatch (step 4). |

### 1. Empty optional fields: null or left out

Both now mean "nothing typed". The keys:

- `POST /transfers/{id}/handover`: `baleCount`, `weighbridgePhotoUrls`, `items`, `note`, `gps`.
- `PUT /transfers/{id}`: `estimatedExpense`, `note`.
- `POST /transfers/{id}/approve` (supervisor): `note`.
- `PUT /expenses/{id}`: `note`.
- `POST /tasks/{id}/complete`: `note`.

Required keys are unchanged: `null` there is still `400`.

### 2. Free stock when raising a transfer (recommended)

The server checks each item against what is **free**: stock in hand, less what the center's other open transfers (`REQUESTED` or `APPROVED`, not yet loaded) already ask for. The agent's own earlier requests count too. Use the *Free to send* query under *Agent screens → Transfers*: show `qty_free`, and do not let the agent type more.

```sql
-- The most one line may ask for. :item is the item being typed.
WITH promised AS (
  SELECT COALESCE(SUM(ti.qty), 0) AS qty
  FROM transfer_items ti JOIN transfers t ON t.id = ti.transfer_id
  WHERE t.center_id = :center AND ti.item_id = :item
    AND t.status IN ('REQUESTED', 'APPROVED')
)
SELECT MAX(:qty_now - promised.qty, 0) AS qty_free FROM promised;   -- :qty_now from the stock query
```

If the server still refuses (another agent raised one first), the outbox answer is `422 INVALID_TRANSFER` with `items.N.quantity` / `OVER_STOCK` in `details`. Park it as failed as today and show that detail's message, which gives the figures: "This center holds 100 of that item and 70 is already on other open transfers, so 30 can still go."

### 3. A transfer changed after approval

Nothing to add. The row comes again in `/bootstrap` and Step 4 overwrites `destination_id`, `destination_name` and `truck_expected_at` (it is `synced`). A dispatch draft in `sync_meta` stays valid: it is keyed by the transfer id. The server refuses a change once the truck is loaded, so a row with a queued dispatch never changes under it.

### 4. A transfer cancelled after approval

**a. After every `/bootstrap`**, in the same transaction after Step 4: drop dispatch drafts for transfers that are now rejected. Delete the photo files on disk for the rows removed here.

```sql
DELETE FROM sync_meta
WHERE key IN (SELECT 'dispatch_draft:' || id FROM transfers WHERE status = 'REJECTED');

DELETE FROM photos
WHERE owner_table = 'transfers' AND field IN ('vehicle', 'weighbridge')
  AND owner_id IN (SELECT id FROM transfers WHERE status = 'REJECTED')
  AND id NOT IN (SELECT photo_id FROM outbox_photos);
```

If Vehicle Details or Weighbridge is open for that transfer, close it and say "This transfer was cancelled" with the reason.

**b. When the dispatch answers `409 REJECTED`.** The agent pressed Submit Transfer offline and the admin cancelled it before it reached the server. Do not park it as failed: drop it.

```sql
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
```

Then call `GET /transfers/{id}` and write the reason. This call is needed: a `/bootstrap` that brought the rejection while the dispatch was still queued skipped the row (Step 4 overwrites only `synced` rows), and that change will not be sent again.

```sql
UPDATE transfers
SET rejection_reason = :reason,          -- data.rejection.reason
    decided_by_name  = :decided_by_name, -- data.rejection.by.name
    approved_at      = :decided_at       -- data.rejection.at
WHERE id = :id;
```

**c. Showing it.** A cancelled transfer is an ordinary rejected card. To label it "Cancelled" instead of "Rejected":

```sql
SELECT t.*, (t.rejection_reason LIKE 'Cancelled after approval:%') AS cancelled
FROM transfers t WHERE t.id = :id;
```

### 5. Errors

| Answer | When | What to show |
| --- | --- | --- |
| `422 INVALID_TRANSFER`, `items.N.quantity` / `OVER_STOCK` | Raising more than is free | The detail's message, which gives the figures |
| `422 OVER_STOCK`, `items.N.quantity` | A supervisor approving a request whose stock other open transfers already claim | The message; the row stays `REQUESTED` |
| `409 REJECTED` | Dispatching a transfer that was refused or cancelled after approval | Step 4b |
| `400 VALIDATION_ERROR` on a `null` optional key | No longer sent from this release | — |

No notification types are new: "Transfer changed" is `TRANSFER_APPROVED` and "Transfer cancelled" is `TRANSFER_REJECTED`, both deep-linking to `eerl://transfers/{id}`.

## 8 Oct 2026 (part 3) — Category requests: who asked and the decision; slip numbers explained

**What changes.** A category request now says who asked, who decided, when, and why it was rejected. Until now the agent saw a rejected request with no reason, and the supervisor's list could not name who asked. The "Reason/Description" box on Request New Category is unchanged: it is `reason`, as before. Slip numbers do not change: the new *Slip numbers* section under *Agent screens* explains the rule the app already follows.

| Column on `category_requests` | From `/bootstrap` | Shown where |
| --- | --- | --- |
| `requested_by_name` | `requested_by_name` | Supervisor's Category Request list |
| `decided_by_name` | `decided_by_name` (null while pending) | Agent's request card, once decided |
| `decided_at` | `decided_at` (null while pending) | Agent's request card |
| `decision_reason` | `decision_reason` (why it was rejected; null when approved) | Agent's rejected card |

### 1. Once: add the columns

```sql
ALTER TABLE category_requests ADD COLUMN requested_by_name TEXT;
ALTER TABLE category_requests ADD COLUMN decided_by_name TEXT;
ALTER TABLE category_requests ADD COLUMN decided_at TEXT;
ALTER TABLE category_requests ADD COLUMN decision_reason TEXT;
```

Then one **Scope reset** (under *Sync*), after the server release, so rows already on the phone come again with the new columns. Before that release the columns simply stay null.

### 2. Every `/bootstrap`: store them

```sql
INSERT INTO category_requests (id, number, center_id, requested_by, requested_by_name, name, reason,
  status, decided_by_name, decided_at, decision_reason, created_at, sync_state)
VALUES (:id, :number, :center_id, :requested_by, :requested_by_name, :name, :reason,
  :status, :decided_by_name, :decided_at, :decision_reason, :created_at, 'synced')
ON CONFLICT (id) DO UPDATE SET
  number = excluded.number, requested_by_name = excluded.requested_by_name,
  name = excluded.name, reason = excluded.reason, status = excluded.status,
  decided_by_name = excluded.decided_by_name, decided_at = excluded.decided_at,
  decision_reason = excluded.decision_reason, created_at = excluded.created_at,
  sync_state = 'synced'
WHERE category_requests.sync_state = 'synced';
```

### 3. Asking for a category

The body is unchanged; `reason` is the Reason/Description box and may be `null` or left out:

```json
{ "centerId": "15c937a9…", "name": "Tyre repair", "reason": "Punctures on the D2D round" }
```

The answer now also carries `requestedBy` (`id`, `name`) and `decision` (`null` while pending, else `by`, `at`, `reason`). On a 2xx:

```sql
UPDATE category_requests
SET number = :number, requested_by_name = :requested_by_name, sync_state = 'synced'
WHERE id = :id
  AND NOT EXISTS (SELECT 1 FROM outbox WHERE entity = 'category_requests' AND entity_id = :id);
```

### 4. Supervisor: deciding one offline

Write the decision locally the same way the server will, so the card is right before the sync:

```sql
UPDATE category_requests
SET status = :outcome,                 -- APPROVED | REJECTED
    decided_by_name = :my_name, decided_at = :now_utc,
    decision_reason = :reason,         -- NULL when approving
    sync_state = 'pending'
WHERE id = :id;
```

### 5. Showing it

- **Agent:** the *Categories I asked for* query under *Agent screens → Expenses* lists waiting and decided requests. A rejected card shows `decision_reason`, and `decided_by_name` with `decided_at`.
- **Supervisor:** the *Category requests waiting* query already selects every column; show `requested_by_name` and `reason` on each card.

## 8 Oct 2026 (part 4) — Supervisor transfer screens; the truck is arranged at approval

**What changes.** The supervisor approves and rejects transfers in the app (the manager's CM-M03 screens, moved to the supervisor; what to change on each screen is in the Offline Data Guide, *Supervisor transfer screens*). Approving a stock transfer now **requires the truck**: one from the company's **Transfer Vehicles** list, or a hired truck typed in with its fee. The agent sees the arranged truck on the approved card and in Vehicle Details, pre-filled; a different truck at dispatch is accepted and flagged. The fee is the approvers' business: an agent's phone always has `transfer_fee` null. `TRANSFERS` is now in the supervisor's `roles[].modules`.

| What | Where | Who sees it |
| --- | --- | --- |
| `transfer_vehicles` (new table) | `/bootstrap` reference data, `replace` | Approvers only (the supervisor). An agent never gets it. |
| `transfers.transfer_vehicle_id`, `planned_vehicle_number`, `planned_vehicle_ownership`, `transporter_name` | `/bootstrap` transfer rows | Everyone at the centre |
| `transfers.transfer_fee` | `/bootstrap` transfer rows | Approvers; null for an agent |
| `transfers.vehicle_differs` | `/bootstrap` transfer rows | Everyone at the centre |
| `vehicle` in `POST /transfers/{id}/approve` | Outbox body | Required for `STOCK_TRANSFER` |

### 1. Once: the table and the columns

```sql
CREATE TABLE transfer_vehicles (
  id TEXT PRIMARY KEY,
  number TEXT NOT NULL,
  ownership TEXT NOT NULL,              -- COMPANY | HIRED
  transporter_name TEXT,
  vehicle_type TEXT, capacity_kg REAL
);
ALTER TABLE transfers ADD COLUMN transfer_vehicle_id TEXT;
ALTER TABLE transfers ADD COLUMN planned_vehicle_number TEXT;
ALTER TABLE transfers ADD COLUMN planned_vehicle_ownership TEXT;
ALTER TABLE transfers ADD COLUMN transporter_name TEXT;
ALTER TABLE transfers ADD COLUMN transfer_fee REAL;
ALTER TABLE transfers ADD COLUMN vehicle_differs INTEGER NOT NULL DEFAULT 0;
```

Then one **Scope reset** (under *Sync*) after the server release, so the supervisor's first download brings `transfer_vehicles` and existing transfer rows come back with the new columns. Add `DELETE FROM transfer_vehicles;` to the Scope reset (done above).

### 2. Every `/bootstrap`

`transfer_vehicles` arrives whole as `replace`, like `destinations`:

```sql
DELETE FROM transfer_vehicles;
INSERT INTO transfer_vehicles (id, number, ownership, transporter_name, vehicle_type, capacity_kg)
VALUES (:id, :number, :ownership, :transporter_name, :vehicle_type, :capacity_kg);   -- per row
```

The Step 4 upsert for `transfers` becomes (it replaces the one under *8 Oct 2026*, step 4):

```sql
INSERT INTO transfers (id, center_id, type, status, number, destination_id, destination_name,
  truck_expected_at, dispatch_note, transfer_vehicle_id, planned_vehicle_number, planned_vehicle_ownership,
  transporter_name, transfer_fee, fixed_qty, estimated_expense, vehicle_plate, driver_name,
  requested_by, requested_by_name, requested_at, decided_by_name, approved_at, rejection_reason,
  rejection_remarks, handed_over_at, dispatched_weight, bale_count, vehicle_photo_urls,
  weighbridge_photo_urls, vehicle_differs, updated_at, sync_state)
VALUES (…, 'synced')
ON CONFLICT (id) DO UPDATE SET
  status = excluded.status, number = excluded.number,
  destination_id = excluded.destination_id, destination_name = excluded.destination_name,
  truck_expected_at = excluded.truck_expected_at,
  dispatch_note = excluded.dispatch_note,           -- 12 Oct 2026
  transfer_vehicle_id = excluded.transfer_vehicle_id,
  planned_vehicle_number = excluded.planned_vehicle_number,
  planned_vehicle_ownership = excluded.planned_vehicle_ownership,
  transporter_name = excluded.transporter_name, transfer_fee = excluded.transfer_fee,
  fixed_qty = excluded.fixed_qty, estimated_expense = excluded.estimated_expense,
  vehicle_plate = excluded.vehicle_plate, driver_name = excluded.driver_name,
  decided_by_name = excluded.decided_by_name, approved_at = excluded.approved_at,
  rejection_reason = excluded.rejection_reason,
  rejection_remarks = excluded.rejection_remarks,   -- 23 Oct 2026
  handed_over_at = excluded.handed_over_at,
  dispatched_weight = excluded.dispatched_weight, bale_count = excluded.bale_count,
  vehicle_photo_urls = excluded.vehicle_photo_urls,
  weighbridge_photo_urls = excluded.weighbridge_photo_urls,
  vehicle_differs = excluded.vehicle_differs, updated_at = excluded.updated_at,
  sync_state = 'synced'
WHERE transfers.sync_state = 'synced';
```

### 3. Supervisor: approve (queued offline)

Check before queuing, with these messages:

| Field | Rule | Message |
| --- | --- | --- |
| Send it to | Required | "Choose where the material is going." |
| Truck | Required | "Choose the truck that will take it." |
| Truck fee | Required when the truck is `HIRED` (listed or typed); 0 or more, 2 decimals at most | "Enter the fee in rupees for this hired truck." |
| Vehicle number (typed hired truck) | 4–20 characters, saved in capitals | "Enter the number as on the plate." |
| Transporter (typed hired truck) | Optional, up to 255 | — |
| Truck expected | Optional, IST date and time, sent as UTC | — |
| Note | Optional, up to 255 | — |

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
    dispatch_note = :note,                              -- NULL when left empty (12 Oct 2026)
    decided_by_name = :my_name, approved_at = :now_utc,
    sync_state = 'pending'
WHERE id = :id AND status = 'REQUESTED';

INSERT INTO outbox (method, path, body, entity, entity_id, kind, refs, status, created_at)
VALUES ('POST', '/transfers/' || :id || '/approve', :body_json, 'transfers', :id, 'approve', '[]', 'queued', :now_utc);
COMMIT;
```

The body, one of three:

```json
{ "destinationFacilityId": "ed6cf8f9…", "vehicleArrivalTime": "2026-10-10T04:30:00.000Z",
  "vehicle": { "transferVehicleId": "<company truck id>" }, "note": null }

{ "destinationFacilityId": "ed6cf8f9…", "vehicleArrivalTime": null,
  "vehicle": { "transferVehicleId": "<hired truck id>", "transferFee": 1800 } }

{ "destinationFacilityId": "ed6cf8f9…", "vehicleArrivalTime": "2026-10-10T04:30:00.000Z",
  "vehicle": { "vehicleNumber": "MH-04-AB-777", "transporterName": "One-off Movers", "transferFee": 2200 } }
```

### 4. Supervisor: reject (queued offline)

The reason is the ticked boxes joined with ", ", e.g. `"No vehicle available, Incorrect material / weight details"` (3–1000 characters). The Remarks box goes apart in `remarks`, e.g. `"All yard trucks are out, try after 2 PM."`, or `NULL` when empty (23 Oct 2026; before that the server refused `remarks` and they were joined into the reason).

```sql
BEGIN;
UPDATE transfers
SET status = 'REJECTED', rejection_reason = :reason, rejection_remarks = :remarks,
    decided_by_name = :my_name, approved_at = :now_utc, sync_state = 'pending'
WHERE id = :id AND status = 'REQUESTED';
INSERT INTO outbox (method, path, body, entity, entity_id, kind, refs, status, created_at)
VALUES ('POST', '/transfers/' || :id || '/reject', json_object('reason', :reason, 'remarks', :remarks),
        'transfers', :id, 'reject', '[]', 'queued', :now_utc);
COMMIT;
```

### 5. The answers

| Answer | What to do |
| --- | --- |
| `200` | Done: as *Outbox → Handle the answer* (mark `synced` once nothing else is waiting). |
| `409 NOT_PENDING` | Someone decided it first. Drop the outbox item, then `GET /transfers/{id}` and write its status and decision into the row, `sync_state = 'synced'`. |
| `422 OVER_STOCK` | Other open transfers already claim the stock. Undo the local approval (below) and show the message. The supervisor rejects one of the competing requests. |
| `422 VEHICLE_REQUIRED`, `FEE_REQUIRED`, `VEHICLE_INACTIVE`, `VEHICLE_NOT_FOUND` | The truck was missing, had no fee, or was switched off since the last sync. Undo the local approval and show the message; the supervisor picks again after a sync. |
| `404` | Not at your centre any more. Drop it. |

```sql
-- Undo a refused approval: back to waiting, nothing queued
BEGIN;
DELETE FROM outbox WHERE seq = :seq;
UPDATE transfers
SET status = 'REQUESTED', destination_id = NULL, destination_name = NULL,
    truck_expected_at = NULL, transfer_vehicle_id = NULL, planned_vehicle_number = NULL,
    planned_vehicle_ownership = NULL, transporter_name = NULL, transfer_fee = NULL,
    decided_by_name = NULL, approved_at = NULL, sync_state = 'synced'
WHERE id = :id;
COMMIT;
```

### 6. Agent: the arranged truck

```sql
-- Approved card: where, when, which truck, and the note for the agent (12 Oct 2026)
SELECT number, destination_name, truck_expected_at, planned_vehicle_number, dispatch_note
FROM transfers WHERE id = :id;

-- Vehicle Details opens with the number already typed: the agent's draft if any, else the arranged truck
SELECT COALESCE(json_extract(m.value, '$.vehicleNumber'), t.planned_vehicle_number) AS plate
FROM transfers t
LEFT JOIN sync_meta m ON m.key = 'dispatch_draft:' || t.id
WHERE t.id = :id;
```

The agent may change the number if a different truck came. Nothing else changes in the dispatch: the server compares the numbers (letters and digits only) and sets `vehicle_differs`.

### 7. Showing it

- **Supervisor, approved transfer:** "Truck *GJ-05-EE-1001* · Company truck" or "· Hired from *Shree Ram Transport*", and "Truck fee ₹*1,800*" ("No fee" for a company truck).
- **Supervisor, dispatched transfer:** when `vehicle_differs = 1`, a **"Different truck"** badge beside the truck the agent loaded (`vehicle_plate`).
- **Agent:** the truck number on the approved card; never the fee (it is null on the agent's phone).

## 12 Oct 2026 — Materials get `is_active`

**What changes.** Every `items` row in `/bootstrap` now carries `is_active`. A material the admin switches off keeps arriving, with `0`, instead of vanishing, so old collections, transfers and stock still show its name. It has no `center_items` rows, so neither picker offers it. Switching it back on brings back its rows with the place and tick it had. No endpoint changes.

### 1. Once: the column

```sql
ALTER TABLE items ADD COLUMN is_active INTEGER NOT NULL DEFAULT 1;
```

No scope reset: the default fills the rows already on the phone, and `items` arrives whole (`replace`) whenever any material changes.

### 2. Every `/bootstrap`

Step 3's insert into `items` takes the new column:

```sql
DELETE FROM items;
INSERT INTO items (id, name, category_name, material_type, colour, image_url,
                   hsn_code, unit_code, unit_name, is_active)
VALUES (…);                                                -- per row
```

### 3. Collection form: offer only active materials

The whole query, with the one new line:

```sql
-- The items this center offers on this channel, in the saved order, with today's rate
SELECT i.id, i.name, i.unit_code, i.unit_name, i.colour, i.image_url, i.material_type,
       CASE WHEN ch.show_price = 1 THEN ci.rate END AS rate
FROM center_items ci
JOIN items i            ON i.id = ci.item_id
JOIN center_channels ch ON ch.center_id = ci.center_id AND ch.channel = ci.channel
WHERE ci.center_id = :center AND ci.channel = :channel AND ci.is_selected = 1
  AND i.is_active = 1                   -- new: never offer a switched-off material
ORDER BY ci.sort_order;
```

### 4. Configure Material List: list and save only active materials

The whole tab query and the save, with the one new line. A switched-off material is not shown, so it is not in the saved list either:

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

### 5. Naming a material on old records: no change

Collection history and detail, transfers and stock look a material up by `item_id` to show its name, unit, colour and picture. Those queries stay as they are and must **not** filter on `is_active`, so a switched-off material keeps its name on old records.

### 6. Stock of a switched-off material

Stock in hand and Free to send join `stock` to `items`. Until now a switched-off material had no `items` row, so its stock silently dropped out of both lists. It now shows, and can still be sent on a transfer: that is intended, since material on hand still has to leave. No query change.

### 7. Order of work

Add the column (step 1) before, or in the same release as, anything else: if the app inserts `items` rows with every key it receives, the insert fails until the column exists. Steps 2 to 4 can follow. Until they ship, the collection form and Configure Material List still cannot show a switched-off material, because it has no `center_items` rows.

## 12 Oct 2026 — Ragpicker phones are the 10 digits, without +91

**What changes.** A ragpicker's phone is stored and returned as the 10 digits the person gave, e.g. `9700000009`, never `+919700000009`. MRF people's and users' phones keep `+91`. No table, column or query changes.

**Sending.** `PUT /ragpickers/{id}` and `PATCH /ragpickers/{id}` still accept `9700000009` or `+919700000009`; the server drops the +91 and answers with the 10 digits. Keep the row the answer returns.

**Numbers already on the phone.** Older ragpicker numbers on the server are cleaned once, after the release. That change arrives with the next `/bootstrap` as a new `ragpickers` `replace`, and the usual Step 3 refreshes them:

```sql
DELETE FROM ragpickers WHERE sync_state = 'synced';
INSERT OR IGNORE INTO ragpickers (id, center_id, name, phone, id_number, photo_url, is_active)
VALUES (:id, :center_id, :name, :phone, :id_number, :photo_url, :is_active);          -- per row
```

**Showing it.** Show the number as stored. If a screen adds a prefix for display, add it only when the stored number has none.

## 12 Oct 2026 — Requests carry a required follow-up date and time

**What changes.** Raise Request (AG-M08) has a required **Next Follow-up Date & Time**. `PUT /requests/{id}` now requires `followUpAt` (UTC); a body without it is refused with `400 VALIDATION_ERROR`, `details[0].field = "followUpAt"`. Every request comes back with `followUpAt`, and every `requests` row in `/bootstrap` with `follow_up_at`. Requests raised before 12 Oct 2026 have it null. The supervisor's "New request" notification ends with "Follow up by 16 Aug, 3:00 pm" (IST).

### 1. Once: the column

```sql
ALTER TABLE requests ADD COLUMN follow_up_at TEXT;   -- UTC, e.g. 2026-08-16T09:30:00.000Z
```

No Scope reset: older requests have no follow-up time on the server either.

### 2. Every `/bootstrap`: store it

The whole `requests` upsert, with the new column:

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

### 3. Raise Request: the form and the write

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

The body (`:body_json`), photos as local photo ids until they upload:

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

### 4. Showing it

Agent, the requests list (unchanged query; show `follow_up_at` on each card):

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

Show "Follow up by 16 Aug, 3:00 PM" on the card and on Resolve Request, and an "Overdue" chip when `overdue = 1`. A null `follow_up_at` (older requests) shows nothing. Answering is unchanged.

## 12 Oct 2026 — Transfers carry the note for the agent (`dispatch_note`)

**What changes.** The note the supervisor types when approving ("Note" on Select Destination) now reaches the agent. Before, the server kept it only in its audit log. A sale's note from the sales team now arrives the same way.

| Where | Change |
| --- | --- |
| `POST /transfers/{id}/approve` (supervisor) | Body unchanged: `note`, up to 255 characters, null or left out for none. It is now saved on the transfer. |
| `GET /transfers`, `GET /transfers/{id}` | New `dispatch.note`: string, or null when there is none. |
| `GET /bootstrap`, `transfers` rows | New `dispatch_note`: string or null. On transfers and sales alike. |
| The agent's "Transfer approved" notification | Ends with "Note: …" when there is a note. |
| Admin changes an approved transfer on the web | A new note replaces the old one, and the agent gets a "Transfer changed" notification ending "note: …". The new note arrives in the next `/bootstrap`; nothing for the app to do. |
| A sale | The sales team's note is the transfer's `dispatch_note`; a change to the sale replaces it. |

Transfers approved before 12 Oct 2026 get their note back from the server's log, so they arrive with it too.

### 1. Once: the column

```sql
ALTER TABLE transfers ADD COLUMN dispatch_note TEXT;
```

No Scope reset needed for new data. To get the notes of transfers already on the phone, run a **Scope reset** once after the upgrade (under *Sync*), after the outbox has emptied: a transfer is only sent again when it changes.

### 2. Every `/bootstrap`: store it

The whole `transfers` upsert, with the new column:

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

### 3. Supervisor approves: save the note locally too

The whole approve transaction, with the one new line. `:note` is the "Note" box on Select Destination, trimmed; NULL when empty. The design caps it at 150 characters; the server takes up to 255.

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

The body (`:body_json`), unchanged except that `note` now matters:

```json
{
  "destinationFacilityId": "ed6cf8f9…",
  "vehicleArrivalTime": "2026-10-23T04:30:00.000Z",
  "vehicle": { "transferVehicleId": "<company truck id>" },
  "note": "Load the dry bales first."
}
```

### 4. Showing it

Agent, approved transfer (AG-M06 "Scheduled"), the whole query with the new column:

```sql
SELECT number, destination_name, truck_expected_at, planned_vehicle_number,
       dispatch_note                                    -- new
FROM transfers WHERE id = :id;
```

Supervisor, approved and dispatched detail (SUP-M11):

```sql
SELECT t.*, ce.name AS center_name FROM transfers t JOIN centers ce ON ce.id = t.center_id
WHERE t.id = :id;   -- unchanged: t.* now includes dispatch_note
```

- **Agent:** under the truck and time, "Note from supervisor: …" (for a sale, "Note: …"). Hidden when `dispatch_note` is NULL.
- **Supervisor:** "Note for the agent: …" under "Approved by". Hidden when NULL.
- **Never on a pending or rejected transfer:** it is set only by approving or by a sale.

## 13 Oct 2026 — The supervisor's photo (`me.supervisor.photoUrl`)

**What changes.** The supervisor block now carries their photo, for the "TO :" card on Raise Request (AG-M08) and for Contact Supervisor. It is the photo the supervisor set on their own profile. Additive: nothing that reads the old shape breaks.

| Where | Change |
| --- | --- |
| `GET /bootstrap`, `me.supervisor` | New `photoUrl`: a URL, or null when they have no photo. `name` and `phone` unchanged. |
| `GET /auth/me`, `supervisor` | The same new `photoUrl`. |
| `supervisor` itself | Still null when no reporting manager is set. It is the reporting manager whatever roles the user holds, so an agent who is also a supervisor sees their own manager. |

`me` is sent whole on every `/bootstrap`, so a new photo, or a new reporting manager, arrives on the next sync. No table changes and no Scope reset: it is one more `sync_meta` key.

### 1. Every `/bootstrap`: store it

The whole `sync_meta` write in Step 2, with the one new key:

```sql
INSERT OR REPLACE INTO sync_meta (key, value) VALUES
  ('user_id', :user_id), ('user_name', :user_name), ('user_phone', :user_phone),
  ('user_photo_url', :user_photo_url),
  ('supervisor_name', :supervisor_name), ('supervisor_phone', :supervisor_phone),  -- null when no supervisor
  ('supervisor_photo_url', :supervisor_photo_url),  -- new: null when no supervisor or no photo
  ('session_expires_at', :expires_at);
```

### 2. Reading it

The whole query, with the new key:

```sql
SELECT key, value FROM sync_meta
WHERE key IN ('user_name', 'user_phone', 'user_photo_url',
              'supervisor_name', 'supervisor_phone', 'supervisor_photo_url', 'session_expires_at');
```

### 3. Showing it

- **Raise Request (AG-M08), the "TO :" card:** the photo, then "TO : {supervisor\_name}". Use the name as it comes; do not add "(Supervisor)" from the role, since for someone who is also a supervisor it is their manager.
- **Contact Supervisor:** the same photo beside the name and phone.
- **No photo, or offline before it was ever loaded:** a circle with their initials. Cache the image like other photos so it shows offline after the first load.
- **`supervisor_name` is null** (no reporting manager): "No supervisor set: ask your admin to set one." A request raised then still saves, but goes to nobody until an admin answers it from the panel.

## 16 Oct 2026 — When the record moved on while your write was waiting

No API change and no table change; this is how to handle four answers the app can already get.

A row with a queued write is `pending`, and Step 4 never writes over a pending row. So if someone else closes the record meanwhile (the supervisor cancels the task, the office discards the draft, the admin cancels the transfer), the `/bootstrap` that brings that change skips the row, and the change is not sent again. The queued write then comes back `409`. Parking it as failed would leave the row wrong for good: take the server's state and drop the write instead, and tell the agent why.

| Answer | To | What the app does |
| --- | --- | --- |
| `409 CANCELLED` | `POST /tasks/{id}/complete` | Drop the item and its photos; the task becomes Cancelled. Tell the agent the supervisor called it off |
| `409 DRAFT_DISCARDED` | `PUT /collections/{id}` (draft save) | Drop the queued draft saves. A queued submit for it still goes through (it undoes the discard): keep it and the draft. Otherwise delete the draft, its lines and photos |
| `409 ALREADY_SUBMITTED` | `PUT /collections/{id}` (draft save), `DELETE /collections/{id}` (discard) | Drop that item; `GET /collections/{id}` and write it as synced |
| `409 REJECTED` | `POST /transfers/{id}/handover` | Drop the dispatch and its photos; back to Rejected with the handover fields cleared; `GET /transfers/{id}` for the reason |

`409 NOT_PENDING` and `409 ALREADY_CLOSED` still mean done. Still real refusals, kept as failed: `ALREADY_SUBMITTED` on a submit, `ALREADY_LOGGED`, `ALREADY_DISPATCHED`, `ALREADY_RAISED`, `DUPLICATE_REQUEST`, and every `422`.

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

**Items already parked as failed** with one of these answers: apply the same handling once when the app updates.

```sql
SELECT seq, entity, entity_id, kind, last_error
FROM outbox
WHERE status = 'failed'
  AND (last_error LIKE '409 CANCELLED%'
    OR last_error LIKE '409 DRAFT_DISCARDED%'
    OR (last_error LIKE '409 ALREADY_SUBMITTED%' AND kind IN ('draft_save', 'discard'))
    OR (last_error LIKE '409 REJECTED%' AND kind = 'handover'));
```

## 20 Oct 2026 — Push notifications: role and centre on notifications

Notifications can now also arrive as a push, the moment they are made. The `notifications` table from `/bootstrap` stays the record: a push only says "sync now". Every notification now carries the **role** it is for and the **centre** it is about, so someone with two roles sees the active role's first. Two new columns, no Scope reset: rows from before 20 Oct stay null and show under every role. The Firebase side (permission, token, channels, taps) is in the Offline Data Guide entry of the same date.

**1. Once: the columns.**

```sql
ALTER TABLE notifications ADD COLUMN role TEXT;                          -- AGENT | SUPERVISOR; null on rows before 20 Oct 2026
ALTER TABLE notifications ADD COLUMN center_id TEXT REFERENCES centers (id); -- the centre it is about; null when none
CREATE INDEX ix_notifications_role ON notifications (role, created_at);
```

The table is now:

```sql
CREATE TABLE notifications (            -- mine only; deep_link says what it is about
  id TEXT PRIMARY KEY,
  type TEXT NOT NULL, title TEXT NOT NULL, body TEXT,
  deep_link TEXT,
  role TEXT,                            -- AGENT | SUPERVISOR: the role it is for; null before 20 Oct 2026
  center_id TEXT REFERENCES centers (id), -- the centre it is about; null when none
  created_at TEXT NOT NULL, read_at TEXT,
  sync_state TEXT NOT NULL DEFAULT 'synced'
);
```

**2. Every `/bootstrap`: store it.** The whole `notifications` upsert, with the two new columns:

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

**3. The list: the active role's first.** `:active_role` is `sync_meta.active_role`. `for_role_name` is the name to show on the others ("For your Supervisor role").

```sql
SELECT n.*, r.role_name AS for_role_name,
  CASE WHEN n.role IS NULL OR n.role = :active_role THEN 0 ELSE 1 END AS other_role
FROM notifications n
LEFT JOIN my_roles r ON r.role_key = n.role
ORDER BY other_role, n.created_at DESC;
```

Tapping an `other_role = 1` row offers to switch to that role first, then opens `deep_link` (its screen belongs to that role).

**4. Unread counts.** The bell counts the active role's (and the unlabelled older ones); the role switcher shows a count beside each other role.

```sql
-- The bell
SELECT COUNT(*) FROM notifications
WHERE read_at IS NULL AND (role IS NULL OR role = :active_role);

-- The role switcher: unread per other role
SELECT role, COUNT(*) AS unread FROM notifications
WHERE read_at IS NULL AND role IS NOT NULL AND role <> :active_role
GROUP BY role;
```

**5. A push was tapped.** The push's `data.notificationId` is `notifications.id`. Sync first, then mark it read the same way as a tap in the list, and queue `POST /notifications/{id}/read` as today:

```sql
UPDATE notifications SET read_at = :now, sync_state = 'pending'
WHERE id = :notification_id AND read_at IS NULL;
```

No row changed (the sync has not landed yet): open `data.deepLink` anyway and mark it read after the next sync. A push with `data.type = 'TEST_PUSH'` has an empty `notificationId` and no row: show it, store nothing.

**6. Never insert a row from a push.** The list reads only this table, so a notification never shows twice: the push is the alert, the `/bootstrap` row is the entry.

## 20 Oct 2026 — Supervisor Stock screen (SUP-M03): build it like this

No API change, no new table. Build the Stock screen from this entry, not from the Figma frames.

**What changes from the Figma frames:**

- **Only one stage: RM.** A collection centre only receives material and sends it on. SRM, WIP and FG do not exist. Drop the "Stock by Stage" screen and the four stage cards.
- **No bins, no machines.** Drop "Bin: RM-01", "Machine 01" and similar. Stock is one number per item per centre.
- **No time per item.** Drop "10m ago" on each row. Show one "Last updated" line at the top: the time of the last sync.
- **Totals by unit.** Some items are counted in pieces. Never add KG and PCS together: show "3,450.00 KG · 25 PCS".
- **The centre is the active centre** picked on Home. If the supervisor has several centres, the dropdown just changes the active centre.

**The screen (one screen, no detail page needed):**

```
Stock                                         [bell]
[MRF Station Aanjana  v]          active centre
● Last updated: Today, 11:20 AM

Total: 3,450.00 KG · 25 PCS

[ Plastic ] [ Non-plastic ]

[img] PET Bottles                 980.00 KG
      Free to send 730.00 KG
[img] HDPE Rigid                  980.00 KG
[img] E-Waste                         25 PCS
```

- One row per item: picture (`image_url`, else a dot in `colour`), name, quantity with its unit. KG with 2 decimals, PCS as a whole number.
- "Free to send" only when part of the stock is already on an open transfer (`qty_promised > 0`).
- Two tabs, as in the collection pickers: Plastic, and Non-plastic (which also holds Mixed).
- Items at zero are hidden. Empty tab: "No stock here".
- Read only. Stock changes through collections, transfers and admin corrections.
- Pull to refresh runs a `/bootstrap`.

**The SQL.** `:center` is the active centre; `:tab` is `PLASTIC` or `NON_PLASTIC`.

Header:

```sql
SELECT name FROM centers WHERE id = :center;
SELECT value AS last_updated FROM sync_meta WHERE key = 'last_bootstrap_at';
```

The rows of one tab. Stock in hand is the server figure plus what was submitted on this phone and not sent yet; free to send leaves out what open transfers already ask for:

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
)
SELECT i.id, i.name, i.image_url, i.colour, i.unit_code,
       h.qty_now,
       COALESCE(p.qty, 0) AS qty_promised,
       MAX(h.qty_now - COALESCE(p.qty, 0), 0) AS qty_free
FROM in_hand h
JOIN items i ON i.id = h.item_id
LEFT JOIN promised p ON p.item_id = h.item_id
WHERE h.qty_now > 0
  AND (CASE WHEN :tab = 'PLASTIC' THEN i.material_type = 'PLASTIC'
            ELSE i.material_type IN ('NON_PLASTIC', 'MIXED') END)
ORDER BY h.qty_now DESC;
```

The total line, one figure per unit (both tabs together):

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
)
SELECT i.unit_code, SUM(h.qty_now) AS total
FROM in_hand h JOIN items i ON i.id = h.item_id
WHERE h.qty_now > 0
GROUP BY i.unit_code
ORDER BY i.unit_code;     -- KG first, then PCS
```

## 21 Oct 2026 — Requests: proof photos when the supervisor answers (Resolve Request Proof)

**What changes.** On Resolve Request (SUP-M06) the supervisor can add photos under "Resolve Request Proof" before tapping Resolved Request. `POST /requests/{id}/answer` now takes them: `{ "notes": "…", "photoUrls": [ … ] }`. `photoUrls` is optional and has **no limit** on the number of photos. Every request now comes back with `answer.photoUrls`, and every `requests` row in `/bootstrap` with a new column `answer_photo_urls`. The agent's own photos stay in `photo_urls` ("Attachment from Collection Agent"); the two lists never mix. Requests answered before 21 Oct 2026 have `'[]'`.

### 1. Once: the column

```sql
ALTER TABLE requests ADD COLUMN answer_photo_urls TEXT NOT NULL DEFAULT '[]';  -- JSON array of URLs: the supervisor's proof
```

No Scope reset: older answers have no proof photos on the server either.

### 2. Every `/bootstrap`: store it

The whole `requests` upsert, with the new column:

```sql
INSERT INTO requests (id, number, center_id, created_by, created_by_name, body, priority, status,
  follow_up_at, answer, answered_at, photo_urls, answer_photo_urls, created_at, sync_state)
VALUES (:id, :number, :center_id, :created_by, :created_by_name, :body, :priority, :status,
  :follow_up_at, :answer, :answered_at, :photo_urls, :answer_photo_urls, :created_at, 'synced')
ON CONFLICT (id) DO UPDATE SET
  number = excluded.number, center_id = excluded.center_id,
  created_by_name = excluded.created_by_name, body = excluded.body,
  priority = excluded.priority, status = excluded.status,
  follow_up_at = excluded.follow_up_at,
  answer = excluded.answer, answered_at = excluded.answered_at,
  photo_urls = excluded.photo_urls,
  answer_photo_urls = excluded.answer_photo_urls,   -- new
  created_at = excluded.created_at,
  sync_state = 'synced'
WHERE requests.sync_state = 'synced';
```

### 3. Supervisor, Resolve Request: the photos and the write

Each proof photo is an ordinary photo of the request, uploaded with purpose `REQUEST` (the same purpose the agent's request photos use). Keep it with `field = 'answer'` so it is never shown as the agent's.

```sql
-- Taken or picked on "Resolve Request Proof": keep the file, record it
INSERT INTO photos (id, owner_table, owner_id, field, purpose, content_type, local_path,
                    status, size_bytes, created_at)
VALUES (:photo_id, 'requests', :request_id, 'answer', 'REQUEST', 'image/jpeg',
        :path, 'local', :size, :now);

-- Removed with the X before sending
DELETE FROM photos WHERE id = :photo_id AND status = 'local';
```

Resolved Request (Description required, 3 characters or more):

```sql
BEGIN;
UPDATE requests
   SET status = 'CLOSED', answer = :notes, answered_at = :now_utc,
       sync_state = 'pending'
 WHERE id = :request_id;
INSERT INTO outbox (method, path, body, entity, entity_id, kind, status, created_at)
VALUES ('POST', '/requests/' || :request_id || '/answer', :body_json, 'requests', :request_id,
        'answer', 'queued', :now_utc);
-- one row per proof photo, so the answer waits until every photo has uploaded
INSERT INTO outbox_photos (outbox_seq, photo_id)
SELECT last_insert_rowid(), id FROM photos
 WHERE owner_table = 'requests' AND owner_id = :request_id AND field = 'answer';
COMMIT;
```

The body (`:body_json`), photos as local photo ids until they upload, as for any write with photos; with no photos, send `"photoUrls": []` or leave it out:

```json
{
  "notes": "Weight scale calibrated using 10kg standard test weight. Zero-error verified.",
  "photoUrls": ["https://…/requests/….jpg", "https://…/requests/….jpg"]
}
```

The answer is the whole request, with `answer.photoUrls` holding the uploaded URLs. Write it like the next `/bootstrap` would, then clear the pending flag:

```sql
BEGIN;
DELETE FROM outbox WHERE seq = :seq;
UPDATE requests
   SET status = 'CLOSED', answer = :answer_notes, answered_at = :answer_at,
       answer_photo_urls = :answer_photo_urls_json,   -- JSON of answer.photoUrls
       sync_state = 'synced'
 WHERE id = :request_id
   AND NOT EXISTS (SELECT 1 FROM outbox WHERE entity = 'requests' AND entity_id = :request_id);
COMMIT;
```

When it is refused:

- `409 ALREADY_CLOSED`: someone (often the admin, from the panel) answered first. Drop the write and keep the server's answer from the next `/bootstrap`.
- `422 INVALID_REQUEST`, `details[0].field = "photoUrls.N"`: that photo was not uploaded by this account, or never reached storage. Upload it again (status back to `'failed'`) and resend.

### 4. Showing it

Resolve Request (open): the agent's photos on top, the proof being added below:

```sql
SELECT id, number, body, priority, status, follow_up_at, created_by_name, photo_urls
FROM requests WHERE id = :request_id;

SELECT id, COALESCE(local_path, remote_url) AS src FROM photos
WHERE owner_table = 'requests' AND owner_id = :request_id AND field = 'answer'
ORDER BY created_at;
```

An answered request, for the supervisor and for the agent ("Proof" under the answer; hide the block when the list is empty):

```sql
SELECT answer, answered_at, photo_urls, answer_photo_urls FROM requests WHERE id = :request_id;
```

While the answer is still pending on this phone, show the local proof photos from the `photos` query above; once synced, `answer_photo_urls` has them.

Unchanged: raising a request, its photos (`photo_urls`) and every other table.

## 21 Oct 2026 — Rejecting with reasons and optional remarks (collections, expenses, cash requests)

**What changes.** The reject screens (Reject Collection, SUP-M02; Reject Cash Request and the expense reject, SUP-M04) have the reasons ticked and a separate, optional Remarks box. The three reject calls now take both:

- `reason` (required, as before): the ticked reasons, joined with ", " (for example `"Sufficient Existing Balance, Exceeds Advance Limit"`). With Other ticked, put the words typed for Other in its place.
- `remarks` (new, optional): the Remarks box, as typed. Leave it out (or `null`) when empty.

The calls: `POST /collections/{id}/reject` `{ "reason", "remarks" }`; `POST /expenses/{id}/decide` and `POST /cash-requests/{id}/decide` `{ "outcome": "REJECTED", "reason", "remarks" }`. The answers carry it as `review.remarks` (collection) and `decision.remarks` (expense, cash request), and `/bootstrap` as a new column on each row. The agent's notification ends with "Remarks: …" when there are any. Older builds keep working: `remarks` is optional.

### 1. Once: the columns

```sql
ALTER TABLE collections   ADD COLUMN rejection_remarks TEXT;  -- optional words beside rejection_reason
ALTER TABLE expenses      ADD COLUMN decision_remarks TEXT;   -- optional words beside decision_reason
ALTER TABLE cash_requests ADD COLUMN decision_remarks TEXT;   -- optional words beside decision_note
```

No Scope reset: nothing rejected before today has remarks.

### 2. Every `/bootstrap`: store them

The three upserts in full, with the new column (`gps_lat` and `gps_lng` on `collections` stay phone-only and are never written from the server):

```sql
INSERT INTO collections (id, center_id, agent_id, agent_name, channel, status, slip_number,
  collected_at, vehicle_id, mrf_person_id, ragpicker_id, given_by_name, handed_over_by, paid_by,
  takes_payment, total_amount, handover_photo_urls, rejection_reason, rejection_remarks,
  verified_by_name, verified_at, updated_at, sync_state)
VALUES (:id, :center_id, :agent_id, :agent_name, :channel, :status, :slip_number,
  :collected_at, :vehicle_id, :mrf_person_id, :ragpicker_id, :given_by_name, :handed_over_by, :paid_by,
  :takes_payment, :total_amount, :handover_photo_urls, :rejection_reason, :rejection_remarks,
  :verified_by_name, :verified_at, :updated_at, 'synced')
ON CONFLICT (id) DO UPDATE SET
  center_id = excluded.center_id, agent_id = excluded.agent_id, agent_name = excluded.agent_name,
  channel = excluded.channel, status = excluded.status, slip_number = excluded.slip_number,
  collected_at = excluded.collected_at, vehicle_id = excluded.vehicle_id,
  mrf_person_id = excluded.mrf_person_id, ragpicker_id = excluded.ragpicker_id,
  given_by_name = excluded.given_by_name, handed_over_by = excluded.handed_over_by,
  paid_by = excluded.paid_by, takes_payment = excluded.takes_payment,
  total_amount = excluded.total_amount, handover_photo_urls = excluded.handover_photo_urls,
  rejection_reason = excluded.rejection_reason,
  rejection_remarks = excluded.rejection_remarks,     -- new
  verified_by_name = excluded.verified_by_name, verified_at = excluded.verified_at,
  updated_at = excluded.updated_at, sync_state = 'synced'
WHERE collections.sync_state = 'synced';

INSERT INTO expenses (id, center_id, user_id, user_name, category_id, amount, note, status, number,
  receipt_photo_urls, decided_by_name, decision_reason, decision_remarks, created_at, updated_at,
  sync_state)
VALUES (:id, :center_id, :user_id, :user_name, :category_id, :amount, :note, :status, :number,
  :receipt_photo_urls, :decided_by_name, :decision_reason, :decision_remarks, :created_at, :updated_at,
  'synced')
ON CONFLICT (id) DO UPDATE SET
  center_id = excluded.center_id, user_id = excluded.user_id, user_name = excluded.user_name,
  category_id = excluded.category_id, amount = excluded.amount, note = excluded.note,
  status = excluded.status, number = excluded.number,
  receipt_photo_urls = excluded.receipt_photo_urls, decided_by_name = excluded.decided_by_name,
  decision_reason = excluded.decision_reason,
  decision_remarks = excluded.decision_remarks,       -- new
  created_at = excluded.created_at, updated_at = excluded.updated_at, sync_state = 'synced'
WHERE expenses.sync_state = 'synced';

INSERT INTO cash_requests (id, number, center_id, requested_by, requested_by_name, amount, reason,
  status, decided_by_name, decision_note, decision_remarks, created_at, updated_at, sync_state)
VALUES (:id, :number, :center_id, :requested_by, :requested_by_name, :amount, :reason,
  :status, :decided_by_name, :decision_note, :decision_remarks, :created_at, :updated_at, 'synced')
ON CONFLICT (id) DO UPDATE SET
  number = excluded.number, center_id = excluded.center_id, requested_by = excluded.requested_by,
  requested_by_name = excluded.requested_by_name, amount = excluded.amount, reason = excluded.reason,
  status = excluded.status, decided_by_name = excluded.decided_by_name,
  decision_note = excluded.decision_note,
  decision_remarks = excluded.decision_remarks,       -- new
  created_at = excluded.created_at, updated_at = excluded.updated_at, sync_state = 'synced'
WHERE cash_requests.sync_state = 'synced';
```

### 3. Supervisor: the reject writes

`:reason` is the ticked reasons joined with ", " (at least one must be ticked; with Other, its words). `:remarks` is the Remarks box trimmed, or `NULL` when empty.

```sql
-- Reject Collection (SUP-M02)
BEGIN;
UPDATE collections
   SET status = 'REJECTED', rejection_reason = :reason, rejection_remarks = :remarks,
       verified_by_name = :my_name, verified_at = :now, sync_state = 'pending'
 WHERE id = :id;
INSERT INTO outbox (method, path, body, entity, entity_id, kind, status, created_at)
VALUES ('POST', '/collections/' || :id || '/reject', :body_json, 'collections', :id, 'reject',
        'queued', :now);
COMMIT;
-- body: {"reason": "Weight Mismatch, Incorrect Material Category",
--        "remarks": "Scale shows 200 kg but 410 kg was entered."}

-- Reject an expense (SUP-M04)
BEGIN;
UPDATE expenses
   SET status = 'REJECTED', decided_by_name = :my_name, decision_reason = :reason,
       decision_remarks = :remarks, sync_state = 'pending'
 WHERE id = :id;
INSERT INTO outbox (method, path, body, entity, entity_id, kind, status, created_at)
VALUES ('POST', '/expenses/' || :id || '/decide', :body_json, 'expenses', :id, 'decide',
        'queued', :now);
COMMIT;
-- body: {"outcome": "REJECTED", "reason": "No receipt attached", "remarks": "The bill is from last month."}

-- Reject Cash Request (SUP-M04)
BEGIN;
UPDATE cash_requests
   SET status = 'REJECTED', decided_by_name = :my_name, decision_note = :reason,
       decision_remarks = :remarks, sync_state = 'pending'
 WHERE id = :id;
INSERT INTO outbox (method, path, body, entity, entity_id, kind, status, created_at)
VALUES ('POST', '/cash-requests/' || :id || '/decide', :body_json, 'cash_requests', :id, 'decide',
        'queued', :now);
COMMIT;
-- body: {"outcome": "REJECTED", "reason": "Sufficient Existing Balance, Exceeds Advance Limit",
--        "remarks": "Already holds ₹12,000 for this week."}
```

Approving is unchanged and sends no remarks. The server takes up to 1000 characters for each of `reason` and `remarks`; the screens may cap the Remarks box at 150 as designed.

### 4. Showing it

On a rejected record, for the agent and the supervisor: the reasons, then the remarks on their own line when there are any.

```sql
SELECT rejection_reason, rejection_remarks, verified_by_name, verified_at
FROM collections WHERE id = :id;

SELECT decision_reason, decision_remarks, decided_by_name FROM expenses WHERE id = :id;

SELECT decision_note, decision_remarks, decided_by_name FROM cash_requests WHERE id = :id;
```

Unchanged: approving, raising and logging, and every other table.

## 23 Oct 2026 — Rejecting a transfer with optional remarks (SUP-M11)

**What changes.** Reject Transfer (SUP-M11) has the reasons ticked and a separate, optional Remarks box. `POST /transfers/{id}/reject` now takes both:

- `reason` (as before, 3–1000 characters): the ticked reasons joined with ", ".
- `remarks` (new, optional, up to 1000 characters): the Remarks box, as typed. Leave it out (or `null`) when empty.

Until today the server refused `remarks` with `400 UNRECOGNIZED_KEYS`. From the server release that carries this change it is accepted, and an outbox item that already failed that way can be sent again unchanged. The answer carries the remarks as `rejection.remarks`, and `/bootstrap` as a new column `rejection_remarks` on the `transfers` row. The agent's "Transfer refused" notification ends with "Remarks: …" when there are any. Older builds keep working: `remarks` is optional.

```sql
ALTER TABLE transfers ADD COLUMN rejection_remarks TEXT;  -- optional words beside rejection_reason
```

No Scope reset: nothing rejected before today has remarks. A transfer the admin cancelled after approval still shows "Cancelled after approval: …" in `rejection_reason`, with no remarks.

Storing the row from `/bootstrap`, with the new column:

```sql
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
```

Rejecting on the phone. `:reason` is the ticked reasons joined with ", "; `:remarks` is the Remarks box trimmed, or `NULL` when empty (`json_object` then sends `"remarks": null`, which the server reads as not sent).

```sql
-- Reject Transfer (SUP-M11)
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
```

On a rejected transfer, for the agent and the supervisor: the reason, then the remarks on their own line when there are any.

```sql
SELECT rejection_reason, rejection_remarks, decided_by_name, approved_at
FROM transfers WHERE id = :id;
```

## 26 Oct 2026 — D2D vehicles: no capacity (SUP-M10)

*Later the same day the vehicle type was removed as well; the entry "D2D vehicles: no vehicle type" gives the final `vehicles` table.*

**What changes.** D2D vehicles belong to the municipality (SMC). Nothing in the app or on the server uses their capacity, so it is gone everywhere on the phone side:

- **Add / Edit Vehicle form (SUP-M10):** remove the Capacity field. The form keeps plate number, vehicle type and driver name.
- **`PUT /vehicles/{id}` and `PATCH /vehicles/{id}`:** do not send `capacityKg`. The server now refuses it with `400 VALIDATION_ERROR` (`UNRECOGNIZED_KEYS`, field `capacityKg`).
- **Responses** of `GET /vehicles`, `GET /vehicles/{id}`, `PUT`, `PATCH` and the status call no longer carry `capacityKg`.
- **`/bootstrap`:** rows of the `vehicles` table no longer carry `capacity_kg`. The phone table loses the column.

Not affected: `transfer_vehicles` keeps `capacity_kg` (the trucks a transfer is arranged with), and nothing else in the app reads a D2D vehicle's capacity.

**The table.** A fresh install creates it like this (the schema above already shows it):

```sql
CREATE TABLE vehicles (
  id TEXT PRIMARY KEY,
  number TEXT,                          -- SUR-VEH-0001 (company code: vans move)
  center_id TEXT REFERENCES centers (id), -- the center this D2D vehicle unloads at; null only on old shared-fleet rows (shown at every center)
  plate_number TEXT NOT NULL,
  type_id TEXT NOT NULL REFERENCES vehicle_types (id),
  type_name TEXT NOT NULL,              -- copied, so a retired type still has a name
  driver_name TEXT,
  is_active INTEGER NOT NULL,
  sync_state TEXT NOT NULL DEFAULT 'synced'
);
CREATE INDEX ix_vehicles_center ON vehicles (center_id, is_active);
```

**An install that already has the old table** (a database version bump). SQLite before 3.35 cannot drop a column, so rebuild the table, keeping every row (including ones not sent yet):

```sql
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
```

No Scope reset is needed: no other row changes.

**Storing the `/bootstrap` rows** (Step 3, `vehicles` is sent whole as `replace` and has a `sync_state` column):

```sql
DELETE FROM vehicles WHERE sync_state = 'synced';
INSERT OR IGNORE INTO vehicles (id, number, center_id, plate_number, type_id, type_name, driver_name, is_active)
VALUES (:id, :number, :center_id, :plate_number, :type_id, :type_name, :driver_name, :is_active);   -- per row
```

**Add a vehicle** (SUP-M10, Save on the Add form):

```sql
BEGIN;
INSERT INTO vehicles (id, number, center_id, plate_number, type_id, type_name, driver_name, is_active, sync_state)
VALUES (:id, NULL, :center, :plate_number, :type_id, :type_name, :driver_name, 1, 'pending');
-- then queue PUT /vehicles/{id} in the outbox (Outbox and photos → Queue a write) with this body:
--   {"centerId": :center, "plateNumber": :plate_number, "typeId": :type_id, "driverName": :driver_name}
--   (leave driverName out, or send null, when it is empty)
COMMIT;
```

**Edit a vehicle** (SUP-M10, Save on the Edit form):

```sql
BEGIN;
UPDATE vehicles
SET plate_number = :plate_number, type_id = :type_id, type_name = :type_name,
    driver_name = :driver_name, sync_state = 'pending'
WHERE id = :id;
-- then queue PATCH /vehicles/{id} with only what changed, e.g.
--   {"plateNumber": :plate_number, "typeId": :type_id, "driverName": :driver_name}
COMMIT;
```

The server's answer has no `capacityKg`; copy `number` from it as before (Outbox and photos → Handle the answer).

## 26 Oct 2026 — D2D vehicles: no vehicle type (SUP-M10)

**What changes.** The approved SUP-M10 form is **Collection centre, Vehicle number and Driver name**. D2D vehicles belong to the municipality (SMC) and nothing uses their type, so it is gone everywhere on the phone side:

- **Add / Edit Vehicle form (SUP-M10):** remove the Vehicle type picker. The form is centre, vehicle number and driver name (optional).
- **`PUT /vehicles/{id}`** (add): `{ "centerId", "plateNumber", "driverName"? }`. Sending `typeId` (or `capacityKg`) is refused: `400 VALIDATION_ERROR` with `UNRECOGNIZED_KEYS`.
- **`PATCH /vehicles/{id}`** (edit): `plateNumber` and `driverName` only. Left out or `null` keeps the value.
- **Responses** of `GET /vehicles`, `GET /vehicles/{id}`, `PUT`, `PATCH` and the status call no longer carry `type`. A vehicle is `{ id, number, centerId, plateNumber, driverName, isActive }`.
- **`GET /vehicle-types` is removed** (it answers `404`): the Add form was its only use.
- **`/bootstrap`** sends no `vehicle_types` table, and `vehicles` rows no longer carry `type_id` or `type_name`.

Not affected: `transfer_vehicles.vehicle_type` (a transfer truck's type, as text) stays.

**The table on a fresh install** (the schema above already shows it):

```sql
CREATE TABLE vehicles (
  id TEXT PRIMARY KEY,
  number TEXT,                          -- SUR-VEH-0001 (company code: vans move)
  center_id TEXT REFERENCES centers (id), -- the center this D2D vehicle unloads at; null only on old shared-fleet rows (shown at every center)
  plate_number TEXT NOT NULL,
  driver_name TEXT,
  is_active INTEGER NOT NULL,
  sync_state TEXT NOT NULL DEFAULT 'synced'
);
CREATE INDEX ix_vehicles_center ON vehicles (center_id, is_active);
-- no vehicle_types table
```

**An install that already has the old tables** (a database version bump). Rebuild `vehicles` keeping every row (including ones not sent yet), and drop `vehicle_types`. This works whether or not the table still has `capacity_kg`:

```sql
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
```

No Scope reset is needed: no other row changes.

**Storing the `/bootstrap` rows** (Step 3, `vehicles` is sent whole as `replace` and has a `sync_state` column):

```sql
DELETE FROM vehicles WHERE sync_state = 'synced';
INSERT OR IGNORE INTO vehicles (id, number, center_id, plate_number, driver_name, is_active)
VALUES (:id, :number, :center_id, :plate_number, :driver_name, :is_active);   -- per row
```

**Scope reset**, without `vehicle_types`:

```sql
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
-- then GET /bootstrap with no since
```

**The list** (SUP-M10, Active and Deactivated tabs):

```sql
-- This center's vans and the shared fleet (center_id null, managed on the web)
SELECT id, number, center_id, plate_number, driver_name, is_active, sync_state
FROM vehicles
WHERE (center_id = :center OR center_id IS NULL) AND is_active = :active_tab
ORDER BY center_id IS NULL, plate_number;

-- Plate already used? The server ignores spaces and hyphens
SELECT id FROM vehicles
WHERE REPLACE(REPLACE(UPPER(plate_number), '-', ''), ' ', '')
    = REPLACE(REPLACE(UPPER(:plate), '-', ''), ' ', '') AND id <> :id;
```

**Add a vehicle** (Save on the Add form):

```sql
BEGIN;
INSERT INTO vehicles (id, number, center_id, plate_number, driver_name, is_active, sync_state)
VALUES (:id, NULL, :center, :plate_number, :driver_name, 1, 'pending');
-- then queue PUT /vehicles/{id} in the outbox (Outbox and photos → Queue a write) with this body:
--   {"centerId": :center, "plateNumber": :plate_number, "driverName": :driver_name}
--   (leave driverName out, or send null, when it is empty)
COMMIT;
```

**Edit a vehicle** (Save on the Edit form):

```sql
BEGIN;
UPDATE vehicles
SET plate_number = :plate_number, driver_name = :driver_name, sync_state = 'pending'
WHERE id = :id;
-- then queue PATCH /vehicles/{id} with only what changed, e.g.
--   {"plateNumber": :plate_number, "driverName": :driver_name}
COMMIT;
```

The server's answer has no `type`; copy `number` from it as before (Outbox and photos → Handle the answer).

## 28 Oct 2026 — No API change: foreign keys stay OFF, and the links that can be missing

No server change, no table change, no new SQL. Two corrections to this doc after an agent-only phone failed `/bootstrap` with `FOREIGN KEY constraint failed` on COMMIT.

**1. Keep `PRAGMA foreign_keys = OFF;`** (the SQLite default, as the top of this doc says). With it ON, a page fails whenever a row points at a parent the phone does not hold, and a page can also bring a child before its parent. With it OFF, nothing that SQLite used to enforce is done for you: there is no `ON DELETE CASCADE`, so delete a row's children (items, photos, outbox rows) in code, as the sync steps already do.

**2. The links that can be missing, in full** (the table "Why the parent may be missing" in *How the tables connect* is corrected in place):

| Column | Why the parent may be missing | What to show |
| --- | --- | --- |
| `wallet_entries.collection_id`, `wallet_entries.expense_id` | The wallet is the whole centre's, but an agent is sent only their own collections and expenses. Every payment for another agent's collection or expense points at a row the phone never holds. Normal on every agent's phone. | The entry's `note`, `kind` and `amount`. Join with `LEFT JOIN`, never `INNER JOIN`, so the list still adds up to the balance. |
| `transfers.transfer_vehicle_id` | `transfer_vehicles` holds only trucks still in use; a transfer can name one switched off since. | `planned_vehicle_number`, `planned_vehicle_ownership`, `transporter_name`. |
| `transfers.destination_id` | `destinations` holds only places still open; a transfer can name one that has closed since. | `destination_name`. |
| `collection_items.item_id`, `transfer_items.item_id`, `stock.item_id` | A material taken off the list stays on old records. | A name cached earlier, else "Removed item". |
| `tasks.center_id`, `requests.center_id`, `notifications.center_id` (any `center_id`) | A task, request or notification about a centre you no longer work at. | Nothing: a scope reset clears it. |

A missing parent on one of these columns is normal: log it as information, not a warning, and never refuse the row. A missing parent on any other column is a sync bug: report it with the table, the row id and the missing id. In debug builds, `PRAGMA foreign_key_check;` after a full sync lists every row whose parent is absent.

Also corrected: `destinations` and `transfer_vehicles` are sent to **everyone who sees transfers**, agents included (the schema comments said "only to someone who approves transfers"). The `vehicles.type_id` row of that table is gone: D2D vehicles have no type since 26 Oct 2026.

## 29 Oct 2026 — No API change: check the loaded quantity against the stock before Submit Transfer

No server change, no table change. **Submit Transfer must not queue a dispatch that takes more than the centre holds.** The server already refuses it, but the agent is usually offline at the truck, so the refusal arrives later as a failed outbox item, after the truck has gone.

**What the server checks** on `POST /transfers/{id}/handover`: what goes on the truck against the stock in hand at the centre. For a one-item KG transfer sent without `items`, that is `dispatchedWeight`; otherwise each `items[].quantity`. Above it the answer is `422 INVALID_TRANSFER` with `dispatchedWeight` or `items.N.quantity` / `OVER_STOCK` in `details`, and the message "This center holds 25 of that item." It does **not** subtract what other open transfers ask for: that limit (`qty_free`) applies only when raising a request.

**If you send `items` for a KG item**, its `quantity` must be the loaded weight. The server takes `items[].quantity` off the stock and checks that figure, not `dispatchedWeight`. Leaving `items` out for a one-item KG transfer is still the simplest.

### 1. The most that can go on the truck, per item of this transfer

```sql
WITH line AS (
  SELECT item_id FROM transfer_items WHERE transfer_id = :id
), in_hand AS (
  -- server stock plus submitted collections not yet sent
  SELECT s.item_id,
         SUM(s.qty) + COALESCE((SELECT SUM(ci.verified_qty)
                                FROM collection_items ci JOIN collections c ON c.id = ci.collection_id
                                WHERE c.center_id = s.center_id AND ci.item_id = s.item_id
                                  AND c.sync_state = 'pending' AND c.status = 'SUBMITTED'), 0) AS qty_now
  FROM stock s
  WHERE s.center_id = :center AND s.stage = 'RM' AND s.item_id IN (SELECT item_id FROM line)
  GROUP BY s.item_id
), loading_elsewhere AS (
  -- other dispatches from this centre saved on the phone and not sent yet: the server takes them first
  SELECT ti.item_id, SUM(ti.dispatched_qty) AS qty
  FROM transfer_items ti JOIN transfers t ON t.id = ti.transfer_id
  WHERE t.center_id = :center AND t.id <> :id
    AND t.status = 'DISPATCHED' AND t.sync_state = 'pending'
  GROUP BY ti.item_id
)
SELECT l.item_id, i.name, i.unit_code,
       MAX(COALESCE(h.qty_now, 0) - COALESCE(e.qty, 0), 0) AS qty_can_go
FROM line l
JOIN items i ON i.id = l.item_id
LEFT JOIN in_hand h ON h.item_id = l.item_id
LEFT JOIN loading_elsewhere e ON e.item_id = l.item_id;
```

An item with no `stock` row gives `qty_can_go = 0`: nothing of it can go.

### 2. On Submit Transfer: block when it is more

Run the query when the agent taps **Submit Transfer**, before anything is written. For each item, the quantity going is the **loaded weight** (an item in KG) or the **pieces loaded** (an item in PCS).

- When `ROUND(quantity going, 3) > ROUND(qty_can_go, 3)`: queue nothing, keep both screens as filled in, and show under the Loaded weight (or Pieces loaded) box: "This center holds 25 kg of Plastic." (`qty_can_go`, the unit, `name`).
- Otherwise run Submit Transfer as today: nothing in that transaction changes.

### 3. When the server still refuses

The stock can change between the last sync and the send: another phone's dispatch, or an admin's stock correction. The answer is the same `422` with `OVER_STOCK`. Today the item parks as failed and the transfer keeps showing **Dispatched**, which is wrong: nothing left the centre's stock.

Show the message on the transfer and offer **Fix the dispatch**. It puts the transfer back to **Approved**, keeps the vehicle number, driver and photos, and drops the refused send. The agent re-types the loaded weight and submits again.

```sql
-- the refused send
SELECT seq FROM outbox
WHERE entity = 'transfers' AND entity_id = :id AND kind = 'handover' AND status = 'failed';

BEGIN;
-- keep the vehicle and driver, so Vehicle Details opens filled in
INSERT OR REPLACE INTO sync_meta (key, value)
SELECT 'dispatch_draft:' || id, json_object('vehicleNumber', vehicle_plate, 'driverName', driver_name)
FROM transfers WHERE id = :id;

UPDATE transfers
SET status = 'APPROVED', handed_over_at = NULL, vehicle_plate = NULL, driver_name = NULL,
    dispatched_weight = NULL, bale_count = NULL, gps_lat = NULL, gps_lng = NULL,
    sync_state = 'synced'
WHERE id = :id AND status = 'DISPATCHED';

UPDATE transfer_items SET dispatched_qty = NULL WHERE transfer_id = :id;

-- the photos stay in photos (already uploaded) and are linked again on the next Submit
DELETE FROM outbox_photos WHERE outbox_seq = :seq;
DELETE FROM outbox WHERE seq = :seq;
COMMIT;
```

Use the same steps for a handover that already failed this way before this entry: an outbox item with `kind = 'handover'`, `status = 'failed'` and a `422` with `OVER_STOCK`.

## 29 Oct 2026 — Supervisor Home (SUP-M01): every tile, and it reads the chosen centre

No server change, no table change. **This entry replaces the `### Home` block under *Supervisor screens*.** That block gave six numbers across every centre; the screen shows nine, for one.

**Home reads the active centre.** The centre picker sits on Home — it is the same one the Stock screen reads (20 Oct 2026), and the picture under it belongs to that centre. A supervisor holding two centres cannot act on "12 approvals waiting" without knowing whose they are. So every query below is `center_id = :center`, not `IN (SELECT center_id FROM my_centers)`. `:center` is always one of `my_centers`: the picker offers nothing else.

`:today_start_utc` and `:tomorrow_start_utc` bracket the IST day.

**Do not build Home from `GET /mobile/supervisor/summary`.** That endpoint takes no centre and measures across every centre in scope, so the moment a supervisor holds two it disagrees with the tiles. Home reads SQLite, like every other screen.

### The tiles

| Tile | Reads |
| --- | --- |
| Active Agents | the agent roster at this centre |
| Transports Done | transfers **raised today**, and how many came back received |
| Total Stocks | raw material in hand, one figure per unit |
| Pending Expenses | expenses waiting for a decision |
| Assigned Tasks | open tasks, and tasks completed today |
| Transfer Requests (badge) | transfers waiting for a decision |
| Approvals & Claims (badge) | expenses + cash requests + category requests waiting |
| Verification (badge) | collections waiting to be verified |

### The SQL

```sql
-- Active Agents. The roster: everyone placed at this centre who holds the agent
-- role. NOT who has recorded something today (settled with the client, 24 Sep).
SELECT COUNT(*) FROM center_people
WHERE center_id = :center AND is_agent = 1;

-- Transports Done: received / raised. Both figures are about transfers raised
-- today, because the tile sits under Today's Summary — one raised yesterday and
-- received today is not counted.
SELECT SUM(status = 'RECEIVED'), COUNT(*) FROM transfers
WHERE center_id = :center
  AND requested_at >= :today_start_utc AND requested_at < :tomorrow_start_utc;

-- Pending Expenses
SELECT COUNT(*) FROM expenses WHERE center_id = :center AND status = 'PENDING';

-- Approvals & Claims: the badge, and its three parts
SELECT (SELECT COUNT(*) FROM expenses          WHERE center_id = :center AND status = 'PENDING') AS expenses,
       (SELECT COUNT(*) FROM cash_requests     WHERE center_id = :center AND status = 'PENDING') AS cash_requests,
       (SELECT COUNT(*) FROM category_requests WHERE center_id = :center AND status = 'PENDING') AS category_requests;

-- Transfer Requests: waiting for a decision
SELECT COUNT(*) FROM transfers WHERE center_id = :center AND status = 'REQUESTED';

-- Verification: waiting to be verified
SELECT COUNT(*) FROM collections WHERE center_id = :center AND status = 'SUBMITTED';

-- Assigned Tasks: pending is every open task, of any age; completed is today's
-- only. Two different windows on one card — do not give them the same one.
SELECT (SELECT COUNT(*) FROM tasks WHERE center_id = :center AND status = 'PENDING') AS pending,
       (SELECT COUNT(*) FROM tasks WHERE center_id = :center AND status = 'COMPLETED'
          AND completed_at >= :today_start_utc AND completed_at < :tomorrow_start_utc) AS completed;

-- Open requests, for the Tasks and Requests screen's badge
SELECT COUNT(*) FROM requests WHERE center_id = :center AND status = 'OPEN';
```

**Total Stocks** is the total line already written for the Stock screen (20 Oct 2026) — the `in_hand` query grouped by `unit_code`. Run that one, so the tile and the Stock screen can never disagree, and show it the same way: `2,840.00 KG · 25 PCS`. **Never add KG and PCS into one number.** Stock of an item taken off the list is left out of both, as it is of the Stock screen.

### Notes on Active Agents

- **The label says "Active" and means the roster.** Nothing on the phone records whether an agent has started work: `center_people` carries `user_id`, `center_id`, `name`, `phone`, `is_agent` and nothing else — no last-seen, no activity. The "8/10" fraction in the old PRD journey cannot be built from this data and is not what the screen shows.
- **Deactivated and deleted people are already gone.** `/bootstrap` sends `center_people` filtered to active, undeleted users, and sets `is_agent = 1` only for someone holding the agent role in this company. So `is_agent = 1` is the whole filter: no extra condition, and the supervisor does not count themselves.
- **`center_people` reaches only someone who hands out work**, so this tile exists on the supervisor's Home and nowhere else.
- `COUNT(*)` is right because the table's key is `(user_id, center_id)` — one row per person per centre. Should this tile ever be shown across several centres, it becomes `COUNT(DISTINCT user_id)`: an agent placed at two of them is one agent, which is how the server counts.

**Agent status** (the *View Status* card) already takes `:center`. Pass the active centre, so the list under the tile is the same people the tile counted.

## 30 Oct 2026 — Wallet: "spent today" counts only today's activity

**The query in this entry was replaced on 30 Dec 2026** (the entry of that date, part 1: the same rule for refunds, on the day the office counts each entry on). Use that one.

No new table, column, screen or call. **One query changes:** *Today's movement* under Agent screens → Wallet. Replace it with the one below. Nothing else on the Wallet screen changes.

**Why.** The old query adds up every wallet entry made today, refunds included. When the supervisor rejects an expense that was logged yesterday, its refund (`EXPENSE_REVERSAL`, a positive amount) is today's only expense entry, so "spent today" shows a negative figure, such as −500. "Paid out" does the same when an earlier day's collection is rejected (`COLLECTION_REVERSAL`). This was a mistake in this doc's query, not in the app.

**The rule.** A refund counts on the day of the payment it undoes. A refund for something paid today lowers today's figure; a refund for something paid on an earlier day is left out of today's figures. So "spent today" is the expenses logged today that are not rejected, and it is never below zero. The payment a refund undoes is the latest `EXPENSE` or `COLLECTION_PAYMENT` for the same expense or collection before the refund: a collection can be paid, refunded when rejected, and paid again when resubmitted.

| What happened | Spent today, old query | Spent today, new query |
| --- | --- | --- |
| ₹500 expense logged today | 500 | 500 |
| ₹500 logged today, rejected today | 0 | 0 |
| ₹500 logged yesterday, rejected today | −500 | 0 |
| ₹500 logged yesterday and rejected today, plus ₹200 logged today | −300 | 200 |
| A collection paid ₹1,000 yesterday, rejected today, resubmitted and paid ₹900 today (paid out) | −100 | 900 |

**The SQL, in full** (replaces *Today's movement*; `:center` and `:today_start_utc` as before):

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

**Why the payment is always there to compare with.** `wallet_entries` holds the whole centre's entries for the history window, whoever made them, so a payment made today is always on the phone. When the payment is older than the window, the subquery finds nothing and the refund is left out, which is right: that payment was not today. The query returns 0, never null, on a day with no entries.

**What stays.** The balance ("Balance now"), the history list and Confirm are unchanged. The Close the day screen shows the server's summary, and the server follows the same rule from its next release: nothing to change in the app for it. The new query does not depend on that release; it can ship in the next app build.

## 30 Oct 2026 — Close the day: open drafts no longer stop it

No table, column or SQL changes. The server stops refusing a close because of open drafts.

**What changes on the server.** `POST /centers/{id}/day-close` is refused only before the centre's lock time (`409 BEFORE_LOCK_TIME`) or when the day is already closed (`409 ALREADY_CLOSED`). It never answers `409 OPEN_DRAFTS` any more, and the preview `GET /centers/{id}/day-close` never sends `blockedReason: "OPEN_DRAFTS"`. `openDrafts` is still sent: how many drafts are open at the centre, across agents, for information.

**Why.** Any agent at the centre closes the centre's day. One agent's open drafts stopped every other agent from closing, and nobody else could clear them from the phone.

**What happens to the drafts.** They stay drafts on the phone that made them. Submitted after the close, they count on the next open day, like any collection that syncs late. Nothing is lost.

**What the app does.** Nothing has to change. If the Close the day screen stops the agent while they have drafts of their own (the "my own open drafts" query under Agent screens → Close the day), it may keep that as a reminder or let them close; the server accepts either. Older builds keep working: they simply never get `OPEN_DRAFTS`.

## 30 Oct 2026 — Tasks: the supervisor's reference photos (Attach Reference Photo)

**What changes.** On Assign New Task (SUP-M05) the supervisor attaches reference photos. `PUT /tasks/{id}` now takes them as `photoUrls`: optional, up to 5. Before this, the server refused that key (`400 VALIDATION_ERROR`, `UNRECOGNIZED_KEYS` on `photoUrls`), so a task with a photo never left the phone. Every task now comes back with `referencePhotoUrls`, and every `tasks` row in `/bootstrap` with a new column `reference_photo_urls`. The agent sees them under "Attachment from Supervisor" (Resolve Task, AG-M07); the supervisor sees them under "Attachment By you" (Task Details).

The agent's completion proof stays in `photo_urls` / `photoUrls` ("Task Completion Proof"); the two lists never mix. Tasks assigned before 30 Oct 2026 have `'[]'`. The `tasks` table at the top of this doc already shows the new column.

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

No server change, no table change, no new call. Until now this doc gave only the *Category requests waiting* query (under *Supervisor screens → Approvals and claims*), which serves the Pending tab alone. The queries below serve the whole Add Category Request screen: both tabs, their counts, and one request when a card is opened.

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

**Screens:** the supervisor's Stock (SUP-M03, both tabs) and their Stock list under *Supervisor screens*; the agent's Transfers (stock in hand, free to send, one transfer's lines); the supervisor's Transfer Requests list and detail. Each query below replaces the one named above it.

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

No SQL changes. The server no longer waits for the company's "Also number what the phone shows this way" switch (removed from the admin panel): every cash request, category request, task, request, expense, transfer and sale made from now on carries the financial-year number, e.g. `SUR-TS1-2627-CSH-0001` (no centre: `SUR-2627-TSK-0001`), in the same columns as before (`document_number`, `number`). The tables and queries stay as they are: the columns are `TEXT`, and nothing sorts or parses them. Older rows keep their day-format numbers (`TS1-CSH-261126-001`, or `AAN-…` from before the centre code changed), so lists will show both formats for a while; check the longer ones are not cut off on screen.

## 1 Dec 2026 — Expense subcategories

The office can now give a centre's expense category subcategories (one level, optional), for example Fuel › Diesel, Petrol. On the phone: after the agent picks a category, show that category's subcategories as a second, optional picker. Leave it out when the category has none. An expense may be saved without one, and the office may set or change it later in the panel. Today's app keeps working without this: it ignores the new table and column, and an expense without a subcategory is fine.

### 1. Once: the new table and column, then a Scope reset

```sql
CREATE TABLE expense_subcategories (
  id TEXT PRIMARY KEY,
  category_id TEXT NOT NULL REFERENCES expense_categories (id),
  name TEXT NOT NULL,
  is_active INTEGER NOT NULL            -- 0: switched off; kept, an old expense may name it
);
ALTER TABLE expenses ADD COLUMN subcategory_id TEXT REFERENCES expense_subcategories (id);  -- null: none
```

Then do one **Scope reset** (under *Sync*) after the outbox has emptied, so the next `/bootstrap` is a full download and brings `expense_subcategories`, and the expenses come back with `subcategory_id`.

### 2. Every `/bootstrap`: store them

`expense_subcategories` is a reference table like `expense_categories`: it comes as `{ "replace": [rows] }`, the whole table, whenever any of it changed. Add it to the reference tables you replace in Step 3:

```sql
DELETE FROM expense_subcategories;
INSERT INTO expense_subcategories (id, category_id, name, is_active)
VALUES (:id, :category_id, :name, :is_active);                                       -- per row
```

The whole `expenses` upsert in Step 4, with the new column:

```sql
INSERT INTO expenses (id, center_id, user_id, user_name, category_id, subcategory_id, amount, note,
  status, number, receipt_photo_urls, decided_by_name, decision_reason, decision_remarks, created_at,
  updated_at, sync_state)
VALUES (:id, :center_id, :user_id, :user_name, :category_id, :subcategory_id, :amount, :note,
  :status, :number, :receipt_photo_urls, :decided_by_name, :decision_reason, :decision_remarks,
  :created_at, :updated_at, 'synced')
ON CONFLICT (id) DO UPDATE SET
  center_id = excluded.center_id, user_id = excluded.user_id, user_name = excluded.user_name,
  category_id = excluded.category_id,
  subcategory_id = excluded.subcategory_id,           -- new
  amount = excluded.amount, note = excluded.note,
  status = excluded.status, number = excluded.number,
  receipt_photo_urls = excluded.receipt_photo_urls, decided_by_name = excluded.decided_by_name,
  decision_reason = excluded.decision_reason,
  decision_remarks = excluded.decision_remarks,
  created_at = excluded.created_at, updated_at = excluded.updated_at, sync_state = 'synced'
WHERE expenses.sync_state = 'synced';
```

Add `DELETE FROM expense_subcategories;` to the sign-out reset, next to `DELETE FROM expense_categories;`.

### 3. Log an expense: the second picker and the write

```sql
-- Subcategories of the chosen category (active only); none: hide the picker
SELECT id, name FROM expense_subcategories
WHERE category_id = :category_id AND is_active = 1 ORDER BY name;

-- Queue the expense, with the subcategory (or NULL)
INSERT OR REPLACE INTO expenses (id, center_id, user_id, user_name, category_id, subcategory_id, amount,
  note, status, number, receipt_photo_urls, created_at, updated_at, sync_state)
VALUES (:id, :center, :me, :my_name, :category_id, :subcategory_id, :amount,
  :note, 'PENDING', NULL, '[]', :now, :now, 'pending');
```

The `PUT /expenses/{id}` body takes `subcategoryId` (optional; null or left out = none). It must be one of the chosen category's subcategories, else the server answers `422 INVALID_EXPENSE` with `details[].code` `SUBCATEGORY_NOT_IN_CATEGORY` on the field `subcategoryId`. Offer only the active ones; an expense written offline with one switched off since is accepted, not refused (corrected 30 Dec 2026). Clear the picked subcategory when the category changes.

### 4. Show it

```sql
-- My expenses, with the category and subcategory names
SELECT e.*, k.name AS category_name, s.name AS subcategory_name FROM expenses e
LEFT JOIN expense_categories k ON k.id = e.category_id
LEFT JOIN expense_subcategories s ON s.id = e.subcategory_id
WHERE e.user_id = :me AND e.center_id = :center
  AND (:status IS NULL OR e.status = :status)
ORDER BY e.created_at DESC;
```

Show it as "Fuel › Diesel" where the category is shown; just the category when `subcategory_id` is null.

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

**Nothing changes in the SQLite schema or in any query.** This entry is here so that this document is complete on its own.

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

**Nothing changes in the SQLite schema or in any query.** This entry is here so that this document is complete on its own.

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

Parts 2 to 5 correct this document or the screens; the server does not change for them. Parts 6 to 10 are server changes that add nothing to the phone's tables. Only part 1 adds something to `/bootstrap`, and only for an app that asks for it (`schema`, in part 1), so the build in use today keeps working after the server release.

### Part 1 — The Wallet's "today" figures count each entry on the office's day

**What was wrong.** *Today's movement* took every wallet entry **made** today. The office, the Day Book and the server count an entry on the day it **counts on**, which is a different day in two cases:

- After End My Day, cash sent or money spent counts for the next day. The phone still showed it under today.
- A collection or expense made yesterday and synced today counts for yesterday while yesterday is still open. The phone showed it under today.

The balance was right all along; only the three "today" figures differed. The mistake was in this document's query, not in the app.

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

**What was wrong.** This document's Home query and the supervisor's Agent status query counted every collection that is not a draft, rejected ones too. A rejected collection has given its stock and its payment back, so the server and the office do not count it until it is resubmitted (it is then Pending again and counts). No server change.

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

**What was missing.** This document gave the two Verification lists no search, so the app has one of its own (slip number and agent's name). The rule, for both lists: the text typed is looked for in the **slip number**, the **document number**, the **agent's name**, the name of **who handed it over** (the ragpicker, the MRF labourer or the driver) and the **vehicle's number**. Any part of the word matches, in capitals or small letters. No server change, no new column.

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
