import 'dart:convert';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/mobile_write_validator.dart';
import 'package:eerl_app/core/local_database/outbound/outbound_tables.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:eerl_app/features/outbound/data/outbound_queries.dart';
import 'package:eerl_app/features/outbound/data/outbound_sync_applier.dart';
import 'package:eerl_app/features/outbound/data/outbound_writes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The Source (customer) app: what `/bootstrap` brings, what the screens
/// read and what the customer asks (outbound SQLite doc, 4 Dec 2026).
const _me = 'u-source';

// 2026-10-22 10:00 IST.
final _clock = OutboundClock(now: () => DateTime.utc(2026, 10, 22, 4, 30));
const _today = '2026-10-22';

Map<String, Object?> _source({
  Map<String, Object?>? iec = const {
    'name': 'Nisha Mehta',
    'phone': '9825011223',
  },
  bool allowsExtra = true,
  String status = 'ACTIVE',
}) => {
  'id': 'src-1',
  'number': 'SRC-0001',
  'name': 'Shree Sai Dairy',
  'status': status,
  'category': 'Dairy',
  'pickupCategory': 'WEEKLY',
  'materialMode': 'SORTED',
  'items': [
    {'itemId': 'item-1', 'name': 'Milk pouch'},
    {'itemId': 'item-2', 'name': 'Cardboard'},
  ],
  'schedule': {
    'summary': 'Every Mon, Wed and Fri, 08:00–10:00',
    'slots': [
      {'start': '08:00', 'end': '10:00'},
    ],
    'startsOn': '2026-03-12',
  },
  'allowsExtra': allowsExtra,
  'pause': null,
  'city': 'Surat',
  'area': 'Adajan',
  'zone': 'South East',
  'address': 'U 9, 10, Siddhgiri Tower, Adajan, Surat 395009',
  'lat': 21.1959,
  'lng': 72.7933,
  'contact': {
    'name': 'Rakesh Shah',
    'role': 'Manager',
    'phone': '9876543214',
    'email': 'manager@example.test',
  },
  'loginEmail': 'manager@example.test',
  'registeredOn': '2026-03-12',
  'agreementEndsOn': '2027-03-31',
  'iec': iec,
  'pickupSupervisor': {'name': 'Kiran Shah', 'phone': '9876543210'},
  'usualVehicle': {
    'routeName': 'Adajan Morning route',
    'plateNumber': 'GJ-05-AB-1234',
    'driverName': 'Ramesh Patel',
    'warehouseName': 'Sachin',
  },
};

Map<String, Object?> _item(String id, String name) => {
  'id': id,
  'name': name,
  'category_name': 'Plastic',
  'material_type': 'RM',
  'colour': null,
  'image_url': null,
  'hsn_code': null,
  'unit_code': 'KG',
  'unit_name': 'Kilogram',
  'is_active': true,
};

