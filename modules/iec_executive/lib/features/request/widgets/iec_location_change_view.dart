import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/features/request/model/iec_request_review.dart';
import 'package:iec_executive/features/request/widgets/iec_request_widgets.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';

/// Sketch map with both pins, its legend, and the new address.
class IecLocationChangeView extends StatelessWidget {
  const IecLocationChangeView({
    super.key,
    required this.change,
    required this.onViewOnMap,
  });

  final IecLocationChange change;
  final VoidCallback onViewOnMap;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MapSketch(change: change),
        const SizedBox(height: 8),
        _Legend(dot: _nowDot, text: l10n.mapLegendNow(change.nowPlace)),
        const SizedBox(height: 8),
        _Legend(
          dot: _askedDot,
          text: l10n.mapLegendAsked(change.askedPlace, change.distanceMeters),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: InkWell(
            key: const Key('iec-view-on-map'),
            onTap: onViewOnMap,
            child: Text(
              l10n.viewOnMap,
              style: AppTextStyles.boldH8_14.copyWith(
                color: AppColors.linkGreen,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        IecRequestField(label: l10n.newAddress, value: change.newAddress),
        const SizedBox(height: 8),
        IecRequestField(
          label: l10n.fromNewPin,
          value: l10n.areaAndSupervisorUnchanged(
            change.areaName,
            change.supervisorName,
          ),
        ),
      ],
    );
  }
}

/// The map legend's dots: where the point is now (grey) and where it is
/// asked to move (red), as the pins on the drawing.
const _nowDot = Color(0xFF8A919C);
const _askedDot = Color(0xFFE5383B);

class _Legend extends StatelessWidget {
  const _Legend({required this.dot, required this.text});

  final Color dot;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SvgPicture.asset(
        SharedIcons.dot,
        width: 10,
        height: 10,
        colorFilter: SharedIcons.tint(dot),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          text,
          style: AppTextStyles.mediumSH9_12.copyWith(color: AppColors.inkSoft),
        ),
      ),
    ],
  );
}

/// The static 307×160 drawing of the design, scaled to the card's width.
class _MapSketch extends StatelessWidget {
  const _MapSketch({required this.change});

  final IecLocationChange change;

  static const _width = 307.0;
  static const _height = 160.0;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    TextStyle label(Color color) => AppTextStyles.mediumSH9_12.copyWith(
      fontSize: 10,
      height: 1.366,
      color: color,
    );
    Widget road(double left, double top, double width, double height) =>
        Positioned(
          left: left,
          top: top,
          width: width,
          height: height,
          child: const ColoredBox(color: AppColors.neutral50),
        );
    // The sketch scales with the width; on a tablet it stops at 1.5 times
    // its phone size so the labels do not grow huge.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _width * 1.5),
        child: AspectRatio(
          aspectRatio: _width / _height,
          child: FittedBox(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: _width,
                height: _height,
                color: AppColors.mapLand,
                child: Stack(
                  children: [
                    road(0, 46, _width, 16),
                    road(222, 0, 12, _height),
                    road(0, 132, _width, 9),
                    Positioned(
                      left: 20,
                      top: 72,
                      width: 130,
                      height: 50,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.mapBuilding,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 30,
                      top: 90,
                      child: Text(
                        change.placeName,
                        style: label(AppColors.mapBuildingText),
                      ),
                    ),
                    Positioned(
                      left: 8,
                      top: 34,
                      child: Text(
                        change.roadName,
                        style: label(AppColors.mapRoadText),
                      ),
                    ),
                    // Dashed line between the pins (Figma insets included).
                    Positioned(
                      left: 112.42,
                      top: 48.52,
                      child: SvgPicture.asset(IecAssets.mapPinPath),
                    ),
                    Positioned(
                      left: 160,
                      top: 74,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.neutral50,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          l10n.metersApart(change.distanceMeters),
                          style: AppTextStyles.semiboldH10_12.copyWith(
                            fontSize: 11,
                            height: 1.366,
                            color: AppColors.inkSoft,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 100,
                      top: 24,
                      child: SvgPicture.asset(
                        IecAssets.mapPinNow,
                        width: 26,
                        height: 26,
                      ),
                    ),
                    Positioned(
                      left: 170,
                      top: 110,
                      child: SvgPicture.asset(
                        IecAssets.mapPinAsked,
                        width: 26,
                        height: 26,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
