import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/features/visits/model/iec_lead.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_labels.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/intl.dart';

/// One lead: where it is, its last visit and when to follow up. A follow-up
/// due today or overdue has a green border and arrow.
class IecLeadCard extends StatelessWidget {
  const IecLeadCard({
    super.key,
    required this.lead,
    required this.today,
    required this.onTap,
  });

  final IecLead lead;
  final DateTime today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final day = DateFormat('EEE d MMM', locale);
    final due = lead.dueBy(today);
    final state = iecLeadStateLabel(l10n, lead.state);
    final followUp = lead.followUpOn;
    final (chip, background, foreground) = lead.registered
        ? (l10n.leadRegistered, AppColors.primary100, AppColors.primary500)
        : lead.closed
        ? (
            l10n.closedNotInterested,
            AppColors.rejectedLight,
            AppColors.rejectedDeep,
          )
        : due
        ? (
            DateUtils.isSameDay(followUp, today)
                ? l10n.followUpToday
                : l10n.followUpOverdue(day.format(followUp!)),
            AppStatusColors.pendingSoft,
            AppStatusColors.pendingText,
          )
        : followUp == null
        ? (null, AppColors.mutedFill, AppColors.tagGreyDeep)
        : (
            l10n.followUpOn(day.format(followUp)),
            AppColors.mutedFill,
            AppColors.tagGreyDeep,
          );

    // Closed red, follow-up due amber, interested green, needs a follow-up
    // amber, not interested red, a new lead blue.
    final accent = lead.closed
        ? AppColors.rejectedDeep
        : due
        ? AppStatusColors.pending
        : switch (lead.state) {
            IecLeadState.interested => AppColors.primary500,
            IecLeadState.needsFollowUp => AppStatusColors.pending,
            IecLeadState.notInterested => AppColors.rejectedDeep,
            IecLeadState.newLead => AppColors.secondary500,
          };
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            offset: Offset(0, 2),
            blurRadius: 8,
          ),
        ],
      ),
      child: Material(
        color: AppColors.neutral50,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            lead.name,
                            style: AppTextStyles.semiboldH8_16.copyWith(
                              color: AppColors.neutral900,
                            ),
                          ),
                        ),
                        SvgPicture.asset(
                          IecAssets.openArrow,
                          width: 12,
                          height: 12,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.neutral100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _line(
                            IecAssets.visitLocation,
                            [
                              lead.street,
                              lead.area,
                            ].where((p) => p.trim().isNotEmpty).join(', '),
                          ),
                          const SizedBox(height: 8),
                          _line(
                            IecAssets.visitDate,
                            '${day.format(lead.visitedOn)} · $state',
                          ),
                          if (chip != null) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: background,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                chip,
                                style: AppTextStyles.semiboldH10_12.copyWith(
                                  color: foreground,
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
            ),
            // The lead's state colour as a strip down the left edge.
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 4,
              child: ExcludeSemantics(child: ColoredBox(color: accent)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _line(String icon, String text) => Row(
    children: [
      Container(
        width: 30,
        height: 30,
        padding: const EdgeInsets.all(5),
        decoration: const BoxDecoration(
          color: AppColors.neutral50,
          shape: BoxShape.circle,
        ),
        child: SvgPicture.asset(icon),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          text,
          style: AppTextStyles.mediumSH8_14.copyWith(
            color: AppColors.neutral700,
          ),
        ),
      ),
    ],
  );
}
