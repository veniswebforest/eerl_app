import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/profile/view/driver_profile_screen.dart';
import 'package:pickup_supervisor/features/profile/view/pickup_supervisor_profile_screens.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The driver's Sync data and Logout dialogs show the outbox and the last
/// sync from SQLite, not the design's "3 changes".
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;
  late OutboundLiveSession session;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'driver_profile_sync_live.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
    await BootstrapDatabaseApplier(database: db).apply(
      BootstrapData.fromJson({
        'cursor': 'c-1',
        'serverTime': '2026-11-27T04:00:00.000Z',
        'me': {
          'user': {'id': 'u-drv', 'name': 'Ramesh', 'phone': '9000000001'},
          'roles': [
            {'key': 'DRIVER', 'name': 'Driver', 'modules': <Object>[]},
          ],
          'centers': <Object>[],
        },
        'tables': <String, Object>{},
      }),
    );
    session = OutboundLiveSession.forTesting(
      actor: const OutboundActor(id: 'u-drv', name: 'Ramesh'),
      database: db,
      clock: OutboundClock(now: () => DateTime.utc(2026, 11, 27, 4, 30)),
    );
  });

  tearDownAll(() async {
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  setUp(() async => db.rawUpdate('DELETE FROM outbox'));

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 30; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> open(
    WidgetTester tester, {
    OutboundLiveSession? using,
    Widget home = const DriverProfileScreen(),
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 1400);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            OutboundLiveScope(session: using ?? session, child: child!),
        home: home,
      ),
    );
    await settle(tester);
  }

  /// A session whose Sync now "API" waits for [gate], then empties the
  /// outbox (every entry sent) unless [fail]; [calls] counts the sends.
  ({OutboundLiveSession session, List<int> calls}) sending(
    Completer<void> gate, {
    bool fail = false,
  }) {
    final calls = <int>[];
    return (
      session: OutboundLiveSession.forTesting(
        actor: const OutboundActor(id: 'u-drv', name: 'Ramesh'),
        database: db,
        clock: OutboundClock(now: () => DateTime.utc(2026, 11, 27, 4, 30)),
        sendOutbox: () async {
          calls.add(1);
          await gate.future;
          if (fail) throw Exception('offline');
          await db.rawUpdate('DELETE FROM outbox');
        },
      ),
      calls: calls,
    );
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.tap(find.byKey(Key(key)));
    await settle(tester);
  }

  testWidgets('changes waiting: live counts, then still waiting after sync', (
    tester,
  ) async {
    // Real SQLite work runs outside the test's fake clock.
    await tester.runAsync(() async {
      await session.writes.requestCash(id: 'cr-1', amount: 500, reason: 'Fuel');
      await session.writes.requestCash(id: 'cr-2', amount: 200, reason: 'Toll');
      await db.rawUpdate(
        "UPDATE outbox SET status = 'failed' WHERE entity_id = 'cr-2'",
      );
    });
    await open(tester);

    await tapKey(tester, 'driver-profile-sync-data');
    expect(find.text('Sync Offline Data'), findsOneWidget);
    expect(find.text('1 change not sent yet'), findsOneWidget);
    expect(find.text('1 change could not be sent'), findsOneWidget);
    // 04:00 UTC is 09:30 am IST.
    expect(find.text('Last synced: 27 Nov 2026, 09:30 AM'), findsOneWidget);
    expect(find.text('3 changes not sent yet'), findsNothing);

    // No server in the test: nothing is sent, so it is not "already synced".
    await tapKey(tester, 'driver-profile-sync-now');
    expect(find.text('Not Synced Yet'), findsOneWidget);
    expect(find.text('Data Already Synced'), findsNothing);
    expect(find.byKey(const Key('driver-sync-offline-hint')), findsOneWidget);

    await tapKey(tester, 'driver-profile-sync-not-done-back');
    await tapKey(tester, 'driver-profile-logout');
    expect(find.text('2 changes not sent yet: sync first'), findsOneWidget);
  });

  testWidgets('outbox empty: already synced, no logout warning', (
    tester,
  ) async {
    await open(tester);

    await tapKey(tester, 'driver-profile-sync-data');
    expect(find.text('Sync Offline Data'), findsNothing);
    expect(find.text('Data Already Synced'), findsOneWidget);
    expect(find.byKey(const Key('driver-sync-all-sent')), findsOneWidget);
    expect(find.text('Last synced: 27 Nov 2026, 09:30 AM'), findsOneWidget);

    await tapKey(tester, 'driver-profile-synced-back');
    await tapKey(tester, 'driver-profile-logout');
    expect(
      find.byKey(const Key('driver-profile-logout-warning')),
      findsNothing,
    );
  });

  testWidgets('driver Sync Now sends the outbox with a loader, then synced', (
    tester,
  ) async {
    await tester.runAsync(
      () => session.writes.requestCash(id: 'cr-9', amount: 300, reason: 'Fuel'),
    );
    final gate = Completer<void>();
    final live = sending(gate);
    await open(tester, using: live.session);

    await tapKey(tester, 'driver-profile-sync-data');
    expect(find.text('1 change not sent yet'), findsOneWidget);
    await tester.tap(find.byKey(const Key('driver-profile-sync-now')));
    await tester.pump();
    // The outbox is on its way: the dialog stays, with a loader.
    expect(live.calls, hasLength(1));
    expect(find.byKey(const Key('driver-dialog-button-busy')), findsOneWidget);
    expect(find.text('Sync Offline Data'), findsOneWidget);
    // A second tap while sending does not send again.
    await tester.tap(find.byKey(const Key('driver-profile-sync-now')));
    await tester.pump();
    expect(live.calls, hasLength(1));

    gate.complete();
    await settle(tester);
    expect(find.text('Sync Offline Data'), findsNothing);
    expect(find.text('Data Already Synced'), findsOneWidget);
    expect(find.byKey(const Key('driver-sync-all-sent')), findsOneWidget);
  });

  testWidgets('driver Sync Now offline: Not synced yet, entries kept', (
    tester,
  ) async {
    await tester.runAsync(
      () => session.writes.requestCash(id: 'cr-8', amount: 100, reason: 'Toll'),
    );
    final gate = Completer<void>()..complete();
    final live = sending(gate, fail: true);
    await open(tester, using: live.session);

    await tapKey(tester, 'driver-profile-sync-data');
    await tapKey(tester, 'driver-profile-sync-now');
    expect(live.calls, hasLength(1));
    expect(find.text('Not Synced Yet'), findsOneWidget);
    expect(find.text('1 change not sent yet'), findsOneWidget);
  });

  testWidgets('supervisor Sync Now sends the outbox with a loader too', (
    tester,
  ) async {
    await tester.runAsync(
      () => session.writes.requestCash(id: 'cr-7', amount: 400, reason: 'Fuel'),
    );
    final gate = Completer<void>();
    final live = sending(gate);
    await open(
      tester,
      using: live.session,
      home: const Scaffold(
        body: DriverLocalizationScope(child: PickupSupervisorProfileScreen()),
      ),
    );

    await tapKey(tester, 'profile-sync-data');
    await tester.tap(find.byKey(const Key('profile-sync-now')));
    await tester.pump();
    expect(live.calls, hasLength(1));
    expect(find.byKey(const Key('profile-button-busy')), findsOneWidget);

    gate.complete();
    await settle(tester);
    expect(find.text('Data Already Synced'), findsOneWidget);
  });

  testWidgets('supervisor Sync Now offline: a toast says what is left', (
    tester,
  ) async {
    await tester.runAsync(
      () => session.writes.requestCash(id: 'cr-6', amount: 400, reason: 'Fuel'),
    );
    final live = sending(Completer<void>()..complete(), fail: true);
    await open(
      tester,
      using: live.session,
      home: const Scaffold(
        body: DriverLocalizationScope(child: PickupSupervisorProfileScreen()),
      ),
    );

    await tapKey(tester, 'profile-sync-data');
    await tapKey(tester, 'profile-sync-now');
    expect(live.calls, hasLength(1));
    expect(find.text('Data Already Synced'), findsNothing);
    expect(find.byKey(const Key('module-toast')), findsOneWidget);
    expect(find.text('Not Synced Yet'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });
}
