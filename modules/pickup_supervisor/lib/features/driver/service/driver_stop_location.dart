import 'dart:math' as math;

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/location/device_location_service.dart';
import 'package:flutter/foundation.dart';

/// Where the phone is when a stop is recorded, against the pickup point
/// (outbound doc, Driver screens: "GPS location · 18 m from the pickup
/// point", "Location not matched" when picked by hand).
class DriverStopFix {
  const DriverStopFix({this.lat, this.lng, this.distanceM, this.matched});

  /// The phone's position; null when location is off or not allowed.
  final double? lat;
  final double? lng;

  /// Metres from the pickup point; null when either point is missing.
  final double? distanceM;

  /// Within `outbound_gps_radius_m` of the pickup point. Null when it can't
  /// be told (no fix, or the pickup point has no map point).
  final bool? matched;

  /// Saved as "picked by hand": the phone was not at the pickup point.
  bool get pickedByHand => matched == false;
}

class DriverStopLocation {
  const DriverStopLocation._();

  /// The radius when the server has not sent `outbound_gps_radius_m`.
  static const defaultRadiusM = 100.0;

  /// Replaced in widget tests (there is no GPS there).
  @visibleForTesting
  static Future<({double lat, double lng})?> Function() position = _device;

  static Future<({double lat, double lng})?> _device() async {
    final fix = await DeviceLocationService.instance.bestAvailableCoordinates(
      requestPermission: true,
    );
    return fix == null ? null : (lat: fix.latitude, lng: fix.longitude);
  }

  /// The phone's fix against the stop's map point ([stopLat], [stopLng]).
  static Future<DriverStopFix> check({
    required double? stopLat,
    required double? stopLng,
  }) async {
    ({double lat, double lng})? here;
    try {
      here = await position();
    } catch (_) {
      here = null;
    }
    if (here == null) return const DriverStopFix();
    if (stopLat == null || stopLng == null) {
      return DriverStopFix(lat: here.lat, lng: here.lng);
    }
    final radius = await _radius();
    final distance = metresBetween(here.lat, here.lng, stopLat, stopLng);
    return DriverStopFix(
      lat: here.lat,
      lng: here.lng,
      distanceM: distance,
      matched: distance <= radius,
    );
  }

  static Future<double> _radius() async {
    final value = double.tryParse(
      '${await AppDatabase.instance.getSyncMeta('outbound_gps_radius_m')}',
    );
    return value != null && value > 0 ? value : defaultRadiusM;
  }

  /// Great-circle distance in metres (haversine).
  static double metresBetween(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const earth = 6371000.0;
    double rad(double deg) => deg * math.pi / 180;
    final dLat = rad(lat2 - lat1);
    final dLng = rad(lng2 - lng1);
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(lat1)) *
            math.cos(rad(lat2)) *
            math.pow(math.sin(dLng / 2), 2);
    return 2 * earth * math.asin(math.sqrt(a.toDouble()));
  }
}
