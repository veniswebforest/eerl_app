import 'dart:convert';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/cash_payments/view/points_to_pay_screen.dart';
import 'package:pickup_supervisor/features/driver_labour/view/driver_labour_directory_screen.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_home_screen.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_pickup_points_screen.dart';
import 'package:pickup_supervisor/features/profile/view/pickup_supervisor_profile_screens.dart';
import 'package:pickup_supervisor/features/route_actions/view/ask_collection_head_screen.dart';
import 'package:pickup_supervisor/features/route_detail/data/route_detail_live_data.dart';
import 'package:pickup_supervisor/features/route_detail/model/route_detail_models.dart';
import 'package:pickup_supervisor/features/stop_detail/view/stop_detail_screen.dart';
import 'package:pickup_supervisor/features/trips_plan/view/trips_plan_screen.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _me = 'u-sup';
const _today = '2026-11-27';

/// Pickup Supervisor screens that showed the design's sample data, on
/// SQLite: stop detail (cancelled, paused), points to pay and paying,
/// drivers & labour, notifications, Ask the Collection Head, Trips plan.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;
  late OutboundLiveSession session;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'supervisor_live_screens.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
    await BootstrapDatabaseApplier(database: db).apply(
      BootstrapData.fromJson({
        'cursor': 'c-1',
        'me': {
          'user': {'id': _me, 'name': 'Kiran Patel', 'phone': '9000000000'},
          'roles': [
            {
              'key': 'PICKUP_SUPERVISOR',
              'name': 'Pickup Supervisor',
              'modules': <Object>[],
            },
          ],
          'centers': <Object>[],
          'outbound': {
            'collectionHead': {
              'userId': 'u-head',
              'name': 'Meera Shah',
              'phone': '9000000003',
            },
            'cash': {
              'balance': 2000,
              'dues': [
                {
                  'sourceId': 's-1',
                  'earned': 900,
                  'paid': 0,
                  'balance': 900,
                  'nextDueOn': _today,
                },
              ],
            },
          },
        },
        'tables': {
          'cities': {
            'replace': [
              {'id': 'c-1', 'name': 'Surat'},
            ],
          },
          'areas': {
            'replace': [
              {
                'id': 'a-1',
                'city_id': 'c-1',
                'name': 'Katargam',
                'pin_codes': '[]',
              },
            ],
          },
          'warehouses': {
            'replace': [
              {'id': 'w-1', 'name': 'Udhna Warehouse', 'code': 'UDH'},
            ],
          },
          'warehouse_shifts': {
            'replace': [
              {
                'id': 'sh-1',
                'warehouse_id': 'w-1',
                'name': 'Morning',
                'start_time': '08:00',
                'end_time': '12:00',
              },
            ],
          },
          'warehouse_drivers': {
            'replace': [
              {
                'user_id': 'u-drv',
                'warehouse_id': 'w-1',
                'number': 'SUR-DRV-0042',
                'name': 'Ravi Kumar',
                'phone': '9000000001',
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
                'iec_owner_name': 'Neha Joshi',
                'pickup_category': 'DAILY',
                'pickup_supervisor_id': _me,
              },
              {
                'id': 's-2',
                'status': 'PAUSED',
                'name': 'City Bakery',
                'material_mode': 'MIXED',
                'pickup_category': 'WEEKLY',
                'pickup_supervisor_id': _me,
                'source_pauses': [
                  {
                    'id': 'pz-1',
                    'source_id': 's-2',
                    'from_date': '2026-11-25',
                    'to_date': '2026-11-30',
                    'reason': 'Shop renovation',
                  },
                ],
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
                'driver_id': 'u-drv',
                'is_active': true,
                'pickup_route_stops': [
                  {'id': 'rs-1', 'source_id': 's-1', 'stop_order': 1},
                  {'id': 'rs-2', 'source_id': 's-2', 'stop_order': 2},
                ],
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
                'supervisor_id': _me,
                'warehouse_id': 'w-1',
                'warehouse_name': 'Udhna Warehouse',
                'shift_id': 'sh-1',
                'shift_name': 'Morning',
                'shift_start': '08:00',
                'shift_end': '12:00',
                'vehicle_kind': 'OWN',
                'vehicle_plate': 'GJ05AB1234',
                'driver_id': 'u-drv',
                'driver_name': 'Ravi Kumar',
                'status': 'ON_ROUTE',
                'trip_stops': [
                  {
                    'id': 'st-1',
                    'trip_id': 't-1',
                    'stop_order': 1,
                    'source_id': 's-1',
                    'status': 'SOURCE_CANCELLED',
                    'due_date': _today,
                    'source_name': 'Hotel Rajdhani',
                    'material_mode': 'MIXED',
                    'item_ids': <String>[],
                    'source_cancel_reason': 'HOLIDAY',
                    'recorded_by_name': 'Ravi Kumar',
                    'recorded_at': '2026-11-27T03:30:00.000Z',
                  },
                ],
              },
            ],
          },
          'notifications': {
            'upserts': [
              {
                'id': 'n-1',
                'type': 'ISSUE_RAISED',
                'title': 'Issue raised on Route A',
                'body': 'Ravi Kumar reported a flat tyre.',
                'role': 'PICKUP_SUPERVISOR',
                'created_at': '2026-11-27T05:00:00.000Z',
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

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> open(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(375, 2000);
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

  testWidgets('stop detail: cancelled and paused cards are live', (
    tester,
  ) async {
    final l10n = lookupDriverLocalizations(const Locale('en'));
    final trip = await tester.runAsync(
      () => LiveTripDetail.load(session, 't-1', l10n),
    );
    final cancelled = trip!.stops.firstWhere(
      (s) => s.status == StopStatus.cancelledBySource,
    );
    final paused = trip.stops.firstWhere(
      (s) => s.status == StopStatus.inactive,
    );

    await open(
      tester,
      StopDetailScreen(
        stop: cancelled,
        summary: trip.summary,
        tripState: trip.state,
      ),
    );
    expect(find.text('Holiday'), findsOneWidget);
    expect(find.textContaining('Neha Joshi'), findsWidgets);
    expect(find.textContaining('Nisha Mehta'), findsNothing);
    expect(find.textContaining('Kunal Shah'), findsNothing);
    expect(find.text('Closed for stock-taking'), findsNothing);

    await open(
      tester,
      StopDetailScreen(
        stop: paused,
        summary: trip.summary,
        tripState: trip.state,
      ),
    );
    expect(find.textContaining('Wed 25 Nov – Mon 30 Nov'), findsOneWidget);
    expect(find.text('Shop renovation'), findsOneWidget);
    expect(find.text('Renovation'), findsNothing);
  });

  testWidgets('points to pay: live dues; paying queues the payment', (
    tester,
  ) async {
    await open(tester, const PointsToPayScreen());
    expect(find.textContaining('Hotel Rajdhani'), findsWidgets);
    await tester.tap(find.byKey(const Key('point-to-pay-0')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('pay-point-record')));
    await settle(tester);

    final outbox = await tester.runAsync(
      () => db.query('outbox', where: "path LIKE '/source-payments/%'"),
    );
    final body = jsonDecode(outbox!.single['body']! as String) as Map;
    expect(body['sourceId'], 's-1');
    expect(body['amount'], 900);
    expect(body['paidOn'], _today);
  });

  testWidgets('drivers & labour, notifications, ask head, trips plan', (
    tester,
  ) async {
    await open(tester, const DriverLabourDirectoryScreen());
    expect(find.text('Ravi Kumar'), findsOneWidget);

    await open(
      tester,
      const DriverLocalizationScope(
        child: PickupSupervisorNotificationsScreen(),
      ),
    );
    expect(find.text('Issue raised on Route A'), findsOneWidget);
    expect(find.text('Ravi Kumar reported a flat tyre.'), findsOneWidget);

    await open(tester, const AskCollectionHeadScreen());
    expect(find.textContaining('Meera Shah'), findsOneWidget);
    expect(find.textContaining('Arvind Desai'), findsNothing);

    await open(tester, const TripsPlanScreen());
    expect(find.text('Katargam'), findsOneWidget);
    expect(find.text('Adajan, Vesu, Pal'), findsNothing);
  });

  testWidgets('Home › My pickup points opens the list; a point its detail', (
    tester,
  ) async {
    await open(
      tester,
      const PickupSupervisorHomeScreen(showBottomNavigation: false),
    );
    final card = find.byKey(const Key('supervisor-pickup-points-card'));
    await tester.ensureVisible(card);
    await tester.tap(card);
    await settle(tester);
    expect(
      find.byKey(const Key('supervisor-pickup-points-screen')),
      findsOneWidget,
    );
    expect(find.text('2 pickup points'), findsOneWidget);
    expect(find.text('Hotel Rajdhani · Mixed'), findsOneWidget);
    expect(find.text('City Bakery · Mixed'), findsOneWidget);

    // Weekly: only City Bakery.
    await tester.tap(find.byKey(const Key('pickup-points-filter-WEEKLY')));
    await settle(tester);
    expect(find.text('Hotel Rajdhani · Mixed'), findsNothing);
    expect(find.text('City Bakery · Mixed'), findsOneWidget);

    // Daily: Hotel Rajdhani, on Route A; its detail says so.
    await tester.tap(find.byKey(const Key('pickup-points-filter-DAILY')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('pickup-point-s-1')));
    await settle(tester);
    expect(
      find.descendant(
        of: find.byKey(const Key('source-detail-status')),
        matching: find.text('On a route'),
      ),
      findsOneWidget,
    );
    // Its route opens from here; it is not offered for another one.
    expect(find.byKey(const Key('source-open-route')), findsOneWidget);
    expect(find.byKey(const Key('source-add-to-route')), findsNothing);
  });

  testWidgets('a Home category row opens the list on that category', (
    tester,
  ) async {
    await open(
      tester,
      const PickupSupervisorPickupPointsScreen(initialCategory: 'WEEKLY'),
    );
    expect(find.text('City Bakery · Mixed'), findsOneWidget);
    expect(find.text('Hotel Rajdhani · Mixed'), findsNothing);
  });
}
