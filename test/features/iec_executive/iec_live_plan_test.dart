import 'dart:convert';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:eerl_app/features/outbound/data/outbound_sync_applier.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/live/iec_live_plan.dart';
import 'package:iec_executive/features/live/iec_live_points.dart';
import 'package:iec_executive/features/register_source/model/iec_source_draft.dart';
import 'package:iec_executive/features/source/model/iec_source_detail.dart';
import 'package:iec_executive/features/source/model/iec_source_plan.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Change schedule, Pause pickups and Payment terms on the phone's own
/// data: what is read, what is saved and what is sent.
// 2026-12-25 10:00 IST, a Friday.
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
    path = p.join(await getDatabasesPath(), 'iec_live_plan_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  tearDownAll(() async {
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  final session = OutboundLiveSession.forTesting(
    actor: const OutboundActor(id: _me, name: 'Nisha Mehta', phone: '900'),
    database: db,
    clock: _clock,
  );

  setUp(() async {
    await db.clearDatabaseOnLogout();
    await db.insert('outbound_sources', {
      'id': 's-1',
      'number': 'SUR-SRC-1',
      'name': 'Riverside Cafe',
      'status': 'ACTIVE',
      'material_mode': 'SORTED',
      'iec_owner_id': _me,
      'registered_by_id': _me,
    });
    for (final (i, name) in ['Cardboard', 'Milk pouch'].indexed) {
      await db.insert('items', {
        'id': 'i-$i',
        'name': name,
        'category_name': 'Dry',
        'material_type': 'NON_PLASTIC',
        'unit_code': 'KG',
        'unit_name': 'Kilogram',
        'is_active': 1,
      });
      await db.insert('outbound_source_items', {
        'source_id': 's-1',
        'item_id': 'i-$i',
        'sort_order': i,
      });
    }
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
    await db.insert('source_payment_terms', {
      'id': 't-1',
      'source_id': 's-1',
      'type': 'NONE',
      'summary': 'No payment',
      'effective_from': '2026-12-04',
    });
    for (final (id, due) in [('p-26', '2026-12-26'), ('p-28', '2026-12-28')]) {
      await db.insert('due_pickups', {
        'id': id,
        'source_id': 's-1',
        'origin': 'SCHEDULE',
        'status': 'DUE',
        'scheduled_for': due,
        'slot_index': 0,
        'due_date': due,
        'window_start': '08:00',
        'window_end': '10:00',
        'skip_reasons': '[]',
        'source_name': 'Riverside Cafe',
      });
    }
  });

  Future<IecSourceDetail> detail() async =>
      (await IecLivePoints.detail(session, 's-1', l10n: l10n))!;
  Future<IecSourcePlan> plan() async => (await detail()).plan!;
  Future<List<Map<String, Object?>>> rows(String sql) => db.rawQuery(sql);

  /// What waits to be sent, oldest first.
  Future<List<(String, Object?)>> outbox() async => [
    for (final row in await rows(
      'SELECT method, path, body FROM outbox ORDER BY rowid',
    ))
      ('${row['method']} ${row['path']}', jsonDecode('${row['body']}')),
  ];

  test('what the forms start from', () async {
    final now = await plan();
    expect(now.today, DateTime(2026, 12, 25));
    expect(now.canChange, isTrue);
    expect(now.sorted, isTrue);
    expect(now.isEvent, isFalse);
    expect(now.items.map((i) => i.name), ['Cardboard', 'Milk pouch']);
    // Every day but Sunday is the form's Weekdays.
    expect(now.scheduleNow!.schedule!.pattern, IecSchedulePattern.weekdays);
    expect(now.scheduleNow!.schedule!.slots, [('08:00', '10:00')]);
    expect(now.termsNow!.terms!.type, IecPaymentType.none);
    expect(now.pauses, isEmpty);
  });

  test('a pattern the form does not offer keeps only its sentence', () async {
    await db.rawUpdate(
      "UPDATE pickup_schedules SET pattern = 'MONTHLY_NTH_WEEKDAY', "
      "summary = 'Every 2nd Sat'",
    );
    final now = await plan();
    expect(now.scheduleNow!.summary, 'Every 2nd Sat');
    expect(now.scheduleNow!.schedule, isNull);
    expect(now.knowsPickupDays, isFalse);
  });

  test('an ended pickup point is only read', () async {
    await db.rawUpdate("UPDATE outbound_sources SET status = 'ENDED'");
    expect((await plan()).canChange, isFalse);
  });

  group('change schedule', () {
    Future<Object?> save(IecSchedule schedule) async {
      await db.rawUpdate('DELETE FROM outbox');
      await IecLivePlan.saveSchedule(session, 's-1', schedule, l10n);
      final (path, body) = (await outbox()).single;
      expect(path, startsWith('PUT /outbound-sources/s-1/schedules/'));
      return body;
    }

    test('from a later day: saved, sent, and planned on the page', () async {
      final body = await save(
        IecSchedule(
          pattern: IecSchedulePattern.weekly,
          startsOn: DateTime(2027, 1, 4),
          weekdays: const {6, 1, 3},
          slots: const [('08:00', '10:00')],
          allowsExtra: false,
        ),
      );
      expect(body, {
        'pattern': 'WEEKLY',
        'weekdays': [1, 3, 6],
        'slots': [
          {'start': '08:00', 'end': '10:00'},
        ],
        'startsOn': '2027-01-04',
        'holidayRule': 'SKIP',
        'allowsExtra': false,
      });
      final source = await detail();
      // The one in force stays until then.
      expect(source.schedule, 'Every day except Sun, 08:00–10:00');
      final planned = source.plan!.schedulesToCome.single;
      expect(planned.from, DateTime(2027, 1, 4));
      expect(planned.summary, 'Every Mon, Wed and Sat, 08:00–10:00');
      expect(planned.schedule!.allowsExtra, isFalse);

      // Another from an earlier day takes its place.
      await save(
        IecSchedule(
          pattern: IecSchedulePattern.daily,
          startsOn: DateTime(2026, 12, 25),
        ),
      );
      final after = await detail();
      expect(after.schedule, 'Every day');
      expect(after.plan!.schedulesToCome, isEmpty);
    });

    test('each pattern sends only the fields it uses', () async {
      final day = DateTime(2026, 12, 28);
      // Left in the form from another pattern.
      IecSchedule of(IecSchedulePattern pattern) => IecSchedule(
        pattern: pattern,
        startsOn: day,
        endsOn: DateTime(2027, 2, 1),
        weekdays: const {2},
        monthDays: const {iecLastDay, 20, 5},
        slots: const [('08:00', '12:00')],
        nextWorkingDay: true,
      );
      const common = {
        'startsOn': '2026-12-28',
        'holidayRule': 'NEXT_WORKING_DAY',
        'allowsExtra': true,
      };
      const end = {'endsOn': '2027-02-01'};
      const slots = {
        'slots': [
          {'start': '08:00', 'end': '12:00'},
        ],
      };
      for (final (pattern, own) in <(IecSchedulePattern, Map<String, Object>)>[
        (IecSchedulePattern.daily, {'pattern': 'DAILY', ...slots, ...end}),
        (
          IecSchedulePattern.weekdays,
          {
            'pattern': 'DAILY',
            'exceptWeekdays': [7],
            ...slots,
            ...end,
          },
        ),
        (
          IecSchedulePattern.alternate,
          {'pattern': 'EVERY_N_DAYS', 'intervalN': 2, ...slots, ...end},
        ),
        (
          IecSchedulePattern.biWeekly,
          {
            'pattern': 'EVERY_N_WEEKS',
            'intervalN': 2,
            'weekdays': [2],
            ...slots,
            ...end,
          },
        ),
        (
          IecSchedulePattern.monthly,
          {
            'pattern': 'MONTHLY_DATES',
            'monthDays': [5, 20, -1],
            ...slots,
            ...end,
          },
        ),
        (IecSchedulePattern.onCall, {'pattern': 'ON_DEMAND', ...end}),
        (IecSchedulePattern.oneTime, {'pattern': 'ONE_TIME', ...slots}),
      ]) {
        expect(await save(of(pattern)), {
          ...own,
          ...common,
        }, reason: pattern.name);
        // And it reads back as the same schedule.
        final saved = (await plan()).schedulesToCome.single.schedule!;
        expect(saved.pattern, pattern);
      }
    });
  });

  group('pause', () {
    test('to come: on the page, and not paused yet', () async {
      await IecLivePlan.savePause(
        session,
        's-1',
        IecPause(
          from: DateTime(2026, 12, 28),
          to: DateTime(2026, 12, 30),
          reason: 'Festival or holiday: Fair',
        ),
      );
      final source = await detail();
      expect(source.paused, isFalse);
      final pause = source.plan!.pauses.single;
      final (path, body) = (await outbox()).single;
      expect(path, 'PUT /source-pauses/${pause.id}');
      expect(body, {
        'sourceId': 's-1',
        'from': '2026-12-28',
        'to': '2026-12-30',
        'reason': 'Festival or holiday: Fair',
      });

      // Changed before it was sent: one item with the last answer.
      await IecLivePlan.savePause(
        session,
        's-1',
        IecPause(id: pause.id, from: pause.from, reason: 'Less waste'),
      );
      expect((await outbox()).single.$2, {
        'sourceId': 's-1',
        'from': '2026-12-28',
        'reason': 'Less waste',
      });
      expect((await plan()).pauses.single.to, isNull);

      await IecLivePlan.endPause(session, 's-1', pause);
      expect((await plan()).pauses, isEmpty);
      expect(
        (await outbox()).last.$1,
        'POST /source-pauses/${pause.id}/cancel',
      );
    });

    test('from today: paused at once, and active again when resumed', () async {
      Future<bool> listed() async =>
          (await IecLivePoints.list(session)).assignedToMe.single.paused;
      expect(await listed(), isFalse);
      await IecLivePlan.savePause(
        session,
        's-1',
        IecPause(from: DateTime(2026, 12, 25), reason: 'Less waste'),
      );
      // The server's own status has not come yet.
      expect((await detail()).paused, isTrue);
      expect(await listed(), isTrue);

      await IecLivePlan.endPause(session, 's-1', (await plan()).pauseNow!);
      expect((await detail()).paused, isFalse);
      expect(await listed(), isFalse);
    });

    test('the answer names its days from and to, as they are sent', () async {
      await IecLivePlan.savePause(
        session,
        's-1',
        IecPause(from: DateTime(2026, 12, 28), reason: 'Less waste'),
      );
      await db.runInTransaction((txn) async {
        await txn.delete('outbox');
        await OutboundSyncApplier.applyAnswer(
          txn,
          entity: 'outbound_sources',
          entityId: 's-1',
          data: {
            'id': 's-1',
            'status': 'ACTIVE',
            'pauses': [
              {
                'id': 'pa-9',
                'from': '2026-12-28',
                'to': '2026-12-30',
                'reason': 'Less waste',
                'cancelledAt': null,
              },
            ],
          },
        );
      });
      final pause = (await plan()).pauses.single;
      expect(pause.id, 'pa-9');
      expect(pause.from, DateTime(2026, 12, 28));
      expect(pause.to, DateTime(2026, 12, 30));
    });

    test('one under way ends yesterday', () async {
      await db.insert('source_pauses', {
        'id': 'pa-1',
        'source_id': 's-1',
        'from_date': '2026-12-20',
        'to_date': null,
        'reason': 'Closed for repairs',
      });
      await db.rawUpdate("UPDATE outbound_sources SET status = 'PAUSED'");
      final source = await detail();
      expect(source.paused, isTrue);
      await IecLivePlan.endPause(session, 's-1', source.plan!.pauseNow!);
      expect(
        (await rows('SELECT to_date FROM source_pauses')).single['to_date'],
        '2026-12-24',
      );
      final after = await detail();
      expect(after.paused, isFalse);
      // Over: it is no longer on the page.
      expect(after.plan!.pauses, isEmpty);
    });
  });

  group('payment terms', () {
    Future<Object?> save(IecPaymentTerms terms, DateTime from) async {
      await db.rawUpdate('DELETE FROM outbox');
      await IecLivePlan.saveTerms(session, 's-1', terms, from, l10n);
      final (path, body) = (await outbox()).single;
      expect(path, startsWith('PUT /outbound-sources/s-1/payment-terms/'));
      return body;
    }

    final later = DateTime(2027, 1, 4);

    test('one rate, every week, in cash', () async {
      const terms = IecPaymentTerms(
        type: IecPaymentType.perKg,
        rate: 12.5,
        weekday: 1,
        method: IecPayMethod.cash,
      );
      expect(await save(terms, later), {
        'type': 'PER_KG',
        'perKgMode': 'ONE_RATE',
        'ratePerKg': 12.5,
        'period': 'WEEKLY',
        'dueWeekday': 1,
        'method': 'CASH',
        'effectiveFrom': '2027-01-04',
      });
      final source = await detail();
      expect(source.payment, 'No payment');
      final planned = source.plan!.termsToCome.single;
      expect(planned.from, later);
      expect(planned.summary, 'Paid ₹12.50 per kg, every Monday, in cash');
      expect(planned.terms!.sameAs(terms), isTrue);
    });

    test('a rate per item, by UPI; saved again the same day it takes the '
        'place', () async {
      const terms = IecPaymentTerms(
        type: IecPaymentType.perKg,
        itemRates: {'i-0': 9, 'i-1': 14},
        monthDay: 5,
        method: IecPayMethod.upi,
        upiId: 'cafe@okbank',
      );
      const body = {
        'type': 'PER_KG',
        'perKgMode': 'PER_ITEM',
        'itemRates': [
          {'itemId': 'i-0', 'ratePerKg': 9.0},
          {'itemId': 'i-1', 'ratePerKg': 14.0},
        ],
        'period': 'MONTHLY',
        'dueMonthDay': 5,
        'method': 'UPI',
        'upiId': 'cafe@okbank',
        'effectiveFrom': '2027-01-04',
      };
      expect(await save(terms, later), body);
      expect(await save(terms, later), body);
      final planned = (await plan()).termsToCome.single;
      expect(planned.terms!.sameAs(terms), isTrue);
      expect(await rows('SELECT id FROM source_item_rates'), hasLength(2));
    });

    test('a fixed amount to the bank, from today', () async {
      expect(
        await save(
          const IecPaymentTerms(
            type: IecPaymentType.fixed,
            amount: 1500,
            monthDay: iecLastDay,
            method: IecPayMethod.bank,
            accountName: 'Riverside Cafe',
            accountNumber: '000012345678',
            ifsc: 'SBIN0001234',
          ),
          DateTime(2026, 12, 25),
        ),
        {
          'type': 'FIXED',
          'fixedAmount': 1500.0,
          'period': 'MONTHLY',
          'dueMonthDay': -1,
          'method': 'BANK',
          'accountName': 'Riverside Cafe',
          'accountNumber': '000012345678',
          'ifsc': 'SBIN0001234',
          'effectiveFrom': '2026-12-25',
        },
      );
      expect(
        (await detail()).payment,
        'Paid ₹1,500, on the last day of every month, to the bank',
      );
      // Back to none sends nothing else.
      expect(await save(const IecPaymentTerms(), later), {
        'type': 'NONE',
        'effectiveFrom': '2027-01-04',
      });
    });
  });
}
