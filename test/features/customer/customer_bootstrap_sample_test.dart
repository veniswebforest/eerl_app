import 'package:customer/features/account/model/customer_account.dart';
import 'package:customer/features/home/model/customer_home_data.dart';
import 'package:customer/features/live/customer_live_data.dart';
import 'package:customer/features/pickups/model/customer_pickup_record.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// A `/bootstrap` page as the server sent it to a Source login on 25 Dec
/// 2026 (the test pickup point; shortened to one row of each kind), applied
/// to the phone's database and read as the Customer screens read it.
const _me = 'aa789847-84a4-43c6-adcf-1d7d14aad140';
const _source = '3f0cdba2-27a6-47ab-a5f4-de6f1b4ca6fb';
const _cardboard = '4f02aa28-536d-419f-9f56-b17e3c20d642';
const _pet = '59c905fd-f051-4758-8b3e-1c4cb1bf3227';

// 2026-12-25 10:29 IST, the page's serverTime.
final _clock = OutboundClock(now: () => DateTime.utc(2026, 12, 25, 4, 59));

Map<String, Object?> _item(String id, String name) => {
  'id': id,
  'name': name,
  'category_name': 'Other',
  'material_type': 'NON_PLASTIC',
  'colour': '#7A5BA6',
  'image_url': null,
  'hsn_code': null,
  'unit_code': 'KG',
  'unit_name': 'Kilogram',
  'is_active': 1,
};

Map<String, Object?> _pickup(
  String id,
  String due, {
  String origin = 'SCHEDULE',
  String state = 'SCHEDULED',
  String? scheduledFor,
  String? start = '08:00',
  String? end = '10:00',
  String? movedFrom,
  num? expected,
  String? note,
  String? declineReason,
  String skipReasons = '[]',
  String? skipNote,
  String? cancelReason,
  String? sourceCancelReason,
  String? sourceCancelNote,
  String? vehicle,
  String? driver,
  String? driverPhone,
  String? collectedAt,
  num? totalKg,
  int approved = 0,
  String? zeroKgReason,
  String photos = '[]',
}) => {
  'id': id,
  'source_id': _source,
  'origin': origin,
  'state': state,
  'due_date': due,
  'scheduled_for': scheduledFor ?? due,
  'window_start': start,
  'window_end': end,
  'moved_from': movedFrom,
  'expected_qty_kg': expected,
  'note': note,
  'decline_reason': declineReason,
  'skip_reasons': skipReasons,
  'skip_note': skipNote,
  'cancel_reason': cancelReason,
  'source_cancel_reason': sourceCancelReason,
  'source_cancel_note': sourceCancelNote,
  'vehicle_number': vehicle,
  'driver_name': driver,
  'driver_phone': driverPhone,
  'collected_at': collectedAt,
  'total_kg': totalKg,
  'weight_approved': approved,
  'zero_kg_reason': zeroKgReason,
  'photo_urls': photos,
  'updated_at': '2026-12-24T12:34:46.165Z',
};

Map<String, Object?> _request(
  String id,
  String kind, {
  required String sendTo,
  required String assignee,
  required String details,
  required String reason,
  required String status,
  String? duePickupId,
  String? from,
  String? to,
  String? photo,
  String? proposed,
  String? summary,
  String? reply,
  int followUps = 0,
  String? lastFollowUp,
}) => {
  'id': id,
  'kind': kind,
  'raised_by_id': _me,
  'raised_by_name': 'Webforest Test · Riverside Cafe',
  'raised_by_phone': '+919876543240',
  'raised_as': 'SOURCE',
  'send_to': sendTo,
  'assignee_id': 'assignee-$sendTo',
  'assignee_name': assignee,
  'assignee_phone': '+919876543230',
  'source_id': _source,
  'source_name': 'Webforest Test · Riverside Cafe',
  'route_id': null,
  'route_name': null,
  'trip_id': null,
  'trip_number': null,
  'entry_id': null,
  'due_pickup_id': duePickupId,
  'from_date': from,
  'to_date': to,
  'details': details,
  'reason': reason,
  'photo_url': photo,
  'proposed': proposed,
  'proposed_summary': summary,
  'previous': null,
  'status': status,
  'reply': reply,
  'decided_by_name': reply == null ? null : assignee,
  'decided_at': reply == null ? null : '2026-12-24T12:35:12.209Z',
  'applied_at': null,
  'follow_ups': followUps,
  'last_follow_up_at': lastFollowUp,
  'escalated_at': null,
  'raised_at': '2026-12-24T12:35:11.000Z',
  'updated_at': '2026-12-24T12:35:12.211Z',
};

