import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/data/sources_live_data.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_sources_screens.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Add to route with no active route on the phone: "No data found" with its
/// vector icon, and Assign stays off.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'assign_route_empty_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  tearDownAll(() async {
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  testWidgets('no active route shows "No data found" and an icon', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    late OutboundLiveSession session;
    await tester.runAsync(() async {
      await db.database;
      session = OutboundLiveSession.forTesting(
        actor: const OutboundActor(id: 'u-sup', name: 'Kiran Patel'),
        database: db,
        clock: OutboundClock(now: () => DateTime.utc(2026, 11, 27, 4, 30)),
      );
    });
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            OutboundLiveScope(session: session, child: child!),
        home: const PickupSupervisorAssignSourceRouteScreen(
          source: LiveSource(
            id: 's-1',
            name: 'Hotel Rajdhani',
            mixed: true,
            address: 'Station Road',
            schedule: '',
            phone: '',
            items: [],
          ),
        ),
      ),
    );
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }

    final empty = find.byKey(const Key('supervisor-assign-no-routes'));
    expect(empty, findsOneWidget);
    expect(find.text('No data found'), findsOneWidget);
    expect(
      find.descendant(of: empty, matching: find.byType(SvgPicture)),
      findsOneWidget,
    );
    // Nothing to assign to; Add new is still there.
    final assign = tester.widget<FilledButton>(
      find.byKey(const Key('source-assign-anyway')),
    );
    expect(assign.onPressed, isNull);
    expect(find.text('Add New'), findsOneWidget);
  });
}
