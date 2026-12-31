import 'dart:convert';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:intl/intl.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/driver/data/driver_live_data.dart';
import 'package:pickup_supervisor/features/route_detail/model/route_detail_models.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

/// One trip as the Pickup Supervisor's Trip details shows it, from SQLite
/// (outbound doc, Pickup Supervisor screens · Trip Details).
class LiveTripDetail {
  const LiveTripDetail({
    required this.tripId,
    required this.routeId,
    required this.tripDate,
    required this.tripDateLabel,
    required this.status,
    required this.state,
    required this.summary,
    required this.stops,
    required this.cancelReason,
    required this.driverNotUsingApp,
    required this.routeActive,
    required this.changedForToday,
    required this.warehouseResult,
    this.upcoming = const [],
    this.teamChange,
    this.warehouseLat,
    this.warehouseLng,
  });

  /// Next 7 Days: the route's pickup points with their visits in the week
  /// after the trip's day.
  final List<RouteStop> upcoming;

  /// Changed for today: who drives instead of the route's own driver.
  final TripTeamChange? teamChange;

  /// The warehouse's map point (the trip's map).
  final double? warehouseLat;
  final double? warehouseLng;

  /// At the warehouse or being checked: nothing left to complete.
  bool get handedOver => status == 'AT_WAREHOUSE' || status == 'CHECKING';

  /// An approved trip's weighbridge result; null before approval.
  final WarehouseResult? warehouseResult;

  final String tripId;
  final String routeId;

  /// `YYYY-MM-DD`.
  final String tripDate;

  /// "Fri 27 Nov".
  final String tripDateLabel;

  /// PLANNED | ON_ROUTE | AT_WAREHOUSE | CHECKING | APPROVED | CANCELLED.
  final String status;
  final TripState state;
  final RouteSummary summary;
  final List<RouteStop> stops;
  final String? cancelReason;
  final bool driverNotUsingApp;
  final bool routeActive;
  final bool changedForToday;

