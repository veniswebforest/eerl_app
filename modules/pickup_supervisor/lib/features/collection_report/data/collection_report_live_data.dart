import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/collection_report/model/collection_report_models.dart';

/// The days a period chip covers, as IST days ending [today].
DateTimeRange reportRange(
  ReportPeriod period,
  DateTime today, {
  DateTimeRange? custom,
}) => switch (period) {
  ReportPeriod.today => DateTimeRange(start: today, end: today),
  ReportPeriod.yesterday => DateTimeRange(
    start: today.subtract(const Duration(days: 1)),
    end: today.subtract(const Duration(days: 1)),
  ),
  ReportPeriod.week => DateTimeRange(
    start: today.subtract(Duration(days: today.weekday - 1)),
    end: today,
  ),
  ReportPeriod.month => DateTimeRange(
    start: DateTime(today.year, today.month),
    end: today,
  ),
  ReportPeriod.custom =>
    custom ??
        DateTimeRange(
          start: today.subtract(Duration(days: today.weekday - 1)),
          end: today,
        ),
};

/// "Today" for the report: the session's IST day.
DateTime reportToday(OutboundLiveSession session) =>
    DateTime.parse(session.clock.today);

/// The Collection Report worked out on the phone from `trip_stops` and
/// `due_pickups` (what the phone holds: the supervisor's last 30 days).
abstract final class CollectionReportLive {
  /// `YYYY-MM-DD`.
  static String day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static Future<CollectionReportData> load(
    OutboundLiveSession session,
    DateTimeRange range,
  ) async {
    final q = session.queries;
    final from = day(range.start);
    final to = day(range.end);
    final today = session.clock.today;
    final rows = await q.reportVisits(from: from, to: to);
    final trips = (await q.collectionSummary(from: from, to: to))?['trips'];

    var kg = 0.0;
    var pcs = 0.0;
    var collected = 0;
    var zeroKg = 0;
    var missed = 0;
    var cancelled = 0;
    final routes = <String, _RouteTally>{};
    final categories = <PickupCategory, _CategoryTally>{};
    final lookAt = {for (final o in LookAtOutcome.values) o: <LookAtStop>[]};

    for (final row in rows) {
      final status = row['status'] as String? ?? '';
      final tripStatus = row['trip_status'] as String?;
      final onTrip = row['trip_id'] != null && tripStatus != null;
      final due = row['due_date'] as String? ?? '';
      final (stopKg, stopPcs) = status == 'COLLECTED'
          ? _amounts(row)
          : (0.0, 0.0);
      final isMissed =
          (status == 'PLANNED' || status == 'DUE') &&
          (due.compareTo(today) < 0 ||
              const {
                'AT_WAREHOUSE',
                'CHECKING',
                'APPROVED',
                'CANCELLED',
              }.contains(tripStatus));
      kg += stopKg;
      pcs += stopPcs;
      switch (status) {
        case 'COLLECTED':
          collected++;
        case 'NOT_COLLECTED':
          zeroKg++;
        case 'SOURCE_CANCELLED':
          cancelled++;
      }
      if (isMissed) missed++;

      if (onTrip && tripStatus != 'CANCELLED') {
        final routeKey = '${row['route_id'] ?? row['route_name']}';
        final tally = routes.putIfAbsent(
          routeKey,
          () => _RouteTally(
            row['route_name'] as String? ?? '',
            row['vehicle_kind'] == 'CONTRACT'
                ? RouteVehicle.contract
                : RouteVehicle.own,
          ),
        );
        tally.total++;
        if (status == 'COLLECTED') tally.done++;
        tally.kg += stopKg;
      }
      final category = switch (row['pickup_category']) {
        'DAILY' => PickupCategory.daily,
        'WEEKLY' => PickupCategory.weekly,
        'BI_WEEKLY' => PickupCategory.biWeekly,
        'MONTHLY' => PickupCategory.monthly,
        'ON_CALL' || 'ONE_TIME' => PickupCategory.onCall,
        _ => null,
      };
      if (category != null) {
        final tally = categories.putIfAbsent(category, _CategoryTally.new);
        tally.stops++;
        tally.kg += stopKg;
      }

      final outcome = isMissed
          ? LookAtOutcome.missed
          : switch (status) {
              'SOURCE_CANCELLED' => LookAtOutcome.cancelledBySource,
              'NOT_COLLECTED' => LookAtOutcome.zeroKg,
              _ => null,
            };
      if (outcome != null) {
        lookAt[outcome]!.add(_lookAtStop(session, row, outcome, onTrip));
      }
    }

    final routeRows =
        routes.values
            .map(
              (r) => ReportRouteRow(
                r.name,
                r.vehicle,
                r.done,
                r.total,
                r.kg.round(),
              ),
            )
            .toList()
          ..sort((a, b) => b.kg.compareTo(a.kg));
    return CollectionReportData(
      range: range,
      kg: kg.round(),
      pcs: pcs.round(),
      due: rows.length,
      collected: collected,
      zeroKg: zeroKg,
      missed: missed,
      cancelled: cancelled,
      trips: (trips as num?)?.toInt() ?? 0,
      routes: routeRows,
      categories: [
        for (final c in PickupCategory.values)
          if (categories[c] case final tally?)
            ReportCategoryRow(c, tally.stops, tally.kg.round()),
      ],
      lookAt: [
        for (final o in LookAtOutcome.values)
          ReportLookAtRow(o, [
            for (final s in lookAt[o]!.take(2)) s.name,
          ], lookAt[o]!.length),
      ],
      lookAtStops: lookAt,
      madeBy: session.actor.name,
      madeAt: session.clock.utc.add(const Duration(hours: 5, minutes: 30)),
    );
  }

