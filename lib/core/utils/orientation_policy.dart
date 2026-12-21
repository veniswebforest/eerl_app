import 'package:flutter/services.dart';

/// Which way the screen may turn: portrait only, on every phone and tablet
/// (iPhone, iPad, Android phone, Android tablet).
///
/// The system has its own say on tablets, so the native files say the same:
/// `ios/Runner/Info.plist` (iPad orientations with `UIRequiresFullScreen`) and
/// `AndroidManifest.xml` (`PROPERTY_COMPAT_ALLOW_RESTRICTED_RESIZABILITY`,
/// without it Android 16 ignores the lock on a tablet).
abstract final class OrientationPolicy {
  static const orientations = [
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ];

  /// Called once at startup.
  static Future<void> apply() =>
      SystemChrome.setPreferredOrientations(orientations);
}
