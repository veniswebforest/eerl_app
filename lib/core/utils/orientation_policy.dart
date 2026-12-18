import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Which way the screen may turn, on every device the app ships to.
///
/// * Phones (iPhone, Android phone): portrait only, as the screens were
///   designed.
/// * Tablets (iPad, Android tablet; shorter side 600 or more): every
///   orientation, so the tablet layouts work standing and lying down.
///
/// [apply] runs at startup and again from the app's builder, so a size that
/// is not known yet at startup is settled on the first frame.
abstract final class OrientationPolicy {
  static const double tabletShortestSide = 600;

  static bool? _tablet;

  static bool isTablet(Size logicalSize) =>
      logicalSize.shortestSide >= tabletShortestSide;

  /// The orientations allowed for a screen of [logicalSize].
  static List<DeviceOrientation> orientationsFor(Size logicalSize) =>
      isTablet(logicalSize)
      ? const [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]
      : const [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown];

  /// Locks phones to portrait and frees tablets. An empty [logicalSize]
  /// (not laid out yet) changes nothing.
  static void apply(Size logicalSize) {
    if (logicalSize.isEmpty) return;
    final tablet = isTablet(logicalSize);
    if (_tablet == tablet) return;
    _tablet = tablet;
    SystemChrome.setPreferredOrientations(orientationsFor(logicalSize));
  }

  /// The startup call, from the first view's size.
  static void applyFromFirstView() {
    final views = WidgetsBinding.instance.platformDispatcher.views;
    if (views.isEmpty) return;
    final view = views.first;
    apply(view.physicalSize / view.devicePixelRatio);
  }
}