  /// A collected stop's KG and pieces: `total_kg`, else its lines.
  static (double, double) _amounts(Map<String, Object?> row) {
    var kg = 0.0;
    var pcs = 0.0;
    final raw = row['entry_lines'];
    final lines = raw is String ? (jsonDecode(raw) as List? ?? const []) : [];
    for (final line in lines.whereType<Map>()) {
      final quantity = (line['quantity'] as num?)?.toDouble() ?? 0;
      if ((line['unit'] ?? 'KG') == 'KG') {
        kg += quantity;
      } else {
        pcs += quantity;
      }
    }
    final total = (row['total_kg'] as num?)?.toDouble();
    return (total ?? kg, pcs);
  }

  static LookAtStop _lookAtStop(
    OutboundLiveSession session,
    Map<String, Object?> row,
    LookAtOutcome outcome,
    bool onTrip,
  ) {
    final contract = row['vehicle_kind'] == 'CONTRACT';
    final vehicleDetail = contract
        ? LookAtDetail.contractVehicle
        : LookAtDetail.ownVehicle;
    final vehicleValue = contract
        ? row['vehicle'] as String? ?? ''
        : row['driver_name'] as String? ?? '';
    final tripStatus = row['trip_status'] as String?;
    final (detail, value, reason) = switch (outcome) {
      LookAtOutcome.missed => (
        onTrip ? vehicleDetail : LookAtDetail.extraPickup,
        onTrip ? vehicleValue : '',
        !onTrip
            ? LookAtReason.noRoute
            : tripStatus == 'CANCELLED'
            ? LookAtReason.tripCancelled
            : LookAtReason.notRecorded,
      ),
      LookAtOutcome.cancelledBySource => (
        row['status'] == 'SOURCE_CANCELLED' &&
                row['recorded_by_name'] != null &&
                onTrip
            ? LookAtDetail.calledOffAtStop
            : row['source_cancelled_by_name'] == session.actor.name
            ? LookAtDetail.calledOffByYou
            : LookAtDetail.calledOffByIec,
        row['recorded_by_name'] as String? ?? '',
        switch (row['source_cancel_reason']) {
          'CLOSED' => LookAtReason.closedToday,
          'HOLIDAY' => LookAtReason.holiday,
          'SHIFTED' => LookAtReason.shifted,
          'NO_MATERIAL' => LookAtReason.noMaterial,
          _ => LookAtReason.other,
        },
      ),
      LookAtOutcome.zeroKg => (
        vehicleDetail,
        vehicleValue,
        switch (row['zero_kg_reason']) {
          'NO_MATERIAL' => LookAtReason.noMaterialToday,
          'CLOSED' => LookAtReason.closed,
          'REFUSED' => LookAtReason.refused,
          'VEHICLE_FULL' => LookAtReason.vehicleFull,
          'NOT_REACHABLE' => LookAtReason.notReachable,
          _ => LookAtReason.other,
        },
      ),
    };
    return LookAtStop(
      name: row['source_name'] as String? ?? '',
      route: onTrip ? row['route_name'] as String? : null,
      date:
          DateTime.tryParse(row['due_date'] as String? ?? '') ??
          reportToday(session),
      detail: detail,
      detailValue: value,
      reason: reason,
      stopId: row['id'] as String?,
      tripId: onTrip ? row['trip_id'] as String? : null,
    );
  }
}

class _RouteTally {
  _RouteTally(this.name, this.vehicle);

  final String name;
  final RouteVehicle vehicle;
  int done = 0;
  int total = 0;
  double kg = 0;
}

class _CategoryTally {
  int stops = 0;
  double kg = 0;
}