Map<String, Object?> _notice(
  String id,
  String type,
  String title,
  String link,
  String at, {
  String? readAt,
}) => {
  'id': id,
  'type': type,
  'title': title,
  'body': 'Body of $title',
  'deep_link': link,
  'role': 'SOURCE',
  'center_id': null,
  'created_at': at,
  'read_at': readAt,
};

final _page = <String, Object?>{
  'cursor': '5622.f20261126',
  'hasMore': false,
  'full': true,
  'serverTime': '2026-12-25T04:59:05.397Z',
  'me': {
    'scopeKey': 'ea0cc9b733ccf96c',
    'user': {
      'id': _me,
      'name': 'Webforest Test · Riverside Cafe',
      'phone': '+919876543240',
      'photoUrl': null,
    },
    'roles': [
      {
        'key': 'SOURCE',
        'name': 'Source',
        'modules': ['HOME', 'NOTIFICATIONS', 'PROFILE', 'SRC_PICKUPS'],
      },
    ],
    'centers': <Object>[],
    'warehouses': <Object>[],
    'outbound': {
      'gpsRadiusM': 100,
      'tolerancePct': 3,
      'speedKmh': 20,
      'minutesPerStop': 10,
      'offRouteKm': 2,
      'supportPhone': null,
      'supportWhatsapp': null,
      'mixedItemId': 'ee0bf2a8-aad6-4053-b836-4259eb6ff6ba',
      'driverCode': null,
      'collectionHead': {
        'userId': '72a382f6-34a1-47f7-8594-8abe774169c2',
        'name': 'Neeraj Maurya',
        'phone': '+916358958084',
      },
      'cash': null,
    },
    'supervisor': null,
    'session': {'expiresAt': '2027-03-25T04:58:24.000Z'},
    'source': {
      'id': _source,
      'number': 'SUR-SRC-0027',
      'name': 'Webforest Test · Riverside Cafe',
      'status': 'ACTIVE',
      'category': 'Webforest Test · Shop',
      'pickupCategory': 'DAILY',
      'materialMode': 'SORTED',
      'items': [
        {'itemId': _cardboard, 'name': 'Webforest Test · Cardboard'},
        {'itemId': _pet, 'name': 'Webforest Test · PET Bottles'},
      ],
      'schedule': {
        'summary': 'Every day except Sun, 08:00–10:00',
        'slots': [
          {'end': '10:00', 'start': '08:00'},
        ],
        'startsOn': '2026-12-04',
      },
      'allowsExtra': true,
      'pause': null,
      'city': 'Surat',
      'area': 'Webforest Test · Area 2 · do not use',
      'zone': null,
      'address': 'Webforest Test · Riverside Cafe, test address, Surat',
      'lat': 21.1882,
      'lng': 72.8368,
      'contact': {
        'name': 'Test Contact',
        'role': 'Owner',
        'phone': '+919876543240',
        'email': 'webforest.test.source1@example.com',
      },
      'loginEmail': 'webforest.test.source1@example.com',
      'registeredOn': '2026-12-04',
      'agreementEndsOn': '2027-12-03',
      'iec': {'name': 'Webforest Test · IEC 2', 'phone': '+919876543230'},
      'pickupSupervisor': {
        'name': 'Webforest Test · Pickup Supervisor',
        'phone': '+919876543227',
      },
      'usualVehicle': {
        'routeName': 'Webforest Test · Customer app route',
        'plateNumber': 'GJ-00-TS-9001',
        'driverName': 'Webforest Test · Driver',
        'warehouseName': 'Webforest Test Warehouse · do not use',
      },
    },
  },
  'tables': {
    'items': {
      'replace': [
        _item(_cardboard, 'Webforest Test · Cardboard'),
        _item(_pet, 'Webforest Test · PET Bottles'),
      ],
    },
    'cities': {
      'replace': [
        {'id': 'd80b6ed2', 'name': 'Surat'},
      ],
    },
    'areas': {
      'replace': [
        {
          'id': '91b41df9',
          'city_id': 'd80b6ed2',
          'name': 'Webforest Test · Area 2 · do not use',
          'pin_codes': '["399998"]',
          'pickup_supervisor_id': null,
          'pickup_supervisor_name': null,
        },
        {
          'id': '38ced9da',
          'city_id': 'd80b6ed2',
          'name': 'Webforest Test Area · do not use',
          'pin_codes': '["399999"]',
          'pickup_supervisor_id': null,
          'pickup_supervisor_name': null,
        },
      ],
    },
    'source_categories': {
      'replace': [
        {'id': '1cd89950', 'name': 'Textile Markets'},
        {'id': '49a923c0', 'name': 'Webforest Test · Shop'},
      ],
    },
    'notifications': {
      'upserts': [
        _notice(
          'n-way',
          'SOURCE_PICKUP_ON_THE_WAY',
          'Pickup on its way',
          'eerl://due-pickups/p-24',
          '2026-12-24T12:33:43.780Z',
          readAt: '2026-12-24T12:35:45.449Z',
        ),
        _notice(
          'n-collected',
          'SOURCE_PICKUP_COLLECTED',
          'Pickup collected',
          'eerl://due-pickups/p-25',
          '2026-12-25T04:09:04.042Z',
        ),
        _notice(
          'n-skipped',
          'SOURCE_PICKUP_SKIPPED',
          'Pickup skipped',
          'eerl://due-pickups/p-23',
          '2026-12-24T12:32:44.146Z',
        ),
        _notice(
          'n-milestone',
          'SOURCE_MILESTONE',
          'Milestone reached',
          'eerl://source-collection',
          '2026-12-24T12:34:00.194Z',
        ),
        _notice(
          'n-request',
          'OUTBOUND_REQUEST_DECIDED',
          'Complaint answered',
          'eerl://outbound-requests/r-complaint',
          '2026-12-24T12:35:11.555Z',
        ),
        _notice(
          'n-extra',
          'PICKUP_REQUEST_DECIDED',
          'Extra pickup declined',
          'eerl://due-pickups/x-declined',
          '2026-12-24T12:32:43.603Z',
        ),
      ],
      'deletes': <Object>[],
    },
    'outbound_requests': {
      'upserts': [
        _request(
          'r-pause',
          'PAUSE_PICKUPS',
          sendTo: 'IEC',
          assignee: 'Webforest Test · IEC 2',
          details: 'The cafe is closed for repainting.',
          reason: 'CLOSED_OR_RENOVATION',
          status: 'APPROVED',
          from: '2027-01-02',
          to: '2027-01-04',
          reply: 'Noted. Pickups start again on 5 January.',
        ),
        _request(
          'r-complaint',
          'COMPLAINT',
          sendTo: 'SUPERVISOR',
          assignee: 'Webforest Test · Pickup Supervisor',
          details: 'Nobody came on the morning of 23 December.',
          reason: 'MISSED_PICKUP',
          status: 'ANSWERED',
          duePickupId: 'p-23',
          photo: 'https://example.test/complaint.jpg',
          reply: 'Sorry: the van was in the garage that morning.',
        ),
        _request(
          'r-correction',
          'ENTRY_CORRECTION',
          sendTo: 'SUPERVISOR',
          assignee: 'Webforest Test · Pickup Supervisor',
          details: 'We weighed 50 kg of PET bottles before the van left.',
          reason: 'WEIGHT',
          status: 'DECLINED',
          duePickupId: 'p-24',
          proposed: '{"lines":[{"itemId":"$_pet","quantity":50}]}',
          reply: 'The warehouse weighed 48 kg on its scale.',
        ),
        _request(
          'r-schedule',
          'SCHEDULE_CHANGE',
          sendTo: 'IEC',
          assignee: 'Webforest Test · IEC 2',
          details: 'From January we open at 10 am.',
          reason: 'BUSINESS_HOURS_CHANGED',
          status: 'WAITING',
          from: '2027-01-05',
          proposed:
              '{"schedule":{"slots":[{"end":"12:00","start":"10:00"}],'
              '"pattern":"DAILY","startsOn":"2027-01-05","weekdays":[],'
              '"monthDays":[],"allowsExtra":true,"holidayRule":"SKIP",'
              '"nthWeekdays":[],"exceptWeekdays":[7]}}',
          summary: 'Every day except Sun, 10:00–12:00, from 5 Jan',
          followUps: 1,
          lastFollowUp: '2026-12-24T12:35:25.579Z',
        ),
      ],
      'deletes': <Object>[],
    },
    'source_pickups': {
      'upserts': [
        _pickup(
          'p-paused',
          '2027-01-02',
          state: 'CANCELLED',
          cancelReason: 'Paused',
        ),
        _pickup(
          'x-declined',
          '2027-01-01',
          origin: 'EXTRA',
          state: 'DECLINED',
          start: '16:00',
          end: '18:00',
          expected: 80,
          note: 'New Year party waste.',
          declineReason: 'The van is full on 1 January.',
        ),
        _pickup('p-jan1', '2027-01-01'),
        _pickup(
          'p-23',
          '2026-12-23',
          state: 'SKIPPED',
          skipReasons: '["VEHICLE_UNAVAILABLE","OTHER"]',
          skipNote: 'The van was in the garage that morning.',
        ),
        _pickup(
          'p-29',
          '2026-12-29',
          state: 'CANCELLED_BY_SOURCE',
          sourceCancelReason: 'OTHER',
          sourceCancelNote: 'Cafe shut for a private function.',
        ),
        _pickup(
          'x-zero',
          '2026-12-24',
          origin: 'EXTRA',
          state: 'NOTHING_COLLECTED',
          start: '19:00',
          end: '21:00',
          expected: 40,
          vehicle: 'GJ-00-TS-9001',
          driver: 'Webforest Test · Driver',
          driverPhone: '+919876543226',
          collectedAt: '2026-12-24T12:33:44.000Z',
          totalKg: 0,
          approved: 1,
          zeroKgReason: 'NO_MATERIAL',
        ),
        _pickup(
          'p-17',
          '2026-12-17',
          vehicle: 'GJ-05-FG-2003',
          driver: 'Dummy',
          driverPhone: '9157834380',
        ),
        _pickup(
          'p-25',
          '2026-12-25',
          state: 'COLLECTED',
          vehicle: 'GJ-00-TS-9001',
          driver: 'Webforest Test · Driver',
          driverPhone: '+919876543226',
          collectedAt: '2026-12-25T04:09:03.000Z',
          totalKg: 20.5,
          approved: 1,
          photos: '["https://example.test/pickup-25.jpg"]',
        ),
        _pickup(
          'x-asked',
          '2026-12-31',
          origin: 'EXTRA',
          state: 'REQUESTED',
          start: '10:00',
          end: '12:00',
          expected: 150,
          note: 'Year-end clearance.',
        ),
        _pickup(
          'p-27',
          '2026-12-27',
          scheduledFor: '2026-12-26',
          start: '15:00',
          end: '17:00',
          movedFrom: '2026-12-26',
        ),
        _pickup(
          'x-anytime',
          '2026-12-08',
          origin: 'EXTRA',
          start: null,
          end: null,
          expected: 60,
        ),
        _pickup(
          'p-24',
          '2026-12-24',
          state: 'COLLECTED',
          vehicle: 'GJ-00-TS-9001',
          driver: 'Webforest Test · Driver',
          driverPhone: '+919876543226',
          collectedAt: '2026-12-24T12:33:43.000Z',
          totalKg: 120.5,
          approved: 1,
          photos: '["https://example.test/pickup-24.jpg"]',
        ),
      ],
      'deletes': <Object>[],
    },
    // The items come as their own table, beside the pickups.
    'source_pickup_items': {
      'upserts': [
        {
          'id': 'i-1',
          'pickup_id': 'p-25',
          'item_id': _cardboard,
          'quantity': 12,
          'unit': 'KG',
          'sort_order': 0,
        },
        {
          'id': 'i-2',
          'pickup_id': 'p-25',
          'item_id': _pet,
          'quantity': 8.5,
          'unit': 'KG',
          'sort_order': 1,
        },
        {
          'id': 'i-3',
          'pickup_id': 'p-24',
          'item_id': _cardboard,
          'quantity': 72.5,
          'unit': 'KG',
          'sort_order': 0,
        },
        {
          'id': 'i-4',
          'pickup_id': 'p-24',
          'item_id': _pet,
          'quantity': 48,
          'unit': 'KG',
          'sort_order': 1,
        },
      ],
      'deletes': <Object>[],
    },
  },
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  final l10n = lookupCustomerLocalizations(const Locale('en'));
  late String path;
  late CustomerHomeData data;

  setUpAll(() async {
    await initializeDateFormatting();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'customer_bootstrap_sample.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
    await db.clearDatabaseOnLogout();
    await BootstrapDatabaseApplier(
      database: db,
    ).apply(BootstrapData.fromJson(Map<String, dynamic>.from(_page)));
    data = await CustomerLiveData.load(
      OutboundLiveSession.forTesting(
        actor: OutboundActor(
          id: (await db.getSyncMeta('user_id'))!,
          name: (await db.getSyncMeta('user_name'))!,
          phone: await db.getSyncMeta('user_phone'),
        ),
        database: db,
        clock: _clock,
      ),
      l10n: l10n,
      locale: 'en',
    );
  });

  tearDownAll(() async {
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  Future<int> count(String table) async =>
      (await db.rawQuery('SELECT COUNT(*) AS n FROM $table')).single['n']!
          as int;

  test('every table of the page is on the phone', () async {
    expect(await count('source_profile'), 1);
    expect(await count('source_pickups'), 12);
    expect(await count('source_pickup_items'), 4);
    expect(await count('outbound_requests'), 4);
    expect(await count('notifications'), 6);
    expect(await count('areas'), 2);
    expect(await count('source_categories'), 2);
    expect(await db.getSyncMeta('user_id'), _me);
    expect(
      await db.getSyncMeta('outbound_collection_head_name'),
      'Neeraj Maurya',
    );
  });

  test('me.source: the pickup point as the screens show it', () {
    expect(data.pickupPointName, 'Webforest Test · Riverside Cafe');
    expect(data.scheduleSummary, 'Every day except Sun, 08:00–10:00');
    expect(data.city, 'Surat');
    expect(data.area, 'Webforest Test · Area 2 · do not use');
    expect(data.iecName, 'Webforest Test · IEC 2');
    expect(data.supervisorName, 'Webforest Test · Pickup Supervisor');
    final point = data.point;
    expect(point.category, 'Webforest Test · Shop');
    expect(point.materialMode, 'Sorted');
    expect(
      point.materialSummary,
      'Sorted: Webforest Test · Cardboard, Webforest Test · PET Bottles',
    );
    expect(point.zone, isNull);
    expect(point.registeredOn, DateTime(2026, 12, 4));
    expect(point.agreementTill, DateTime(2027, 12, 3));
    expect(point.iecPhone, '+919876543230');
    expect(point.supervisorPhone, '+919876543227');
    expect(point.usualVehicle, 'GJ-00-TS-9001');
    expect(point.routeName, 'Webforest Test · Customer app route');
    expect(point.contactName, 'Test Contact');
    expect(point.contactRole, 'Owner');
    expect(point.contactPhone, '+919876543240');
    expect(point.contactEmail, 'webforest.test.source1@example.com');
    expect(point.lat, 21.1882);
    expect(point.lng, 72.8368);
    // /bootstrap says nothing about how the customer signed in: the phone.
    expect(point.signedInWith, '+919876543240');
    expect(point.collectionHeadName, 'Neeraj Maurya');
  });

  test('the pickups, in every state the page carries', () {
    final byId = {for (final r in data.pickups) r.id: r};
    expect(byId.length, 12);

    // Today's pickup is collected: its items came as their own table.
    final today = byId['p-25']!;
    expect(today.state, CustomerPickupState.collected);
    expect(today.items.map((i) => (i.name, i.kg)), [
      ('Webforest Test · Cardboard', 12.0),
      ('Webforest Test · PET Bottles', 8.5),
    ]);
    expect(today.totalKg, 20.5);
    expect(today.photoCount, 1);
    // 04:09 UTC is 9:39 am in India.
    expect(today.collectedAt, DateTime(2026, 12, 25, 9, 39, 3));
    expect(today.vehicleNumber, 'GJ-00-TS-9001');
    expect(byId['p-24']!.totalKg, 120.5);
    // Its mistake report was declined.
    final ask = byId['p-24']!.asks.single;
    expect(ask.kind, CustomerPickupAskKind.correction);
    expect(ask.status, CustomerPickupAskStatus.declined);

    final skipped = byId['p-23']!;
    expect(skipped.state, CustomerPickupState.skipped);
    expect(skipped.skipReason, 'No vehicle was available · Other reason');
    expect(skipped.skipNote, 'The van was in the garage that morning.');
    expect(skipped.asks.single.kind, CustomerPickupAskKind.complaint);
    expect(skipped.asks.single.status, CustomerPickupAskStatus.answered);
    // The next one still to come is the moved pickup, on 27 Dec.
    expect(skipped.nextDate, DateTime(2026, 12, 27));
    expect(skipped.nextWindowStart, '15:00');

    expect(byId['p-paused']!.state, CustomerPickupState.cancelled);
    expect(byId['p-paused']!.skipReason, 'Paused');
    // Called off by the customer: its own note says why.
    expect(byId['p-29']!.state, CustomerPickupState.cancelled);
    expect(byId['p-29']!.skipNote, 'Cafe shut for a private function.');

    expect(byId['x-zero']!.state, CustomerPickupState.nothingCollected);
    expect(byId['x-zero']!.isExtra, isTrue);
    expect(byId['x-zero']!.totalKg, 0);
    expect(byId['x-declined']!.state, CustomerPickupState.declined);
    expect(byId['x-declined']!.skipNote, 'The van is full on 1 January.');
    expect(byId['x-asked']!.state, CustomerPickupState.requested);
    expect(byId['x-asked']!.expectedKg, 150);
    // Scheduled, and the day has gone: not collected.
    expect(byId['p-17']!.state, CustomerPickupState.notCollected);
    expect(byId['x-anytime']!.state, CustomerPickupState.notCollected);
    expect(byId['x-anytime']!.windowStart, isNull);
    expect(byId['p-jan1']!.state, CustomerPickupState.scheduled);

    // Home: next is the moved pickup; last is today's.
    expect(data.nextPickup!.date, DateTime(2026, 12, 27));
    expect(data.nextPickup!.windowStart, '15:00');
    // Not on a trip yet: the usual vehicle.
    expect(data.nextPickup!.vehicleNumber, 'GJ-00-TS-9001');
    expect(data.lastPickup!.date, DateTime(2026, 12, 25));
    expect(data.lastPickup!.kg, 20.5);
  });

  test('My requests, with the extra pickups asked for', () {
    final byId = {for (final r in data.requests) r.id: r};

    final schedule = byId['r-schedule']!;
    expect(schedule.title, 'Schedule change');
    expect(schedule.status, CustomerRequestStatus.waiting);
    expect(
      schedule.summary,
      'Every day except Sun, 10:00–12:00, from 5 Jan · '
      'Reason: Business hours changed',
    );
    expect(schedule.withName, 'Webforest Test · IEC 2');
    expect(schedule.withRole, 'IEC Executive');
    expect(schedule.followUps, 1);
    expect(schedule.canEscalate, isFalse);

    final pause = byId['r-pause']!;
    expect(pause.status, CustomerRequestStatus.approved);
    expect(
      pause.summary,
      'Sat 2 Jan – Mon 4 Jan · Reason: Closed / renovation',
    );
    expect(
      pause.reply,
      'Webforest Test · IEC 2: “Noted. Pickups start again on 5 January.”',
    );

    final complaint = byId['r-complaint']!;
    expect(complaint.title, 'Complaint · missed pickup');
    expect(complaint.status, CustomerRequestStatus.answered);
    expect(complaint.withRole, 'Pickup Supervisor');

    expect(byId['r-correction']!.status, CustomerRequestStatus.declined);
    expect(
      byId['r-correction']!.summary,
      'We weighed 50 kg of PET bottles before the van left.',
    );

    final asked = byId['x-asked']!;
    expect(asked.title, 'Extra pickup');
    expect(asked.status, CustomerRequestStatus.waiting);
    expect(asked.summary, 'Thu 31 Dec, 10 am–12 pm · About 150 kg');
    final declined = byId['x-declined']!;
    expect(declined.status, CustomerRequestStatus.declined);
    expect(declined.reply, 'The van is full on 1 January.');

    expect(data.requests.first.status, CustomerRequestStatus.waiting);
    expect(data.waitingRequests, 2);
  });

  test('notifications, the lists and the bell', () {
    final byId = {for (final n in data.notices) n.id: n};
    expect(data.notices.first.id, 'n-collected');
    expect(byId['n-way']!.kind, CustomerNoticeKind.pickup);
    expect(byId['n-way']!.pickupId, 'p-24');
    expect(byId['n-collected']!.kind, CustomerNoticeKind.done);
    expect(byId['n-skipped']!.kind, CustomerNoticeKind.held);
    expect(byId['n-milestone']!.target, CustomerNoticeTarget.collection);
    expect(byId['n-request']!.target, CustomerNoticeTarget.requests);
    expect(byId['n-extra']!.target, CustomerNoticeTarget.pickup);
    expect(byId['n-extra']!.pickupId, 'x-declined');
    expect(data.hasUnreadNotifications, isTrue);

    // By name, as the database sorts it.
    expect(data.areas.map((a) => a.name), [
      'Webforest Test Area · do not use',
      'Webforest Test · Area 2 · do not use',
    ]);
    expect(data.businessTypes.map((t) => t.name), [
      'Textile Markets',
      'Webforest Test · Shop',
    ]);
    expect(data.today, DateTime(2026, 12, 25));
  });
}
