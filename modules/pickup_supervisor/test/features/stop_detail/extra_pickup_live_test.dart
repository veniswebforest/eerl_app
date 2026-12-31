import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/collection_report/widgets/collection_report_text.dart';
import 'package:pickup_supervisor/features/route_actions/view/move_stops_screen.dart';
import 'package:pickup_supervisor/features/route_detail/data/route_detail_live_data.dart';
import 'package:pickup_supervisor/features/route_detail/model/route_detail_models.dart';
import 'package:pickup_supervisor/features/route_detail/view/route_detail_screen.dart';
import 'package:pickup_supervisor/features/stop_detail/view/extra_pickup_screen.dart';
import 'package:pickup_supervisor/features/stop_detail/view/stop_detail_screen.dart';
import 'package:pickup_supervisor/features/stop_detail/widgets/pickup_time_fields.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations_en.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _me = 'u-sup';
const _today = '2026-11-27';
const _yesterday = '2026-11-26';

/// One pickup point twice on a trip: its scheduled pickup and an extra one.
/// Also the Add an Extra Pickup form and the Missed texts, from SQLite.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  final DriverLocalizations en = DriverLocalizationsEn();
  late String path;
  late OutboundLiveSession session;

  Map<String, Object?> pickup(
    String id,
    String trip,
    String day,
    int order, {
    bool extra = false,
  }) => {
    'id': id,
    'source_id': 's-1',
    'origin': extra ? 'EXTRA' : 'SCHEDULE',
    'status': 'PLANNED',
    'scheduled_for': day,
    'slot_index': 0,
    'due_date': day,
    'pickup_supervisor_id': _me,
    'source_name': 'Lotus Stores',
    'trip_id': trip,
    'stop_order': order,
  };

  Map<String, Object?> trip(
    String id,
    String day,
    String driver,
    List<String> stops, {
    String status = 'PLANNED',
    String? handedOverAt,
  }) => {
    'id': id,
    'route_id': 'r-$id',
    'route_name': 'Route $id',
    'trip_date': day,
    'supervisor_id': _me,
    'warehouse_id': 'w-1',
    'warehouse_name': 'Sachin',
    'shift_id': 'sh-1',
    'shift_name': 'Morning',
    'shift_start': '06:00',
    'shift_end': '14:00',
    'vehicle_kind': 'OWN',
    'vehicle_id': 'v-$id',
    'vehicle_plate': 'GJ05AB1234',
    'driver_id': driver,
    'driver_name': 'Ravi Kumar',
    'driver_phone': '9000011111',
    'status': status,
    'handed_over_at': handedOverAt,
    'trip_stops': [
      for (final (i, stop) in stops.indexed)
        {
          'id': stop,
          'trip_id': id,
          'stop_order': i + 1,
          'source_id': 's-1',
          'status': 'PLANNED',
          'due_date': day,
          'source_name': 'Lotus Stores',
          'source_address': 'Adajan, Surat',
          'material_mode': 'MIXED',
          // p-1 is the schedule's own pickup; an extra one has any time.
          if (stop == 'p-1') ...{
            'window_start': '12:00',
            'window_end': '16:00',
          },
        },
    ],
  };

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  Future<void> seed(
    WidgetTester tester, {
    required bool otherTrip,
    List<Map<String, Object?>> pastTrips = const [],
  }) async {
    await tester.runAsync(() async {
      path = p.join(await getDatabasesPath(), 'extra_pickup_live_test.db');
      AppDatabase.setDatabasePathForTesting(path);
      await deleteDatabase(path);
      await BootstrapDatabaseApplier(database: db).apply(
        BootstrapData.fromJson({
          'cursor': 'c-1',
          'tables': {
            'warehouses': {
              'replace': [
                {'id': 'w-1', 'name': 'Sachin', 'code': 'SCH'},
              ],
            },
            'outbound_sources': {
              'upserts': [
                {
                  'id': 's-1',
                  'number': 'SRC-1',
                  'name': 'Lotus Stores',
                  'address': 'Adajan, Surat',
                  'status': 'ACTIVE',
                  'pickup_category': 'DAILY',
                  'material_mode': 'MIXED',
                  'warehouse_id': 'w-1',
                  'pickup_supervisor_id': _me,
                  'pickup_schedules': [
                    {
                      'id': 'sch-1',
                      'source_id': 's-1',
                      'effective_from': '2026-01-01',
                      'pattern': 'DAILY',
                      'weekdays': <int>[],
                      'except_weekdays': <int>[],
                      'month_days': <int>[],
                      'nth_weekdays': <Object?>[],
                      'slots': [
                        {'start': '12:00', 'end': '16:00'},
                      ],
                      'starts_on': '2026-01-01',
                      'holiday_rule': 'SKIP',
                      'allows_extra': true,
                      'summary': 'Every day, 12:00–16:00',
                    },
                  ],
                },
              ],
            },
            'due_pickups': {
              'upserts': [
                pickup('p-1', 't-1', _today, 1),
                pickup('p-2', 't-1', _today, 2, extra: true),
                if (otherTrip) pickup('p-3', 't-2', _today, 1),
              ],
            },
            'pickup_trips': {
              'upserts': [
                trip('t-1', _today, 'u-d1', ['p-1', 'p-2']),
                if (otherTrip) trip('t-2', _today, 'u-d2', ['p-3']),
                ...pastTrips,
              ],
            },
          },
        }),
      );
      session = OutboundLiveSession.forTesting(
        actor: const OutboundActor(id: _me, name: 'Kiran Patel'),
        database: db,
        clock: OutboundClock(now: () => DateTime.utc(2026, 11, 27, 4)),
      );
    });
    addTearDown(
      () => tester.runAsync(() async {
        await db.closeForTesting();
        AppDatabase.setDatabasePathForTesting(null);
        await deleteDatabase(path);
      }),
    );
  }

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

  Future<void> show(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: DriverLocalizations.localizationsDelegates,
        builder: (context, child) =>
            OutboundLiveScope(session: session, child: child!),
        home: screen,
      ),
    );
    await settle(tester);
  }

  Future<void> openMoveStops(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('route-detail-more')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('route-action-move-stops')));
    await settle(tester);
    expect(find.byType(MoveStopsScreen), findsOneWidget);
  }

  testWidgets('the extra stop is tagged Extra and moves alone', (tester) async {
    await seed(tester, otherTrip: true);
    await show(tester, const RouteDetailScreen(tripId: 't-1'));
    expect(find.text('Daily 1 · Extra 1'), findsOneWidget);
    expect(find.text('Extra'), findsOneWidget);
    expect(find.text('Daily'), findsOneWidget);
    expect(find.text('Any time'), findsOneWidget);
    expect(find.text('Every day, 12:00–16:00'), findsOneWidget);

    await openMoveStops(tester);
    expect(find.byKey(const Key('move-stops-no-trip')), findsNothing);
    expect(find.text('Lotus Stores · Extra · Any time'), findsOneWidget);
    // Same name twice: only the ticked one is ticked and moved.
    await tester.tap(find.byKey(const Key('move-stop-1')));
    await tester.pump();
    expect(find.text('Move 1 stop'), findsOneWidget);
    await tester.tap(find.byKey(const Key('move-stops-submit')));
    await settle(tester);
    expect(find.text('1 Stop Moved'), findsOneWidget);

    final stops = await tester.runAsync(
      () => db.query('trip_stops', orderBy: 'id'),
    );
    expect(stops!.map((s) => (s['id'], s['trip_id'])), [
      ('p-1', 't-1'),
      ('p-2', 't-2'),
      ('p-3', 't-2'),
    ]);
    final from = await tester.runAsync(
      () => db.query('pickup_trips', where: "id = 't-1'"),
    );
    expect(from!.single['status'], 'PLANNED');
    await tester.tap(find.text('Back to the trip'));
    await settle(tester);
  });

  testWidgets('no other trip that day: Move stops says so', (tester) async {
    await seed(tester, otherTrip: false);
    await show(tester, const RouteDetailScreen(tripId: 't-1'));
    await openMoveStops(tester);
    expect(find.byKey(const Key('move-stops-no-trip')), findsOneWidget);
  });

  testWidgets('the form sends one pickup, with its time window', (
    tester,
  ) async {
    await seed(tester, otherTrip: false);
    await show(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).push<bool>(
              MaterialPageRoute(
                builder: (_) => ExtraPickupScreen(
                  stopName: 'Lotus Stores',
                  sourceId: 's-1',
                  initialDate: DateTime(2026, 11, 28),
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await settle(tester);
    // The date alone: not the regular schedule, which is not sent.
    expect(find.text('Sat 28 Nov'), findsOneWidget);
    expect(find.text('Any time'), findsNWidgets(2));

    // One time without the other is not sent.
    PickupTimeFields fields() => tester.widget(find.byType(PickupTimeFields));
    fields().onChanged(
      const PickupTimeWindow(from: TimeOfDay(hour: 11, minute: 0)),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('extra-pickup-submit')));
    await settle(tester);
    expect(find.byKey(const Key('extra-pickup-time-error')), findsOneWidget);
    expect(find.byKey(const Key('extra-pickup-added')), findsNothing);

    fields().onChanged(
      const PickupTimeWindow(
        from: TimeOfDay(hour: 11, minute: 0),
        to: TimeOfDay(hour: 13, minute: 30),
      ),
    );
    await tester.pump();
    expect(find.byKey(const Key('extra-pickup-time-error')), findsNothing);
    // Two quick taps are one pickup.
    await tester.tap(find.byKey(const Key('extra-pickup-submit')));
    await tester.tap(find.byKey(const Key('extra-pickup-submit')));
    await settle(tester);
    expect(
      find.textContaining('Lotus Stores on Sat 28 Nov, 11:00 am – 1:30 pm.'),
      findsOneWidget,
    );

    // Back on the popup leaves the form too: it can't be sent twice.
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(ExtraPickupScreen), findsNothing);
    final rows = await tester.runAsync(
      () => db.query('due_pickups', where: "due_date = '2026-11-28'"),
    );
    expect(rows, hasLength(1));
    expect(rows!.single['window_start'], '11:00');
    expect(rows.single['window_end'], '13:30');
    expect(rows.single['status'], 'DUE');
  });

  testWidgets('Due says that day\'s time, not the whole schedule', (
    tester,
  ) async {
    await seed(tester, otherTrip: false);
    final trip = await tester.runAsync(
      () => LiveTripDetail.load(session, 't-1', en),
    );
    await show(
      tester,
      StopDetailScreen(stop: trip!.stops.first, summary: trip.summary),
    );
    expect(find.text('Every day, 12:00–16:00'), findsOneWidget);
    expect(find.textContaining('12:00 pm – 4:00 pm'), findsOneWidget);
    expect(find.textContaining('· Every day'), findsNothing);
  });

  testWidgets('a missed stop says how far its trip came', (tester) async {
    await seed(
      tester,
      otherTrip: false,
      pastTrips: [
        trip('t-8', _yesterday, 'u-d1', ['p-8']),
        trip(
          't-9',
          _yesterday,
          'u-d2',
          ['p-9'],
          status: 'AT_WAREHOUSE',
          handedOverAt: '2026-11-26T08:20:00.000Z',
        ),
      ],
    );
    final notStarted = await tester.runAsync(
      () => LiveTripDetail.load(session, 't-8', en),
    );
    final reached = await tester.runAsync(
      () => LiveTripDetail.load(session, 't-9', en),
    );
    expect(notStarted!.stops.single.record!.missedWhy, MissedWhy.notStarted);
    expect(reached!.stops.single.record!.missedWhy, MissedWhy.notRecorded);

    await show(
      tester,
      StopDetailScreen(
        stop: notStarted.stops.single,
        summary: notStarted.summary,
      ),
    );
    expect(find.text(en.sxMissedNotStarted), findsOneWidget);
    expect(find.text('GJ05AB1234 · Ravi Kumar · 9000011111'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await show(
      tester,
      StopDetailScreen(stop: reached.stops.single, summary: reached.summary),
    );
    expect(
      find.textContaining('reached Sachin at 1:50 pm, but neither the driver'),
      findsOneWidget,
    );
  });

  test('weights keep their decimals', () {
    expect(en.amountText(5.5, 0), '5.5 kg + 0 pcs');
    expect(en.amountText(0.1 + 0.2, 12), '0.3 kg + 12 pcs');
    expect(en.kgText(2140), '2,140 kg');
  });
}
