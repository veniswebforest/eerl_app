import 'package:iec_executive/features/my_requests/model/iec_my_request.dart';
import 'dart:convert';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/mobile_write_validator.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/approval/model/iec_approval_request.dart';
import 'package:iec_executive/features/live/iec_live_requests.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Ask for approval on the phone's own data: the pickup points offered and
/// the request saved with the main app's write.
// 2026-11-27 10:00 IST.
final _clock = OutboundClock(now: () => DateTime.utc(2026, 11, 27, 4, 30));
const _me = 'u-iec';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  final l10n = lookupIecLocalizations(const Locale('en'));
  late String path;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'iec_live_requests_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  tearDownAll(() async {
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  setUp(() async {
    await db.clearDatabaseOnLogout();
    await db.setSyncMeta('outbound_collection_head_id', 'u-head');
    await db.setSyncMeta('outbound_collection_head_name', 'Arvind Desai');
    await db.insert('outbound_sources', {
      'id': 's-1',
      'name': 'Krishna Kirana Store',
      'status': 'ACTIVE',
      'area_name': 'Adajan',
      'iec_owner_id': _me,
      'pickup_supervisor_id': 'u-sup',
      'pickup_supervisor_name': 'Kiran Shah',
    });
    // Looked after by me, with no Pickup Supervisor yet.
    await db.insert('outbound_sources', {
      'id': 's-2',
      'name': 'Hotel Sagar',
      'status': 'PAUSED',
      'area_name': 'Vesu',
      'iec_owner_id': _me,
    });
    // Another IEC's pickup point is never offered.
    await db.insert('outbound_sources', {
      'id': 's-3',
      'name': 'Someone else',
      'status': 'ACTIVE',
      'iec_owner_id': 'u-other',
    });
  });

  OutboundLiveSession session() => OutboundLiveSession.forTesting(
    actor: const OutboundActor(id: _me, name: 'Nisha Mehta', phone: '900'),
    database: db,
    clock: _clock,
  );

  Future<Map<String, Object?>> request(String id) async => (await db.rawQuery(
    'SELECT * FROM outbound_requests WHERE id = ?',
    [id],
  )).single;

  Future<Map<String, Object?>> queued(String id) async {
    final row = (await db.rawQuery(
      'SELECT method, path, body, kind FROM outbox WHERE entity_id = ?',
      [id],
    )).single;
    expect(row['method'], 'PUT');
    expect(row['path'], '/outbound-requests/$id');
    expect(row['kind'], 'outbound_request');
    return Map<String, Object?>.from(jsonDecode(row['body']! as String) as Map);
  }

  test('the form offers my pickup points, each with its supervisor', () async {
    final points = await IecLiveRequests.points(session());
    expect(points.map((point) => point.id), ['s-2', 's-1']);
    final store = points.last;
    expect(store.label, 'Krishna Kirana Store · Adajan');
    expect(store.supervisorName, 'Kiran Shah');
    expect(store.supervisorId, 'u-sup');
    expect(points.first.supervisorName, '');
  });

  test(
    'a request to the Pickup Supervisor is stored pending and queued',
    () async {
      final live = session();
      final store = (await IecLiveRequests.points(live)).last;
      final id = await IecLiveRequests.save(
        live,
        IecApprovalRequest(
          point: store,
          sendTo: IecSendTo.supervisor,
          kind: IecApprovalKind.scheduleChange,
          from: DateTime(2026, 11, 30),
          // A last day typed for another kind is not sent.
          to: DateTime(2026, 12, 5),
          details: '  Please add Mon and Thu.  ',
        ),
        l10n,
      );

      final row = await request(id);
      expect(row['kind'], 'SCHEDULE_CHANGE');
      expect(row['raised_by_id'], _me);
      expect(row['raised_as'], 'IEC');
      expect(row['send_to'], 'SUPERVISOR');
      // Who has it until the server's row arrives.
      expect(row['assignee_id'], 'u-sup');
      expect(row['assignee_name'], 'Kiran Shah');
      expect(row['source_id'], 's-1');
      expect(row['source_name'], 'Krishna Kirana Store');
      expect(row['from_date'], '2026-11-30');
      expect(row['to_date'], isNull);
      expect(row['details'], 'Please add Mon and Thu.');
      expect(row['status'], 'WAITING');
      expect(row['sync_state'], 'pending');

      final body = await queued(id);
      expect(body['kind'], 'SCHEDULE_CHANGE');
      expect(body['sendTo'], 'SUPERVISOR');
      expect(body['sourceId'], 's-1');
      expect(body['fromDate'], '2026-11-30');
      expect(body.containsKey('toDate'), isFalse);
      expect(body['details'], 'Please add Mon and Thu.');
      expect(body['raisedAt'], isNotNull);
    },
  );

  test('a pause to the Collection Head carries its last day', () async {
    final live = session();
    final hotel = (await IecLiveRequests.points(live)).first;
    final id = await IecLiveRequests.save(
      live,
      IecApprovalRequest(
        point: hotel,
        sendTo: IecSendTo.collectionHead,
        kind: IecApprovalKind.pausePickups,
        from: DateTime(2026, 12, 1),
        to: DateTime(2026, 12, 5),
        details: 'Closed for repairs.',
      ),
      l10n,
    );

    final row = await request(id);
    expect(row['send_to'], 'COLLECTION_HEAD');
    expect(row['assignee_id'], 'u-head');
    expect(row['assignee_name'], 'Arvind Desai');
    expect(row['from_date'], '2026-12-01');
    expect(row['to_date'], '2026-12-05');
    final body = await queued(id);
    expect(body['sendTo'], 'COLLECTION_HEAD');
    expect(body['toDate'], '2026-12-05');
  });

  test(
    'a pickup point with no Pickup Supervisor cannot be sent to one',
    () async {
      final live = session();
      final hotel = (await IecLiveRequests.points(live)).first;
      await expectLater(
        IecLiveRequests.save(
          live,
          IecApprovalRequest(
            point: hotel,
            sendTo: IecSendTo.supervisor,
            kind: IecApprovalKind.other,
            from: DateTime(2026, 12, 1),
            details: 'Who looks after this one?',
          ),
          l10n,
        ),
        throwsA(
          isA<LocalWriteValidationException>().having(
            (error) => error.message,
            'message',
            contains('no Pickup Supervisor'),
          ),
        ),
      );
      expect(await db.rawQuery('SELECT id FROM outbound_requests'), isEmpty);
      expect(await db.rawQuery('SELECT seq FROM outbox'), isEmpty);
    },
  );

  test(
    'a pause that starts before today is refused before it is saved',
    () async {
      final live = session();
      final store = (await IecLiveRequests.points(live)).last;
      await expectLater(
        IecLiveRequests.save(
          live,
          IecApprovalRequest(
            point: store,
            sendTo: IecSendTo.supervisor,
            kind: IecApprovalKind.pausePickups,
            from: DateTime(2026, 11, 26),
            details: 'Late.',
          ),
          l10n,
        ),
        throwsA(isA<LocalWriteValidationException>()),
      );
      expect(await db.rawQuery('SELECT id FROM outbound_requests'), isEmpty);
    },
  );

  group('My requests', () {
    Future<void> seed(
      String id, {
      String status = 'WAITING',
      String sendTo = 'SUPERVISOR',
      String? assignee = 'Kiran Shah',
      int followUps = 0,
      String? lastFollowUp,
      String? reply,
      String raisedBy = _me,
      String raisedAt = '2026-11-20T05:00:00.000Z',
    }) => db.insert('outbound_requests', {
      'id': id,
      'kind': 'SCHEDULE_CHANGE',
      'raised_by_id': raisedBy,
      'raised_by_name': 'Nisha Mehta',
      'raised_as': 'IEC',
      'send_to': sendTo,
      'assignee_name': assignee,
      'source_id': 's-1',
      'source_name': 'Krishna Kirana Store',
      'from_date': '2026-11-30',
      'details': 'Please add Mon and Thu.',
      'status': status,
      'reply': reply,
      'follow_ups': followUps,
      'last_follow_up_at': lastFollowUp,
      'raised_at': raisedAt,
    });

    test('are read from the phone, waiting first, only my own', () async {
      await seed(
        'r-done',
        status: 'APPROVED',
        reply: 'Done from Monday.',
        raisedAt: '2026-11-25T05:00:00.000Z',
      );
      await seed(
        'r-wait',
        followUps: 2,
        lastFollowUp: '2026-11-26T05:00:00.000Z',
      );
      await seed('r-office', sendTo: 'COLLECTION_HEAD', assignee: null);
      await seed('r-other', raisedBy: 'u-other');
      // Followed up today already. "Today" in that check is the phone's
      // real day (the query reads the clock itself), so the real time.
      await seed(
        'r-today',
        followUps: 1,
        lastFollowUp: DateTime.now().toUtc().toIso8601String(),
        raisedAt: '2026-11-19T20:00:00.000Z',
      );

      final data = await IecLiveRequests.myRequests(session());
      expect(data.today, DateTime(2026, 11, 27));
      expect(data.collectionHeadName, 'Arvind Desai');
      final byId = {for (final r in data.requests) r.id: r};
      expect(byId.keys, isNot(contains('r-other')));
      expect(data.requests.last.id, 'r-done');

      final waiting = byId['r-wait']!;
      expect(waiting.kind, IecApprovalKind.scheduleChange);
      expect(waiting.pointName, 'Krishna Kirana Store');
      expect(waiting.summary, 'Please add Mon and Thu.');
      expect(waiting.status, IecRequestStatus.waiting);
      expect(waiting.sentTo, IecSendTo.supervisor);
      expect(waiting.receiverName, 'Kiran Shah');
      expect(waiting.sentOn, DateTime(2026, 11, 20));
      expect(waiting.followUps, 2);
      expect(waiting.followedUpToday, isFalse);

      expect(byId['r-today']!.followedUpToday, isTrue);
      // 20:00 UTC on the 19th is the 20th in India.
      expect(byId['r-today']!.sentOn, DateTime(2026, 11, 20));
      expect(byId['r-office']!.sentTo, IecSendTo.collectionHead);
      expect(byId['r-office']!.receiverName, '');
      expect(byId['r-done']!.status, IecRequestStatus.approved);
      expect(byId['r-done']!.reply, 'Done from Monday.');
    });

    test(
      'a follow-up is saved and queued; a second one today is refused',
      () async {
        await seed(
          'r-wait',
          followUps: 2,
          lastFollowUp: '2026-11-26T05:00:00.000Z',
        );
        // The real clock: the once-a-day check reads the phone's own day.
        final live = OutboundLiveSession.forTesting(
          actor: const OutboundActor(
            id: _me,
            name: 'Nisha Mehta',
            phone: '900',
          ),
          database: db,
          clock: OutboundClock(),
        );
        var request = (await IecLiveRequests.myRequests(live)).requests.single;
        await IecLiveRequests.followUp(live, request);

        final row = await IecLiveRequestsTest.row(db, 'r-wait');
        expect(row['follow_ups'], 3);
        expect(row['sync_state'], 'pending');
        final sent = await db.rawQuery(
          'SELECT method, path FROM outbox ORDER BY seq',
        );
        expect(sent.single['method'], 'POST');
        expect(sent.single['path'], '/outbound-requests/r-wait/follow-up');

        request = (await IecLiveRequests.myRequests(live)).requests.single;
        expect(request.followUps, 3);
        expect(request.followedUpToday, isTrue);
        await expectLater(
          IecLiveRequests.followUp(live, request),
          throwsA(isA<LocalWriteValidationException>()),
        );
      },
    );

    test(
      'escalate after 3 follow-ups goes up; before that it is refused',
      () async {
        await db.setSyncMeta('supervisor_name', 'Arvind Desai');
        await seed(
          'r-wait',
          followUps: 2,
          lastFollowUp: '2026-11-26T05:00:00.000Z',
        );
        final live = session();
        var request = (await IecLiveRequests.myRequests(live)).requests.single;
        await expectLater(
          IecLiveRequests.escalate(live, request),
          throwsA(isA<LocalWriteValidationException>()),
        );

        await db.rawUpdate("UPDATE outbound_requests SET follow_ups = 3");
        await IecLiveRequests.escalate(live, request);
        final row = await IecLiveRequestsTest.row(db, 'r-wait');
        expect(row['send_to'], 'COLLECTION_HEAD');
        expect(row['assignee_name'], 'Arvind Desai');
        expect(row['escalated_at'], isNotNull);
        expect(
          (await db.rawQuery('SELECT path FROM outbox')).single['path'],
          '/outbound-requests/r-wait/escalate',
        );

        request = (await IecLiveRequests.myRequests(live)).requests.single;
        expect(request.sentTo, IecSendTo.collectionHead);
        expect(request.receiverName, 'Arvind Desai');
      },
    );
  });
}

abstract final class IecLiveRequestsTest {
  static Future<Map<String, Object?>> row(AppDatabase db, String id) async =>
      (await db.rawQuery('SELECT * FROM outbound_requests WHERE id = ?', [
        id,
      ])).single;
}
