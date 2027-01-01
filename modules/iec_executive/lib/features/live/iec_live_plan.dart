import 'dart:convert';

import 'package:iec_executive/features/register_source/model/iec_source_draft.dart';
import 'package:iec_executive/features/source/model/iec_plan_words.dart';
import 'package:iec_executive/features/source/model/iec_source_plan.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';

/// A pickup point's schedule, pauses and payment terms on the phone's own
/// data: read for its page and its forms, and saved with the host app's
/// outbound writes (the row and its outbox item in one transaction).
abstract final class IecLivePlan {
  // ------------------------------------------------------------------ read

  static Future<IecSourcePlan> load(
    OutboundLiveSession session,
    Map<String, Object?> source,
  ) async {
    final q = session.queries;
    final id = _text(source['id']);
    final now = await q.scheduleInForce(id);
    final today = DateTime.parse(session.clock.today);
    return IecSourcePlan(
      today: today,
      schedules: [
        for (final row in [
          ?now,
          for (final row in await q.schedulesToCome(id))
            if (row['id'] != now?['id']) row,
        ])
          IecScheduleVersion(
            from: _day(row['effective_from']) ?? today,
            summary: _text(row['summary']),
            schedule: _schedule(row),
          ),
      ],
      terms: [
        for (final row in await q.paymentTermsVersions(id))
          IecTermsVersion(
            from: _day(row['effective_from']) ?? today,
            summary: _text(row['summary']),
            terms: _terms(row),
          ),
      ],
      pauses: [
        for (final row in (await q.sourcePauses(id)).reversed)
          if (row['cancelled_at'] == null)
            if (_day(row['from_date']) case final from?)
              if (_day(row['to_date']) case final to
                  when to == null || !to.isBefore(today))
                IecPause(
                  id: _text(row['id']),
                  from: from,
                  to: to,
                  reason: _text(row['reason']),
                ),
      ],
      items: [
        for (final row in await q.sourceItems(id))
          (id: _text(row['id']), name: _text(row['name'])),
      ],
      sorted: _text(source['material_mode']) != 'MIXED',
      isEvent: source['is_event'] == 1,
      // Only an approved pickup point that has not ended.
      canChange: const {'ACTIVE', 'PAUSED'}.contains(_text(source['status'])),
    );
  }

  /// Null for a pattern the form does not offer.
  static IecSchedule? _schedule(Map<String, Object?> row) {
    final startsOn = _day(row['starts_on']);
    if (startsOn == null) return null;
    final every = (row['interval_n'] as num?)?.toInt();
    var weekdays = _numbers(row['weekdays']);
    var pattern = switch (_text(row['pattern'])) {
      'DAILY' => IecSchedulePattern.daily,
      'WEEKLY' => IecSchedulePattern.weekly,
      'EVERY_N_DAYS' when every == 2 => IecSchedulePattern.alternate,
      'EVERY_N_WEEKS' when every == 2 => IecSchedulePattern.biWeekly,
      'MONTHLY_DATES' => IecSchedulePattern.monthly,
      'ON_DEMAND' => IecSchedulePattern.onCall,
      'ONE_TIME' => IecSchedulePattern.oneTime,
      _ => null,
    };
    if (pattern == null) return null;
    final except = _numbers(row['except_weekdays']);
    if (pattern == IecSchedulePattern.daily && except.isNotEmpty) {
      // Every day but some: the same pickups as a week of the others.
      pattern = IecSchedulePattern.weekly;
      weekdays = {1, 2, 3, 4, 5, 6, 7}.difference(except);
    }
    if (pattern == IecSchedulePattern.weekly &&
        weekdays.length == 6 &&
        !weekdays.contains(DateTime.sunday)) {
      pattern = IecSchedulePattern.weekdays;
    }
    return IecSchedule(
      pattern: pattern,
      startsOn: startsOn,
      weekdays: pattern.needsWeekdays ? weekdays : const {},
      monthDays: pattern.needsMonthDays
          ? _numbers(row['month_days'])
          : const {},
      slots: [
        for (final slot in _list(row['slots']))
          if (slot case {'start': final start, 'end': final end})
            ('$start', '$end'),
      ],
      endsOn: _day(row['ends_on']),
      nextWorkingDay: _text(row['holiday_rule']) == 'NEXT_WORKING_DAY',
      allowsExtra: row['allows_extra'] != 0,
    );
  }

