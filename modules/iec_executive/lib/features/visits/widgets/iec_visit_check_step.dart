import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/features/visits/model/iec_lead.dart';
import 'package:iec_executive/features/visits/model/iec_visit_draft.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_labels.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_outcome_step.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/intl.dart';

/// Step 3: everything entered, before saving.
class IecVisitCheckStep extends StatelessWidget {
  const IecVisitCheckStep({super.key, required this.draft});

  final IecVisitDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final role = draft.role;
    final outcome = draft.outcome!;
    final photo = draft.photo;
    final value = AppTextStyles.regularB7_14.copyWith(
      height: 22 / 14,
      color: AppColors.neutral950,
    );
    Widget text(String text) => Text(text, style: value);

    final rows = <(String, Widget)>[
      (
        l10n.businessLabel,
        text(
          '${draft.business.text.trim()} · '
          '${draft.category?.name ?? iecLeadTypeLabel(l10n, draft.type!)}',
        ),
      ),
      (
        l10n.contactPersonLabel,
        text(
          [
            draft.contact.text.trim(),
            if (role != null) iecRoleLabel(l10n, role),
          ].join(' · '),
        ),
      ),
      (l10n.mobileLabel, text(draft.mobile.text)),
      (l10n.areaLabel, text(l10n.areaFromPinValue(draft.area!))),
      (l10n.addressLabel, text(draft.address.text.trim())),
      (
        l10n.outcomeLabel,
        Text(
          [
            iecOutcomeLabel(l10n, outcome),
            if (outcome == IecVisitOutcome.notInterested)
              iecReasonLabel(l10n, draft.reason!),
          ].join(' · '),
          style: AppTextStyles.semiboldH9_14.copyWith(
            color: outcome == IecVisitOutcome.notInterested
                ? AppColors.red600
                : AppColors.primary500,
          ),
        ),
      ),
      (l10n.notesLabel, text(draft.notes.text.trim())),
      if (draft.needsFollowUpDate)
        (
          l10n.nextFollowUpLabel,
          text(DateFormat('EEE d MMM yyyy', locale).format(draft.followUpOn!)),
        ),
      if (photo != null)
        (
          l10n.photoLabel,
          IecVisitPhoto(photo: photo, width: 143.5, height: 92),
        ),
    ];

    return DashboardCard(
      radius: 12,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.checkAndSave,
            style: AppTextStyles.semiboldH7_18.copyWith(
              color: AppColors.neutral950,
            ),
          ),
          for (final (label, child) in rows) ...[
            const Divider(height: 25, thickness: 1, color: AppColors.cool400),
            Text(
              label,
              style: AppTextStyles.semiboldH9_14.copyWith(
                color: AppColors.neutral950,
              ),
            ),
            const SizedBox(height: 6),
            child,
          ],
        ],
      ),
    );
  }
}
