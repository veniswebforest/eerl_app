import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/local_data/presentation/local_query_controller.dart';
import 'package:eerl_app/features/tasks/model/task_list_item.dart';
import 'home_assets.dart';
import 'home_module_grid.dart';
import '../model/role_modules.dart';
import 'home_styles.dart';

class SupervisorQuickActions extends StatefulWidget {
  const SupervisorQuickActions({
    super.key,
    required this.onAssignTaskTap,
    required this.onAgentsStatusTap,
    required this.onCheckStockTap,
    required this.onApprovalsTap,
    this.onTasksTap,
    this.onVerificationTap,
    this.onTransfersTap,
    this.onRequestsTap,
    this.onMrfPeopleTap,
    this.onRagpickersTap,
    this.taskLoader,
    this.expenseLoader,
    this.summaryLoader,
    this.modules = const RoleModules.all(),
  });

  final Future<void> Function() onAssignTaskTap;
  final VoidCallback onAgentsStatusTap;
  final VoidCallback onCheckStockTap;
  final Future<void> Function() onApprovalsTap;

  /// Opens the task list on the tab of the tapped count: Pending opens Open,
  /// Completed opens Closed. Without it the counts are not tappable.
  final Future<void> Function(TaskListStatus status)? onTasksTap;

  /// More main modules for the grid; a tile shows only when it has a tap.
  final VoidCallback? onVerificationTap;
  final VoidCallback? onTransfersTap;
  final VoidCallback? onRequestsTap;
  final VoidCallback? onMrfPeopleTap;
  final VoidCallback? onRagpickersTap;
  final Future<List<TaskModel>> Function()? taskLoader;
  final Future<List<ExpenseModel>> Function()? expenseLoader;

  /// What waits at the chosen centre, for the badges on the tiles.
  final Future<SupervisorHomeSummaryModel> Function()? summaryLoader;

  /// The modules the office allows this role: a tile it does not hold is
  /// not shown.
  final RoleModules modules;

  @override
  State<SupervisorQuickActions> createState() => _SupervisorQuickActionsState();
}

class _SupervisorQuickActionsState extends State<SupervisorQuickActions> {
  late final LocalQueryController<List<TaskModel>> _tasksController;
  late final LocalQueryController<List<ExpenseModel>> _expensesController;
  late final LocalQueryController<SupervisorHomeSummaryModel>
  _summaryController;
  int _bootstrapRevision = -1;

  @override
  void initState() {
    super.initState();
    // All three are the chosen centre's, so they read again when it changes
    // (the counts kept the other centre's numbers).
    final centre = EerlLocalRepository.instance.activeCenterNotifier;
    _tasksController = LocalQueryController(
      widget.taskLoader ??
          () => EerlLocalRepository.instance.getTasks(supervisor: true),
      reloadOn: centre,
    )..load();
    _expensesController = LocalQueryController(
      widget.expenseLoader ??
          () => EerlLocalRepository.instance.getExpenses(supervisor: true),
      reloadOn: centre,
    )..load();
    _summaryController = LocalQueryController(
      widget.summaryLoader ??
          EerlLocalRepository.instance.getSupervisorHomeSummary,
      reloadOn: centre,
    );
    // In a test that gives its own tasks and expenses there is no database
    // to count from.
    if (widget.summaryLoader != null ||
        (widget.taskLoader == null && widget.expenseLoader == null)) {
      _summaryController.load();
    }
    _bootstrapRevision = BootstrapSyncService.instance.revision;
    BootstrapSyncService.instance.addListener(_reloadAfterBootstrap);
  }

  void _reloadAfterBootstrap() {
    final revision = BootstrapSyncService.instance.revision;
    if (revision == _bootstrapRevision) return;
    _bootstrapRevision = revision;
    _tasksController.load();
    _expensesController.load();
    if (_summaryController.hasData) _summaryController.load();
  }

  @override
  void dispose() {
    _summaryController.dispose();
    BootstrapSyncService.instance.removeListener(_reloadAfterBootstrap);
    _tasksController.dispose();
    _expensesController.dispose();
    super.dispose();
  }

