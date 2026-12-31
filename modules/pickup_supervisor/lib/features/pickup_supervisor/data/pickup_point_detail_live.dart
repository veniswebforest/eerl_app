import 'package:eerl_app/features/outbound/data/outbound_writes.dart';
import 'package:intl/intl.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/cash_payments/data/points_to_pay_live_data.dart';
import 'package:pickup_supervisor/features/cash_payments/model/cash_payments_models.dart';
import 'package:pickup_supervisor/features/driver/data/driver_live_data.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/data/requests_live_data.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/data/sources_live_data.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

/// How a past stop ended.
enum PointStopOutcome { collected, zeroKg, missed, cancelled }

/// Pickup point detail beyond its card (outbound doc, My Pickup Points):
/// the payment, the next pickups, the recent stops, the waiting requests
/// and who to call.
class LivePointDetail {
  const LivePointDetail({
    required this.source,
    required this.terms,
    required this.owed,
    required this.nextDueOn,
    required this.lastPaidOn,
    required this.toPay,
    required this.cashInHand,
    required this.today,
    required this.upcoming,
    required this.recent,
    required this.requests,
  });

  final LiveSource source;

  /// "Paid ₹12 per kg, every Monday, in cash"; empty: no terms.
  final String terms;
  final double owed;
  final String nextDueOn;
  final String lastPaidOn;

  /// Set while something is owed: what Pay opens with.
  final PickupPointToPay? toPay;
  final int cashInHand;
  final DateTime today;

  /// (day, time) of the next pickups.
  final List<(String, String)> upcoming;

  /// (day, outcome, kg) of the latest stops.
  final List<(String, PointStopOutcome, double?)> recent;

  /// (kind, who and when) of the requests still waiting.
  final List<(String, String)> requests;

  bool get hasPayment => terms.isNotEmpty || owed > 0;

  static Future<LivePointDetail?> load(
    OutboundLiveSession session,
    DriverLocalizations l10n,
    String sourceId,
  ) async {
    final q = session.queries;
    // Read side by side: none needs another's answer.
    final (source, row, terms, upcoming, recent, requests) = await (
      LiveSource.load(session, sourceId),
      q.pickupPointDetail(sourceId),
      q.paymentTermsInForce(sourceId),
      q.upcomingPickups(sourceId),
      q.recentStops(sourceId),
      q.waitingRequests(sourceId),
    ).wait;
    if (source == null || row == null) return null;
    final owed = (row['owed'] as num?)?.toDouble() ?? 0;
    final pay = owed > 0 ? await LivePointsToPay.load(session) : null;
    return LivePointDetail(
      source: source,
      terms: (terms?['summary'] as String?)?.trim() ?? '',
      owed: owed,
      nextDueOn: requestDay(row['next_due_on'] as String?),
      lastPaidOn: requestDay(row['last_paid_on'] as String?),
      toPay: pay?.points.where((p) => p.sourceId == sourceId).firstOrNull,
      cashInHand: pay?.cashInHand ?? 0,
      today: DateTime.parse(session.clock.today),
      upcoming: [
        for (final p in upcoming)
          if (const {'DUE', 'PLANNED'}.contains(p['status']))
            (
              _day(p['due_date']),
              p['window_start'] == null || p['window_end'] == null
                  ? l10n.liveAnyTime
                  : formatShiftRange(
                      p['window_start']! as String,
                      p['window_end']! as String,
                    ),
            ),
      ].take(4).toList(),
      recent: [
        for (final s in recent)
          (
            _day(s['due_date']),
            switch (s['outcome']) {
              'COLLECTED' => PointStopOutcome.collected,
              'ZERO_KG' => PointStopOutcome.zeroKg,
              'SOURCE_CANCELLED' => PointStopOutcome.cancelled,
              _ => PointStopOutcome.missed,
            },
            (s['total_kg'] as num?)?.toDouble(),
          ),
      ],
      requests: [
        for (final r in requests)
          (
            requestKindLabel(l10n, r['kind'] as String?),
            [
              r['raised_by_name'] as String? ?? '',
              requestDay(r['raised_at'] as String?),
            ].where((s) => s.trim().isNotEmpty).join(' · '),
          ),
      ],
    );
  }

  static String _day(Object? iso) {
    final d = DateTime.tryParse('${iso ?? ''}');
    return d == null ? '' : DateFormat('EEE d MMM').format(d);
  }
}

/// A Planned trip an unassigned pickup can still join.
class AddableTrip {
  const AddableTrip({
    required this.id,
    required this.route,
    required this.facts,
  });

  final String id;
  final String route;

  /// "8 am – 2 pm · GJ-05-BX-1234 · 4 stops".
  final String facts;

  /// My trips of the pickup's day that have not started.
  static Future<List<AddableTrip>> load(
    OutboundLiveSession session,
    DriverLocalizations l10n,
    String day,
  ) async => [
    for (final t in await session.queries.supervisorTripsOfDay(day))
      if (t['status'] == 'PLANNED')
        AddableTrip(
          id: t['id']! as String,
          route: t['route_name'] as String? ?? '',
          facts: [
            formatShiftRange(
              t['shift_start'] as String? ?? '',
              t['shift_end'] as String? ?? '',
            ),
            t['vehicle'] as String? ?? '',
            l10n.tpStops((t['stops'] as num?)?.toInt() ?? 0),
          ].where((s) => s.trim().isNotEmpty).join(' · '),
        ),
  ];
}

/// Add to today's trip: the trip is changed for its day with the pickup
/// added at the end; the team stays as it is.
Future<void> addPickupToTrip(
  OutboundLiveSession session, {
  required String tripId,
  required String duePickupId,
}) async {
  final q = session.queries;
  final trip = await q.driverTrip(tripId);
  if (trip == null) return;
  final stopIds = [
    for (final s in await q.tripStopsWithState(tripId))
      if (s['id'] != duePickupId) s['id']! as String,
    duePickupId,
  ];
  final rented = trip['vehicle_kind'] == 'CONTRACT';
  await session.change(
    () => session.writes.changeTripForToday(
      tripId: tripId,
      team: TripTeam(
        vehicleId: rented ? null : trip['vehicle_id'] as String?,
        vehiclePlate: trip['vehicle_plate'] as String?,
        rented: rented
            ? RentedVehicle(
                vehicleNumber: trip['rented_vehicle_number'] as String? ?? '',
                transporterName: trip['transporter_name'] as String?,
                driverName: trip['rented_driver_name'] as String?,
                driverPhone: trip['rented_driver_phone'] as String?,
                capacityKg: (trip['rented_capacity_kg'] as num?)?.toDouble(),
              )
            : null,
        driverId: trip['driver_id'] as String?,
        driverName: trip['driver_name'] as String?,
        driverPhone: trip['driver_phone'] as String?,
        labourId: trip['labour_id'] as String?,
        labourName: trip['labour_name'] as String?,
        labourPhone: trip['labour_phone'] as String?,
      ),
      stopIds: stopIds,
    ),
  );
}
