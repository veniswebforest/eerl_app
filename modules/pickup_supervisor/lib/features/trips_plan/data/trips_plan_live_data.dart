import 'package:eerl_app/features/outbound/data/trips_plan_service.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/driver/data/driver_live_data.dart';
import 'package:pickup_supervisor/features/trips_plan/model/trips_plan_models.dart';

/// Trips plan · Today and Tomorrow from SQLite (outbound doc, Pickup
/// Supervisor screens · Trips Plan). Later days are the online plan.
class LiveTripsPlan {
  const LiveTripsPlan({
    required this.today,
    required this.tomorrow,
    this.areas = '',
  });

  /// The areas the supervisor covers: "Adajan, Vesu, Pal".
  final String areas;

  final List<TripPlanTrip> today;
  final List<TripPlanTrip> tomorrow;

  int stopsOf(List<TripPlanTrip> trips) =>
      trips.fold(0, (sum, t) => sum + t.schedule.stops);

  static Future<LiveTripsPlan> load(OutboundLiveSession session) async =>
      LiveTripsPlan(
        today: await _day(session, session.clock.today),
        tomorrow: await _day(session, session.clock.tomorrow),
        areas: [
          for (final a in await session.queries.supervisorAreas())
            a['name'] as String? ?? '',
        ].where((name) => name.isNotEmpty).join(', '),
      );

  static Future<List<TripPlanTrip>> _day(
    OutboundLiveSession session,
    String day,
  ) async {
    final q = session.queries;
    final notUsing = {
      for (final row in await q.driverNotUsingApp())
        if (row['vehicle_kind'] == 'OWN') row['id'],
    };
    final trips = <TripPlanTrip>[];
    for (final row in await q.tripsPlan(day)) {
      final id = row['id']! as String;
      final categories = <String?, int>{
        for (final c in await q.tripCategoryCounts(id))
          c['pickup_category'] as String?: (c['stops'] as num?)?.toInt() ?? 0,
      };
      final inactive = (await q.tripInactiveSources(id)).length;
      final stops = (row['stops'] as num?)?.toInt() ?? 0;
      final collected = (row['collected'] as num?)?.toInt() ?? 0;
      final status = row['status'] as String?;
      final contract = row['vehicle_kind'] == 'CONTRACT';
      final kg = (row['kg'] as num?)?.toDouble() ?? 0;
      trips.add(
        TripPlanTrip(
          id: id,
          name: row['route_name'] as String? ?? '',
          time:
              '${formatClock(row['shift_start'] as String? ?? '')} – '
              '${formatClock(row['shift_end'] as String? ?? '')}',
          status: switch (status) {
            'PLANNED' => TripStatus.planned,
            'APPROVED' => TripStatus.approved,
            _ => TripStatus.onRoute,
          },
          liveStatus: status,
          vehicleKind: contract
              ? TripVehicleKind.contract
              : TripVehicleKind.own,
          plate: row['vehicle'] as String? ?? '',
          crew: TripCrew(
            driver: row['driver_name'] as String? ?? '',
            helper: row['labour_name'] as String?,
            transporter: contract ? row['transporter_name'] as String? : null,
            // Changed for today: whose place the driver takes.
            coveringFor:
                row['changed_for_today'] == 1 &&
                    row['route_driver_name'] != null &&
                    row['route_driver_name'] != row['driver_name']
                ? row['route_driver_name'] as String?
                : null,
          ),
          schedule: TripSchedule(
            stops: stops,
            daily: categories['DAILY'] ?? 0,
            weekly: categories['WEEKLY'] ?? 0,
            biWeekly: categories['BI_WEEKLY'] ?? 0,
            monthly: categories['MONTHLY'] ?? 0,
            onCall: categories['ON_CALL'] ?? 0,
            paused: inactive,
            extra: (row['extra'] as num?)?.toInt() ?? 0,
          ),
          alert: notUsing.contains(id)
              ? TripAlert.driverNotUsingApp
              : row['changed_for_today'] == 1
              ? TripAlert.changedForToday
              : null,
          progress: status == 'PLANNED'
              ? null
              : TripProgress(TripProgressKind.collectedOf, collected, stops),
          weightKg: status == 'PLANNED' ? null : formatKg(kg),
          driverPhone: row['driver_phone'] as String?,
        ),
      );
    }
    return trips;
  }
}

/// One day of `GET /trips-plan` (This week, Chosen dates).
class OnlinePlanDay {
  const OnlinePlanDay({required this.day, required this.trips});

  final TripsPlanDay day;
  final List<TripPlanTrip> trips;
}

/// The plan of [from]..[to], by the days from [today].
Future<Map<int, OnlinePlanDay>> loadOnlinePlan({
  required DateTime today,
  required DateTime from,
  required DateTime to,
}) async {
  String iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
  final base = DateTime.utc(today.year, today.month, today.day);
  final days = <int, OnlinePlanDay>{};
  for (final json in await TripsPlanService.instance.fetchDays(
    from: iso(from),
    to: iso(to),
  )) {
    final date = DateTime.tryParse('${json['date'] ?? json['day'] ?? ''}');
    if (date == null) continue;
    final index = DateTime.utc(
      date.year,
      date.month,
      date.day,
    ).difference(base).inDays;
    days[index] = _planDay(json, index);
  }
  return days;
}

