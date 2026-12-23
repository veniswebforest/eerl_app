import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_dashboard_shell.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The Pickup Supervisor profile shows the signed-in user from SQLite.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;
  late OutboundLiveSession session;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'supervisor_profile_live.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
    await BootstrapDatabaseApplier(database: db).apply(
      BootstrapData.fromJson({
        'cursor': 'c-1',
        'me': {
          'user': {
            'id': 'u-sup',
            'name': 'Kiran Patel',
            'phone': '+91 98250 11223',
          },
          'roles': [
            {
              'key': 'PICKUP_SUPERVISOR',
              'name': 'Pickup Supervisor',
              'modules': <Object>[],
            },
          ],
          'centers': <Object>[],
          'session': {'expiresAt': '2026-11-27T16:00:00.000Z'},
        },
        'tables': {
          'cities': {
            'replace': [
              {'id': 'c-1', 'name': 'Surat'},
            ],
          },
          'areas': {
            'replace': [
              {
                'id': 'a-1',
                'city_id': 'c-1',
                'name': 'Adajan',
                'pin_codes': '[]',
              },
              {
                'id': 'a-2',
                'city_id': 'c-1',
                'name': 'Vesu',
                'pin_codes': '[]',
              },
            ],
          },
        },
      }),
    );
    session = OutboundLiveSession.forTesting(
      actor: const OutboundActor(id: 'u-sup', name: 'Kiran Patel'),
      database: db,
      clock: OutboundClock(now: () => DateTime.utc(2026, 11, 27, 4, 30)),
    );
    // One change waiting to be sent.
    await session.writes.requestCash(id: 'cr-1', amount: 500, reason: 'Float');
  });

  tearDownAll(() async {
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 40; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('profile shows the signed-in supervisor', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 1400);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            OutboundLiveScope(session: session, child: child!),
        home: const PickupSupervisorDashboardShell(),
      ),
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('supervisor-nav-profile')));
    await settle(tester);

    expect(find.byKey(const Key('supervisor-profile-name')), findsOneWidget);
    expect(find.text('Kiran Patel'), findsWidgets);
    expect(find.text('+91 98250 11223'), findsOneWidget);
    expect(find.text('Adajan, Vesu'), findsOneWidget);
    expect(find.text('Pickup Supervisor'), findsWidgets);
    // 16:00 UTC is 9:30 pm IST, in the main profile's format.
    expect(find.text('27 Nov 2026, 09:30 PM'), findsOneWidget);
    expect(find.text('Kiran Shah'), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('profile-sync-data')));
    await tester.tap(find.byKey(const Key('profile-sync-data')));
    await settle(tester);
    expect(find.text('1 changes not sent yet'), findsOneWidget);
  });

  testWidgets('drawer header shows the signed-in supervisor', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 1400);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            OutboundLiveScope(session: session, child: child!),
        home: const PickupSupervisorDashboardShell(),
      ),
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('supervisor-menu-button')));
    await settle(tester);

    final name = tester.widget<Text>(
      find.byKey(const Key('supervisor-drawer-user-name')),
    );
    final role = tester.widget<Text>(
      find.byKey(const Key('supervisor-drawer-user-role')),
    );
    expect(name.data, 'Kiran Patel');
    expect(role.data, 'Pickup Supervisor');
    // No photo: the first letter of the name.
    expect(find.text('K'), findsOneWidget);
  });
}
