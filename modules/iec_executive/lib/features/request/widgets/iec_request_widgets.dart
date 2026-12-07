import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// Grey caption over a value.
class IecRequestField extends StatelessWidget {
  const IecRequestField({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: AppTextStyles.mediumSH9_12.copyWith(
          color: AppColors.captionGrey,
        ),
      ),
      const SizedBox(height: 2),
      Text(
        value,
        style: AppTextStyles.semiboldH9_14.copyWith(
          color: AppColors.neutral950,
        ),
      ),
    ],
  );
}

/// Coloured note under the change: information or a warning.
class IecRequestNote extends StatelessWidget {
  const IecRequestNote({
    super.key,
    required this.text,
    required this.background,
    required this.foreground,
    this.border,
  });

  final String text;
  final Color background;
  final Color foreground;
  final Color? border;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(10),
      border: border == null ? null : Border.all(color: border!),
    ),
    child: Text(
      text,
      style: AppTextStyles.mediumSH9_12.copyWith(color: foreground),
    ),
  );
}
