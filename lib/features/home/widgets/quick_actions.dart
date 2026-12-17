import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/local_data/presentation/local_query_controller.dart';
import 'home_assets.dart';
import 'home_module_grid.dart';
import 'home_styles.dart';

/// Agent Quick Actions section matching the AG-M01 home-screen design.
class QuickActions extends StatefulWidget {
  const QuickActions({
    super.key,
    required this.onTasksTap,
    required this.onLogExpenseTap,
    this.onTransfersTap,
    this.onRequestsTap,
    this.onReceiptsTap,
    this.onRagpickersTap,
    this.onMaterialsTap,
    this.onEndMyDayTap,
    this.taskLoader,
  });

  final Future<void> Function() onTasksTap;
  final VoidCallback onLogExpenseTap;

  /// More main modules for the grid; a tile shows only when it has a tap.
  final VoidCallback? onTransfersTap;
  final VoidCallback? onRequestsTap;
  final VoidCallback? onReceiptsTap;
  final VoidCallback? onRagpickersTap;
  final VoidCallback? onMaterialsTap;
  final VoidCallback? onEndMyDayTap;
  final Future<List<TaskModel>> Function()? taskLoader;

  @override
  State<QuickActions> createState() => _QuickActionsState();
}

class _QuickActionsState extends State<QuickActions> {
  late final LocalQueryController<List<TaskModel>> _tasksController;
  int _bootstrapRevision = -1;

  @override
  void initState() {
    super.initState();
    _tasksController = LocalQueryController(
      widget.taskLoader ?? () => EerlLocalRepository.instance.getTasks(),
    )..load();
    _bootstrapRevision = BootstrapSyncService.instance.revision;
    BootstrapSyncService.instance.addListener(_reloadAfterBootstrap);
  }

  void _reloadAfterBootstrap() {
    final revision = BootstrapSyncService.instance.revision;
    if (revision == _bootstrapRevision) return;
    _bootstrapRevision = revision;
    _tasksController.load();
  }

  Future<void> _openTasks() async {
    await widget.onTasksTap();
    await _tasksController.load();
  }

  @override
  void dispose() {
    BootstrapSyncService.instance.removeListener(_reloadAfterBootstrap);
    _tasksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const icons = 'assets/icons/home';
    const supervisorIcons = 'assets/icons/home/supervisor/drawer';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.quickActions, style: HomeStyles.sectionTitle),
        const SizedBox(height: 10),
        // The agent's main modules, four to a row, the same grid as the
        // supervisor's: pending tasks carry their count as a badge.
        ListenableBuilder(
          listenable: _tasksController,
          builder: (context, _) {
            final pendingCount = _tasksController.data
                ?.where(
                  (task) => const {
                    'OPEN',
                    'PENDING',
                  }.contains(task.status.trim().toUpperCase()),
                )
                .length;
            return HomeModuleGrid(
              modules: [
                HomeModuleData(
                  key: const Key('home-pending-task-card'),
                  label: context.l10n.myTasks,
                  icon: HomeAssets.pendingTaskHourglass,
                  color: AppColors.orange,
                  badge: pendingCount,
                  badgeKey: const Key('agent-pending-task-count'),
                  onTap: _openTasks,
                ),
                HomeModuleData(
                  key: const Key('home-wallet-expense-card'),
                  label: context.l10n.walletLogExpense,
                  icon: HomeAssets.walletExpense,
                  color: AppColors.primary500,
                  onTap: widget.onLogExpenseTap,
                ),
                if (widget.onTransfersTap != null)
                  HomeModuleData(
                    key: const Key('home-transfers-card'),
                    label: context.l10n.transferRequests,
                    icon: '$icons/drawer_transfer_requests.svg',
                    color: AppColors.secondary500,
                    onTap: widget.onTransfersTap!,
                  ),
                if (widget.onRequestsTap != null)
                  HomeModuleData(
                    key: const Key('home-requests-card'),
                    label: context.l10n.drawerRequests,
                    icon: '$supervisorIcons/tasks_requests.svg',
                    color: AppColors.yellow600,
                    onTap: widget.onRequestsTap!,
                  ),
                if (widget.onReceiptsTap != null)
                  HomeModuleData(
                    key: const Key('home-receipts-card'),
                    label: context.l10n.drawerReceipts,
                    icon: '$icons/drawer_receipts.svg',
                    color: AppColors.purple,
                    onTap: widget.onReceiptsTap!,
                  ),
                if (widget.onRagpickersTap != null)
                  HomeModuleData(
                    key: const Key('home-ragpickers-card'),
                    label: context.l10n.drawerRagpickerDirectory,
                    icon: '$supervisorIcons/ragpicker.svg',
                    color: AppColors.primary500,
                    onTap: widget.onRagpickersTap!,
                  ),
                if (widget.onMaterialsTap != null)
                  HomeModuleData(
                    key: const Key('home-materials-card'),
                    label: context.l10n.drawerConfigureMaterials,
                    icon: '$icons/drawer_material_list.svg',
                    color: AppColors.orchid,
                    onTap: widget.onMaterialsTap!,
                  ),
                if (widget.onEndMyDayTap != null)
                  HomeModuleData(
                    key: const Key('home-end-my-day-button'),
                    label: context.l10n.endMyDay,
                    icon: HomeAssets.dayClosure,
                    color: AppColors.secondary500,
                    onTap: widget.onEndMyDayTap!,
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Reusable action card used inside [QuickActions].
class QuickActionCard extends StatelessWidget {
  const QuickActionCard({
    super.key,
    this.iconAsset,
    this.iconData,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onTap,
    this.badge,
    this.badgeKey,
    this.titleStyle,
    this.subtitleStyle,
    this.iconWidth = 24,
    this.iconHeight = 24,
    this.height,
  });

  final String? iconAsset;
  final IconData? iconData;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback onTap;
  final String? badge;
  final Key? badgeKey;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;
  final double iconWidth;
  final double iconHeight;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            height: height,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.neutral50,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1F000000),
                  blurRadius: 5,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: height == null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _titleRow(),
                      const SizedBox(height: 8),
                      _subtitle(),
                      const SizedBox(height: 16),
                      _button(),
                    ],
                  )
                : Stack(
                    children: [
                      Positioned(
                        left: 0,
                        right: badge == null ? 0 : 36,
                        top: 0,
                        child: _titleRow(),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 48,
                        child: _subtitle(),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: _button(),
                      ),
                    ],
                  ),
          ),
          if (badge != null)
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                key: badgeKey,
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppStatusColors.pending,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  badge!,
                  style: AppTextStyles.semiboldH8_16.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _titleRow() => Row(
    children: [
      Container(
        width: 40,
        height: 40,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconBg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: iconAsset != null
            ? Center(
                child: SvgPicture.asset(
                  iconAsset!,
                  width: iconWidth,
                  height: iconHeight,
                ),
              )
            : Icon(iconData, size: 24, color: iconColor),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style:
              titleStyle ??
              AppTextStyles.semiboldH7_18.copyWith(color: AppColors.neutral950),
        ),
      ),
    ],
  );

  Widget _subtitle() => Text(
    subtitle,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style:
        subtitleStyle ??
        AppTextStyles.mediumSH8_14.copyWith(color: AppColors.neutral700),
  );

  Widget _button() => SizedBox(
    width: double.infinity,
    height: 52,
    child: ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary500,
        foregroundColor: AppColors.neutral50,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 0,
        textStyle: AppTextStyles.boldH7_16,
      ),
      child: Text(buttonLabel),
    ),
  );
}
