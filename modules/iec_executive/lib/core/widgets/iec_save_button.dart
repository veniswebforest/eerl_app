import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:flutter/material.dart';

/// Stands in for a form's main button: [button] as it is, or a spinner of
/// the same height while the form is being saved.
class IecSaveButton extends StatelessWidget {
  const IecSaveButton({super.key, required this.saving, required this.button});

  final bool saving;
  final DashboardButton button;

  @override
  Widget build(BuildContext context) => saving
      ? const SizedBox(
          key: Key('iec-saving'),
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
        )
      : button;
}
