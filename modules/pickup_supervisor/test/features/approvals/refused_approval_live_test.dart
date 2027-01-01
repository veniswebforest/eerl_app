import 'dart:convert';

import 'package:eerl_app/core/constants/app_constants.dart';
import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/bootstrap/service/outgoing_sync_service.dart';
import 'package:eerl_app/features/outbound/data/outbound_answer_warning.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_attention_screens.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _me = 'u-sup';
const _refusal = 'The day has passed. Decline it with a reply.';

/// An approval sent late: the server refuses it (`409 DATE_PASSED`), so its
/// card comes back to To approve and can be declined.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;
  late DateTime now;
  late OutboundLiveSession session;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'refused_approval_live_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      AppConstants.accessTokenKey: 'refused-approval-test-token',
    });
    OutboundAnswerWarning.refused.value = null;
    now = DateTime.utc(2026, 11, 27, 4, 30);
    await db.clearDatabaseOnLogout();
    await BootstrapDatabaseApplier(database: db).apply(
      BootstrapData.fromJson({
        'cursor': 'c-1',
        'tables': {
          'due_pickups': {
            'upserts': [
              {
                'id': 'x-1',
                'source_id': 's-1',
                'source_name': 'City Bakery',
                'origin': 'EXTRA',
                'status': 'REQUESTED',
                'scheduled_for': '2026-11-27',
                'slot_index': 0,
                'due_date': '2026-11-27',
                'pickup_supervisor_id': _me,
                'requested_by_name': 'City Bakery',
              },
            ],
          },
          'outbound_requests': {
            'upserts': [
              {
                'id': 'rq-1',
                'kind': 'SCHEDULE_CHANGE',
                'raised_by_id': 'u-src',
                'raised_by_name': 'Asha',
                'raised_as': 'SOURCE',
                'send_to': 'SUPERVISOR',
                'assignee_id': _me,
                'source_name': 'City Bakery',
                'details': 'We open at 10 am',
                'status': 'WAITING',
                'raised_at': '2026-11-27T01:00:00.000Z',
              },
            ],
          },
        },
      }),
    );
    final outbox = OutgoingSyncService(
      database: db,
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'error': {'code': 'DATE_PASSED', 'message': _refusal},
          }),
          409,
        ),
      ),
      internetAccessChecker: () async => true,
    );
    session = OutboundLiveSession.forTesting(
      actor: const OutboundActor(id: _me, name: 'Kiran Patel'),
      database: db,
      clock: OutboundClock(now: () => now),
      sendOutbox: outbox.drain,
    );
  });

  tearDownAll(() async {
    OutboundAnswerWarning.refused.value = null;
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  /// The database answers in real time: pumps until [until] shows, or is
  /// [gone].
  Future<void> wait(
    WidgetTester tester,
    Finder until, {
    bool gone = false,
  }) async {
    for (var i = 0; i < 200 && until.evaluate().isEmpty != gone; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();
    expect(until, gone ? findsNothing : findsOneWidget);
  }

  Finder on(String id, String key) => find.descendant(
    of: find.byKey(Key('approval-request-$id')),
    matching: find.byKey(Key(key)),
  );

  Future<void> approveThenSync(WidgetTester tester, String id) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            OutboundLiveScope(session: session, child: child!),
        home: const PickupSupervisorApprovalRequestsScreen(),
      ),
    );
    await wait(tester, on(id, 'approval-approve'));
    await tester.tap(on(id, 'approval-approve'));
    await wait(tester, find.byKey(const Key('approval-success-back')));
    await tester.tap(find.byKey(const Key('approval-success-back')));
    await wait(tester, find.byKey(Key('approval-request-$id')), gone: true);

    // The phone had no signal until the next day.
    now = DateTime.utc(2026, 11, 28, 4, 30);
    await tester.runAsync(session.syncNow);
    await wait(tester, find.byKey(Key('approval-request-$id')));
    expect(OutboundAnswerWarning.refused.value, _refusal);
  }

  testWidgets('a request: waits again, and declining it is queued', (
    tester,
  ) async {
    await approveThenSync(tester, 'rq-1');
    await tester.tap(on('rq-1', 'approval-decline'));
    await wait(tester, find.byKey(const Key('approval-decline-reply')));
    await tester.enterText(
      find.byKey(const Key('approval-decline-reply')),
      'Please ask for a later day',
    );
    await tester.tap(find.byKey(const Key('approval-decline-confirm')));
    await wait(tester, find.text('Request Declined!'));
    final item = (await tester.runAsync(() => db.query('outbox')))!.single;
    expect(item['path'], '/outbound-requests/rq-1/decide');
    expect(jsonDecode(item['body']! as String), {
      'decision': 'DECLINE',
      'reply': 'Please ask for a later day',
    });
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  });

  testWidgets('an extra pickup: says its day has passed, Decline alone', (
    tester,
  ) async {
    await approveThenSync(tester, 'x-1');
    expect(on('x-1', 'approval-note'), findsOneWidget);
    expect(on('x-1', 'approval-decline'), findsOneWidget);
    expect(on('x-1', 'approval-approve'), findsNothing);
  });
}
