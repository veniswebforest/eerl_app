import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/constants/shared_icons.dart';

/// The empty-state drawing every role shares: a worker beside a recycling
/// bin. Three files, placed as in the design (174 × 170).
class AppEmptyIllustration extends StatelessWidget {
  const AppEmptyIllustration({super.key, this.opacity = 1});

  /// A list that is only empty for now draws it faded.
  final double opacity;

  static const _width = 174.0;
  static const _height = 170.0;

  @override
  Widget build(BuildContext context) {
    Widget part(String asset) => SvgPicture.asset(asset, fit: BoxFit.fill);
    return Opacity(
      opacity: opacity,
      child: SizedBox(
        width: _width,
        height: _height,
        child: Stack(
          children: [
            Positioned(
              top: _height * .3501,
              bottom: 0,
              left: _width * .5803,
              right: 0,
              child: part(SharedIcons.emptyBin),
            ),
            Positioned(
              top: 0,
              bottom: 0,
              left: 0,
              right: _width * .457,
              child: part(SharedIcons.emptyWorker),
            ),
            Positioned(
              top: _height * .84,
              bottom: 0,
              left: _width * .4184,
              right: _width * .2506,
              child: part(SharedIcons.emptyShadow),
            ),
          ],
        ),
      ),
    );
  }
}
