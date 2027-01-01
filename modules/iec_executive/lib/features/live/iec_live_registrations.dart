import 'dart:convert';

import 'package:eerl_app/features/outbound/data/outbound_queries.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/features/register_source/model/iec_source_draft.dart';
import 'package:iec_executive/features/register_source/widgets/iec_schedule_section.dart';
import 'package:iec_executive/features/registrations/model/iec_registration.dart';
import 'package:iec_executive/features/visits/model/iec_lead.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/intl.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';

/// Reads the IEC's registrations and saves the form, through the host app's
/// outbound queries and writes.
abstract final class IecLiveRegistrations {
  static const _roles = {
    IecContactRole.owner: 'Owner',
    IecContactRole.manager: 'Manager',
    IecContactRole.secretary: 'Secretary',
    IecContactRole.staff: 'Staff',
    IecContactRole.other: 'Other',
  };

  static const _slots = {
    IecTimeWindow.morning: ('08:00', '12:00'),
    IecTimeWindow.afternoon: ('12:00', '16:00'),
    IecTimeWindow.evening: ('16:00', '19:00'),
  };

  // ------------------------------------------------------------------ read

  static Future<List<IecRegistration>> load(
    OutboundQueries q,
    IecSourceOptions options,
    DateTime today,
  ) async {
    Map<String, Map<String, Object?>> latest(List<OutboundRow> rows) {
      final map = <String, Map<String, Object?>>{};
      for (final row in rows) {
        map.putIfAbsent('${row['source_id']}', () => row);
      }
      return map;
    }

    final items = <String, List<String>>{};
    for (final row in await q.iecRegisteredItems()) {
      items
          .putIfAbsent('${row['source_id']}', () => [])
          .add(_text(row['item_name']));
    }
    final schedules = latest(await q.iecRegisteredSchedules());
    final terms = latest(await q.iecRegisteredTerms());

    return [
      for (final row in await q.iecRegistrationRows())
        _registration(
          row,
          options,
          today,
          items['${row['id']}'] ?? const [],
          schedules['${row['id']}'],
          terms['${row['id']}'],
        ),
    ];
  }

  static IecRegistration _registration(
    Map<String, Object?> row,
    IecSourceOptions options,
    DateTime today,
    List<String> items,
    Map<String, Object?>? schedule,
    Map<String, Object?>? terms,
  ) {
    final status = switch (row['status']) {
      'PENDING_APPROVAL' => IecRegistrationStatus.waiting,
      'REJECTED' => IecRegistrationStatus.rejected,
      _ => IecRegistrationStatus.approved,
    };
    final on =
        _date(
          status == IecRegistrationStatus.waiting
              ? row['submitted_at']
              : row['decided_at'],
        ) ??
        _date(row['updated_at']) ??
        today;
    final role = _roles.entries
        .where((e) => e.value == _text(row['contact_role']))
        .firstOrNull
        ?.key;
    final sorted = row['material_mode'] == 'SORTED';
    String? orNull(Object? value) {
      final text = _text(value);
      return text.isEmpty ? null : text;
    }

    final form = status == IecRegistrationStatus.approved
        ? null
        : _form(row, options, today, items, schedule, terms, role);
    return IecRegistration(
      id: '${row['id']}',
      name: _text(row['name']),
      status: status,
      on: on,
      area: orNull(row['area_name']),
      number: orNull(row['number']),
      fromLead: orNull(row['lead_name']),
      categoryName: orNull(row['category_name']),
      contact: _text(row['contact_name']),
      role: role,
      mobile: _text(row['contact_phone']),
      warehouse: orNull(row['warehouse_name']),
      schedule: orNull(schedule?['summary']),
      material: row['material_mode'] == null
          ? null
          : sorted
          ? 'Sorted: ${items.join(', ')}'
          : 'Mixed',
      payment: terms == null || terms['type'] == 'NONE'
          ? null
          : orNull(terms['summary']),
      documents: orNull(
        [
          _text(row['gstin']),
          _text(row['pan']),
        ].where((part) => part.isNotEmpty).join(' · '),
      ),
      agreement: orNull(row['agreement_ends_on']),
      rejectionReason: status == IecRegistrationStatus.rejected
          ? orNull(row['rejection_reason'])
          : null,
      supervisorName: orNull(row['pickup_supervisor_name']),
      form: form,
    );
  }

