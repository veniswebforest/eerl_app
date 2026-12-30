import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/router/app_routes.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/features/home/widgets/zone_selector.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/local_data/presentation/local_query_controller.dart';
import 'package:eerl_app/features/notifications/widgets/app_notification_bell.dart';
import 'package:eerl_app/shared/widgets/app_screen_header.dart';
import '../model/stock_item.dart';
import '../model/stock_totals.dart';
import '../widgets/stock_stage_card.dart';
import 'package:eerl_app/core/theme/app_layout.dart';

class FacilityStockScreen extends StatefulWidget {
  const FacilityStockScreen({super.key});

  @override
  State<FacilityStockScreen> createState() => _FacilityStockScreenState();
}

class _FacilityStockScreenState extends State<FacilityStockScreen> {
  String? _centerId;
  late final LocalQueryController<
    ({List<CenterModel> centers, List<StockModel> stock})
  >
  _controller;
  int _bootstrapRevision = -1;

  @override
  void initState() {
    super.initState();
    _controller = LocalQueryController(() async {
      _centerId ??= await EerlLocalRepository.instance.activeCenterId;
      final values = await Future.wait([
        EerlLocalRepository.instance.getCenters(),
        EerlLocalRepository.instance.getStock(centerId: _centerId),
      ]);
      return (
        centers: values[0] as List<CenterModel>,
        stock: values[1] as List<StockModel>,
      );
    })..load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final revision = BootstrapSyncService.instance.revision;
    if (_bootstrapRevision >= 0 && revision != _bootstrapRevision) {
      _controller.load();
    }
    _bootstrapRevision = revision;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.backgroundColor,
    child: SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          // The side margins are inside the list, so the page itself is as
          // wide as on the other tabs.
          constraints: const BoxConstraints(
            maxWidth:
                AppLayout.pageMaxWidth +
                2 * AppScreenHeaderMetrics.horizontalInset,
          ),
          child: ListenableBuilder(
            listenable: _controller,
            builder: (context, _) {
              if (_controller.isLoading && !_controller.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final data = _controller.data;
              final centers = data?.centers ?? const <CenterModel>[];
              final stock = data?.stock ?? const <StockModel>[];
              return ListView(
                key: const PageStorageKey('facility-stock-scroll'),
                padding: const EdgeInsets.fromLTRB(
                  AppScreenHeaderMetrics.horizontalInset,
                  AppScreenHeaderMetrics.tabTopInset,
                  AppScreenHeaderMetrics.horizontalInset,
                  112,
                ),
                children: [
                  AppScreenHeader(
                    title: context.l10n.stockTitle,
                    subtitle: context.l10n.stockSubtitle,
                    actions: const [
                      AppNotificationBell(
                        key: Key('profile-notification-button'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (centers.isNotEmpty)
                    ZoneSelector(
                      key: ValueKey(_centerId),
                      initialLabel: centers
                          .firstWhere(
                            (center) => center.id == _centerId,
                            orElse: () => centers.first,
                          )
                          .name,
                      options: centers.map((center) => center.name).toList(),
                      onSelected: (index) async {
                        _centerId = centers[index].id;
                        await EerlLocalRepository.instance.selectCenter(
                          _centerId!,
                        );
                        _controller.load();
                      },
                    ),
                  const SizedBox(height: 24),
                  Text(
                    context.l10n.stockStageOverview,
                    style: AppTextStyles.semiboldH7_18,
                  ),
                  const SizedBox(height: 16),
                  ..._stageCards(context, stock),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );

  List<Widget> _stageCards(BuildContext context, List<StockModel> stock) {
    final definitions = <(String, StockStage, String, String, Color, Color)>[
      (
        'RM',
        StockStage.rawMaterial,
        context.l10n.stockRawMaterial,
        'assets/icons/stock_stage_rm.svg',
        AppColors.purple,
        AppColors.purpleLight,
      ),
      (
        'SRM',
        StockStage.sortedRawMaterial,
        context.l10n.stockSortedRawMaterial,
        'assets/icons/stock_stage_srm.svg',
        AppColors.secondary500,
        AppColors.secondary100,
      ),
      (
        'WIP',
        StockStage.workInProgress,
        context.l10n.stockWorkInProgress,
        'assets/icons/stock_stage_wip.svg',
        AppColors.orchid,
        AppColors.orchidLight,
      ),
      (
        'FG',
        StockStage.finishedGoods,
        context.l10n.stockFinishedGoods,
        'assets/icons/stock_stage_fg.svg',
        AppColors.orange,
        AppColors.orangeLight,
      ),
    ];
    return [
      for (final definition in definitions) ...[
        Builder(
          builder: (_) {
            final rows = stock
                .where((row) => row.stage.toUpperCase() == definition.$1)
                .toList(growable: false);
            return StockStageCard(
              code: definition.$1,
              description: definition.$3,
              totals: StockTotals.perUnit(rows),
              itemCount: '${rows.length}',
              icon: definition.$4,
              foreground: definition.$5,
              iconBackground: definition.$6,
              onTap: () => context.push<void>(
                AppRoutes.stockDetail,
                extra: definition.$2,
              ),
            );
          },
        ),
        const SizedBox(height: 16),
      ],
    ];
  }
}
