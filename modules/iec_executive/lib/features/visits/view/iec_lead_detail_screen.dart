import 'package:eerl_app/core/utils/phone_dialer.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_image_preview_dialog.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/core/iec_coming_soon.dart';
import 'package:iec_executive/core/iec_navigation.dart';
import 'package:iec_executive/features/visits/model/iec_lead.dart';
import 'package:iec_executive/features/visits/model/iec_lead_change.dart';
import 'package:iec_executive/features/visits/view/iec_update_follow_up_screen.dart';
import 'package:iec_executive/features/visits/widgets/iec_follow_up_dialog.dart';
import 'package:iec_executive/features/visits/widgets/iec_lead_page.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_labels.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_outcome_step.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/intl.dart';
import 'package:pickup_supervisor/core/widgets/module_toast.dart';

export 'package:iec_executive/features/visits/model/iec_lead_change.dart';

/// The green toast on My visits after a follow-up is set or a lead closed.
void showIecLeadToast(BuildContext context, IecLead lead) {
  final l10n = IecLocalizations.of(context);
  final locale = Localizations.localeOf(context).toString();
  final followUp = lead.followUpOn;
  ModuleToast.show(
    context,
    kind: ModuleToastKind.success,
    title: lead.closed
        ? l10n.leadClosedTitle(lead.name)
        : l10n.followUpSetTitle(
            DateFormat('EEE d MMM', locale).format(followUp!),
          ),
    message: lead.closed ? l10n.leadClosedMessage : lead.name,
  );
}

/// IEC-M02 Lead Detail, open or closed. Opens from a card in My visits.
class IecLeadDetailScreen extends StatelessWidget {
  const IecLeadDetailScreen({
    super.key,
    required this.lead,
    required this.today,
  });

  final IecLead lead;
  final DateTime today;

  Future<void> _update(BuildContext context) async {
    final change = await pushIecScreen<IecLeadChange>(
      context,
      (_) => IecUpdateFollowUpScreen(lead: lead, today: today),
    );
    if (change != null && context.mounted) Navigator.of(context).pop(change);
  }