  static Future<LiveTripDetail?> load(
    OutboundLiveSession session,
    String tripId,
    DriverLocalizations l10n,
  ) async {
    final q = session.queries;
    final trip = await q.driverTrip(tripId);
    if (trip == null) return null;
    final routeId = trip['route_id']! as String;
    final tripDate = trip['trip_date'] as String? ?? session.clock.today;
    final status = trip['status'] as String? ?? 'PLANNED';

    // The stops with their display state, the pickups the source called off
    // ahead of the day, and the route's paused or switched-off points.
    final stopRows = await q.tripStopsWithState(tripId);
    final cancelledAhead = await q.tripCancelledBySource(tripId);
    final inactive = await q.tripInactiveSources(tripId);
    final categories = <String?, int>{
      for (final row in await q.tripCategoryCounts(tripId))
        row['pickup_category'] as String?: (row['stops'] as num?)?.toInt() ?? 0,
    };
    final routeSources = await q.routeSources(routeId);
    final routeCards = await q.routeCards();
    final route = routeCards.where((r) => r['id'] == routeId).firstOrNull;
    final notUsing = (await q.driverNotUsingApp()).any(
      (row) => row['id'] == tripId && row['vehicle_kind'] == 'OWN',
    );

    var nextMarked = false;
    final stops = <RouteStop>[];
    for (final row in stopRows) {
      final state = row['display_state'] as String?;
      var stopStatus = switch (state) {
        'COLLECTED' => StopStatus.collected,
        'ZERO_KG' => StopStatus.zeroKg,
        'MISSED' => StopStatus.missed,
        'SOURCE_CANCELLED' => StopStatus.cancelledBySource,
        _ => StopStatus.pending,
      };
      // The next stop only on a trip under way.
      if (state == 'PENDING' && status == 'ON_ROUTE' && !nextMarked) {
        stopStatus = StopStatus.nextStop;
        nextMarked = true;
      }
      final detail = await q.stopDetail(row['id']! as String) ?? row;
      final summary = detail['schedule_summary'];
      // What was recorded at a visited stop (collected, 0 kg, at the gate).
      final recorded =
          stopStatus == StopStatus.collected ||
          stopStatus == StopStatus.zeroKg ||
          state == 'AT_GATE';
      final sourceId = row['source_id'] as String?;
      final extra = detail['origin'] == 'EXTRA';
      // Missed: where the trip went and when; cancelled at the stop: who
      // called it off and the next visit.
      final record = recorded
          ? await _liveRecord(session, detail, l10n)
          : stopStatus == StopStatus.missed
          ? StopRecord(
              warehouse: trip['warehouse_name'] as String? ?? '',
              reachedAt: trip['handed_over_at'] == null
                  ? ''
                  : _clock(trip['handed_over_at']! as String),
              missedWhy: switch (status) {
                'PLANNED' => MissedWhy.notStarted,
                'ON_ROUTE' => MissedWhy.notHandedOver,
                _ => MissedWhy.notRecorded,
              },
              driverPhone:
                  (trip['driver_phone'] ?? trip['rented_driver_phone'])
                      as String? ??
                  '',
            )
          : stopStatus == StopStatus.cancelledBySource
          ? StopRecord(
              calledOffBy: row['recorded_by_name'] as String? ?? '',
              calledOffAt: row['recorded_at'] == null
                  ? ''
                  : _clock(row['recorded_at']! as String),
              nextPickup: await _nextVisit(session, sourceId, tripDate),
            )
          : null;
      stops.add(
        RouteStop(
          id: row['id']! as String,
          name: row['source_name'] as String? ?? '',
          type: row['material_mode'] == 'SORTED'
              ? StopType.sorted
              : StopType.mixed,
          address: row['source_address'] as String? ?? '',
          schedule: StopSchedule(
            StopScheduleKind.text,
            // An extra pickup has its own time, not the schedule's.
            time: extra
                ? _window(row) ?? l10n.liveAnyTime
                : summary as String? ?? _window(row) ?? '',
          ),
          dueWindow: _window(row),
          status: stopStatus,
          amountKg: stopStatus == StopStatus.collected
              ? formatKg(_kg(row))
              : null,
          amountPcs: stopStatus == StopStatus.collected && _pcs(row) > 0
              ? formatKg(_pcs(row))
              : null,
          record: record,
          frequency: switch (detail['pickup_category']) {
            'DAILY' => StopFrequency.daily,
            'WEEKLY' => StopFrequency.weekly,
            'MONTHLY' => StopFrequency.monthly,
            'ON_CALL' => StopFrequency.onCall,
            _ => null,
          },
          iecName: detail['iec_owner_name'] as String?,
          iecPhone: detail['iec_owner_phone'] as String?,
          sourceId: sourceId,
          extra: extra,
          lat: (row['lat'] as num?)?.toDouble(),
          lng: (row['lng'] as num?)?.toDouble(),
          noteText: state == 'AT_GATE'
              ? l10n.liveAtGate
              : reasonLabel(
                  l10n,
                  (row['zero_kg_reason'] ?? row['source_cancel_reason'])
                      as String?,
                ),
          contact: row['contact_name'] == null
              ? null
              : StopContact(
                  row['contact_name']! as String,
                  ContactRole.manager,
                  row['contact_phone'] as String? ?? '',
                  roleText: row['contact_role'] as String?,
                ),
        ),
      );
    }
    for (final row in cancelledAhead) {
      final sourceId = row['source_id'] as String?;
      final point = sourceId == null
          ? null
          : await q.pickupPointDetail(sourceId);
      stops.add(
        RouteStop(
          id: row['id']! as String,
          sourceId: sourceId,
          name: row['source_name'] as String? ?? '',
          type: point?['material_mode'] == 'SORTED'
              ? StopType.sorted
              : StopType.mixed,
          address: point?['address'] as String? ?? '',
          schedule: StopSchedule(
            StopScheduleKind.text,
            time: sourceId == null
                ? ''
                : (await q.scheduleInForce(sourceId))?['summary'] as String? ??
                      '',
          ),
          status: StopStatus.cancelledBySource,
          contact: _contact(point),
          iecName: point?['iec_owner_name'] as String?,
          iecPhone: point?['iec_owner_phone'] as String?,
          noteText:
              row['source_cancel_note'] as String? ??
              reasonLabel(l10n, row['source_cancel_reason'] as String?),
          record: StopRecord(
            calledOffBy: row['source_cancelled_by_name'] as String? ?? '',
            calledOffAt: row['source_cancelled_at'] == null
                ? ''
                : _clock(row['source_cancelled_at']! as String),
            nextPickup: await _nextVisit(session, sourceId, tripDate),
          ),
        ),
      );
    }
    for (final row in inactive) {
      final sourceId = row['id'] as String?;
      final point = sourceId == null
          ? null
          : await q.pickupPointDetail(sourceId);
      // The pause in force on the trip's day.
      final pauses = sourceId == null
          ? const <Map<String, Object?>>[]
          : await q.sourcePauses(sourceId);
      Map<String, Object?>? pause;
      for (final p in pauses) {
        final from = p['from_date'] as String? ?? '';
        final to = p['to_date'] as String?;
        if (p['cancelled_at'] == null &&
            from.compareTo(tripDate) <= 0 &&
            (to == null || to.compareTo(tripDate) >= 0)) {
          pause = p;
          break;
        }
      }
      final until = row['paused_until'] as String?;
      stops.add(
        RouteStop(
          sourceId: sourceId,
          name: row['name'] as String? ?? '',
          type: point?['material_mode'] == 'SORTED'
              ? StopType.sorted
              : StopType.mixed,
          address: point?['address'] as String? ?? '',
          schedule: StopSchedule(
            StopScheduleKind.text,
            time: until == null ? '' : l10n.rdSchedPausedTill(_dayLabel(until)),
          ),
          status: StopStatus.inactive,
          contact: _contact(point),
          iecName: point?['iec_owner_name'] as String?,
          iecPhone: point?['iec_owner_phone'] as String?,
          record: StopRecord(
            pausedRange: pause == null
                ? ''
                : [
                    _dayLabel(pause['from_date'] as String? ?? ''),
                    if (pause['to_date'] != null)
                      _dayLabel(pause['to_date']! as String),
                  ].join(' – '),
            pauseReason: pause?['reason'] as String?,
            askedOn: pause == null
                ? ''
                : _dayLabel(pause['from_date'] as String? ?? ''),
            nextPickup: await _nextVisit(session, sourceId, until ?? tripDate),
          ),
        ),
      );
    }

    final shiftStart = trip['shift_start'] as String? ?? '';
    final contract = trip['vehicle_kind'] == 'CONTRACT';
    final day = DateTime.tryParse(tripDate) ?? DateTime.now();

    final upcoming = await _weekAhead(session, routeSources, day);

    final change = trip['changed_for_today'] == 1
        ? _changedForToday(l10n, trip, await q.tripRouteTeam(tripId))
        : null;
    final warehouse = await q.tripWarehouseLocation(tripId);
    return LiveTripDetail(
      upcoming: upcoming,
      teamChange: change,
      warehouseLat: (warehouse?['lat'] as num?)?.toDouble(),
      warehouseLng: (warehouse?['lng'] as num?)?.toDouble(),
      tripId: tripId,
      routeId: routeId,
      tripDate: tripDate,
      tripDateLabel: DateFormat('EEE d MMM').format(day),
      status: status,
      state: switch (status) {
        'PLANNED' || 'CANCELLED' => TripState.planned,
        'APPROVED' => TripState.approved,
        _ => TripState.onRoute,
      },
      summary: RouteSummary(
        transporter: trip['transporter_name'] as String?,
        name: trip['route_name'] as String? ?? '',
        plate:
            (contract ? trip['rented_vehicle_number'] : trip['vehicle_plate'])
                as String? ??
            '',
        shiftTime:
            '${formatClock(shiftStart)} – ${formatClock(trip['shift_end'] as String? ?? '')}',
        assignedSources: routeSources.length,
        pausedSources: inactive.length,
        warehouse: trip['warehouse_name'] as String? ?? '',
        driverName:
            (trip['driver_name'] ?? trip['rented_driver_name']) as String? ??
            '',
        driverPhone:
            (trip['driver_phone'] ?? trip['rented_driver_phone']) as String? ??
            '',
        labourName: trip['labour_name'] as String? ?? '',
        daily: categories['DAILY'] ?? 0,
        weekly: categories['WEEKLY'] ?? 0,
        biWeekly: categories['BI_WEEKLY'] ?? 0,
        monthly: categories['MONTHLY'] ?? 0,
        onCall: categories['ON_CALL'] ?? 0,
        extra: stops.where((s) => s.extra).length,
        contractVehicle: contract,
        startedAt: trip['started_at'] == null
            ? null
            : _clock(trip['started_at']! as String),
        shift: (int.tryParse(shiftStart.split(':').first) ?? 0) >= 12
            ? RouteShift.evening
            : RouteShift.morning,
      ),
      stops: stops,
      cancelReason: status == 'CANCELLED'
          ? (trip['cancel_reason'] as String? ?? '')
          : null,
      driverNotUsingApp: notUsing,
      routeActive: (route?['is_active'] as num?) != 0,
      changedForToday: trip['changed_for_today'] == 1,
      warehouseResult: status != 'APPROVED'
          ? null
          : WarehouseResult(
              netKg: formatKg((trip['net_kg'] as num?)?.toDouble() ?? 0),
              driverKg: formatKg((trip['driver_kg'] as num?)?.toDouble() ?? 0),
              differenceKg: formatKg(
                (trip['variance_kg'] as num?)?.toDouble() ?? 0,
              ),
              differencePct: formatKg(
                (trip['variance_pct'] as num?)?.toDouble() ?? 0,
              ),
              bags: (trip['bags_received'] as num?)?.toInt() ?? 0,
              approvedBy: trip['approved_by_name'] as String? ?? '',
              approvedAt: trip['approved_at'] == null
                  ? ''
                  : _clock(trip['approved_at']! as String),
            ),
    );
  }
}

