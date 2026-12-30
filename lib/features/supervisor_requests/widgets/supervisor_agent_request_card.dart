import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/core/utils/ist_date_time.dart';
import 'package:eerl_app/features/home/widgets/home_styles.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/supervisor_requests/widgets/supervisor_request_assets.dart';
import 'package:flutter/material.dart';
import 'package:eerl_app/shared/widgets/status_accent.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SupervisorAgentRequestCard extends StatelessWidget {
  const SupervisorAgentRequestCard({
    super.key,
    required this.item,
    required this.onTap,
    this.showClosedTimestamp = false,
  });

  final RequestModel item;
  final VoidCallback onTap;
  final bool showClosedTimestamp;

  @override
  Widget build(BuildContext context) => StatusAccent(
    // Awaiting response amber, resolved green.
    color: const {'OPEN', 'PENDING'}.contains(item.status.toUpperCase())
        ? StatusAccentColors.pending
        : StatusAccentColors.done,
    radius: 12,
    child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [HomeStyles.cardShadow],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          key: ValueKey('supervisor-agent-request-${item.id}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.primary100,
                      child: Text(
                        (item.createdByName ?? '').isEmpty
                            ? '?'
                            : item.createdByName!.substring(0, 1).toUpperCase(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.createdByName ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.boldH8_14.copyWith(
                          color: AppColors.neutral950,
                        ),
                      ),
                    ),
                    SvgPicture.asset(
                      SupervisorRequestAssets.openDetails,
                      key: const Key('supervisor-request-open-icon'),
                      width: 12,
                      height: 12,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // The request itself is the headline of the card.
                Text(
                  item.body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.semiboldH9_14.copyWith(
                    color: AppColors.neutral950,
                  ),
                ),
                if (item.photoUrls.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      SvgPicture.asset(
                        SupervisorRequestAssets.attachment,
                        width: 20,
                        height: 20,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          context.l10n.taskPhotoAttached(item.photoUrls.length),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.mediumSH8_14.copyWith(
                            color: AppColors.cool700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                if (item.followUpAt != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.schedule_rounded,
                        size: 18,
                        color: AppColors.neutral600,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          context.l10n.requestFollowupBy(
                            _formatFollowUp(item.followUpAt!),
                          ),
                          style: AppTextStyles.mediumSH9_12.copyWith(
                            color: AppColors.neutral700,
                          ),
                        ),
                      ),
                      if (item.overdue) const _OverdueChip(),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    // The status is read whole; the time beside it shrinks
                    // to fit when the row is narrow.
                    _RequestStatusChip(status: item.status),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(
                          _formatListTime(),
                          key: ValueKey('supervisor-request-time-${item.id}'),
                          maxLines: 1,
                          style: AppTextStyles.semiboldH10_12.copyWith(
                            color: AppColors.neutral400,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  String _formatFollowUp(String value) {
    return IstDateTime.formatUtc(value, 'dd MMM, h:mm a');
  }

  String _formatListTime() {
    final value = showClosedTimestamp
        ? item.answeredAt ?? item.createdAt
        : item.createdAt;
    final parsed = DateTime.tryParse(value);
    return parsed == null
        ? value
        : IstDateTime.formatUtc(value, 'dd MMM yyyy, h:mm a');
  }
}

class _OverdueChip extends StatelessWidget {
  const _OverdueChip();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: AppColors.red50,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      context.l10n.requestOverdue,
      style: AppTextStyles.mediumSH9_12.copyWith(color: AppColors.red600),
    ),
  );
}

class _RequestStatusChip extends StatelessWidget {
  const _RequestStatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final isResolved = !const {
      'OPEN',
      'PENDING',
    }.contains(status.toUpperCase());
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: isResolved ? AppColors.primary50 : AppStatusColors.pendingSoft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            isResolved
                ? SupervisorRequestAssets.resolved
                : SupervisorRequestAssets.pending,
            key: ValueKey(
              isResolved
                  ? 'supervisor-request-resolved-icon'
                  : 'supervisor-request-pending-icon',
            ),
            width: 20,
            height: 20,
            colorFilter: isResolved
                ? null
                : const ColorFilter.mode(
                    AppStatusColors.pendingText,
                    BlendMode.srcIn,
                  ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              isResolved
                  ? context.l10n.supervisorAgentRequestResolved
                  : context.l10n.supervisorAgentRequestPending,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.semiboldH10_12.copyWith(
                color: isResolved
                    ? AppColors.primary500
                    : AppStatusColors.pendingText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