  /// The form filled with a registration that can still be edited.
  static IecSourceDraft _form(
    Map<String, Object?> row,
    IecSourceOptions options,
    DateTime today,
    List<String> items,
    Map<String, Object?>? schedule,
    Map<String, Object?>? terms,
    IecContactRole? role,
  ) {
    final form = IecSourceDraft(today: today, options: options)
      ..sourceId = '${row['id']}'
      ..address = _text(row['address'])
      ..notes = _text(row['notes'])
      ..photoUrls = _strings(row['photo_urls'])
      ..category = options.categories
          .where((c) => c.id == row['category_id'])
          .firstOrNull
      ..role = role
      ..lat = (row['lat'] as num?)?.toDouble()
      ..lng = (row['lng'] as num?)?.toDouble()
      ..area = options.areas
          .where((a) => a.id == row['area_id'])
          .firstOrNull
          ?.name
      ..warehouse = options.warehouses
          .where((w) => w.id == row['warehouse_id'])
          .firstOrNull
          ?.name
      ..material = switch (row['material_mode']) {
        'SORTED' => IecMaterialMode.sorted,
        'MIXED' => IecMaterialMode.mixed,
        _ => null,
      };
    form.pinned = form.lat != null && form.lng != null;
    form.items.addAll(items);
    form.business.text = _text(row['name']);
    form.contact.text = _text(row['contact_name']);
    final digits = _text(row['contact_phone']).replaceAll(RegExp(r'\D'), '');
    form.mobile.text = digits.length > 10
        ? digits.substring(digits.length - 10)
        : digits;
    form.email.text = _text(row['contact_email']);
    form.gstin.text = _text(row['gstin']);
    form.pan.text = _text(row['pan']);

    if (schedule != null) {
      form
        ..pattern = switch (schedule['pattern']) {
          'WEEKLY' => IecPickupPattern.weekly,
          'ONE_TIME' => IecPickupPattern.oneTime,
          'DAILY' => IecPickupPattern.daily,
          'ON_DEMAND' => IecPickupPattern.onCall,
          // Patterns the form does not offer are chosen again.
          _ => null,
        }
        ..startsOn = _date(schedule['starts_on'])
        ..eventEndsOn = _date(schedule['ends_on'])
        ..allowsExtra = schedule['allows_extra'] != 0;
      form.days.addAll([
        for (final d in _list(schedule['weekdays']))
          if (d is num) d.toInt(),
      ]);
      final slots = _list(schedule['slots']);
      if (slots.isEmpty) {
        form.window = IecTimeWindow.anyTime;
      } else if (slots.first case {'start': final start, 'end': final end}) {
        final preset = _slots.entries
            .where((e) => e.value == ('$start', '$end'))
            .firstOrNull;
        form
          ..window = preset?.key ?? IecTimeWindow.custom
          ..windowFrom = _time('$start')
          ..windowTo = _time('$end');
      }
    }
    if (terms != null) {
      form
        ..payment = switch (terms['type']) {
          'PER_KG' => IecPaymentType.perKg,
          'FIXED' => IecPaymentType.fixed,
          _ => IecPaymentType.none,
        }
        ..payWhen = switch ((terms['due_weekday'], terms['due_month_day'])) {
          (1, _) => IecPayWhen.monday,
          (6, _) => IecPayWhen.saturday,
          (_, 1) => IecPayWhen.monthStart,
          (_, -1) => IecPayWhen.monthEnd,
          _ => null,
        }
        ..method = switch (terms['method']) {
          'CASH' => IecPayMethod.cash,
          'UPI' => IecPayMethod.upi,
          'BANK' => IecPayMethod.bank,
          _ => null,
        };
      form.rate.text = _figure(terms['rate_per_kg']);
      form.amount.text = _figure(terms['fixed_amount']);
      form.upiId.text = _text(terms['upi_id']);
      form.bankName.text = _text(terms['bank_name']);
      form.accountName.text = _text(terms['account_name']);
      form.accountNumber.text = _text(terms['account_number']);
      form.ifsc.text = _text(terms['ifsc']);
    }
    return form;
  }

  // ----------------------------------------------------------------- write

