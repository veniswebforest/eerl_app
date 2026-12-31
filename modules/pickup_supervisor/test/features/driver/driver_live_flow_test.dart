import 'dart:convert';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/core/utils/contact_launcher.dart';
import 'package:pickup_supervisor/core/utils/driver_connectivity.dart';
import 'package:pickup_supervisor/features/driver/service/driver_stop_location.dart';
import 'package:pickup_supervisor/core/utils/map_launcher.dart';
import 'package:pickup_supervisor/features/driver/view/driver_trip_summary_screen.dart';
import 'package:pickup_supervisor/features/driver/view/driver_home_screen.dart';
import 'package:pickup_supervisor/features/driver/view/driver_stops_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _driver = 'u-drv';
const _today = '2026-11-27';

/// The driver screens on a real SQLite database: Home reads today's trip,
/// Start trip and a 0 kg stop are queued in the outbox.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;
  late OutboundLiveSession session;

  setUpAll(() async {
    // No connectivity or GPS plugin in widget tests.
    DriverConnectivity.isOnline = () async => true;
    DriverConnectivity.changes = () => const Stream<void>.empty();
    DriverStopLocation.position = () async => null;
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'driver_live_flow_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  tearDownAll(() async {
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  Map<String, Object?> stop(String id, int order, String mode) => {
    'id': id,
    'trip_id': 't-1',
    'stop_order': order,
    'source_id': 's-$id',
    'status': 'PLANNED',
    'due_date': _today,
    'source_name': 'Shop $id',
    'source_address': 'Ring Road, Surat',
    'window_start': '08:00',
    'window_end': '10:00',
    'contact_name': 'Rakesh',
    'contact_role': 'Owner',
    'contact_phone': '9000000009',
    'material_mode': mode,
    'item_ids': <String>[],
  };

  /// Lets SQLite work finish, then rebuilds.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump();
    }
  }

  testWidgets('Home, Start trip, Nothing to collect from SQLite', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.runAsync(() async {
      await BootstrapDatabaseApplier(database: db).apply(
        BootstrapData.fromJson({
          'cursor': 'c-1',
          'me': {
            'user': {'id': _driver, 'name': 'Ravi'},
            'roles': <Object>[],
            'centers': <Object>[],
            'supervisor': {'name': 'Sunil Patel', 'phone': '9000000002'},
            'outbound': {'gpsRadiusM': 100},
          },
          'tables': {
            'pickup_trips': {
              'upserts': [
                {
                  'id': 't-1',
                  'route_id': 'r-1',
                  'route_name': 'Route A',
                  'trip_date': _today,
                  'supervisor_id': 'u-sup',
                  'warehouse_id': 'w-1',
                  'warehouse_name': 'Sachin Warehouse',
                  'shift_id': 'sh-1',
                  'shift_name': 'Morning',
                  'shift_start': '06:00',
                  'shift_end': '14:00',
                  'vehicle_kind': 'OWN',
                  'vehicle_plate': 'GJ05AB1234',
                  'driver_id': _driver,
                  'driver_name': 'Ravi',
                  'status': 'PLANNED',
                  'trip_stops': [
                    stop('p-1', 1, 'MIXED'),
                    stop('p-2', 2, 'MIXED'),
                  ],
                },
              ],
            },
          },
        }),
      );
      session = OutboundLiveSession.forTesting(
        actor: const OutboundActor(id: _driver, name: 'Ravi'),
        database: db,
        clock: OutboundClock(now: () => DateTime.utc(2026, 11, 27, 4, 30)),
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            OutboundLiveScope(session: session, child: child!),
        home: const DriverHomeScreen(),
      ),
    );
    await settle(tester);

    expect(find.text('Sunil Patel'), findsOneWidget);
    expect(find.text('Trip 1 · Morning'), findsOneWidget);
    expect(find.text('6:00 am – 2:00 pm · 2 stops'), findsOneWidget);
    expect(find.text('Drop at Sachin Warehouse'), findsOneWidget);
    expect(find.text('See all 2 stops'), findsOneWidget);

    // Call opens the dialer, Message the SMS app, with the supervisor's number.
    final opened = <Uri>[];
    ContactLauncher.launcher = (uri) async {
      opened.add(uri);
      return true;
    };
    addTearDown(() => ContactLauncher.launcher = (_) async => false);
    for (final key in ['driver-supervisor-call', 'driver-supervisor-message']) {
      await tester.ensureVisible(find.byKey(Key(key)));
      await tester.tap(find.byKey(Key(key)));
      await tester.pump();
    }
    expect(opened.map((uri) => uri.toString()), [
      'tel:9000000002',
      'sms:9000000002',
    ]);

    // Start trip: queued, and the trip shows On the way.
    final start = find.byKey(const Key('driver-start-trip'));
    await tester.ensureVisible(start);
    await tester.tap(start);
    await settle(tester);
    expect(find.byKey(const Key('driver-start-trip')), findsNothing);

    // The next stop: Enter collection opens its detail, then 0 kg.
    final enter = find.text('Enter collection').first;
    await tester.ensureVisible(enter);
    await tester.tap(enter);
    await settle(tester);
    expect(find.text('Shop p-1'), findsWidgets);

    final nothing = find.byKey(const Key('driver-nothing-to-collect'));
    await tester.ensureVisible(nothing);
    await tester.tap(nothing);
    await settle(tester);
    // No reason is picked for the driver.
    final save = find.text('Save as 0 kg');
    final button = find.ancestor(of: save, matching: find.byType(FilledButton));
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    final reason = find.byKey(const Key('driver-zero-reason-noMaterial'));
    await tester.ensureVisible(reason);
    await tester.tap(reason);
    await tester.pump();
    await tester.ensureVisible(save);
    await tester.tap(save);
    await settle(tester);

    final rows = await tester.runAsync(() async {
      final outbox = await db.query('outbox', orderBy: 'seq');
      final stop = await db.query('trip_stops', where: "id = 'p-1'");
      final trip = await db.query('pickup_trips', where: "id = 't-1'");
      return (outbox, stop.single, trip.single);
    });
    final (outbox, savedStop, trip) = rows!;
    expect(outbox.map((row) => row['kind']), ['start', 'entry']);
    expect(outbox.first['path'], '/pickup-trips/t-1/start');
    final entry = jsonDecode(outbox.last['body']! as String) as Map;
    expect(entry['outcome'], 'ZERO_KG');
    expect(entry['zeroKgReason'], 'NO_MATERIAL');
    expect(entry['duePickupId'], 'p-1');
    expect(savedStop['status'], 'NOT_COLLECTED');
    expect(trip['status'], 'ON_ROUTE');
    expect(trip['sync_state'], 'pending');
  });

  testWidgets('all stops done: Home and Trip stops lead to the hand-over', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.runAsync(() async {
      // Only this trip: an earlier test's trips stay in the same database.
      await db.delete('trip_stops');
      await db.delete('pickup_trips');
      await BootstrapDatabaseApplier(database: db).apply(
        BootstrapData.fromJson({
          'cursor': 'c-3',
          'tables': {
            'pickup_trips': {
              'upserts': [
                {
                  'id': 't-3',
                  'route_id': 'r-1',
                  'route_name': 'Route C',
                  'supervisor_id': 'u-sup',
                  'trip_date': _today,
                  'warehouse_id': 'w-1',
                  'warehouse_name': 'Sachin Warehouse',
                  'shift_id': 'sh-1',
                  'shift_name': 'Morning',
                  'shift_start': '06:00',
                  'shift_end': '14:00',
                  'vehicle_kind': 'OWN',
                  'driver_id': _driver,
                  'driver_name': 'Ravi',
                  'status': 'ON_ROUTE',
                  'started_at': '2026-11-27T04:00:00.000Z',
                  'trip_stops': [
                    {
                      'id': 'p-9',
                      'due_date': _today,
                      'source_id': 's-9',
                      'source_name': 'Shop 9',
                      'stop_order': 1,
                      'pickup_type': 'MIXED',
                      'status': 'COLLECTED',
                      'total_kg': 12,
                    },
                  ],
                },
              ],
            },
          },
        }),
      );
      session = OutboundLiveSession.forTesting(
        actor: const OutboundActor(id: _driver, name: 'Ravi'),
        database: db,
        clock: OutboundClock(now: () => DateTime.utc(2026, 11, 27, 4, 30)),
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            OutboundLiveScope(session: session, child: child!),
        home: const DriverHomeScreen(),
      ),
    );
    await settle(tester);
    final summary = find.byKey(const Key('driver-home-trip-summary'));
    await tester.ensureVisible(summary);
    await tester.tap(summary);
    await settle(tester);
    expect(find.byType(DriverTripSummaryScreen), findsOneWidget);
    Navigator.of(tester.element(find.byType(DriverTripSummaryScreen))).pop();
    await settle(tester);

    await tester.tap(find.text('See the stop'));
    await settle(tester);
    expect(find.byKey(const Key('driver-stops-trip-summary')), findsOneWidget);
  });

  testWidgets('Received shows the weighbridge against your count', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.runAsync(() async {
      await BootstrapDatabaseApplier(database: db).apply(
        BootstrapData.fromJson({
          'cursor': 'c-2',
          'tables': {
            'pickup_trips': {
              'upserts': [
                {
                  'id': 't-2',
                  'route_id': 'r-1',
                  'route_name': 'Route B',
                  'trip_date': _today,
                  'supervisor_id': 'u-sup',
                  'warehouse_id': 'w-1',
                  'warehouse_name': 'Sachin Warehouse',
                  'shift_id': 'sh-1',
                  'shift_name': 'Early',
                  'shift_start': '04:00',
                  'shift_end': '06:00',
                  'vehicle_kind': 'OWN',
                  'driver_id': _driver,
                  'driver_name': 'Ravi',
                  'status': 'CHECKING',
                  'handed_over_at': '2026-11-27T05:00:00.000Z',
                  'bag_count': 12,
                  'weighed_at': '2026-11-27T05:30:00.000Z',
                  'weighed_by_name': 'Mehul',
                  'gross_kg': 8940,
                  'empty_kg': 8340,
                  'net_kg': 600,
                  'bags_received': 12,
                  'driver_kg': 609,
                  'variance_kg': -9,
                  'variance_pct': -1.48,
                  'variance_flagged': false,
                  'trip_stops': <Object>[],
                },
              ],
            },
          },
        }),
      );
    });

    // Home: the delivered trip under Earlier today opens Received.
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            OutboundLiveScope(session: session, child: child!),
        home: const DriverHomeScreen(),
      ),
    );
    await settle(tester);
    final delivered = find.byKey(const Key('driver-delivered-trip-1'));
    await tester.ensureVisible(delivered);
    await tester.tap(delivered);
    await settle(tester);
    await settle(tester);

    expect(find.text('Trip 1 · received'), findsOneWidget);
    expect(find.text('Early · 4:00 am – 6:00 am'), findsOneWidget);
    expect(
      find.text(
        'Received at 11:00 am by Mehul, Warehouse Incharge. '
        'If the difference looks wrong, raise an issue.',
      ),
      findsOneWidget,
    );

    expect(find.byKey(const Key('driver-warehouse-received')), findsOneWidget);
    expect(find.text('8940 kg'), findsOneWidget);
    expect(find.text('8340 kg'), findsOneWidget);
    String value(String key) => tester
        .widgetList<Text>(
          find.descendant(
            of: find.byKey(Key(key)),
            matching: find.byType(Text),
          ),
        )
        .last
        .data!;
    expect(value('driver-compare-your-count'), '609 kg');
    expect(value('driver-compare-net'), '600 kg');
    expect(value('driver-compare-difference'), '9 kg less (1.5%)');
  });

  testWidgets('Open in Maps opens the warehouse point in Google Maps', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.runAsync(() async {
      await BootstrapDatabaseApplier(database: db).apply(
        BootstrapData.fromJson({
          'cursor': 'c-3',
          'tables': {
            'warehouses': {
              'replace': [
                {
                  'id': 'w-1',
                  'name': 'Sachin Warehouse',
                  'code': 'SCH',
                  'lat': 21.0833,
                  'lng': 72.8833,
                },
              ],
            },
            'pickup_trips': {
              'upserts': [
                {
                  'id': 't-3',
                  'route_id': 'r-1',
                  'route_name': 'Route C',
                  'trip_date': _today,
                  'supervisor_id': 'u-sup',
                  'warehouse_id': 'w-1',
                  'warehouse_name': 'Sachin Warehouse',
                  'shift_id': 'sh-1',
                  'shift_name': 'Late',
                  'shift_start': '15:00',
                  'shift_end': '18:00',
                  'vehicle_kind': 'OWN',
                  'driver_id': _driver,
                  'driver_name': 'Ravi',
                  'status': 'AT_WAREHOUSE',
                  'handed_over_at': '2026-11-27T05:00:00.000Z',
                  'bag_count': 4,
                  'trip_stops': <Object>[],
                },
              ],
            },
          },
        }),
      );
    });
    final row = await tester.runAsync(
      () => db.query('warehouses', where: "id = 'w-1'"),
    );
    expect(row!.single['lat'], 21.0833);

    final opened = <Uri>[];
    MapLauncher.launcher = (uri) async {
      opened.add(uri);
      return true;
    };
    MapLauncher.platform = () => TargetPlatform.android;
    addTearDown(() {
      MapLauncher.launcher = (_) async => false;
      MapLauncher.platform = () => TargetPlatform.android;
    });

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            OutboundLiveScope(session: session, child: child!),
        home: const DriverWarehouseHandoverScreen(tripId: 't-3'),
      ),
    );
    await settle(tester);
    expect(find.byKey(const Key('driver-warehouse-waiting')), findsOneWidget);

    final maps = find.byKey(const Key('driver-open-warehouse-map'));
    await tester.ensureVisible(maps);
    await tester.tap(maps);
    await tester.pump();
    expect(
      opened.single.toString(),
      'https://www.google.com/maps/search/?api=1&query=21.0833%2C72.8833',
    );

    // iOS goes to the Google Maps app first.
    MapLauncher.platform = () => TargetPlatform.iOS;
    expect(
      MapLauncher.uris(21.0833, 72.8833).first.toString(),
      'comgooglemaps://?q=21.0833,72.8833&center=21.0833,72.8833&zoom=16',
    );
  });

  testWidgets('no location hides Open in Maps; no phone hides Call', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Future<void> warehouse(Map<String, Object?> row) =>
        BootstrapDatabaseApplier(database: db).apply(
          BootstrapData.fromJson({
            'cursor': 'c-w-${row.hashCode}',
            'tables': {
              'warehouses': {
                'replace': [
                  {
                    'id': 'w-1',
                    'name': 'Sachin Warehouse',
                    'code': 'SCH',
                    ...row,
                  },
                ],
              },
            },
          }),
        );

    Future<void> open() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) =>
              OutboundLiveScope(session: session, child: child!),
          home: const DriverWarehouseHandoverScreen(tripId: 't-3'),
        ),
      );
      await settle(tester);
    }

    // Neither: both buttons hidden.
    await tester.runAsync(() => warehouse(const {}));
    await open();
    expect(find.byKey(const Key('driver-warehouse-waiting')), findsOneWidget);
    expect(find.byKey(const Key('driver-open-warehouse-map')), findsNothing);
    expect(find.byKey(const Key('driver-call-warehouse')), findsNothing);

    // A phone but no location: only Call warehouse.
    await tester.runAsync(
      () => warehouse(const {'in_charge_phone': '9000000003'}),
    );
    await open();
    expect(find.byKey(const Key('driver-open-warehouse-map')), findsNothing);
    expect(find.byKey(const Key('driver-call-warehouse')), findsOneWidget);

    // Both: side by side.
    await tester.runAsync(
      () => warehouse(const {
        'in_charge_phone': '9000000003',
        'lat': 21.0833,
        'lng': 72.8833,
      }),
    );
    await open();
    expect(find.byKey(const Key('driver-open-warehouse-map')), findsOneWidget);
    expect(find.byKey(const Key('driver-call-warehouse')), findsOneWidget);
  });

  testWidgets('trip stops: each locked stop opens after the one before it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Map<String, Object?> tripStop(String id, int order) => {
      ...stop(id, order, 'MIXED'),
      'trip_id': 't-9',
    };
    await tester.runAsync(
      () => BootstrapDatabaseApplier(database: db).apply(
        BootstrapData.fromJson({
          'cursor': 'c-t9',
          'tables': {
            'pickup_trips': {
              'upserts': [
                {
                  'id': 't-9',
                  'route_id': 'r-9',
                  'route_name': 'Route Nine',
                  'trip_date': _today,
                  'supervisor_id': 'u-sup',
                  'warehouse_id': 'w-1',
                  'warehouse_name': 'Sachin Warehouse',
                  'shift_id': 'sh-9',
                  'shift_name': 'Evening',
                  'shift_start': '15:00',
                  'shift_end': '18:00',
                  'vehicle_kind': 'OWN',
                  'vehicle_plate': 'GJ05AB9999',
                  'driver_id': _driver,
                  'driver_name': 'Ravi',
                  'status': 'ON_ROUTE',
                  'trip_stops': [
                    tripStop('n-2', 2),
                    tripStop('n-3', 3),
                    tripStop('n-5', 5),
                  ],
                },
              ],
            },
          },
        }),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            OutboundLiveScope(session: session, child: child!),
        home: const DriverStopsScreen(tripId: 't-9'),
      ),
    );
    await settle(tester);

    expect(find.text('Route Nine'), findsOneWidget);
    expect(find.byKey(const Key('driver-enter-collection')), findsOneWidget);
    // Stop 3 waits for stop 2, stop 5 for stop 3; never the design's 6.
    expect(find.text('Opens after stop 2'), findsOneWidget);
    expect(find.text('Opens after stop 3'), findsOneWidget);
    expect(find.textContaining('stop 6'), findsNothing);
    expect(find.textContaining('Unlocks when stop 2 is done'), findsOneWidget);
    expect(find.textContaining('Unlocks when stop 3 is done'), findsOneWidget);
  });
}
