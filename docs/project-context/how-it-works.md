# EERL Outbound — How It Works, in Pictures

> Local context snapshot from [EERL-DOCS `outbound/how-it-works.md`](https://github.com/WebforestAgency/EERL-DOCS/blob/main/outbound/how-it-works.md) (commit a574ee8, 25 Dec 2026), captured on 25 Dec 2026. Covers the outbound module (Driver, Pickup Supervisor, IEC Executive, Warehouse Incharge and the Source app) as diagrams. Its links to `offline-data-guide.md` and `sqlite-schema-and-queries.md` are the source's file names: in this folder those documents are `outbound-overall-requirements.md` and `outbound-schema-and-queries.md`. Update only when the user explicitly requests it.

Our vehicles go out to shops, societies and offices, collect their waste on a schedule, and bring it to a warehouse. This page shows that whole journey in diagrams. Read it first; the screens, fields and SQL are in the two docs beside it:

- [EERL Outbound — Offline Data Guide](offline-data-guide.md): the rules, the screens and the calls
- [EERL Outbound — SQLite Schema & Queries](sqlite-schema-and-queries.md): the tables and the queries

**On this page:** [Who does what](#1-who-does-what) · [The whole journey](#2-the-whole-journey) · [One normal day](#3-one-normal-day) · [A new pickup point](#4-a-new-pickup-point) · [From schedule to trip](#5-from-schedule-to-trip) · [The driver at a stop](#6-the-driver-at-a-stop) · [At the warehouse](#7-at-the-warehouse) · [When something changes](#8-when-something-changes) · [Who asks whom](#9-who-asks-whom) · [Paying the customer](#10-paying-the-customer) · [All the statuses](#11-all-the-statuses) · [Phone and server](#12-phone-and-server) · [Where to read more](#13-where-to-read-more)

Three words mean the same place: **source** (in the API and tables), **pickup point** (on the staff's screens) and **customer** (the person there, who uses the Source app).

## 1. Who does what

Every diagram uses these colours. A box is coloured by **who does that step**.

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 340}}}%%
flowchart LR
  A["Customer<br/>Source app"]:::customer
  B["IEC Executive<br/>app"]:::iec
  C["Pickup Supervisor<br/>app"]:::sup
  D["Driver<br/>app"]:::driver
  E["Warehouse Incharge<br/>app"]:::wh
  F["Office<br/>web panel"]:::office
  G["Server<br/>by itself"]:::server
  A ~~~ B ~~~ C ~~~ D ~~~ E ~~~ F ~~~ G

  classDef customer fill:#be185d,stroke:#831843,color:#ffffff
  classDef iec fill:#1d4ed8,stroke:#1e3a8a,color:#ffffff
  classDef sup fill:#7e22ce,stroke:#581c87,color:#ffffff
  classDef driver fill:#c2410c,stroke:#7c2d12,color:#ffffff
  classDef wh fill:#15803d,stroke:#14532d,color:#ffffff
  classDef office fill:#475569,stroke:#1e293b,color:#ffffff
  classDef server fill:#fde68a,stroke:#92400e,color:#1c1917
