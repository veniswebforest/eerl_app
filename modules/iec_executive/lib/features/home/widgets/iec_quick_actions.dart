import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/features/home/model/iec_home_data.dart';
import 'package:iec_executive/features/home/widgets/iec_section_title.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';

/// Inbox and pickup points as two short rows that keep their counts, then
/// the four everyday actions as an icon grid, four to a row.
class IecQuickActions extends StatelessWidget {
  const IecQuickActions({
    super.key,
    required this.data,
    required this.onOpenInbox,
    required this.onOpenPickupPoints,
    required this.onNewRequest,
    required this.onOpenRequests,
    required this.onLogVisit,
    required this.onRegisterSource,
  });

  final IecHomeData data;
  final VoidCallback onOpenInbox;
  final VoidCallback onOpenPickupPoints;
  final VoidCallback onNewRequest;
  final VoidCallback onOpenRequests;
  final VoidCallback onLogVisit;
  final VoidCallback onRegisterSource;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final inbox = data.inbox;
    final inboxCount = inbox.toApprove + inbox.complaints + inbox.escalations;
    final actions = [
      _ActionData(
        'iec-log-visit',
        l10n.logVisit,
        IecAssets.logVisit,
        AppColors.secondary500,
        onLogVisit,
      ),
      _ActionData(
        'iec-register-source',
        l10n.registerSource,
        IecAssets.registerSource,
        AppColors.purple,
        onRegisterSource,
      ),
      _ActionData(
        'iec-new-request',
        l10n.newRequest,
        IecAssets.askApproval,
        AppColors.primary500,
        onNewRequest,
      ),
      _ActionData(
        'iec-my-requests',
        l10n.myRequests,
        IecAssets.myRequests,
        AppColors.yellow600,
        onOpenRequests,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DashboardCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              _InfoRow(
                key: const Key('iec-open-inbox'),
                icon: IecAssets.inbox,
                title: l10n.inbox,
                summary: _inboxSummary(l10n),
                badge: inboxCount,
                onTap: onOpenInbox,
              ),
              const Divider(height: 1, indent: 64, color: AppColors.neutral100),
              _InfoRow(
                key: const Key('iec-pickup-points'),
                icon: IecAssets.pickupPoints,
                title: l10n.myPickupPoints,
                summary: _pickupPointsSummary(l10n),
                badge: data.pickupPoints.needAttention,
                onTap: onOpenPickupPoints,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        IecSectionTitle(l10n.quickActions),
        const SizedBox(height: 10),
        DashboardCard(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final action in actions)
                Expanded(child: _ActionTile(data: action)),
            ],
          ),
        ),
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

/// A tappable row: icon, title with its counts underneath, a badge and a
/// chevron.
class _InfoRow extends StatelessWidget {
  const _InfoRow({
    super.key,
    required this.icon,
    required this.title,
    required this.summary,
    required this.badge,
    required this.onTap,
  });

  final String icon;
  final String title;
  final String summary;
  final int badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.secondary100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SvgPicture.asset(icon, width: 22, height: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.semiboldH8_16.copyWith(
                        color: AppColors.neutral950,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.mediumSH9_12.copyWith(
                        color: AppColors.neutral700,
                      ),
                    ),
                  ],
                ),
              ),
              if (badge > 0) ...[
                const SizedBox(width: 8),
                Container(
                  constraints: const BoxConstraints(minWidth: 22),
                  height: 22,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppStatusColors.pending,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text(
                    badge > 99 ? '99+' : '$badge',
                    style: AppTextStyles.semiboldH10_12.copyWith(
                      color: Colors.white,
                      height: 1,
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 4),
              SvgPicture.asset(IecAssets.listChevron, width: 20, height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionData {
  const _ActionData(
    this.keyName,
    this.label,
    this.icon,
    this.color,
    this.onTap,
  );

  final String keyName;
  final String label;
  final String icon;

  /// The action's colour: the icon is drawn in it, on a light tint of it.
  final Color color;
  final VoidCallback onTap;
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.data});

  final _ActionData data;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: data.label,
      excludeSemantics: true,
      child: InkWell(
        key: Key(data.keyName),
        borderRadius: BorderRadius.circular(12),
        onTap: data.onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(2, 6, 2, 8),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: data.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: SvgPicture.asset(
                  data.icon,
                  width: 24,
                  height: 24,
                  colorFilter: ColorFilter.mode(data.color, BlendMode.srcIn),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                data.label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.mediumSH9_12.copyWith(
                  color: AppColors.neutral900,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
