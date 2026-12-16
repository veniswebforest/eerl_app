import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/features/registrations/model/iec_registration.dart';
import 'package:iec_executive/features/registrations/widgets/iec_delete_draft_popup.dart';
import 'package:iec_executive/features/registrations/widgets/iec_registration_status_chip.dart';
import 'package:iec_executive/features/visits/widgets/iec_lead_page.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_labels.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/intl.dart';

/// What was pressed on a registration.
enum IecRegistrationAction { edit, delete, openSource }

/// IEC-M03 Registration, in its four states.
class IecRegistrationScreen extends StatelessWidget {
  const IecRegistrationScreen({super.key, required this.registration});

  final IecRegistration registration;

  Future<void> _delete(BuildContext context) async {
    final yes = await showIecDeleteDraftPopup(context, registration.name);
    if (yes == true && context.mounted) {
      Navigator.of(context).pop(IecRegistrationAction.delete);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final r = registration;
    final status = r.status;
    final draft = status == IecRegistrationStatus.draft;
    final regular = AppTextStyles.regularB7_14.copyWith(
      height: 22 / 14,
      color: AppColors.neutral950,
    );
    final strong = AppTextStyles.semiboldH9_14.copyWith(
      color: AppColors.neutral950,
    );
    final heading = AppTextStyles.semiboldH7_18.copyWith(
      color: AppColors.neutral950,
    );
    final note = switch (status) {
      IecRegistrationStatus.approved =>
        r.supervisorName == null
            ? null
            : l10n.goesToSupervisor(r.supervisorName!),
      IecRegistrationStatus.draft => l10n.draftOnPhone,
      _ => null,
    };
    final rows = [
      (
        l10n.businessLabel,
        [
          r.name,
          if (r.categoryName != null)
            r.categoryName!
          else if (r.type != null)
            iecLeadTypeLabel(l10n, r.type!),
        ].join(' · '),
      ),
      (
        l10n.personSection,
        [
          r.contact,
          if (r.role != null) iecRoleLabel(l10n, r.role!),
          r.mobile,
        ].where((part) => part.isNotEmpty).join(' · '),
      ),
      (
        l10n.areaAndWarehouse,
        '${r.area ?? l10n.notChosenYet} · ${r.warehouse ?? l10n.notChosenYet}',
      ),
      (l10n.scheduleSection, r.schedule ?? l10n.notChosenYet),
      (
        l10n.materialSection,
        // A server record names the mode in English.
        (r.id == null
                ? r.material
                : r.material
                      ?.replaceFirst('Sorted', l10n.sorted)
                      .replaceFirst('Mixed', l10n.mixed)) ??
            l10n.notChosenYet,
      ),
      (l10n.paymentSection, r.payment ?? l10n.noPayment),
      (l10n.gstinAndPan, r.documents ?? l10n.notGiven),
      (l10n.agreementShort, r.agreement ?? l10n.none),
    ];

    return IecLeadPage(
      key: const Key('iec-registration-screen'),
      title: r.name,
      bottom: [
        switch (status) {
          IecRegistrationStatus.approved => DashboardButton(
            key: const Key('iec-open-source'),
            label: l10n.openTheSource,
            radius: 12,
            onPressed: () =>
                Navigator.of(context).pop(IecRegistrationAction.openSource),
          ),
          IecRegistrationStatus.draft => Row(
            children: [
              Expanded(
                child: DashboardButton(
                  key: const Key('iec-delete-draft'),
                  label: l10n.delete,
                  variant: DashboardButtonVariant.outlinedDanger,
                  radius: 12,
                  onPressed: () => _delete(context),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DashboardButton(
                  key: const Key('iec-edit-registration'),
                  label: l10n.continueDraft,
                  radius: 12,
                  onPressed: () =>
                      Navigator.of(context).pop(IecRegistrationAction.edit),
                ),
              ),
            ],
          ),
          _ => DashboardButton(
            key: const Key('iec-edit-registration'),
            label: status == IecRegistrationStatus.rejected
                ? l10n.editAndResubmit
                : l10n.edit,
            variant: status == IecRegistrationStatus.rejected
                ? DashboardButtonVariant.filled
                : DashboardButtonVariant.outlined,
            radius: 12,
            onPressed: () =>
                Navigator.of(context).pop(IecRegistrationAction.edit),
          ),
        },
      ],
      children: [
        DashboardCard(
          radius: 12,
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: SvgPicture.asset(IecAssets.leadRoute),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  draft ? l10n.draftNotSent : r.number ?? l10n.numberPending,
                  style: AppTextStyles.semiboldH8_16.copyWith(
                    color: AppColors.neutral900,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (r.rejectionReason != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.rejectedLight.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.red400),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.whyRejected, style: heading),
                const Divider(height: 25, color: AppColors.red400),
                Text(r.rejectionReason!, style: strong),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        DashboardCard(
          radius: 12,
          // Waiting amber, approved green, rejected red, draft grey.
          accent: iecRegistrationStatusColor(status),
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.whatWasRegistered, style: heading),
              if (r.fromLead != null) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.fromYourLead(r.fromLead!),
                  style: strong.copyWith(color: AppColors.primary500),
                ),
              ],
              const SizedBox(height: 12),
              Text(l10n.statusLabel, style: strong),
              const SizedBox(height: 6),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: IecRegistrationStatusChip(
                  status: status,
                  suffix: DateFormat('EEE d MMM', locale).format(r.on),
                ),
              ),
              if (note != null) ...[
                const SizedBox(height: 8),
                Text(
                  note,
                  style: AppTextStyles.mediumSH9_12.copyWith(
                    color: AppColors.neutral600,
                  ),
                ),
              ],
              for (final (label, value) in rows) ...[
                const Divider(height: 17, color: AppColors.cool400),
                Text(label, style: strong),
                const SizedBox(height: 6),
                Text(value, style: regular),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