```

| Who | `role_key` | Their job in one line |
| --- | --- | --- |
| Customer | `SOURCE` | Sees their pickups and collection; asks for changes and extra pickups |
| IEC Executive | `IEC` | Finds places, registers them, looks after them |
| Pickup Supervisor | `PICKUP_SUPERVISOR` | Sets up routes once, then handles whatever is different today |
| Driver | `DRIVER` | Drives the trip and records each stop |
| Warehouse Incharge | `WAREHOUSE` | Weighs the vehicle and approves the trip into stock |
| Office (admin, Collection Head, gate team) | web panel, not the app | Approves new pickup points, answers requests, helps at the gate |

## 2. The whole journey

From finding a shop to its waste being in stock. Steps 1 to 4 happen once for each pickup point. Steps 5 to 9 repeat every day.

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 340}}}%%
flowchart TD
  subgraph ONCE["SET UP ONCE"]
    direction TB
    S1["1 · Find the place<br/>and log visits"]:::iec
    S2["2 · Register it: map pin, material,<br/>schedule, payment terms"]:::iec
    S3["3 · Approve it"]:::office
    S4["4 · Put it on a route:<br/>vehicle, driver, labour, stop order"]:::sup
    S1 --> S2 --> S3 --> S4
  end
  subgraph DAILY["EVERY DAY"]
    direction TB
    S5["5 · Make the pickups and<br/>the day's trip"]:::server
    S6["6 · Start the trip and<br/>record each stop"]:::driver
    S7["7 · Hand over at the warehouse"]:::driver
    S8["8 · Fill in stops left for the gate,<br/>weigh the vehicle"]:::wh
    S9["9 · Approve: the weight goes into stock"]:::wh
    S5 --> S6 --> S7 --> S8 --> S9
  end
  S4 --> DAILY
  S9 -.->|"next day"| S5
  S9 --> P["Pay the pickup points<br/>that are paid"]:::sup

  classDef iec fill:#1d4ed8,stroke:#1e3a8a,color:#ffffff
  classDef sup fill:#7e22ce,stroke:#581c87,color:#ffffff
  classDef driver fill:#c2410c,stroke:#7c2d12,color:#ffffff
  classDef wh fill:#15803d,stroke:#14532d,color:#ffffff
  classDef office fill:#475569,stroke:#1e293b,color:#ffffff
  classDef server fill:#fde68a,stroke:#92400e,color:#1c1917
```

**Nobody plans trips by hand.** Once a pickup point is on a route, the server makes its pickups and trips. The phone never makes a scheduled pickup or a trip; it receives them.

## 3. One normal day

The same steps 5 to 9, showing who is told what.

```mermaid
sequenceDiagram
  autonumber
  participant C as Customer
  participant D as Driver
  participant S as Server
  participant P as Pickup Supervisor
  participant W as Warehouse Incharge

  Note over S: The trip is already made,<br/>today's and tomorrow's
  S->>D: Today's trip and its stops
  D->>S: Start trip
  S-->>C: Pickup on its way
  S-->>W: Trip started
  loop At every stop
    D->>S: Record the stop: weight and photos, or why nothing was taken
    S-->>C: Pickup collected (when something was)
  end
  D->>S: Hand over, with the number of bags
  S-->>W: Trip at the warehouse
  W->>S: Stops left for the gate, then loaded and empty weight
  S-->>D: Received at the warehouse
  S-->>P: Received at the warehouse
  W->>S: Approve
  Note over S: Weights go into the warehouse's stock
  S-->>D: Trip approved
  S-->>P: Trip approved
```

A solid arrow is an action or data. A dotted arrow is a notification.

## 4. A new pickup point

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 340}}}%%
flowchart TD
  L["Add a lead: a place worth visiting"]:::iec --> V["Visit it and log what happened,<br/>as many times as needed"]:::iec
  V -->|"they are interested"| R["Register it: pin at the gate, person there,<br/>material, schedule, payment terms"]:::iec
  K["Recommend a business"]:::customer --> L
  R --> W{"Office approves?"}:::office
  W -->|"no, with a reason"| X["Correct it and send again<br/>(same id)"]:::iec --> W
  W -->|"yes"| A["Active: goes to the Pickup Supervisor<br/>who covers its area"]:::server
  A --> F["Flag: Unassigned source"]:::server
  A --> G["The customer gets a login<br/>to the Source app"]:::server
  F --> T["Add it to a route"]:::sup

  classDef customer fill:#be185d,stroke:#831843,color:#ffffff
  classDef iec fill:#1d4ed8,stroke:#1e3a8a,color:#ffffff
  classDef sup fill:#7e22ce,stroke:#581c87,color:#ffffff
  classDef office fill:#475569,stroke:#1e293b,color:#ffffff
  classDef server fill:#fde68a,stroke:#92400e,color:#1c1917
