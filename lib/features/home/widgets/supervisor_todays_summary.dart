import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/router/app_routes.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'home_assets.dart';
import 'home_styles.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/local_data/presentation/local_query_controller.dart';
import 'package:eerl_app/features/stock/model/stock_totals.dart';

class SupervisorTodaysSummary extends StatefulWidget {
  const SupervisorTodaysSummary({
    super.key,
    this.onAgentsTap,
    this.onTransfersTap,
    this.onStockTap,
    this.onPendingExpensesTap,
  });

  /// Each figure opens the list behind it. Active agents opens Agent status
  /// when nothing else is given.
  final VoidCallback? onAgentsTap;
  final VoidCallback? onTransfersTap;
  final VoidCallback? onStockTap;
  final VoidCallback? onPendingExpensesTap;

  @override
  State<SupervisorTodaysSummary> createState() =>
      _SupervisorTodaysSummaryState();
}

class _SupervisorTodaysSummaryState extends State<SupervisorTodaysSummary> {
  /// Shown until the figures are read: a dash, not a 0 that is not true.
  static const _loading = '—';

  static String _count(int? value) => value == null ? _loading : '$value';

  bool _isVisible = true;
  int _bootstrapRevision = -1;
  late final LocalQueryController<SupervisorHomeSummaryModel> _controller;

  @override
  void initState() {
    super.initState();
    _controller = LocalQueryController(
      EerlLocalRepository.instance.getSupervisorHomeSummary,
    )..load();
    _bootstrapRevision = BootstrapSyncService.instance.revision;
    BootstrapSyncService.instance.addListener(_reloadAfterBootstrap);
    EerlLocalRepository.instance.activeCenterNotifier.addListener(
      _reloadAfterCenterChange,
    );
  }

  void _reloadAfterCenterChange() {
    if (mounted) _controller.load();
  }

  void _reloadAfterBootstrap() {
    final revision = BootstrapSyncService.instance.revision;
    if (revision == _bootstrapRevision) return;
    _bootstrapRevision = revision;
    _controller.load();
  }

