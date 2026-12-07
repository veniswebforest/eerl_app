import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';

const _package = 'pickup_supervisor';

/// "Nothing here" on a list screen (Figma PS-M01 … · Empty): an
/// illustration, a bold title and a line under it, centred in the space
/// below the screen's header and filters (152 px from the top of the page).
class ModuleEmptyState extends StatelessWidget {
  const ModuleEmptyState({
    super.key,
    required this.illustration,
    required this.title,
    required this.message,
    this.aboveHeight = 152,
    this.expand = false,
    this.topGap,
  });

  /// Fills its parent (an Expanded list area) and centres there.
  final bool expand;

  /// Sits this far below what is above it instead of being centred (a
  /// section inside a longer page, e.g. Cash & Payments' activity tabs).
  final double? topGap;

  final Widget illustration;
  final String title;
  final String message;

  /// The page above this block (header, filters), to centre in the rest.
  final double aboveHeight;

  Widget _block() => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 335),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        illustration,
        const SizedBox(height: 32),
        Text(
          title,
          textAlign: TextAlign.center,
          style: DriverTextStyles.bold24.copyWith(
            color: DriverColors.neutral950,
            height: 28 / 24,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          message,
          textAlign: TextAlign.center,
          style: DriverTextStyles.medium14.copyWith(
            color: DriverColors.neutral700,
            height: 18 / 14,
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (topGap != null) {
      return Padding(
        padding: EdgeInsets.only(top: topGap!),
        child: Center(child: _block()),
      );
    }
    if (expand) {
      return LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(child: _block()),
          ),
        ),
      );
    }
    final media = MediaQuery.of(context);
    final room =
        media.size.height -
        media.padding.top -
        media.padding.bottom -
        aboveHeight;
    return SizedBox(
      width: double.infinity,
      height: math.max(room, 360),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 335),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              illustration,
              const SizedBox(height: 32),
              Text(
                title,
                textAlign: TextAlign.center,
                style: DriverTextStyles.bold24.copyWith(
                  color: DriverColors.neutral950,
                  height: 28 / 24,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: DriverTextStyles.medium14.copyWith(
                  color: DriverColors.neutral700,
                  height: 18 / 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One SVG piece of an illustration at its Figma offset and size.
Widget _piece(String asset, double left, double top, double w, double h) =>
    Positioned(
      left: left,
      top: top,
      width: w,
      height: h,
      child: SvgPicture.asset(asset, package: _package, width: w, height: h),
    );

/// Approval requests · Empty: a folder with a tick bubble and a plant
/// (Figma 7692:2197, 168.5 × 189.6).
class ApprovalsEmptyIllustration extends StatelessWidget {
  const ApprovalsEmptyIllustration({super.key});

  static const _root = 'assets/images/supervisor/approvals';

  @override
  Widget build(BuildContext context) => SizedBox(
    key: const Key('approvals-empty-illustration'),
    width: 168.49,
    height: 189.57,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        _piece(
          'assets/images/route_actions/no_trips/window.svg',
          0,
          46.17,
          114.254,
          75.289,
        ),
        _piece(
          'assets/images/route_actions/no_trips/window_bar.svg',
          0,
          46.17,
          114.254,
          9.246,
        ),
        // Box 15.651 × 3.302 at (93.65, 3.12) in the folder, with Figma's
        // negative insets (−6.2% / −1.31%) included.
        _piece(
          'assets/images/route_actions/no_trips/dots.svg',
          93.445,
          49.085,
          16.06,
          3.712,
        ),
        _piece(
          'assets/images/route_actions/no_trips/folder.svg',
          27.41,
          65.56,
          57.006,
          42.25,
        ),
        // Box 46.479 × 70.226; its insets (−0.29% top, −0.37% right).
        _piece('$_root/empty_plant.svg', 121.84, 119.136, 46.65, 70.431),
        _piece('$_root/empty_bubble.svg', 114.17, 0, 38.814, 35.575),
        _piece('$_root/empty_check.svg', 127.98, 9.23, 14.661, 14.661),
      ],
    ),
  );
}

/// My requests · Empty: the notification phone (Figma 7692:2364, the same
/// pieces as the profile's Notifications empty state), 181.1 × 217.5.
class RequestsEmptyIllustration extends StatelessWidget {
  const RequestsEmptyIllustration({super.key});

  static const _root = 'assets/images/supervisor/profile';

  @override
  Widget build(BuildContext context) => SizedBox(
    key: const Key('requests-empty-illustration'),
    width: 181.061,
    height: 217.466,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        _piece('$_root/notifications_background.svg', 3.2, 0, 177.861, 217.466),
        _piece(
          '$_root/notifications_device.svg',
          31.05,
          30.67,
          108.744,
          180.041,
        ),
        _piece('$_root/notifications_bell.svg', 0, 73.79, 114.406, 100.068),
      ],
    ),
  );
}

/// Stops to look at · Empty: the recycling truck at 40% (Figma 7692:2548,
/// 285 × 127; the same picture as Unassigned's empty state).
class TruckEmptyIllustration extends StatelessWidget {
  const TruckEmptyIllustration({super.key});

  @override
  Widget build(BuildContext context) => Opacity(
    key: const Key('truck-empty-illustration'),
    opacity: .4,
    child: Image.asset(
      'assets/images/supervisor/sources/empty_truck.png',
      package: _package,
      width: 285,
      height: 127,
    ),
  );
}

/// My pickup points / Pickup points to pay · Empty: a green street map with
/// a pin (Figma 7692:3008, 243 × 147). The blocks and roads are drawn
/// turned −90°, the dashed route 90.97°, all clipped to the frame.
class MapEmptyIllustration extends StatelessWidget {
  const MapEmptyIllustration({super.key});

  static const _root = 'assets/images/supervisor/pickup_points';

  /// [asset] (w × h as drawn) turned by [degrees] about the centre
  /// ([cx], [cy]) of its Figma box.
  static Widget _turned(
    String asset,
    double cx,
    double cy,
    double w,
    double h,
    double degrees, {
    double opacity = 1,
  }) => Positioned(
    left: cx - w / 2,
    top: cy - h / 2,
    width: w,
    height: h,
    child: Transform.rotate(
      angle: degrees * math.pi / 180,
      child: Opacity(
        opacity: opacity,
        child: SvgPicture.asset(asset, package: _package, width: w, height: h),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => SizedBox(
    key: const Key('map-empty-illustration'),
    width: 243,
    height: 147,
    child: ClipRect(
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          _piece('$_root/empty_map_base.svg', .389, .262, 242.247, 146.74),
          // Box 243 × 146.43; the 146.43 × 243 blocks turned −90°, at 60%.
          _turned(
            '$_root/empty_map_blocks.svg',
            121.5,
            73.215,
            146.431,
            243,
            -90,
            opacity: .6,
          ),
          // Box 389.34 × 377.66 at (−78.08, −115.6); turned −90°, at 60%.
          _turned(
            '$_root/empty_map_roads.svg',
            116.59,
            73.23,
            377.658,
            389.345,
            -90,
            opacity: .6,
          ),
          // Box 170.22 × 101.96 at (29.01, 23.14); turned 90.97°.
          _turned(
            '$_root/empty_map_route.svg',
            114.12,
            74.12,
            99.136,
            168.565,
            90.97,
          ),
          _piece('$_root/empty_map_pin.svg', 182.96, 14.58, 40.573, 52.492),
        ],
      ),
    ),
  );
}
