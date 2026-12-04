import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';

/// Stands in for a tab until its Figma screen is built. The Profile tab also
/// offers logout, so the role is never left without a way out.
class IecPlaceholderScreen extends StatelessWidget {
  const IecPlaceholderScreen({super.key, required this.title, this.onLogout});

  final String title;
  final Future<void> Function(BuildContext context)? onLogout;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 335),
            child: Column(
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.semiboldH7_18.copyWith(
                    color: AppColors.neutral950,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.comingSoon,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.mediumSH8_14.copyWith(
                    color: AppColors.neutral700,
                  ),
                ),
                if (onLogout != null) ...[
                  const SizedBox(height: 24),
                  DashboardButton(
                    key: const Key('iec-logout-button'),
                    label: l10n.logout,
                    variant: DashboardButtonVariant.outlined,
                    onPressed: () => onLogout!(context),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