```

- **The pin matters most.** The driver's GPS is matched against it, so it must be at the pickup spot, not on the main road.
- **Sorted or Mixed** is chosen here. It decides which form the driver sees at the stop.

## 5. From schedule to trip

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 340}}}%%
flowchart TD
  S["The pickup point's schedule<br/>e.g. Mon and Thu, 8 to 10"]:::iec --> P["Pickups made 14 days ahead"]:::server
  EC["Customer asks for<br/>an extra pickup"]:::customer --> Q{"Supervisor accepts?"}:::sup
  EI["IEC asks for<br/>an extra pickup"]:::iec --> Q
  Q -->|"no, with a reason"| N["Declined"]:::sup
  Q -->|"yes"| D["Pickup is Due"]:::server
  ES["Supervisor adds<br/>an extra pickup"]:::sup --> D
  P --> D
  D --> R{"Is the pickup point<br/>on an active route?"}:::server
  R -->|"yes"| T["On that day's trip<br/>(made for today and tomorrow)"]:::server
  R -->|"no"| U["Shows as Unassigned"]:::server
  U --> Y["Add it to a route,<br/>or to one day's trip"]:::sup
  Y --> T
  T --> Z["The driver sees the trip"]:::driver

  classDef customer fill:#be185d,stroke:#831843,color:#ffffff
  classDef iec fill:#1d4ed8,stroke:#1e3a8a,color:#ffffff
  classDef sup fill:#7e22ce,stroke:#581c87,color:#ffffff
  classDef driver fill:#c2410c,stroke:#7c2d12,color:#ffffff
  classDef server fill:#fde68a,stroke:#92400e,color:#1c1917
```

How the pieces fit together:

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 340}}}%%
flowchart LR
  A["Schedule<br/>the rule: every Mon and Thu"]:::plain -->|"makes many"| B["Pickup<br/>one visit, on one date"]:::plain
  C["Route<br/>a team and its stops, set up once"]:::plain -->|"makes one a day"| D["Trip<br/>that route, on one date"]:::plain
  B -->|"becomes a stop on"| D
  classDef plain fill:#0f766e,stroke:#134e4a,color:#ffffff
```

## 6. The driver at a stop

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 340}}}%%
flowchart TD
  O["Open the app at a stop"]:::driver --> G{"Which stops are<br/>within 100 m?"}:::server
  G -->|"one"| F["That stop's form opens"]:::driver
  G -->|"several"| P["Pick one of them"]:::driver --> F
  G -->|"none, or no GPS"| H["Try again, or pick the stop by hand"]:::driver --> F
  F --> W{"What happened?"}:::driver
  W -->|"Collected"| K{"Sorted or Mixed?"}:::server
  K -->|"Sorted"| K1["A quantity for each item<br/>and a photo"]:::driver
  K -->|"Mixed"| K2["One total weight<br/>and a photo"]:::driver
  W -->|"Nothing to collect"| Z["A reason: closed, no material,<br/>refused, vehicle full…"]:::driver
  W -->|"Cancelled by the customer"| X["A reason"]:::driver
  W -->|"Cannot weigh here"| Y["Gate team will enter it<br/>at the warehouse"]:::driver
  K1 --> E["Saved, read-only.<br/>Go to the next stop"]:::driver
  K2 --> E
  Z --> E
  X --> E
  Y --> E

  classDef driver fill:#c2410c,stroke:#7c2d12,color:#ffffff
  classDef server fill:#fde68a,stroke:#92400e,color:#1c1917
```

- **It all works offline.** Entries wait in the outbox and go up when there is signal.
- **The server never refuses a stop for its location or order.** It notes the distance and shows it to the supervisor and the incharge.
- **A saved stop is never edited.** The driver uses **Ask supervisor to correct** instead ([section 9](#9-who-asks-whom)).
- The 100 m is `me.outbound.gpsRadiusM`. The office can change it, so read it and never hardcode it.

## 7. At the warehouse

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 340}}}%%
flowchart TD
  A["Driver hands over,<br/>with the bag count"]:::driver --> H["Trip is At the warehouse"]:::server
  B["Rented truck, or a driver not using the app:<br/>the supervisor completes the trip"]:::sup --> H
  B2["Rented truck: the gate team marks<br/>it arrived in the panel"]:::office --> H
  H --> G["Fill in every stop<br/>left for the gate"]:::wh
  H --> W["Weighbridge: loaded weight,<br/>unload, empty weight"]:::wh
  G --> C["Being checked: once every stop is recorded<br/>and both weights are in"]:::server
  W --> C
  C --> Q{"Weighbridge within 3%<br/>of the stops' total?"}:::server
  Q -->|"yes"| OK["Approve"]:::wh
  Q -->|"no"| V["The difference is flagged.<br/>Is something wrong?"]:::wh
  V -->|"no: approve<br/>with a note"| OK
  V -->|"yes: send back<br/>with a note"| H
  OK --> S["Into the warehouse's stock.<br/>Final: nothing changes after this"]:::server

  classDef sup fill:#7e22ce,stroke:#581c87,color:#ffffff
  classDef driver fill:#c2410c,stroke:#7c2d12,color:#ffffff
  classDef wh fill:#15803d,stroke:#14532d,color:#ffffff
  classDef office fill:#475569,stroke:#1e293b,color:#ffffff
  classDef server fill:#fde68a,stroke:#92400e,color:#1c1917
