import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/features/dashboard/model/iec_tab.dart';
import 'package:iec_executive/features/home/model/iec_home_data.dart';
import 'package:iec_executive/features/home/widgets/iec_section_title.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';

/// The four counts in one row: the first two open My visits, the others
/// My registrations.
class IecTodaysSummary extends StatelessWidget {
  const IecTodaysSummary({
    super.key,
    required this.data,
    required this.onOpenTab,
  });

  final IecHomeData data;
  final ValueChanged<IecTab> onOpenTab;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final tiles = [
      IecCountTile(
        key: const Key('iec-tile-new-leads'),
        icon: IecAssets.newLeads,
        background: AppColors.orchidLight,
        label: l10n.newLeadsThisWeek,
        value: '${data.newLeadsThisWeek}',
        valueColor: AppColors.orchid,
        onTap: () => onOpenTab(IecTab.myVisits),
      ),
      IecCountTile(
        key: const Key('iec-tile-follow-ups'),
        icon: IecAssets.followUps,
        background: AppColors.primary100,
        label: l10n.followUpsDueToday,
        value: '${data.followUpsDueToday}',
        valueColor: AppColors.primary500,
        onTap: () => onOpenTab(IecTab.myVisits),
      ),
      IecCountTile(
        key: const Key('iec-tile-waiting-approval'),
        icon: IecAssets.waitingApproval,
        background: AppStatusColors.pendingSoft,
        label: l10n.waitingForApproval,
        value: '${data.waitingForApproval}',
        valueColor: AppStatusColors.pendingText,
        onTap: () => onOpenTab(IecTab.myRegistrations),
      ),
      IecCountTile(
        key: const Key('iec-tile-rejected'),
        icon: IecAssets.rejected,
        background: AppColors.rejectedLight,
        label: l10n.rejected,
        value: '${data.rejected}',
        valueColor: AppColors.rejectedDeep,
        onTap: () => onOpenTab(IecTab.myRegistrations),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IecSectionTitle(l10n.todaysSummary),
        const SizedBox(height: 10),
        // IntrinsicHeight gives the four tiles one height, however many
        // lines their labels take.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, tile) in tiles.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: tile),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// One count: icon, number and a short label, stacked so four fit a row.
class IecCountTile extends StatelessWidget {
  const IecCountTile({
    super.key,
    required this.icon,
    required this.background,
    required this.label,
    required this.value,
    required this.valueColor,
    this.onTap,
  });

  final String icon;
  final Color background;
  final String label;
  final String value;
  final Color valueColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(4, 10, 4, 10),
      radius: 14,
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SvgPicture.asset(icon, width: 18, height: 18),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTextStyles.boldH6_20.copyWith(color: valueColor),
          ),
          const SizedBox(height: 2),
          // A short label sits in the middle of the room a longer one takes,
          // so the icons and figures of the row stay level.
          Expanded(
            child: Center(
              child: Text(
                label,
                maxLines: 3,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.mediumSH9_12.copyWith(
                  color: AppColors.neutral900,
                  height: 1.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