  /// A "need more time" visit of today with a new date opens it again.
  Future<void> _reopen(BuildContext context) async {
    final day = await showIecFollowUpDialog(context, today: today);
    if (day == null || !context.mounted) return;
    Navigator.of(context).pop(
      IecLeadChange(
        lead.afterVisit(
          IecLeadVisit(
            date: today,
            state: IecLeadState.needsFollowUp,
            note: IecLocalizations.of(context).reopen,
          ),
          followUpOn: day,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    String day(DateTime date) => DateFormat('EEE d MMM', locale).format(date);
    final last = lead.visits.first;
    final due = lead.dueBy(today);
    final followUp = lead.followUpOn;
    final role = lead.role;
    final regular = AppTextStyles.regularB7_14.copyWith(
      height: 22 / 14,
      color: AppColors.neutral950,
    );
    final strong = AppTextStyles.semiboldH9_14.copyWith(
      color: AppColors.neutral950,
    );

    final state = iecLeadStateLabel(l10n, lead.state);
    final status = lead.closed
        ? l10n.closedNotInterested
        : !due
        ? state
        : DateUtils.isSameDay(followUp, today)
        ? l10n.dueTodaySuffix(state)
        : l10n.overdueSuffix(state);
    final (statusBackground, statusColor) = lead.closed
        ? (AppColors.rejectedLight, AppColors.rejectedDeep)
        : due
        ? (AppColors.pendingLight, AppColors.pendingDeep)
        : (AppColors.mutedFill, AppColors.tagGreyDeep);

    final rows = <Widget>[
      _Row(
        label: l10n.statusLabel,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: statusBackground,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              status,
              style: AppTextStyles.semiboldH10_12.copyWith(color: statusColor),
            ),
          ),
        ),
      ),
      _Row(
        label: l10n.typeLabel,
        child: Text(iecLeadCategory(l10n, lead), style: regular),
      ),
      _Row(
        label: l10n.contactPersonLabel,
        child: Text(
          [
            lead.contact,
            if (role != null) iecRoleLabel(l10n, role),
          ].join(' · '),
          style: regular,
        ),
      ),
      Row(
        children: [
          Expanded(
            child: _Row(
              label: l10n.mobileLabel,
              child: Text(lead.mobile, style: regular),
            ),
          ),
          if (!lead.closed)
            DashboardButton(
              key: const Key('iec-lead-call'),
              label: l10n.call,
              icon: IecAssets.call,
              height: 28,
              radius: 8,
              expand: false,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              textStyle: AppTextStyles.boldH9_12,
              onPressed: () => PhoneDialer.call(context, lead.mobile),
            ),
        ],
      ),
      _Row(
        label: l10n.areaLabel,
        child: Text(lead.area, style: regular),
      ),
      _Row(
        label: l10n.addressLabel,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(lead.address, style: regular),
            if (!lead.closed) ...[
              const SizedBox(height: 6),
              InkWell(
                key: const Key('iec-lead-map'),
                onTap: () => showIecComingSoon(context),
                child: Text(
                  l10n.viewOnMap,
                  style: strong.copyWith(color: AppColors.primary500),
                ),
              ),
            ],
          ],
        ),
      ),
      if (!lead.closed && lead.recommendedBy != null)
        _Row(
          label: l10n.recommendedByLabel,
          child: Text(lead.recommendedBy!, style: strong),
        ),
      if (!lead.closed && followUp != null)
        _Row(
          label: l10n.nextFollowUpLabel,
          child: Text(
            DateUtils.isSameDay(followUp, today)
                ? l10n.todayDate(day(followUp))
                : day(followUp),
            style: regular,
          ),
        ),
      if (lead.closed) ...[
        if (last.reason != null)
          _Row(
            label: l10n.reasonLabel,
            child: Text(iecReasonLabel(l10n, last.reason!), style: strong),
          ),
        if (last.note.isNotEmpty)
          _Row(
            label: l10n.noteLabel,
            child: Text(last.note, style: regular),
          ),
        _Row(
          label: l10n.closedOnLabel,
          child: Text(
            DateFormat('EEE d MMM yyyy', locale).format(last.date),
            style: regular,
          ),
        ),
      ],
    ];

    return IecLeadPage(
      key: const Key('iec-lead-detail-screen'),
      title: lead.name,
      bottom: lead.closed
          ? [
              DashboardButton(
                key: const Key('iec-lead-reopen'),
                label: l10n.reopen,
                variant: DashboardButtonVariant.outlined,
                radius: 12,
                onPressed: () => _reopen(context),
              ),
            ]
          : [
              DashboardButton(
                key: const Key('iec-lead-register'),
                label: l10n.registerSourceButton,
                radius: 12,
                onPressed: () => Navigator.of(
                  context,
                ).pop(IecLeadChange(lead, register: true)),
              ),
              const SizedBox(height: 12),
              DashboardButton(
                key: const Key('iec-lead-update'),
                label: l10n.updateFollowUp,
                variant: DashboardButtonVariant.outlined,
                radius: 12,
                onPressed: () => _update(context),
              ),
            ],
      children: [
        _Card(
          title: l10n.leadDetailsTitle,
          rows: rows,
          // Closed red, follow-up due amber, otherwise its state colour.
          accent: lead.closed
              ? AppColors.rejectedDeep
              : due
              ? AppColors.pendingDeep
              : switch (lead.state) {
                  IecLeadState.interested => AppColors.primary500,
                  IecLeadState.needsFollowUp => AppColors.pendingDeep,
                  IecLeadState.notInterested => AppColors.rejectedDeep,
                  IecLeadState.newLead => AppColors.secondary500,
                },
        ),
        // A closed lead shows its last visit in the details above.
        if (!lead.closed) ...[
          const SizedBox(height: 24),
          _Card(
            title: l10n.visitsTitle,
            rows: [
              for (final visit in lead.visits)
                // Each visit carries a slim bar in its outcome colour.
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        width: 3,
                        decoration: BoxDecoration(
                          color: _stateColor(visit.state),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${day(visit.date)} · '
                              '${iecLeadStateLabel(l10n, visit.state)}',
                              style: strong,
                            ),
                            if (visit.note.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(visit.note, style: regular),
                            ],
                            if (visit.photo != null) ...[
                              const SizedBox(height: 6),
                              IecVisitPhoto(
                                photo: visit.photo!,
                                width: 143.5,
                                height: 92,
                              ),
                            ] else if (visit.photoAsset != null) ...[
                              const SizedBox(height: 6),
                              GestureDetector(
                                key: const Key('iec-visit-photo-thumb'),
                                onTap: () => AppImagePreviewDialog.show(
                                  context,
                                  imageProvider: AssetImage(visit.photoAsset!),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: Image.asset(
                                    visit.photoAsset!,
                                    width: 143.5,
                                    height: 92,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Interested green, follow-up amber, not interested red, new blue.
Color _stateColor(IecLeadState state) => switch (state) {
  IecLeadState.interested => AppColors.primary500,
  IecLeadState.needsFollowUp => AppColors.pendingDeep,
  IecLeadState.notInterested => AppColors.rejectedDeep,
  IecLeadState.newLead => AppColors.secondary500,
};

/// A titled card whose rows are parted by thin lines.
class _Card extends StatelessWidget {
  const _Card({required this.title, required this.rows, this.accent});

  /// The lead's status colour, as a strip down the left edge.
  final Color? accent;

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => DashboardCard(
    accent: accent,
    radius: 12,
    padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: AppTextStyles.semiboldH8_16.copyWith(
            color: AppColors.neutral950,
          ),
        ),
        for (final row in rows) ...[
          const Divider(height: 17, thickness: 1, color: AppColors.cool400),
          row,
        ],
      ],
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        label,
        style: AppTextStyles.semiboldH9_14.copyWith(
          color: AppColors.neutral950,
        ),
      ),
      const SizedBox(height: 6),
      child,
    ],
  );
}
