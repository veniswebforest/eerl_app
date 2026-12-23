import 'package:flutter/material.dart';

import 'package:eerl_app/features/home/widgets/home_styles.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';

class CollectionStepIndicator extends StatelessWidget {
  const CollectionStepIndicator({
    super.key,
    required this.currentStep,
    this.totalSteps = 3,
    this.compact = false,
  });
  final int currentStep;

  /// How many numbered circles to draw.
  final int totalSteps;

  /// Small circles without a shadow, to sit in a header row.
  final bool compact;

  @override
  Widget build(BuildContext context) => Row(
    children: List.generate(totalSteps * 2 - 1, (index) {
      if (index.isOdd) {
        final active = currentStep > (index ~/ 2) + 1;
        return Expanded(
          child: Container(
            height: 2,
            margin: EdgeInsets.symmetric(horizontal: compact ? 6 : 8),
            color: active ? AppColors.primary500 : AppColors.cool400,
          ),
        );
      }
      final step = index ~/ 2 + 1;
      final active = currentStep >= step;
      return Container(
        width: compact ? 28 : 40,
        height: compact ? 28 : 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active && currentStep > step
              ? AppColors.primary50
              : AppColors.neutral50,
          shape: BoxShape.circle,
          border: Border.all(
            color: active ? AppColors.primary500 : AppColors.cool400,
          ),
          boxShadow: compact ? null : [HomeStyles.cardShadow],
        ),
        child: active && currentStep > step && compact
            ? const Icon(
                Icons.check_rounded,
                size: 16,
                color: AppColors.primary500,
              )
            : Text(
                '$step',
                style:
                    (compact
                            ? AppTextStyles.semiboldH9_14
                            : AppTextStyles.semiboldH7_18)
                        .copyWith(
                          color: active
                              ? AppColors.primary500
                              : AppColors.neutral300,
                        ),
              ),
      );
    }),
  );
}