/// A route with no trip made yet (or switched off): its pickup points' visits
/// in the next 7 days, from SQLite.
class LiveRouteWeek {
  const LiveRouteWeek({required this.upcoming, required this.routeActive});

  final List<RouteStop> upcoming;
  final bool routeActive;

  static Future<LiveRouteWeek> load(
    OutboundLiveSession session,
    String routeId,
  ) async {
    final q = session.queries;
    final route = (await q.routeCards())
        .where((r) => r['id'] == routeId)
        .firstOrNull;
    final today = DateTime.tryParse(session.clock.today) ?? DateTime.now();
    return LiveRouteWeek(
      upcoming: await _weekAhead(session, await q.routeSources(routeId), today),
      routeActive: (route?['is_active'] as num?) != 0,
    );
  }
}

/// Next 7 Days: each route point's visits in the week after [day].
Future<List<RouteStop>> _weekAhead(
  OutboundLiveSession session,
  List<Map<String, Object?>> routeSources,
  DateTime day,
) async {
  final q = session.queries;
  final from = _isoDay(day);
  final weekEnd = _isoDay(day.add(const Duration(days: 7)));
  final upcoming = <RouteStop>[];
  for (final source in routeSources) {
    final sourceId = source['id']! as String;
    final days = <DateTime>[];
    for (final p in await q.upcomingPickups(sourceId)) {
      final due = p['due_date'] as String? ?? '';
      final inWeek = due.compareTo(from) > 0 && due.compareTo(weekEnd) <= 0;
      if (!inWeek) continue;
      if (!const {'DUE', 'PLANNED'}.contains(p['status'])) continue;
      final d = DateTime.tryParse(due);
      if (d != null) days.add(d);
    }
    if (days.isEmpty) continue;
    final point = await q.pickupPointDetail(sourceId);
    upcoming.add(
      RouteStop(
        sourceId: sourceId,
        name: source['name'] as String? ?? '',
        type: point?['material_mode'] == 'SORTED'
            ? StopType.sorted
            : StopType.mixed,
        address: source['address'] as String? ?? '',
        schedule: StopSchedule(
          StopScheduleKind.text,
          time:
              (await q.scheduleInForce(sourceId))?['summary'] as String? ?? '',
        ),
        status: StopStatus.pending,
        nextVisits: [
          for (final d in days) DateFormat('EEE d MMM').format(d),
        ].join(', '),
        contact: _contact(point),
        iecName: point?['iec_owner_name'] as String?,
        iecPhone: point?['iec_owner_phone'] as String?,
      ),
    );
  }
  return upcoming;
}

