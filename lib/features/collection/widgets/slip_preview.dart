import 'package:flutter/material.dart';

import 'package:eerl_app/core/services/thermal_slip_text.dart';
import 'package:eerl_app/core/theme/app_colors.dart';

/// The slip as it prints: the same lines, in a fixed-width font, as wide as
/// the printer's paper (32 letters for 58 mm, 48 for 80 mm). What is seen here
/// is what the printer prints, and what is shared as a picture.
class SlipPreview extends StatelessWidget {
  const SlipPreview({
    super.key,
    required this.lines,
    required this.columns,
    this.allBold = false,
  });

  final List<ThermalSlipLine> lines;
  final int columns;

  /// Every line in bold, as the printer prints it.
  final bool allBold;

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('collection-receipt-content'),
    width: double.infinity,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: AppColors.cool300),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // A fixed-width letter is about 0.6 of its font size wide; a line
              // that still comes out wider is made smaller, never cut off.
              final size = (constraints.maxWidth / (columns * 0.62)).clamp(
                6.0,
                15.0,
              );
              TextStyle styleOf(ThermalSlipLine line, {bool bold = false}) =>
                  TextStyle(
                    fontFamily: 'monospace',
                    fontFamilyFallback: const ['Menlo', 'Courier'],
                    fontSize: line.tall ? size * 1.5 : size,
                    height: 1.25,
                    fontWeight: line.bold || allBold || bold
                        ? FontWeight.w700
                        : FontWeight.w400,
                    color: AppColors.neutral950,
                  );
              // One letter's width in this font: the box lines are placed by it.
              final letter =
                  (TextPainter(
                    text: TextSpan(
                      text: 'MMMMMMMMMM',
                      style: styleOf(const ThermalSlipLine('')),
                    ),
                    textDirection: TextDirection.ltr,
                  )..layout()).width /
                  10;
              return Column(
                children: [
                  for (final line in lines)
                    if (line.cells != null)
                      // A table row: straight borders and each cell's own
                      // text, so letters of any script stay in their box.
                      SizedBox(
                        width: columns * letter,
                        height: size * 1.25 * (line.tall ? 1.5 : 1),
                        child: Stack(
                          key: const Key('collection-slip-line'),
                          children: [
                            for (var i = 0; i < line.text.length; i++)
                              if (line.text[i] == '|')
                                Positioned(
                                  left: i * letter + letter / 2 - 0.5,
                                  top: 0,
                                  bottom: 0,
                                  width: 1,
                                  child: const ColoredBox(
                                    color: AppColors.neutral950,
                                  ),
                                ),
                            for (final cell in line.cells!)
                              Positioned(
                                left: cell.start * letter,
                                width: cell.width * letter,
                                top: 0,
                                bottom: 0,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: switch (cell.align) {
                                    ThermalSlipAlign.left =>
                                      Alignment.centerLeft,
                                    ThermalSlipAlign.right =>
                                      Alignment.centerRight,
                                    ThermalSlipAlign.center => Alignment.center,
                                  },
                                  child: Text(
                                    cell.text,
                                    maxLines: 1,
                                    softWrap: false,
                                    style: styleOf(line, bold: cell.bold),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      )
                    else
                      SizedBox(
                        width: double.infinity,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: line.align == ThermalSlipAlign.center
                              ? Alignment.center
                              : Alignment.centerLeft,
                          child: Text(
                            line.text.trimRight().isEmpty
                                ? ' '
                                : line.text.trimRight(),
                            key: const Key('collection-slip-line'),
                            maxLines: 1,
                            softWrap: false,
                            style: styleOf(line),
                          ),
                        ),
                      ),
                ],
              );
            },
          ),
        ),
      ],
    ),
  );
}
