import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/home/widgets/home_styles.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/shared/widgets/cached_app_image.dart';
import 'package:eerl_app/shared/widgets/status_accent.dart';

import 'collection_detail_assets.dart';

/// The Collection Agent's Collection Details screen, in readable blocks:
/// status, a summary of what was collected and its value, the facts of the
/// collection in one grid, each item with Collected / Verified / Difference,
/// and a weight summary table.

final _money = NumberFormat('#,##0.00');

String detailMoney(double value) => '₹${_money.format(value)}';

String detailQty(double value) => value == value.roundToDouble()
    ? NumberFormat('#,##0').format(value)
    : NumberFormat('#,##0.##').format(value);

String detailUnit(String? code) =>
    (code?.trim().isNotEmpty == true ? code!.trim() : 'KG').toUpperCase();

/// One white card with an optional title row.
class DetailSection extends StatelessWidget {
  const DetailSection({
    super.key,
    this.title,
    this.trailing,
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  final String? title;
  final Widget? trailing;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: AppColors.neutral50,
      borderRadius: BorderRadius.circular(14),
      boxShadow: [HomeStyles.cardShadow],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  title!,
                  style: AppTextStyles.semiboldH8_16.copyWith(
                    color: AppColors.neutral950,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
        ],
        child,
      ],
    ),
  );
}

/// Status in its colour, with the rejection reason in the same card.
class DetailStatusCard extends StatelessWidget {
  const DetailStatusCard({
    super.key,
    required this.status,
    this.reason,
    this.remarks,
  });

  final String status;
  final String? reason;
  final String? remarks;

  @override
  Widget build(BuildContext context) {
    final normalized = status.toUpperCase();
    final rejected = normalized == 'REJECTED';
    final approved = const {'VERIFIED', 'APPROVED'}.contains(normalized);
    final color = rejected
        ? AppColors.red600
        : approved
        ? AppColors.primary500
        : AppStatusColors.pending;
    final pending = !rejected && !approved;
    final ink = pending ? AppStatusColors.pendingText : color;
    final background = rejected
        ? AppColors.red50
        : approved
        ? AppColors.primary50
        : AppStatusColors.pendingSurface;
    final title = rejected
        ? context.l10n.verificationRejected
        : approved
        ? context.l10n.collectionDetailApproved
        : context.l10n.collectionDetailPending;
    final icon = rejected
        ? Icons.cancel_outlined
        : approved
        ? Icons.verified_outlined
        : Icons.schedule_rounded;
    return StatusAccent(
      color: color,
      radius: 14,
      child: Container(
        key: const Key('collection-detail-status'),
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: pending
                ? AppStatusColors.pendingBorder
                : color.withValues(alpha: 0.35),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 22, color: ink),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyles.semiboldH9_14.copyWith(color: ink),
                  ),
                ),
              ],
            ),
            if (reason?.trim().isNotEmpty == true) ...[
              const SizedBox(height: 10),
              Text(
                context.l10n.collectionDetailReasonForReject,
                style: AppTextStyles.mediumSH9_12.copyWith(
                  color: AppColors.neutral600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                reason!.trim(),
                style: AppTextStyles.semiboldH9_14.copyWith(
                  color: AppColors.neutral950,
                ),
              ),
              if (remarks?.trim().isNotEmpty == true) ...[
                const SizedBox(height: 6),
                Text(
                  '${context.l10n.expenseRejectRemarksLabel}: '
                  '${remarks!.trim()}',
                  style: AppTextStyles.regularB7_14.copyWith(
                    color: AppColors.neutral700,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

/// What was collected, when, and what it is worth, at a glance.
class DetailSummaryCard extends StatelessWidget {
  const DetailSummaryCard({
    super.key,
    required this.channel,
    required this.dateTime,
    required this.itemCount,
    required this.quantities,
    this.totalPrice,
  });

  final String channel;
  final String dateTime;
  final int itemCount;

  /// Collected quantity per unit, e.g. {'KG': 540, 'PCS': 80}.
  final Map<String, double> quantities;
  final double? totalPrice;

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('collection-detail-summary'),
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.primary50, AppColors.primary100],
      ),
      border: Border.all(color: AppColors.primary200),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _Chip(
              icon: SvgPicture.asset(
                CollectionDetailAssets.collectionType,
                width: 16,
                height: 16,
                colorFilter: const ColorFilter.mode(
                  AppColors.primary700,
                  BlendMode.srcIn,
                ),
              ),
              label: channel,
            ),
            _Chip(
              icon: const Icon(
                Icons.event_outlined,
                size: 16,
                color: AppColors.primary700,
              ),
              label: dateTime,
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (totalPrice != null) ...[
          Text(
            context.l10n.collectionDetailTotalPrice,
            style: AppTextStyles.mediumSH9_12.copyWith(
              color: AppColors.neutral600,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              detailMoney(totalPrice!),
              style: AppTextStyles.boldH4_28.copyWith(
                color: AppColors.primary700,
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        Text(
          [
            for (final entry in quantities.entries)
              '${detailQty(entry.value)} ${entry.key}',
            context.l10n.collectionDetailItemCount(itemCount),
          ].join('  ·  '),
          style: AppTextStyles.semiboldH9_14.copyWith(
            color: AppColors.neutral950,
          ),
        ),
      ],
    ),
  );
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label});

  final Widget icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: AppColors.neutral50,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon,
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.semiboldH10_12.copyWith(
              color: AppColors.primary800,
            ),
          ),
        ),
      ],
    ),
  );
}

