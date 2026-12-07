import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_success_popup.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';
import 'package:pickup_supervisor/core/widgets/module_modal.dart';

/// IEC-M01 "Request sent", over the filled form. Answers true for "See my
/// requests", false or null for "Back to home".
Future<bool?> showIecRequestSentPopup(
  BuildContext context, {
  required String message,
}) => showModulePopup<bool>(
  context,
  builder: (_) => IecLocalizationScope(
    child: Builder(
      builder: (context) {
        final l10n = IecLocalizations.of(context);
        return DashboardSuccessPopup(
          key: const Key('iec-request-sent-popup'),
          tick: IecAssets.successTick,
          title: l10n.requestSentTitle,
          message: message,
          actions: [
            DashboardButton(
              key: const Key('iec-see-my-requests'),
              label: l10n.seeMyRequests,
              radius: 12,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            DashboardButton(
              key: const Key('iec-back-to-home'),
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
