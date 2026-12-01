import 'dart:convert';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/core/utils/driver_connectivity.dart';
import 'package:pickup_supervisor/features/driver/model/driver_pickup_stop.dart';
import 'package:pickup_supervisor/features/driver/service/driver_stop_location.dart';
import 'package:pickup_supervisor/features/driver/view/driver_collected_stop_detail_screen.dart';
import 'package:pickup_supervisor/features/driver/view/driver_stop_detail_screen.dart';
import 'package:pickup_supervisor/features/driver/view/driver_stops_screen.dart';
import 'package:pickup_supervisor/features/driver/view/driver_trip_summary_screen.dart';
import 'package:pickup_supervisor/features/profile/view/driver_profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _driver = 'u-drv';
const _today = '2026-11-27';

/// Driver screens that used to show the design's sample data, now on a real
/// SQLite database: trip stops, trip summary, collection record and
/// correction, Gate team will enter, and the profile.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;
  late OutboundLiveSession session;

  Map<String, Object?> stop(
    String id,
    int order,
    String status, [
    Map<String, Object?> extra = const {},
  ]) => {
    'id': id,
    'trip_id': 't-1',
    'stop_order': order,
    'source_id': 's-$id',
    'status': status,
    'due_date': _today,
    'source_name': 'Shop $id',
    'source_address': 'Ring Road, Surat',
    'contact_name': 'Rakesh',
    'contact_phone': '9000000009',
    'material_mode': 'SORTED',
    'item_ids': <String>[],
    ...extra,
  };

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    DriverConnectivity.isOnline = () async => true;
    DriverConnectivity.changes = () => const Stream<void>.empty();
    DriverStopLocation.position = () async => null;
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'driver_live_screens_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
    await BootstrapDatabaseApplier(database: db).apply(
      BootstrapData.fromJson({
        'cursor': 'c-1',
        'me': {
          'user': {'id': _driver, 'name': 'Ravi Kumar', 'phone': '9000000001'},
          'roles': [
            {'key': 'DRIVER', 'name': 'Driver', 'modules': <Object>[]},
          ],
          'centers': <Object>[],
          'warehouses': [
            {'id': 'w-1', 'isPrimary': true},
          ],
          'supervisor': {'name': 'Sunil Patel', 'phone': '9000000002'},
          'outbound': {'gpsRadiusM': 100, 'driverCode': 'SUR-DRV-0042'},
        },
        'tables': {
          'warehouses': {
            'replace': [
              {
                'id': 'w-1',
                'name': 'Udhna Warehouse',
                'code': 'UDH',
                'address': 'Plot 4, Udhna',
              },
            ],
          },
          'pickup_trips': {
            'upserts': [
              {
                'id': 't-1',
                'route_id': 'r-1',
                'route_name': 'Route A',
                'trip_date': _today,
                'supervisor_id': 'u-sup',
                'warehouse_id': 'w-1',
                'warehouse_name': 'Udhna Warehouse',
                'shift_id': 'sh-1',
                'shift_name': 'Morning',
                'shift_start': '06:00',
                'shift_end': '14:00',
                'vehicle_kind': 'OWN',
                'vehicle_plate': 'GJ05AB1234',
                'driver_id': _driver,
                'driver_name': 'Ravi Kumar',
                'status': 'ON_ROUTE',
                'trip_stops': [
                  stop('c-1', 1, 'COLLECTED', {
                    'entry_id': 'e-1',
                    'outcome': 'COLLECTED',
                    'entry_lines': [
                      {
                        'item_id': 'i-1',
                        'item_name': 'PET Bottles',
                        'quantity': 50,
                        'unit': 'KG',
                      },
                      {
                        'item_id': 'i-2',
                        'item_name': 'Cartons',
                        'quantity': 12,
                        'unit': 'PCS',
                      },
                    ],
                    'recorded_at': '2026-11-27T04:00:00.000Z',
                  }),
                  stop('z-1', 2, 'NOT_COLLECTED', {
                    'outcome': 'ZERO_KG',
                    'zero_kg_reason': 'CLOSED',
                  }),
                  stop('x-1', 3, 'SOURCE_CANCELLED', {
                    'outcome': 'SOURCE_CANCELLED',
                    'source_cancel_reason': 'HOLIDAY',
                  }),
                  stop('p-1', 4, 'PLANNED'),
                ],
              },
            ],
          },
        },
      }),
    );
    session = OutboundLiveSession.forTesting(
      actor: const OutboundActor(id: _driver, name: 'Ravi Kumar'),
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
    for (var i = 0; i < 14; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> open(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(375, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox());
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

  testWidgets('trip stops: kg from the item lines, the real reasons', (
    tester,
  ) async {
    await open(tester, const DriverStopsScreen(tripId: 't-1'));
    // A Sorted stop has no total_kg: its kg lines add up (pieces don't).
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('driver-done-stop-c-1')),
        matching: find.text('50 kg'),
      ),
      findsOneWidget,
    );
    expect(find.text('Closed'), findsOneWidget);
    expect(find.text('Holiday'), findsOneWidget);
    expect(find.text('Nothing to collect'), findsNothing);
  });

  testWidgets('trip summary: counts, not collected and warehouse are live', (
    tester,
  ) async {
    await open(tester, const DriverTripSummaryScreen(tripId: 't-1'));
    expect(find.text('Not collected (2)'), findsOneWidget);
    expect(find.text('Shop z-1'), findsOneWidget);
    expect(find.text('Shop x-1'), findsOneWidget);
    expect(find.text('City Bakery'), findsNothing);
    expect(find.text('Udhna Warehouse'), findsWidgets);
    expect(find.text('Plot 4, Udhna'), findsOneWidget);
    expect(find.text('Magdalla Warehouse'), findsNothing);
  });

  testWidgets('collection record: ask to correct sends the right figures', (
    tester,
  ) async {
    await open(tester, const DriverCollectedStopDetailScreen(stopId: 'c-1'));
    expect(find.text('Stop 1 · collection'), findsOneWidget);
    expect(find.text('Stop 2 · collection'), findsNothing);

    await tap(tester, find.byKey(const Key('driver-ask-correction')));
    expect(
      find.textContaining(
        'What is wrong? Shop c-1 · stop 1',
        findRichText: true,
      ),
      findsOneWidget,
    );
    Finder field(int i) => find.descendant(
      of: find.byKey(ValueKey('driver-correction-value-$i')),
      matching: find.byType(TextField),
    );
    expect(tester.widget<TextField>(field(0)).controller!.text, '50');
    expect(tester.widget<TextField>(field(1)).controller!.text, '12');

    await tester.enterText(field(0), '60');
    await tester.enterText(
      find.byKey(const Key('driver-correction-note')),
      'The scale photo shows 60 kg',
    );
    // Sending goes through session.change: the outbox starts and the
    // screens (the home card's sync status) reload.
    final ticks = session.changes.value;
    await tap(tester, find.byKey(const Key('driver-send-correction')));
    expect(session.changes.value, greaterThan(ticks));

    expect(
      find.text('Shop c-1 · Weight · PET Bottles 50 kg → 60 kg'),
      findsOneWidget,
    );
    expect(
      find.text('Sunil Patel checks it against your photos'),
      findsOneWidget,
    );

    final outbox = await tester.runAsync(
      () => db.query('outbox', where: "kind = 'outbound_request'"),
    );
    final body = jsonDecode(outbox!.single['body']! as String) as Map;
    expect(body['kind'], 'ENTRY_CORRECTION');
    expect(body['entryId'], 'e-1');
    expect(body['correction'], {
      'lines': [
        {'itemId': 'i-1', 'quantity': 60.0},
        {'itemId': 'i-2', 'quantity': 12.0},
      ],
    });

    // Only one correction waits per stop.
    await open(tester, const DriverCollectedStopDetailScreen(stopId: 'c-1'));
    expect(find.text('Correction requested'), findsWidgets);
  });

  testWidgets('Gate team will enter saves the stop for the gate', (
    tester,
  ) async {
    await open(
      tester,
      const DriverStopDetailScreen(
        pickupType: DriverPickupType.sorted,
        stopId: 'p-1',
        tripId: 't-1',
      ),
    );
    expect(find.text('Pending'), findsOneWidget);
    await tap(tester, find.byKey(const Key('driver-gate-team-will-enter')));
    expect(find.text('Shop p-1 · Stop 4 of 4'), findsOneWidget);
    await tap(tester, find.byKey(const Key('driver-mark-gate-team')));

    final rows = await tester.runAsync(() async {
      final stop = await db.query('trip_stops', where: "id = 'p-1'");
      final outbox = await db.query('outbox', where: "kind = 'entry'");
      return (stop.single, outbox);
    });
    final (saved, outbox) = rows!;
    expect(saved['status'], 'AT_GATE');
    final body = jsonDecode(outbox.last['body']! as String) as Map;
    expect(body['outcome'], 'GATE');
    expect(body['duePickupId'], 'p-1');
    // The stop detail now shows its real state.
    expect(find.text('Gate team will enter'), findsWidgets);
  });

  testWidgets('profile shows the signed-in driver', (tester) async {
    await open(tester, const DriverProfileScreen());
    expect(find.text('Ravi Kumar'), findsOneWidget);
    expect(find.text('9000000001'), findsOneWidget);
    expect(find.text('Udhna Warehouse'), findsOneWidget);
    expect(find.text('SUR-DRV-0042'), findsOneWidget);
    expect(find.text('Driver'), findsWidgets);
    expect(find.text('Ramesh Kumar'), findsNothing);
    expect(find.text('R'), findsOneWidget);
  });
}
