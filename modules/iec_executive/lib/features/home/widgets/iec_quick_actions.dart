import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_action_card.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/core/iec_coming_soon.dart';
import 'package:iec_executive/features/home/model/iec_home_data.dart';
import 'package:iec_executive/features/home/widgets/iec_section_title.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';

/// Inbox, pickup points, approvals, visits and registration, in Figma order.
class IecQuickActions extends StatelessWidget {
  const IecQuickActions({super.key, required this.data});

  final IecHomeData data;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    void comingSoon() => showIecComingSoon(context);
    DashboardAction action(
      String key,
      String label, {
      DashboardButtonVariant variant = DashboardButtonVariant.filled,
    }) => DashboardAction(
      key: Key(key),
      label: label,
      variant: variant,
      onPressed: comingSoon,
    );

    final cards = [
      DashboardActionCard(
        icon: IecAssets.inbox,
        title: l10n.inbox,
        description: _inboxSummary(l10n),
        actions: [action('iec-open-inbox', l10n.openInbox)],
      ),
      DashboardActionCard(
        icon: IecAssets.pickupPoints,
        title: l10n.myPickupPoints,
        description: _pickupPointsSummary(l10n),
        actions: [action('iec-pickup-points', l10n.seeMyPickupPoints)],
      ),
      DashboardActionCard(
        icon: IecAssets.askApproval,
        title: l10n.askForApproval,
        description: l10n.askForApprovalDescription,
        actions: [
          action(
            'iec-my-requests',
            l10n.myRequests,
            variant: DashboardButtonVariant.outlined,
          ),
          action('iec-new-request', l10n.newRequest),
        ],
      ),
      DashboardActionCard(
        icon: IecAssets.logVisit,
        title: l10n.logVisit,
        description: l10n.logVisitDescription,
        actions: [action('iec-log-visit', l10n.logVisit)],
      ),
      DashboardActionCard(
        icon: IecAssets.registerSource,
        iconBackground: AppColors.purpleLight,
        title: l10n.registerSource,
        description: l10n.registerSourceDescription,
        actions: [action('iec-register-source', l10n.registerSource)],
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IecSectionTitle(l10n.quickActions),
        for (final card in cards) ...[const SizedBox(height: 16), card],
      ],
    );
  }

  String _inboxSummary(IecLocalizations l10n) {
    final inbox = data.inbox;
    if (inbox.isEmpty) return l10n.inboxEmpty;
    return [
      l10n.inboxToApprove(inbox.toApprove),
      l10n.inboxComplaints(inbox.complaints),
      l10n.inboxEscalations(inbox.escalations),
    ].join(' · ');
  }

  String _pickupPointsSummary(IecLocalizations l10n) {
    final points = data.pickupPoints;
    if (points.isEmpty) return l10n.pickupPointsEmpty;
    return [
      l10n.pickupPointsCount(points.total),
      l10n.pickupPointsRegistered(points.registeredByMe),
      l10n.pickupPointsNeedAttention(points.needAttention),
    ].join(' · ');
  }
}