/// The facts of a collection as label-over-value cells: two to a row on a
/// phone, more on a tablet.
class DetailInfoGrid extends StatelessWidget {
  const DetailInfoGrid({super.key, required this.entries});

  final List<(String label, String value)> entries;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final perRow = constraints.maxWidth >= 900
          ? 4
          : constraints.maxWidth >= 560
          ? 3
          : 2;
      const gap = 12.0;
      final cellWidth = (constraints.maxWidth - gap * (perRow - 1)) / perRow;
      return Wrap(
        spacing: gap,
        runSpacing: 14,
        children: [
          for (final (label, value) in entries)
            SizedBox(
              width: cellWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.mediumSH9_12.copyWith(
                      color: AppColors.neutral500,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    value,
                    style: AppTextStyles.semiboldH9_14.copyWith(
                      color: AppColors.neutral950,
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    },
  );
}

/// A row of small photos; tap one to see it large.
class DetailPhotoStrip extends StatelessWidget {
  const DetailPhotoStrip({
    super.key,
    required this.paths,
    required this.onPhotoTap,
    this.size = 64,
  });

  final List<String> paths;
  final ValueChanged<String> onPhotoTap;
  final double size;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final path in paths)
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onPhotoTap(path),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: size,
              height: size,
              child: CachedAppImage(source: path, fit: BoxFit.cover),
            ),
          ),
        ),
    ],
  );
}

/// One received item: name and rate, its amount, Collected / Verified /
/// Difference side by side, and its photos.
class DetailItemTile extends StatelessWidget {
  const DetailItemTile({
    super.key,
    required this.item,
    required this.thumbnail,
    required this.showPrice,
    required this.onPhotoTap,
  });

  final CollectionItemModel item;
  final String? thumbnail;
  final bool showPrice;
  final ValueChanged<String> onPhotoTap;

