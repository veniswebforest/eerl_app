import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_contact_card.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_status_chip.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/features/pickup_points/model/iec_pickup_point.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/intl.dart';

/// One pickup point: tags, last pickup, what needs attention and the two
/// people to call.
class IecPickupPointCard extends StatelessWidget {
  const IecPickupPointCard({
    super.key,
    required this.point,
    required this.onTap,
    required this.onCall,
  });

  final IecPickupPoint point;
  final VoidCallback onTap;
  final ValueChanged<IecPerson> onCall;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final (attention, attentionColor) = switch (point.attention) {
      IecRequestsWaiting(:final count) => (
        l10n.requestsWaitingForYou(count),
        AppStatusColors.pendingText,
      ),
      IecMissedPickups(:final count) => (
        l10n.missedPickupsThisWeek(count),
        AppColors.red600,
      ),
      IecNoOpenIssues() => (l10n.noOpenIssues, AppColors.captionGrey),
    };
    final line = AppTextStyles.mediumSH9_12.copyWith(
      color: AppColors.neutral700,
    );
    DashboardStatusChip grey(String label) => DashboardStatusChip(
      label: label,
      background: AppColors.tagNeutral,
      foreground: AppColors.neutral700,
    );
    Widget person(String caption, IecPerson who, String key) =>
        DashboardContactRow(
          caption: caption,
          name: who.name,
          phone: who.phone,
          callIcon: IecAssets.call,
          callLabel: l10n.call,
          callKey: Key(key),
          onCall: () => onCall(who),
        );

    return DashboardCard(
      radius: 12,
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      onTap: onTap,
      // Requests waiting amber, missed pickups red, all fine green.
      accent: switch (point.attention) {
        IecRequestsWaiting() => AppStatusColors.pending,
        IecMissedPickups() => AppColors.red600,
        IecNoOpenIssues() => AppColors.primary500,
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            point.name,
            style: AppTextStyles.semiboldH8_16.copyWith(
              color: AppColors.neutral900,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              point.paused
                  ? DashboardStatusChip(
                      label: l10n.statusPaused,
                      background: AppStatusColors.pendingSoft,
                      foreground: AppStatusColors.pendingText,
                      icon: IecAssets.waiting,
                    )
                  : DashboardStatusChip(
                      label: l10n.statusActive,
                      background: AppColors.primary50,
                      foreground: AppColors.primary500,
                      icon: IecAssets.activeStatus,
                    ),
              grey(switch (point.category) {
                IecPickupCategory.weekly => l10n.categoryWeekly,
                IecPickupCategory.onCall => l10n.categoryOnCall,
                IecPickupCategory.daily => l10n.categoryDaily,
                IecPickupCategory.biWeekly => l10n.categoryBiWeekly,
                IecPickupCategory.monthly => l10n.categoryMonthly,
                IecPickupCategory.oneTime => l10n.categoryOneTime,
              }),
              grey(switch (point.material) {
                IecMaterialMode.sorted => l10n.materialSorted,
                IecMaterialMode.mixed => l10n.materialMixed,
              }),
              DashboardStatusChip(
                label: point.area,
                background: AppColors.secondary100,
                foreground: AppColors.areaBlue,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            // The weight shows only where the phone has one.
            switch ((point.lastPickupOn, point.lastPickupKg)) {
              (null, _) => l10n.noPickupYetLine,
              (final on?, null) => l10n.lastPickupOn(
                DateFormat('EEE d MMM', locale).format(on),
              ),
              (final on?, final kg?) => l10n.lastPickup(
                DateFormat('EEE d MMM', locale).format(on),
                kg.toStringAsFixed(1),
              ),
            },
            style: line,
          ),
          const SizedBox(height: 8),
          Text(attention, style: line.copyWith(color: attentionColor)),
          const SizedBox(height: 8),
          person(
            l10n.personAtPickupPoint,
            point.contact,
            'iec-call-contact-${point.name}',
          ),
          const SizedBox(height: 8),
          person(
            l10n.pickupSupervisor,
            point.supervisor,
            'iec-call-supervisor-${point.name}',
          ),
          if (point.registeredBy != null) ...[
            const SizedBox(height: 8),
            Text(l10n.registeredBy(point.registeredBy!), style: line),
          ],
        ],
      ),
    );
  }
}