```

- The 3% is `me.outbound.tolerancePct`; the office can change it.
- A rented truck has no driver app, so all its stops are entered at the gate.
- The incharge's screens are not drawn in Figma yet. The server and the phone data are ready.

## 8. When something changes

Most of the supervisor's work is what is different today.

| What happened | What the supervisor does | What it does to the trip |
| --- | --- | --- |
| Driver or labourer absent, van broken down | **Change for today**, with a reason | Today only; the route stays as it is |
| Too many stops for one vehicle | **Move stops** to another of their trips | The stops go to the end of the other trip |
| We cannot go to one stop | **Skip** it, or **move** it to another day | The pickup leaves the trip |
| The customer called it off | **Cancelled by source** (the IEC can do this too) | The pickup leaves the trip and cannot be undone |
| The whole trip cannot run | **Cancel this trip** | Its pickups go back to Unassigned |
| The driver is not using the app | **Complete trip for the driver** | The visited stops are entered at the gate |

Changes the IEC makes reach the supervisor as a **flag**, their to-do list:

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 340}}}%%
flowchart LR
  A["Changes the schedule"]:::iec --> S["Makes the coming<br/>pickups again"]:::server
  B["Pauses the pickup point"]:::iec --> S2["Cancels the pickups<br/>inside the pause"]:::server
  S --> F["Flag for the supervisor"]:::server
  S2 --> F
  F --> R["Check the route,<br/>then Mark done"]:::sup

  classDef iec fill:#1d4ed8,stroke:#1e3a8a,color:#ffffff
  classDef sup fill:#7e22ce,stroke:#581c87,color:#ffffff
  classDef server fill:#fde68a,stroke:#92400e,color:#1c1917
```

And when something goes wrong on the road:

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 340}}}%%
flowchart LR
  A["Raise an issue: breakdown,<br/>accident, problem at a stop"]:::driver --> B{"Can the supervisor<br/>sort it out?"}:::sup
  B -->|"yes"| C["Resolved, with a note"]:::sup
  B -->|"no"| D["Escalated: the office sees it,<br/>the IEC is told"]:::office
  D --> C

  classDef sup fill:#7e22ce,stroke:#581c87,color:#ffffff
  classDef driver fill:#c2410c,stroke:#7c2d12,color:#ffffff
  classDef office fill:#475569,stroke:#1e293b,color:#ffffff
```

## 9. Who asks whom

Anything that needs a yes is a request. The arrow points to the person who answers.

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 340}}}%%
flowchart LR
  C["Customer"]:::customer
  I["IEC Executive"]:::iec
  D["Driver"]:::driver
  P["Pickup Supervisor"]:::sup
  H["Collection Head<br/>(web panel)"]:::office

  C -->|"schedule change, pause,<br/>pickup point details"| I
  C -->|"extra pickup,<br/>wrong weight or item"| P
  D -->|"correct a stop"| P
  I -->|"extra pickup,<br/>other approvals"| P
  I -->|"approvals"| H
  P -->|"vehicle, labour, start,<br/>stop or pause pickups"| H

  classDef customer fill:#be185d,stroke:#831843,color:#ffffff
  classDef iec fill:#1d4ed8,stroke:#1e3a8a,color:#ffffff
  classDef sup fill:#7e22ce,stroke:#581c87,color:#ffffff
  classDef driver fill:#c2410c,stroke:#7c2d12,color:#ffffff
  classDef office fill:#475569,stroke:#1e293b,color:#ffffff
```