OnlinePlanDay _planDay(Map<String, Object?> json, int index) {
  final trips = [
    if (json['trips'] case final List<Object?> rows)
      for (final row in rows)
        if (row is Map) _planTrip(Map<String, Object?>.from(row)),
  ];
  final totals = json['totals'];
  // A total the answer leaves out is counted from its trips.
  int total(List<String> keys, int counted) {
    if (totals is Map) {
      for (final key in keys) {
        if (totals[key] case final num value) return value.toInt();
      }
    }
    return counted;
  }

  int sum(int Function(TripPlanTrip t) of) =>
      trips.fold(0, (total, t) => total + of(t));
  final contract = trips
      .where((t) => t.vehicleKind == TripVehicleKind.contract)
      .length;
  final count = total(const ['trips'], trips.length);
  final holidays = json['holidays'];
  return OnlinePlanDay(
    trips: trips,
    day: TripsPlanDay(
      dayIndex: index,
      trips: count,
      stops: total(const ['stops'], sum((t) => t.schedule.stops)),
      ownVehicles: total(const ['own', 'ownVehicles'], trips.length - contract),
      contractVehicles: total(const ['contract', 'contractVehicles'], contract),
      extraPickups: total(const [
        'extraPickups',
        'extra',
      ], sum((t) => t.schedule.extra)),
      pausedSources: total(const [
        'pausedSources',
        'paused',
      ], sum((t) => t.schedule.paused)),
      closed: count == 0 && holidays is List && holidays.isNotEmpty,
    ),
  );
}

TripPlanTrip _planTrip(Map<String, Object?> t) {
  String text(List<String> keys) {
    for (final key in keys) {
      final value = t[key];
      if (value is String && value.trim().isNotEmpty) return value.trim();
      // A nested record: `route: {id, name}`.
      if (value is Map && value['name'] is String) {
        return (value['name']! as String).trim();
      }
    }
    return '';
  }

  int count(List<String> keys) {
    for (final key in keys) {
      final value = t[key];
      if (value is num) return value.toInt();
      if (value is List) return value.length;
    }
    return 0;
  }

  final status = text(const ['status']);
  final contract =
      text(const ['vehicleKind']) == 'CONTRACT' ||
      text(const ['rentedVehicleNumber']).isNotEmpty;
  final tripId = text(const ['tripId']);
  // The answer's `shift: {name, start, end}`.
  final shift = t['shift'];
  String clock(String key, List<String> flat) =>
      shift is Map && shift[key] is String ? shift[key]! as String : text(flat);
  // Its `byCategory: [{category, stops}]`.
  final categories = <Object?, int>{
    if (t['byCategory'] case final List<Object?> rows)
      for (final row in rows)
        if (row case {'category': final category, 'stops': final num stops})
          category: stops.toInt(),
  };
  final route = t['route'];
  final routeId = text(const ['routeId']);
  final helper = text(const ['labourName', 'labour']);
  final transporter = text(const ['transporterName']);
  final phone = text(const ['driverPhone', 'rentedDriverPhone']);
  final expected = tripId.isEmpty || status == 'EXPECTED';
  return TripPlanTrip(
    id: tripId.isEmpty ? null : tripId,
    routeId: routeId.isNotEmpty
        ? routeId
        : route is Map
        ? route['id'] as String?
        : null,
    name: text(const ['routeName', 'name', 'route']),
    // As the cards of the trips already made write it.
    time: [
      clock('start', const ['shiftStart', 'startTime']),
      clock('end', const ['shiftEnd', 'endTime']),
    ].where((at) => at.isNotEmpty).map(formatClock).join(' – '),
    status: expected
        ? TripStatus.expected
        : switch (status) {
            'PLANNED' => TripStatus.planned,
            'APPROVED' => TripStatus.approved,
            _ => TripStatus.onRoute,
          },
    liveStatus: expected ? null : status,
    vehicleKind: contract ? TripVehicleKind.contract : TripVehicleKind.own,
    plate: text(const [
      'vehiclePlate',
      'plateNumber',
      'rentedVehicleNumber',
      'vehicle',
    ]),
    crew: TripCrew(
      driver: text(const ['driverName', 'rentedDriverName', 'driver']),
      helper: helper.isEmpty ? null : helper,
      transporter: contract && transporter.isNotEmpty ? transporter : null,
    ),
    schedule: TripSchedule(
      stops: count(const ['stops', 'stopCount']),
      daily: categories['DAILY'] ?? 0,
      weekly: categories['WEEKLY'] ?? 0,
      biWeekly: categories['BI_WEEKLY'] ?? 0,
      monthly: categories['MONTHLY'] ?? 0,
      onCall: categories['ON_CALL'] ?? 0,
      extra: count(const ['extraPickups', 'extra']),
      paused: count(const ['pausedSources', 'paused']),
    ),
    driverPhone: phone.isEmpty ? null : phone,
  );
}