  /// "Submit for approval": the pickup point, its schedule and terms, and one
  /// outbox item for `PUT /outbound-sources/{id}`.
  static Future<void> save(
    OutboundLiveSession session,
    IecSourceDraft form,
    IecLocalizations l10n,
  ) async {
    final options = form.options!;
    final id = form.sourceId ?? session.newId();
    final scheduleId = session.newId();
    final termsId = session.newId();
    String? trimmed(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();

    final area = options.areas.firstWhere((a) => a.name == form.area);
    final warehouse = options.warehouses.firstWhere(
      (w) => w.name == form.warehouse,
    );
    final sorted = form.material == IecMaterialMode.sorted;
    final itemIds = [
      if (sorted)
        for (final item in options.items)
          if (form.items.contains(item.name)) item.id,
    ];

    // Schedule: only the fields its pattern uses.
    final pattern = form.pattern!;
    final code = switch (pattern) {
      IecPickupPattern.weekly => 'WEEKLY',
      IecPickupPattern.oneTime => 'ONE_TIME',
      IecPickupPattern.daily => 'DAILY',
      IecPickupPattern.onCall => 'ON_DEMAND',
    };
    final weekdays = pattern == IecPickupPattern.weekly
        ? (form.days.toList()..sort())
        : <int>[];
    final slots = <Map<String, String>>[
      if (pattern != IecPickupPattern.onCall)
        if (form.window == IecTimeWindow.custom)
          {'start': _hhmm(form.windowFrom!), 'end': _hhmm(form.windowTo!)}
        else if (_slots[form.window] case (final start, final end))
          {'start': start, 'end': end},
    ];
    final startsOn = _iso(form.startsOn!);
    final endsOn = form.needsEventEnd && form.eventEndsOn != null
        ? _iso(form.eventEndsOn!)
        : null;
    final scheduleSummary = [
      IecScheduleSection.patternLabel(l10n, pattern),
      if (weekdays.isNotEmpty)
        [
          // 1 January 2024 was a Monday.
          for (final d in weekdays)
            DateFormat('E', l10n.localeName).format(DateTime(2024, 1, d)),
        ].join(', '),
      for (final slot in slots) '${slot['start']}–${slot['end']}',
    ].join(' · ');

    // Payment terms.
    final type = switch (form.payment) {
      IecPaymentType.none => 'NONE',
      IecPaymentType.perKg => 'PER_KG',
      IecPaymentType.fixed => 'FIXED',
    };
    final paid = form.payment != IecPaymentType.none;
    final weekly =
        form.payWhen == IecPayWhen.monday ||
        form.payWhen == IecPayWhen.saturday;
    final method = switch (form.method) {
      IecPayMethod.cash => 'CASH',
      IecPayMethod.upi => 'UPI',
      IecPayMethod.bank => 'BANK',
      null => null,
    };
    final rate = form.payment == IecPaymentType.perKg
        ? double.parse(form.rate.text.trim())
        : null;
    final fixed = form.payment == IecPaymentType.fixed
        ? double.parse(form.amount.text.trim())
        : null;
    final terms = <String, Object?>{
      'type': type,
      if (rate != null) ...{'per_kg_mode': 'ONE_RATE', 'rate_per_kg': rate},
      'fixed_amount': ?fixed,
      if (paid) ...{
        'period': weekly ? 'WEEKLY' : 'MONTHLY',
        if (weekly)
          'due_weekday': form.payWhen == IecPayWhen.monday ? 1 : 6
        else
          'due_month_day': form.payWhen == IecPayWhen.monthStart ? 1 : -1,
        'method': method,
        if (method == 'UPI') 'upi_id': trimmed(form.upiId),
        if (method == 'BANK') ...{
          'bank_name': trimmed(form.bankName),
          'account_name': trimmed(form.accountName),
          'account_number': trimmed(form.accountNumber),
          'ifsc': form.ifsc.text.trim().toUpperCase(),
        },
      },
    };
    const keys = {
      'per_kg_mode': 'perKgMode',
      'rate_per_kg': 'ratePerKg',
      'fixed_amount': 'fixedAmount',
      'due_weekday': 'dueWeekday',
      'due_month_day': 'dueMonthDay',
      'upi_id': 'upiId',
      'bank_name': 'bankName',
      'account_name': 'accountName',
      'account_number': 'accountNumber',
    };
    // The server writes its own sentence; this one shows until it answers.
    final termsSummary = !paid
        ? l10n.noPaymentSummary
        : l10n.paidSummary(
            rate != null
                ? l10n.perKgFigure(_figure(rate))
                : '₹${_figure(fixed)}',
            switch (form.payWhen!) {
              IecPayWhen.monday => l10n.payMonday,
              IecPayWhen.saturday => l10n.paySaturday,
              IecPayWhen.monthStart => l10n.payMonthStart,
              IecPayWhen.monthEnd => l10n.payMonthEnd,
            },
            switch (form.method!) {
              IecPayMethod.cash => l10n.methodCash,
              IecPayMethod.upi => l10n.methodUpi,
              IecPayMethod.bank => l10n.methodBank,
            },
          );

    final contactRole = _roles[form.role];
    final phone = form.mobile.text.trim();
    final email = trimmed(form.email)?.toLowerCase();
    final gstin = trimmed(form.gstin)?.toUpperCase();
    final pan = trimmed(form.pan)?.toUpperCase();
    final leadId = form.sourceId == null ? form.lead?.id : null;
    final body = <String, Object?>{
      'name': form.business.text.trim(),
      'categoryId': form.category!.id,
      'contactName': form.contact.text.trim(),
      'contactPhone': phone,
      'contactRole': ?contactRole,
      'contactEmail': ?email,
      'gstin': ?gstin,
      'pan': ?pan,
      if (form.address.isNotEmpty) 'address': form.address,
      if (form.notes.isNotEmpty) 'notes': form.notes,
      if (form.photoUrls.isNotEmpty) 'photoUrls': form.photoUrls,
      'lat': form.lat,
      'lng': form.lng,
      'areaId': area.id,
      'warehouseId': warehouse.id,
      'materialMode': sorted ? 'SORTED' : 'MIXED',
      if (sorted) 'itemIds': itemIds,
      'isEvent': form.isEvent,
      'schedule': {
        'id': scheduleId,
        'pattern': code,
        if (weekdays.isNotEmpty) 'weekdays': weekdays,
        if (slots.isNotEmpty) 'slots': slots,
        'startsOn': startsOn,
        'endsOn': ?endsOn,
        'allowsExtra': form.allowsExtra,
      },
      'paymentTerms': {
        'id': termsId,
        for (final entry in terms.entries)
          keys[entry.key] ?? entry.key: entry.value,
      },
      'sourceUserPhone': phone,
      'leadId': ?leadId,
    };

    await session.change(
      () => session.writes.saveSource(
        id: id,
        row: {
          'name': form.business.text.trim(),
          'category_id': form.category!.id,
          'category_name': form.category!.name,
          'material_mode': sorted ? 'SORTED' : 'MIXED',
          'is_event': form.isEvent,
          'area_id': area.id,
          'area_name': area.name,
          'warehouse_id': warehouse.id,
          'address': form.address.isEmpty ? null : form.address,
          'lat': form.lat,
          'lng': form.lng,
          'contact_name': form.contact.text.trim(),
          'contact_phone': phone,
          'contact_role': contactRole,
          'contact_email': email,
          'gstin': gstin,
          'pan': pan,
          'source_user_phone': phone,
          'notes': form.notes.isEmpty ? null : form.notes,
          'lead_id': leadId,
        },
        itemIds: itemIds,
        scheduleRow: {
          'id': scheduleId,
          'pattern': code,
          'weekdays': jsonEncode(weekdays),
          'except_weekdays': '[]',
          'month_days': '[]',
          'nth_weekdays': '[]',
          'slots': jsonEncode(slots),
          'starts_on': startsOn,
          'ends_on': endsOn,
          'holiday_rule': 'SKIP',
          'allows_extra': form.allowsExtra ? 1 : 0,
          'effective_from': startsOn,
          'summary': scheduleSummary,
        },
        termsRow: {
          'id': termsId,
          ...terms,
          'effective_from': _iso(form.today),
          'summary': termsSummary,
        },
        body: body,
      ),
    );
  }

  // --------------------------------------------------------------- helpers

  static String _text(Object? value) => value?.toString().trim() ?? '';

  /// A rate or an amount without an empty decimal: 500, not 500.0.
  static String _figure(Object? value) {
    final number = value is num ? value : num.tryParse(_text(value));
    if (number == null) return _text(value);
    return number == number.roundToDouble()
        ? number.toStringAsFixed(0)
        : '$number';
  }

  static List<Object?> _list(Object? json) {
    final decoded = json is String && json.isNotEmpty ? jsonDecode(json) : null;
    return decoded is List ? decoded : const [];
  }

  static List<String> _strings(Object? json) => [
    for (final value in _list(json)) '$value',
  ];

  static DateTime? _date(Object? value) {
    final text = _text(value);
    var time = DateTime.tryParse(text);
    if (time == null) return null;
    if (text.length > 10) {
      time = time.toUtc().add(const Duration(hours: 5, minutes: 30));
    }
    return DateTime(time.year, time.month, time.day);
  }

  static TimeOfDay? _time(String value) {
    final parts = value.split(':');
    if (parts.length < 2) return null;
    return TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 0,
      minute: int.tryParse(parts[1]) ?? 0,
    );
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  static String _hhmm(TimeOfDay time) =>
      '${_two(time.hour)}:${_two(time.minute)}';

  static String _iso(DateTime day) =>
      '${day.year}-${_two(day.month)}-${_two(day.day)}';
}
