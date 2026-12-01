import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_routes_screen.dart';
import 'package:pickup_supervisor/features/route_detail/view/route_detail_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Routes: the All / Own vehicle / Contract vehicle chips on SQLite.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  testWidgets('filter chips count the live routes and filter them', (
    tester,
  ) async {
    late OutboundLiveSession session;
    await tester.runAsync(() async {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      final path = p.join(await getDatabasesPath(), 'routes_filters_live.db');
      AppDatabase.setDatabasePathForTesting(path);
      await deleteDatabase(path);
      await BootstrapDatabaseApplier(database: db).apply(
        BootstrapData.fromJson({
          'cursor': 'c-1',
          'tables': {
            'pickup_trips': {
              'upserts': [
                {
                  'id': 't-today',
                  'route_id': 'r-1',
                  'route_name': 'Live Own Route',
                  'trip_date': '2026-11-27',
                  'supervisor_id': 'u-sup',
                  'warehouse_id': 'w-1',
                  'warehouse_name': 'Sachin',
                  'shift_id': 'sh-1',
                  'shift_name': 'Morning',
                  'shift_start': '06:00',
                  'shift_end': '14:00',
                  'vehicle_kind': 'OWN',
                  'vehicle_plate': 'GJ05AB1234',
                  'status': 'PLANNED',
                },
                {
                  'id': 't-tomorrow',
                  'route_id': 'r-2',
                  'route_name': 'Live Hired Route',
                  'trip_date': '2026-11-28',
                  'supervisor_id': 'u-sup',
                  'warehouse_id': 'w-1',
                  'warehouse_name': 'Sachin',
                  'shift_id': 'sh-1',
                  'shift_name': 'Morning',
                  'shift_start': '06:00',
                  'shift_end': '14:00',
                  'vehicle_kind': 'CONTRACT',
                  'rented_vehicle_number': 'GJ05XX0001',
                  'status': 'PLANNED',
                },
              ],
            },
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
            'outbound_vehicles': {
              'replace': [
                {
                  'id': 'v-1',
                  'warehouse_id': 'w-1',
                  'plate_number': 'GJ05AB1234',
                  'type_name': '',
                },
              ],
            },
            'pickup_routes': {
              'upserts': [
                {
                  'id': 'r-1',
                  'name': 'Live Own Route',
                  'supervisor_id': 'u-sup',
                  'warehouse_id': 'w-1',
                  'shift_id': 'sh-1',
                  'vehicle_kind': 'OWN',
                  'vehicle_id': 'v-1',
                  'driver_id': 'u-drv',
                  'is_active': true,
                },
                {
                  'id': 'r-2',
                  'name': 'Live Hired Route',
                  'supervisor_id': 'u-sup',
                  'warehouse_id': 'w-1',
                  'shift_id': 'sh-1',
                  'vehicle_kind': 'CONTRACT',
                  'rented_vehicle_number': 'GJ05XX0001',
                  'is_active': true,
                },
              ],
            },
          },
        }),
      );
      session = OutboundLiveSession.forTesting(
        actor: const OutboundActor(id: 'u-sup', name: 'Kiran'),
        database: db,
        clock: OutboundClock(now: () => DateTime.utc(2026, 11, 27, 4)),
      );
    });
    tester.view.physicalSize = const Size(375, 2000);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      MaterialApp(
        builder: (c, child) =>
            OutboundLiveScope(session: session, child: child!),
        home: const PickupSupervisorRoutesScreen(showBottomNavigation: false),
      ),
    );
    Future<void> settle() async {
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 15)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    await settle();
    // The design's fixed "All 4 · Own vehicle 2 · Contract vehicle 2" are gone.
    expect(find.text('All 2'), findsOneWidget);
    expect(find.text('Own vehicle 1'), findsOneWidget);
    expect(find.text('Contract vehicle 1'), findsOneWidget);
    expect(find.text('All 4'), findsNothing);

    await tester.tap(find.byKey(const Key('route-filter-1')));
    await settle();
    expect(find.text('Live Own Route'), findsOneWidget);
    expect(find.text('Live Hired Route'), findsNothing);

    await tester.tap(find.byKey(const Key('route-filter-2')));
    await settle();
    expect(find.text('Live Hired Route'), findsOneWidget);
    expect(find.text('Live Own Route'), findsNothing);

    // A card opens its route's Trip details: today's trip…
    await tester.tap(find.byKey(const Key('route-filter-0')));
    await settle();
    await tester.tap(find.byKey(const Key('route-card-r-1')));
    await settle();
    expect(find.byType(RouteDetailScreen), findsOneWidget);
    expect(find.text('Fri, 27 Nov 2026'), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await settle();

    // …or, with none today, tomorrow's.
    await tester.tap(find.byKey(const Key('route-card-r-2')));
    await settle();
    expect(find.byType(RouteDetailScreen), findsOneWidget);
    expect(find.text('Sat, 28 Nov 2026'), findsOneWidget);
    addTearDown(tester.view.reset);
  });
}
