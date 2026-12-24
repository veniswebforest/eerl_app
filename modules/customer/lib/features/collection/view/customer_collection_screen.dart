import 'package:customer/core/customer_assets.dart';
import 'package:customer/core/customer_format.dart';
import 'package:customer/core/customer_layout.dart';
import 'package:customer/core/widgets/customer_period_chips.dart';
import 'package:customer/core/widgets/customer_share_button.dart';
import 'package:customer/features/collection/model/customer_collection.dart';
import 'package:customer/features/collection/widgets/customer_bar_chart.dart';
import 'package:customer/features/home/model/customer_home_data.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_empty_illustration.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_page_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

/// CS-M01 My collection: what the warehouse approved in the picked period,
/// as a total, bars, kg by item and the milestone. A period with nothing in
/// it shows the empty state.
class CustomerCollectionScreen extends StatefulWidget {
  const CustomerCollectionScreen({
    super.key,
    required this.data,
    required this.onShare,
    this.initialPeriod = CustomerPeriod.month,
  });

  final CustomerHomeData data;
  final CustomerPeriod initialPeriod;

  /// Opens the share card; only offered once a milestone is reached.
  final VoidCallback onShare;

  @override
  State<CustomerCollectionScreen> createState() =>
      _CustomerCollectionScreenState();
}

class _CustomerCollectionScreenState extends State<CustomerCollectionScreen> {
  late var _period = widget.initialPeriod;

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    final data = widget.data;
    final collection = data.collection(_period);
    final milestone = data.milestone;
    final canShare = milestone != null && !collection.isEmpty;
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: CustomerLayout.pageMaxWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: DashboardPageHeader(
                          title: l10n.myCollection,
                          subtitle: data.pickupPointName,
                          onBack: () => Navigator.of(context).maybePop(),
                        ),
                      ),
                      if (canShare) ...[
                        const SizedBox(width: 12),
                        CustomerShareButton(
                          key: const Key('customer-collection-share'),
                          onTap: widget.onShare,
                        ),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: CustomerPeriodChips(
                    periods: CustomerPeriod.values,
                    selected: _period,
                    horizontalPadding: 10,
                    onSelected: (period) => setState(() => _period = period),
                  ),
                ),
                Expanded(
                  child: collection.isEmpty
                      ? const _Empty()
                      : ListView(
                          padding: EdgeInsets.fromLTRB(
                            20,
                            16,
                            20,
                            MediaQuery.paddingOf(context).bottom + 24,
                          ),
                          children: [
                            _Total(collection: collection),
                            if (collection.chart.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              _Chart(collection: collection),
                            ],
                            if (collection.byItem.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              _ByItem(items: collection.byItem),
                            ],
                            if (milestone != null) ...[
                              const SizedBox(height: 16),
                              _MilestoneBanner(
                                milestone: milestone,
                                onShare: widget.onShare,
                              ),
                            ],
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.collection});

  final CustomerCollection collection;

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      radius: 12,
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _title(context),
              style: AppTextStyles.mediumSH8_14.copyWith(
                color: AppColors.neutral700,
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                CustomerFormat.kg(context, collection.totalKg),
                key: const Key('customer-collection-total'),
                maxLines: 1,
                style: AppTextStyles.boldH4_28.copyWith(
                  color: AppColors.neutral950,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              CustomerFormat.summary(context, collection, long: true),
              style: AppTextStyles.mediumSH9_12.copyWith(
                color: AppColors.primary500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// "October 2026", "Wed 21 Oct", "19–25 Oct", "2026".
  String _title(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final from = collection.from, to = collection.to;
    return switch (collection.period) {
      CustomerPeriod.today ||
      CustomerPeriod.yesterday => CustomerFormat.day(context, from),
      CustomerPeriod.week =>
        from.month == to.month
            ? '${from.day}–${DateFormat('d MMM', locale).format(to)}'
            : '${DateFormat('d MMM', locale).format(from)} – '
                  '${DateFormat('d MMM', locale).format(to)}',
      CustomerPeriod.month => CustomerFormat.monthYear(context, from),
      CustomerPeriod.year => '${from.year}',
    };
  }
}

class _Chart extends StatelessWidget {
  const _Chart({required this.collection});

  final CustomerCollection collection;

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    final (title, note) = switch (collection.period) {
      CustomerPeriod.month => (l10n.byWeek, l10n.chartNoteWeek),
      CustomerPeriod.year => (l10n.byMonth, l10n.chartNoteMonth),
      _ => (l10n.byDay, l10n.chartNoteDay),
    };
    final waiting = collection.waitingBarLabel;
    return DashboardCard(
      radius: 12,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.semiboldH8_16.copyWith(
              color: AppColors.neutral600,
            ),
          ),
          const SizedBox(height: 10),
          CustomerBarChart(bars: collection.chart),
          const SizedBox(height: 10),
          Text(
            waiting == null ? note : l10n.chartNoteWaiting(note, waiting),
            style: AppTextStyles.mediumSH9_12.copyWith(
              color: AppColors.captionGrey,
            ),
          ),
        ],
      ),
    );
  }
}

class _ByItem extends StatelessWidget {
  const _ByItem({required this.items});

  final List<CustomerItemKg> items;

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      radius: 12,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            CustomerLocalizations.of(context).byItem,
            style: AppTextStyles.semiboldH8_16.copyWith(
              color: AppColors.neutral600,
            ),
          ),
          for (final item in items)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.tagNeutral)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.mediumSH8_14.copyWith(
                        color: AppColors.neutral900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    CustomerFormat.kg(context, item.kg),
                    style: AppTextStyles.semiboldH9_14.copyWith(
                      color: AppColors.neutral950,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _MilestoneBanner extends StatelessWidget {
  const _MilestoneBanner({required this.milestone, required this.onShare});

  final CustomerMilestone milestone;
  final VoidCallback onShare;

  /// The milestone banner's own pale amber.
  static const _background = Color(0xFFFFF6DC);

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    final next = milestone.next;
    return Container(
      key: const Key('customer-collection-milestone'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _background,
        border: Border.all(color: AppColors.warnBorder),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: AppColors.neutral50,
              shape: BoxShape.circle,
            ),
            child: SvgPicture.asset(
              CustomerAssets.medal,
              width: 24,
              height: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.milestoneRecycled(milestone.reached),
                  style: AppTextStyles.boldH7_16.copyWith(
                    color: AppColors.neutral950,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    l10n.milestoneSince(
                      CustomerFormat.monthYear(context, milestone.since),
                    ),
                    if (next != null) l10n.milestoneNext(next),
                  ].join('\n'),
                  style: AppTextStyles.mediumSH9_12.copyWith(
                    color: AppColors.warnText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          CustomerMilestoneShareButton(
            key: const Key('customer-collection-share-milestone'),
            onTap: onShare,
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppEmptyIllustration(),
            const SizedBox(height: 32),
            Text(
              l10n.nothingCollectedTitle,
              textAlign: TextAlign.center,
              style: AppTextStyles.boldH5_24.copyWith(
                color: AppColors.neutral950,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.nothingCollectedBody,
              textAlign: TextAlign.center,
              style: AppTextStyles.mediumSH8_14.copyWith(
                color: AppColors.neutral700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
