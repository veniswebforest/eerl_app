import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/route_actions/view/change_team_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _me = 'u-sup';
const _today = '2026-11-27';

/// Change for this trip, from SQLite: the trip's own team and van are shown;
/// the driver and labour lists hold everyone of the warehouse, those on
/// another trip of that day and shift greyed and not selectable.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;
  late OutboundLiveSession session;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'change_team_live_test.db');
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

  String trip_(String plate) => plate.substring(plate.length - 4);

  Map<String, Object?> trip(
    String id,
    String route,
    String plate,
    String driver,
    String driverName,
    String labour,
    String labourName,
    String start,
  ) => {
    'id': id,
    'route_id': 'r-$id',
    'route_name': route,
    'trip_date': _today,
    'supervisor_id': _me,
    'warehouse_id': 'w-1',
    'warehouse_name': 'Sachin',
    'shift_id': 'sh-1',
    'shift_name': 'Morning',
    'shift_start': start,
    'shift_end': '14:00',
    'vehicle_kind': 'OWN',
    'vehicle_id': 'v-${trip_(plate)}',
    'vehicle_plate': plate,
    'driver_id': driver,
    'driver_name': driverName,
    'driver_phone': '90000${driver.substring(driver.length - 1)}1111',
    'labour_id': labour,
    'labour_name': labourName,
    'labour_phone': '80000${labour.substring(labour.length - 1)}2222',
    'status': 'PLANNED',
    'trip_stops': [
      {
        'id': 'p-$id',
        'trip_id': id,
        'stop_order': 1,
        'source_id': 's-$id',
        'status': 'PLANNED',
        'due_date': _today,
        'source_name': 'Shop $id',
        'material_mode': 'MIXED',
      },
    ],
  };

  testWidgets('shows the trip team and greys out the busy people', (
    tester,
  ) async {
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
            'outbound_vehicles': {
              'replace': [
                for (final plate in ['GJ05AB1234', 'GJ05CD5678', 'GJ05EF9999'])
                  {
                    'id': 'v-${trip_(plate)}',
                    'warehouse_id': 'w-1',
                    'plate_number': plate,
                    'type_name': 'Tempo',
                    'capacity_kg': 1500,
                    'is_active': true,
                  },
              ],
            },
            'warehouse_drivers': {
              'replace': [
                for (final (id, name) in [
                  ('u-d1', 'Ravi Kumar'),
                  ('u-d2', 'Suresh Patel'),
                  ('u-d3', 'Mahesh Shah'),
                ])
                  {
                    'user_id': id,
                    'warehouse_id': 'w-1',
                    'name': name,
                    'phone': '90000${id.substring(id.length - 1)}1111',
                    'is_active': true,
                  },
              ],
            },
            'warehouse_labour': {
              'replace': [
                for (final (id, name) in [
                  ('l-1', 'Mohan'),
                  ('l-2', 'Sohan'),
                  ('l-3', 'Rohan'),
                ])
                  {
                    'id': id,
                    'warehouse_id': 'w-1',
                    'name': name,
                    'phone': '80000${id.substring(id.length - 1)}2222',
                    'is_active': true,
                  },
              ],
            },
            'due_pickups': {
              'upserts': [
                for (final id in ['t-1', 't-2'])
                  {
                    'id': 'p-$id',
                    'source_id': 's-$id',
                    'origin': 'SCHEDULE',
                    'status': 'PLANNED',
                    'scheduled_for': _today,
                    'slot_index': 0,
                    'due_date': _today,
                    'pickup_supervisor_id': _me,
                    'source_name': 'Shop $id',
                    'trip_id': id,
                    'stop_order': 1,
                  },
              ],
            },
            'pickup_trips': {
              'upserts': [
                trip('t-1', 'Route A', 'GJ05AB1234', 'u-d1', 'Ravi Kumar',
                    'l-1', 'Mohan', '06:00'),
                // Another trip, same day and shift: its team is busy.
                trip('t-2', 'Route B', 'GJ05CD5678', 'u-d2', 'Suresh Patel',
                    'l-2', 'Sohan', '06:00'),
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
        home: const ChangeTeamScreen(
          routeName: 'Route A',
          tripDate: 'Fri 27 Nov',
          tripId: 't-1',
        ),
      ),
    );
    await settle(tester);

    // The trip's own allocation.
    expect(find.text('Ravi Kumar (••• 1111)'), findsWidgets);
    expect(find.text('Mohan (••• 2222)'), findsWidgets);
    expect(find.text('GJ05AB1234'), findsWidgets);

    // Drivers: the busy one is listed, greyed, and cannot be picked.
    await tester.tap(find.byKey(const Key('change-team-driver')));
    await settle(tester);
    expect(find.text('Busy at this time'), findsOneWidget);
    expect(find.text('Busy: Route B, 6:00 am'), findsOneWidget);
    expect(find.byKey(const Key('team-person-1111')), findsWidgets);
    await tester.tap(find.text('Suresh Patel (••• 1111)'));
    await settle(tester);
    expect(find.byKey(const Key('driver-sheet')), findsOneWidget);
    await tester.tap(find.text('Mahesh Shah (••• 1111)'));
    await settle(tester);
    expect(find.byKey(const Key('driver-sheet')), findsNothing);
    expect(find.textContaining('Mahesh Shah'), findsOneWidget);

    // Vans: the busy one is greyed; a free one can replace the trip's van.
    await tester.tap(find.byKey(const Key('change-team-van')));
    await settle(tester);
    expect(find.text('Busy: Route B, 6:00 am'), findsOneWidget);
    await tester.tap(find.byKey(const Key('team-person-GJ05CD5678')));
    await settle(tester);
    expect(find.byKey(const Key('van-sheet')), findsOneWidget);
    await tester.tap(find.byKey(const Key('team-person-GJ05EF9999')));
    await settle(tester);
    expect(find.byKey(const Key('van-sheet')), findsNothing);

    // A van change asks a reason; Breakdown is one of them.
    await tester.tap(find.byKey(const Key('change-team-reason-breakdown')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('change-team-save')));
    await tester.tap(find.byKey(const Key('change-team-save')));
    await settle(tester);
    expect(find.text('Give the reason for the change.'), findsNothing);
    expect(find.byType(ChangeTeamScreen), findsNothing);
    final saved = await tester.runAsync(
      () => db.query('pickup_trips', where: "id = 't-1'"),
    );
    expect(saved!.single['vehicle_plate'], 'GJ05EF9999');
    expect(saved.single['driver_id'], 'u-d3');
    expect(saved.single['change_reason'], 'BREAKDOWN');
  });
}
