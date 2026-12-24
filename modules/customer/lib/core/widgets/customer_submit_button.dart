import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:flutter/material.dart';

/// The one main button pinned under a Customer form: solid grey with white
/// words until the form is filled, green then, a spinner while saving.
class CustomerSubmitButton extends StatelessWidget {
  const CustomerSubmitButton({
    super.key,
    required this.buttonKey,
    required this.label,
    required this.enabled,
    required this.saving,
    required this.onPressed,
  });

  /// On the button itself, so a test can tap it and see whether it is live.
  final Key buttonKey;
  final String label;
  final bool enabled;
  final bool saving;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (saving) {
      return const SizedBox(
        height: 52,
        child: Center(
          child: SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppColors.primary500,
            ),
          ),
        ),
      );
    }
    if (enabled) {
      return DashboardButton(
        key: buttonKey,
        label: label,
        radius: 12,
        onPressed: onPressed,
      );
    }
    return Semantics(
      button: true,
      enabled: false,
      child: Container(
        key: buttonKey,
        constraints: const BoxConstraints(minHeight: 52),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.neutral400,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTextStyles.boldH7_16.copyWith(color: AppColors.neutral50),
        ),
      ),
    );
  }
}
