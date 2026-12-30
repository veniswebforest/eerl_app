import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'home_assets.dart';
import 'home_styles.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/local_data/presentation/local_query_controller.dart';
import 'package:eerl_app/core/utils/collection_quantity_formatter.dart';

/// One-row summary section showing today's collection stats.
class TodaysSummary extends StatefulWidget {
  const TodaysSummary({
    super.key,
    this.onCollectedTap,
    this.onVerifiedTap,
    this.onTransfersTap,
    this.onWalletTap,
  });

  /// Each figure opens the list behind it: today's collections, today's
  /// verified ones, transfer requests and the wallet.
  final VoidCallback? onCollectedTap;
  final VoidCallback? onVerifiedTap;
  final VoidCallback? onTransfersTap;
  final VoidCallback? onWalletTap;

  @override
  State<TodaysSummary> createState() => _TodaysSummaryState();
}

class _TodaysSummaryState extends State<TodaysSummary> {
  bool _isSummaryVisible = true;
  int _bootstrapRevision = -1;
  late final LocalQueryController<
    ({AgentHomeSummaryModel summary, WalletSummaryModel wallet})
  >
  _controller;

  @override
  void initState() {
    super.initState();
    _controller = LocalQueryController(() async {
      final values = await Future.wait([
        EerlLocalRepository.instance.getAgentHomeSummary(),
        EerlLocalRepository.instance.getWalletSummary(),
      ]);
      return (
        summary: values[0] as AgentHomeSummaryModel,
        wallet: values[1] as WalletSummaryModel,
      );
    }, reloadOn: EerlLocalRepository.instance.collectionChanges)..load();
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
        final summary = _controller.data?.summary;
        final wallet = _controller.data?.wallet;
        final collectedValue = formatCollectionQuantity(
          kilograms: summary?.collectedKg ?? 0,
          pieces: summary?.collectedPcs ?? 0,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.todaysSummary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: HomeStyles.sectionTitle,
                  ),
                ),
                Semantics(
                  button: true,
                  toggled: _isSummaryVisible,
                  label: _isSummaryVisible
                      ? context.l10n.hideTodaysSummary
                      : context.l10n.showTodaysSummary,
                  child: Tooltip(
                    message: _isSummaryVisible
                        ? context.l10n.hideTodaysSummary
                        : context.l10n.showTodaysSummary,
                    child: InkWell(
                      key: const Key('home-toggle-todays-summary'),
                      onTap: () => setState(
                        () => _isSummaryVisible = !_isSummaryVisible,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: SvgPicture.asset(
                          _isSummaryVisible
                              ? HomeAssets.summaryHide
                              : HomeAssets.summaryView,
                          width: 28,
                          height: 28,
                          colorFilter: ColorFilter.mode(
                            AppColors.primary500,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: _isSummaryVisible
                  ? Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Builder(
                        builder: (context) {
                          final cards = [
                            SummaryCard(
                              key: const Key('home-collected-summary-card'),
                              iconAsset: HomeAssets.collected,
                              iconColor: AppColors.orchid,
                              iconBg: AppColors.orchidLight,
                              label: context.l10n.collectedToday,
                              value: collectedValue,
                              valueColor: AppColors.orchid,
                              onTap: widget.onCollectedTap,
                            ),
                            SummaryCard(
                              key: const Key('home-verified-summary-card'),
                              iconAsset: HomeAssets.verified,
                              iconColor: AppColors.primary500,
                              iconBg: AppColors.primary100,
                              label: context.l10n.verifiedEntries,
                              value: '${summary?.verifiedEntries ?? 0}',
                              valueColor: AppColors.primary500,
                              onTap: widget.onVerifiedTap,
                            ),
                            SummaryCard(
                              key: const Key('home-transfers-summary-card'),
                              iconAsset: HomeAssets.transfer,
                              iconColor: AppColors.secondary500,
                              iconBg: AppColors.secondary100,
                              label: context.l10n.transferRequests,
                              value: '${summary?.transferRequests ?? 0}',
                              valueColor: AppColors.secondary500,
                              onTap: widget.onTransfersTap,
                            ),
                            SummaryCard(
                              key: const Key('home-wallet-summary-card'),
                              iconAsset: HomeAssets.wallet,
                              iconColor: AppColors.primary500,
                              iconBg: AppColors.primary100,
                              label: context.l10n.walletBalance,
                              value: context.l10n.walletAmount(
                                (wallet?.balanceNow ?? 0).toStringAsFixed(2),
                              ),
                              valueColor: AppColors.primary500,
                              onTap: widget.onWalletTap,
                            ),
                          ];
                          // The four figures in one row; IntrinsicHeight
                          // evens their heights.
                          return IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final (i, card) in cards.indexed) ...[
                                  if (i > 0) const SizedBox(width: 8),
                                  Expanded(child: card),
                                ],
                              ],
                            ),
                          );
                        },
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

/// Individual stat card used inside [TodaysSummary].
class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.iconAsset,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.value,
    required this.valueColor,
    this.onTap,
  });

  final String iconAsset;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final String value;
  final Color valueColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [HomeStyles.cardShadow],
      ),
      child: Material(
        color: AppColors.neutral50,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 10),
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    // A light tint of the icon's own colour.
                    color: iconColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SvgPicture.asset(
                    iconAsset,
                    width: 20,
                    height: 20,
                    colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                  ),
                ),
                const SizedBox(height: 4),
                // Kg + pieces and rupees can be long: they shrink to fit. The
                // line keeps its full height, so the labels stay level.
                SizedBox(
                  width: double.infinity,
                  height: 28,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      value,
                      maxLines: 3,
                      style: AppTextStyles.boldH7_16.copyWith(
                        color: valueColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                // A short label sits in the middle of the room a longer one takes,
                // so the icons and figures of the row stay level.
                Expanded(
                  child: Center(
                    child: Text(
                      label,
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
          ),
        ),
      ),
    );
  }
}
