import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/collection_report/data/collection_report_live_data.dart';
import 'package:pickup_supervisor/features/collection_report/model/collection_report_models.dart';
import 'package:pickup_supervisor/features/collection_report/view/collection_report_screen.dart';
import 'package:pickup_supervisor/features/collection_report/view/stops_to_look_at_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _me = 'u-sup';
const _today = '2026-11-27'; // a Friday: the week is Mon 23 – Fri 27
const _yesterday = '2026-11-26';

/// The Collection Report worked out from SQLite (trip_stops and
/// due_pickups) instead of the design's sample figures.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;
  late OutboundLiveSession session;

  Map<String, Object?> stop(
    String id,
    String tripId,
    int order,
    String sourceId,
    String status,
    String due, [
    Map<String, Object?> extra = const {},
  ]) => {
    'id': id,
    'trip_id': tripId,
    'stop_order': order,
    'source_id': sourceId,
    'status': status,
    'due_date': due,
    'source_name': 'Shop $id',
    'material_mode': 'SORTED',
    'item_ids': <String>[],
    ...extra,
  };

  Map<String, Object?> trip(
    String id,
    String route,
    String date,
    String status,
    List<Map<String, Object?>> stops, {
    bool contract = false,
  }) => {
    'id': id,
    'route_id': 'r-$id',
    'route_name': route,
    'trip_date': date,
    'supervisor_id': _me,
    'warehouse_id': 'w-1',
    'warehouse_name': 'Udhna Warehouse',
    'shift_id': 'sh-1',
    'shift_name': 'Morning',
    'shift_start': '08:00',
    'shift_end': '12:00',
    'vehicle_kind': contract ? 'CONTRACT' : 'OWN',
    if (contract) 'rented_vehicle_number': 'GJ05EE1002',
    if (!contract) 'vehicle_plate': 'GJ05AB1234',
    'driver_id': 'u-drv',
    'driver_name': 'Ravi',
    'status': status,
    'trip_stops': stops,
  };

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'collection_report_live.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
    await BootstrapDatabaseApplier(database: db).apply(
      BootstrapData.fromJson({
        'cursor': 'c-1',
        'tables': {
          'outbound_sources': {
            'upserts': [
              {
                'id': 's-1',
                'status': 'ACTIVE',
                'name': 'Daily Point',
                'pickup_category': 'DAILY',
                'pickup_supervisor_id': _me,
              },
              {
                'id': 's-2',
                'status': 'ACTIVE',
                'name': 'Weekly Point',
                'pickup_category': 'WEEKLY',
                'pickup_supervisor_id': _me,
              },
            ],
          },
          'pickup_trips': {
            'upserts': [
              trip('t-1', 'Route A', _today, 'ON_ROUTE', [
                stop('a-1', 't-1', 1, 's-1', 'COLLECTED', _today, {
                  'entry_lines': [
                    {'item_id': 'i-1', 'quantity': 50, 'unit': 'KG'},
                    {'item_id': 'i-2', 'quantity': 10, 'unit': 'PCS'},
                  ],
                }),
                stop('a-2', 't-1', 2, 's-1', 'NOT_COLLECTED', _today, {
                  'zero_kg_reason': 'NO_MATERIAL',
                }),
                stop('a-3', 't-1', 3, 's-2', 'SOURCE_CANCELLED', _today, {
                  'source_cancel_reason': 'CLOSED',
                  'recorded_by_name': 'Ravi',
                }),
              ]),
              trip('t-2', 'Route B', _yesterday, 'APPROVED', [
                stop('b-1', 't-2', 1, 's-2', 'COLLECTED', _yesterday, {
                  'material_mode': 'MIXED',
                  'total_kg': 120,
                }),
                // Never recorded on a trip that reached the warehouse.
                stop('b-2', 't-2', 2, 's-1', 'PLANNED', _yesterday),
              ], contract: true),
            ],
          },
          'due_pickups': {
            'upserts': [
              // Due on no trip, and the day is over: Missed, no route.
              {
                'id': 'd-1',
                'source_id': 's-1',
                'origin': 'SCHEDULE',
                'status': 'DUE',
                'scheduled_for': '2026-11-25',
                'slot_index': 0,
                'due_date': '2026-11-25',
                'pickup_supervisor_id': _me,
                'source_name': 'Shop d-1',
              },
              // Skipped visits are not counted.
              {
                'id': 'd-2',
                'source_id': 's-1',
                'origin': 'SCHEDULE',
                'status': 'SKIPPED',
                'scheduled_for': _today,
                'slot_index': 0,
                'due_date': _today,
                'pickup_supervisor_id': _me,
                'source_name': 'Shop d-2',
              },
            ],
          },
        },
      }),
    );
    session = OutboundLiveSession.forTesting(
      actor: const OutboundActor(id: _me, name: 'Kiran Patel'),
      database: db,
      clock: OutboundClock(now: () => DateTime.utc(2026, 11, 27, 6)),
    );
  });

  tearDownAll(() async {
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  test('the week worked out from SQLite', () async {
    final range = reportRange(ReportPeriod.week, reportToday(session));
    expect(range.start, DateTime(2026, 11, 23));
    final data = await CollectionReportLive.load(session, range);

    expect(data.kg, 170);
    expect(data.pcs, 10);
    expect(data.due, 6);
    expect(data.collected, 2);
    expect(data.zeroKg, 1);
    expect(data.missed, 2);
    expect(data.cancelled, 1);
    expect(data.trips, 2);

    // Heaviest route first.
    expect(data.routes.map((r) => (r.name, r.vehicle, r.done, r.total, r.kg)), [
      ('Route B', RouteVehicle.contract, 1, 2, 120),
      ('Route A', RouteVehicle.own, 1, 3, 50),
    ]);
    expect(data.categories.map((c) => (c.category, c.stops, c.kg)), [
      (PickupCategory.daily, 4, 50),
      (PickupCategory.weekly, 2, 120),
    ]);

    final missed = data.lookAtStops![LookAtOutcome.missed]!;
    expect(missed.map((s) => (s.name, s.reason)), [
      ('Shop b-2', LookAtReason.notRecorded),
      ('Shop d-1', LookAtReason.noRoute),
    ]);
    expect(missed.first.detail, LookAtDetail.contractVehicle);
    expect(missed.first.detailValue, 'GJ05EE1002');
    final cancelled = data.lookAtStops![LookAtOutcome.cancelledBySource]!;
    expect(cancelled.single.detail, LookAtDetail.calledOffAtStop);
    expect(cancelled.single.reason, LookAtReason.closedToday);
    final zero = data.lookAtStops![LookAtOutcome.zeroKg]!;
    expect(zero.single.reason, LookAtReason.noMaterialToday);
    expect(data.madeBy, 'Kiran Patel');

    // Today only.
    final today = await CollectionReportLive.load(
      session,
      reportRange(ReportPeriod.today, reportToday(session)),
    );
    expect(today.kg, 50);
    expect(today.due, 3);
    expect(today.missed, 0);
  });

  testWidgets('the report screen and Stops to look at show live data', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<void> settle() async {
      for (var i = 0; i < 40; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 15)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            OutboundLiveScope(session: session, child: child!),
        home: const CollectionReportScreen(),
      ),
    );
    await settle();

    expect(find.text('Route B'), findsOneWidget);
    expect(find.text('Route A'), findsOneWidget);
    // The design's sample routes are gone.
    expect(find.text('Adajan Morning'), findsNothing);
    expect(find.text('Punagam FullDay'), findsNothing);

    // Missed opens the two missed stops; one opens its stop detail.
    final data = await tester.runAsync(
      () => CollectionReportLive.load(
        session,
        reportRange(ReportPeriod.week, reportToday(session)),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            OutboundLiveScope(session: session, child: child!),
        home: StopsToLookAtScreen(data: data!),
      ),
    );
    await settle();
    expect(find.text('Shop b-2'), findsOneWidget);
    expect(find.text('Shop d-1'), findsOneWidget);
    expect(find.text('Sunrise School'), findsNothing);

    await tester.tap(find.byKey(const Key('look-at-stop-0')));
    await settle();
    expect(find.byKey(const Key('stop-detail-screen')), findsOneWidget);
    expect(find.text('Shop b-2 · Sorted'), findsOneWidget);
    // The missed card names the trip's real warehouse, not a sample.
    expect(find.textContaining('Udhna Warehouse'), findsOneWidget);
  });
}
