import 'dart:convert';

import 'package:eerl_app/core/constants/app_constants.dart';
import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/database_tables.dart';
import 'package:eerl_app/features/bootstrap/service/outgoing_sync_service.dart';
import 'package:eerl_app/features/outbound/data/outbound_answer_warning.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// An IEC's or a Pickup Supervisor's approval the server refuses while the
/// request still waits: the phone must not go on showing it as approved.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;
  const message =
      'The day the new schedule starts has passed. Decline it with a reply.';

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'refused_decision_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      AppConstants.accessTokenKey: 'refused-decision-test-token',
    });
    OutboundAnswerWarning.latest.value = null;
    OutboundAnswerWarning.refused.value = null;
    await db.clearDatabaseOnLogout();
  });

  tearDownAll(() async {
    OutboundAnswerWarning.latest.value = null;
    OutboundAnswerWarning.refused.value = null;
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  Future<void> approve({String sendTo = 'IEC'}) async {
    await db.insert('outbound_requests', {
      'id': 'r-1',
      'kind': 'SCHEDULE_CHANGE',
      'raised_by_id': 'u-source',
      'raised_by_name': 'Riverside Cafe',
      'raised_as': 'SOURCE',
      'send_to': sendTo,
      'details': 'From January we open at 10 am.',
      'status': 'APPROVED',
      'reply': 'Done.',
      'decided_by_name': 'Nisha Mehta',
      'decided_at': '2027-01-01T05:00:00.000Z',
      'raised_at': '2026-12-24T12:35:12.000Z',
      'sync_state': 'pending',
    });
    await db.insert(DatabaseTables.outbox, {
      'method': 'POST',
      'path': '/outbound-requests/r-1/decide',
      'body': jsonEncode({'approve': true}),
      'entity': 'outbound_requests',
      'entity_id': 'r-1',
      'kind': 'decide',
      'status': 'queued',
      'attempts': 0,
      'created_at': '2027-01-01T05:00:00.000Z',
    });
  }

  Future<void> drain(String code) => OutgoingSyncService(
    database: db,
    client: MockClient(
      (_) async => http.Response(
        jsonEncode({
          'error': {'code': code, 'message': message},
        }),
        409,
      ),
    ),
    internetAccessChecker: () async => true,
  ).drain();

  for (final (sendTo, code) in [
    for (final sendTo in ['IEC', 'SUPERVISOR'])
      for (final code in ['DATE_PASSED', 'AREA_INACTIVE', 'SOURCE_ENDED'])
        (sendTo, code),
    // A driver's correction goes to the supervisor only.
    ('SUPERVISOR', 'TRIP_APPROVED'),
  ]) {
    test('$sendTo, 409 $code: the request waits again and the reason is '
        'told', () async {
      await approve(sendTo: sendTo);
      await drain(code);
      final row = (await db.query('outbound_requests')).single;
      expect(row['status'], 'WAITING');
      expect(row['reply'], isNull);
      expect(row['decided_by_name'], isNull);
      expect(row['decided_at'], isNull);
      expect(row['sync_state'], 'synced');
      expect(await db.query(DatabaseTables.outbox), isEmpty);
      expect(OutboundAnswerWarning.refused.value, message);
      // Not the "already has a pickup" note, which is no refusal.
      expect(OutboundAnswerWarning.latest.value, isNull);
    });
  }

  test('409 WRONG_STATE: someone else decided, the next download brings their '
      'answer', () async {
    await approve(sendTo: 'SUPERVISOR');
    await drain('WRONG_STATE');
    final row = (await db.query('outbound_requests')).single;
    expect(row['status'], 'APPROVED');
    expect(row['sync_state'], 'synced');
    expect(await db.query(DatabaseTables.outbox), isEmpty);
    expect(OutboundAnswerWarning.refused.value, isNull);
  });

  Future<void> extraPickup({String status = 'DUE'}) =>
      db.insert('due_pickups', {
        'id': 'x-1',
        'source_id': 's-1',
        'source_name': 'Riverside Cafe',
        'origin': 'EXTRA',
        'status': status,
        'scheduled_for': '2026-12-31',
        'slot_index': 0,
        'due_date': '2026-12-31',
        'skip_reasons': '[]',
        'pickup_supervisor_id': 'u-sup',
        'decided_at': '2026-12-31T05:00:00.000Z',
        'updated_at': '2026-12-31T05:00:00.000Z',
        'sync_state': 'pending',
      });

  Future<void> queuePickup(String action) => db.insert(DatabaseTables.outbox, {
    'method': 'POST',
    'path': '/due-pickups/x-1/$action',
    'body': '{}',
    'entity': 'due_pickups',
    'entity_id': 'x-1',
    'kind': action,
    'status': 'queued',
    'attempts': 0,
    'created_at': '2026-12-31T05:00:00.000Z',
  });

  test('an extra pickup accepted after its day is Requested again', () async {
    await extraPickup();
    await queuePickup('accept');
    await drain('DATE_PASSED');
    final row = (await db.query('due_pickups')).single;
    expect(row['status'], 'REQUESTED');
    expect(row['decided_at'], isNull);
    expect(row['sync_state'], 'synced');
    expect(await db.query(DatabaseTables.outbox), isEmpty);
    expect(OutboundAnswerWarning.refused.value, message);
  });

  test(
    'accepted, then moved before either was sent: back to its own day',
    () async {
      await extraPickup();
      await db.update('due_pickups', {
        'due_date': '2027-01-04',
        'moved_from': '2026-12-31',
      });
      await queuePickup('accept');
      await queuePickup('move');
      await drain('DATE_PASSED');
      final row = (await db.query('due_pickups')).single;
      expect(row['status'], 'REQUESTED');
      expect(row['due_date'], '2026-12-31');
      expect(row['moved_from'], isNull);
    },
  );

  test(
    'another refused pickup decision is not put back to Requested',
    () async {
      await extraPickup(status: 'DECLINED');
      await queuePickup('decline');
      await drain('WRONG_STATE');
      expect((await db.query('due_pickups')).single['status'], 'DECLINED');
      expect(OutboundAnswerWarning.refused.value, isNull);
    },
  );
}