  @override
  void dispose() {
    EerlLocalRepository.instance.activeCenterNotifier.removeListener(
      _reloadAfterCenterChange,
    );
    BootstrapSyncService.instance.removeListener(_reloadAfterBootstrap);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final summary = _controller.data;
        final items = [
          _SupervisorSummaryItem(
            icon: HomeAssets.supervisorActiveAgents,
            iconBackground: AppColors.secondary100,
            label: context.l10n.supervisorActiveAgents,
            value: TextSpan(text: _count(summary?.activeAgents)),
            valueColor: AppColors.secondary500,
            tileKey: 'supervisor-summary-agents',
            onTap:
                widget.onAgentsTap ?? () => context.push(AppRoutes.agentStatus),
          ),
          _SupervisorSummaryItem(
            icon: HomeAssets.supervisorTransportsDone,
            iconBackground: AppColors.orchidLight,
            label: context.l10n.supervisorTransportsDone,
            value: summary == null
                ? TextSpan(
                    text: _loading,
                    style: TextStyle(color: AppColors.orchid),
                  )
                : TextSpan(
                    children: [
                      TextSpan(
                        text: '${summary.transfersDone}',
                        style: TextStyle(color: AppColors.orchid),
                      ),
                      TextSpan(
                        text: '/${summary.totalTransfers}',
                        style: TextStyle(color: AppColors.neutral700),
                      ),
                    ],
                  ),
            valueColor: AppColors.orchid,
            tileKey: 'supervisor-summary-transfers',
            onTap: widget.onTransfersTap,
          ),
          _SupervisorSummaryItem(
            icon: HomeAssets.supervisorTotalStocks,
            iconBackground: AppColors.purpleLight,
            label: context.l10n.supervisorTotalStocks,
            value: TextSpan(
              text: summary == null
                  ? _loading
                  : StockTotals.labelOf(summary.stockByUnit),
            ),
            valueColor: AppColors.purple,
            tileKey: 'supervisor-summary-stock',
            onTap: widget.onStockTap,
          ),
          _SupervisorSummaryItem(
            icon: HomeAssets.supervisorPendingExpenses,
            iconBackground: AppStatusColors.pendingSoft,
            label: context.l10n.supervisorPendingExpenses,
            value: TextSpan(text: _count(summary?.pendingExpenses)),
            valueColor: AppStatusColors.pendingText,
            tileKey: 'supervisor-summary-pending-expenses',
            onTap: widget.onPendingExpensesTap,
          ),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.todaysSummary,
                    style: HomeStyles.sectionTitle,
                  ),
                ),
                Semantics(
                  button: true,
                  toggled: _isVisible,
                  label: _isVisible
                      ? context.l10n.hideTodaysSummary
                      : context.l10n.showTodaysSummary,
                  child: Tooltip(
                    message: _isVisible
                        ? context.l10n.hideTodaysSummary
                        : context.l10n.showTodaysSummary,
                    child: InkWell(
                      key: const Key('supervisor-toggle-todays-summary'),
                      onTap: () => setState(() => _isVisible = !_isVisible),
                      borderRadius: BorderRadius.circular(20),
                      child: SvgPicture.asset(
                        _isVisible
                            ? HomeAssets.supervisorSummaryEye
                            : HomeAssets.summaryHide,
                        key: ValueKey(
                          _isVisible
                              ? 'supervisor-summary-visible-icon'
                              : 'supervisor-summary-hidden-icon',
                        ),
                        width: 28,
                        height: 28,
                        colorFilter: const ColorFilter.mode(
                          AppColors.primary500,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              alignment: Alignment.topCenter,
              child: _isVisible
                  ? Padding(
                      padding: const EdgeInsets.only(top: 10),
                      // The four figures in one row, so the day is seen at
                      // a glance; IntrinsicHeight evens their heights.
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final (i, item) in items.indexed) ...[
                              if (i > 0) const SizedBox(width: 8),
                              Expanded(
                                child: _SupervisorSummaryCard(
                                  key: item.tileKey == null
                                      ? null
                                      : Key(item.tileKey!),
                                  item: item,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        );
      },
    );
  }
}

class _SupervisorSummaryItem {
  const _SupervisorSummaryItem({
    required this.icon,
    required this.iconBackground,
    required this.label,
    required this.value,
    required this.valueColor,
    this.tileKey,
    this.onTap,
  });

  final String? tileKey;
  final String icon;
  final Color iconBackground;
  final String label;
  final InlineSpan value;
  final Color valueColor;
  final VoidCallback? onTap;
}

/// One figure: icon, value and a short label, stacked so four fit a row.
class _SupervisorSummaryCard extends StatelessWidget {
  const _SupervisorSummaryCard({super.key, required this.item});

  final _SupervisorSummaryItem item;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 6),
      decoration: BoxDecoration(
        color: AppColors.neutral50,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [HomeStyles.cardShadow],
      ),
      child: Column(
        children: [
          Container(
            width: 28,
            height: 28,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              // The icon in its figure's colour, on a light tint of it.
              color: item.valueColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: SvgPicture.asset(
              item.icon,
              colorFilter: ColorFilter.mode(item.valueColor, BlendMode.srcIn),
            ),
          ),
          const SizedBox(height: 4),
          // Stock in kg and pieces can be long: it shrinks to fit the tile. The line
          // keeps its full height, so every label starts at the same place.
          SizedBox(
            width: double.infinity,
            height: 24,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text.rich(
                item.value,
                maxLines: 2,
                style: AppTextStyles.boldH6_20.copyWith(color: item.valueColor),
              ),
            ),
          ),
          const SizedBox(height: 4),
          // A short label sits in the middle of the room a longer one takes,
          // so the icons and figures of the row stay level.
          Expanded(
            child: Center(
              child: Text(
                item.label,
                maxLines: 3,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.mediumSH9_12.copyWith(
                  color: AppColors.neutral900,
                  height: 1.1,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (item.onTap != null) {
      return Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: item.onTap,
          borderRadius: BorderRadius.circular(14),
          child: card,
        ),
      );
    }
    return card;
  }
}