Map<String, Object?> _pickup(
  String id,
  String due, {
  String state = 'SCHEDULED',
  String origin = 'SCHEDULE',
  double? totalKg,
  List<Map<String, Object?>>? items,
}) => {
  'id': id,
  'source_id': 'src-1',
  'origin': origin,
  'state': state,
  'due_date': due,
  'scheduled_for': due,
  'window_start': '08:00',
  'window_end': '10:00',
  'skip_reasons': state == 'SKIPPED' ? ['VEHICLE_UNAVAILABLE'] : <String>[],
  'collected_at': state == 'COLLECTED' ? '${due}T03:12:00.000Z' : null,
  'total_kg': totalKg,
  'weight_approved': state == 'COLLECTED',
  'photo_urls': <String>[],
  'updated_at': '${due}T04:00:00.000Z',
  'source_pickup_items': ?items,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;

  final queries = OutboundQueries(actorId: _me, database: db, clock: _clock);
  final writes = OutboundWrites(
    actor: const OutboundActor(id: _me, name: 'Rakesh Shah', phone: '98765'),
    database: db,
    clock: _clock,
  );

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'source_app_test.db');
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
  });

  Future<void> applyPage(Map<String, Object?> page) => BootstrapDatabaseApplier(
    database: db,
  ).apply(BootstrapData.fromJson({'cursor': 'c-${page.hashCode}', ...page}));

  Map<String, Object?> me({Map<String, Object?>? source, String? signedIn}) => {
    'user': {'id': _me, 'name': 'Rakesh Shah', 'phone': '9876543214'},
    'roles': <Object>[],
    'centers': <Object>[],
    'source': source,
    'signedInWith': ?signedIn,
  };

  Future<int> count(String table, [String where = '1']) async =>
      (await db.rawQuery(
            'SELECT COUNT(*) AS n FROM $table WHERE $where',
          )).single['n']!
          as int;

  Future<List<Map<String, Object?>>> outbox() => db.rawQuery(
    'SELECT method, path, body, entity, entity_id, kind FROM outbox ORDER BY seq',
  );

  group('what /bootstrap brings', () {
    test('the three tables and the new columns exist', () async {
      final tables = await db.getExistingTableNames();
      expect(tables, containsAll(OutboundTables.values));
      final columns = {
        for (final row in await db.rawQuery(
          'PRAGMA table_info("outbound_requests")',
        ))
          row['name'],
      };
      expect(columns, containsAll(['reason', 'photo_url', 'proposed_summary']));
    });

    test('me.source fills the one row of source_profile', () async {
      await applyPage({'me': me(source: _source(), signedIn: 'EMAIL')});

      final row = (await queries.sourceProfile())!;
      expect(row['name'], 'Shree Sai Dairy');
      expect(row['schedule_summary'], 'Every Mon, Wed and Fri, 08:00–10:00');
      expect(jsonDecode(row['schedule_slots']! as String), [
        {'start': '08:00', 'end': '10:00'},
      ]);
      expect(row['allows_extra'], 1);
      expect(row['contact_name'], 'Rakesh Shah');
      expect(row['iec_name'], 'Nisha Mehta');
      expect(row['supervisor_phone'], '9876543210');
      expect(row['vehicle_number'], 'GJ-05-AB-1234');
      expect(row['route_name'], 'Adajan Morning route');
      expect(row['signed_in_with'], 'EMAIL');
    });

    test('/bootstrap has no signedInWith: the stored one is kept', () async {
      await applyPage({'me': me(source: _source(), signedIn: 'EMAIL')});
      await applyPage({'me': me(source: _source())});
      expect((await queries.sourceProfile())!['signed_in_with'], 'EMAIL');
      expect(await count('source_profile'), 1);
    });

    test('a login that is not a Source has no profile', () async {
      await applyPage({'me': me(source: _source())});
      await applyPage({'me': me()});
      expect(await count('source_profile'), 0);
    });

    test('pickups come with their items; a delete takes both', () async {
      await applyPage({
        'me': me(source: _source()),
        'tables': {
          'items': {
            'replace': [
              _item('item-1', 'Milk pouch'),
              _item('item-2', 'Cardboard'),
            ],
          },
          'source_pickups': {
            'upserts': [
              _pickup('p-23', '2026-10-23'),
              _pickup(
                'p-21',
                '2026-10-21',
                state: 'COLLECTED',
                totalKg: 18.5,
                items: [
                  {
                    'id': 'pi-1',
                    'pickup_id': 'p-21',
                    'item_id': 'item-1',
                    'quantity': 10,
                    'unit': 'KG',
                    'sort_order': 0,
                  },
                  {
                    'id': 'pi-2',
                    'pickup_id': 'p-21',
                    'item_id': 'item-2',
                    'quantity': 8.5,
                    'unit': 'KG',
                    'sort_order': 1,
                  },
                ],
              ),
              _pickup('p-14', '2026-10-14', state: 'SKIPPED'),
            ],
          },
        },
      });

      expect((await queries.sourceUpcomingPickups()).map((r) => r['id']), [
        'p-23',
      ]);
      expect((await queries.sourcePastPickups()).map((r) => r['id']), [
        'p-21',
        'p-14',
      ]);
      expect((await queries.sourceLastPickup())!['total_kg'], 18.5);
      final items = await queries.sourcePickupItems();
      expect(items.map((r) => r['item_name']), ['Milk pouch', 'Cardboard']);

      // The same pickup again brings all its items: they are replaced.
      await applyPage({
        'tables': {
          'source_pickups': {
            'upserts': [
              _pickup(
                'p-21',
                '2026-10-21',
                state: 'COLLECTED',
                totalKg: 20,
                items: [
                  {
                    'id': 'pi-3',
                    'pickup_id': 'p-21',
                    'item_id': 'item-2',
                    'quantity': 20,
                    'unit': 'KG',
                    'sort_order': 0,
                  },
                ],
              ),
            ],
          },
        },
      });
      expect(await count('source_pickup_items'), 1);
      expect((await queries.sourceLastPickup())!['total_kg'], 20);

      await applyPage({
        'tables': {
          'source_pickups': {
            'deletes': ['p-21'],
          },
        },
      });
      expect(await count('source_pickups', "id = 'p-21'"), 0);
      expect(await count('source_pickup_items'), 0);
    });

    test('areas, cities and business types come whole', () async {
      await applyPage({
        'tables': {
          'cities': {
            'replace': [
              {'id': 'c-1', 'name': 'Surat'},
            ],
          },
          'areas': {
            'replace': [
              {'id': 'a-2', 'city_id': 'c-1', 'name': 'Vesu', 'pin_codes': []},
              {
                'id': 'a-1',
                'city_id': 'c-1',
                'name': 'Adajan',
                'pin_codes': [],
              },
            ],
          },
          'source_categories': {
            'replace': [
              {'id': 'k-1', 'name': 'Dairy'},
            ],
          },
        },
      });
      expect((await queries.sourceAreas()).map((r) => r['name']), [
        'Adajan',
        'Vesu',
      ]);
      expect((await queries.sourceBusinessTypes()).single['name'], 'Dairy');
    });

    test('signing out empties the Source tables', () async {
      await applyPage({
        'me': me(source: _source()),
        'tables': {
          'source_pickups': {
            'upserts': [_pickup('p-23', '2026-10-23')],
          },
        },
      });
      await db.clearDatabaseOnLogout();
      expect(await count('source_profile'), 0);
      expect(await count('source_pickups'), 0);
    });
  });

  group('what the customer asks', () {
    setUp(() => applyPage({'me': me(source: _source())}));

    test(
      'an extra pickup: the row is pending and the write is queued',
      () async {
        await writes.sourceAskExtraPickup(
          id: 'x-1',
          date: '2026-10-24',
          windowStart: '11:00',
          windowEnd: '12:00',
          expectedQtyKg: 80,
          note: 'Festival stock',
        );

        final row = (await queries.sourcePickup('x-1'))!;
        expect(row['origin'], 'EXTRA');
        expect(row['state'], 'REQUESTED');
        expect(row['source_id'], 'src-1');
        expect(row['sync_state'], 'pending');
        final item = (await outbox()).single;
        expect(item['method'], 'PUT');
        expect(item['path'], '/due-pickups/x-1');
        expect(item['entity'], 'source_pickups');
        expect(item['kind'], 'extra');
        expect(jsonDecode(item['body']! as String), {
          'sourceId': 'src-1',
          'date': '2026-10-24',
          'windowStart': '11:00',
          'windowEnd': '12:00',
          'expectedQtyKg': 80.0,
          'note': 'Festival stock',
        });
        expect((await queries.sourceExtraAsks()).single['id'], 'x-1');
      },
    );

    test('an extra pickup is refused when not allowed, paused, in the past '
        'or too far', () async {
      Future<void> ask(String date) =>
          writes.sourceAskExtraPickup(id: 'x-$date', date: date);
      await expectLater(
        ask('2026-10-21'),
        throwsA(isA<LocalWriteValidationException>()),
      );
      await expectLater(
        ask('2026-12-22'),
        throwsA(isA<LocalWriteValidationException>()),
      );
      await applyPage({'me': me(source: _source(allowsExtra: false))});
      await expectLater(
        ask('2026-10-24'),
        throwsA(isA<LocalWriteValidationException>()),
      );
      await applyPage({'me': me(source: _source(status: 'PAUSED'))});
      await expectLater(
        ask('2026-10-24'),
        throwsA(isA<LocalWriteValidationException>()),
      );
      expect(await count('source_pickups'), 0);
      expect(await count('outbox'), 0);
    });

    test(
      'the answer marks it sent; the server row comes by /bootstrap',
      () async {
        await writes.sourceAskExtraPickup(id: 'x-1', date: '2026-10-24');
        await db.runInTransaction((txn) async {
          await txn.delete('outbox');
          await OutboundSyncApplier.applyAnswer(
            txn,
            entity: 'source_pickups',
            entityId: 'x-1',
            // The staff's pickup shape: none of it is written here.
            data: {'id': 'x-1', 'status': 'REQUESTED', 'note': 'from server'},
          );
        });
        final row = (await queries.sourcePickup('x-1'))!;
        expect(row['sync_state'], 'synced');
        expect(row['note'], isNull);
      },
    );

    test('a pause goes to the IEC, with who has it shown meanwhile', () async {
      await writes.sourceAsk(
        const SourceAsk(
          id: 'r-1',
          kind: 'PAUSE_PICKUPS',
          sendTo: 'IEC',
          reason: 'FESTIVAL_OR_HOLIDAY',
          detailsShown: 'Festival or holiday',
          fromDate: '2026-11-07',
          toDate: '2026-11-11',
        ),
      );

      final row = (await queries.sourceRequests()).single;
      expect(row['kind'], 'PAUSE_PICKUPS');
      expect(row['raised_as'], 'SOURCE');
      expect(row['send_to'], 'IEC');
      expect(row['assignee_name'], 'Nisha Mehta');
      expect(row['assignee_phone'], '9825011223');
      expect(row['source_name'], 'Shree Sai Dairy');
      expect(row['details'], 'Festival or holiday');
      expect(row['status'], 'WAITING');
      expect(row['sync_state'], 'pending');
      // Not sent yet: no follow-up, no escalation.
      expect(row['can_follow_up'], 0);
      expect(row['can_escalate'], 0);

      final body =
          jsonDecode((await outbox()).single['body']! as String) as Map;
      expect(body['kind'], 'PAUSE_PICKUPS');
      expect(body['fromDate'], '2026-11-07');
      expect(body['toDate'], '2026-11-11');
      expect(body['reason'], 'FESTIVAL_OR_HOLIDAY');
      expect(body.containsKey('details'), isFalse);
      expect(body.containsKey('sendTo'), isFalse);
      expect(body['raisedAt'], isNotNull);
    });

    test('with no IEC named it is shown with our office', () async {
      await applyPage({'me': me(source: _source(iec: null))});
      await writes.sourceAsk(
        const SourceAsk(
          id: 'r-1',
          kind: 'PICKUP_POINT_CHANGE',
          sendTo: 'IEC',
          detailsShown: 'Change the pickup point details',
          proposed: {
            'pickupPoint': {'contactPhone': '9825011111'},
          },
          proposedSummary: 'Mobile: 9825011111',
        ),
      );
      final row = (await queries.sourceRequests()).single;
      expect(row['send_to'], 'COLLECTION_HEAD');
      expect(row['assignee_name'], isNull);
      expect(row['proposed_summary'], 'Mobile: 9825011111');
      final body =
          jsonDecode((await outbox()).single['body']! as String) as Map;
      expect(body['pickupPoint'], {'contactPhone': '9825011111'});
    });

    test('a schedule change carries the schedule and its first day', () async {
      await writes.sourceAsk(
        const SourceAsk(
          id: 'r-1',
          kind: 'SCHEDULE_CHANGE',
          sendTo: 'IEC',
          reason: 'MORE_WASTE',
          details: 'More milk now',
          detailsShown: 'More milk now',
          fromDate: '2026-10-26',
          proposed: {
            'schedule': {
              'pattern': 'DAILY',
              'exceptWeekdays': [7],
              'startsOn': '2026-10-26',
            },
          },
          proposedSummary: 'Weekdays (Mon–Sat)',
        ),
      );
      final row = (await queries.sourceRequests()).single;
      expect(row['from_date'], '2026-10-26');
      expect(jsonDecode(row['proposed']! as String), {
        'schedule': {
          'pattern': 'DAILY',
          'exceptWeekdays': [7],
          'startsOn': '2026-10-26',
        },
      });
      final body =
          jsonDecode((await outbox()).single['body']! as String) as Map;
      expect(body['schedule']['pattern'], 'DAILY');
      expect(body['details'], 'More milk now');
      // The first day is inside the schedule, not a pause's fromDate.
      expect(body.containsKey('fromDate'), isFalse);
    });

    test('a complaint names who it is sent to and its pickup', () async {
      await writes.sourceAsk(
        const SourceAsk(
          id: 'r-1',
          kind: 'COMPLAINT',
          sendTo: 'SUPERVISOR',
          reason: 'MISSED_PICKUP',
          details: 'The vehicle did not come',
          detailsShown: 'The vehicle did not come',
          duePickupId: 'p-14',
        ),
      );
      final row = (await queries.sourceRequests()).single;
      expect(row['send_to'], 'SUPERVISOR');
      expect(row['assignee_name'], 'Kiran Shah');
      expect(row['due_pickup_id'], 'p-14');
      final body =
          jsonDecode((await outbox()).single['body']! as String) as Map;
      expect(body['sendTo'], 'SUPERVISOR');
      expect(body['duePickupId'], 'p-14');
      expect(body['reason'], 'MISSED_PICKUP');
    });

    test('an ask without what it needs is refused before anything is '
        'saved', () async {
      for (final ask in const [
        SourceAsk(
          id: 'a',
          kind: 'PAUSE_PICKUPS',
          sendTo: 'IEC',
          reason: 'OTHER',
          detailsShown: 'x',
          fromDate: '2026-10-21',
        ),
        SourceAsk(id: 'b', kind: 'COMPLAINT', sendTo: 'IEC', detailsShown: 'x'),
        SourceAsk(
          id: 'c',
          kind: 'ENTRY_CORRECTION',
          sendTo: 'SUPERVISOR',
          reason: 'WEIGHT',
          detailsShown: 'x',
        ),
        SourceAsk(
          id: 'd',
          kind: 'PICKUP_POINT_CHANGE',
          sendTo: 'IEC',
          detailsShown: 'x',
          proposed: {'pickupPoint': <String, Object?>{}},
        ),
        SourceAsk(
          id: 'e',
          kind: 'ROUTE_CHANGE',
          sendTo: 'IEC',
          detailsShown: 'x',
        ),
      ]) {
        await expectLater(
          writes.sourceAsk(ask),
          throwsA(isA<LocalWriteValidationException>()),
          reason: ask.id,
        );
      }
      expect(await count('outbound_requests'), 0);
      expect(await count('outbox'), 0);
    });

    test(
      'escalate after 3 follow-ups: it goes to the Collection Head',
      () async {
        await db.setSyncMeta('outbound_collection_head_id', 'u-head');
        await db.setSyncMeta('outbound_collection_head_name', 'Meera Desai');
        await applyPage({
          'tables': {
            'outbound_requests': {
              'upserts': [
                {
                  'id': 'r-9',
                  'kind': 'COMPLAINT',
                  'raised_by_id': _me,
                  'raised_by_name': 'Rakesh Shah',
                  'raised_as': 'SOURCE',
                  'send_to': 'SUPERVISOR',
                  'assignee_name': 'Kiran Shah',
                  'details': 'Bags left at the gate',
                  'reason': 'OTHER',
                  'status': 'WAITING',
                  'follow_ups': 2,
                  'last_follow_up_at': '2026-10-20T05:00:00.000Z',
                  'raised_at': '2026-10-16T05:00:00.000Z',
                },
              ],
            },
          },
        });
        var row = (await queries.sourceRequests()).single;
        expect(row['reason'], 'OTHER');
        expect(row['can_escalate'], 0);
        await expectLater(
          writes.sourceEscalate('r-9'),
          throwsA(isA<LocalWriteValidationException>()),
        );

        await writes.followUpRequest('r-9');
        row = (await queries.sourceRequests()).single;
        expect(row['follow_ups'], 3);
        expect(row['can_escalate'], 1);

        await writes.sourceEscalate('r-9', details: 'Still not answered');
        row = (await queries.sourceRequests()).single;
        expect(row['send_to'], 'COLLECTION_HEAD');
        expect(row['assignee_id'], 'u-head');
        expect(row['assignee_name'], 'Meera Desai');
        expect(row['escalated_at'], isNotNull);
        final sent = await outbox();
        expect(sent.map((item) => item['path']), [
          '/outbound-requests/r-9/follow-up',
          '/outbound-requests/r-9/escalate',
        ]);
        expect(jsonDecode(sent.last['body']! as String), {
          'details': 'Still not answered',
        });
      },
    );

    test('a refused ask can be discarded with its outbox item', () async {
      await writes.sourceAskExtraPickup(id: 'x-1', date: '2026-10-24');
      // Not failed yet: nothing is removed.
      await writes.sourceDiscardFailed('source_pickups', 'x-1');
      expect(await count('source_pickups'), 1);

      await db.rawUpdate(
        "UPDATE source_pickups SET sync_state = 'failed' WHERE id = 'x-1'",
      );
      await writes.sourceDiscardFailed('source_pickups', 'x-1');
      expect(await count('source_pickups'), 0);
      expect(await count('outbox'), 0);
    });

    test('with no pickup point on the phone nothing can be asked', () async {
      await applyPage({'me': me()});
      await expectLater(
        writes.sourceAskExtraPickup(id: 'x-1', date: '2026-10-24'),
        throwsA(isA<LocalWriteValidationException>()),
      );
    });
  });

  group('notifications', () {
    test('only the Source ones are read, newest first', () async {
      await db.rawUpdate(
        'INSERT INTO notifications (id, role, type, title, body, deep_link, '
        "created_at) VALUES ('n-1', 'SOURCE', 'SOURCE_PICKUP_COLLECTED', "
        "'Pickup collected', '18.5 kg', 'eerl://due-pickups/p-21', "
        "'2026-10-21T03:42:00.000Z')",
      );
      await db.rawUpdate(
        'INSERT INTO notifications (id, role, type, title, body, deep_link, '
        "created_at, read_at) VALUES ('n-2', 'SOURCE', 'SOURCE_MILESTONE', "
        "'Milestone reached', '1 tonne', 'eerl://source-collection', "
        "'2026-10-22T03:42:00.000Z', '2026-10-22T04:00:00.000Z')",
      );
      await db.rawUpdate(
        'INSERT INTO notifications (id, role, type, title, body, created_at) '
        "VALUES ('n-3', 'PICKUP_SUPERVISOR', 'X', 'Other', 'role', "
        "'2026-10-22T03:50:00.000Z')",
      );
      expect((await queries.sourceNotifications()).map((r) => r['id']), [
        'n-2',
        'n-1',
      ]);
      expect(await queries.sourceUnreadNotifications(), 1);
    });
  });

  test('today is $_today in these tests', () => expect(_clock.today, _today));
}
