import 'package:eerl_app/features/home/widgets/home_assets.dart';
import 'package:flutter/material.dart';
import 'package:eerl_app/shared/widgets/status_accent.dart';

import 'package:eerl_app/features/home/widgets/home_styles.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import '../model/transfer_request_item.dart';

class TransferRequestCard extends StatelessWidget {
  const TransferRequestCard({
    super.key,
    required this.item,
    this.highlighted = false,
    this.onTap,
  });

  final TransferRequestItem item;
  final bool highlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => StatusAccent(
    // Pending amber, approved green, dispatched blue, rejected red.
    color: switch (item.status) {
      TransferRequestStatus.pending => StatusAccentColors.pending,
      TransferRequestStatus.approved => StatusAccentColors.done,
      TransferRequestStatus.dispatch => StatusAccentColors.moving,
      TransferRequestStatus.rejected => StatusAccentColors.rejected,
    },
    radius: 10,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.neutral50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.cool100),
          boxShadow: [HomeStyles.cardShadow],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.id,
                    style: AppTextStyles.semiboldH9_14.copyWith(
                      color: AppColors.neutral900,
                    ),
                  ),
                ),
                SvgPicture.asset(
                  'assets/icons/wallet/open_details.svg',
                  width: 18,
                  height: 18,
                  colorFilter: ColorFilter.mode(
                    AppColors.neutral400,
                    BlendMode.srcIn,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _DetailRow(icon: HomeAssets.location, label: item.destination),
            const SizedBox(height: 10),
            _DetailRow(
              icon: 'assets/icons/home/collection_weight.svg',
              label: context.l10n.transferTotalWeight(item.totalWeight),
              shrink: true,
            ),
            const SizedBox(height: 12),
            // Wraps the status under the date on a narrow phone or in a
            // longer language instead of overflowing.
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _DetailRow(
                  icon: 'assets/icons/records/clock.svg',
                  label: context.l10n.transferDateTime(item.date, item.time),
                  style: AppTextStyles.semiboldH10_12.copyWith(
                    color: AppColors.primary800,
                  ),
                  compact: true,
                ),
                _TransferStatus(status: item.status),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    this.compact = false,
    this.shrink = false,
    this.style,
  });

  final String icon;
  final TextStyle? style;
  final String label;
  final bool compact;

  /// Shrinks a long label to fit instead of cutting it: a quantity in two
  /// units must be seen whole.
  final bool shrink;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
    children: [
      SizedBox(width: 12),
      SvgPicture.asset(
        icon,
        width: 18,
        height: 18,
        colorFilter: const ColorFilter.mode(
          AppColors.primary700,
          BlendMode.srcIn,
        ),
      ),
      const SizedBox(width: 8),
      Flexible(
        child: shrink
            ? FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: _text(null),
              )
            : _text(TextOverflow.ellipsis),
      ),
    ],
  );

  Widget _text(TextOverflow? overflow) => Text(
    label,
    maxLines: 1,
    overflow: overflow,
    style:
        style ??
        AppTextStyles.semiboldH9_14.copyWith(color: AppColors.neutral950),
  );
}

class _TransferStatus extends StatelessWidget {
  const _TransferStatus({required this.status});

  final TransferRequestStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color, background, icon) = switch (status) {
      TransferRequestStatus.pending => (
        context.l10n.transferStatusPending,
        AppStatusColors.pendingText,
        AppStatusColors.pendingSoft,
        'assets/icons/records/status_pending.svg',
      ),
      TransferRequestStatus.approved => (
        context.l10n.transferStatusApproved,
        AppColors.primary500,
        AppColors.primary50,
        'assets/icons/wallet/status_verified.svg',
      ),
      TransferRequestStatus.dispatch => (
        context.l10n.transferStatusDispatch,
        AppColors.secondary500,
        AppColors.secondary50,
        'assets/icons/home/transfer.svg',
      ),
      TransferRequestStatus.rejected => (
        context.l10n.transferStatusRejected,
        AppColors.red600,
        AppColors.red50,
        'packages/pickup_supervisor/assets/icons/supervisor/profile/logout_warning.svg',
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            icon,
            width: 15,
            height: 15,
            colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
          ),
          const SizedBox(width: 4),
          Text(label, style: AppTextStyles.mediumSH9_12.copyWith(color: color)),
        ],
      ),
    );
  }
}
