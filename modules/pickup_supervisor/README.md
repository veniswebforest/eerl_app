# pickup_supervisor

Local Flutter package for the Driver and Pickup Supervisor roles in EERL.
The host app opens `DriverHomeScreen` at `/driver` and
`PickupSupervisorDashboardShell` at `/pickup-supervisor`. It owns the
Android and iOS runners, routing, database and sync.

Shared code lives in `lib/core/`, role screens in `lib/features/` and
translations in `lib/l10n/`. Both EERL and IEC Executive use assets from
this package. Keep the Manrope files for `DriverTextStyles` and layout tests.

Run `flutter pub get`, `dart analyze` and `flutter test` here. Run
`flutter gen-l10n` here after editing the ARB files. Launch the app from
the repository root.