/// "Changed for today": the driver, labour and van that differ from the
/// route's own, and the reason the trip keeps.
TripTeamChange _changedForToday(
  DriverLocalizations l10n,
  Map<String, Object?> trip,
  Map<String, Object?>? route,
) {
  String text(Object? value) => (value as String?)?.trim() ?? '';
  final driver = text(trip['driver_name'] ?? trip['rented_driver_name']);
  final routeDriver = text(route?['driver_name']);
  final labour = text(trip['labour_name']);
  final routeLabour = text(route?['labour_name']);
  final van = text(trip['vehicle_plate'] ?? trip['rented_vehicle_number']);
  final routeVan = text(route?['vehicle']);
  bool differs(String now, String before) =>
      route != null && now != before && now.isNotEmpty;
  String line(String what, String now, String before) =>
      l10n.ctChangeLine(what, now, before.isEmpty ? '—' : before);
  final lines = [
    if (differs(driver, routeDriver)) line(l10n.ctDriver, driver, routeDriver),
    if (differs(labour, routeLabour)) line(l10n.ctLabour, labour, routeLabour),
    if (differs(van, routeVan)) line(l10n.ctVehicle, van, routeVan),
  ];
  final note = text(trip['change_note']);
  final reason = switch (trip['change_reason']) {
    'ABSENT' => l10n.ctAbsent,
    'BREAKDOWN' => l10n.msBreakdown,
    'VEHICLE_UNAVAILABLE' => l10n.ctVehicleUnavailable,
    'OTHER' => note.isEmpty ? l10n.ctOther : note,
    _ => null,
  };
  return TripTeamChange(
    driver: driver,
    replaces: routeDriver,
    driverChanged: differs(driver, routeDriver) && routeDriver.isNotEmpty,
    message: [
      if (lines.isEmpty) l10n.ctChangedStops else ...lines,
      if (reason != null) l10n.ctReasonLine(reason),
    ].join('\n'),
  );
}

