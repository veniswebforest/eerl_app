# EERL repository instructions

## Mandatory project context

Before analyzing, planning, answering, editing files, or running commands for **every request in this repository**, read both of these files completely:

1. `docs/project-context/schema-and-queries.md`
2. `docs/project-context/overall-requirements.md`

Treat these snapshots as the canonical project requirements and implementation reference.   

- A direct instruction in the user's current request overrides these snapshots.
- Within a snapshot, a later-dated change overrides an older conflicting instruction.
- When the two snapshots conflict, use the later-dated applicable instruction; if their dates are equal or unclear, ask the user before making a material behavioral decision.
- If either context file is missing or unreadable, report that before implementation.
- Do not modify either context file unless the user explicitly asks to update it.
- When the user asks to update the “schema/query document,” update `docs/project-context/schema-and-queries.md`.
- When the user asks to update the “overall reference,” update `docs/project-context/overall-requirements.md`.
- Preserve each file's source URL and snapshot date whenever it is updated.

## Outbound (Driver & Pickup Supervisor) module context

For any request that touches the outbound side — the Driver, Pickup Supervisor, IEC Executive, Customer (Source) or Warehouse Incharge flows, including everything under `modules/pickup_supervisor/` — also read both of these files completely, in addition to the two above:

1. `docs/project-context/outbound-schema-and-queries.md`
2. `docs/project-context/outbound-overall-requirements.md`

- For outbound behaviour, these outbound snapshots take precedence over the fixed-point snapshots above; the fixed-point snapshots still govern shared conventions and shared tables the outbound docs defer to.
- The same rules apply: the current request overrides them, later-dated changes win, ask when dates are equal or unclear, report a missing or unreadable file, and do not modify them unless asked.
- When the user asks to update the “outbound schema/query document,” update `docs/project-context/outbound-schema-and-queries.md`.
- When the user asks to update the “outbound explanation document” or “outbound overall reference,” update `docs/project-context/outbound-overall-requirements.md`.
- Preserve each file's source URL and snapshot date whenever it is updated.


## Mobile design rules

For any request that adds a screen, sheet, dialog, card or widget, or changes how one looks, in any of the projects, first read `docs/MOBILE_DESIGN_RULES.md` completely and follow it.

- The current request overrides these rules. If it breaks one, say which.
- Use the shared widgets, colours, text styles and sizes it names; do not make a second version of one.
- Go through its checklist before saying the screen is done.
- When the user approves a new pattern, or changes a rule, update the file and its date.

## Project tags

The repo holds 4 Flutter projects. When a request starts with or contains one of these tags, do the work, the checks and the tests in that project.

| Tag | Folder | Package | What it is |
| --- | --- | --- | --- |
| `@main` | repo root | `eerl_app` | The real app: login, bootstrap sync, SQLite, router, collection agent and supervisor screens |
| `@driver-ps` | `modules/pickup_supervisor` | `pickup_supervisor` | Driver and Pickup Supervisor screens (outbound) |
| `@iec` | `modules/iec_executive` | `iec_executive` | IEC Executive screens (outbound) |
| `@customer` | `modules/customer` | `customer` | Customer screens: the person at a pickup point, the docs' Source, role key `SOURCE` (outbound) |

- **The database belongs to `@main`.** `@driver-ps`, `@iec` and `@customer` only read it through `@main`'s code. All database work (tables, schema, migrations, queries such as `lib/features/outbound/data/outbound_queries.dart`, writes, outbox, bootstrap and sync) is done in `@main`, even when the request is tagged `@driver-ps`, `@iec` or `@customer`. A module keeps its screens and the live-data classes that call `@main`'s queries; it gets no database or SQL of its own. Say which `@main` files changed.
- Run `dart analyze` and `flutter test` from the tagged project's folder (`@main` tests are in the root `test/`; so are `@iec`'s and `@customer`'s, under `test/features/`).
- `@driver-ps`, `@iec` and `@customer` are outbound: read the two outbound snapshots as well, as described above.
- Do not edit another project's files unless the task needs it, and say when it does.

## Project status file

`docs/PROJECT_STATUS.md` tracks what is done, in progress and pending for each project tag.

- Read it at the start of every request, together with the context snapshots above, so you know what already exists and what is still open.
- Update it when a functionality is finished, found broken, or newly requested: change the row, the date and how it was verified. Never mark Done without a clean `dart analyze` and passing tests for it.
- Put tests that were already failing under "Known problems", not under the feature.
- Do not use it to record git state: the user does all git themselves.
