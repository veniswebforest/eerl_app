import 'package:customer/features/account/model/customer_account.dart';
import 'package:customer/features/collection/model/customer_collection.dart';
import 'package:customer/features/live/customer_live_data.dart';
import 'package:customer/features/pickups/model/customer_pickup_record.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// What the Customer's screens show from the phone's own rows.
// 2026-10-22 10:00 IST.
final _clock = OutboundClock(now: () => DateTime.utc(2026, 10, 22, 4, 30));
const _me = 'u-source';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  final l10n = lookupCustomerLocalizations(const Locale('en'));
  late String path;

  setUpAll(() async {
    // In the app the Material localisations load these.
    await initializeDateFormatting();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'customer_live_data_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  tearDownAll(() async {
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  OutboundLiveSession session() => OutboundLiveSession.forTesting(
    actor: const OutboundActor(
      id: _me,
      name: 'Rakesh Shah',
      phone: '9876543214',
    ),
    database: db,
    clock: _clock,
  );

  Future<void> pickup(
    String id,
    String due, {
    String state = 'SCHEDULED',
    String origin = 'SCHEDULE',
    double? totalKg,
    String skipReasons = '[]',
    String? skipNote,
    String? cancelReason,
    double? expectedKg,
  }) => db.insert('source_pickups', {
    'id': id,
    'source_id': 'src-1',
    'origin': origin,
    'state': state,
    'due_date': due,
    'scheduled_for': due,
    'window_start': '08:00',
    'window_end': '10:00',
    'expected_qty_kg': expectedKg,
    'skip_reasons': skipReasons,
    'skip_note': skipNote,
    'cancel_reason': cancelReason,
    'collected_at': state == 'COLLECTED' ? '${due}T03:12:00.000Z' : null,
    'total_kg': totalKg,
    'weight_approved': state == 'COLLECTED' ? 1 : 0,
    'photo_urls': state == 'COLLECTED' ? '["a", "b"]' : '[]',
    'updated_at': '${due}T04:00:00.000Z',
  });

  Future<void> request(
    String id,
    String kind, {
    String status = 'WAITING',
    String sendTo = 'IEC',
    String? assignee = 'Nisha Mehta',
    String details = 'Details',
    String? reason,
    String? summary,
    String? pickupId,
    String? from,
    String? to,
    int followUps = 0,
    String? reply,
    String? decidedBy,
  }) => db.insert('outbound_requests', {
    'id': id,
    'kind': kind,
    'raised_by_id': _me,
    'raised_by_name': 'Rakesh Shah',
    'raised_as': 'SOURCE',
    'send_to': sendTo,
    'assignee_name': assignee,
    'source_id': 'src-1',
    'source_name': 'Shree Sai Dairy',
    'due_pickup_id': pickupId,
    'from_date': from,
    'to_date': to,
    'details': details,
    'reason': reason,
    'proposed_summary': summary,
    'status': status,
    'reply': reply,
    'decided_by_name': decidedBy,
    'follow_ups': followUps,
    'last_follow_up_at': followUps == 0 ? null : '2026-10-18T05:00:00.000Z',
    'raised_at': '2026-10-16T05:00:00.000Z',
  });

  setUp(() async {
    await db.clearDatabaseOnLogout();
    await db.setSyncMeta('outbound_collection_head_name', 'Meera Desai');
    await db.insert('source_profile', {
      'id': 'src-1',
      'name': 'Shree Sai Dairy',
      'status': 'ACTIVE',
      'category': 'Dairy',
      'material_mode': 'SORTED',
      'items':
          '[{"itemId": "item-1", "name": "Milk pouch"}, '
          '{"itemId": "item-2", "name": "Cardboard"}]',
      'schedule_summary': 'Every Mon, Wed and Fri, 08:00–10:00',
      'allows_extra': 1,
      'city': 'Surat',
      'area': 'Adajan',
      'zone': 'South East',
      'address': 'U 9, 10, Siddhgiri Tower',
      'lat': 21.1959,
      'lng': 72.7933,
      'contact_name': 'Rakesh Shah',
      'contact_role': 'Manager',
      'contact_phone': '9876543214',
      'login_email': 'manager@example.test',
      'registered_on': '2026-03-12',
      'agreement_ends_on': '2027-03-31',
      'iec_name': 'Nisha Mehta',
      'iec_phone': '9825011223',
      'supervisor_name': 'Kiran Shah',
      'supervisor_phone': '9876543210',
      'route_name': 'Adajan Morning route',
      'vehicle_number': 'GJ-05-AB-1234',
      'signed_in_with': 'PHONE',
    });
  });

  Future<dynamic> load() =>
      CustomerLiveData.load(session(), l10n: l10n, locale: 'en');

  test(
    'before any download the screens are empty, never sample data',
    () async {
      await db.clearDatabaseOnLogout();
      final data = await load();
      expect(data.pickupPointName, '');
      expect(data.pickups, isEmpty);
      expect(data.requests, isEmpty);
      expect(data.notices, isEmpty);
      expect(data.nextPickup, isNull);
      expect(data.today, DateTime(2026, 10, 22));
    },
  );

  test('the pickup point, its people and how the customer signed in', () async {
    final data = await load();
    expect(data.pickupPointName, 'Shree Sai Dairy');
    expect(data.scheduleSummary, 'Every Mon, Wed and Fri, 8–10 am');
    expect(data.area, 'Adajan');
    expect(data.city, 'Surat');
    expect(data.iecName, 'Nisha Mehta');
    expect(data.supervisorName, 'Kiran Shah');
    final point = data.point as CustomerPickupPoint;
    expect(point.category, 'Dairy');
    expect(point.materialMode, 'Sorted');
    expect(point.materialSummary, 'Sorted: Milk pouch, Cardboard');
    expect(point.registeredOn, DateTime(2026, 3, 12));
    expect(point.agreementTill, DateTime(2027, 3, 31));
    expect(point.usualVehicle, 'GJ-05-AB-1234');
    expect(point.addressLine, 'U 9, 10, Siddhgiri Tower');
    expect(point.signedInWith, '9876543214');
    expect(point.collectionHeadName, 'Meera Desai');

    await db.rawUpdate("UPDATE source_profile SET signed_in_with = 'EMAIL'");
    expect((await load()).point.signedInWith, 'manager@example.test');
  });

  test('upcoming and past pickups, with their words', () async {
    await db.insert('items', {
      'id': 'item-1',
      'name': 'Milk pouch',
      'category_name': 'Plastic',
      'material_type': 'RM',
      'unit_code': 'KG',
      'unit_name': 'Kilogram',
      'is_active': 1,
    });
    await pickup('p-23', '2026-10-23');
    await pickup('p-24', '2026-10-24', origin: 'EXTRA', expectedKg: 80);
    await pickup('p-25', '2026-10-25', origin: 'EXTRA', state: 'REQUESTED');
    await pickup('p-21', '2026-10-21', state: 'COLLECTED', totalKg: 18.5);
    await pickup('p-20', '2026-10-20');
    await pickup(
      'p-14',
      '2026-10-14',
      state: 'SKIPPED',
      skipReasons: '["VEHICLE_UNAVAILABLE", "OTHER"]',
      skipNote: 'We will come tomorrow',
    );
    await pickup(
      'p-12',
      '2026-10-12',
      state: 'CANCELLED',
      cancelReason: 'Warehouse holiday',
    );
    await db.insert('source_pickup_items', {
      'id': 'pi-1',
      'pickup_id': 'p-21',
      'item_id': 'item-1',
      'quantity': 18.5,
      'unit': 'KG',
      'sort_order': 0,
    });
    await request(
      'r-1',
      'ENTRY_CORRECTION',
      status: 'APPROVED',
      sendTo: 'SUPERVISOR',
      pickupId: 'p-21',
      reply: 'Corrected',
      decidedBy: 'Kiran Shah',
    );

    final data = await load();
    final byId = {for (final CustomerPickupRecord r in data.pickups) r.id: r};
    expect(byId['p-23']!.state, CustomerPickupState.scheduled);
    expect(byId['p-24']!.state, CustomerPickupState.confirmed);
    expect(byId['p-24']!.expectedKg, 80);
    expect(byId['p-25']!.state, CustomerPickupState.requested);
    // Scheduled, and its day has passed.
    expect(byId['p-20']!.state, CustomerPickupState.notCollected);
    expect(byId['p-12']!.state, CustomerPickupState.cancelled);
    expect(byId['p-12']!.skipReason, 'Warehouse holiday');

    final collected = byId['p-21']!;
    expect(collected.state, CustomerPickupState.collected);
    expect(collected.items.single.name, 'Milk pouch');
    expect(collected.totalKg, 18.5);
    expect(collected.photos, 2);
    // The pictures themselves, to draw and to open.
    expect(collected.photoUrls, ['a', 'b']);
    // 03:12 UTC is 8:42 am in India.
    expect(collected.collectedAt, DateTime(2026, 10, 21, 8, 42));
    expect(collected.asks.single.weightCorrected, isTrue);
    expect(collected.asks.single.text, 'Kiran Shah: “Corrected”');

    final skipped = byId['p-14']!;
    expect(skipped.state, CustomerPickupState.skipped);
    expect(skipped.skipReason, 'No vehicle was available · Other reason');
    expect(skipped.skipNote, 'We will come tomorrow');
    // The soonest scheduled pickup after it.
    expect(skipped.nextDate, DateTime(2026, 10, 23));

    expect(data.nextPickup!.date, DateTime(2026, 10, 23));
    expect(data.nextPickup!.vehicleNumber, 'GJ-05-AB-1234');
    expect(data.lastPickup!.kg, 18.5);
    expect(data.recentPickups.first.id, 'p-21');
    expect(data.recentPickups.first.outcome, 'Collected');
  });

  test('requests: titles, who has it, follow-ups and replies', () async {
    await request(
      'r-pause',
      'PAUSE_PICKUPS',
      reason: 'FESTIVAL_OR_HOLIDAY',
      from: '2026-11-07',
      to: '2026-11-11',
      status: 'DECLINED',
      reply: 'Already moved',
      decidedBy: 'Nisha Mehta',
    );
    await request(
      'r-complaint',
      'COMPLAINT',
      sendTo: 'SUPERVISOR',
      assignee: 'Kiran Shah',
      reason: 'MISSED_PICKUP',
      details: 'The vehicle did not come',
      followUps: 3,
    );
    await request(
      'r-point',
      'PICKUP_POINT_CHANGE',
      assignee: null,
      sendTo: 'COLLECTION_HEAD',
      summary: 'Mobile: 9825011111',
    );
    await pickup(
      'x-1',
      '2026-10-24',
      origin: 'EXTRA',
      state: 'REQUESTED',
      expectedKg: 80,
    );

    final data = await load();
    final byId = {for (final CustomerRequest r in data.requests) r.id: r};

    final pause = byId['r-pause']!;
    expect(pause.title, 'Pause');
    expect(pause.status, CustomerRequestStatus.declined);
    expect(
      pause.summary,
      'Sat 7 Nov – Wed 11 Nov · Reason: Festival / holiday',
    );
    expect(pause.reply, 'Nisha Mehta: “Already moved”');

    final complaint = byId['r-complaint']!;
    expect(complaint.title, 'Complaint · missed pickup');
    expect(complaint.withName, 'Kiran Shah');
    expect(complaint.withRole, 'Pickup Supervisor');
    expect(complaint.followUps, 3);
    expect(complaint.canEscalate, isTrue);
    expect(complaint.isComplaint, isTrue);
    expect(pause.isComplaint, isFalse);
    expect(complaint.noAnswerSince, DateTime(2026, 10, 18));

    final point = byId['r-point']!;
    expect(point.summary, 'Mobile: 9825011111');
    // Nobody named: our office.
    expect(point.withName, isNull);
    expect(point.withRole, 'Collection Head');
    // With the Collection Head: nobody above. No follow-up yet: no dead
    // Follow up button either way.
    expect(point.canGoHigher, isFalse);
    expect(point.canEscalate, isFalse);
    expect(point.followUpUsedToday, isFalse);
    expect(data.point.pendingChange, 'Mobile: 9825011111');

    final extra = byId['x-1']!;
    expect(extra.title, 'Extra pickup');
    // An extra pickup waits for the Pickup Supervisor, not "our office".
    expect(extra.withName, 'Kiran Shah');
    expect(extra.withRole, 'Pickup Supervisor');
    expect(extra.summary, 'Sat 24 Oct, 8–10 am · About 80 kg');
    expect(extra.status, CustomerRequestStatus.waiting);

    // Waiting first.
    expect(data.requests.first.status, CustomerRequestStatus.waiting);
    expect(data.waitingRequests, 3);
  });

  test('notifications: the icon and what opens come from the type and the '
      'link', () async {
    Future<void> notice(String id, String type, String link, String at) =>
        db.insert('notifications', {
          'id': id,
          'role': 'SOURCE',
          'type': type,
          'title': 'Title $id',
          'body': 'Body',
          'deep_link': link,
          'created_at': at,
        });
    await notice(
      'n-1',
      'SOURCE_PICKUP_COLLECTED',
      'eerl://due-pickups/p-21',
      '2026-10-21T03:42:00.000Z',
    );
    await notice(
      'n-2',
      'SOURCE_PICKUP_SKIPPED',
      'eerl://due-pickups/p-14',
      '2026-10-14T04:50:00.000Z',
    );
    await notice(
      'n-3',
      'SOURCE_MILESTONE',
      'eerl://source-collection',
      '2026-10-16T13:30:00.000Z',
    );
    await notice(
      'n-4',
      'OUTBOUND_REQUEST_DECIDED',
      'eerl://outbound-requests/r-1',
      '2026-10-22T03:00:00.000Z',
    );

    final data = await load();
    final byId = {for (final CustomerNotice n in data.notices) n.id: n};
    expect(data.notices.first.id, 'n-4');
    expect(byId['n-1']!.kind, CustomerNoticeKind.done);
    expect(byId['n-1']!.target, CustomerNoticeTarget.pickup);
    expect(byId['n-1']!.pickupId, 'p-21');
    expect(byId['n-1']!.at, DateTime(2026, 10, 21, 9, 12));
    expect(byId['n-2']!.kind, CustomerNoticeKind.held);
    expect(byId['n-3']!.target, CustomerNoticeTarget.collection);
    expect(byId['n-4']!.target, CustomerNoticeTarget.requests);
    expect(data.hasUnreadNotifications, isTrue);
  });

  test('an extra pickup whose day went by unanswered reads Not answered, in '
      'Past and in My requests', () async {
    await pickup('x-late', '2026-10-20', origin: 'EXTRA', state: 'REQUESTED');
    await pickup('x-new', '2026-10-24', origin: 'EXTRA', state: 'REQUESTED');
    final data = await load();
    final pickups = {for (final r in data.pickups) r.id: r};
    expect(pickups['x-late']!.state, CustomerPickupState.notAnswered);
    expect(pickups['x-late']!.state.isUpcoming, isFalse);
    expect(pickups['x-new']!.state, CustomerPickupState.requested);
    final asks = {for (final r in data.requests) r.id: r};
    expect(asks['x-late']!.notAnswered, isTrue);
    expect(asks['x-new']!.notAnswered, isFalse);
  });

  test('a complaint does not say its subject twice, and a decision with no '
      'words still says who decided', () async {
    await request(
      'r-c',
      'COMPLAINT',
      sendTo: 'SUPERVISOR',
      assignee: 'Kiran Shah',
      reason: 'MISSED_PICKUP',
      details: 'Missed pickup',
    );
    await request(
      'r-s',
      'SCHEDULE_CHANGE',
      status: 'APPROVED',
      summary: 'Every day except Sun, 12:00–16:00',
      decidedBy: 'Nisha Mehta',
    );
    final byId = {for (final r in (await load()).requests) r.id: r};
    expect(byId['r-c']!.title, 'Complaint · missed pickup');
    expect(byId['r-c']!.summary, '');
    expect(byId['r-s']!.summary, 'Every day except Sun, 12–4 pm');
    expect(byId['r-s']!.reply, 'By Nisha Mehta');
  });

  test('Extra pickup is off when the pickup point may not ask, or is '
      'paused', () async {
    expect((await load()).extraAllowed, isTrue);
    await db.rawUpdate('UPDATE source_profile SET allows_extra = 0');
    expect((await load()).extraAllowed, isFalse);
    await db.rawUpdate(
      "UPDATE source_profile SET allows_extra = 1, status = 'PAUSED'",
    );
    expect((await load()).extraAllowed, isFalse);
  });

  test(
    'an approved schedule change shows with its day until it starts',
    () async {
      expect((await load()).scheduleToCome, isNull);
      await request(
        'r-sched',
        'SCHEDULE_CHANGE',
        status: 'APPROVED',
        summary: 'Every day except Sun, 8–10 am',
        from: '2026-11-01',
      );
      final data = await load();
      expect(data.scheduleToCome, 'Every day except Sun, 8–10 am');
      expect(data.scheduleToComeFrom, DateTime(2026, 11, 1));
    },
  );

  test('a pause covering today blocks its days', () async {
    await db.rawUpdate(
      "UPDATE source_profile SET pause_from = '2026-10-20', "
      "pause_to = '2026-10-24'",
    );
    final data = await load();
    expect(data.pausedDays, {
      DateTime(2026, 10, 22),
      DateTime(2026, 10, 23),
      DateTime(2026, 10, 24),
    });
  });

  test('My collection: the online answer as the cards read it', () {
    final json = <String, Object?>{
      'period': 'month',
      'from': '2026-10-01',
      'to': '2026-10-31',
      'totalKg': 133,
      'pickups': 9,
      'previous': {'from': '2026-09-01', 'to': '2026-09-30', 'totalKg': 118.5},
      'changePct': 12.2,
      'chart': [
        {'label': '1–7', 'from': '2026-10-01', 'to': '2026-10-07', 'kg': 30},
        {'label': '8–14', 'from': '2026-10-08', 'to': '2026-10-14', 'kg': 41.5},
      ],
      'byItem': [
        {'itemId': 'item-1', 'name': 'Milk pouch', 'kg': 70},
      ],
      'milestones': {
        'totalKg': 1004,
        'since': '2026-03-12',
        'reached': [
          {'kg': 1000, 'label': '1 tonne'},
          {'kg': 500, 'label': '500 kg'},
        ],
        'next': {'kg': 2000, 'label': '2 tonnes', 'toGoKg': 996},
      },
    };
    final collection = CustomerLiveData.collection(
      CustomerPeriod.month,
      json,
      DateTime(2026, 10, 22),
    );
    expect(collection.totalKg, 133);
    expect(collection.pickups, 9);
    expect(collection.changePct, 12);
    expect(collection.previousFrom, DateTime(2026, 9, 1));
    expect(collection.chart.map((bar) => bar.label), ['1–7', '8–14']);
    expect(collection.byItem.single.name, 'Milk pouch');

    final milestone = CustomerLiveData.milestone(json)!;
    expect(milestone.reached, '1 tonne');
    expect(milestone.since, DateTime(2026, 3, 12));
    expect(milestone.next, '2 tonnes');
    expect(CustomerLiveData.milestone(const {'milestones': null}), isNull);
  });
}
