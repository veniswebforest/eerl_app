import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/collection_report/model/collection_report_models.dart';
import 'package:pickup_supervisor/features/collection_report/view/stops_to_look_at_screen.dart';
import 'package:pickup_supervisor/features/cash_payments/view/cash_payments_screen.dart';
import 'package:pickup_supervisor/features/cash_payments/view/points_to_pay_screen.dart';
import 'package:pickup_supervisor/features/issues/view/issues_screen.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_attention_screens.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_pickup_points_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Figma PS-M01 · Empty: Approval requests, My requests and Stops to look
/// at with nothing in them.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;
  late OutboundLiveSession session;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'attention_empty_states.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
    await BootstrapDatabaseApplier(database: db).apply(
      BootstrapData.fromJson({
        'cursor': 'c-1',
        'me': {
          'user': {'id': 'u-sup', 'name': 'Kiran Patel'},
          'roles': <Object>[],
          'centers': <Object>[],
          'outbound': {
            'collectionHead': {'userId': 'u-head', 'name': 'Meera Shah'},
          },
        },
        'tables': <String, Object>{},
      }),
    );
    session = OutboundLiveSession.forTesting(
      actor: const OutboundActor(id: 'u-sup', name: 'Kiran Patel'),
      database: db,
      clock: OutboundClock(now: () => DateTime.utc(2026, 11, 27, 6)),
    );
  });

  tearDownAll(() async {
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  Future<void> open(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(375, 812);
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
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('Approval requests: Nothing to approve', (tester) async {
    await open(tester, const PickupSupervisorApprovalRequestsScreen());
    expect(find.byKey(const Key('approvals-empty-pending')), findsOneWidget);
    expect(
      find.byKey(const Key('approvals-empty-illustration')),
      findsOneWidget,
    );
    expect(find.text('Nothing to approve'), findsOneWidget);
    expect(
      find.text(
        'Corrections from your drivers and extra pickups from IEC '
        'Executives show up here for you to approve.',
      ),
      findsOneWidget,
    );
    // Centred below the tabs, as in Figma (illustration top ≈ 318).
    final top = tester.getTopLeft(
      find.byKey(const Key('approvals-empty-illustration')),
    );
    expect(top.dy, inInclusiveRange(270, 360));
    expect(tester.takeException(), isNull);
  });

  testWidgets('My requests: No requests yet, naming the head', (tester) async {
    await open(tester, const PickupSupervisorMyRequestsScreen());
    expect(find.byKey(const Key('my-requests-empty')), findsOneWidget);
    expect(
      find.byKey(const Key('requests-empty-illustration')),
      findsOneWidget,
    );
    expect(find.text('No requests yet'), findsOneWidget);
    expect(find.textContaining('When you ask Meera Shah for'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Stops to look at: No cancelled stops', (tester) async {
    await open(
      tester,
      StopsToLookAtScreen(
        initialOutcome: LookAtOutcome.cancelledBySource,
        data: CollectionReportData(
          range: DateTimeRange(
            start: DateTime(2026, 10, 16),
            end: DateTime(2026, 10, 22),
          ),
          kg: 0,
          pcs: 0,
          due: 0,
          collected: 0,
          zeroKg: 0,
          missed: 0,
          cancelled: 0,
          trips: 0,
          routes: const [],
          categories: const [],
          lookAt: const [
            ReportLookAtRow(LookAtOutcome.missed, [], 0),
            ReportLookAtRow(LookAtOutcome.cancelledBySource, [], 0),
            ReportLookAtRow(LookAtOutcome.zeroKg, [], 0),
          ],
          lookAtStops: const {
            LookAtOutcome.missed: [],
            LookAtOutcome.cancelledBySource: [],
            LookAtOutcome.zeroKg: [],
          },
        ),
      ),
    );
    expect(
      find.byKey(const Key('look-at-empty-cancelledBySource')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('truck-empty-illustration')), findsOneWidget);
    expect(find.text('No cancelled stops'), findsOneWidget);
    expect(
      find.text(
        'Stops called off this week show up here, with who called them off '
        'and why.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('My pickup points: No pickup points yet', (tester) async {
    await open(tester, const PickupSupervisorPickupPointsScreen());
    expect(find.byKey(const Key('pickup-points-none')), findsOneWidget);
    expect(find.byKey(const Key('map-empty-illustration')), findsOneWidget);
    expect(find.text('No pickup points yet'), findsOneWidget);
    expect(find.text('None in your area yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Issues: No issues', (tester) async {
    await open(tester, const PickupSupervisorIssuesScreen());
    expect(find.byKey(const Key('issues-empty')), findsOneWidget);
    expect(find.text('No issues'), findsOneWidget);
    expect(
      find.textContaining('When a driver reports a problem on a trip'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Cash & Payments: nobody owed, no cash requests', (tester) async {
    await open(tester, const CashPaymentsScreen());
    // The Figma frame is 992 tall: the empty block sits below the tabs.
    tester.view.physicalSize = const Size(375, 992);
    await tester.pump();
    expect(find.text('Nobody is owed money right now.'), findsOneWidget);
    expect(find.byKey(const Key('cash-see-who-to-pay')), findsNothing);
    await tester.tap(find.text('Cash requests'));
    await tester.pump();
    expect(find.byKey(const Key('cash-empty-cashRequests')), findsOneWidget);
    expect(find.text('No cash requests yet'), findsOneWidget);
    await tester.tap(find.text('Payments'));
    await tester.pump();
    expect(find.text('No payments yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Pickup points to pay: Nobody to pay right now', (tester) async {
    await open(tester, const PointsToPayScreen());
    expect(find.byKey(const Key('points-to-pay-empty')), findsOneWidget);
    expect(find.byKey(const Key('map-empty-illustration')), findsOneWidget);
    expect(find.text('Nobody to pay right now'), findsOneWidget);
    expect(find.text('Nothing owed · you hold ₹0'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
