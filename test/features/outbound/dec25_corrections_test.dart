import 'dart:convert';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/mobile_write_validator.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The docs' two 25 Dec 2026 correction entries: extra pickup requests
/// under Approval requests, "Not answered" for the customer, a lead's save
/// that keeps who recommended it, and an approved schedule still to start.
// 2026-12-25 10:00 IST.
final _clock = OutboundClock(now: () => DateTime.utc(2026, 12, 25, 4, 30));
const _me = 'u-me';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'dec25_corrections_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  tearDownAll(() async {
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  setUp(() => db.clearDatabaseOnLogout());

  OutboundLiveSession session() => OutboundLiveSession.forTesting(
    actor: const OutboundActor(id: _me, name: 'Kiran Shah', phone: '900'),
    database: db,
    clock: _clock,
  );

  Future<void> due(
    String id,
    String date, {
    String status = 'REQUESTED',
    String? decidedAt,
    String? declineReason,
    String? windowStart,
    String? windowEnd,
    double? kg,
    String? note,
  }) => db.insert('due_pickups', {
    'id': id,
    'source_id': 's-1',
    'source_name': 'Riverside Cafe',
    'origin': 'EXTRA',
    'status': status,
    'scheduled_for': date,
    'slot_index': 0,
    'due_date': date,
    'window_start': windowStart,
    'window_end': windowEnd,
    'expected_qty_kg': kg,
    'note': note,
    'requested_by_name': 'Riverside Cafe',
    'pickup_supervisor_id': _me,
    'decided_at': decidedAt,
    'decline_reason': declineReason,
    'updated_at': '2026-12-24T06:00:00.000Z',
  });

  Future<void> sourcePickup(
    String id,
    String date, {
    String state = 'REQUESTED',
    String origin = 'EXTRA',
  }) => db.insert('source_pickups', {
    'id': id,
    'source_id': 's-1',
    'origin': origin,
    'state': state,
    'due_date': date,
    'scheduled_for': date,
    'skip_reasons': '[]',
    'weight_approved': 0,
    'photo_urls': '[]',
    'updated_at': '2026-12-20T06:00:00.000Z',
  });

  group('Approval requests (Pickup Supervisor)', () {
    test('To approve carries what an extra pickup card shows, and whether '
        'its day has passed', () async {
      await due(
        'x-new',
        '2026-12-27',
        windowStart: '11:00',
        windowEnd: '12:00',
        kg: 80,
        note: 'Festival waste',
      );
      await due('x-late', '2026-12-23');
      await db.insert('outbound_requests', {
        'id': 'r-1',
        'kind': 'ENTRY_CORRECTION',
        'raised_by_id': 'u-driver',
        'raised_by_name': 'Ravi',
        'raised_as': 'DRIVER',
        'send_to': 'SUPERVISOR',
        'assignee_id': _me,
        'details': '50 kg, not 60',
        'status': 'WAITING',
        'raised_at': '2026-12-25T03:00:00.000Z',
      });

      final rows = await session().queries.approvalRequests(toApprove: true);
      final byId = {for (final r in rows) r['id']: r};
      expect(byId.keys, containsAll(['x-new', 'x-late', 'r-1']));

      final fresh = byId['x-new']!;
      expect(fresh['what'], 'EXTRA_PICKUP');
      expect(fresh['status'], 'WAITING');
      expect(fresh['from_date'], '2026-12-27');
      expect(fresh['window_start'], '11:00');
      expect(fresh['window_end'], '12:00');
      expect(fresh['expected_qty_kg'], 80);
      expect(fresh['details'], 'Festival waste');
      expect(fresh['raised_by_name'], 'Riverside Cafe');
      expect(fresh['day_passed'], 0);
      // The day went by unanswered: only Decline is offered.
      expect(byId['x-late']!['day_passed'], 1);
      expect(byId['r-1']!['day_passed'], 0);

      final waiting = await session().queries.extraPickupRequests();
      expect(
        {for (final r in waiting) r['id']: r['day_passed']},
        {'x-late': 1, 'x-new': 0},
      );
      // Home's Approvals count has all three.
      expect((await session().queries.supervisorAttention())!['approvals'], 3);
    });

    test(
      'Done has what I accepted or declined, not what I added myself',
      () async {
        await due(
          'x-yes',
          '2026-12-26',
          status: 'DUE',
          decidedAt: '2026-12-24T07:00:00.000Z',
        );
        await due(
          'x-no',
          '2026-12-26',
          status: 'DECLINED',
          decidedAt: '2026-12-24T08:00:00.000Z',
          declineReason: 'No vehicle that day',
        );
        // Added by the supervisor: never asked, never decided.
        await due('x-mine', '2026-12-26', status: 'DUE');
        await due('x-wait', '2026-12-27');

        final rows = await session().queries.approvalRequests(toApprove: false);
        // The latest answer first.
        expect(rows.map((r) => r['id']), ['x-no', 'x-yes']);
        expect(rows.first['status'], 'DECLINED');
        expect(rows.first['reply'], 'No vehicle that day');
        expect(rows.last['status'], 'APPROVED');
      },
    );
  });

  group('The customer', () {
    test(
      'an extra pickup whose day went by unanswered reads Not answered',
      () async {
        await sourcePickup('p-late', '2026-12-23');
        await sourcePickup('p-new', '2026-12-27');
        await sourcePickup('p-no', '2026-12-22', state: 'DECLINED');
        await sourcePickup(
          'p-missed',
          '2026-12-22',
          state: 'SCHEDULED',
          origin: 'SCHEDULE',
        );

        final asks = await session().queries.sourceExtraAsks();
        expect(
          {for (final r in asks) r['id']: r['words']},
          {'p-late': 'Not answered', 'p-new': 'Waiting', 'p-no': 'Declined'},
        );

        final past = await session().queries.sourcePastPickups();
        expect(
          {for (final r in past) r['id']: r['words']},
          {'p-late': 'Not answered', 'p-no': null, 'p-missed': 'Not collected'},
        );
      },
    );

    test('an approved schedule change that has not started yet', () async {
      Future<void> change(String id, String status, String from) =>
          db.insert('outbound_requests', {
            'id': id,
            'kind': 'SCHEDULE_CHANGE',
            'raised_by_id': _me,
            'raised_by_name': 'Riverside Cafe',
            'raised_as': 'SOURCE',
            'send_to': 'IEC',
            'details': '',
            'proposed_summary': 'Summary $id',
            'from_date': from,
            'status': status,
            'raised_at': '2026-12-20T06:00:00.000Z',
          });
      expect(await session().queries.sourceScheduleToCome(), isNull);
      await change('old', 'APPROVED', '2026-12-20');
      await change('waiting', 'WAITING', '2026-12-28');
      expect(await session().queries.sourceScheduleToCome(), isNull);
      await change('later', 'APPROVED', '2027-01-05');
      await change('soon', 'APPROVED', '2026-12-29');
      final row = (await session().queries.sourceScheduleToCome())!;
      expect(row['proposed_summary'], 'Summary soon');
      expect(row['from_date'], '2026-12-29');
    });
  });

  group('A lead (IEC)', () {
    test('editing it keeps who recommended it, what it became, its role and '
        'its first date', () async {
      await db.insert('source_leads', {
        'id': 'l-1',
        'name': 'Old name',
        'contact_role': 'Owner',
        'status': 'NEW',
        'converted_source_id': null,
        'recommended_by_source_id': 's-9',
        'recommended_by_name': 'Shree Sai Dairy',
        'created_at': '2026-12-01T06:00:00.000Z',
        'updated_at': '2026-12-01T06:00:00.000Z',
      });
      final live = session();
      await live.writes.saveLead(
        id: 'l-1',
        name: 'New name',
        contactPhone: '9876543210',
        nextFollowUpOn: '2026-12-30',
      );
      final row = (await db.rawQuery(
        "SELECT * FROM source_leads WHERE id = 'l-1'",
      )).single;
      expect(row['name'], 'New name');
      expect(row['next_follow_up_on'], '2026-12-30');
      expect(row['recommended_by_source_id'], 's-9');
      expect(row['recommended_by_name'], 'Shree Sai Dairy');
      expect(row['contact_role'], 'Owner');
      expect(row['created_at'], '2026-12-01T06:00:00.000Z');
      expect(row['sync_state'], 'pending');
      // Still new: it is still under the Inbox's Recommendations.
      expect((await live.queries.iecRecommendations()).map((r) => r['id']), [
        'l-1',
      ]);

      // A second edit before it is sent replaces the queued save.
      await live.writes.saveLead(
        id: 'l-1',
        name: 'Newest name',
        contactRole: 'Manager',
      );
      final sent = await db.rawQuery(
        "SELECT body FROM outbox WHERE entity = 'source_leads'",
      );
      final body = jsonDecode(sent.single['body']! as String) as Map;
      expect(body['name'], 'Newest name');
      expect(body['contactRole'], 'Manager');
      expect(
        (await db.rawQuery(
          "SELECT contact_role FROM source_leads WHERE id = 'l-1'",
        )).single['contact_role'],
        'Manager',
      );
    });

    test('half a map pin is refused before saving (PIN_INCOMPLETE)', () async {
      await expectLater(
        session().writes.saveLead(id: 'l-3', name: 'Half pin', lat: 21.17),
        throwsA(isA<LocalWriteValidationException>()),
      );
      expect(
        await db.rawQuery("SELECT 1 FROM source_leads WHERE id = 'l-3'"),
        isEmpty,
      );
      await session().writes.saveLead(
        id: 'l-3',
        name: 'Whole pin',
        lat: 21.17,
        lng: 72.83,
      );
      expect(
        (await db.rawQuery(
          "SELECT lng FROM source_leads WHERE id = 'l-3'",
        )).single['lng'],
        72.83,
      );
    });

    test('a new lead is saved with its role', () async {
      await session().writes.saveLead(
        id: 'l-2',
        name: 'Fresh Bakery',
        contactRole: 'Owner',
      );
      final row = (await db.rawQuery(
        "SELECT * FROM source_leads WHERE id = 'l-2'",
      )).single;
      expect(row['contact_role'], 'Owner');
      expect(row['recommended_by_source_id'], isNull);
      expect(row['created_at'], isNotNull);
    });
  });
}
