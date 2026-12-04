import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_summary_tile.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/features/dashboard/model/iec_tab.dart';
import 'package:iec_executive/features/home/model/iec_home_data.dart';
import 'package:iec_executive/features/home/widgets/iec_section_title.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';

/// The four tiles: the first two open My visits, the others My registrations.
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IecSectionTitle(l10n.todaysSummary),
        const SizedBox(height: 16),
        DashboardSummaryGrid(
          items: [
            DashboardSummaryItem(
              key: const Key('iec-tile-new-leads'),
              icon: IecAssets.newLeads,
              iconBackground: AppColors.orchidLight,
              label: l10n.newLeadsThisWeek,
              value: '${data.newLeadsThisWeek}',
              valueColor: AppColors.orchid,
              onTap: () => onOpenTab(IecTab.myVisits),
            ),
            DashboardSummaryItem(
              key: const Key('iec-tile-follow-ups'),
              icon: IecAssets.followUps,
              iconBackground: AppColors.primary100,
              label: l10n.followUpsDueToday,
              value: '${data.followUpsDueToday}',
              valueColor: AppColors.primary500,
              onTap: () => onOpenTab(IecTab.myVisits),
            ),
            DashboardSummaryItem(
              key: const Key('iec-tile-waiting-approval'),
              icon: IecAssets.waitingApproval,
              iconBackground: AppColors.pendingLight,
              label: l10n.waitingForApproval,
              value: '${data.waitingForApproval}',
              valueColor: AppColors.pendingDeep,
              onTap: () => onOpenTab(IecTab.myRegistrations),
            ),
            DashboardSummaryItem(
              key: const Key('iec-tile-rejected'),
              icon: IecAssets.rejected,
              iconBackground: AppColors.rejectedLight,
              label: l10n.rejected,
              value: '${data.rejected}',
              valueColor: AppColors.rejectedDeep,
              onTap: () => onOpenTab(IecTab.myRegistrations),
            ),
          ],
        ),
      ],
    );
  }
}
