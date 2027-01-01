import 'package:iec_executive/features/registrations/model/iec_registration.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_count_tile.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:flutter/material.dart';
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

  /// Opens a tab with its list filtered to what the count counted.
  final void Function(IecTab tab, {int? filter}) onOpenTab;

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
        onTap: () => onOpenTab(IecTab.myVisits, filter: 2),
      ),
      IecCountTile(
        key: const Key('iec-tile-follow-ups'),
        icon: IecAssets.followUps,
        background: AppColors.primary100,
        label: l10n.followUpsDueToday,
        value: '${data.followUpsDueToday}',
        valueColor: AppColors.primary500,
        onTap: () => onOpenTab(IecTab.myVisits, filter: 1),
      ),
      IecCountTile(
        key: const Key('iec-tile-waiting-approval'),
        icon: IecAssets.waitingApproval,
        background: AppStatusColors.pendingSoft,
        label: l10n.waitingForApproval,
        value: '${data.waitingForApproval}',
        valueColor: AppStatusColors.pendingText,
        onTap: () => onOpenTab(
          IecTab.myRegistrations,
          filter: IecRegistrationStatus.waiting.index + 1,
        ),
      ),
      IecCountTile(
        key: const Key('iec-tile-rejected'),
        icon: IecAssets.rejected,
        background: AppColors.rejectedLight,
        label: l10n.rejected,
        value: '${data.rejected}',
        valueColor: AppColors.rejectedDeep,
        onTap: () => onOpenTab(
          IecTab.myRegistrations,
          filter: IecRegistrationStatus.rejected.index + 1,
        ),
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

/// One count of the summary row: the main app's shared tile.
typedef IecCountTile = DashboardCountTile;
