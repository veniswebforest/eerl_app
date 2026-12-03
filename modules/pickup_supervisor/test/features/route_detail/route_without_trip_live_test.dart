import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/route_detail/model/route_detail_models.dart';
import 'package:pickup_supervisor/features/route_detail/view/route_detail_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _me = 'u-sup';

/// A live route with no trip made yet: its next 7 days come from SQLite, and
/// the menu offers nothing that needs a trip (no design sample screens).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;
  late OutboundLiveSession session;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'route_without_trip_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  tearDownAll(() async {
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 200; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump(const Duration(milliseconds: 50));
      if (i > 10 && find.byType(CircularProgressIndicator).evaluate().isEmpty) {
        return;
      }
    }
  }

  testWidgets('shows the real week and no trip-only actions', (tester) async {
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.runAsync(() async {
      await BootstrapDatabaseApplier(database: db).apply(
        BootstrapData.fromJson({
          'cursor': 'c-1',
          'tables': {
            'warehouses': {
              'replace': [
                {'id': 'w-1', 'name': 'Sachin', 'code': 'SCH'},
              ],
            },
            'warehouse_shifts': {
              'replace': [
                {
                  'id': 'sh-1',
                  'warehouse_id': 'w-1',
                  'name': 'Morning',
                  'start_time': '06:00',
                  'end_time': '14:00',
                },
              ],
            },
            'pickup_routes': {
              'upserts': [
                {
                  'id': 'r-1',
                  'name': 'Route A',
                  'supervisor_id': _me,
                  'warehouse_id': 'w-1',
                  'shift_id': 'sh-1',
                  'vehicle_kind': 'OWN',
                  'is_active': true,
                  'pickup_route_stops': [
                    {'id': 'rs-1', 'source_id': 's-1', 'stop_order': 1},
                  ],
                },
              ],
            },
            'outbound_sources': {
              'upserts': [
                {
                  'id': 's-1',
                  'name': 'Hotel Rajdhani',
                  'address': 'Ring Road',
                  'status': 'ACTIVE',
                  'material_mode': 'MIXED',
                  'pickup_supervisor_id': _me,
                },
              ],
            },
            'due_pickups': {
              'upserts': [
                {
                  'id': 'd-1',
                  'source_id': 's-1',
                  'origin': 'SCHEDULE',
                  'status': 'DUE',
                  'scheduled_for': '2026-11-30',
                  'slot_index': 0,
                  'due_date': '2026-11-30',
                  'pickup_supervisor_id': _me,
                  'source_name': 'Hotel Rajdhani',
                },
              ],
            },
          },
        }),
      );
      session = OutboundLiveSession.forTesting(
        actor: const OutboundActor(id: _me, name: 'Kiran Patel'),
        database: db,
        clock: OutboundClock(now: () => DateTime.utc(2026, 11, 27, 4, 0)),
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            OutboundLiveScope(session: session, child: child!),
        home: const RouteDetailScreen(
          tripState: TripState.planned,
          liveRouteId: 'r-1',
          routeKey: 'r-1',
          summary: RouteSummary(
            name: 'Route A',
            plate: 'GJ05AB1234',
            shiftTime: '6:00 am – 2:00 pm',
            assignedSources: 1,
            pausedSources: 0,
            warehouse: 'Sachin',
            driverName: 'Ravi',
            driverPhone: '',
            labourName: '',
            daily: 0,
            weekly: 0,
            biWeekly: 0,
            monthly: 0,
            onCall: 0,
            contractVehicle: false,
            shift: RouteShift.morning,
          ),
        ),
      ),
    );
    await settle(tester);

    // The week after today, from SQLite; no "This trip" switch.
    expect(find.text('Sat 28 Nov – Fri 4 Dec'), findsOneWidget);
    expect(find.textContaining('Hotel Rajdhani'), findsWidgets);
    expect(find.textContaining('Mon 30 Nov'), findsWidgets);
    expect(find.byKey(const Key('route-detail-period-0')), findsNothing);
    expect(find.textContaining('Om Sweets'), findsNothing);

    // The menu: nothing that needs a trip.
    await tester.tap(find.byKey(const Key('route-detail-more')));
    await settle(tester);
    expect(find.text('Switch off the route'), findsOneWidget);
    expect(find.textContaining('Change driver'), findsNothing);
    expect(find.textContaining('Move stops'), findsNothing);
    expect(find.textContaining('Cancel this trip'), findsNothing);
  });
}
