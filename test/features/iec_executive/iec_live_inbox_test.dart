import 'dart:convert';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/mobile_write_validator.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/inbox/model/iec_inbox_data.dart';
import 'package:iec_executive/features/live/iec_live_data.dart';
import 'package:iec_executive/features/live/iec_live_inbox.dart';
import 'package:iec_executive/features/request/model/iec_request_outcome.dart';
import 'package:iec_executive/features/request/model/iec_request_review.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The IEC's Inbox on the phone's own data (outbound SQLite doc, 25 Dec
/// 2026): what a customer sends to its IEC, and the decision on it.
// 2026-12-25 10:00 IST.
final _clock = OutboundClock(now: () => DateTime.utc(2026, 12, 25, 4, 30));
const _me = 'u-iec';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  final l10n = lookupIecLocalizations(const Locale('en'));
  late String path;

  setUpAll(() async {
    await initializeDateFormatting();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'iec_live_inbox_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  tearDownAll(() async {
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  OutboundLiveSession session() => OutboundLiveSession.forTesting(
    actor: const OutboundActor(id: _me, name: 'Nisha Mehta', phone: '900'),
    database: db,
    clock: _clock,
  );

  Future<void> request(
    String id,
    String kind, {
    String status = 'WAITING',
    String assignee = _me,
    String sendTo = 'IEC',
    String details = 'Details',
    String? reason,
    String? summary,
    String? from,
    String? to,
    String? duePickupId,
    String? photo,
    String? reply,
    String raisedAt = '2026-12-24T12:35:12.000Z',
  }) => db.insert('outbound_requests', {
    'id': id,
    'kind': kind,
    'raised_by_id': 'u-source',
    'raised_by_name': 'Riverside Cafe',
    'raised_by_phone': '+919876543240',
    'raised_as': 'SOURCE',
    'send_to': sendTo,
    'assignee_id': assignee,
    'assignee_name': 'Nisha Mehta',
    'source_id': 's-1',
    'source_name': 'Riverside Cafe',
    'due_pickup_id': duePickupId,
    'from_date': from,
    'to_date': to,
    'details': details,
    'reason': reason,
    'photo_url': photo,
    'proposed_summary': summary,
    'status': status,
    'reply': reply,
    'decided_at': status == 'WAITING' ? null : '2026-12-24T13:00:00.000Z',
    'raised_at': raisedAt,
  });

  setUp(() async {
    await db.clearDatabaseOnLogout();
    await db.insert('outbound_sources', {
      'id': 's-1',
      'name': 'Riverside Cafe',
      'status': 'ACTIVE',
      'area_name': 'Adajan',
      'iec_owner_id': _me,
      'contact_name': 'Test Contact',
      'contact_role': 'Owner',
      'contact_phone': '9876543240',
      'address': 'Riverside Road, Surat',
    });
    await db.insert('pickup_schedules', {
      'id': 'sch-1',
      'source_id': 's-1',
      'pattern': 'DAILY',
      'weekdays': '[]',
      'except_weekdays': '[7]',
      'month_days': '[]',
      'nth_weekdays': '[]',
      'slots': '[{"start":"08:00","end":"10:00"}]',
      'starts_on': '2026-12-04',
      'holiday_rule': 'SKIP',
      'allows_extra': 1,
      'summary': 'Every day except Sun, 08:00–10:00',
      'effective_from': '2026-12-04',
    });
    await db.insert('due_pickups', {
      'id': 'p-23',
      'source_id': 's-1',
      'origin': 'SCHEDULE',
      'status': 'SKIPPED',
      'scheduled_for': '2026-12-23',
      'slot_index': 0,
      'source_name': 'Riverside Cafe',
      'due_date': '2026-12-23',
      'window_start': '08:00',
      'window_end': '10:00',
    });
    await request(
      'r-schedule',
      'SCHEDULE_CHANGE',
      reason: 'BUSINESS_HOURS_CHANGED',
      details: 'From January we open at 10 am.',
      summary: 'Every day except Sun, 10:00–12:00, from 5 Jan',
      from: '2027-01-05',
    );
    await request(
      'r-pause',
      'PAUSE_PICKUPS',
      reason: 'CLOSED_OR_RENOVATION',
      details: 'Closed or renovation',
      from: '2027-01-02',
      to: '2027-01-04',
    );
    await request(
      'r-point',
      'PICKUP_POINT_CHANGE',
      details: 'Change the pickup point details',
      summary: 'Mobile: 9825011111',
    );
    await request(
      'r-complaint',
      'COMPLAINT',
      reason: 'MISSED_PICKUP',
      details: 'Nobody came on the 23rd.',
      duePickupId: 'p-23',
      photo: 'https://example.test/a.jpg',
    );
    await request(
      'r-done',
      'PAUSE_PICKUPS',
      status: 'APPROVED',
      reply: 'Noted.',
      from: '2026-12-10',
      to: '2026-12-11',
    );
    // Not for this IEC: never listed.
    await request('r-other', 'SCHEDULE_CHANGE', assignee: 'u-other');
    await request('r-sup', 'COMPLAINT', sendTo: 'SUPERVISOR');
    await db.insert('source_leads', {
      'id': 'l-1',
      'name': 'Hotel Rajdhani',
      'status': 'NEW',
      'contact_name': 'Suresh',
      'contact_phone': '9825000001',
      'address': 'Ring Road, Surat',
      'recommended_by_source_id': 's-1',
      'recommended_by_name': 'Riverside Cafe',
      'created_at': '2026-12-24T10:00:00.000Z',
      'updated_at': '2026-12-24T10:00:00.000Z',
    });
    // Visited already: no longer a recommendation to act on.
    await db.insert('source_leads', {
      'id': 'l-2',
      'name': 'Visited Shop',
      'status': 'FOLLOW_UP',
      'recommended_by_source_id': 's-1',
      'recommended_by_name': 'Riverside Cafe',
      'created_at': '2026-12-20T10:00:00.000Z',
      'updated_at': '2026-12-20T10:00:00.000Z',
    });
  });

  Future<IecInboxData> load() =>
      IecLiveInbox.load(session(), l10n: l10n, locale: 'en');

  Future<Map<String, Object?>> row(String id) async => (await db.rawQuery(
    'SELECT * FROM outbound_requests WHERE id = ?',
    [id],
  )).single;

  test('each tab lists what it counts, only what is sent to me', () async {
    final data = await load();
    expect(data.toApprove.map((r) => r.id), {
      'r-schedule',
      'r-pause',
      'r-point',
    });
    expect(data.complaintList.single.id, 'r-complaint');
    expect(data.doneList.single.id, 'r-done');
    expect(data.recommendationList.single.name, 'Hotel Rajdhani');
    expect(data.complaints, 1);
    expect(data.recommendations, 1);
    expect(data.done, 1);
    expect(data.escalations, 0);
  });

  test('a schedule change: now and asked for, with its reason', () async {
    final request = (await load()).toApprove.firstWhere(
      (r) => r.id == 'r-schedule',
    );
    expect(request.kind, IecRequestKind.scheduleChange);
    expect(request.sourceName, 'Riverside Cafe');
    expect(request.detail, 'Every day except Sun, 10:00–12:00, from 5 Jan');
    expect(request.status, IecInboxStatus.waiting);
    expect(request.review.askedBy, 'Riverside Cafe · +919876543240');
    // 12:35 UTC is 6:05 pm in India.
    expect(request.review.sentAt, DateTime(2026, 12, 24, 18, 5));
    final change = request.review.change as IecValueChange;
    expect(change.now, 'Every day except Sun, 08:00–10:00');
    expect(change.askedFor, 'Every day except Sun, 10:00–12:00, from 5 Jan');
    expect(change.reason, 'Business hours changed');
    expect(change.note, 'From January we open at 10 am.');
    expect(change.from, DateTime(2027, 1, 5));
  });

  test('a pause and a pickup point change in words', () async {
    final data = await load();
    final pause =
        data.toApprove.firstWhere((r) => r.id == 'r-pause').review.change
            as IecValueChange;
    expect(pause.now, 'No pause now');
    expect(pause.askedFor, 'Sat 2 Jan – Mon 4 Jan');
    expect(pause.reason, 'Closed or renovation');
    // The details only repeat the reason: not shown twice.
    expect(pause.note, isNull);

    final point = data.toApprove.firstWhere((r) => r.id == 'r-point');
    expect(point.kind, IecRequestKind.pointDetails);
    final change = point.review.change as IecValueChange;
    expect(
      change.now,
      'Test Contact · Owner\n9876543240\nRiverside Road, Surat\nAdajan',
    );
    expect(change.askedFor, 'Mobile: 9825011111');
  });

  test('a complaint: what it is about, its pickup and its photo', () async {
    final complaint = (await load()).complaintList.single;
    expect(complaint.kind, IecRequestKind.complaint);
    final change = complaint.review.change as IecComplaintChange;
    expect(change.about, 'Missed pickup');
    expect(change.details, 'Nobody came on the 23rd.');
    expect(change.pickup, 'Wed 23 Dec, 08:00–10:00');
    expect(change.hasPhoto, isTrue);
  });

  test(
    'Home counts what waits for me, and a lead says who suggested it',
    () async {
      final live = await IecLiveData.load(session());
      expect(live.home.inbox.toApprove, 3);
      expect(live.home.inbox.complaints, 1);
      final lead = live.visits.leads.firstWhere((l) => l.id == 'l-1');
      expect(lead.recommendedBy, 'Riverside Cafe');
    },
  );

  test('approve: the row is decided and the write is queued', () async {
    final live = session();
    final request = (await load()).toApprove.firstWhere(
      (r) => r.id == 'r-pause',
    );
    await IecLiveInbox.decide(live, request, IecRequestOutcome.approved, null);

    final saved = await row('r-pause');
    expect(saved['status'], 'APPROVED');
    expect(saved['decided_by_name'], 'Nisha Mehta');
    expect(saved['sync_state'], 'pending');
    final sent = (await db.rawQuery(
      'SELECT method, path, body FROM outbox',
    )).single;
    expect(sent['method'], 'POST');
    expect(sent['path'], '/outbound-requests/r-pause/decide');
    expect(jsonDecode(sent['body']! as String), {
      'decision': 'APPROVE',
      'reply': null,
    });

    // It left To approve and counts under Done.
    final after = await load();
    expect(after.toApprove.map((r) => r.id), isNot(contains('r-pause')));
    expect(after.doneList.map((r) => r.id), contains('r-pause'));
    expect(
      after.doneList.firstWhere((r) => r.id == 'r-pause').status,
      IecInboxStatus.approved,
    );
  });

  test('decline needs a reply; with one it is saved', () async {
    final live = session();
    final request = (await load()).toApprove.firstWhere(
      (r) => r.id == 'r-schedule',
    );
    await expectLater(
      IecLiveInbox.decide(live, request, IecRequestOutcome.declined, '  '),
      throwsA(isA<LocalWriteValidationException>()),
    );
    expect((await row('r-schedule'))['status'], 'WAITING');

    await IecLiveInbox.decide(
      live,
      request,
      IecRequestOutcome.declined,
      'The route is full at 10.',
    );
    final saved = await row('r-schedule');
    expect(saved['status'], 'DECLINED');
    expect(saved['reply'], 'The route is full at 10.');
  });

  test('a complaint is answered, never approved; other kinds are never '
      'answered', () async {
    final live = session();
    final data = await load();
    final complaint = data.complaintList.single;
    await expectLater(
      IecLiveInbox.decide(live, complaint, IecRequestOutcome.approved, null),
      throwsA(isA<LocalWriteValidationException>()),
    );
    await expectLater(
      IecLiveInbox.decide(
        live,
        data.toApprove.first,
        IecRequestOutcome.answered,
        'Sorry.',
      ),
      throwsA(isA<LocalWriteValidationException>()),
    );
    expect(await db.rawQuery('SELECT seq FROM outbox'), isEmpty);

    await IecLiveInbox.decide(
      live,
      complaint,
      IecRequestOutcome.answered,
      'Sorry, the van was in the garage.',
    );
    final saved = await row('r-complaint');
    expect(saved['status'], 'ANSWERED');
    expect(saved['reply'], 'Sorry, the van was in the garage.');
    expect(
      jsonDecode(
        (await db.rawQuery('SELECT body FROM outbox')).single['body']!
            as String,
      ),
      {'decision': 'ANSWER', 'reply': 'Sorry, the van was in the garage.'},
    );
  });

  test('a request already decided cannot be decided again', () async {
    final live = session();
    final done = (await load()).doneList.single;
    await expectLater(
      IecLiveInbox.decide(live, done, IecRequestOutcome.approved, null),
      throwsA(isA<LocalWriteValidationException>()),
    );
  });
}