  @override
  Widget build(BuildContext context) {
    final unit = detailUnit(item.unitCode);
    final verified = item.verifiedQty;
    final difference = verified == null ? null : verified - item.qty;
    final diffColor = difference == null || difference == 0
        ? AppColors.neutral600
        : difference < 0
        ? AppColors.red600
        : AppColors.primary600;
    final rate = item.rate;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cool200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: thumbnail == null
                      ? const ColoredBox(color: AppColors.cool100)
                      : CachedAppImage(source: thumbnail!, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name ?? '-',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.semiboldH9_14.copyWith(
                        color: AppColors.neutral950,
                      ),
                    ),
                    if (showPrice && rate != null)
                      Text(
                        '${detailMoney(rate)} / $unit',
                        style: AppTextStyles.mediumSH9_12.copyWith(
                          color: AppColors.neutral600,
                        ),
                      ),
                  ],
                ),
              ),
              if (showPrice && item.amount != null) ...[
                const SizedBox(width: 8),
                Text(
                  detailMoney(item.amount!),
                  style: AppTextStyles.boldH8_14.copyWith(
                    color: AppColors.primary600,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.neutral50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  _Stat(
                    label: context.l10n.collectionDetailCollected,
                    value: '${detailQty(item.qty)} $unit',
                  ),
                  const VerticalDivider(width: 1, color: AppColors.cool200),
                  _Stat(
                    label: context.l10n.verificationDetailVerified,
                    value: verified == null
                        ? '—'
                        : '${detailQty(verified)} $unit',
                    color: verified == null ? null : AppColors.primary600,
                  ),
                  const VerticalDivider(width: 1, color: AppColors.cool200),
                  _Stat(
                    label: context.l10n.collectionReceiptDifference,
                    value: difference == null
                        ? '—'
                        : '${difference > 0 ? '+' : ''}'
                              '${detailQty(difference)} $unit',
                    color: diffColor,
                  ),
                ],
              ),
            ),
          ),
          if (item.photoUrls.isNotEmpty) ...[
            const SizedBox(height: 10),
            DetailPhotoStrip(
              paths: item.photoUrls,
              onPhotoTap: onPhotoTap,
              size: 56,
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.mediumSH9_12.copyWith(
              color: AppColors.neutral500,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: AppTextStyles.boldH8_14.copyWith(
                color: color ?? AppColors.neutral950,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Collected, verified and the difference per unit, with the total price.
class DetailWeightTable extends StatelessWidget {
  const DetailWeightTable({
    super.key,
    required this.items,
    required this.totalPrice,
  });

  final List<CollectionItemModel> items;
  final double? totalPrice;

  @override
  Widget build(BuildContext context) {
    final grouped = <String, ({double collected, double? verified})>{};
    for (final item in items) {
      final unit = detailUnit(item.unitCode);
      final current = grouped[unit] ?? (collected: 0.0, verified: 0.0);
      grouped[unit] = (
        collected: current.collected + item.qty,
        verified: current.verified == null || item.verifiedQty == null
            ? null
            : current.verified! + item.verifiedQty!,
      );
    }
    final head = AppTextStyles.mediumSH9_12.copyWith(
      color: AppColors.neutral500,
    );
    final cell = AppTextStyles.semiboldH9_14.copyWith(
      color: AppColors.neutral950,
    );
    TableRow row(List<Widget> cells) => TableRow(
      children: [
        for (final c in cells)
          Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: c),
      ],
    );
    Widget right(String text, TextStyle style) =>
        Text(text, textAlign: TextAlign.right, style: style);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Table(
          columnWidths: const {
            0: FlexColumnWidth(0.8),
            1: FlexColumnWidth(),
            2: FlexColumnWidth(),
            3: FlexColumnWidth(),
          },
          border: const TableBorder(
            horizontalInside: BorderSide(color: AppColors.cool200),
          ),
          children: [
            row([
              Text(context.l10n.collectionDetailUnit, style: head),
              right(context.l10n.collectionDetailCollected, head),
              right(context.l10n.verificationDetailVerified, head),
              right(context.l10n.collectionReceiptDifference, head),
            ]),
            for (final entry in grouped.entries)
              row([
                Text(entry.key, style: cell),
                right(detailQty(entry.value.collected), cell),
                right(
                  entry.value.verified == null
                      ? '—'
                      : detailQty(entry.value.verified!),
                  cell.copyWith(color: AppColors.primary600),
                ),
                right(
                  entry.value.verified == null
                      ? '—'
                      : detailQty(
                          entry.value.verified! - entry.value.collected,
                        ),
                  cell.copyWith(color: AppColors.neutral600),
                ),
              ]),
          ],
        ),
        if (totalPrice != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primary50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.collectionDetailTotalPrice,
                    style: AppTextStyles.semiboldH9_14.copyWith(
                      color: AppColors.primary800,
                    ),
                  ),
                ),
                Text(
                  detailMoney(totalPrice!),
                  style: AppTextStyles.boldH7_16.copyWith(
                    color: AppColors.primary700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
