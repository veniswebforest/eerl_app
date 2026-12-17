import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/local_data/presentation/local_query_controller.dart';
import 'package:eerl_app/shared/widgets/app_screen_header.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';
import '../model/stock_item.dart';
import '../widgets/stock_material_card.dart';
import 'package:eerl_app/core/theme/app_layout.dart';

class StockDetailScreen extends StatefulWidget {
  const StockDetailScreen({
    super.key,
    required this.stage,
    this.stockLoader,
    this.centerNameLoader,
    this.lastSyncedLoader,
    this.clock,
  });

  final StockStage stage;
  final Future<List<StockModel>> Function(String stage)? stockLoader;
  final Future<String?> Function()? centerNameLoader;

  /// When the stock figures were last brought up to date (ISO-8601 UTC).
  final Future<String?> Function()? lastSyncedLoader;
  final DateTime Function()? clock;
  @override
  State<StockDetailScreen> createState() => _StockDetailScreenState();
}

class _StockDetailScreenState extends State<StockDetailScreen> {
  late final LocalQueryController<List<StockModel>> _controller;
  String? _activeCenterName;
  DateTime? _lastSyncedAt;

  String get _stage => switch (widget.stage) {
    StockStage.rawMaterial => 'RM',
    StockStage.sortedRawMaterial => 'SRM',
    StockStage.workInProgress => 'WIP',
    StockStage.finishedGoods => 'FG',
  };

  String _title(BuildContext context) => switch (widget.stage) {
    StockStage.rawMaterial => context.l10n.stockRmDetail,
    StockStage.sortedRawMaterial => context.l10n.stockSrmDetail,
    StockStage.workInProgress => context.l10n.stockWipDetail,
    StockStage.finishedGoods => context.l10n.stockFgDetail,
  };

  @override
  void initState() {
    super.initState();
    _controller = LocalQueryController(
      () =>
          widget.stockLoader?.call(_stage) ??
          EerlLocalRepository.instance.getStock(stage: _stage),
    )..load();
    _loadActiveCenterName();
    _loadLastSynced();
  }

  Future<void> _loadLastSynced() async {
    String? raw;
    try {
      raw =
          await (widget.lastSyncedLoader?.call() ??
              AppDatabase.instance.getSyncMeta('last_bootstrap_at'));
    } on Object {
      // Without a sync time the cards simply show no "ago" label.
      return;
    }
    final parsed = raw == null ? null : DateTime.tryParse(raw);
    if (!mounted || parsed == null) return;
    setState(() => _lastSyncedAt = parsed);
  }

  Future<void> _loadActiveCenterName() async {
    final name =
        await (widget.centerNameLoader?.call() ?? _readActiveCenterName());
    if (!mounted) return;
    setState(() => _activeCenterName = name);
  }

  Future<String?> _readActiveCenterName() async {
    final repository = EerlLocalRepository.instance;
    final centerId = await repository.activeCenterId;
    if (centerId == null || centerId.isEmpty) return null;
    return (await repository.getCenter(centerId))?.name;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.backgroundColor,
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppLayout.pageMaxWidth),
          child: ListenableBuilder(
            listenable: _controller,
            builder: (context, _) {
              final items = _controller.data ?? const <StockModel>[];
              final centerName =
                  items.firstOrNull?.centerName?.trim().isNotEmpty == true
                  ? items.first.centerName
                  : _activeCenterName;
              final loading = _controller.isLoading && !_controller.hasData;
              return CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      20,
                      AppScreenHeaderMetrics.topInset,
                      20,
                      0,
                    ),
                    sliver: SliverList.list(
                      children: [
                        AppDetailHeader(
                          title: _title(context),
                          subtitle: centerName?.trim().isNotEmpty == true
                              ? context.l10n.stockCenterName(centerName!)
                              : null,
                          backKey: const Key('stock-detail-back'),
                        ),
                        const SizedBox(height: 16),
                        if (!loading && items.isNotEmpty) ...[
                          AppDetailHero(
                            icon: Icons.inventory_2_outlined,
                            label: context.l10n.supervisorTotalStocks,
                            value: _totals(items),
                            chips: [
                              AppDetailChip(
                                icon: Icons.category_outlined,
                                label: context.l10n.collectionDetailItemCount(
                                  items.length,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],
                      ],
                    ),
                  ),
                  if (loading)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (items.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: _StockEmptyState(),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      sliver: SliverList.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return StockMaterialCard(
                            item: item,
                            fallbackImage: _fallbackImage(item, index),
                            updatedLabel: _lastSyncedAt == null
                                ? null
                                : StockMaterialCard.agoLabel(
                                    _lastSyncedAt!,
                                    (widget.clock ?? DateTime.now)(),
                                  ),
                          );
                        },
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );

  /// The stage's total per unit, e.g. "3,080.00 KG" or "980.00 KG · 40 PCS".
  String _totals(List<StockModel> items) {
    final totals = <String, double>{};
    for (final item in items) {
      final unit = item.unitCode?.trim().isNotEmpty == true
          ? item.unitCode!.trim()
          : 'KG';
      totals[unit] = (totals[unit] ?? 0) + item.qty;
    }
    final format = NumberFormat('#,##0.00');
    return [
      for (final entry in totals.entries)
        '${format.format(entry.value)} ${entry.key}',
    ].join(' · ');
  }

  String _fallbackImage(StockModel item, int index) {
    final name = (item.name ?? item.itemId).toLowerCase();
    if (name.contains('pet')) {
      return 'packages/pickup_supervisor/assets/images/driver/pickup/pet_empty.png';
    }
    if (name.contains('hdpe') ||
        name.contains('rigid') ||
        name.contains('pipe')) {
      return 'assets/images/stock/rm_1.png';
    }
    if (name.contains('metal')) return 'assets/images/stock/rm_3.png';
    if (name.contains('glass')) return 'assets/images/stock/rm_4.png';
    if (name.contains('paper') || name.contains('cardboard')) {
      return 'assets/images/stock/rm_5.png';
    }
    return const [
      'assets/images/stock/rm_1.png',
      'packages/pickup_supervisor/assets/images/driver/pickup/pet_empty.png',
      'assets/images/stock/rm_3.png',
      'assets/images/stock/rm_4.png',
      'assets/images/stock/rm_5.png',
    ][index % 5];
  }
}

class _StockEmptyState extends StatelessWidget {
  const _StockEmptyState();

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(
          'assets/images/tasks/empty.svg',
          width: 213,
          height: 236,
        ),
        const SizedBox(height: 16),
        Text(
          context.l10n.stockEmptyMessage,
          style: AppTextStyles.semiboldH8_16.copyWith(
            color: AppColors.neutral400,
          ),
        ),
      ],
    ),
  );
}
