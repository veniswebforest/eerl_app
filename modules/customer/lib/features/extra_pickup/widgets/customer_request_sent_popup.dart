import 'package:customer/l10n/customer_localization_scope.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_success_popup.dart';
import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/widgets/module_modal.dart';

/// "Request sent", over the form it comes from. Answers true for "See my
/// requests", false or null for "Done". [message] replaces the line that
/// names the Pickup Supervisor.
Future<bool?> showCustomerRequestSentPopup(
  BuildContext context, {
  String? supervisorName,
  String? message,
}) => showModulePopup<bool>(
  context,
  builder: (_) => CustomerLocalizationScope(
    child: Builder(
      builder: (context) {
        final l10n = CustomerLocalizations.of(context);
        final name = supervisorName?.trim() ?? '';
        return DashboardSuccessPopup(
          key: const Key('customer-request-sent-popup'),
          tick: SharedIcons.successTick,
          title: l10n.requestSent,
          message:
              message ??
              (name.isEmpty
                  ? l10n.requestSentBodyNoName
                  : l10n.requestSentBody(name)),
          actions: [
            DashboardButton(
              key: const Key('customer-see-my-requests'),
              label: l10n.seeMyRequests,
              radius: 12,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            DashboardButton(
              key: const Key('customer-request-sent-done'),
              label: l10n.done,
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

/// "Thank you!" after a recommendation, over its form. Answers true for
/// "Recommend another", false or null for "Done".
Future<bool?> showCustomerThankYouPopup(
  BuildContext context, {
  required String businessName,
  String? iecName,
}) => showModulePopup<bool>(
  context,
  builder: (_) => CustomerLocalizationScope(
    child: Builder(
      builder: (context) {
        final l10n = CustomerLocalizations.of(context);
        return DashboardSuccessPopup(
          key: const Key('customer-thank-you-popup'),
          tick: SharedIcons.successTick,
          title: l10n.thankYou,
          // The docs: "{iec.name} from our team will contact them."
          message: (iecName?.trim().isNotEmpty ?? false)
              ? l10n.iecWillContact(iecName!.trim())
              : l10n.teamWillContact(businessName),
          actions: [
            DashboardButton(
              key: const Key('customer-recommend-another'),
              label: l10n.recommendAnother,
              radius: 12,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            DashboardButton(
              key: const Key('customer-thank-you-done'),
              label: l10n.done,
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
