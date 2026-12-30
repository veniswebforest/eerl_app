import 'package:flutter/material.dart';
import 'package:eerl_app/shared/widgets/status_accent.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import '../../home/widgets/home_styles.dart';
import 'package:eerl_app/features/collection/model/collection_channel.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';

class VerificationEntryCard extends StatelessWidget {
  const VerificationEntryCard({
    super.key,
    required this.entry,
    this.onTap,
    this.onLongPress,
    this.selecting = false,
    this.selected = false,
  });

  final CollectionModel entry;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// The list is in Select: the corner shows a tick box, not the arrow.
  final bool selecting;

  /// Ticked: a light green card with a green border and a tick.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final type = CollectionChannel.of(entry.channel);
    final amount = entry.showPrice && entry.totalAmount != null
        ? '₹${entry.totalAmount!.toStringAsFixed(2)}'
        : null;
    return StatusAccent(
      // Pending amber, verified green, rejected red: as its chip.
      color: switch (entry.status.toUpperCase()) {
        'VERIFIED' || 'APPROVED' => StatusAccentColors.done,
        'REJECTED' => StatusAccentColors.rejected,
        _ => StatusAccentColors.pending,
      },
      radius: 12,
      child: Material(
        color: AppColors.neutral50,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: selected ? AppColors.primary50 : Colors.white,
              border: selected
                  ? Border.all(color: AppColors.primary500, width: 1.5)
                  : null,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [HomeStyles.cardShadow],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Who and what type; the tick while selecting, else the arrow.
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: type.color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: SvgPicture.asset(
                        type.iconAsset,
                        colorFilter: ColorFilter.mode(
                          type.color,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.agentName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.semiboldH8_16.copyWith(
                              color: AppColors.neutral950,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            [
                              type.label(context),
                              _time(entry.collectedAt),
                            ].where((part) => part.isNotEmpty).join('  •  '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.mediumSH9_12.copyWith(
                              color: AppColors.neutral600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    selecting
                        ? Container(
                            key: Key(
                              'verification-tick-${entry.id}'
                              '${selected ? '-on' : ''}',
                            ),
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: selected
                                  ? AppColors.primary500
                                  : AppColors.neutral50,
                              border: Border.all(
                                color: selected
                                    ? AppColors.primary500
                                    : AppColors.cool400,
                                width: 1.5,
                              ),
                            ),
                            child: selected
                                ? const Icon(
                                    Icons.check_rounded,
                                    size: 15,
                                    color: AppColors.neutral50,
                                  )
                                : null,
                          )
                        : SvgPicture.asset(
                            'assets/icons/wallet/open_details.svg',
                            width: 22,
                            height: 22,
                          ),
                  ],
                ),
                const SizedBox(height: 10),
                // The slip, then how much and what it is worth.
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.neutral50 : AppColors.cool100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.slipNumber ?? entry.id,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.semiboldH9_14.copyWith(
                          color: AppColors.neutral950,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Text(
                              entry.formattedQuantity,
                              style: AppTextStyles.boldH8_14.copyWith(
                                color: AppColors.green600,
                              ),
                            ),
                          ),
                          if (amount != null) ...[
                            const SizedBox(width: 8),
                            Text(
                              amount,
                              style: AppTextStyles.semiboldH8_16.copyWith(
                                color: AppColors.neutral950,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: AppColors.neutral500,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        entry.centerName ?? entry.centerId,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.mediumSH9_12.copyWith(
                          color: AppColors.neutral700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _VerificationStatusChip(status: entry.status),
                    // The server's mark; it was held on the phone and never
                    // shown (the docs, 18 Dec 2026).
                    if (entry.weightGap)
                      Container(
                        key: Key('verification-weight-gap-${entry.id}'),
                        height: 28,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: AppColors.red50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        // As wide as its words, like the status chip.
                        child: Center(
                          widthFactor: 1,
                          child: Text(
                            context.l10n.verificationWeightGap,
                            style: AppTextStyles.semiboldH10_12.copyWith(
                              color: AppColors.red600,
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
    );
  }

  String _time(String? value) {
    final parsed = DateTime.tryParse(value ?? '')?.toLocal();
    return parsed == null ? '' : DateFormat('dd MMM, hh:mm a').format(parsed);
  }
}

class _VerificationStatusChip extends StatelessWidget {
  const _VerificationStatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final normalized = status.toUpperCase();
    final (asset, label, foreground, background) = switch (normalized) {
      'VERIFIED' || 'APPROVED' => (
        'assets/icons/wallet/status_verified.svg',
        context.l10n.verificationVerified,
        AppColors.primary500,
        AppColors.primary50,
      ),
      'REJECTED' => (
        'assets/icons/wallet/status_flagged.svg',
        context.l10n.verificationRejected,
        AppColors.red600,
        AppColors.red50,
      ),
      _ => (
        'assets/icons/records/status_pending.svg',
        context.l10n.verificationPendingApproval,
        AppStatusColors.pendingText,
        AppStatusColors.pendingSoft,
      ),
    };

    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            asset,
            width: 16,
            height: 16,
            colorFilter: foreground == AppStatusColors.pendingText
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
