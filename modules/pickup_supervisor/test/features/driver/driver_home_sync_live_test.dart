import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/driver/view/driver_home_screen.dart';
import 'package:pickup_supervisor/core/utils/driver_connectivity.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The driver home's "You're Online" card shows how many changes are still
/// on the phone (the outbox) and follows it as they are sent.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;
  late OutboundLiveSession session;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    DriverConnectivity.isOnline = () async => true;
    DriverConnectivity.changes = () => const Stream<void>.empty();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'driver_home_sync_live.db');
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
    Widget home = const DriverHomeScreen(),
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

  testWidgets('home sync status follows the outbox', (tester) async {
    await tester.runAsync(() async {
      await session.writes.requestCash(id: 'cr-1', amount: 300, reason: 'Fuel');
      await session.writes.requestCash(id: 'cr-2', amount: 200, reason: 'Toll');
    });
    await open(tester, home: const DriverHomeScreen());
    final card = find.byKey(const Key('driver-online-card'));
    await tester.ensureVisible(card);
    await tester.pump();
    Finder inCard(String text) =>
        find.descendant(of: card, matching: find.text(text));
    // Every change on the phone, by its real count (not "collections"),
    // in the words every role's card uses, with Sync Now on the right.
    expect(inCard('2 item(s) pending sync'), findsOneWidget);
    expect(inCard('Data Already Synced'), findsNothing);
    expect(find.byKey(const Key('driver-sync-now')), findsOneWidget);

    // One goes to the server: the card follows.
    await tester.runAsync(
      () => db.rawUpdate("DELETE FROM outbox WHERE entity_id = 'cr-1'"),
    );
    session.changes.value++;
    await settle(tester);
    expect(inCard('1 item(s) pending sync'), findsOneWidget);

    await tester.runAsync(() => db.rawUpdate('DELETE FROM outbox'));
    session.changes.value++;
    await settle(tester);
    expect(inCard('Data Already Synced'), findsOneWidget);
    // Nothing waits in the outbox: no Sync Now.
    expect(find.byKey(const Key('driver-sync-now')), findsNothing);
  });
}