  Future<void> _openAssignTask() async {
    await widget.onAssignTaskTap();
    await _tasksController.load();
  }

  Future<void> _openTasks(TaskListStatus status) async {
    await widget.onTasksTap!(status);
    if (mounted) await _tasksController.load();
  }

  Future<void> _openApprovals() async {
    await widget.onApprovalsTap();
    await _expensesController.load();
    if (_summaryController.hasData) await _summaryController.load();
  }

  @override
  Widget build(BuildContext context) {
    const drawerIcons = 'assets/icons/home/supervisor/drawer';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.quickActions, style: HomeStyles.sectionTitle),
        const SizedBox(height: 10),
        ListenableBuilder(
          listenable: _tasksController,
          builder: (context, _) {
            final tasks = _tasksController.data ?? const <TaskModel>[];
            final hasCounts = _tasksController.hasData;
            final pendingCount = tasks
                .where((task) => task.status.toUpperCase() == 'PENDING')
                .length;
            // Every task that is no longer pending (completed, closed or
            // cancelled): the same rule as the task list's Closed tab, which
            // this count opens.
            final completedCount = tasks.length - pendingCount;
            return _AssignedTasksCard(
              pendingCount: hasCounts ? pendingCount : null,
              completedCount: hasCounts ? completedCount : null,
              onTap: _openAssignTask,
              onCountTap: widget.onTasksTap == null ? null : _openTasks,
            );
          },
        ),
        const SizedBox(height: 12),
        // The supervisor's main modules, four to a row, so the daily work
        // is one tap away instead of inside the drawer.
        ListenableBuilder(
          listenable: Listenable.merge([
            _expensesController,
            _summaryController,
          ]),
          builder: (context, _) {
            final modules = widget.modules;
            // Badges: what waits for a decision at this centre (the docs,
            // 29 Oct 2026). A tile with nothing waiting shows no badge.
            final summary = _summaryController.data;
            final expenses = _expensesController.data;
            final pendingExpenses = expenses
                ?.where(
                  (expense) => const {
                    'PENDING',
                    'WAITING_SUPERVISOR',
                    'PENDING_REVIEW',
                  }.contains(expense.status.trim().toUpperCase()),
                )
                .length;
            final tiles = <HomeModuleData>[
              if (widget.onVerificationTap != null &&
                  modules.allows('VERIFICATION'))
                HomeModuleData(
                  key: const Key('supervisor-verification-card'),
                  label: context.l10n.drawerSupervisorVerification,
                  icon: '$drawerIcons/verification.svg',
                  color: AppColors.primary500,
                  badge: summary?.waitingVerification,
                  badgeKey: const Key('supervisor-verification-count'),
                  onTap: widget.onVerificationTap!,
                ),
              if (modules.allows('STOCK'))
                HomeModuleData(
                  key: const Key('supervisor-check-stock-card'),
                  label: context.l10n.supervisorCheckStock,
                  icon: HomeAssets.supervisorCheckStock,
                  color: AppColors.purple,
                  onTap: widget.onCheckStockTap,
                ),
              if (modules.allows('EXPENSE_APPROVALS'))
                HomeModuleData(
                  key: const Key('supervisor-approvals-card'),
                  label: context.l10n.supervisorApprovalsClaims,
                  icon: HomeAssets.supervisorApprovalsClaims,
                  color: AppColors.orange,
                  // Expenses, cash requests and category requests together;
                  // it counted expenses only.
                  badge: summary?.waitingApprovals ?? pendingExpenses,
                  onTap: _openApprovals,
                ),
              if (widget.onTransfersTap != null && modules.allows('TRANSFERS'))
                HomeModuleData(
                  key: const Key('supervisor-transfers-card'),
                  label: context.l10n.transferRequests,
                  icon: '$drawerIcons/transfer_requests.svg',
                  color: AppColors.secondary500,
                  badge: summary?.waitingTransfers,
                  badgeKey: const Key('supervisor-transfers-count'),
                  onTap: widget.onTransfersTap!,
                ),
              if (modules.allows('AGENT_STATUS'))
                HomeModuleData(
                  key: const Key('supervisor-agents-status-card'),
                  label: context.l10n.supervisorAgentsStatus,
                  icon: HomeAssets.supervisorAgentsStatus,
                  color: AppColors.secondary500,
                  onTap: widget.onAgentsStatusTap,
                ),
              if (widget.onRequestsTap != null && modules.allows('REQUESTS'))
                HomeModuleData(
                  key: const Key('supervisor-requests-card'),
                  label: context.l10n.drawerRequests,
                  icon: '$drawerIcons/tasks_requests.svg',
                  color: AppColors.yellow600,
                  onTap: widget.onRequestsTap!,
                ),
              if (widget.onMrfPeopleTap != null && modules.allows('MRF_PEOPLE'))
                HomeModuleData(
                  key: const Key('supervisor-mrf-people-card'),
                  label: context.l10n.drawerSupervisorMrfPersonList,
                  icon: '$drawerIcons/mrf_person.svg',
                  color: AppColors.orchid,
                  onTap: widget.onMrfPeopleTap!,
                ),
              if (widget.onRagpickersTap != null &&
                  modules.allows('RAGPICKERS'))
                HomeModuleData(
                  key: const Key('supervisor-ragpickers-card'),
                  label: context.l10n.drawerRagpickerDirectory,
                  icon: '$drawerIcons/ragpicker.svg',
                  color: AppColors.primary500,
                  onTap: widget.onRagpickersTap!,
                ),
            ];
            return HomeModuleGrid(modules: tiles);
          },
        ),
      ],
    );
  }
}

