import 'package:eerl_app/shared/widgets/app_top_notification.dart';
import 'package:pickup_supervisor/core/widgets/module_toast.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens a map point in the Google Maps app, on Android and iOS.
///
/// - iOS: the Google Maps app (`comgooglemaps://`) when it is installed;
///   otherwise the Google Maps link, which opens the app or the browser.
/// - Android: the Google Maps link, which Android hands to the Google Maps
///   app; `geo:` as a last resort lets any maps app open it.
class MapLauncher {
  const MapLauncher._();

  /// Replaced in widget tests to see what would open.
  @visibleForTesting
  static Future<bool> Function(Uri uri) launcher = _launch;

  /// Replaced in widget tests to pick the platform.
  @visibleForTesting
  static TargetPlatform Function() platform = () => defaultTargetPlatform;

  static Future<bool> _launch(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);

  /// The links to try, best first.
  static List<Uri> uris(double lat, double lng, {String? label}) {
    final point = '$lat,$lng';
    final web = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': point,
    });
    final geo = Uri.parse(
      'geo:$point?q=$point'
      '${label == null || label.trim().isEmpty ? '' : '(${Uri.encodeComponent(label.trim())})'}',
    );
    if (platform() == TargetPlatform.iOS) {
      return [
        Uri.parse('comgooglemaps://?q=$point&center=$point&zoom=16'),
        web,
      ];
    }
    return [web, geo];
  }

  /// Opens [lat], [lng] in Google Maps. Shows a short message when there is
  /// no map point or no app could open it.
  static Future<bool> open(
    BuildContext context, {
    required double? lat,
    required double? lng,
    String? label,
  }) async {
    final overlay = AppTopNotification.overlayOf(context);
    final l10n = Localizations.of<DriverLocalizations>(
      context,
      DriverLocalizations,
    );
    if (lat == null || lng == null) {
      ModuleToast.showOn(
        overlay,
        kind: ModuleToastKind.error,
        title: l10n?.toastCannotOpenMap ?? 'Cannot Open Map',
        message: l10n?.liveNoMapLocation ?? 'No map location for this place',
      );
      return false;
    }
    for (final uri in uris(lat, lng, label: label)) {
      try {
        if (await launcher(uri)) return true;
      } catch (_) {
        // Try the next link.
      }
    }
    ModuleToast.showOn(
      overlay,
      kind: ModuleToastKind.error,
      title: l10n?.toastCannotOpenMap ?? 'Cannot Open Map',
      message: l10n?.liveCannotOpenMaps ?? 'Could not open Google Maps',
    );
    return false;
  }
}
