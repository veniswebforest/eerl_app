import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// Heading above a Home section.
class IecSectionTitle extends StatelessWidget {
  const IecSectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: AppTextStyles.semiboldH7_18.copyWith(color: AppColors.neutral950),
  );
}
