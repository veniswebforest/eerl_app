import 'package:eerl_app/shared/widgets/supervisor_avatar.dart';
import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/core/utils/ist_date_time.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:flutter/material.dart';
import 'package:eerl_app/shared/widgets/status_accent.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../home/widgets/home_styles.dart';
import 'supervisor_task_assets.dart';

class SupervisorTaskCard extends StatelessWidget {
  const SupervisorTaskCard({
    super.key,
    required this.item,
    this.onTap,
    this.showClosedTimestamp = false,
  });

  final TaskModel item;
  final VoidCallback? onTap;
  final bool showClosedTimestamp;

  List<String> get _displayPhotos {
    final status = item.status.trim().toUpperCase();
    return const {'COMPLETED', 'CLOSED', 'RESOLVED'}.contains(status)
        ? item.referencePhotoUrls
        : item.photoUrls;
  }

  @override
  Widget build(BuildContext context) => StatusAccent(
    // Pending amber, resolved green, cancelled red: as its chip.
    color: switch (item.status.trim().toUpperCase()) {
      'PENDING' => StatusAccentColors.pending,
      'COMPLETED' || 'CLOSED' => StatusAccentColors.done,
      _ => StatusAccentColors.rejected,
    },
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
          key: ValueKey('supervisor-task-${item.id}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // The agent's own initials: every card showed the same
                    // sample photo.
                    SupervisorAvatar(
                      key: ValueKey('supervisor-task-avatar-${item.id}'),
                      name: item.assignedToName ?? item.assignedTo,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.assignedToName ?? item.assignedTo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.boldH8_14.copyWith(
                          color: AppColors.neutral950,
                        ),
                      ),
                    ),
                    SvgPicture.asset(
                      SupervisorTaskAssets.openDetails,
                      width: 10,
                      height: 10,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.cool100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: AppTextStyles.semiboldH9_14.copyWith(
                          color: AppColors.neutral950,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.description ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.mediumSH8_14.copyWith(
                          color: AppColors.neutral700,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_displayPhotos.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      SvgPicture.asset(
                        SupervisorTaskAssets.attachment,
                        width: 20,
                        height: 20,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          context.l10n.taskPhotoAttached(_displayPhotos.length),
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
                const SizedBox(height: 12),
                Row(
                  children: [
                    Flexible(
                      flex: 3,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: _TaskStatusChip(status: item.status),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      flex: 2,
                      child: Text(
                        _time(),
                        key: ValueKey('supervisor-task-time-${item.id}'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: AppTextStyles.semiboldH10_12.copyWith(
                          color: AppColors.neutral400,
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

  String _time() => IstDateTime.formatUtc(item.createdAt, 'dd MMM, hh:mm a');
}

class _TaskStatusChip extends StatelessWidget {
  const _TaskStatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final normalized = status.toUpperCase();
    final (label, foreground, background, asset) = switch (normalized) {
      'PENDING' => (
        context.l10n.supervisorTaskPending,
        AppStatusColors.pendingText,
        AppStatusColors.pendingSoft,
        SupervisorTaskAssets.pending,
      ),
      'COMPLETED' || 'CLOSED' => (
        context.l10n.supervisorTaskResolved,
        AppColors.primary500,
        AppColors.primary50,
        SupervisorTaskAssets.resolved,
      ),
      _ => (
        context.l10n.supervisorTaskCancelled,
        AppColors.red600,
        AppColors.red50,
        SupervisorTaskAssets.cancelled,
      ),
    };

    return Container(
      height: 32,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            asset,
            width: 20,
            height: 20,
            colorFilter: normalized == 'PENDING'
                ? const ColorFilter.mode(
                    AppStatusColors.pendingText,
                    BlendMode.srcIn,
                  )
                : null,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.semiboldH10_12.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}
