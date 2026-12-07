import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';
import 'package:pickup_supervisor/core/widgets/module_modal.dart';

/// IEC-M03 "Delete this draft?". Answers true for Delete.
Future<bool?> showIecDeleteDraftPopup(BuildContext context, String name) =>
    showModulePopup<bool>(
      context,
      builder: (_) => IecLocalizationScope(
        child: Builder(
          builder: (context) {
            final l10n = IecLocalizations.of(context);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Column(
                key: const Key('iec-delete-draft-popup'),
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.deleteDraftTitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.boldH6_20.copyWith(
                      fontSize: 22,
                      color: AppColors.neutral950,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.deleteDraftMessage(name),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.mediumSH8_14.copyWith(
                      height: 20 / 14,
                      color: AppColors.neutral600,
                    ),
                  ),
                  const SizedBox(height: 20),
                  DashboardButton(
                    key: const Key('iec-confirm-delete'),
                    label: l10n.delete,
                    variant: DashboardButtonVariant.filledDanger,
                    radius: 12,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                  const SizedBox(height: 10),
                  DashboardButton(
                    key: const Key('iec-keep-draft'),
                    label: l10n.keepIt,
                    variant: DashboardButtonVariant.neutral,
                    radius: 12,
                    textStyle: AppTextStyles.semiboldH8_16,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
