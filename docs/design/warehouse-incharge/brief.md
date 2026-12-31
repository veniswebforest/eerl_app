# Warehouse Incharge: design brief

Everything needed to draw the Warehouse Incharge's phone screens in Figma. Written 31 Dec 2026. The server, the phone's data and the API for these screens are built and live; only the drawings are missing.

**On this page:** [1. The role](#1-the-role) · [2. Getting around](#2-getting-around-bottom-bar-drawer-bell) · [3. Modules and screens](#3-modules-and-screens-in-flow-order) · [4. Statuses](#4-statuses-and-the-words-on-screen) · [5. Sample data](#5-sample-data-one-story-for-every-frame) · [6. Each screen](#6-each-screen) · [7. Popups and messages](#7-popups-toasts-and-messages) · [8. Rules behind the screens](#8-rules-behind-the-screens) · [9. Left out on purpose](#9-left-out-on-purpose) · [10. Frames to copy the look from](#10-frames-to-copy-the-look-from) · [11. Where the data is](#11-where-the-data-is-for-building)

---

## 1. The role

| | |
|---|---|
| Role name on screen | **Warehouse Incharge** |
| Screen code prefix | **WH** (frames are named `WH-M01 …` to `WH-M05 …`, like `DR-M01` for the Driver and `PS-M01` for the Pickup Supervisor) |
| Role key in the app | `WAREHOUSE` |
| Works at | One or more warehouses |
| Menu entries of its own | `OB_ARRIVING` Arriving Today, `OB_APPROVED_TRIPS` Approved Trips |
| Shared entries (every role) | `HOME` Home, `PROFILE` Profile, `SYNC_STATUS` Sync Status, `NOTIFICATIONS` Notifications, `HELP` Help & Support |

**What the incharge does.** Our vehicles collect waste from pickup points and bring it to a warehouse. The Warehouse Incharge receives each vehicle:

```mermaid
flowchart TD
  A["Driver hands over at the warehouse,<br/>with the number of bags"] --> B["Trip is At the warehouse"]
  A2["No driver app (rented truck, or a driver<br/>not using the app): the supervisor or the<br/>office marks the trip as arrived"] --> B
  B --> C["Enter every stop that was<br/>left for the gate"]
  B --> D["Weighbridge: loaded weight,<br/>unloading, empty weight"]
  C --> E["Ready to check: every stop entered<br/>and both weights in"]
  D --> E
  E --> F{"Weighbridge within 3%<br/>of the stops' total?"}
  F -->|"yes"| G["Approve"]
  F -->|"no: flagged"| H["Approve with a note,<br/>or send back with a note"]
  H -->|"sent back"| B
  H -->|"approved"| G
  G --> I["The weights go into the warehouse's stock.<br/>Final: nothing changes after this"]
```

- Steps C and D can be done in either order.
- The 3% is a setting the office can change. Write it as a value in the words on screen ("within 3%"), never as a fixed rule.
- The incharge only sees and acts on trips coming to their own warehouses.

---

## 2. Getting around: bottom bar, drawer, bell

### Bottom bar: 4 tabs

The same dark green bar the Pickup Supervisor and the IEC Executive have (a rounded bar, 335 × 70, four icons, the open tab shows its name in light green).

| # | Tab | Icon | Opens | Menu entry |
|---|---|---|---|---|
| 1 | **Home** | house (the one the other bars use) | WH-M01 Home Screen | `HOME` |
| 2 | **Arriving** | a truck | WH-M02 Arriving Today | `OB_ARRIVING` |
| 3 | **Approved** | a circle with a tick | WH-M04 Approved Trips | `OB_APPROVED_TRIPS` |
| 4 | **Profile** | person (the one the other bars use) | WH-M05 Profile Screen | `PROFILE` |

- The bar shows on these four screens only (and their empty, offline and popup variants). Every other screen has the green back button at the top left and no bar.
- It is a **new component set** named `Warehouse Incharge Navbar` with four variants (Home, Arriving, Approved, Profile), made as a copy of the look of `IEC Executive Navbar`. Do not edit or reuse-and-change the other roles' bars.

### Side drawer

Opens from the menu icon at the top left of Home, like the Pickup Supervisor's. From top to bottom:

1. The person: photo, **Mehul Shah**, "Warehouse Incharge".
2. Arriving today
3. Approved trips
4. Sync Status
5. Notifications
6. Help & Support
7. Logout (red)
8. "Powered by Eco Vision"

### Bell

Top right of Home. A red dot when there is an unread notification. Opens WH-M05 Notifications.

### Not drawn here (the app already has them)

Login, the role switch for a person with more than one role, and the Sync Status screen are the app's existing screens. Do not draw them again.

---

## 3. Modules and screens, in flow order

Five modules, 43 frames. Draw them in this order, left to right, under the module's green header in Figma. The caption is the small grey line that sits above each frame ("Opens from: …").

### WH-M01 Home (6 frames)

| # | Frame name | Caption above it |
|---|---|---|
| 1 | `WH-M01 Home Screen` | Opens from: app start, and the Home tab. A working day at 12:20 pm. |
| 2 | `WH-M01 Home Screen · nothing today` | Opens from: app start, on a day with no trips to this warehouse. |
| 3 | `WH-M01 Home Screen · offline` | Opens from: app start with no connection. Everything still works; changes wait on the phone. |
| 4 | `WH-M01 Choose Warehouse` | Opens from: the warehouse name on Home. Only for a person who works at more than one warehouse. |
| 5 | `WH-M01 Side Drawer` | Opens from: the menu icon on Home. |
| 6 | `WH-M01 Home Screen · no warehouse yet` | Opens from: app start, when the office has not placed this person at a warehouse. |

### WH-M02 Arriving Today (5 frames)

| # | Frame name | Caption above it |
|---|---|---|
| 1 | `WH-M02 Arriving Today · On the Way` | Opens from: the Arriving tab, "Arriving today" in the drawer, "On the way" on Home, and the "Trip started" notification. |
| 2 | `WH-M02 Arriving Today · On the Way · Empty` | Opens from: the same, when no trip of today is still out. |
| 3 | `WH-M02 Arriving Today · At the Warehouse` | Opens from: the "At the warehouse" switch on this screen, and the tiles on Home. |
| 4 | `WH-M02 Arriving Today · At the Warehouse · Empty` | Opens from: the same, when nothing is waiting at the warehouse. |
| 5 | `WH-M02 Trip on the Way` | Opens from: a trip card under "On the way". Nothing can be changed here. |

### WH-M03 Trip at the Warehouse (21 frames)

| # | Frame name | Caption above it |
|---|---|---|
| 1 | `WH-M03 Trip at the Warehouse · just handed over` | Opens from: a trip card under "At the warehouse", and the "Trip at the warehouse" notification. The driver recorded every stop; only the weighbridge is left. |
| 2 | `WH-M03 Trip at the Warehouse · stops at the gate` | Opens from: the same. Three stops were left for the gate; the loaded weight is in. |
| 3 | `WH-M03 Trip at the Warehouse · ready to check` | Opens from: the same, once every stop is entered and both weights are in. |
| 4 | `WH-M03 Trip at the Warehouse · sent back` | Opens from: the same, after the trip was sent back with a note. |
| 5 | `WH-M03 Stop Record · recorded by the driver` | Opens from: a stop the driver recorded. Nothing can be changed here. |
| 6 | `WH-M03 Gate Entry · Sorted` | Opens from: "Enter collection" on a stop at the gate whose pickup point gives sorted material. |
| 7 | `WH-M03 Gate Entry · Mixed` | Opens from: "Enter collection" on a stop at the gate whose pickup point gives mixed waste. |
| 8 | `WH-M03 Gate Entry · Nothing Collected (0 kg)` | Opens from: "Nothing was collected" on either gate form. |
| 9 | `WH-M03 Gate Entry · Change a Gate Entry` | Opens from: "Change" on a stop the gate already entered. Allowed until the trip is approved. |
| 10 | `WH-M03 Gate Entry · Stop Saved Toast` | Opens from: Save on a gate form. Back on the trip, with a message. |
| 11 | `WH-M03 Weighbridge · nothing entered` | Opens from: "Weighbridge" on the trip. |
| 12 | `WH-M03 Weighbridge · loaded weight saved` | Opens from: the same, after the loaded weight is saved and unloading has started. |
| 13 | `WH-M03 Weighbridge · both weights in` | Opens from: the same, after the empty weight is saved. |
| 14 | `WH-M03 Weighbridge · empty weight too high` | Opens from: Save, when the empty weight is not less than the loaded weight. |
| 15 | `WH-M03 Check and Approve · within 3%` | Opens from: "Check and approve" on a trip that is ready to check. |
| 16 | `WH-M03 Check and Approve · above 3%` | Opens from: the same, when the difference is above the limit (flagged). |
| 17 | `WH-M03 Approve Popup` | Opens from: Approve, when the difference is within the limit. |
| 18 | `WH-M03 Approve with a Note` | Opens from: "Approve with a note", when the difference is above the limit. The note is required. |
| 19 | `WH-M03 Send Back` | Opens from: "Send back" on Check and Approve. The note is required. |
| 20 | `WH-M03 Trip Approved` | Opens from: a successful approval. |
| 21 | `WH-M03 Could Not Approve Popup` | Opens from: Approve or Send back, when the server says the trip is not ready or was already approved. |

### WH-M04 Approved Trips (3 frames)

| # | Frame name | Caption above it |
|---|---|---|
| 1 | `WH-M04 Approved Trips` | Opens from: the Approved tab, "Approved trips" in the drawer, and "See approved trips" after an approval. |
| 2 | `WH-M04 Approved Trips · Empty` | Opens from: the same, when no trip was approved in the last 30 days. |
| 3 | `WH-M04 Approved Trip` | Opens from: a trip in the list. Nothing can be changed here. |

### WH-M05 Profile, Notifications, Help (8 frames)

| # | Frame name | Caption above it |
|---|---|---|
| 1 | `WH-M05 Profile Screen` | Opens from: the Profile tab. |
| 2 | `WH-M05 Sync Data Popup` | Opens from: Sync Data on Profile, when changes are waiting to be sent. |
| 3 | `WH-M05 Already Synced Data Popup` | Opens from: Sync Data on Profile, when nothing is waiting. |
| 4 | `WH-M05 Logout Without Data Sync Popup` | Opens from: Logout, when changes are still waiting to be sent. |
| 5 | `WH-M05 Logout With Data Sync Popup` | Opens from: Logout, when everything has been sent. |
| 6 | `WH-M05 Notifications` | Opens from: the bell on Home, and Notifications in the drawer. |
| 7 | `WH-M05 Notifications · Empty` | Opens from: the same, with nothing to show. |
| 8 | `WH-M05 Help & Support` | Opens from: Help & Support in the drawer. |

---

## 4. Statuses and the words on screen

### A trip

| Value in the data (`pickup_trips.status`) | Chip on screen | Chip colour (copy an existing chip of this colour) | Where the incharge sees it |
|---|---|---|---|
| `PLANNED` | **Not started** | grey | Arriving today, On the way |
| `ON_ROUTE` | **On route** | blue | Arriving today, On the way |
| `AT_WAREHOUSE` | **At the warehouse** | amber | Arriving today, At the warehouse |
| `CHECKING` | **Ready to check** (the outbound docs and the other roles' screens call this state "Being checked"; for the incharge it is the moment to act, so the chip says so) | green outline | Arriving today, At the warehouse (listed first) |
| `APPROVED` | **Approved** | green | Approved trips |
| `CANCELLED` | not shown | — | A cancelled trip is not listed for the incharge |

Two more markers, shown beside the chip:

| Marker | When | Colour |
|---|---|---|
| **Flagged** | The difference is above the limit (`variance_flagged = 1`) | red |
| **Sent back** | The trip is At the warehouse and has a send-back note (`sent_back_note`) | red outline |

A trip moves to **Ready to check** by itself (the server does it) once no stop is waiting at the gate and both weights are in. The incharge never presses anything for it.

### A stop on a trip

| Value (`trip_stops.status`) | Chip | Colour | Meaning |
|---|---|---|---|
| `PLANNED` | **Pending** | amber | Not visited yet. Only on a trip still on the way: at the hand-over every stop not recorded becomes At gate |
| `AT_GATE` | **At gate** | amber, with a warehouse icon | Left for the gate: the incharge enters it |
| `COLLECTED` | **Collected** | green, with a tick | Recorded, with its weight |
| `NOT_COLLECTED` | **0 kg** | grey, with a scale icon | Visited, nothing taken, with the reason |
| `SOURCE_CANCELLED` | **Cancelled by source** | purple | The customer called it off, with the reason |

The Collected, Pending, 0 kg and Cancelled by source chips already exist on the Driver's "Trip Stops" frame: copy them. Who recorded a stop shows as a small grey tag: **By driver** or **By gate** (`entry_method`).

### Small notes on a stop (shown under the stop's name, grey, when true)

| Note | When |
|---|---|
| Location not matched · 240 m from the pin | `gps_matched = 0` (with `distance_m`) |
| Stop chosen by hand | `picked_by_hand = 1` |
| Recorded later | `recorded_later = 1` |
| Recorded out of order | `out_of_order = 1` |

### Reasons

| For | Choices |
|---|---|
| Nothing collected (0 kg) | Closed · No material · Refused · Not reachable · Vehicle full · Other (a note is then required) |
| Cancelled by source (read-only here) | Closed · No material · Holiday · Shifted · Other |

### How a difference reads

`difference = weighbridge net − stops' total`. Always show kg and percent together, with "less" or "more":

- `−20 kg (1.6% less)` when less came in than the stops say.
- `+65 kg (6.1% more)` when more came in.
- When the stops' total is 0 kg there is no percent: show `+40 kg` alone, and any difference is flagged.
- Pieces (for example e-waste counted in pieces) never count in the kg figures. Show them beside the total: `1,260 kg + 25 pcs`.

---

## 5. Sample data: one story for every frame

Use this story on every frame, so the frames agree with each other and with the Driver's frames already in the file. Do not invent other names or numbers.

**Today:** Thu 22 Oct 2026. **Warehouse:** Adajan Central Warehouse (code ACW). **Incharge:** Mehul Shah. He also works at **Sachin Warehouse** (for the Choose Warehouse frame). **Pickup Supervisor:** Kiran Shah.

### Today's five trips to Adajan Central Warehouse

| Trip | Number | Shift | Vehicle | Driver, labour | Stops | Where it is at 12:20 pm |
|---|---|---|---|---|---|---|
| **Adajan Morning** | ACW-TRP-261022-001 | Morning · 8:00 am – 2:00 pm | GJ-05-BX-1234 | Vikram Singh, Ravi | 7 | Ready to check |
| **Vesu Morning** | ACW-TRP-261022-002 | Morning · 8:00 am – 2:00 pm | GJ-05-CD-5678 | Imran Shaikh, Mahesh | 5 | At the warehouse: 3 stops at the gate, loaded weight in |
| **Pal Morning** | ACW-TRP-261022-003 | Morning · 8:00 am – 2:00 pm | GJ-05-AB-1234 | Ramesh Patel, Suresh | 9 | On route since 8:10 am, 4 of 9 stops done, 410 kg so far |
| **Piplod Morning** | ACW-TRP-261022-004 | Morning · 8:00 am – 2:00 pm | Rented truck GJ-05-T-4521 · Shiv Transport | Bharat (the transporter's driver), no labour | 6 | Not started (a rented truck has no driver app) |
| **Adajan Afternoon** | ACW-TRP-261022-005 | Afternoon · 2:00 – 5:00 pm | GJ-05-BX-1234 | Vikram Singh, Ravi | 6 | Not started |

### Adajan Morning (the trip within the limit)

Handed over by the driver at **11:20 am** with **42 bags**. The driver recorded all seven stops.

| Stop | Pickup point | Sorted or Mixed | Outcome | Recorded |
|---|---|---|---|---|
| 1 | Green Park Society | Mixed | Collected · 120 kg | By driver |
| 2 | Hotel Rajdhani | Sorted | Collected · PET Bottles 50 kg, Cardboard 35 kg (85 kg) · recorded 7:52 am | By driver |
| 3 | Navratri Ground (event) | Mixed | Collected · 215 kg · note "Location not matched · 240 m from the pin" | By driver |
| 4 | City Bakery | Sorted | 0 kg · No material today | By driver |
| 5 | XYZ Textile Mills | Sorted | Cancelled by source · Closed for stock-taking | By driver |
| 6 | ABC Textile Mills | Sorted | Collected · PET Bottles 220 kg, HDPE Rigid 270 kg, Cardboard 50 kg, E-Waste 25 pcs (540 kg + 25 pcs) · note "Recorded later" | By driver |
| 7 | Shree Sai Dairy | Mixed | Collected · 300 kg | By driver |

- **Stops' total: 1,260 kg + 25 pcs.** By item: Mixed waste 635 kg · PET Bottles 270 kg · HDPE Rigid 270 kg · Cardboard 85 kg · E-Waste 25 pcs.
- **Weighbridge:** loaded 8,940 kg (entered 11:28 am) · unloading 11:30 am to 11:40 am · empty 7,700 kg (entered 11:42 am) · **net 1,240 kg** · weighed 11:42 am by Mehul Shah · bags received 42 · one slip photo.
- **Difference: −20 kg (1.6% less). Within 3%.**
- Approved at **12:25 pm** by Mehul Shah, no note.

(These are the same figures the Driver's "Trip Stops", "Hand over" and "Received at Warehouse" frames show.)

The phone keeps **one weighing time** (when both weights were in) and the two unloading times. It does not keep a separate time for the loaded weight, so no screen shows one.

### Vesu Morning (the trip above the limit)

The driver's scale stopped working after stop 2, so he left stops 3, 4 and 5 for the gate, each with a rough figure. Handed over at **12:05 pm** with **31 bags**.

| Stop | Pickup point | Sorted or Mixed | From the driver | Entered at the gate |
|---|---|---|---|---|
| 1 | Sunrise School | Mixed | Collected · 180 kg | — |
| 2 | Krishna Kirana Store | Sorted | Collected · Cardboard 60 kg, PET Bottles 40 kg | — |
| 3 | Vesu Residency | Mixed | At gate · rough figure about 300 kg | Collected · 320 kg |
| 4 | Hotel Sai Palace | Sorted (Cardboard, PET Bottles) | At gate · rough figure about 80 kg | Collected · Cardboard 55 kg, PET Bottles 25 kg |
| 5 | Royal Plaza Offices | Mixed | At gate · rough figure about 400 kg | Collected · 380 kg |

- **At 12:20 pm** (frame "stops at the gate"): stops 1 and 2 are in (280 kg so far), stops 3 to 5 wait at the gate, the loaded weight **9,725 kg** was saved at 12:10 pm, the empty weight is still missing.
- **After the gate entries:** stops' total **1,060 kg**. By item: Mixed waste 880 kg · Cardboard 115 kg · PET Bottles 65 kg.
- **Weighbridge:** loaded 9,725 kg (entered 12:10 pm) · unloading 12:15 pm to 12:35 pm · empty 8,600 kg (entered 12:38 pm) · **net 1,125 kg** · weighed 12:38 pm by Mehul Shah · bags received 30 (the driver handed over 31).
- **Difference: +65 kg (6.1% more). Above 3%: flagged.**
- **Sent back** at 12:55 pm with the note: "Stop 5 looks low for the bags that came. Weigh Royal Plaza Offices again."
- **Approved with a note** at 1:10 pm: "Stop 5 weighed again and it is right. The cardboard came in wet."
- For the 0 kg gate frame, show Hotel Sai Palace answered the other way: Nothing collected · Closed.

### Approved trips (the list, as it reads at 1:15 pm)

| Day | Trip | Net | Difference | Approved |
|---|---|---|---|---|
| Today | Vesu Morning · ACW-TRP-261022-002 | 1,125 kg | +65 kg (6.1% more) · Approved with a note | 1:10 pm · Mehul Shah |
| Today | Adajan Morning · ACW-TRP-261022-001 | 1,240 kg | −20 kg (1.6% less) | 12:25 pm · Mehul Shah |
| Wed 21 Oct | Pal Morning · ACW-TRP-261021-003 | 1,020 kg | +8 kg (0.8% more) | 1:05 pm · Mehul Shah |
| Wed 21 Oct | Vesu Morning · ACW-TRP-261021-002 | 905 kg | +41 kg (4.7% more) · Approved with a note: "Rain on the route: the load came in wet." | 12:40 pm · Mehul Shah |
| Wed 21 Oct | Adajan Morning · ACW-TRP-261021-001 | 1,180 kg | −12 kg (1.0% less) | 12:10 pm · Mehul Shah |

### Formats

- Weights in kg with a thousands comma and up to 3 decimals, no trailing zeros: `1,240 kg`, `85.5 kg`.
- Times `8:00 am`, ranges `8:00 am – 2:00 pm`. Dates `Thu 22 Oct 2026` in a header, `Wed 21 Oct` in a list.
- Always "warehouse", never "store". "Pickup point" for the place we collect from.

---

## 6. Each screen

Each screen lists what it **shows** from top to bottom, its **buttons**, and its **states**. "Build like" names the existing frame whose look to copy (links in section 10).

### WH-M01 Home

**1. Home Screen** (a working day, 12:20 pm). Build like: the Pickup Supervisor's Home Screen.

Shows:
1. Header: menu icon (opens the drawer) · "Welcome back" · "Thu 22 Oct 2026 · Adajan Central Warehouse" with a small down arrow after the warehouse name (because Mehul works at two) · bell with a red dot.
2. Connection card (the existing one): "You're Online · Last synced 2 min ago" with **Sync Now**.
3. Card **Needs your attention**, sub-line "Trips waiting for you at the warehouse", four tiles:
   - **To approve** `01` (trips Ready to check)
   - **To weigh** `01` (trips At the warehouse with a weight missing)
   - **Stops at the gate** `03` (stops waiting to be entered)
   - **On route** `01` (today's trips on their way)
4. Card **Today at the warehouse**: "Weighed in today" **1,240 kg net** · small line "1 of 5 trips weighed · 0 approved".
5. Section **At the warehouse (2)** with "See all": two trip cards.
   - Adajan Morning · chip **Ready to check** · "Morning · 8:00 am – 2:00 pm" · "GJ-05-BX-1234 · Vikram Singh, Ravi" · "Handed over 11:20 am · 42 bags" · "Stops 1,260 kg · Weighbridge 1,240 kg · −20 kg (1.6% less)" · button **Check and approve**.
   - Vesu Morning · chip **At the warehouse** · "GJ-05-CD-5678 · Imran Shaikh, Mahesh" · "Handed over 12:05 pm · 31 bags" · two small lines "Gate: 3 stops to enter" and "Weighbridge: empty weight needed" · button **Open trip**.
6. Section **On the way (3)** with "See all": three one-line rows: "Pal Morning · On route · 4 of 9 stops", "Piplod Morning · Not started · Rented truck", "Adajan Afternoon · Starts 2:00 pm".
7. Bottom bar, Home open.

Buttons: menu icon → drawer · warehouse name → Choose Warehouse · bell → Notifications · Sync Now · each tile → Arriving Today on the matching switch · a trip card or its button → that trip (WH-M03, or Check and Approve when it is ready) · "See all" → Arriving Today.

**2. Home Screen · nothing today.** The header and connection card as above, all four tiles `00`, "Weighed in today 0 kg", and in place of the two sections one empty message with an icon: **"No trips are coming to Adajan Central Warehouse today."** and under it "Trips show here on the day they run." Build like: the Driver's Home Screen · no trip today.

**3. Home Screen · offline.** Frame 1 with the connection card in its offline form: "You're Offline · Saved offline. Will sync when online." and, because one gate entry is waiting, "1 change not sent yet". Build like: the Driver's Home Screen · offline.

**4. Choose Warehouse.** A bottom sheet over Home (the page behind is dimmed). Title "Choose warehouse", sub-line "You see the trips of the warehouse you choose." Two rows with a radio button: **Adajan Central Warehouse** (chosen, tag "Main") and **Sachin Warehouse**. Button **Show this warehouse**. The app opens on the warehouse marked as the person's main one. A person with one warehouse never sees this sheet, and their header shows no arrow.

**5. Side Drawer.** As listed in section 2. Build like: the Pickup Supervisor's Side drawer, with this role's entries.

**6. Home Screen · no warehouse yet.** The header (date only, no warehouse), then one message card with an icon: **"You are not placed at a warehouse yet."** and "Ask the office to add you to a warehouse. Your screens open as soon as they do." Button **Sync Now**. No tiles, no lists. Bottom bar, Home open.

### WH-M02 Arriving Today

**1. Arriving Today · On the Way.** Build like: the Pickup Supervisor's Approval Requests (title, the two-way switch at the top, a list of cards).

Shows:
1. Title **Arriving today**, sub-line "Adajan Central Warehouse · Thu 22 Oct". (A top-level screen: no back button.)
2. A two-way switch: **On the way (3)** (open) · **At the warehouse (2)**.
3. Trip cards, trips on route first, then by shift start:
   - **Pal Morning** · chip **On route** · "Morning · 8:00 am – 2:00 pm · ACW-TRP-261022-003" · "GJ-05-AB-1234 · Ramesh Patel, Suresh" · "Started 8:10 am" · a progress bar "4 of 9 stops done · 410 kg so far" · button **Call driver** (outline, phone icon).
   - **Piplod Morning** · chip **Not started** and a grey tag **Rented truck** · "Morning · 8:00 am – 2:00 pm · ACW-TRP-261022-004" · "GJ-05-T-4521 · Shiv Transport · Bharat" · a grey line "No driver app on a rented truck. Its 6 stops are entered at the gate when it arrives." · **Call driver**.
   - **Adajan Afternoon** · chip **Not started** · "Afternoon · 2:00 – 5:00 pm · ACW-TRP-261022-005" · "GJ-05-BX-1234 · Vikram Singh, Ravi" · "6 stops · starts 2:00 pm" · **Call driver**.
4. Bottom bar, Arriving open.

Buttons: the switch · a card → Trip on the Way · Call driver (opens the phone's dialer; hidden when the trip has no driver number).

**2. On the Way · Empty.** The title and switch ("On the way (0)"), then an empty message with an icon: **"No trips on the way."** and "Today's trips show here until they reach the warehouse."

**3. Arriving Today · At the Warehouse.** The same screen with the switch on **At the warehouse (2)**. Trips Ready to check come first, then by hand-over time.

- **Adajan Morning** · chip **Ready to check** · "Morning · 8:00 am – 2:00 pm · ACW-TRP-261022-001" · "GJ-05-BX-1234 · Vikram Singh, Ravi" · "Handed over 11:20 am · 42 bags" · a row of three small ticks "Gate ✓ · Weighbridge ✓ · Check" · "Stops 1,260 kg · Weighbridge 1,240 kg" · "−20 kg (1.6% less)" in amber · button **Check and approve**.
- **Vesu Morning** · chip **At the warehouse** · "… · ACW-TRP-261022-002" · "GJ-05-CD-5678 · Imran Shaikh, Mahesh" · "Handed over 12:05 pm · 31 bags" · "Gate: 3 stops to enter" · "Weighbridge: empty weight needed" · button **Open trip**.

Also specify (in the card's layout, not as extra frames): a flagged trip shows the red **Flagged** marker and its difference in red; a sent-back trip shows the **Sent back** marker and the first line of its note.

**4. At the Warehouse · Empty.** **"Nothing at the warehouse."** and "A trip shows here when its driver hands over."

**5. Trip on the Way** (Pal Morning). Build like: the Driver's Trip Stops, with every button removed.

Shows:
1. Back button · title **Pal Morning** · chip **On route**.
2. Trip card: "Morning · 8:00 am – 2:00 pm" · "ACW-TRP-261022-003" · "GJ-05-AB-1234 · Ramesh Patel, Suresh" · "Coming to Adajan Central Warehouse" · four count tiles **4 Collected · 5 Pending · 0 0 kg · 0 Cancelled** · "Collected so far 410 kg" · "Started 8:10 am".
3. A grey info line: "You can enter stops and weights once this trip is handed over at the warehouse."
4. **Still to collect (5)**: stop rows with name, Sorted or Mixed, "Stop 5 of 9", chip Pending.
5. **Done (4)**: stop rows with the chip and the weight ("Collected · 120 kg").
6. Button **Call driver** (outline, full width).

For a rented truck this screen shows the trip card, the line "No driver app on a rented truck. Its stops are entered at the gate when it arrives." and all its stops as Pending.

### WH-M03 Trip at the Warehouse

The trip page is the centre of this module. From it the incharge opens a stop, the weighbridge, and the check.

**1. Trip at the Warehouse · just handed over** (Adajan Morning at 11:20 am). Build like: the Driver's Trip Summary and Received at Warehouse (the cards and rows), and Trip Stops (the stop list).

Shows:
1. Back button · title **Adajan Morning** · chip **At the warehouse**.
2. Trip card: "Morning · 8:00 am – 2:00 pm · ACW-TRP-261022-001" · "GJ-05-BX-1234 · Vikram Singh, Ravi" · "Handed over 11:20 am · 42 bags" · button **Call driver** (small, outline).
3. Card **What is left to do**, three rows, each with a state at the right and an arrow:
   - **1 · Stops at the gate** — "Nothing to enter" with a green tick
   - **2 · Weighbridge** — "Not weighed yet" in amber
   - **3 · Check and approve** — greyed out, "Opens when every stop is entered and both weights are in"
4. Card **Total of the stops**: big figure **1,260 kg + 25 pcs**, then the rows by item (Mixed waste 635 kg, PET Bottles 270 kg, HDPE Rigid 270 kg, Cardboard 85 kg, E-Waste 25 pcs).
5. **Stops (7)**: the seven stops of the story, each a row: name · Sorted or Mixed · "Stop 3" · chip · weight at the right · the tag By driver · any small note ("Location not matched · 240 m from the pin").
6. A button pinned at the bottom: **Enter weighbridge**.

Buttons: Call driver · row 1 scrolls to the stops · row 2 and the bottom button → Weighbridge · a stop → its record (frame 5).

The bottom button always names the next thing to do: **Enter gate stops** while a stop waits at the gate, else **Enter weighbridge** while a weight is missing, else **Check and approve**.

**2. Trip at the Warehouse · stops at the gate** (Vesu Morning at 12:20 pm).

The same page, with:
- "Handed over 12:05 pm · 31 bags".
- What is left to do: **1 · Stops at the gate** "3 to enter" in amber · **2 · Weighbridge** "Loaded 9,725 kg · empty weight needed" in amber · **3 · Check and approve** greyed out.
- Total of the stops: **280 kg so far**, with a grey line "3 stops still to enter".
- Stops (5), **the gate's work first**:
  - Vesu Residency · Mixed · Stop 3 · chip **At gate** · "Driver's rough figure: about 300 kg" · button **Enter collection**
  - Hotel Sai Palace · Sorted · Stop 4 · chip **At gate** · "Driver's rough figure: about 80 kg" · **Enter collection**
  - Royal Plaza Offices · Mixed · Stop 5 · chip **At gate** · "Driver's rough figure: about 400 kg" · **Enter collection**
  - Sunrise School · Mixed · Stop 1 · Collected · 180 kg · By driver
  - Krishna Kirana Store · Sorted · Stop 2 · Collected · 100 kg · By driver
- Bottom button: **Enter gate stops** (opens the first stop at the gate).
- The "Driver's rough figure" line shows only when the driver gave one. A rented truck's stops, and the stops of a trip completed for the driver, have none.

Also specify, as text variants of the trip card (no extra frame):
- A trip the supervisor completed for a driver not using the app: in place of "Handed over …", "Completed for the driver by Kiran Shah · 12:05 pm" and the supervisor's note if there is one. When the trip has no bag count, show "Bags handed over: not counted".
- A rented truck: "Rented truck · Shiv Transport · Bharat" in place of the van and team; every stop is At gate.

**3. Trip at the Warehouse · ready to check** (Vesu Morning at 12:50 pm, all entered).

- Chip **Ready to check** and the red marker **Flagged**.
- What is left to do: 1 "All entered" ✓ · 2 "Net 1,125 kg" ✓ · **3 · Check and approve** "Ready" in green, the row is no longer grey.
- Total of the stops: **1,060 kg** by item (Mixed waste 880 kg, Cardboard 115 kg, PET Bottles 65 kg).
- Stops (5): all Collected; stops 3, 4 and 5 carry the tag **By gate** and a small **Change** link; stops 1 and 2 By driver. (Changing a gate entry now takes the trip back to At the warehouse until the server has checked it again.)
- Bottom button: **Check and approve**.

**4. Trip at the Warehouse · sent back** (Vesu Morning at 12:55 pm).

Frame 3 with:
- Chip **At the warehouse** and the marker **Sent back**.
- A red-outlined banner under the trip card: **"Sent back at 12:55 pm"** · the note "Stop 5 looks low for the bags that came. Weigh Royal Plaza Offices again." · a grey line "Change a gate entry or save the weighbridge again. The trip is then checked again."
- What is left to do: 3 is greyed out again with "Checked again after your next save".
- Bottom button: **Enter weighbridge** (outline) and, above it, nothing else. The **Change** links on the gate's stops are how the entry is corrected.

**5. Stop Record · recorded by the driver** (Hotel Rajdhani, stop 2 of Adajan Morning). Build like: the Driver's Collection Record · Hotel Rajdhani (read-only).

Shows: back button · title **Hotel Rajdhani** · sub-line "Stop 2 of 7 · Sorted" · chip Collected · the total **85 kg** and the items with their weights (PET Bottles 50 kg, Cardboard 35 kg) · the photos · the driver's note if any · "Recorded 7:52 am by Vikram Singh (driver)" · a grey line at the bottom: **"The driver recorded this stop. Only the driver's correction can change it."** No buttons.

A 0 kg stop shows its reason in place of the items; a stop the customer cancelled shows "Cancelled by source" and its reason.

**6. Gate Entry · Sorted** (Hotel Sai Palace, stop 4 of Vesu Morning). Build like: the Driver's Sorted Waste Form · filled.

Shows:
1. Back button · title **Enter collection**.
2. Stop card: **Hotel Sai Palace** · "Stop 4 of 5 · Sorted" · tag **At gate** · "Driver's rough figure: about 80 kg".
3. One row per material of this pickup point, in its own order: the material's name, a weight box with its unit in front (**KG** or **PCS**), and a small camera button for a photo of that material (optional). Filled: Cardboard `55` KG · PET Bottles `25` KG.
4. "Total 80 kg" (updates as the boxes are filled; pieces shown beside, never added to kg).
5. **Photos (optional)**: the capture box and thumbnails, "Up to 10 photos. Supported: JPG, PNG (Max 5MB)."
6. **Note (optional)**: a text box, up to 300 characters.
7. Button **Save stop**.
8. A text link under it: **Nothing was collected**.

Rules to show: at least one material needs a weight above 0; each weight up to 100,000; a material left empty is simply not sent. Field messages: "Enter a weight for at least one material." · "Enter more than 0." · "That is more than a vehicle carries."

**7. Gate Entry · Mixed** (Vesu Residency, stop 3). Build like: the Driver's Mixed Waste Form.

Shows: back button · **Enter collection** · stop card (Vesu Residency · "Stop 3 of 5 · Mixed" · At gate · "Driver's rough figure: about 300 kg") · **Weight (KG) \*** box filled `320` · Photos (optional) · Note (optional) · **Save stop** · the link **Nothing was collected**.

When the office has not set up the Mixed waste material, the form is blocked: the weight box is disabled and an amber line says **"Mixed waste is not set up yet. Ask the office."** (State this in the frame's notes; no extra frame.)

**8. Gate Entry · Nothing Collected (0 kg)** (Hotel Sai Palace). Build like: the Driver's Nothing Collected (0 kg).

Shows: back button · title **Nothing collected** · stop card · **Why? \*** six choices, one chosen: Closed (chosen) · No material · Refused · Not reachable · Vehicle full · Other · **Note** (optional; becomes required, marked \*, when Other is chosen; up to 300 characters) · button **Save as 0 kg**.

Message when Other is chosen with no note: "Say what happened."

**9. Gate Entry · Change a Gate Entry** (Royal Plaza Offices, stop 5, after the send-back).

Frame 7 with the title **Change gate entry**, the tag **By gate** in place of At gate, the weight box filled with the saved `380`, the earlier photos, and an info line under the stop card: "Entered at the gate at 12:44 pm by Mehul Shah. You can change it until the trip is approved." Button **Save changes**.

**10. Gate Entry · Stop Saved Toast.** Frame 2 again, after Vesu Residency is saved: that stop now reads Collected · 320 kg · By gate with a Change link, "2 to enter", "600 kg so far", and a green message at the top (the existing toast): **"Stop saved"** · "2 more stops at the gate." Build the toast like: the Pickup Supervisor's Flag Marked Done toast.

**11. Weighbridge · nothing entered** (Adajan Morning). Build like: the Driver's Hand Over at Warehouse (cards, the number box with its unit) and Mixed Waste Form (the photo box).

Shows:
1. Back button · title **Weighbridge** · sub-line "Adajan Morning · GJ-05-BX-1234".
2. Card **1 · Loaded weight**: label "Vehicle with its load (KG)" · a number box with **KG** in front · hint "Weigh the vehicle as it came in."
3. Card **2 · Unloading**: two buttons side by side, **Start unloading** (active) and **Unloading done** (greyed out until started).
4. Card **3 · Empty weight**: label "Empty vehicle (KG)" · number box · hint "Weigh the vehicle again after unloading." · a row "Net weight —".
5. Card **Bags received**: a whole-number box with **BAGS** in front · hint "The driver handed over 42 bags."
6. Card **Weighbridge slip (optional)**: the capture box, "Up to 10 photos. Supported: JPG, PNG (Max 5MB)."
7. Button **Save**. Under it a grey line: "You can save one part now and the rest later. The driver and the supervisor are told when both weights are in."

**12. Weighbridge · loaded weight saved.** Card 1 reads `8,940` with a green tick and "Saved". Card 2 shows "Started 11:30 am" and **Unloading done** is now active. Cards 3 to 5 are still empty. Button **Save**.

**13. Weighbridge · both weights in.** Card 1 `8,940` "Saved" · Card 2 "Started 11:30 am · Done 11:40 am" with a tick · Card 3 `7,700` "Saved", the row **Net weight 1,240 kg** in bold and under it "Weighed 11:42 am by Mehul Shah" · Bags received `42` · one slip photo · a green line "Both weights are in. The trip is checked now." · button **Save changes**, and a second button **Back to the trip** (outline).

Everything on this screen stays changeable until the trip is approved.

**14. Weighbridge · empty weight too high.** Frame 13 with the empty weight typed as `9,000`: the box is outlined red, with the message under it **"The empty weight must be less than the loaded weight."** The net row reads "—". Save is still there.

Other things to specify on this screen: both weights more than 0 and up to 100,000 kg; bags a whole number from 0 to 10,000; saved without a connection, the green line reads "Saved on this phone. It will be sent when you are online."

**15. Check and Approve · within 3%** (Adajan Morning). Build like: the Driver's Received at Warehouse (the comparison card).

Shows:
1. Back button · title **Check and approve** · sub-line "Adajan Morning · ACW-TRP-261022-001".
2. Card **The difference**: a green chip **Within 3%** · three rows: "Total of the stops **1,260 kg**" · "Weighbridge net **1,240 kg**" · "Difference **−20 kg (1.6% less)**" · a grey line "E-Waste 25 pcs is counted, not weighed."
3. Card **Weighbridge**: With load 8,940 kg · Empty vehicle 7,700 kg · Net 1,240 kg · Unloading 11:30 am – 11:40 am · the slip photo as a thumbnail.
4. Card **Bags**: Handed over 42 · Received 42.
5. Card **By item** (what goes into stock): Mixed waste 635 kg · PET Bottles 270 kg · HDPE Rigid 270 kg · Cardboard 85 kg · E-Waste 25 pcs.
6. Card **Worth a look (2)**: "Navratri Ground (event) · Location not matched · 240 m from the pin" · "ABC Textile Mills · Recorded later". Each row opens the stop. (When there is nothing: the card is not shown.)
7. Two buttons at the bottom: **Approve** (green, full width) and under it **Send back** (outline).

**16. Check and Approve · above 3%** (Vesu Morning).

The same screen with: a red chip **Above 3% · Flagged** · rows "Total of the stops 1,060 kg", "Weighbridge net 1,125 kg", "Difference **+65 kg (6.1% more)**" in red · an amber line under the card: "The difference is above 3%. Approve it with a note saying why, or send it back to be checked." · Bags: Handed over 31 · Received 30 · By item: Mixed waste 880 kg, Cardboard 115 kg, PET Bottles 65 kg · Worth a look (3): the three stops entered at the gate ("Vesu Residency · Entered at the gate · rough figure 300 kg, entered 320 kg", and the same for the other two) · buttons **Approve with a note** (green) and **Send back** (outline).

**17. Approve Popup** (within the limit). A popup in the middle of the screen, the page behind dimmed. Build like: the Pickup Supervisor's Escalate Confirmation Popup.

"**Approve this trip?**" · "The stops' weights, 1,260 kg and 25 pcs, go into Adajan Central Warehouse's stock. This is final: nothing can be changed after." · an optional box "Note (optional)" · buttons **Approve** (green) and **Cancel**.

**18. Approve with a Note** (above the limit). A bottom sheet. Build like: the Pickup Supervisor's Decline a Request (the sheet, the text box, two buttons), with a green main button.

"**Approve with a note**" · "The difference is +65 kg (6.1% more), above 3%. Say why it is fine." · a text box **Note \*** filled "Stop 5 weighed again and it is right. The cardboard came in wet." (up to 500 characters) · buttons **Approve** (green) and **Cancel** (grey). With the box empty, the message under it reads **"Add a note: the difference is above 3%."**

**19. Send Back.** The same bottom sheet: "**Send back to be checked**" · "The trip goes back to At the warehouse with your note. It is checked again after the next gate entry or weighbridge save." · **What should be checked? \*** filled "Stop 5 looks low for the bags that came. Weigh Royal Plaza Offices again." (up to 500 characters) · buttons **Send back** (red) and **Cancel**. Empty box: "Say what should be checked."

**20. Trip Approved.** A full success screen. Build like: the Driver's Pickup Successful · last stop.

A green tick · "**Trip approved**" · "Adajan Morning · ACW-TRP-261022-001" · a small card: "Added to stock **1,260 kg + 25 pcs**" · "Weighbridge net 1,240 kg · −20 kg (1.6% less)" · "Approved 12:25 pm by Mehul Shah" · a grey line "The driver and the supervisor have been told." · buttons **Back to Arriving today** (green) and **See approved trips** (outline).

**21. Could Not Approve Popup.** The popup of frame 17 with an amber warning icon: "**This trip is not ready to check**" · "A stop or a weight is still missing on the server. Sync and look at the trip again." · one button **Sync and go back**.

The same popup is used with other words when the trip was approved by someone else meanwhile: "**This trip is already approved**" · "Nothing more can change on it." · button **See approved trips**. (Write this second wording in the frame's notes; no extra frame.)

### WH-M04 Approved Trips

**1. Approved Trips.** Build like: the Pickup Supervisor's Approved Trip List.

Shows:
1. Title **Approved trips**, sub-line "Adajan Central Warehouse · last 30 days". (Top-level: no back button.)
2. Day headings with the day's total at the right: **Today · 2 trips · 2,365 kg net**, **Wed 21 Oct · 3 trips · 3,105 kg net**.
3. Under each day, one card per trip, newest first (the five trips of the story): route name · trip number · "GJ-05-BX-1234 · Vikram Singh" · "**1,240 kg net**" · the difference in grey, or in red with the marker **Approved with a note** when it was flagged · "Approved 12:25 pm · Mehul Shah".
4. Bottom bar, Approved open.

Button: a card → Approved Trip.

**2. Approved Trips · Empty.** **"No approved trips yet."** and "Trips you approve show here for 30 days."

**3. Approved Trip** (Vesu Morning, approved with a note). Read-only.

Shows: back button · title **Vesu Morning** · chip **Approved** · the trip card (shift, number, vehicle, driver and labour, "Handed over 12:05 pm · 31 bags") · card **Approved**: "1:10 pm by Mehul Shah" and the note in a quote box · card **The difference**: Total of the stops 1,060 kg · Weighbridge net 1,125 kg · Difference +65 kg (6.1% more) · a small red marker "Was above 3%" · card **Weighbridge**: With load 9,725 kg · Empty vehicle 8,600 kg · Net 1,125 kg · Unloading 12:15 pm – 12:35 pm · Bags handed over 31 · received 30 · the slip photo · "Weighed 12:38 pm by Mehul Shah" · card **Added to stock, by item**: Mixed waste 880 kg · Cardboard 115 kg · PET Bottles 65 kg · **Stops (5)**: the read-only list, each opening its record · a grey line at the bottom "An approved trip cannot be changed." No buttons.

### WH-M05 Profile, Notifications, Help

**1. Profile Screen.** Build like: the Driver's Profile Screen, changing only the person and the details.

Shows: title **User Profile**, sub-line "Account details & info" · the language switch "EN" · photo, **Mehul Shah**, "Warehouse Incharge" · section **Account Information**: "My warehouses" Adajan Central Warehouse (Main), Sachin Warehouse · "Mobile Number" +91 12345 43215 · "Role" Warehouse Incharge · "Session Expires" Expires in 6h 24m · section **Actions**: **Sync Data** "Sync your offline data" · section **Account**: **Logout** "Sign out from your account" · bottom bar, Profile open. (The Driver's "Driver code" row is not on this screen.)

**2 to 5. The four popups.** Exactly the Driver's four (Sync Data Popup, Already Synced Data Popup, Logout Without Data Sync Popup, Logout With Data Sync Popup), over this role's Profile. Keep their words: "Sync Offline Data" · "2 changes not sent yet" · **Sync Now**; "Data Already Synced" · **Back**; "Are you sure you want to log out?" · "Any unsynced offline data will remain on this device until your next sign-in." · (when something is waiting) "2 changes not sent yet: sync first" · **No** / **Yes**.

**6. Notifications.** Build like: the Pickup Supervisor's Notification Screen. The incharge gets two kinds; show four rows, the first two unread:

| Title | Body | Time | Tapping opens |
|---|---|---|---|
| **Trip at the warehouse** | Vesu Morning has handed over with 31 bags. | 12:05 pm | The trip at the warehouse |
| **Trip at the warehouse** | Adajan Morning has handed over with 42 bags. | 11:20 am | The trip at the warehouse |
| **Trip started** | Pal Morning, Ramesh Patel is on the way. | 8:10 am | The trip on the way |
| **Trip started** | Adajan Morning, Vikram Singh is on the way. | 7:20 am | The trip (now at the warehouse) |

**7. Notifications · Empty.** Build like: the Pickup Supervisor's Empty Notification Screen, words unchanged.

**8. Help & Support.** Build like: the Pickup Supervisor's Help & Support Screen: "Call Support" **Call the EERL office** and "Instant Help" **Message the office on WhatsApp**. Each button shows only when the office has set its number. Under them **Frequently Asked Questions**, the first one open:

- "What do I enter at the gate?" — "Only the stops marked At gate: the ones the driver left for you, and every stop of a rented truck. Stops the driver recorded cannot be changed here."
- "What if the weighbridge and the stops do not match?"
- "When should I send a trip back?"
- "Can I change a trip after I approve it?"

---

## 7. Popups, toasts and messages

Every popup, bottom sheet and message in one place.

| What | Kind | Words | On frame |
|---|---|---|---|
| Choose warehouse | Bottom sheet | "Choose warehouse" · "You see the trips of the warehouse you choose." · **Show this warehouse** | WH-M01 · 4 |
| Stop saved | Toast (green) | "Stop saved" · "2 more stops at the gate." (the last one: "Every stop is entered.") | WH-M03 · 10 |
| Weighbridge saved | Toast (green) | "Weighbridge saved" | on the Weighbridge screen after Save |
| Saved without a connection | Line or toast (grey) | "Saved on this phone. It will be sent when you are online." | any save while offline |
| Approve | Popup | "Approve this trip?" · "The stops' weights, 1,260 kg and 25 pcs, go into Adajan Central Warehouse's stock. This is final: nothing can be changed after." · **Approve** / **Cancel** | WH-M03 · 17 |
| Approve with a note | Bottom sheet | "Approve with a note" · "The difference is +65 kg (6.1% more), above 3%. Say why it is fine." · **Approve** / **Cancel** | WH-M03 · 18 |
| Send back | Bottom sheet | "Send back to be checked" · "The trip goes back to At the warehouse with your note. It is checked again after the next gate entry or weighbridge save." · **Send back** / **Cancel** | WH-M03 · 19 |
| Sent back | Toast (grey) | "Trip sent back" · "The driver and the supervisor have been told." | on the trip after sending back |
| Not ready | Popup | "This trip is not ready to check" · "A stop or a weight is still missing on the server. Sync and look at the trip again." · **Sync and go back** | WH-M03 · 21 |
| Already approved | Popup | "This trip is already approved" · "Nothing more can change on it." · **See approved trips** | WH-M03 · 21 (second wording) |
| Trip no longer here | Popup | "This trip is no longer at your warehouse" · "Sync to see today's trips." · **Sync** | any trip screen |
| Sync, logout | Popups | The Driver's four, unchanged | WH-M05 · 2 to 5 |

**Field messages** (red, under the field):

| Field | Message |
|---|---|
| Sorted gate form, nothing filled | Enter a weight for at least one material. |
| Any weight, 0 or less | Enter more than 0. |
| Any weight, over 100,000 | That is more than a vehicle carries. |
| Empty weight not less than loaded | The empty weight must be less than the loaded weight. |
| Bags, not a whole number from 0 to 10,000 | Enter a whole number of bags. |
| 0 kg reason "Other" without a note | Say what happened. |
| Approve with a note, empty | Add a note: the difference is above 3%. |
| Send back, empty | Say what should be checked. |
| A photo over 5 MB | This photo is over 5 MB. Take it again. |
| Mixed waste not set up | Mixed waste is not set up yet. Ask the office. |

**Empty states:**

| Screen | Words |
|---|---|
| Home, no trips today | "No trips are coming to Adajan Central Warehouse today." · "Trips show here on the day they run." |
| Home, no warehouse | "You are not placed at a warehouse yet." · "Ask the office to add you to a warehouse. Your screens open as soon as they do." |
| On the way | "No trips on the way." · "Today's trips show here until they reach the warehouse." |
| At the warehouse | "Nothing at the warehouse." · "A trip shows here when its driver hands over." |
| Approved trips | "No approved trips yet." · "Trips you approve show here for 30 days." |
| Notifications | As on the Pickup Supervisor's empty frame |

Every list also has a loading state (the app's usual grey placeholder rows). It does not need a frame.

---

## 8. Rules behind the screens

So the drawings never promise something the app cannot do.

1. **Which trips are listed.** On the way: today's trips that are Not started or On route. At the warehouse: every trip that is At the warehouse or Ready to check, whatever its day. Approved: approved trips of the last 30 days.
2. **A stop the driver recorded cannot be changed here.** Only stops left for the gate (At gate) and stops the gate entered before (By gate) can be entered or changed, and only until the trip is approved.
3. **Photos are optional at the gate** (the driver must take at least one; the gate need not). Up to 10 per stop, up to 10 slip photos, JPG or PNG, 5 MB each.
4. **The weighbridge is saved in parts.** Whatever is filled when Save is pressed is sent; the rest stays as it was. Nothing on it is required at once.
5. **Ready to check comes from the server.** After the last gate entry and the second weight are sent, the next sync brings "Ready to check", the difference and whether it is flagged. Without a connection the trip page says under step 3: "Waiting to sync. The check opens when this phone is online."
6. **Flagged** means the difference is above the limit in either direction (more or less), or any difference at all when the stops' total is 0 kg.
7. **Approving needs a note only when flagged.** Sending back always needs a note.
8. **What goes into stock** is the stops' weights, item by item (a Mixed stop as Mixed waste), not the weighbridge net.
9. **After approval nothing changes.** Every screen of that trip is read-only.
10. **A sent-back trip** is At the warehouse again and shows the note until it is checked again. It is checked again after the next gate entry or weighbridge save; saving the weighbridge with nothing changed is enough. In the same way, changing a gate entry on a trip that is Ready to check takes it back to At the warehouse until the server has checked it again.
11. **The driver's own figures** change only through the driver's correction, which the Pickup Supervisor approves. When one is approved while the trip is being checked, the new figures arrive with the next sync and the trip is checked again.
12. **Who is told.** The incharge is told when a trip starts and when it reaches the warehouse. The driver and the Pickup Supervisor are told when both weights are in, when the trip is approved and when it is sent back.
13. **Works offline.** Every screen reads the phone's own data, and every save waits on the phone until there is a connection. Only the check itself (rule 5) waits for the server.
14. **Calls open the phone's dialer.** There is no chat in the app. Call driver is hidden when the trip carries no driver number.

---

## 9. Left out on purpose

Do not add these, even if they seem useful. The phone does not have the data, or it is not this role's work.

- **The supervisor's name or a Call supervisor button** on a trip. A trip on the incharge's phone carries the driver, the labourer and the vehicle, not the supervisor (only "Completed for the driver by …" carries a name).
- **An expected arrival time.** The phone has the shift's hours and the start time only.
- **A map.** The incharge's phone holds no routes.
- **Rates, amounts, payments.** The incharge never sees money.
- **Raising an issue, asking for a correction.** Those are the driver's.
- **Editing a stop the driver recorded.**
- **Marking a rented truck as arrived.** The Pickup Supervisor completes the trip in their app, or the gate team marks the truck as arrived in the web panel; the trip then shows under At the warehouse.
- **Stock of the warehouse.** Stock is in the web panel.
- **Login, the role switch, Sync Status.** The app's existing screens.

---

## 10. Frames to copy the look from

All in the same Figma file, page "Design - Outbound". Copy pieces from them; never change them.

| For | Frame | Link |
|---|---|---|
| Home: header with menu icon and bell, connection card, "Needs your attention" tiles, bottom bar | PS-M01 Home Screen | https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi?node-id=7028-2630 |
| Home with nothing today | DR-M01 Home Screen · no trip today | https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi?node-id=7041-2726 |
| Home offline | DR-M01 Home Screen · offline | https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi?node-id=7041-2977 |
| Trip cards on Home | DR-M01 Home Screen · trip not started | https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi?node-id=7481-1477 |
| Side drawer | PS-M01 Pickup Supervisor Side drawer | https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi?node-id=7028-2245 |
| A list with a two-way switch at the top | PS-M01 Approval Requests | https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi?node-id=7156-1405 |
| An empty list | PS-M01 Approval Requests · Empty | https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi?node-id=7692-2095 |
| Trip card, stop rows, stop chips (Collected, Pending, 0 kg, Cancelled by source) | DR-M02 Trip Stops | https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi?node-id=7016-2395 |
| Totals by item | DR-M03 Trip Summary | https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi?node-id=7016-3263 |
| Count by item, a number box with its unit, "Call" buttons | DR-M03 Hand Over at Warehouse | https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi?node-id=7147-1405 |
| Weighbridge rows and the comparison card | DR-M03 Received at Warehouse | https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi?node-id=7147-1663 |
| A read-only stop record | DR-M02 Collection Record · Hotel Rajdhani (read-only) | https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi?node-id=7145-1400 |
| The Sorted form | DR-M02 Sorted Waste Form · filled | https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi?node-id=7016-2914 |
| The Mixed form, the photo box | DR-M02 Mixed Waste Form | https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi?node-id=7016-3031 |
| The 0 kg form | DR-M02 Nothing Collected (0 kg) | https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi?node-id=7016-2763 |
| A success screen | DR-M02 Pickup Successful · last stop | https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi?node-id=7016-3176 |
| A popup in the middle of the screen | PS-M03 Escalate Confirmation Popup | https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi?node-id=7311-1511 |
| A bottom sheet with a text box and two buttons | PS-M01 Decline a Request | https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi?node-id=7386-1548 |
| A toast | PS-M06 Flags · Flag Marked Done Toast | https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi?node-id=7507-1609 |
| Trip cards for the supervisor: On route, Approved | PS-M04 On Route Trip List · PS-M04 Approved Trip List | https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi?node-id=7028-10229 · https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi?node-id=7028-11672 |
| A trip completed for the driver | PS-M04 Trip · completed by supervisor | https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi?node-id=7162-1509 |
| Profile and its four popups | DR-M04 Profile Screen, and the four frames to its right | https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi?node-id=7256-1439 |
| Notifications, empty notifications, Help & Support | PS-M07 Notification Screen, PS-M07 Empty Notification Screen, PS-M07 Help & Support Screen | https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi?node-id=7028-4223 |
| The bottom bar to copy the look of | Component set `IEC Executive Navbar` (page "Design System") | https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi?node-id=2265-2270 |

---

## 11. Where the data is (for building)

Not needed to draw. When you build the screens, the tables, queries and calls are in the outbound docs of this repo:

| What | Where |
|---|---|
| The whole outbound flow in pictures | [How it works](../../outbound/how-it-works.md), sections 7 (At the warehouse) and 11 (All the statuses) |
| The rules of the warehouse step | [Offline Data Guide · At the warehouse](../../outbound/offline-data-guide.md#at-the-warehouse) |
| Which table each screen reads and which call it makes | [Offline Data Guide · Warehouse Incharge screens](../../outbound/offline-data-guide.md#warehouse-incharge-screens) |
| Every field's rule and every refusal | [Offline Data Guide · Validation rules · Warehouse Incharge](../../outbound/offline-data-guide.md#warehouse-incharge) |
| The notifications | [Offline Data Guide · Notifications](../../outbound/offline-data-guide.md#notifications) (`TRIP_STARTED`, `TRIP_HANDED_OVER`) |
| The lists' and the trip page's queries | [SQLite Schema & Queries · Warehouse Incharge screens](../../outbound/sqlite-schema-and-queries.md#warehouse-incharge-screens) |
| The three writes (gate entry, weighbridge, approve or send back) | [SQLite Schema & Queries · Warehouse Incharge writes](../../outbound/sqlite-schema-and-queries.md#warehouse-incharge-writes) |
| The columns of a trip and a stop | [SQLite Schema & Queries](../../outbound/sqlite-schema-and-queries.md), tables `pickup_trips`, `trip_stops`, `warehouses`, `my_warehouses` |

**If this brief and the outbound docs ever disagree, the outbound docs are right.** Stop and tell Rishi, so the brief is corrected.
