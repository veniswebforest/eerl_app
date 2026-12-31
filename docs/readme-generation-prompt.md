# Prompt: Generate the complete README.md for the EERL Mobile app

> Copy everything below the line into any AI assistant (ChatGPT, Claude, Gemini, Copilot, Cursor, etc.).
> For the best answer, attach or paste these files with it:
> `pubspec.yaml`, `modules/pickup_supervisor/pubspec.yaml`, `l10n.yaml`, `analysis_options.yaml`,
> the output of `find lib modules/pickup_supervisor/lib test -type f | sort`,
> and the four docs in `docs/project-context/`.
> If the AI has direct repository access (Claude Code, Cursor, Copilot Workspace), tell it to read those files itself.

---

## ROLE

You are a senior Flutter architect and technical writer. Write one production-quality `README.md` for the Flutter repository described below. The README is the single onboarding and hand-off document for new developers, QA, project managers and AI coding assistants. A reader who has never seen the project should understand **what the app does, who uses it, how it is built, where every kind of file lives, how files are named, which plugins are used and why, how to run/test/build it, and what rules must never be broken**.

## GROUND RULES (follow strictly)

1. **Source of truth.** Use only facts from (a) the project facts in this prompt and (b) any files I attach or that you can read in the repository. If the attached files disagree with this prompt, the files win. If two dated documents disagree, the later date wins.
2. **Never invent.** No made-up endpoints, tables, screens, package versions, commands, environment variables, URLs or team names. If a fact is needed but unknown, write `> TODO: confirm <what>` in place.
3. **Be concrete.** Use real paths, real class/file names, real package names and versions from `pubspec.yaml`. Prefer tables and code blocks over prose.
4. **Output only the Markdown file content** — no preamble, no closing remarks. Start with `# EERL Mobile`.
5. Language: clear, simple English (the team's first languages are Gujarati and Hindi). Short sentences. Explain every domain term once in the Glossary.
6. Every relative link must point to a real path in the repo (e.g. `[overall requirements](docs/project-context/overall-requirements.md)`).

## PROJECT FACTS

### Product
- **Name:** EERL Mobile (`eerl_app`, version `1.0.0+1`). Flutter app, Dart SDK `^3.12.0`, Android + iOS.
- **Domain:** field operations for recycling/waste collection (EERL). Two sides in one app:
  - **Fixed-point collection (inbound)** — Collection Agents and Collection Supervisors at collection centres.
  - **Outbound collection** — IEC Executive, Pickup Supervisor, Driver and Warehouse Incharge, taking a waste source from first visit through pickup trips to warehouse approval.
- **Offline-first.** Screens read only from local SQLite. User actions write to SQLite first, then an outbox syncs them. The app works fully without signal after the first download.
- **Languages:** English, Gujarati, Hindi (ARB files, `flutter gen-l10n`).
- **Font:** Manrope (200–800 weights). Material design.

### Roles and what each does
| Role | `role_key` | Main work |
|---|---|---|
| Collection Agent | AGENT | Records D2D / MRF / ramp collections and prints a slip (Bluetooth thermal printer), configures material list, ragpicker directory, records, wallet, expenses, cash and category requests, transfers, tasks, requests, End My Day (day close) |
| Collection Supervisor | SUPERVISOR | Verifies collections, approves/rejects expenses, cash and category requests, centre stock, approves/rejects transfers and arranges trucks, assigns tasks, resolves requests, MRF people, D2D vehicles, agent status |
| IEC Executive | IEC | Leads and visits, registers pickup points (sources) with schedule and payment terms, pauses, extra pickups, approval requests |
| Pickup Supervisor | PICKUP_SUPERVISOR | Sources of their areas, routes (server builds trips), trips plan, change driver/labour, move/skip stops, issues, flags, drivers & labour directory, cash & payments to sources, collection report |
| Driver | DRIVER | Starts trip, records each stop (sorted/mixed forms, nothing collected, photos), raises issues, asks for corrections, trip summary and hand-over at warehouse |
| Warehouse Incharge | WAREHOUSE | Trips arriving, gate entries, weighbridge, check and approve into stock or send back |

- One account can hold several roles; the user switches in the **role switcher**. The active role changes menus and queries, never the stored data. Each role's menu comes from `me.roles[].modules`; hide entries whose key is missing.

### Server contract (summary)
- **Login:** `POST /auth/send-otp` → `POST /auth/verify-otp` (store `accessToken` + expiry). OTP goes to the person's reporting manager. Optional biometric unlock (`local_auth`).
- **Bootstrap (server → phone):** `GET /bootstrap` (no `since` first time, then `?since=<cursor>` while `hasMore`). Reference tables arrive whole as `replace`; record tables arrive as `upserts` + `deletes`; `me` comes on every call. Runs on app open, on reconnect, after Sync, and on pull-to-refresh.
- **Sync (phone → server):** outbox of `PUT` writes to ids the app generates (uuid v4) plus idempotent `POST` actions. `null` on an optional field = "not sent", never "clear". Failed items appear in the Sync Status screen.
- Swagger lives at `/docs/mobile`; endpoints in the group "Not used by the app" must not be used.
- Photos/voice notes: taken locally, stored in `photos`, uploaded via `outbox_photos` before the write that references them.

### SQLite conventions
Ids `TEXT` uuid · booleans `INTEGER 1/0` · money/weights `REAL` (rupees, KG) · times `TEXT` ISO-8601 UTC, shown in IST · IST days `YYYY-MM-DD` · JSON columns read with `json_each()` / `json_extract()` · `sync_state` = `synced | pending | failed` · a write and its outbox item run in one transaction · `PRAGMA foreign_keys` stays OFF (`REFERENCES` are documentation only). Shared tables: `sync_meta`, `my_roles`, `my_centers`, `outbox`, `outbox_photos`, `photos`, `notifications`, `items`. Outbound adds its own tables (pickup points, leads, schedules, pickups, routes, trips, stops, issues, requests, cash).

### Architecture
```
Screens / widgets
   → feature repositories (EerlLocalRepository, outbound queries/writes)
   → EerlLocalDataSource + AppDatabase (sqflite)
       → photos + outbox + outbox_photos → OutgoingSyncService → REST API
   ← BootstrapApplier / OutboundSyncApplier ← BootstrapSyncService ← REST API
```
State management: `provider`. Routing: `go_router` with role-aware routes (`lib/core/router/app_router.dart`, `app_routes.dart`, `role_home_navigation.dart`).

### Folder structure (verify against the attached file list and expand)
```
eerl_app/
├── lib/
│   ├── main.dart
│   ├── core/            bluetooth, constants, extensions, local_database (+ outbound/), location,
│   │                    logging, network, providers, router, services, theme, utils, widgets
│   ├── features/        one folder per feature: agent_status, auth, bootstrap, collection,
│   │                    configure_material, d2d_vehicle_management, dashboard, details, end_my_day,
│   │                    help_support, home, local_data, notifications, outbound, prices, profile,
│   │                    ragpicker_directory, records, requests, role_switcher, settings, stock,
│   │                    supervisor_category_request, supervisor_expense, supervisor_mrf_people,
│   │                    supervisor_requests, supervisor_tasks, tasks, transfer_requests,
│   │                    verification, wallet
│   ├── l10n/            app_en.arb, app_gu.arb, app_hi.arb, generated/
│   ├── shared/widgets/
│   └── widget/
├── modules/pickup_supervisor/     separate Flutter package (path dependency) for outbound UI
│   └── lib/
│       ├── core/        data, forms, theme, utils (e.g. contact_launcher.dart), widgets
│       ├── features/    cash_payments, collection_report, driver, driver_labour, issues,
│       │                pickup_supervisor, profile, route_actions, route_detail, stop_detail, trips_plan
│       └── l10n/        driver_en.arb, driver_gu.arb, driver_hi.arb, generated/
├── assets/              images/, icons/<feature>/, lottie/, font/ (Manrope)
├── test/                core/, features/, pickupsupervisor/, widget_test.dart
├── docs/project-context/  canonical requirement snapshots (see below)
├── eerl_figma/          design exports
├── android/, ios/
├── AGENTS.md            rules for AI assistants
└── l10n.yaml, analysis_options.yaml, pubspec.yaml
```
Inside a feature folder: `data/` (repositories, data sources, SQL), `model/` (plain data classes), `service/` (sync, device, network services), `provider/` or `presentation/` (state), `view/` (full screens), `widgets/` (feature-only widgets).

### File naming conventions (document these with examples from the repo)
- All Dart files `snake_case.dart`; classes `PascalCase`; one primary public class per file.
- Screens end in `_screen.dart` (e.g. `driver_home_screen.dart`, `driver_trip_summary_screen.dart`, `pickup_supervisor_home_screen.dart`).
- Widgets in `widgets/`, named by what they are (e.g. `pickup_supervisor_home_drawer.dart`).
- Data layer: `*_repository.dart`, `*_data_source.dart`, `*_queries.dart`, `*_writes.dart`, `*_sync_applier.dart`, `*_service.dart`, `*_mapper.dart`.
- Models in `model/`, named after the entity.
- Tests mirror the `lib/` path and end in `_test.dart` (e.g. `test/features/outbound/outbound_offline_flow_test.dart`).
- ARB keys `camelCase`; ARB files `<prefix>_<locale>.arb`; generated localizations live in `l10n/generated/` and are never hand-edited.
- Assets: `assets/icons/<feature>/<screen_or_version>/<name>.svg`, lowercase snake_case; every new asset folder must be registered in `pubspec.yaml`.

### Plugins / packages (make a table: package · version · purpose · where used)
Main app: `provider`, `go_router`, `sqflite`, `path`, `shared_preferences`, `http`, `connectivity_plus`, `crypto`, `intl`, `flutter_localizations`, `package_info_plus`, `flutter_svg`, `lottie`, `image`, `image_picker`, `camera`, `geolocator`, `permission_handler`, `local_auth` (+ `_android`, `_darwin`), `flutter_thermal_printer`, `esc_pos_utils_plus`, `flutter_classic_bluetooth`, `multicast_dns`, `share_plus`, `url_launcher`, `dotted_border`, `popover`, `cupertino_icons`.
Module `pickup_supervisor`: `flutter_svg`, `image_picker`, `audioplayers`, `record`, `url_launcher`, `intl`, and the main app as a path dependency.
Dev: `flutter_test`, `flutter_lints`, `sqflite_common_ffi` (SQLite in unit tests).
Read exact versions from the attached `pubspec.yaml` files. Mention required native permissions (camera, location, Bluetooth, microphone, phone/dial, biometrics) found in `AndroidManifest.xml` / `Info.plist`.

### Canonical documents
| File | Covers | Snapshot date |
|---|---|---|
| `docs/project-context/overall-requirements.md` | Fixed-point product behaviour, offline model, roles, APIs, validation rules, changelog | 30 Oct 2026 |
| `docs/project-context/schema-and-queries.md` | Fixed-point SQLite schema, sync steps, outbox, screen SQL | 30 Oct 2026 |
| `docs/project-context/outbound-overall-requirements.md` | Outbound roles, flows, notifications, screens, validation | 27 Nov 2026 |
| `docs/project-context/outbound-schema-and-queries.md` | Outbound tables, sync, writes, screen queries | 27 Nov 2026 |
Rules: read the relevant docs before any change; later-dated sections override older ones; outbound docs override fixed-point docs for outbound behaviour; never edit them unless asked.

## REQUIRED README SECTIONS (in this order)

1. **Title + one-paragraph summary** and badges line (Flutter, Dart, platforms).
2. **Table of contents** (linked).
3. **Read this first** — canonical docs table and precedence rules.
4. **Product overview** — problem solved, inbound vs outbound, offline-first promise.
5. **Roles & permissions** — table per role: `role_key`, menu modules, key screens, key actions; how role switching works.
6. **Features & functionality** — one sub-section per feature folder (main app and module): purpose, main screens, data it reads/writes, offline behaviour, related tables. Group into Agent, Supervisor, Common, Outbound (IEC, Pickup Supervisor, Driver, Warehouse).
7. **Key user flows** — numbered steps plus a Mermaid diagram for: login & first download, collection → verification, transfer lifecycle, day close, outbound source registration → route → trip → stop → warehouse approval.
8. **Architecture** — layer diagram (Mermaid), state management, routing, dependency direction, how the module plugs into the main app.
9. **Offline data & sync** — bootstrap contract, cursor, outbox, idempotency, photo upload, conflict handling, Sync Status, scope reset, sign-out.
10. **Local database** — conventions table, table groups, and the "rules that must never be broken" list.
11. **API reference summary** — endpoints by group/role (only those found in the docs), auth header, error handling.
12. **Folder structure** — full annotated tree (two to four levels) for `lib/`, `modules/pickup_supervisor/lib/`, `assets/`, `test/`, `docs/`.
13. **File & code naming conventions** — table with pattern, example and location; Dart style and lint rules from `analysis_options.yaml`.
14. **Plugins & dependencies** — table: package, version, purpose, used in; plus native permissions table (Android / iOS).
15. **Localization** — ARB locations, how to add a key, regenerate command, both l10n configs (app and module).
16. **Assets & theming** — asset folder rules, pubspec registration, Manrope font, colours/theme files.
17. **Getting started** — prerequisites (Flutter/Dart versions, Android Studio/Xcode), clone, `flutter pub get` (root and module), `flutter gen-l10n`, run, environment/base-URL configuration (`TODO` if unknown).
18. **Build & release** — Android APK/AAB and iOS commands, versioning (`version:` in pubspec), application id, signing (`TODO` if unknown).
19. **Testing** — test layout, `flutter test` for root and module, `sqflite_common_ffi` setup, what is covered, how to add a test.
20. **Development workflow** — how to add a new feature/screen step by step (folder, files, route, l10n, assets, SQL, outbox write, test), code review checklist.
21. **Guidance for AI coding assistants** — summary of `AGENTS.md`: mandatory docs to read, precedence, do-not-edit rules, offline-first rules.
22. **Current status & known gaps / roadmap** — only what the docs or code show; otherwise `TODO`.
23. **Troubleshooting / FAQ** — Bluetooth printer, location off, sync failures, first download slow, l10n not regenerated.
24. **Glossary** — D2D, MRF, ramp, ragpicker, slip, transfer, weighbridge, pickup point/source, lead, route, trip, stop, flag, IEC, outbox, bootstrap, scope key, IST.
25. **Source-of-truth summary** — one short table of "for X, read Y".

## QUALITY CHECKLIST (verify before answering)
- [ ] Every section above exists, in order, and the TOC links work.
- [ ] Every package in both `pubspec.yaml` files appears in the plugin table with its exact version.
- [ ] Every folder under `lib/features` and `modules/pickup_supervisor/lib/features` is described.
- [ ] Every path and file name mentioned exists in the attached file list (or is marked TODO).
- [ ] No invented endpoints, tables, versions or commands.
- [ ] Mermaid diagrams use valid syntax; code blocks have language tags (`bash`, `dart`, `sql`, `text`).
- [ ] Length: thorough but scannable — tables and bullets first, prose only where needed.

Now write the complete `README.md`.
 