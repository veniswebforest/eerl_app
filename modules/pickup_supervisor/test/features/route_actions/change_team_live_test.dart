import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/outbound/data/free_staff_service.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/route_actions/view/change_team_screen.dart';
import 'package:pickup_supervisor/features/route_detail/view/route_detail_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _me = 'u-sup';
const _today = '2026-11-27';

/// Answers without the network: null is "offline".
class _FreeStaff extends FreeStaffService {
  _FreeStaff(this.answer) : super(accessToken: () async => null);

  final FreeStaff? answer;

  @override
  Future<FreeStaff?> fetch(String tripId) async => answer;
}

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

  tearDown(() => FreeStaffService.testInstance = null);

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
    String start, {
    String shift = 'sh-1',
    String end = '14:00',
  }) => {
    'id': id,
    'route_id': 'r-$id',
    'route_name': route,
    'trip_date': _today,
    'supervisor_id': _me,
    'warehouse_id': 'w-1',
    'warehouse_name': 'Sachin',
    'shift_id': shift,
    'shift_name': 'Morning',
    'shift_start': start,
    'shift_end': end,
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

  testWidgets('live team: busy warns, free until, and the trip status', (
    tester,
  ) async {
    FreeStaffService.testInstance = _FreeStaff(null);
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
            'pickup_routes': {
              'upserts': [
                {
                  'id': 'r-t-1',
                  'name': 'Route A',
                  'supervisor_id': _me,
                  'warehouse_id': 'w-1',
                  'shift_id': 'sh-1',
                  'vehicle_kind': 'OWN',
                  'vehicle_id': 'v-1234',
                  'driver_id': 'u-d1',
                  'labour_id': 'l-1',
                  'is_active': true,
                  'pickup_route_stops': [
                    {'id': 'rs-1', 'source_id': 's-t-1', 'stop_order': 1},
                  ],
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
                trip(
                  't-1',
                  'Route A',
                  'GJ05AB1234',
                  'u-d1',
                  'Ravi Kumar',
                  'l-1',
                  'Mohan',
                  '06:00',
                ),
                // A later shift the same day: its driver is free until then.
                trip(
                  't-3',
                  'Vesu Evening',
                  'GJ05EF9999',
                  'u-d3',
                  'Mahesh Shah',
                  'l-3',
                  'Rohan',
                  '15:00',
                  shift: 'sh-2',
                  end: '19:00',
                ),
                // Another trip, same day and shift: its team is busy.
                trip(
                  't-2',
                  'Route B',
                  'GJ05CD5678',
                  'u-d2',
                  'Suresh Patel',
                  'l-2',
                  'Sohan',
                  '06:00',
                ),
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
        home: const RouteDetailScreen(tripId: 't-1'),
      ),
    );
    await settle(tester);
    expect(find.byKey(const Key('route-detail-changed')), findsNothing);
    await tester.tap(find.byKey(const Key('route-detail-more')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('route-action-change-team')));
    await settle(tester);

    // The route's own team, and the trip's (not changed yet).
    expect(find.text('Ravi Kumar (••• 1111)'), findsWidgets);
    expect(find.text('Mohan (••• 2222)'), findsWidgets);
    expect(find.text('No change'), findsNWidgets(2));
    expect(find.text('Absent'), findsOneWidget); // the reason chip only

    // Drivers: free ones (one until a later trip), then the busy one.
    await tester.tap(find.byKey(const Key('change-team-driver')));
    await settle(tester);
    expect(find.text('Free on Fri 27 Nov, 6 am – 2 pm'), findsOneWidget);
    expect(find.text('Vesu Evening, 3–7 pm: free until then'), findsOneWidget);
    expect(find.text('Busy at this time'), findsOneWidget);
    expect(find.text('Busy: Route B, 6 am – 2 pm'), findsOneWidget);
    expect(
      find.text(
        'You can still choose a busy driver. The app warns you about the clash.',
      ),
      findsOneWidget,
    );

    // A busy driver can be chosen: the screen warns about the clash.
    await tester.tap(find.text('Suresh Patel (••• 1111)'));
    await settle(tester);
    expect(find.byKey(const Key('driver-sheet')), findsNothing);
    expect(find.byKey(const Key('change-team-clash')), findsOneWidget);
    expect(find.text('Replaces Ravi Kumar (absent)'), findsOneWidget);
    expect(find.text('Absent'), findsNWidgets(2)); // tag and chip

    // Back to a free one: no warning.
    await tester.tap(find.byKey(const Key('change-team-driver')));
    await settle(tester);
    await tester.tap(find.text('Mahesh Shah (••• 1111)'));
    await settle(tester);
    expect(find.byKey(const Key('change-team-clash')), findsNothing);

    // No vehicle field on this screen.
    expect(find.text('Vehicle for this trip'), findsNothing);

    await tester.tap(find.byKey(const Key('change-team-reason-breakdown')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('change-team-save')));
    await tester.tap(find.byKey(const Key('change-team-save')));
    // The save is a real database write: wait for the screen to close, as a
    // busy computer can take longer than one settle.
    for (var i = 0; i < 40; i++) {
      await settle(tester);
      if (find.byType(ChangeTeamScreen).evaluate().isEmpty) break;
    }
    expect(find.byType(ChangeTeamScreen), findsNothing);
    final saved = await tester.runAsync(
      () => db.query('pickup_trips', where: "id = 't-1'"),
    );
    expect(saved!.single['vehicle_plate'], 'GJ05AB1234');
    expect(saved.single['driver_id'], 'u-d3');
    expect(saved.single['change_reason'], 'BREAKDOWN');

    expect(find.text('Saved for this trip!'), findsOneWidget);
    // The trip details show the new status, with the reason.
    for (var i = 0; i < 6; i++) {
      await settle(tester);
    }
    expect(find.byKey(const Key('route-detail-changed')), findsOneWidget);
    expect(
      find.text(
        'Driver: Mahesh Shah for Ravi Kumar\n'
        'Reason: Breakdown',
      ),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
  });

  testWidgets('online: someone on another supervisor\'s trip is busy too', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<void> open(FreeStaff free) async {
      FreeStaffService.testInstance = _FreeStaff(free);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) =>
              OutboundLiveScope(session: session, child: child!),
          home: const ChangeTeamScreen(routeName: 'Route A', tripId: 't-1'),
        ),
      );
      await settle(tester);
    }

    // The server leaves Rohan out: this phone holds no such trip.
    await open(
      const FreeStaff(driverIds: {'u-d1', 'u-d3'}, labourIds: {'l-1'}),
    );
    await tester.tap(find.byKey(const Key('change-team-labour')));
    await settle(tester);
    expect(find.text('Busy: on another trip at this time'), findsOneWidget);
    expect(find.text('Busy: Route B, 6 am – 2 pm'), findsOneWidget);
    await tester.tap(find.text('Rohan (••• 2222)'));
    await settle(tester);
    expect(
      find.text('Clash: Rohan is also on another trip at this time.'),
      findsOneWidget,
    );

    // A list naming nobody we know greys no one.
    await open(const FreeStaff(labourIds: {'someone-else'}));
    await tester.tap(find.byKey(const Key('change-team-labour')));
    await settle(tester);
    expect(find.text('Busy: on another trip at this time'), findsNothing);
  });
}
