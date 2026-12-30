import 'package:flutter/material.dart';
import 'package:eerl_app/shared/widgets/status_accent.dart';

import 'package:eerl_app/features/home/widgets/home_styles.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/core/utils/ist_date_time.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/shared/widgets/supervisor_avatar.dart';

class RequestListCard extends StatelessWidget {
  const RequestListCard({super.key, required this.item, this.onTap});

  final RequestModel item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => StatusAccent(
    // Awaiting response amber, answered green.
    color:
        const {
          'ANSWERED',
          'RESOLVED',
          'CLOSED',
        }.contains(item.status.toUpperCase())
        ? StatusAccentColors.done
        : StatusAccentColors.pending,
    radius: 10,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.cool100),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [HomeStyles.cardShadow],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SupervisorAvatar(
                  key: const Key('request-supervisor-photo'),
                  name: item.supervisorName,
                  photoUrl: item.supervisorPhotoUrl,
                  size: 40,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _supervisorName,
                    // textAlign: TextAlign.center,
                    style: AppTextStyles.semiboldH9_14.copyWith(
                      color: AppColors.neutral950,
                    ),
                  ),
                ),
                SvgPicture.asset(
                  'assets/icons/wallet/open_details.svg',
                  width: 18,
                  height: 18,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.cool100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                item.body,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.regularB8_12.copyWith(
                  color: AppColors.neutral700,
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (item.followUpAt != null) ...[
              Row(
                children: [
                  const Icon(
                    Icons.schedule_rounded,
                    size: 17,
                    color: AppColors.neutral600,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      context.l10n.requestFollowupBy(
                        _formatFollowUp(item.followUpAt!),
                      ),
                      style: AppTextStyles.regularB8_12.copyWith(
                        color: AppColors.neutral600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
            // Only when there is one: every card said "1 Photo attached".
            if (item.photoUrls.isNotEmpty) ...[
              Row(
                children: [
                  const Icon(
                    Icons.attach_file_rounded,
                    size: 17,
                    color: AppColors.neutral600,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    context.l10n.taskPhotoAttached(item.photoUrls.length),
                    style: AppTextStyles.regularB8_12.copyWith(
                      color: AppColors.neutral600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
            Row(
              children: [
                Expanded(child: _RequestStatusChip(status: item.status)),
                const SizedBox(width: 8),
                Text(
                  _formatTime(item.createdAt),
                  style: AppTextStyles.regularB8_12.copyWith(
                    color: AppColors.neutral500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  String get _supervisorName {
    final name = item.supervisorName?.trim();
    return name == null || name.isEmpty ? '-' : name;
  }

  String _formatTime(String value) {
    final date = DateTime.tryParse(value)?.toLocal();
    return date == null ? value : DateFormat('dd MMM, hh:mm a').format(date);
  }

  String _formatFollowUp(String value) {
    return IstDateTime.formatUtc(value, 'dd MMM, h:mm a');
  }
}

class _RequestStatusChip extends StatelessWidget {
  const _RequestStatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final closed = const {
      'ANSWERED',
      'RESOLVED',
      'CLOSED',
    }.contains(status.toUpperCase());
    final foreground = closed
        ? AppColors.primary500
        : AppStatusColors.pendingText;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        closed
            ? SvgPicture.asset(
                'assets/icons/wallet/status_verified.svg',
                width: 16,
                height: 16,
              )
            : SvgPicture.asset(
                'assets/icons/records/status_pending.svg',
                width: 16,
                height: 16,
              ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            closed
                ? context.l10n.requestClosedBySupervisor
                : context.l10n.requestAwaitingResponse,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.mediumSH9_12.copyWith(color: foreground),
          ),
        ),
      ],
    );
  }
}
