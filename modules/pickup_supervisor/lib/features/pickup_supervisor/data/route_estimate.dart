import 'dart:convert';

import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/driver/data/driver_live_data.dart';
import 'package:pickup_supervisor/features/driver/service/driver_stop_location.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

/// One stop of a route estimate: when the trip gets there and what is wrong.
class RouteStopEstimate {
  const RouteStopEstimate({
    required this.sourceId,
    required this.arrival,
    this.clashWindow,
    this.extraKm,
    this.extraMinutes,
  });

  final String sourceId;

  /// Minutes after midnight; null: no pin, no estimate.
  final int? arrival;

  /// The day's last pickup window ("8–10 am") when the trip gets there after
  /// every one of them.
  final String? clashWindow;

  /// Set when going via this stop adds more than the allowed detour.
  final double? extraKm;
  final int? extraMinutes;

  bool get late => clashWindow != null;
  bool get offRoute => extraKm != null;

  /// "About 1:30 pm", to 5 minutes.
  String? arrivalLabel(DriverLocalizations l10n) =>
      arrival == null ? null : l10n.psAboutTime(_clock(arrival!));

  /// The warnings in words, as the route's card says them.
  List<String> warnings(DriverLocalizations l10n, String routeName) => [
    if (clashWindow != null && arrival != null)
      l10n.psTimeClash(routeName, _clock(arrival!), clashWindow!),
    if (extraKm != null)
      l10n.psOffRoute(extraKm!.toStringAsFixed(1), '${extraMinutes ?? 0}'),
  ];

  static String _clock(int minutes) {
    final rounded = ((minutes / 5).round() * 5) % (24 * 60);
    return formatClock(
      '${(rounded ~/ 60).toString().padLeft(2, '0')}:'
      '${(rounded % 60).toString().padLeft(2, '0')}',
    );
  }
}

/// The straight-line estimate of a route (outbound doc, Route estimates):
/// from the warehouse's pin at the shift's start, at a fixed speed, waiting
/// for each stop's next pickup window.
abstract final class RouteEstimate {
  /// Every stop of [routeId] in order; [addSourceId] is put last, as saving
  /// it on the route does. Empty when the warehouse has no pin.
  static Future<List<RouteStopEstimate>> load(
    OutboundLiveSession session,
    String routeId, {
    String? addSourceId,
  }) async {
    final q = session.queries;
    final start = await q.routeEstimateStart(routeId);
    final startLat = (start?['lat'] as num?)?.toDouble();
    final startLng = (start?['lng'] as num?)?.toDouble();
    if (startLat == null || startLng == null) return const [];

    final settings = {
      for (final row in await q.routeEstimateSettings())
        '${row['key']}': double.tryParse('${row['value']}'),
    };
    final stops = [
      for (final row in await q.routeEstimateStops(routeId))
        if (row['id'] != addSourceId)
          _Stop(
            '${row['id']}',
            (row['lat'] as num?)?.toDouble(),
            (row['lng'] as num?)?.toDouble(),
            _windows(row['slots']),
          ),
    ];
    if (addSourceId != null) {
      final point = await q.pickupPointDetail(addSourceId);
      final schedule = await q.scheduleInForce(addSourceId);
      stops.add(
        _Stop(
          addSourceId,
          (point?['lat'] as num?)?.toDouble(),
          (point?['lng'] as num?)?.toDouble(),
          _windows(schedule?['slots']),
        ),
      );
    }
    return _run(
      startLat: startLat,
      startLng: startLng,
      startMinute: _minutes('${start?['start_time'] ?? ''}') ?? 0,
      stops: stops,
      speedKmh: _positive(settings['outbound_speed_kmh'], 20),
      minutesPerStop: settings['outbound_minutes_per_stop'] ?? 10,
      offRouteKm: settings['outbound_off_route_km'] ?? 2,
    );
  }

  static double _positive(double? value, double fallback) =>
      value != null && value > 0 ? value : fallback;

  static List<RouteStopEstimate> _run({
    required double startLat,
    required double startLng,
    required int startMinute,
    required List<_Stop> stops,
    required double speedKmh,
    required double minutesPerStop,
    required double offRouteKm,
  }) {
    double km(double lat1, double lng1, double lat2, double lng2) =>
        DriverStopLocation.metresBetween(lat1, lng1, lat2, lng2) / 1000;

    final pinned = [
      for (final s in stops)
        if (s.lat != null && s.lng != null) s,
    ];
    final results = <String, RouteStopEstimate>{};
    var lat = startLat;
    var lng = startLng;
    var clock = startMinute.toDouble();
    for (final (i, stop) in pinned.indexed) {
      final there = km(lat, lng, stop.lat!, stop.lng!);
      final arrival = clock + there / speedKmh * 60;

      // The next window still open on arrival; none left is a time clash.
      final open = stop.windows.where((w) => arrival <= w.$2).firstOrNull;
      final clash = stop.windows.isNotEmpty && open == null;

      final next = i + 1 < pinned.length ? pinned[i + 1] : null;
      final nextLat = next?.lat ?? startLat;
      final nextLng = next?.lng ?? startLng;
      final extra =
          there +
          km(stop.lat!, stop.lng!, nextLat, nextLng) -
          km(lat, lng, nextLat, nextLng);
      final off = extra > offRouteKm;

      results[stop.id] = RouteStopEstimate(
        sourceId: stop.id,
        arrival: arrival.round(),
        clashWindow: clash ? stop.windows.last.$3 : null,
        extraKm: off ? extra : null,
        extraMinutes: off ? (extra / speedKmh * 60).round() : null,
      );
      final begins = open != null && arrival < open.$1
          ? open.$1.toDouble()
          : arrival;
      clock = begins + minutesPerStop;
      lat = stop.lat!;
      lng = stop.lng!;
    }
    return [
      for (final s in stops)
        results[s.id] ?? RouteStopEstimate(sourceId: s.id, arrival: null),
    ];
  }

  /// `[{start,end}]` in time order, each with its label ("8–10 am").
  static List<(int, int, String)> _windows(Object? json) {
    Object? decoded;
    try {
      decoded = json is String && json.isNotEmpty ? jsonDecode(json) : null;
    } on FormatException {
      decoded = null;
    }
    if (decoded is! List) return const [];
    return [
      for (final slot in decoded)
        if (slot is Map)
          if ((_minutes('${slot['start']}'), _minutes('${slot['end']}')) case (
            final int start,
            final int end,
          ))
            (
              start,
              end,
              formatShiftRange('${slot['start']}', '${slot['end']}'),
            ),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
  }

  static int? _minutes(String hhmm) {
    final parts = hhmm.split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    return h == null || m == null ? null : h * 60 + m;
  }
}

class _Stop {
  const _Stop(this.id, this.lat, this.lng, this.windows);

  final String id;
  final double? lat;
  final double? lng;
  final List<(int, int, String)> windows;
}
