import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/driver/data/driver_live_data.dart';
import 'package:pickup_supervisor/features/route_detail/model/route_detail_models.dart';
import 'package:pickup_supervisor/features/route_detail/view/route_detail_screen.dart';

/// A route's facts for its Trip details, from a `routeCards()` row.
RouteSummary routeSummaryFromCard(Map<String, Object?> r) {
  int n(String key) => (r[key] as num?)?.toInt() ?? 0;
  final start = r['start_time'] as String? ?? '';
  return RouteSummary(
    name: r['name'] as String? ?? '',
    plate: r['vehicle'] as String? ?? '',
    shiftTime:
        '${formatClock(start)} – ${formatClock(r['end_time'] as String? ?? '')}',
    assignedSources: n('sources'),
    pausedSources: n('paused_sources'),
    warehouse: r['warehouse_name'] as String? ?? '',
    driverName: r['driver_name'] as String? ?? '',
    driverPhone: r['driver_phone'] as String? ?? '',
    labourName: r['labour_name'] as String? ?? '',
    daily: n('daily'),
    weekly: n('weekly'),
    biWeekly: n('bi_weekly'),
    monthly: n('monthly'),
    onCall: n('on_call'),
    contractVehicle: r['rented'] == 1,
    shift: (int.tryParse(start.split(':').first) ?? 0) >= 12
        ? RouteShift.evening
        : RouteShift.morning,
  );
}

/// Opens a route as its card on Routes does: today's trip, else tomorrow's,
/// else the route itself. [next7Days] opens the route's next 7 days.
Future<void> openSupervisorRoute(
  BuildContext context,
  OutboundLiveSession session,
  String routeId, {
  bool next7Days = false,
}) async {
  final screen = await _routeScreen(session, routeId, next7Days);
  if (screen == null || !context.mounted) return;
  await Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => screen));
}

Future<Widget?> _routeScreen(
  OutboundLiveSession session,
  String routeId,
  bool next7Days,
) async {
  final q = session.queries;
  final card = (await q.routeCards())
      .where((r) => r['id'] == routeId)
      .firstOrNull;
  if (card == null) return null;
  final active = card['is_active'] == 1;
  if (active && !next7Days) {
    for (final day in [session.clock.today, session.clock.tomorrow]) {
      for (final t in await q.supervisorTripsOfDay(day)) {
        if (t['status'] == 'CANCELLED') continue;
        final tripId = t['id']! as String;
        if ((await q.driverTrip(tripId))?['route_id'] == routeId) {
          return RouteDetailScreen(tripId: tripId);
        }
      }
    }
  }
  return RouteDetailScreen(
    tripState: TripState.planned,
    switchedOff: !active,
    routeKey: routeId,
    liveRouteId: routeId,
    summary: routeSummaryFromCard(card),
    initialPeriod: next7Days
        ? RouteDetailPeriod.next7Days
        : RouteDetailPeriod.today,
  );
}
