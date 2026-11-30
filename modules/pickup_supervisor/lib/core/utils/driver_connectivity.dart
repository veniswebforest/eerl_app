import 'dart:async';

import 'package:eerl_app/core/network/internet_connectivity_service.dart';
import 'package:flutter/foundation.dart';

/// Whether the phone has a network, for the "You're Online / Offline" card.
class DriverConnectivity {
  const DriverConnectivity._();

  /// Replaced in widget tests (there is no connectivity plugin there).
  @visibleForTesting
  static Future<bool> Function() isOnline =
      InternetConnectivityService.instance.hasInternetAccess;

  /// Fires when the network changes; replaced in widget tests.
  @visibleForTesting
  static Stream<void> Function() changes = () =>
      InternetConnectivityService.instance.connectivityChanges;

  static Future<bool> check() async {
    try {
      return await isOnline();
    } catch (_) {
      return false;
    }
  }

  /// Listens to network changes; errors (no plugin) are ignored.
  static StreamSubscription<void>? listen(void Function() onChange) {
    try {
      return changes().listen((_) => onChange(), onError: (_) {});
    } catch (_) {
      return null;
    }
  }
}
