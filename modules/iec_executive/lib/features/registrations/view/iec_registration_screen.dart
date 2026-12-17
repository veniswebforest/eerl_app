import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/features/registrations/model/iec_registration.dart';
import 'package:iec_executive/features/registrations/widgets/iec_delete_draft_popup.dart';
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
    String day(DateTime date) => DateFormat('EEE d MMM', locale).format(date);
    final note = switch (status) {
      IecRegistrationStatus.approved =>
        r.supervisorName == null
            ? null
            : l10n.goesToSupervisor(r.supervisorName!),
      IecRegistrationStatus.draft => l10n.draftOnPhone,
      _ => null,
    };
    // "Sent Thu 22 Oct", as on its card in the list, with a capital.
    final when = switch (status) {
      IecRegistrationStatus.waiting => l10n.sentOnDay(day(r.on)),
      IecRegistrationStatus.approved => l10n.approvedOnDay(day(r.on)),
      IecRegistrationStatus.rejected => l10n.rejectedOnDay(day(r.on)),
      IecRegistrationStatus.draft => l10n.savedOnDay(day(r.on)),
    };
    final type =
        r.categoryName ??
        (r.type == null ? null : iecLeadTypeLabel(l10n, r.type!));
    final person = [
      r.contact,
      if (r.role != null) iecRoleLabel(l10n, r.role!),
    ].where((part) => part.trim().isNotEmpty).join(' · ');
    // Short facts, two to a row; the long ones below over the full width.
    final facts = [
      (l10n.personSection, person),
      (l10n.mobileLabel, r.mobile),
      (l10n.areaLabel, r.area ?? l10n.notChosenYet),
      (l10n.warehouseLabel, r.warehouse ?? l10n.notChosenYet),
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
      (l10n.gstinAndPan, r.documents ?? l10n.notGiven),
      (l10n.agreementShort, r.agreement ?? l10n.none),
    ].where((fact) => fact.$2.trim().isNotEmpty).toList();
    final long = [
      (l10n.scheduleSection, r.schedule ?? l10n.notChosenYet),
      (l10n.paymentSection, r.payment ?? l10n.noPayment),
    ];

    return IecLeadPage(
      key: const Key('iec-registration-screen'),
      title: r.name,
      pinBottom: true,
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
        // 1. Where it stands, with why it was rejected or what comes next.
        AppDetailStatusBanner(
          tone: switch (status) {
            IecRegistrationStatus.waiting => AppDetailTone.pending,
            IecRegistrationStatus.approved => AppDetailTone.done,
            IecRegistrationStatus.rejected => AppDetailTone.rejected,
            IecRegistrationStatus.draft => AppDetailTone.inactive,
          },
          title: switch (status) {
            IecRegistrationStatus.waiting => l10n.waitingForApproval,
            IecRegistrationStatus.approved => l10n.statusApproved,
            IecRegistrationStatus.rejected => l10n.rejected,
            IecRegistrationStatus.draft => l10n.statusDraft,
          },
          subtitle: when.isEmpty
              ? null
              : when[0].toUpperCase() + when.substring(1),
          detailLabel: r.rejectionReason != null ? l10n.whyRejected : null,
          detail: r.rejectionReason ?? note,
        ),
        const SizedBox(height: 12),
        // 2. Its number (or that it has none yet) and what kind it is.
        AppDetailHero(
          icon: Icons.storefront_outlined,
          label: type ?? l10n.businessLabel,
          value: draft ? l10n.draftNotSent : r.number ?? l10n.numberPending,
          chips: [
            if (r.fromLead != null)
              AppDetailChip(
                icon: Icons.person_search_outlined,
                label: l10n.fromYourLead(r.fromLead!),
              ),
          ],
        ),
        const SizedBox(height: 12),
        // 3. What was registered.
        DetailSection(
          title: l10n.whatWasRegistered,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DetailInfoGrid(entries: facts),
              for (final (label, value) in long) ...[
                const Divider(
                  height: 25,
                  thickness: 1,
                  color: AppColors.cool200,
                ),
                _Field(label: label, value: value),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// A long fact over the full width: label over value.
class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: AppTextStyles.mediumSH9_12.copyWith(color: AppColors.neutral500),
      ),
      const SizedBox(height: 3),
      Text(
        value,
        style: AppTextStyles.semiboldH9_14.copyWith(
          color: AppColors.neutral950,
          height: 20 / 14,
        ),
      ),
    ],
  );
}
