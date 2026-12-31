import 'dart:convert';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:eerl_app/features/outbound/data/trips_plan_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/issues/view/issue_detail_screen.dart';
import 'package:pickup_supervisor/features/issues/view/issues_screen.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/data/route_estimate.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_attention_screens.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_dashboard_shell.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_flags_screens.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_pickup_points_screen.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_sources_screens.dart';
import 'package:pickup_supervisor/features/route_detail/view/route_detail_screen.dart';
import 'package:pickup_supervisor/features/trips_plan/view/trips_plan_screen.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _me = 'u-sup';
const _today = '2026-11-27';

/// The Pickup Supervisor points the documents ask for, on SQLite: issue
/// types, before and after on a correction, Follow up, the bell's count, a
/// tapped notification, Back, a flag's button, Add to today's trip, the
/// route estimate, My pickup points and the online Trips plan.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;
  late OutboundLiveSession session;

  Map<String, Object?> source(
    String id,
    String name, {
    double? lat,
    double? lng,
  }) => {
    'id': id,
    'status': 'ACTIVE',
    'name': name,
    'material_mode': 'MIXED',
    'pickup_category': 'DAILY',
    'area_id': 'a-1',
    'area_name': 'Katargam',
    'warehouse_id': 'w-1',
    'pickup_supervisor_id': _me,
    'lat': ?lat,
    'lng': ?lng,
  };

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'supervisor_docs_points.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
    await BootstrapDatabaseApplier(database: db).apply(
      BootstrapData.fromJson({
        'cursor': 'c-1',
        'tables': {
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
              {
                'id': 'w-1',
                'name': 'Udhna',
                'code': 'UDH',
                'lat': 21.17,
                'lng': 72.83,
              },
            ],
          },
          'warehouse_shifts': {
            'replace': [
              {
                'id': 'sh-1',
                'warehouse_id': 'w-1',
                'name': 'Morning',
                'start_time': '08:00',
                'end_time': '14:00',
              },
            ],
          },
          'outbound_sources': {
            'upserts': [
              source('s-1', 'Hotel Rajdhani', lat: 21.18, lng: 72.83),
              // About 20 km from the warehouse.
              source('s-far', 'Sunrise School', lat: 21.35, lng: 72.83),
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
                'warehouse_name': 'Udhna',
                'shift_id': 'sh-1',
                'shift_name': 'Morning',
                'shift_start': '08:00',
                'shift_end': '14:00',
                'vehicle_kind': 'OWN',
                'vehicle_plate': 'GJ05AB1234',
                'driver_id': 'u-drv',
                'driver_name': 'Ravi Kumar',
                'status': 'PLANNED',
                'trip_stops': [
                  {
                    'id': 'st-1',
                    'trip_id': 't-1',
                    'stop_order': 1,
                    'source_id': 's-1',
                    'status': 'COLLECTED',
                    'due_date': _today,
                    'source_name': 'Hotel Rajdhani',
                    'material_mode': 'MIXED',
                    'total_kg': 21,
                    'item_ids': <String>[],
                    'recorded_at': '2026-11-27T03:30:00.000Z',
                  },
                ],
              },
            ],
          },
          'due_pickups': {
            'upserts': [
              {
                // Asked for on a pickup point that is on no route.
                'id': 'd-ask',
                'source_id': 's-far',
                'origin': 'EXTRA',
                'status': 'REQUESTED',
                'scheduled_for': '2026-11-28',
                'slot_index': 0,
                'due_date': '2026-11-28',
                'pickup_supervisor_id': _me,
                'requested_by_name': 'Neha (IEC)',
                'source_name': 'Sunrise School',
              },
              {
                'id': 'd-taken',
                'source_id': 's-1',
                'origin': 'SCHEDULE',
                'status': 'COLLECTED',
                'scheduled_for': '2026-11-26',
                'slot_index': 0,
                'due_date': '2026-11-26',
                'pickup_supervisor_id': _me,
                'source_name': 'Hotel Rajdhani',
              },
              {
                'id': 'd-far',
                'source_id': 's-far',
                'origin': 'EXTRA',
                'status': 'DUE',
                'scheduled_for': _today,
                'slot_index': 0,
                'due_date': _today,
                'pickup_supervisor_id': _me,
                'source_name': 'Sunrise School',
              },
            ],
          },
          'trip_issues': {
            'upserts': [
              {
                'id': 'i-1',
                'raised_by_id': 'u-drv',
                'raised_by_name': 'Ravi Kumar',
                'raised_by_phone': '9000000001',
                'supervisor_id': _me,
                'types': ['ACCIDENT', 'SOURCE_PROBLEM'],
                'status': 'OPEN',
                'raised_at': '2026-11-27T04:00:00.000Z',
              },
            ],
          },
          'supervisor_flags': {
            'upserts': [
              {
                'id': 'f-1',
                'type': 'TIME_CLASH',
                'source_id': 's-1',
                'message': 'Reached late',
              },
            ],
          },
          'outbound_requests': {
            'upserts': [
              {
                'id': 'rq-fix',
                'kind': 'ENTRY_CORRECTION',
                'reason': 'WEIGHT',
                'raised_by_id': 'u-drv',
                'raised_by_name': 'Ravi Kumar',
                'raised_as': 'DRIVER',
                'send_to': 'SUPERVISOR',
                'assignee_id': _me,
                'due_pickup_id': 'st-1',
                'source_name': 'Hotel Rajdhani',
                'details': 'Typed it the wrong way round',
                'proposed': {'totalKg': 12},
                'status': 'WAITING',
                'raised_at': '2026-11-27T03:00:00.000Z',
              },
              {
                'id': 'rq-mine',
                'kind': 'VEHICLE',
                'raised_by_id': _me,
                'raised_by_name': 'Kiran',
                'raised_as': 'PICKUP_SUPERVISOR',
                'send_to': 'COLLECTION_HEAD',
                'route_name': 'Route A',
                'details': 'Need a second van',
                'status': 'WAITING',
                'raised_at': '2026-11-25T08:00:00.000Z',
              },
            ],
          },
          'notifications': {
            'upserts': [
              {
                'id': 'n-1',
                'type': 'ISSUE_RAISED',
                'title': 'Issue raised on Route A',
                'body': 'Ravi Kumar reported an accident.',
                'role': 'PICKUP_SUPERVISOR',
                'deep_link': 'eerl://trip-issues/i-1',
                'created_at': '2026-11-27T05:00:00.000Z',
              },
              {
                // Another role's note is not counted.
                'id': 'n-2',
                'type': 'OTHER',
                'title': 'Not mine',
                'body': '',
                'role': 'DRIVER',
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
    TripsPlanService.testInstance = null;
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

  Future<List<Map<String, Object?>>> outbox(
    WidgetTester tester,
    String part,
  ) async => (await tester.runAsync(
    () => db.query('outbox', where: 'path LIKE ?', whereArgs: ['%$part%']),
  ))!;

  Future<void> tap(WidgetTester tester, String key) async {
    final target = find.byKey(Key(key));
    await tester.ensureVisible(target);
    await tester.tap(target);
    await settle(tester);
  }

  testWidgets('an issue shows every type it was raised with', (tester) async {
    await open(tester, const PickupSupervisorIssuesScreen());
    final card = find.byKey(const Key('issue-card-i-1'));
    expect(
      find.descendant(of: card, matching: find.textContaining('Accident')),
      findsWidgets,
    );
    expect(
      find.descendant(of: card, matching: find.textContaining('breakdown')),
      findsNothing,
    );
  });

  testWidgets('a correction shows what was recorded and what it should be', (
    tester,
  ) async {
    await open(tester, const PickupSupervisorApprovalRequestsScreen());
    final box = find.byKey(const Key('approval-changes'));
    expect(box, findsOneWidget);
    String words(Finder of) => tester
        .widgetList<RichText>(
          find.descendant(of: of, matching: find.byType(RichText)),
        )
        .map((t) => t.text.toPlainText())
        .join(' ');
    expect(words(box), contains('21 kg'));
    expect(words(box), contains('12 kg'));
  });

  testWidgets('accepting an extra pickup of a point on no route opens '
      'Assign to a route', (tester) async {
    await open(tester, const PickupSupervisorApprovalRequestsScreen());
    final accept = find.descendant(
      of: find.byKey(const Key('approval-request-d-ask')),
      matching: find.byKey(const Key('approval-approve')),
    );
    await tester.ensureVisible(accept);
    await tester.tap(accept);
    await settle(tester);
    expect(await outbox(tester, 'd-ask/accept'), hasLength(1));
    expect(
      find.byType(PickupSupervisorAssignSourceRouteScreen),
      findsOneWidget,
    );
    // Route A leaves from its warehouse; the point is far off it.
    expect(find.text('Route A'), findsWidgets);
    expect(find.textContaining('off the route'), findsWidgets);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('My requests: Follow up is queued', (tester) async {
    await open(tester, const PickupSupervisorMyRequestsScreen());
    await tap(tester, 'request-follow-up-rq-mine');
    expect(find.text('Follow-up Sent!'), findsOneWidget);
    expect(await outbox(tester, 'rq-mine'), hasLength(1));
    expect(find.textContaining('Followed up once'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('the bell counts unread; a tapped note opens its issue', (
    tester,
  ) async {
    await open(tester, const PickupSupervisorDashboardShell());
    expect(
      find.descendant(
        of: find.byKey(const Key('supervisor-home-bell')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    await tap(tester, 'supervisor-home-bell');
    expect(find.byKey(const Key('notification-unread')), findsOneWidget);
    await tap(tester, 'notification-n-1');
    expect(find.byType(PickupSupervisorIssueDetailScreen), findsOneWidget);

    final row = await tester.runAsync(
      () => db.query('notifications', where: "id = 'n-1'"),
    );
    expect(row!.single['read_at'], isNotNull);
  });

  testWidgets('Back on another tab goes to Home, not out of the app', (
    tester,
  ) async {
    final left = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        left.add(call.method);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await open(tester, const PickupSupervisorDashboardShell());
    IndexedStack stack() =>
        tester.widget<IndexedStack>(find.byType(IndexedStack));
    await tester.tap(find.text('Routes').last);
    await settle(tester);
    expect(stack().index, isNot(0));
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(stack().index, 0);
    expect(left, isNot(contains('SystemNavigator.pop')));
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(left, contains('SystemNavigator.pop'));
  });

  testWidgets('a flag of a point on a route opens that route', (tester) async {
    await open(tester, const PickupSupervisorFlagsScreen());
    await tap(tester, 'supervisor-flag-timeClash');
    await tap(tester, 'supervisor-flag-action');
    expect(find.byType(RouteDetailScreen), findsOneWidget);
    expect(find.text('Route A'), findsWidgets);
  });

  test('the estimate says when a far point is off the route', () async {
    final l10n = lookupDriverLocalizations(const Locale('en'));
    final stops = await RouteEstimate.load(
      session,
      'r-1',
      addSourceId: 's-far',
    );
    final near = stops.firstWhere((s) => s.sourceId == 's-1');
    final far = stops.firstWhere((s) => s.sourceId == 's-far');
    expect(near.warnings(l10n, 'Route A'), isEmpty);
    expect(far.extraKm, greaterThan(30));
    expect(far.warnings(l10n, 'Route A').single, contains('off the route'));
  });

  testWidgets('My pickup points are grouped by area, with the last pickup', (
    tester,
  ) async {
    await open(tester, const PickupSupervisorPickupPointsScreen());
    expect(find.text('Katargam'), findsOneWidget);
    expect(find.text('Last pickup 26 Nov'), findsOneWidget);
  });

  group('Trips plan, This week', () {
    TripsPlanService service(
      Future<http.Response> Function(http.Request) answer,
    ) => TripsPlanService(
      client: MockClient(answer),
      accessToken: () async => 't',
    );

    testWidgets('shows the server\'s days', (tester) async {
      late Uri asked;
      TripsPlanService.testInstance = service((request) async {
        asked = request.url;
        return http.Response(
          jsonEncode({
            'data': {
              'days': [
                {
                  'date': '2026-11-28',
                  'totals': {'trips': 1, 'stops': 4, 'extraPickups': 1},
                  'holidays': <Object>[],
                  'trips': [
                    {
                      'tripId': null,
                      'routeId': 'r-1',
                      'routeName': 'Route A',
                      'status': 'EXPECTED',
                      'shift': {
                        'name': 'Morning',
                        'start': '08:00',
                        'end': '14:00',
                      },
                      'vehicleKind': 'OWN',
                      'driverName': 'Ravi Kumar',
                      'stops': 4,
                      'byCategory': [
                        {'category': 'DAILY', 'stops': 3},
                        {'category': 'BI_WEEKLY', 'stops': 1},
                      ],
                      'extraPickups': 1,
                    },
                  ],
                },
              ],
            },
          }),
          200,
        );
      });
      await open(tester, const TripsPlanScreen());
      await tap(tester, 'trips-plan-choice-week');
      expect(asked.path, endsWith('/mobile/trips-plan'));
      expect(asked.queryParameters, {'from': _today, 'to': '2026-12-03'});
      expect(find.byKey(const Key('trips-plan-day-1')), findsOneWidget);
      expect(find.byKey(const Key('trips-plan-error')), findsNothing);
      expect(find.textContaining('1 extra pickup'), findsOneWidget);
      expect(find.textContaining('1 extra pickups'), findsNothing);
    });

    testWidgets('a later day shows its shift and categories, and Back goes '
        'to the week', (tester) async {
      TripsPlanService.testInstance = service(
        (_) async => http.Response(
          jsonEncode({
            'data': {
              'days': [
                for (final day in ['2026-11-27', '2026-11-30'])
                  {
                    'date': day,
                    'holidays': <Object>[],
                    'trips': [
                      {
                        'tripId': null,
                        'routeId': 'r-1',
                        'routeName': 'Route A',
                        'status': 'EXPECTED',
                        'shift': {
                          'name': 'Morning',
                          'start': '08:00',
                          'end': '14:00',
                        },
                        'vehicleKind': 'OWN',
                        'driverName': 'Ravi Kumar',
                        'stops': 4,
                        'byCategory': [
                          {'category': 'DAILY', 'stops': 3},
                          {'category': 'BI_WEEKLY', 'stops': 1},
                        ],
                      },
                    ],
                  },
              ],
            },
          }),
          200,
        ),
      );
      await open(tester, const TripsPlanScreen());
      await tap(tester, 'trips-plan-choice-week');
      await tap(tester, 'trips-plan-day-3');
      expect(find.textContaining('8:00 am – 2:00 pm'), findsOneWidget);
      expect(
        find.textContaining('4 stops · Daily 3 · Bi-weekly 1'),
        findsOneWidget,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('trips-plan-day-3')), findsOneWidget);
    });

    testWidgets('says so when it did not load, and tries again', (
      tester,
    ) async {
      var calls = 0;
      TripsPlanService.testInstance = service((_) async {
        calls++;
        return http.Response('{}', 500);
      });
      await open(tester, const TripsPlanScreen());
      await tap(tester, 'trips-plan-choice-week');
      expect(find.byKey(const Key('trips-plan-error')), findsOneWidget);
      await tap(tester, 'trips-plan-retry');
      expect(calls, 2);
    });
  });
}