/// A 0 kg or Cancelled by source reason code in words.
String? reasonLabel(DriverLocalizations l10n, String? code) => switch (code) {
  null => null,
  'CLOSED' => l10n.reasonClosed,
  'NO_MATERIAL' => l10n.noMaterialToday,
  'REFUSED' => l10n.reasonRefused,
  'NOT_REACHABLE' => l10n.reasonNotReachable,
  'VEHICLE_FULL' => l10n.reasonVehicleFull,
  'HOLIDAY' => l10n.liveReasonHoliday,
  'SHIFTED' => l10n.liveReasonShifted,
  _ => l10n.otherIssue,
};

String? _window(Map<String, Object?> row) {
  final start = row['window_start'] as String?;
  final end = row['window_end'] as String?;
  if (start == null || end == null) return null;
  return '${formatClock(start)} – ${formatClock(end)}';
}

double _kg(Map<String, Object?> row) {
  final total = (row['total_kg'] as num?)?.toDouble();
  if (total != null) return total;
  final raw = row['entry_lines'];
  if (raw is! String) return 0;
  var kg = 0.0;
  for (final line in (jsonDecode(raw) as List).whereType<Map>()) {
    if (line['unit'] == 'KG') kg += (line['quantity'] as num?)?.toDouble() ?? 0;
  }
  return kg;
}

double _pcs(Map<String, Object?> row) {
  var pcs = 0.0;
  for (final line in _lines(row)) {
    if (line['unit'] != null && line['unit'] != 'KG') {
      pcs += (line['quantity'] as num?)?.toDouble() ?? 0;
    }
  }
  return pcs;
}

/// `entry_lines` as maps (stored as JSON text).
List<Map<String, Object?>> _lines(Map<String, Object?> row) {
  final raw = row['entry_lines'];
  final list = raw is String
      ? (jsonDecode(raw) as List? ?? const [])
      : raw is List
      ? raw
      : const [];
  return [
    for (final line in list)
      if (line is Map) Map<String, Object?>.from(line),
  ];
}