- **Where they answer:** the supervisor in **Approval requests** (Figma: PS-M01), the IEC in the **Inbox** (Figma: IEC-M05).
- A customer's **complaint** goes to the IEC or the supervisor; the customer chooses. It is answered with a reply, not approved.
- An **extra pickup** is a pickup with status `REQUESTED` (`due_pickups`). Everything else is a row in `outbound_requests`.
- The office can answer any `outbound_requests` row in the panel too.

What happens to a request:

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 340}}}%%
flowchart LR
  A["Waiting.<br/>Follow up once a day"]:::wait -->|"yes"| B["Approved"]:::good
  A -->|"no, with a reply"| C["Declined"]:::bad
  A -->|"a complaint"| D["Answered, with a reply"]:::good
  A -->|"after 3 follow-ups"| E["Escalate to someone senior"]:::wait
  E --> B
  E --> C
  E --> D

  classDef wait fill:#fde68a,stroke:#92400e,color:#1c1917
  classDef good fill:#15803d,stroke:#14532d,color:#ffffff
  classDef bad fill:#b91c1c,stroke:#7f1d1d,color:#ffffff
```

Escalate is for an IEC's request to a supervisor, and a customer's request or complaint to an IEC or supervisor. Other requests can only be followed up.

| When this is approved | The server does it by itself? |
| --- | --- |
| Pause; a schedule change that carries the new schedule; pickup point details | Yes |
| The driver's correction | Yes, until the warehouse approves the trip |
| The customer's "wrong weight or item" | Yes, if it carries the right figures and the warehouse has not approved the trip. After that the reply is the answer |
| Vehicle, labour, route, start or stop pickups, and anything else | No. The person who approved it makes the change |

## 10. Paying the customer

Only for pickup points with payment terms. Many have none.

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 340}}}%%
flowchart TD
  T["Payment terms: per kg or a fixed amount,<br/>weekly or monthly"]:::iec --> O["Works out what is owed.<br/>Per kg counts approved trips only"]:::server
  R["Ask for cash"]:::sup --> A{"Office approves?"}:::office
  A -->|"yes, maybe for less"| M["Cash in hand goes up"]:::server
  A -->|"no, with a reason"| N["Cash in hand stays"]:::server
  O --> P["Pay: cash, UPI or bank,<br/>with a receipt photo"]:::sup
  M --> P
  P --> Z["Cash in hand and<br/>the amount owed go down"]:::server

  classDef iec fill:#1d4ed8,stroke:#1e3a8a,color:#ffffff
  classDef sup fill:#7e22ce,stroke:#581c87,color:#ffffff
  classDef office fill:#475569,stroke:#1e293b,color:#ffffff
  classDef server fill:#fde68a,stroke:#92400e,color:#1c1917
```

A payment can never be more than the cash in hand, or more than what is owed.

## 11. All the statuses

The words on the boxes are the values the API sends. Yellow is still open, green ended well, grey ended without a collection.

**A pickup** (`due_pickups.status`)

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 340}}}%%
flowchart LR
  RQ["REQUESTED"]:::open -->|"accepted"| DU["DUE"]:::open
  RQ -->|"declined"| DE["DECLINED"]:::off
  DU <-->|"on or off a trip"| PL["PLANNED"]:::open
  PL -->|"driver records it"| CO["COLLECTED"]:::good
  PL -->|"nothing taken"| NC["NOT_COLLECTED"]:::off
  PL -->|"left for the gate"| AG["AT_GATE"]:::open
  AG -->|"gate records it"| CO
  AG -->|"nothing taken"| NC

  classDef open fill:#fde68a,stroke:#92400e,color:#1c1917
  classDef good fill:#15803d,stroke:#14532d,color:#ffffff
  classDef off fill:#475569,stroke:#1e293b,color:#ffffff
