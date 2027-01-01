import 'dart:convert';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/mobile_write_validator.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/inbox/model/iec_inbox_data.dart';
import 'package:iec_executive/features/live/iec_live_inbox.dart';
import 'package:iec_executive/features/live/iec_live_points.dart';
import 'package:iec_executive/features/pickup_points/model/iec_pickup_point.dart';
import 'package:iec_executive/features/source/model/iec_source_detail.dart';
import 'package:iec_executive/features/source/view/iec_cancel_pickup_screen.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// My pickup points and one pickup point on the phone's own data.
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
    path = p.join(await getDatabasesPath(), 'iec_live_points_test.db');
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

  Future<void> source(
    String id,
    String name, {
    String status = 'ACTIVE',
    String? owner = _me,
    String? registeredBy = _me,
    String registeredByName = 'Nisha Mehta',
    String category = 'DAILY',
    String mode = 'SORTED',
  }) => db.insert('outbound_sources', {
    'id': id,
    'number': 'SUR-SRC-$id',
    'name': name,
    'status': status,
    'pickup_category': category,
    'material_mode': mode,
    'area_name': 'Adajan',
    'contact_name': 'Test Contact',
    'contact_role': 'Owner',
    'contact_phone': '9876543240',
    'pickup_supervisor_name': 'Kiran Shah',
    'pickup_supervisor_phone': '9876543210',
    'registered_by_id': registeredBy,
    'registered_by_name': registeredByName,
    'iec_owner_id': owner,
    'decided_at': '2026-12-04T06:00:00.000Z',
    'agreement_ends_on': '2027-12-03',
  });

  Future<void> pickup(
    String id,
    String due, {
    String sourceId = 's-1',
    String status = 'DUE',
    String origin = 'SCHEDULE',
    String skipReasons = '[]',
    String? skipNote,
    String? sourceCancelNote,
  }) => db.insert('due_pickups', {
    'id': id,
    'source_id': sourceId,
    'origin': origin,
    'status': status,
    'scheduled_for': due,
    'slot_index': 0,
    'due_date': due,
    'window_start': '08:00',
    'window_end': '10:00',
    'skip_reasons': skipReasons,
    'skip_note': skipNote,
    'source_cancel_note': sourceCancelNote,
    'source_name': 'Riverside Cafe',
  });

  setUp(() async {
    await db.clearDatabaseOnLogout();
    await source('s-1', 'Riverside Cafe');
    // Registered by someone else, looked after by me.
    await source(
      's-2',
      'Hotel Sagar',
      status: 'PAUSED',
      registeredBy: 'u-other',
      registeredByName: 'Rohan Desai',
      category: 'ON_CALL',
      mode: 'MIXED',
    );
    // Registered by me, looked after by another IEC.
    await source('s-3', 'Krishna Store', owner: 'u-other');
    // Not mine at all, and one still waiting for approval.
    await source('s-4', 'Someone else', owner: 'u-other', registeredBy: 'u-x');
    await source('s-5', 'Not approved yet', status: 'PENDING_APPROVAL');

    await db.insert('items', {
      'id': 'i-1',
      'name': 'Cardboard',
      'category_name': 'Paper',
      'material_type': 'NON_PLASTIC',
      'unit_code': 'KG',
      'unit_name': 'Kilogram',
      'is_active': 1,
    });
    await db.insert('outbound_source_items', {
      'source_id': 's-1',
      'item_id': 'i-1',
      'sort_order': 0,
    });
    await db.insert('pickup_schedules', {
      'id': 'sch-1',
      'source_id': 's-1',
      'pattern': 'DAILY',
      'weekdays': '[]',
      'except_weekdays': '[7]',
      'month_days': '[]',
      'nth_weekdays': '[]',
      'slots': '[]',
      'starts_on': '2026-12-04',
      'holiday_rule': 'SKIP',
      'allows_extra': 1,
      'summary': 'Every day except Sun, 08:00–10:00',
      'effective_from': '2026-12-04',
    });
    await db.insert('source_payment_terms', {
      'id': 't-1',
      'source_id': 's-1',
      'type': 'PAID',
      'summary': 'Paid ₹12 per kg, every Monday, in cash',
      'effective_from': '2026-12-04',
    });

    await pickup('p-26', '2026-12-26');
    await pickup('p-27', '2026-12-27', status: 'PLANNED');
    await pickup('x-28', '2026-12-28', origin: 'EXTRA', status: 'REQUESTED');
    await pickup('p-24', '2026-12-24', status: 'COLLECTED');
    await pickup('p-23', '2026-12-23', status: 'NOT_COLLECTED');
    await pickup(
      'p-22',
      '2026-12-22',
      status: 'SKIPPED',
      skipReasons: '["VEHICLE_UNAVAILABLE"]',
      skipNote: 'Van in the garage',
    );
    // Still open and its day is over: missed.
    await pickup('p-21', '2026-12-21');
    await pickup(
      'p-20',
      '2026-12-20',
      status: 'SOURCE_CANCELLED',
      sourceCancelNote: 'Closed for a function',
    );
    // Last month: not in this month's count.
    await pickup('p-nov', '2026-11-28', status: 'COLLECTED');

    await db.insert('outbound_requests', {
      'id': 'r-1',
      'kind': 'PAUSE_PICKUPS',
      'raised_by_id': 'u-source',
      'raised_by_name': 'Riverside Cafe',
      'raised_as': 'SOURCE',
      'send_to': 'IEC',
      'assignee_id': _me,
      'source_id': 's-1',
      'source_name': 'Riverside Cafe',
      'from_date': '2027-01-02',
      'to_date': '2027-01-04',
      'details': 'Closed or renovation',
      'reason': 'CLOSED_OR_RENOVATION',
      'status': 'WAITING',
      'raised_at': '2026-12-24T12:35:12.000Z',
    });
  });

  Future<IecSourceDetail> detail() async {
    final live = session();
    final inbox = await IecLiveInbox.load(live, l10n: l10n, locale: 'en');
    return (await IecLivePoints.detail(
      live,
      's-1',
      l10n: l10n,
      waiting: [...inbox.toApprove, ...inbox.complaintList],
    ))!;
  }

  test('the two tabs: registered by me, and looked after by me', () async {
    final data = await IecLivePoints.list(session());
    expect(data.registeredByMe.map((p) => p.name), [
      'Krishna Store',
      'Riverside Cafe',
    ]);
    expect(data.assignedToMe.map((p) => p.name), [
      'Hotel Sagar',
      'Riverside Cafe',
    ]);
    expect(data.registeredByMeCount, 2);
    expect(data.assignedToMeCount, 2);

    final cafe = data.assignedToMe.last;
    expect(cafe.id, 's-1');
    expect(cafe.category, IecPickupCategory.daily);
    expect(cafe.material, IecMaterialMode.sorted);
    expect(cafe.area, 'Adajan');
    expect(cafe.contact.name, 'Test Contact');
    expect(cafe.supervisor.phone, '9876543210');
    // The last day something was recorded; an IEC's phone has no weight.
    expect(cafe.lastPickupOn, DateTime(2026, 12, 24));
    expect(cafe.lastPickupKg, isNull);
    // What waits for me comes before the missed pickup.
    expect((cafe.attention as IecRequestsWaiting).count, 1);
    expect(cafe.registeredBy, isNull);

    final hotel = data.assignedToMe.first;
    expect(hotel.category, IecPickupCategory.onCall);
    expect(hotel.material, IecMaterialMode.mixed);
    expect(hotel.lastPickupOn, isNull);
    expect(hotel.attention, isA<IecNoOpenIssues>());
    expect(hotel.registeredBy, 'Rohan Desai');
    // The source is paused: its card must not say Active.
    expect(hotel.paused, isTrue);
    expect(cafe.paused, isFalse);
  });

  test(
    'a pickup whose day is over with nothing recorded counts as missed',
    () async {
      await db.rawUpdate("UPDATE outbound_requests SET status = 'APPROVED'");
      final cafe = (await IecLivePoints.list(session())).assignedToMe.last;
      expect((cafe.attention as IecMissedPickups).count, 1);
    },
  );

  test(
    'one pickup point: what it is, when, how it is paid, who to call',
    () async {
      final source = await detail();
      expect(source.id, 's-1');
      expect(source.name, 'Riverside Cafe');
      expect(source.number, 'SUR-SRC-s-1');
      expect(source.paused, isFalse);
      // 06:00 UTC on the 4th is the 4th in India.
      expect(source.activeSince, DateTime(2026, 12, 4));
      expect(source.agreementTill, DateTime(2027, 12, 3));
      expect(source.category, 'Daily');
      expect(source.materialMode, 'Sorted');
      expect(source.material, 'Cardboard');
      expect(source.schedule, 'Every day except Sun, 08:00–10:00');
      expect(source.payment, 'Paid ₹12 per kg, every Monday, in cash');
      expect(source.route, '');
      expect(source.contactName, 'Test Contact');
      expect(source.contactRole, 'Owner');
      expect(source.supervisorName, 'Kiran Shah');
    },
  );

  test('its pickups: to come, and behind it with why', () async {
    final source = await detail();
    expect(source.upcoming.map((r) => (r.id, r.state)), [
      ('p-26', IecPickupState.scheduled),
      ('p-27', IecPickupState.scheduled),
      ('x-28', IecPickupState.extra),
    ]);
    expect(source.upcoming.first.time, '8–10 am');

    final recent = {for (final r in source.recent) r.id: r};
    expect(source.recent.first.id, 'p-24');
    expect(recent['p-24']!.state, IecPickupState.collected);
    expect(recent['p-23']!.state, IecPickupState.zeroKg);
    expect(recent['p-22']!.state, IecPickupState.skipped);
    expect(recent['p-22']!.detail, 'Vehicle not available · Van in the garage');
    expect(recent['p-21']!.state, IecPickupState.missed);
    expect(recent['p-20']!.state, IecPickupState.cancelled);
    expect(recent['p-20']!.detail, 'Closed for a function');

    // December: 8 pickups, the cancelled one and the request not counted.
    expect(source.month, DateTime(2026, 12));
    expect(source.collected, 1);
    expect(source.planned, 6);
    expect(source.collectedKg, '');
  });

  test('who called a pickup off, and why, in words', () async {
    await db.rawUpdate(
      "UPDATE due_pickups SET source_cancel_reason = 'NO_MATERIAL' "
      "WHERE id = 'p-20'",
    );
    await db.rawUpdate(
      "UPDATE due_pickups SET status = 'CANCELLED', "
      "cancel_reason = 'Pickups paused' WHERE id = 'p-21'",
    );
    await db.rawUpdate(
      "UPDATE due_pickups SET status = 'DECLINED', "
      "decline_reason = 'Van is full' WHERE id = 'p-23'",
    );
    await db.rawUpdate(
      'UPDATE due_pickups SET window_start = NULL, window_end = NULL '
      "WHERE id = 'p-26'",
    );
    final source = await detail();
    final recent = {for (final r in source.recent) r.id: r};
    expect(
      recent['p-20']!.detail,
      'No waste this time · Closed for a function',
    );
    // Not the source's doing.
    expect(recent['p-21']!.state, IecPickupState.calledOff);
    expect(recent['p-21']!.detail, 'Pickups paused');
    expect(recent['p-23']!.state, IecPickupState.declined);
    expect(recent['p-23']!.detail, 'Van is full');
    expect(source.upcoming.first.time, 'Any time');
  });

  test('what it sent that waits for me is on its page', () async {
    final source = await detail();
    final row = source.waiting.single;
    expect(row.request!.id, 'r-1');
    expect(row.request!.kind, IecRequestKind.pausePickups);
    expect(row.detail, 'Sat 2 Jan – Mon 4 Jan');
  });

  test('a pickup point that is not on the phone has no page', () async {
    expect(await IecLivePoints.detail(session(), 'nope', l10n: l10n), isNull);
  });

  test(
    'a called-off pickup is saved and queued, and leaves "to come"',
    () async {
      final live = session();
      final source = await detail();
      await IecLivePoints.cancelPickup(
        live,
        source.upcoming.first,
        IecCancelReason.noWaste,
        null,
        l10n,
      );

      final row = (await db.rawQuery(
        "SELECT * FROM due_pickups WHERE id = 'p-26'",
      )).single;
      expect(row['status'], 'SOURCE_CANCELLED');
      expect(row['source_cancel_reason'], 'NO_MATERIAL');
      expect(row['source_cancelled_by_name'], 'Nisha Mehta');
      expect(row['sync_state'], 'pending');
      final sent = (await db.rawQuery(
        'SELECT method, path, body FROM outbox',
      )).single;
      expect(sent['method'], 'POST');
      expect(sent['path'], '/due-pickups/p-26/cancel-by-source');
      expect(jsonDecode(sent['body']! as String), {
        'reason': 'NO_MATERIAL',
        'note': null,
      });

      final after = await detail();
      expect(after.upcoming.map((r) => r.id), ['p-27', 'x-28']);
      expect(
        after.recent.firstWhere((r) => r.id == 'p-26').state,
        IecPickupState.cancelled,
      );
    },
  );

  test('Renovation goes as Other with the word in the note; Other needs a '
      'note', () async {
    final live = session();
    final source = await detail();
    await IecLivePoints.cancelPickup(
      live,
      source.upcoming[1],
      IecCancelReason.renovation,
      'Back on 5 Jan',
      l10n,
    );
    final row = (await db.rawQuery(
      "SELECT * FROM due_pickups WHERE id = 'p-27'",
    )).single;
    expect(row['source_cancel_reason'], 'OTHER');
    expect(row['source_cancel_note'], 'Renovation. Back on 5 Jan');

    await expectLater(
      IecLivePoints.cancelPickup(
        live,
        source.upcoming[2],
        IecCancelReason.other,
        null,
        l10n,
      ),
      throwsA(isA<LocalWriteValidationException>()),
    );
    expect(
      (await db.rawQuery(
        "SELECT status FROM due_pickups WHERE id = 'x-28'",
      )).single['status'],
      'REQUESTED',
    );
  });
}
