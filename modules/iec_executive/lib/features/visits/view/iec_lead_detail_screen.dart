import 'package:eerl_app/core/utils/phone_dialer.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_image_preview_dialog.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/core/iec_navigation.dart';
import 'package:iec_executive/core/widgets/iec_save.dart';
import 'package:iec_executive/core/widgets/iec_save_button.dart';
import 'package:iec_executive/features/visits/model/iec_lead.dart';
import 'package:iec_executive/features/visits/model/iec_lead_change.dart';
import 'package:iec_executive/features/visits/view/iec_update_follow_up_screen.dart';
import 'package:iec_executive/features/visits/widgets/iec_follow_up_dialog.dart';
import 'package:iec_executive/features/visits/widgets/iec_lead_page.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_labels.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_outcome_step.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/intl.dart';
import 'package:pickup_supervisor/core/utils/map_launcher.dart';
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
class IecLeadDetailScreen extends StatefulWidget {
  const IecLeadDetailScreen({
    super.key,
    required this.lead,
    required this.today,
    this.onSave,
  });

  final IecLead lead;
  final DateTime today;

  /// Saves today's visit (the phone's database and outbox, in the main app)
  /// before a screen closes. Left out on sample data.
  final Future<void> Function(IecLead lead)? onSave;

  @override
  State<IecLeadDetailScreen> createState() => _IecLeadDetailScreenState();
}

class _IecLeadDetailScreenState extends State<IecLeadDetailScreen>
    with IecSaver {
  IecLead get lead => widget.lead;
  DateTime get today => widget.today;

  Future<void> _update(BuildContext context) async {
    final change = await pushIecScreen<IecLeadChange>(
      context,
      (_) => IecUpdateFollowUpScreen(
        lead: lead,
        today: today,
        onSave: widget.onSave,
      ),
    );
    if (change != null && context.mounted) Navigator.of(context).pop(change);
  }

  /// A "need more time" visit of today with a new date opens it again.
  Future<void> _reopen(BuildContext context) async {
    final day = await showIecFollowUpDialog(context, today: today);
    if (day == null || !context.mounted) return;
    final l10n = IecLocalizations.of(context);
    final reopened = lead.afterVisit(
      IecLeadVisit(
        date: today,
        state: IecLeadState.needsFollowUp,
        note: l10n.reopen,
      ),
      followUpOn: day,
    );
    final save = widget.onSave;
    final saved = await saveFirst(
      save == null ? null : () => save(reopened),
      failedTitle: l10n.visitNotSaved,
    );
    if (saved && context.mounted) {
      Navigator.of(context).pop(IecLeadChange(reopened));
    }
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

    final state = iecLeadStateLabel(l10n, lead.state);
    final status = lead.registered
        ? l10n.leadRegistered
        : lead.closed
        ? l10n.closedNotInterested
        : !due
        ? state
        : DateUtils.isSameDay(followUp, today)
        ? l10n.dueTodaySuffix(state)
        : l10n.overdueSuffix(state);
    // The same colours as its card in My visits: closed red, follow-up due
    // orange, otherwise its state colour.
    final tone = lead.registered
        ? AppDetailTone.done
        : lead.closed
        ? AppDetailTone.rejected
        : due
        ? AppDetailTone.pending
        : _stateTone(lead.state);
    final contact = [
      lead.contact,
      if (role != null) iecRoleLabel(l10n, role),
    ].where((part) => part.trim().isNotEmpty).join(' · ');

    // Label over value, two to a row; an empty value is left out.
    final facts = [
      (l10n.typeLabel, iecLeadCategory(l10n, lead)),
      (l10n.areaLabel, lead.area),
      if (!lead.closed && lead.recommendedBy != null)
        (l10n.recommendedByLabel, lead.recommendedBy!),
      if (lead.closed)
        (
          l10n.closedOnLabel,
          DateFormat('EEE d MMM yyyy', locale).format(last.date),
        ),
    ].where((fact) => fact.$2.trim().isNotEmpty).toList();

    return IecLeadPage(
      key: const Key('iec-lead-detail-screen'),
      title: lead.name,
      pinBottom: true,
      bottom: lead.registered
          // It is a pickup point already: nothing is left to do here.
          ? const []
          : lead.closed
          ? [
              IecSaveButton(
                saving: saving,
                button: DashboardButton(
                  key: const Key('iec-lead-reopen'),
                  label: l10n.reopen,
                  variant: DashboardButtonVariant.outlined,
                  radius: 12,
                  onPressed: () => _reopen(context),
                ),
              ),
            ]
          : [
              // Side by side in the pinned bar, the main step on the right.
              Row(
                children: [
                  Expanded(
                    child: DashboardButton(
                      key: const Key('iec-lead-update'),
                      label: l10n.updateFollowUp,
                      variant: DashboardButtonVariant.outlined,
                      radius: 12,
                      onPressed: () => _update(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DashboardButton(
                      key: const Key('iec-lead-register'),
                      label: l10n.registerSourceButton,
                      radius: 12,
                      onPressed: () => Navigator.of(
                        context,
                      ).pop(IecLeadChange(lead, register: true)),
                    ),
                  ),
                ],
              ),
            ],
      children: [
        // 1. Where the lead stands, with the next date or the reason.
        AppDetailStatusBanner(
          tone: tone,
          title: status,
          detailLabel: lead.closed ? l10n.reasonLabel : l10n.nextFollowUpLabel,
          detail: lead.closed
              ? (last.reason == null
                    ? null
                    : iecReasonLabel(l10n, last.reason!))
              : followUp == null || lead.registered
              ? null
              : DateUtils.isSameDay(followUp, today)
              ? l10n.todayDate(day(followUp))
              : day(followUp),
        ),
        const SizedBox(height: 12),
        // 2. Who to talk to, with Call beside.
        AppDetailHero(
          icon: Icons.person_outline_rounded,
          label: l10n.contactPersonLabel,
          value: contact.isEmpty ? '—' : contact,
          chips: [
            if (lead.mobile.trim().isNotEmpty)
              AppDetailChip(icon: Icons.phone_outlined, label: lead.mobile),
          ],
          trailing: lead.closed
              ? null
              : Padding(
                  padding: const EdgeInsetsDirectional.only(start: 8),
                  child: DashboardButton(
                    key: const Key('iec-lead-call'),
                    label: l10n.call,
                    icon: IecAssets.call,
                    height: 36,
                    radius: 10,
                    expand: false,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    textStyle: AppTextStyles.boldH9_12,
                    onPressed: () => PhoneDialer.call(context, lead.mobile),
                  ),
                ),
        ),
        const SizedBox(height: 12),
        // 3. The facts, the address and, for a closed lead, its last note.
        DetailSection(
          title: l10n.leadDetailsTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (facts.isNotEmpty) DetailInfoGrid(entries: facts),
              if (lead.address.trim().isNotEmpty || !lead.closed) ...[
                if (facts.isNotEmpty) const _Line(),
                _Address(
                  label: l10n.addressLabel,
                  address: lead.address,
                  // Only with a pin there is something to show.
                  mapLabel: lead.lat == null || lead.lng == null
                      ? null
                      : l10n.viewOnMap,
                  onMap: () => MapLauncher.open(
                    context,
                    lat: lead.lat,
                    lng: lead.lng,
                    label: lead.name,
                  ),
                ),
              ],
              if (lead.closed && last.note.trim().isNotEmpty) ...[
                const _Line(),
                AppDetailNote(label: l10n.noteLabel, text: last.note),
              ],
            ],
          ),
        ),
        // 4. A closed lead shows its last visit in the details above.
        if (!lead.closed) ...[
          const SizedBox(height: 12),
          DetailSection(
            title: l10n.visitsTitle,
            child: _VisitTimeline(
              visits: lead.visits,
              title: (visit) =>
                  '${day(visit.date)} · '
                  '${iecLeadStateLabel(l10n, visit.state)}',
            ),
          ),
        ],
      ],
    );
  }
}

