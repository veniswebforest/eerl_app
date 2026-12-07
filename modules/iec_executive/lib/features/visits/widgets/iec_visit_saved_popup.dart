import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_success_popup.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';
import 'package:pickup_supervisor/core/widgets/module_modal.dart';

/// IEC-M02 "Visit saved", over step 3. Answers true for "See my visits",
/// false or null for "Back to home".
Future<bool?> showIecVisitSavedPopup(
  BuildContext context, {
  required String message,
}) => showModulePopup<bool>(
  context,
  builder: (_) => IecLocalizationScope(
    child: Builder(
      builder: (context) {
        final l10n = IecLocalizations.of(context);
        return DashboardSuccessPopup(
          key: const Key('iec-visit-saved-popup'),
          tick: IecAssets.successTick,
          title: l10n.visitSavedTitle,
          message: message,
          actions: [
            DashboardButton(
              key: const Key('iec-see-my-visits'),
              label: l10n.seeMyVisits,
              radius: 12,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            DashboardButton(
              key: const Key('iec-visit-back-home'),
              label: l10n.backToHome,
              variant: DashboardButtonVariant.neutral,
              radius: 12,
              textStyle: AppTextStyles.semiboldH8_16,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        );
      },
    ),
  ),
);