```

A pickup can also end before anyone goes:

| Status | Who ends it | Why |
| --- | --- | --- |
| `SKIPPED` | The supervisor | Our side: no vehicle, holiday… It can be undone until its day passes |
| `SOURCE_CANCELLED` | The IEC, the supervisor, or the driver at the stop | The customer called it off |
| `CANCELLED` | The server | The schedule changed, a pause, a warehouse holiday, the pickup point ended |

**Missed** is not a status. The phone works it out: still `DUE` or `PLANNED` after its day, or after its trip reached the warehouse.

**A trip** (`pickup_trips.status`)

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 340}}}%%
flowchart LR
  P["PLANNED"]:::open -->|"driver starts"| O["ON_ROUTE"]:::open
  O -->|"hand over"| W["AT_WAREHOUSE"]:::open
  P -->|"completed for<br/>the driver"| W
  W -->|"all stops and<br/>both weights in"| C["CHECKING"]:::open
  C -->|"sent back"| W
  C -->|"incharge approves"| A["APPROVED"]:::good
  P -->|"cancelled, or<br/>no stops left"| X["CANCELLED"]:::off

  classDef open fill:#fde68a,stroke:#92400e,color:#1c1917
  classDef good fill:#15803d,stroke:#14532d,color:#ffffff
  classDef off fill:#475569,stroke:#1e293b,color:#ffffff
```

**A pickup point** (`outbound_sources.status`)

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 340}}}%%
flowchart LR
  P["PENDING_APPROVAL"]:::open -->|"approved"| A["ACTIVE"]:::good
  P -->|"rejected"| R["REJECTED"]:::off
  R -->|"corrected and<br/>sent again"| P
  A <-->|"a pause starts<br/>or ends"| S["PAUSED"]:::open
  A -->|"office ends it, or<br/>the event is over"| E["ENDED"]:::off

  classDef open fill:#fde68a,stroke:#92400e,color:#1c1917
  classDef good fill:#15803d,stroke:#14532d,color:#ffffff
  classDef off fill:#475569,stroke:#1e293b,color:#ffffff
```

## 12. Phone and server

The same way of working as fixed-point collection. Every screen reads the phone's own database, so nearly everything works without signal.

```mermaid
sequenceDiagram
  autonumber
  participant U as Person
  participant A as App (SQLite)
  participant S as Server
  participant O as Another phone

  U->>A: Records something
  A->>A: Save the row and queue it in the outbox
  A-->>U: Shown at once, even offline
  Note over A,S: When there is signal
  A->>S: Send the queued change (with the id the app made)
  S-->>A: The saved record, or why it was refused
  S-->>O: Notification
  O->>S: GET /bootstrap
  S-->>O: What changed since last time
```

**The server is the judge.** The app checks the same rules so forms are refused early, but the server's answer always wins. A few things need the network: signing in, uploads, drivers and labour, the trips plan and the collection report.

## 13. Where to read more

| Part | Rules in the Offline Data Guide | Screens in the Offline Data Guide |
| --- | --- | --- |
| Leads and new pickup points | [Sources and leads](offline-data-guide.md#sources-and-leads) | [IEC Executive screens](offline-data-guide.md#iec-executive-screens) |
| Schedules, extra pickups, skip and move | [Pickups from schedules](offline-data-guide.md#pickups-from-schedules) | [Pickup Supervisor screens](offline-data-guide.md#pickup-supervisor-screens) |
| Routes, trips and changes for today | [Routes and trips](offline-data-guide.md#routes-and-trips), [Flags](offline-data-guide.md#flags) | [Pickup Supervisor screens](offline-data-guide.md#pickup-supervisor-screens) |
| Recording a stop | [The driver at a stop](offline-data-guide.md#the-driver-at-a-stop) | [Driver screens](offline-data-guide.md#driver-screens) |
| Gate, weighbridge and approval | [At the warehouse](offline-data-guide.md#at-the-warehouse) | [Warehouse Incharge screens](offline-data-guide.md#warehouse-incharge-screens) |
| Requests and corrections | [Requests](offline-data-guide.md#requests) | In each role's screens |
| Cash and payments | [Cash and what sources are owed](offline-data-guide.md#cash-and-what-sources-are-owed) | [Cash & Payments](offline-data-guide.md#cash--payments) |
| The Source app | The three entries of 4 Dec 2026 in the [Changelog](offline-data-guide.md#changelog) | The same entries |
| Every call, by role | [The writes, by role](offline-data-guide.md#the-writes-by-role) | |