/// Interested green, follow-up amber, not interested red, new blue.
AppDetailTone _stateTone(IecLeadState state) => switch (state) {
  IecLeadState.interested => AppDetailTone.done,
  IecLeadState.needsFollowUp => AppDetailTone.pending,
  IecLeadState.notInterested => AppDetailTone.rejected,
  IecLeadState.newLead => AppDetailTone.moving,
};

/// A thin line between the blocks of a section.
class _Line extends StatelessWidget {
  const _Line();

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 25, thickness: 1, color: AppColors.cool200);
}

/// The address over its full width, with View on map under it.
class _Address extends StatelessWidget {
  const _Address({
    required this.label,
    required this.address,
    required this.mapLabel,
    required this.onMap,
  });

  final String label;
  final String address;
  final String? mapLabel;
  final VoidCallback onMap;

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
        address.trim().isEmpty ? '—' : address,
        style: AppTextStyles.semiboldH9_14.copyWith(
          color: AppColors.neutral950,
          height: 20 / 14,
        ),
      ),
      if (mapLabel != null) ...[
        InkWell(
          key: const Key('iec-lead-map'),
          onTap: onMap,
          borderRadius: BorderRadius.circular(6),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.map_outlined,
                  size: 16,
                  color: AppColors.primary500,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    mapLabel!,
                    style: AppTextStyles.semiboldH9_14.copyWith(
                      color: AppColors.primary500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ],
  );
}

/// The visits, newest first: a dot in each outcome's colour joined by a
/// line, the date and outcome, what was said and the photo. The shared
/// timeline has no place for a note's full text or a photo, so it is drawn
/// here in the same way.
class _VisitTimeline extends StatelessWidget {
  const _VisitTimeline({required this.visits, required this.title});

  final List<IecLeadVisit> visits;
  final String Function(IecLeadVisit visit) title;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (i, visit) in visits.indexed)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 20,
                child: Column(
                  children: [
                    const SizedBox(height: 3),
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _stateTone(visit.state).accent,
                      ),
                    ),
                    if (i < visits.length - 1)
                      Expanded(
                        child: Container(
                          width: 2,
                          margin: const EdgeInsets.symmetric(vertical: 2),
                          color: AppColors.cool200,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: i < visits.length - 1 ? 16 : 0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title(visit),
                        style: AppTextStyles.semiboldH9_14.copyWith(
                          color: AppColors.neutral950,
                        ),
                      ),
                      if (visit.note.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          visit.note,
                          style: AppTextStyles.regularB7_14.copyWith(
                            height: 20 / 14,
                            color: AppColors.neutral800,
                          ),
                        ),
                      ],
                      if (visit.photo != null) ...[
                        const SizedBox(height: 8),
                        IecVisitPhoto(
                          photo: visit.photo!,
                          width: 143.5,
                          height: 92,
                        ),
                      ] else if (visit.photoAsset != null) ...[
                        const SizedBox(height: 8),
                        GestureDetector(
                          key: const Key('iec-visit-photo-thumb'),
                          onTap: () => AppImagePreviewDialog.show(
                            context,
                            imageProvider: AssetImage(visit.photoAsset!),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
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
              ),
            ],
          ),
        ),
    ],
  );
}
