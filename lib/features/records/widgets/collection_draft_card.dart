import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/collection/model/collection_channel.dart';
import 'package:eerl_app/features/home/widgets/home_styles.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/shared/widgets/status_accent.dart';
import 'records_assets.dart';

/// A collection draft, the same on Home and in Records › Drafts: its type,
/// when it was last saved, whose collection it is, what is on it, and
/// Continue. Discard shows only where [onDiscard] is given.
class CollectionDraftCard extends StatelessWidget {
  const CollectionDraftCard({
    super.key,
    required this.item,
    required this.pendingLabel,
    required this.continueLabel,
    required this.onContinue,
    this.discardLabel = '',
    this.onDiscard,
    this.continueKey,
  });

  final CollectionModel item;
  final String pendingLabel;
  final String discardLabel;
  final String continueLabel;
  final VoidCallback? onDiscard;
  final VoidCallback? onContinue;
  final Key? continueKey;

  @override
  Widget build(BuildContext context) {
    final type = CollectionChannel.of(item.channel);
    final giver = item.giverSummary;
    final center = item.centerName?.trim() ?? '';
    return StatusAccent(
      // A draft waits to be submitted: amber.
      color: StatusAccentColors.pending,
      radius: 14,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        decoration: BoxDecoration(
          color: AppColors.neutral50,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [HomeStyles.cardShadow],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                    colorFilter: ColorFilter.mode(type.color, BlendMode.srcIn),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // The status beside the type, under it when narrow.
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            type.label(context),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.semiboldH8_16.copyWith(
                              color: AppColors.neutral950,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppStatusColors.pendingSoft,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              pendingLabel,
                              style: AppTextStyles.mediumSH9_12.copyWith(
                                color: AppStatusColors.pendingText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _date(item.updatedAt),
                        style: AppTextStyles.mediumSH9_12.copyWith(
                          color: AppColors.neutral600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (giver != null) ...[
              _DraftInfo(
                // A vehicle number leads the line on a D2D draft.
                icon: Icon(
                  item.vehiclePlateNumber?.trim().isNotEmpty == true
                      ? Icons.local_shipping_outlined
                      : Icons.person_outline_rounded,
                  key: const Key('collection-draft-giver-icon'),
                  size: 18,
                  color: AppColors.neutral500,
                ),
                text: giver,
                strong: true,
              ),
              const SizedBox(height: 6),
            ],
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                _DraftInfo(
                  icon: SvgPicture.asset(
                    RecordsAssets.weight,
                    width: 18,
                    height: 18,
                    colorFilter: const ColorFilter.mode(
                      AppColors.neutral500,
                      BlendMode.srcIn,
                    ),
                  ),
                  text: item.formattedQuantity,
                ),
                _DraftInfo(
                  icon: const Icon(
                    Icons.inventory_2_outlined,
                    size: 18,
                    color: AppColors.neutral500,
                  ),
                  text: context.l10n.collectionDetailItemCount(item.itemCount),
                ),
                if (center.isNotEmpty)
                  _DraftInfo(
                    icon: const Icon(
                      Icons.location_on_outlined,
                      size: 18,
                      color: AppColors.neutral500,
                    ),
                    text: center,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (onDiscard != null) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onDiscard,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                        foregroundColor: AppColors.red500,
                        side: const BorderSide(color: AppColors.red500),
                        shape: _shape,
                      ),
                      child: _label(discardLabel),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: ElevatedButton(
                    key: continueKey,
                    onPressed: onContinue,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(44),
                      backgroundColor: AppColors.primary500,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: _shape,
                    ),
                    child: _label(continueLabel),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static final _shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
  );

  static Widget _label(String text) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: AppTextStyles.semiboldH9_14,
  );

  String _date(String value) {
    final date = DateTime.tryParse(value)?.toLocal();
    return date == null
        ? value
        : DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }
}

class _DraftInfo extends StatelessWidget {
  const _DraftInfo({
    required this.icon,
    required this.text,
    this.strong = false,
  });

  final Widget icon;
  final String text;
  final bool strong;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      icon,
      const SizedBox(width: 6),
      Flexible(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style:
              (strong
                      ? AppTextStyles.semiboldH9_14
                      : AppTextStyles.mediumSH8_14)
                  .copyWith(
                    color: strong ? AppColors.neutral950 : AppColors.neutral700,
                  ),
        ),
      ),
    ],
  );
}