List<String> _strings(Object? raw) {
  final list = raw is String
      ? (jsonDecode(raw) as List? ?? const [])
      : raw is List
      ? raw
      : const [];
  return list.whereType<String>().toList();
}

/// A photo or voice reference as something an image or player can open: a
/// URL as it is; on the phone that recorded it, the local file of its id.
Future<String> _resolveFile(OutboundLiveSession session, String ref) async {
  if (ref.startsWith('http') || ref.startsWith('/')) return ref;
  final rows = await AppDatabase.instance.query(
    'photos',
    columns: const ['local_path', 'remote_url'],
    where: 'id = ?',
    whereArgs: [ref],
  );
  if (rows.isEmpty) return '';
  return (rows.single['remote_url'] ?? rows.single['local_path']) as String? ??
      '';
}

/// "8:42 am" and "Thu 22 Oct 2026" (IST) from an ISO time.
(String, String) _clockAndDate(Object? iso) {
  final at = DateTime.tryParse('${iso ?? ''}');
  if (at == null) return ('', '');
  final ist = at.toUtc().add(const Duration(hours: 5, minutes: 30));
  return (_clock(iso! as String), DateFormat('EEE d MMM yyyy').format(ist));
}

/// "21.1959° N, 72.7933° E".
String _coords(double lat, double lng) =>
    '${lat.abs().toStringAsFixed(4)}° ${lat < 0 ? 'S' : 'N'}, '
    '${lng.abs().toStringAsFixed(4)}° ${lng < 0 ? 'W' : 'E'}';

/// The stop's record as PS-M04 shows it: when, who entered it and where,
/// the driver's note and voice note, each item with its photos, and totals.
Future<StopRecord> _liveRecord(
  OutboundLiveSession session,
  Map<String, Object?> row,
  DriverLocalizations l10n,
) async {
  final (time, date) = _clockAndDate(row['recorded_at'] ?? row['entered_at']);
  final (enteredAt, _) = _clockAndDate(row['entered_at'] ?? row['recorded_at']);
  final gate = row['entry_method'] == 'GATE';
  final lat = (row['entry_lat'] as num?)?.toDouble();
  final lng = (row['entry_lng'] as num?)?.toDouble();
  final distance = (row['distance_m'] as num?)?.toDouble();

  // Photos: each item's own photo starts its group; the photos saved right
  // after it belong to it too (the order the driver's phone sends them).
  final lines = _lines(row);
  final photoRefs = _strings(row['photo_urls']);
  final linePhotos = {
    for (final (i, line) in lines.indexed)
      if (line['photo_url'] is String) line['photo_url']! as String: i,
  };
  final groups = List.generate(lines.length, (_) => <String>[]);
  final general = <String>[];
  int? current;
  for (final ref in photoRefs) {
    current = linePhotos[ref] ?? current;
    (current == null ? general : groups[current]).add(ref);
  }
  for (final (i, line) in lines.indexed) {
    final own = line['photo_url'];
    if (own is String && !groups[i].contains(own)) groups[i].insert(0, own);
  }

  final itemImages = {
    for (final item in await session.queries.sortedFormItems(
      row['id']! as String,
    ))
      item['id']: item['image_url'] as String?,
  };
  final items = <CollectedItem>[];
  var kg = 0.0;
  var pcs = 0.0;
  for (final (i, line) in lines.indexed) {
    final quantity = (line['quantity'] as num?)?.toDouble() ?? 0;
    final isKg = (line['unit'] ?? 'KG') == 'KG';
    if (isKg) {
      kg += quantity;
    } else {
      pcs += quantity;
    }
    final photos = [
      for (final ref in groups[i]) await _resolveFile(session, ref),
    ].where((p) => p.isNotEmpty).toList();
    final image = itemImages[line['item_id']];
    items.add(
      CollectedItem(
        name: '${line['item_name'] ?? ''}',
        unit: isKg ? CollectedUnit.kg : CollectedUnit.pcs,
        amount: isKg ? quantity.toStringAsFixed(2) : formatKg(quantity),
        thumb: image != null && image.isNotEmpty
            ? image
            : (photos.isEmpty ? '' : photos.first),
        photos: photos,
      ),
    );
  }
  final generalPhotos = [
    for (final ref in general) await _resolveFile(session, ref),
  ].where((p) => p.isNotEmpty).toList();
  final total = (row['total_kg'] as num?)?.toDouble();
  final collected = row['status'] == 'COLLECTED';
  if (lines.isEmpty && collected) {
    // Mixed: one weight with the material and scale photos.
    kg = total ?? 0;
    items.add(
      CollectedItem(
        name: l10n.mixedMaterial,
        unit: CollectedUnit.kg,
        amount: kg.toStringAsFixed(2),
        thumb: generalPhotos.isEmpty ? '' : generalPhotos.first,
        photos: generalPhotos,
      ),
    );
  } else if (generalPhotos.isNotEmpty && items.isNotEmpty) {
    // Photos not tied to an item go with the first one.
    items[0] = CollectedItem(
      name: items[0].name,
      unit: items[0].unit,
      amount: items[0].amount,
      thumb: items[0].thumb,
      photos: [...generalPhotos, ...items[0].photos],
    );
  }
  if (lines.isNotEmpty && total != null && kg == 0 && pcs == 0) kg = total;

  final note = (row['entry_note'] as String?)?.trim();
  final voice = row['voice_url'] as String?;
  return StopRecord(
    time: time,
    date: date,
    fromSlip: gate,
    entry: gate ? EntrySource.gate : EntrySource.app,
    enteredBy: (row['recorded_by_name'] ?? row['driver_name']) as String? ?? '',
    enteredAt: enteredAt,
    gps: lat == null || lng == null ? null : _coords(lat, lng),
    gpsDistanceM: distance?.round().toString(),
    gpsLat: lat,
    gpsLng: lng,
    gpsMatched: row['picked_by_hand'] != 1 && row['gps_matched'] != 0,
    note: note == null || note.isEmpty ? null : note,
    voice: voice == null || voice.isEmpty ? null : l10n.liveVoiceNoteLabel,
    voiceUrl: voice == null || voice.isEmpty
        ? null
        : await _resolveFile(session, voice),
    hasPhoto: !collected && generalPhotos.isNotEmpty,
    photos: collected ? const [] : generalPhotos,
    items: collected ? items : const [],
    totalKg: collected && (kg > 0 || pcs == 0) ? kg.toStringAsFixed(2) : null,
    totalPcs: collected && pcs > 0 ? formatKg(pcs) : null,
  );
}