  static IecPaymentTerms? _terms(Map<String, Object?> row) {
    final type = switch (_text(row['type'])) {
      'NONE' => IecPaymentType.none,
      'PER_KG' => IecPaymentType.perKg,
      'FIXED' => IecPaymentType.fixed,
      _ => null,
    };
    if (type == null) return null;
    double? number(Object? value) => (value as num?)?.toDouble();
    return IecPaymentTerms(
      type: type,
      rate: number(row['rate_per_kg']),
      itemRates: {
        for (final rate in _list(row['item_rates']))
          if (rate case {'item_id': final id, 'rate_per_kg': final num figure})
            '$id': figure.toDouble(),
      },
      amount: number(row['fixed_amount']),
      weekday: (row['due_weekday'] as num?)?.toInt(),
      monthDay: (row['due_month_day'] as num?)?.toInt(),
      method: switch (_text(row['method'])) {
        'CASH' => IecPayMethod.cash,
        'UPI' => IecPayMethod.upi,
        'BANK' => IecPayMethod.bank,
        _ => null,
      },
      upiId: _text(row['upi_id']),
      bankName: _text(row['bank_name']),
      accountName: _text(row['account_name']),
      accountNumber: _text(row['account_number']),
      ifsc: _text(row['ifsc']),
    );
  }

  // ----------------------------------------------------------------- write

  /// A new schedule from its first day
  /// (`PUT /outbound-sources/{id}/schedules/{scheduleId}`). Only the fields
  /// the pattern uses are sent: the server refuses the others.
  static Future<void> saveSchedule(
    OutboundLiveSession session,
    String sourceId,
    IecSchedule schedule,
    IecLocalizations l10n,
  ) {
    final pattern = schedule.pattern;
    final code = switch (pattern) {
      // Monday to Saturday: every day but Sunday, as the Customer sends it.
      IecSchedulePattern.daily || IecSchedulePattern.weekdays => 'DAILY',
      IecSchedulePattern.weekly => 'WEEKLY',
      IecSchedulePattern.alternate => 'EVERY_N_DAYS',
      IecSchedulePattern.biWeekly => 'EVERY_N_WEEKS',
      IecSchedulePattern.monthly => 'MONTHLY_DATES',
      IecSchedulePattern.onCall => 'ON_DEMAND',
      IecSchedulePattern.oneTime => 'ONE_TIME',
    };
    final every = code.startsWith('EVERY_N') ? 2 : null;
    final except = [
      if (pattern == IecSchedulePattern.weekdays) DateTime.sunday,
    ];
    final weekdays = pattern.needsWeekdays
        ? (schedule.weekdays.toList()..sort())
        : const <int>[];
    final monthDays = pattern.needsMonthDays
        ? ([...schedule.monthDays.where((d) => d > 0)]..sort())
        : <int>[];
    if (pattern.needsMonthDays && schedule.monthDays.contains(iecLastDay)) {
      monthDays.add(iecLastDay);
    }
    final slots = [
      if (pattern != IecSchedulePattern.onCall)
        for (final (start, end) in schedule.slots) {'start': start, 'end': end},
    ];
    final startsOn = _iso(schedule.startsOn);
    final endsOn =
        schedule.endsOn == null || pattern == IecSchedulePattern.oneTime
        ? null
        : _iso(schedule.endsOn!);
    final holidayRule = schedule.nextWorkingDay ? 'NEXT_WORKING_DAY' : 'SKIP';
    return session.change(
      () => session.writes.saveSchedule(
        sourceId: sourceId,
        schedule: {
          'id': session.newId(),
          'pattern': code,
          'interval_n': every,
          'weekdays': jsonEncode(weekdays),
          'except_weekdays': jsonEncode(except),
          'month_days': jsonEncode(monthDays),
          'nth_weekdays': '[]',
          'slots': jsonEncode(slots),
          'starts_on': startsOn,
          'ends_on': endsOn,
          'holiday_rule': holidayRule,
          'allows_extra': schedule.allowsExtra ? 1 : 0,
          'summary': IecPlanWords(l10n).schedule(schedule),
        },
        body: {
          'pattern': code,
          'intervalN': ?every,
          if (weekdays.isNotEmpty) 'weekdays': weekdays,
          if (except.isNotEmpty) 'exceptWeekdays': except,
          if (monthDays.isNotEmpty) 'monthDays': monthDays,
          if (slots.isNotEmpty) 'slots': slots,
          'startsOn': startsOn,
          'endsOn': ?endsOn,
          'holidayRule': holidayRule,
          'allowsExtra': schedule.allowsExtra,
        },
      ),
    );
  }