/// Tasks sent to agents: the counts, and Assign New Task beside the title.
class _AssignedTasksCard extends StatelessWidget {
  const _AssignedTasksCard({
    required this.pendingCount,
    required this.completedCount,
    required this.onTap,
    this.onCountTap,
  });

  final int? pendingCount;
  final int? completedCount;
  final VoidCallback onTap;
  final ValueChanged<TaskListStatus>? onCountTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.neutral50,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [HomeStyles.cardShadow],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppColors.orchid.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SvgPicture.asset(
                  HomeAssets.supervisorAssignedTasks,
                  colorFilter: const ColorFilter.mode(
                    AppColors.orchid,
                    BlendMode.srcIn,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.supervisorAssignedTasks,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.semiboldH8_16.copyWith(
                    color: AppColors.neutral950,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 140),
                child: FilledButton(
                  key: const Key('supervisor-assign-task-button'),
                  onPressed: onTap,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    backgroundColor: AppColors.primary500,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    context.l10n.supervisorAssignNewTask,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.boldH8_14.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _TaskCount(
                  key: const Key('supervisor-pending-task-count'),
                  value: pendingCount?.toString() ?? '—',
                  label: context.l10n.supervisorPending,
                  background: AppStatusColors.pendingSurface,
                  valueColor: AppStatusColors.pendingText,
                  onTap: onCountTap == null
                      ? null
                      : () => onCountTap!(TaskListStatus.open),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _TaskCount(
                  key: const Key('supervisor-completed-task-count'),
                  value: completedCount?.toString() ?? '—',
                  label: context.l10n.supervisorCompleted,
                  background: AppColors.primary50,
                  valueColor: AppColors.primary500,
                  onTap: onCountTap == null
                      ? null
                      : () => onCountTap!(TaskListStatus.closed),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A count and its label on one line: "2  Pending".
class _TaskCount extends StatelessWidget {
  const _TaskCount({
    super.key,
    required this.value,
    required this.label,
    required this.background,
    required this.valueColor,
    this.onTap,
  });

  final String value;
  final String label;
  final Color background;
  final Color valueColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(10);
    return Material(
      // A light tint of the count's own colour.
      color: valueColor.withValues(alpha: 0.12),
      borderRadius: radius,
      child: InkWell(onTap: onTap, borderRadius: radius, child: _content()),
    );
  }

  Widget _content() {
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: AppTextStyles.boldH6_20.copyWith(color: valueColor),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.semiboldH10_12.copyWith(
                color: AppColors.neutral700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