/// "Thu 29 Oct" from `YYYY-MM-DD`.
String _dayLabel(String day) {
  final d = DateTime.tryParse(day);
  return d == null ? day : DateFormat('EEE d MMM').format(d);
}

/// The pickup point's person (Pickup point detail row).
StopContact? _contact(Map<String, Object?>? point) {
  final name = point?['contact_name'] as String?;
  if (name == null || name.trim().isEmpty) return null;
  return StopContact(
    name,
    ContactRole.manager,
    point?['contact_phone'] as String? ?? '',
    roleText: point?['contact_role'] as String?,
  );
}

String _isoDay(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// The pickup point's next visit after [after] ("Thu 29 Oct"), or "—".
Future<String> nextVisitLabel(
  OutboundLiveSession session,
  String? sourceId,
  String after,
) => _nextVisit(session, sourceId, after);

/// The pickup point's next visit after [after] ("Thu 29 Oct"), or "—".
Future<String> _nextVisit(
  OutboundLiveSession session,
  String? sourceId,
  String after,
) async {
  if (sourceId == null) return '—';
  for (final p in await session.queries.upcomingPickups(sourceId)) {
    final due = p['due_date'] as String? ?? '';
    final status = p['status'] as String?;
    if (due.compareTo(after) > 0 && const {'DUE', 'PLANNED'}.contains(status)) {
      return _dayLabel(due);
    }
  }
  return '—';
}

/// An ISO time as the IST clock, "8:05 am".
String _clock(String iso) {
  final at = DateTime.tryParse(iso);
  if (at == null) return '';
  final ist = at.toUtc().add(const Duration(hours: 5, minutes: 30));
  return formatClock(
    '${ist.hour.toString().padLeft(2, '0')}:${ist.minute.toString().padLeft(2, '0')}',
  );
}
