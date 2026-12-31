import 'dart:convert';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/core/utils/map_launcher.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_add_route_flow.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_sources_screens.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _me = 'u-sup';

/// Sources and Routes on SQLite: Add a new route lists this phone's
/// warehouses, shifts, vans, drivers and labour and queues the route; the
/// pickup point detail shows what the server sent and opens its map point.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;
  late OutboundLiveSession session;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'routes_sources_live_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
    await BootstrapDatabaseApplier(database: db).apply(
      BootstrapData.fromJson({
        'cursor': 'c-1',
        'tables': {
          'warehouses': {
            'replace': [
              {'id': 'w-1', 'name': 'Sachin Warehouse', 'code': 'SCH'},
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
                'type_name': 'Tempo',
                'capacity_kg': 1500,
              },
            ],
          },
          'warehouse_drivers': {
            'replace': [
              {
                'user_id': 'u-drv',
                'warehouse_id': 'w-1',
                'name': 'Ravi Kumar',
                'phone': '9000000001',
              },
              // Same name, another person: picked by number.
              {
                'user_id': 'u-drv-2',
                'warehouse_id': 'w-1',
                'name': 'Suresh',
                'phone': '9000000002',
              },
              {
                'user_id': 'u-drv-3',
                'warehouse_id': 'w-1',
                'name': 'Suresh',
                'phone': '9000000003',
              },
            ],
          },
          'warehouse_labour': {
            'replace': [
              {'id': 'l-1', 'warehouse_id': 'w-1', 'name': 'Mohan'},
            ],
          },
          'due_pickups': {
            'upserts': [
              // An extra pickup due today on no trip (Extra Pickups tab).
              {
                'id': 'x-1',
                'source_id': 's-1',
                'origin': 'EXTRA',
                'status': 'DUE',
                'scheduled_for': '2026-11-27',
                'slot_index': 0,
                'due_date': '2026-11-27',
                'window_start': '08:00',
                'window_end': '10:00',
                'pickup_supervisor_id': _me,
                'source_name': 'Hotel Rajdhani',
              },
            ],
          },
          'outbound_sources': {
            'upserts': [
              {
                'id': 's-1',
                'status': 'ACTIVE',
                'name': 'Hotel Rajdhani',
                'material_mode': 'MIXED',
                'address': 'Station Road',
                'lat': 21.17,
                'lng': 72.83,
                'pickup_supervisor_id': _me,
              },
            ],
          },
        },
      }),
    );
    session = OutboundLiveSession.forTesting(
      actor: const OutboundActor(id: _me, name: 'Kiran Patel'),
      database: db,
      clock: OutboundClock(now: () => DateTime.utc(2026, 11, 27, 4, 30)),
    );
  });

  tearDownAll(() async {
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> open(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(375, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            OutboundLiveScope(session: session, child: child!),
        home: screen,
      ),
    );
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await settle(tester);
  }

  testWidgets('Add a new route uses this phone\'s data and queues the route', (
    tester,
  ) async {
    await open(tester, const PickupSupervisorAddRouteScreen());

    await tester.enterText(find.byKey(const Key('add-route-name')), 'Route Z');
    await tap(tester, find.byKey(const Key('add-route-warehouse')));
    expect(find.text('Sachin Warehouse'), findsOneWidget);
    // The design's sample warehouses are gone.
    expect(find.text('Vesu Storage Hub'), findsNothing);
    await tap(tester, find.byKey(const Key('warehouse-option-0')));
    await tap(tester, find.byKey(const Key('add-route-shift')));
    expect(find.text('Morning · 6:00 am – 2:00 pm'), findsOneWidget);
    await tap(tester, find.byKey(const Key('shift-option-0')));
    await tap(tester, find.byKey(const Key('add-route-step1-continue')));

    // Step 2: the warehouse's van, driver and labour.
    await tap(tester, find.byKey(const Key('add-route-vehicle')));
    expect(find.text('GJ05AB1234'), findsWidgets);
    await tap(tester, find.byKey(const Key('vehicle-option-0')));
    expect(find.text('Capacity 1500 kg'), findsOneWidget);
    await tap(tester, find.byKey(const Key('add-route-driver')));
    expect(find.text('Ravi Kumar'), findsOneWidget);
    expect(find.text('Vikram Singh'), findsNothing);
    // Adding or deactivating a person is an online write: not offered here.
    expect(find.byKey(const Key('driver-option-edit-0')), findsNothing);
    await tap(tester, find.byKey(const Key('driver-option-0')));
    await tap(tester, find.byKey(const Key('add-route-labour')));
    await tap(tester, find.byKey(const Key('labour-option-0')));
    await tap(tester, find.byKey(const Key('add-route-step2-continue')));

    expect(find.text('Route Z'), findsOneWidget);
    expect(find.text('Sachin Warehouse'), findsOneWidget);
    await tap(tester, find.byKey(const Key('add-route-save')));

    final rows = await tester.runAsync(() async {
      final route = await db.query('pickup_routes', where: "name = 'Route Z'");
      final outbox = await db.query('outbox', where: "kind = 'route_save'");
      return (route.single, outbox.single);
    });
    final (route, outbox) = rows!;
    expect(route['warehouse_id'], 'w-1');
    expect(route['shift_id'], 'sh-1');
    expect(route['vehicle_id'], 'v-1');
    expect(route['driver_id'], 'u-drv');
    expect(route['labour_id'], 'l-1');
    final body = jsonDecode(outbox['body']! as String) as Map;
    expect(body['name'], 'Route Z');
    expect(body['vehicleId'], 'v-1');
    expect(body['driverId'], 'u-drv');
    expect(body['labourId'], 'l-1');
  });

  testWidgets('two drivers with one name: the one tapped is saved, once', (
    tester,
  ) async {
    await open(tester, const PickupSupervisorAddRouteScreen());
    await tester.enterText(find.byKey(const Key('add-route-name')), 'Route Y');
    await tap(tester, find.byKey(const Key('add-route-warehouse')));
    await tap(tester, find.byKey(const Key('warehouse-option-0')));
    await tap(tester, find.byKey(const Key('add-route-shift')));
    await tap(tester, find.byKey(const Key('shift-option-0')));
    await tap(tester, find.byKey(const Key('add-route-step1-continue')));
    await tap(tester, find.byKey(const Key('add-route-vehicle')));
    await tap(tester, find.byKey(const Key('vehicle-option-0')));
    await tap(tester, find.byKey(const Key('add-route-driver')));
    expect(find.text('Suresh (9000000002)'), findsOneWidget);
    await tap(tester, find.text('Suresh (9000000003)'));
    await tap(tester, find.byKey(const Key('add-route-step2-continue')));

    // Two quick taps make one route.
    await tester.tap(find.byKey(const Key('add-route-save')));
    await tester.tap(find.byKey(const Key('add-route-save')));
    await settle(tester);
    final routes = await tester.runAsync(
      () => db.query('pickup_routes', where: "name = 'Route Y'"),
    );
    expect(routes!.single['driver_id'], 'u-drv-3');
    expect(routes.single['labour_id'], isNull);
  });

  testWidgets('pickup point detail: real values, no samples, its map point', (
    tester,
  ) async {
    await open(
      tester,
      const PickupSupervisorSourceDetailScreen(
        mixed: true,
        sourceName: '',
        sourceId: 's-1',
      ),
    );
    expect(find.text('Hotel Rajdhani'), findsOneWidget);
    expect(find.text('Station Road'), findsOneWidget);
    // No schedule and no phone on this phone: left out, not the sample.
    expect(find.text('Schedule'), findsNothing);
    expect(find.text('Contact Number'), findsNothing);
    expect(find.text('Mon, Thu · 8–10 am'), findsNothing);
    expect(find.text('9876543210'), findsNothing);

    final opened = <Uri>[];
    MapLauncher.launcher = (uri) async {
      opened.add(uri);
      return true;
    };
    addTearDown(() => MapLauncher.launcher = (_) async => false);
    await tap(tester, find.byKey(const Key('source-open-maps')));
    expect(opened.single.toString(), contains('21.17'));
  });

  testWidgets('Extra Pickups tab: an item opens its pickup point', (
    tester,
  ) async {
    await open(
      tester,
      const PickupSupervisorSourcesScreen(showBottomNavigation: false),
    );
    expect(find.text('Extra Pickups (1)'), findsOneWidget);
    expect(find.textContaining('Pickups (1)'), findsOneWidget);
    await tap(tester, find.byKey(const Key('sources-tab-1')));
    expect(find.text('Hotel Rajdhani'), findsOneWidget);

    await tap(tester, find.text('Hotel Rajdhani'));
    // Not the same page: the pickup point's detail, with the pickup's day.
    expect(
      find.byKey(const Key('supervisor-source-detail-mixed')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('source-detail-extra-pickup')), findsOneWidget);
    Finder inDetail(String text) => find.descendant(
      of: find.byKey(const Key('supervisor-source-detail-mixed')),
      matching: find.text(text),
    );
    expect(inDetail('Fri 27 Nov · 8:00 am – 10:00 am'), findsOneWidget);
    expect(inDetail('Station Road'), findsOneWidget);
  });

  testWidgets('Add route: an empty dropdown says No data found, with a gap', (
    tester,
  ) async {
    await open(tester, const PickupSupervisorAddRouteScreen());
    // No warehouse picked yet: no shifts to list.
    await tap(tester, find.byKey(const Key('add-route-shift')));
    expect(find.byKey(const Key('shift-option-empty')), findsOneWidget);
    expect(find.text('No data found'), findsOneWidget);

    // The list sits below the field, not touching it.
    final field = tester.getRect(find.byKey(const Key('add-route-shift')));
    final list = tester.getRect(
      find
          .ancestor(
            of: find.byKey(const Key('shift-option-empty')),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect(list.top - field.bottom, greaterThanOrEqualTo(8));
  });
}
