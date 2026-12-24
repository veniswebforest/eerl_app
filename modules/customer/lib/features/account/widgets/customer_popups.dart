import 'package:customer/l10n/customer_localization_scope.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_success_popup.dart';
import 'package:eerl_app/features/profile/widgets/profile_assets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pickup_supervisor/core/widgets/module_modal.dart';

/// A success popup with one OK button.
Future<void> showCustomerOkPopup(
  BuildContext context, {
  required Key popupKey,
  required String title,
  required String message,
}) => showModulePopup<void>(
  context,
  builder: (_) => CustomerLocalizationScope(
    child: Builder(
      builder: (context) => DashboardSuccessPopup(
        key: popupKey,
        tick: SharedIcons.successTick,
        title: title,
        message: message,
        actions: [
          DashboardButton(
            key: const Key('customer-popup-ok'),
            label: CustomerLocalizations.of(context).ok,
            radius: 12,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    ),
  ),
);

/// "Log out?": true for Log out.
Future<bool?> showCustomerLogoutPopup(BuildContext context) =>
    showModulePopup<bool>(
      context,
      builder: (_) => CustomerLocalizationScope(
        child: Builder(
          builder: (context) {
            final l10n = CustomerLocalizations.of(context);
            return Padding(
              key: const Key('customer-logout-popup'),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: SvgPicture.asset(
                      ProfileAssets.logoutDialog,
                      width: 58,
                      height: 56,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.logoutQuestion,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.boldH6_20.copyWith(
                      fontSize: 22,
                      height: 1.366,
                      color: AppColors.neutral950,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.logoutMessage,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.mediumSH8_14.copyWith(
                      height: 20 / 14,
                      color: AppColors.neutral600,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: DashboardButton(
                          key: const Key('customer-logout-cancel'),
                          label: l10n.cancel,
                          variant: DashboardButtonVariant.neutral,
                          radius: 12,
                          textStyle: AppTextStyles.semiboldH8_16,
                          onPressed: () => Navigator.of(context).pop(false),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DashboardButton(
                          key: const Key('customer-logout-confirm'),
                          label: l10n.logOut,
                          variant: DashboardButtonVariant.filledDanger,
                          radius: 12,
                          onPressed: () => Navigator.of(context).pop(true),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