  /// A new pause, or a change to one (`PUT /source-pauses/{id}`).
  static Future<void> savePause(
    OutboundLiveSession session,
    String sourceId,
    IecPause pause,
  ) => session.change(
    () => session.writes.savePause(
      pauseId: pause.id ?? session.newId(),
      sourceId: sourceId,
      fromDate: _iso(pause.from),
      toDate: pause.to == null ? null : _iso(pause.to!),
      reason: pause.reason,
    ),
  );

  /// Ends a pause under way, or takes away one that has not begun
  /// (`POST /source-pauses/{id}/cancel`).
  static Future<void> endPause(
    OutboundLiveSession session,
    String sourceId,
    IecPause pause,
  ) => session.change(
    () => session.writes.endPause(pauseId: pause.id ?? '', sourceId: sourceId),
  );

  /// New payment terms from a day
  /// (`PUT /outbound-sources/{id}/payment-terms/{termsId}`). Only the fields
  /// the type uses are sent.
  static Future<void> saveTerms(
    OutboundLiveSession session,
    String sourceId,
    IecPaymentTerms terms,
    DateTime from,
    IecLocalizations l10n,
  ) {
    final paid = terms.type != IecPaymentType.none;
    final perKg = terms.type == IecPaymentType.perKg;
    final rate = perKg && !terms.perItem ? terms.rate : null;
    final amount = terms.type == IecPaymentType.fixed ? terms.amount : null;
    final method = switch (terms.method) {
      _ when !paid => null,
      IecPayMethod.cash => 'CASH',
      IecPayMethod.upi => 'UPI',
      IecPayMethod.bank => 'BANK',
      null => null,
    };
    final row = <String, Object?>{
      'type': switch (terms.type) {
        IecPaymentType.none => 'NONE',
        IecPaymentType.perKg => 'PER_KG',
        IecPaymentType.fixed => 'FIXED',
      },
      if (perKg) 'per_kg_mode': terms.perItem ? 'PER_ITEM' : 'ONE_RATE',
      'rate_per_kg': ?rate,
      'fixed_amount': ?amount,
      if (paid) ...{
        'period': terms.weekday != null ? 'WEEKLY' : 'MONTHLY',
        if (terms.weekday != null)
          'due_weekday': terms.weekday
        else
          'due_month_day': terms.monthDay,
        'method': method,
      },
      if (method == 'UPI') 'upi_id': terms.upiId,
      if (method == 'BANK') ...{
        if (terms.bankName.isNotEmpty) 'bank_name': terms.bankName,
        'account_name': terms.accountName,
        'account_number': terms.accountNumber,
        'ifsc': terms.ifsc,
      },
    };
    final effectiveFrom = _iso(from);
    return session.change(
      () => session.writes.addPaymentTerms(
        sourceId: sourceId,
        terms: {
          'id': session.newId(),
          ...row,
          'effective_from': effectiveFrom,
          'summary': IecPlanWords(l10n).terms(terms),
        },
        body: {
          for (final entry in row.entries) _camel(entry.key): entry.value,
          if (terms.perItem)
            'itemRates': [
              for (final MapEntry(:key, :value) in terms.itemRates.entries)
                {'itemId': key, 'ratePerKg': value},
            ],
          'effectiveFrom': effectiveFrom,
        },
        itemRates: [
          if (terms.perItem)
            for (final MapEntry(:key, :value) in terms.itemRates.entries)
              {'id': session.newId(), 'item_id': key, 'rate_per_kg': value},
        ],
      ),
    );
  }

  // --------------------------------------------------------------- helpers

  static String _camel(String key) =>
      key.replaceAllMapped(RegExp('_([a-z])'), (m) => m[1]!.toUpperCase());

  static String _text(Object? value) => value?.toString().trim() ?? '';

  static DateTime? _day(Object? value) {
    final parsed = DateTime.tryParse(_text(value));
    return parsed == null
        ? null
        : DateTime(parsed.year, parsed.month, parsed.day);
  }

  static List<Object?> _list(Object? json) {
    final decoded = json is String && json.isNotEmpty ? jsonDecode(json) : null;
    return decoded is List ? decoded : const [];
  }

  static Set<int> _numbers(Object? json) => {
    for (final value in _list(json))
      if (value is num) value.toInt(),
  };

  static String _iso(DateTime day) =>
      '${day.year}-${'${day.month}'.padLeft(2, '0')}-'
      '${'${day.day}'.padLeft(2, '0')}';
}
