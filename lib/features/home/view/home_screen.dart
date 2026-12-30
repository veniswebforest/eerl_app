import 'package:eerl_app/features/home/model/role_modules.dart';
import 'package:eerl_app/features/home/widgets/role_modules_builder.dart';
import 'dart:async';

import 'package:flutter/material.dart';

import 'package:eerl_app/core/location/device_location_service.dart';
import 'package:eerl_app/core/providers/network_provider.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/shared/widgets/app_snackbar.dart';
import 'package:eerl_app/core/router/app_route_data.dart';
import 'package:eerl_app/core/router/app_routes.dart';
import 'package:eerl_app/core/router/role_home_navigation.dart';
import 'package:eerl_app/features/collection/model/collection_channel.dart';
import 'package:eerl_app/features/collection/model/collection_entry_state.dart';
import 'package:eerl_app/features/collection/widgets/collection_draft_saved_notification.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/dashboard/model/bottom_nav_item_model.dart';
import 'package:eerl_app/features/dashboard/provider/dashboard_navigation_provider.dart';
import 'package:eerl_app/features/profile/widgets/sync_data_dialog.dart';
import 'package:eerl_app/features/role_switcher/widgets/role_switcher_assets.dart';
import 'package:eerl_app/shared/widgets/app_screen_header.dart';
import 'package:eerl_app/shared/widgets/loader_widget.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../widgets/collection_drafts.dart';
import '../widgets/collection_types.dart';
import '../widgets/home_app_bar.dart';
import '../widgets/home_drawer.dart';
import '../widgets/quick_actions.dart';
import '../widgets/role_switch_card.dart';
import '../widgets/supervisor_quick_actions.dart';
import '../widgets/supervisor_todays_summary.dart';
import 'package:eerl_app/features/verification/model/verification_entry.dart';
import '../widgets/todays_summary.dart';
import '../widgets/zone_selector.dart';
import 'package:eerl_app/core/theme/app_layout.dart';
import 'package:eerl_app/shared/widgets/app_online_status_card.dart';
import 'package:eerl_app/features/records/model/records_view_flag.dart';

/// Home screen — composes all home widgets from the widget/ folder.
///
/// Each section is a separate, focused widget for maintainability.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.showInitialLoginLoader = false,
    this.initialLoginSync,
    this.onInitialSyncFinished,
  });

  final bool showInitialLoginLoader;
  final Future<void> Function()? initialLoginSync;

  /// Given by a host that draws [HomeInitialSyncCover] itself, over its
  /// bottom bar too; called when the login sync ends.
  final VoidCallback? onInitialSyncFinished;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

/// The first-login "Syncing data..." cover.
class HomeInitialSyncCover extends StatelessWidget {
  const HomeInitialSyncCover({super.key});

  @override
  Widget build(BuildContext context) => KeyedSubtree(
    key: const Key('home-initial-login-loader'),
    child: ColoredBox(
      key: const Key('home-initial-login-loader-overlay'),
      // The same cover as the Driver and Supervisor homes.
      color: Colors.white.withValues(alpha: 0.95),
      child: SafeArea(
        child: Material(
          type: MaterialType.transparency,
          child: LoadingWidget(
            isLoading: true,
            message: context.l10n.homeInitialDataSyncing,
            subtitle: context.l10n.homeInitialDataSyncingSubtitle,
          ),
        ),
      ),
    ),
  );
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  bool _locationCheckRunning = false;
  late bool _showInitialLoginLoader = widget.showInitialLoginLoader;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_showInitialLoginLoader) {
        unawaited(_runInitialLoginSync());
      } else {
        _ensureLocation();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back in the app: refresh the fix quietly (no message).
    if (state == AppLifecycleState.resumed) {
      _ensureLocation(quiet: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final navigation = context.watch<DashboardNavigationProvider>();
    final isOffline = context.watch<NetworkProvider>().isOffline;
    // Rebuild and re-query outbox counts when an outgoing/bootstrap run starts
    // or finishes. This hides Sync Now immediately after the queue is drained.
    context.watch<BootstrapSyncService>();
    final isSupervisor = navigation.activeRole == DashboardUserRole.supervisor;
    final roleTitle = isSupervisor
        ? context.l10n.roleCollectionSupervisor
        : context.l10n.drawerUserRole;

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontalPadding = constraints.maxWidth < 360 ? 16.0 : 20.0;

        // The cards of Home, in one column below.
        final roleCard =
            FutureBuilder<({String centerName, bool canSwitchRole})>(
              future: _homeRoleContext(),
              builder: (context, snapshot) {
                final canSwitchRole = snapshot.data?.canSwitchRole == true;
                return _CenteredHomeContent(
                  child: RoleSwitchCard(
                    canSwitchRole: canSwitchRole,
                    onSwitchRoleTap: canSwitchRole
                        ? () => _switchRole(context, navigation)
                        : null,
                    roleTitle: roleTitle,
                    zoneName: snapshot.data?.centerName ?? '',
                    roleIcon: isSupervisor
                        ? RoleSwitcherAssets.supervisor
                        : RoleSwitcherAssets.agent,
                    // The centre is chosen right here, under
                    // the role, instead of in its own box.
                    centerSelector: ZoneSelector(
                      embedded: true,
                      onSelected: (_) {
                        if (mounted) setState(() {});
                      },
                    ),
                  ),
                );
              },
            );
        final statusBanner = FutureBuilder<SyncStatusModel>(
          future: EerlLocalRepository.instance.getSyncStatus(),
          builder: (context, snapshot) {
            final status = snapshot.data;
            final hasOutbox = status?.hasOutboxEntries ?? false;
            return _CenteredHomeContent(
              // The same card, words and Sync Now rule as every other role.
              child: AppOnlineStatusCard(
                isOffline: isOffline,
                pendingCount: status?.outboxCount ?? 0,
                // The dialog does the sending and shows its own progress,
                // so the button isn't held busy while it is open.
                onSyncNow:
                    hasOutbox ||
                        BootstrapSyncService.instance.downloadProblem != null
                    ? () {
                        unawaited(
                          showSyncDataDialog(
                            context,
                            pendingCount: status?.outboxCount ?? 0,
                          ),
                        );
                      }
                    : null,
              ),
            );
          },
        );
        final Widget summary = isSupervisor
            // Every figure opens the list behind it.
            ? SupervisorTodaysSummary(
                onAgentsTap: () => context.push(AppRoutes.agentStatus),
                onTransfersTap: () => context.push(AppRoutes.transferRequests),
                onStockTap: () => navigation.selectPage('supervisor-stock'),
                onPendingExpensesTap: () =>
                    context.push(AppRoutes.supervisorExpense, extra: true),
              )
            : TodaysSummary(
                onCollectedTap: () =>
                    navigation.showRecordsHistory(RecordsHistoryFocus.today),
                onVerifiedTap: () => navigation.showRecordsHistory(
                  RecordsHistoryFocus.verifiedToday,
                ),
                onTransfersTap: () => context.push(AppRoutes.transferRequests),
                onWalletTap: () => context.push(AppRoutes.wallet),
              );
        final drafts = CollectionDrafts(
          onViewAllTap: navigation.showSavedCollections,
          onContinueCollectionTap: (draft) => _openCollection(
            context,
            navigation,
            type: CollectionChannel.of(draft.channel),
            draftId: draft.id,
          ),
        );
        final collectionTypes = CollectionTypes(
          onTypeTap: (type) => _openCollection(context, navigation, type: type),
        );
        // A module the office switched off for this role has no tile (the
        // docs: show an entry only if its key is in the role's modules).
        final Widget quickActions = RoleModulesBuilder(
          roleKeys: isSupervisor
              ? RoleModules.supervisorRoleKeys
              : RoleModules.agentRoleKeys,
          builder: (context, modules) => isSupervisor
              ? SupervisorQuickActions(
                  modules: modules,
                  onAssignTaskTap: () async {
                    await context.push(AppRoutes.assignSupervisorTask);
                  },
                  onTasksTap: (status) async {
                    await context.push(
                      AppRoutes.supervisorTasks,
                      extra: status,
                    );
                  },
                  onAgentsStatusTap: () => context.push(AppRoutes.agentStatus),
                  onCheckStockTap: () =>
                      navigation.selectPage('supervisor-stock'),
                  onApprovalsTap: () async {
                    await context.push(AppRoutes.supervisorExpense);
                  },
                  onVerificationTap: () => navigation.showVerification(
                    VerificationListStatus.pending,
                  ),
                  onTransfersTap: () =>
                      context.push(AppRoutes.transferRequests),
                  onRequestsTap: () =>
                      context.push(AppRoutes.supervisorRequests),
                  onMrfPeopleTap: () =>
                      context.push(AppRoutes.supervisorMrfPeople),
                  onRagpickersTap: () =>
                      context.push(AppRoutes.ragpickerDirectory, extra: true),
                )
              : QuickActions(
                  onTasksTap: () async {
                    await context.push(AppRoutes.tasks);
                  },
                  onLogExpenseTap: () => context.push(AppRoutes.wallet),
                  onTransfersTap: modules.allows('TRANSFERS')
                      ? () => context.push(AppRoutes.transferRequests)
                      : null,
                  onRequestsTap: modules.allows('REQUESTS')
                      ? () => context.push(AppRoutes.requests)
                      : null,
                  // Receipts are the slips of what was collected: History,
                  // not the tab used last.
                  onReceiptsTap: modules.allows('RECORDS')
                      ? () => navigation.showRecordsHistory(
                          RecordsHistoryFocus.recent,
                        )
                      : null,
                  onRagpickersTap: modules.allows('RAGPICKERS')
                      ? () => context.push(AppRoutes.ragpickerDirectory)
                      : null,
                  onMaterialsTap: modules.allows('MATERIAL_CONFIG')
                      ? () => context.push(AppRoutes.configureMaterials)
                      : null,
                  // End My Day sits in the grid now, in place of the Day
                  // Closure card.
                  onEndMyDayTap: () =>
                      context.push(AppRoutes.endMyDay, extra: false),
                ),
        );

        return Stack(
          children: [
            Scaffold(
              key: navigation.homeScaffoldKey,
              backgroundColor: AppColors.backgroundColor,
              extendBody: true,
              drawer: const HomeDrawer(),
              onDrawerChanged: navigation.setDrawerOpen,
              drawerScrimColor: Colors.black.withValues(alpha: 0.6),
              body: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.primary200,
                      AppColors.primary100,
                      Colors.white,
                      AppColors.primary100,
                      AppColors.primary200,
                    ],
                    stops: [0, .16, .76, .92, 1],
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: RefreshIndicator(
                    onRefresh: () =>
                        BootstrapSyncService.instance.triggerBootstrap(
                          trigger: BootstrapTrigger.pullToRefresh,
                        ),
                    child: CustomScrollView(
                      key: const Key('home-dashboard-scroll'),
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverPadding(
                          // The header keeps its place on every tab, also on a
                          // narrow phone.
                          padding: const EdgeInsets.fromLTRB(
                            AppScreenHeaderMetrics.horizontalInset,
                            AppScreenHeaderMetrics.tabTopInset,
                            AppScreenHeaderMetrics.horizontalInset,
                            0,
                          ),
                          sliver: SliverToBoxAdapter(
                            child: FutureBuilder<String?>(
                              future: _homeCenterCode(),
                              builder: (context, snapshot) =>
                                  _CenteredHomeContent(
                                    child: HomeAppBar(
                                      centerCode: snapshot.data,
                                      onWalletTap: () =>
                                          context.push(AppRoutes.wallet),
                                      showWalletAction: !isSupervisor,
                                    ),
                                  ),
                            ),
                          ),
                        ),
                        const SliverToBoxAdapter(child: SizedBox(height: 16)),
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(
                            horizontalPadding,
                            0,
                            horizontalPadding,
                            148,
                          ),
                          sliver: SliverList.list(
                            children: [
                              roleCard,
                              const SizedBox(height: 12),
                              statusBanner,
                              const SizedBox(height: 16),
                              _CenteredHomeContent(child: summary),
                              if (!isSupervisor) ...[
                                const SizedBox(height: 16),
                                _CenteredHomeContent(child: drafts),
                                const SizedBox(height: 16),
                                _CenteredHomeContent(child: collectionTypes),
                              ],
                              const SizedBox(height: 16),
                              _CenteredHomeContent(child: quickActions),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (_showInitialLoginLoader && widget.onInitialSyncFinished == null)
              const Positioned.fill(child: HomeInitialSyncCover()),
          ],
        );
      },
    );
  }

  Future<void> _runInitialLoginSync() async {
    final sync =
        widget.initialLoginSync ??
        () => BootstrapSyncService.instance.triggerBootstrap(
          trigger: BootstrapTrigger.initialLogin,
        );
    try {
      await Future.wait<void>([
        sync(),
        Future<void>.delayed(const Duration(milliseconds: 500)),
      ]);
    } finally {
      if (mounted) {
        setState(() => _showInitialLoginLoader = false);
        widget.onInitialSyncFinished?.call();
        unawaited(_ensureLocation());
      }
    }
  }

  /// Captures a GPS fix for collections. Permission and the GPS switch are
  /// handled app-wide by [LocationGate], so this never prompts or opens
  /// Settings itself; it only reports a fix that can't be taken right now.
  Future<void> _ensureLocation({bool quiet = false}) async {
    if (_locationCheckRunning || !mounted) return;
    _locationCheckRunning = true;
    final service = DeviceLocationService.instance;
    final access = await service.checkAccess();
    final state = access == HomeLocationState.ready
        ? await service.requestOnHomeOpen()
        : access;
    _locationCheckRunning = false;
    if (!mounted) return;
    if (state == HomeLocationState.unavailable && !quiet) {
      AppSnackbar.error(
        context,
        title: context.l10n.toastLocationNotFound,
        message: context.l10n.locationUnavailable,
      );
    }
  }

  Future<String> _activeCenterName() async {
    final repository = EerlLocalRepository.instance;
    final centerId = await repository.activeCenterId;
    final centers = await repository.getCenters();
    for (final center in centers) {
      if (center.id == centerId) return center.name;
    }
    return centers.isEmpty ? '' : centers.first.name;
  }

  Future<String?> _homeCenterCode() async {
    final repository = EerlLocalRepository.instance;
    final centerId = await repository.activeCenterId;
    final center = centerId == null
        ? null
        : await repository.getCenter(centerId);
    return center?.code;
  }

  Future<({String centerName, bool canSwitchRole})> _homeRoleContext() async {
    final repository = EerlLocalRepository.instance;
    final roles = await repository.getRoles();
    return (
      centerName: await _activeCenterName(),
      canSwitchRole: roles.length > 1,
    );
  }

  Future<void> _switchRole(
    BuildContext context,
    DashboardNavigationProvider navigation,
  ) => switchRoleFrom(
    context,
    navigation.activeRole,
    onFixedRole: navigation.changeRole,
  );

  Future<void> _openCollection(
    BuildContext context,
    DashboardNavigationProvider navigation, {
    CollectionType? type,
    String? draftId,
  }) async {
    final result = await context.push<CollectionRouteResult>(
      AppRoutes.addCollection,
      extra: AddCollectionRouteData(initialType: type, collectionId: draftId),
    );
    if (!context.mounted) return;
    switch (result) {
      case CollectionRouteResult.draftSaved:
        navigation.showSavedCollections();
        showCollectionDraftSavedNotification(context);
      case CollectionRouteResult.openCollections:
        navigation.selectPage('collections');
      case null:
        break;
    }
  }
}

class _CenteredHomeContent extends StatelessWidget {
  const _CenteredHomeContent({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppLayout.pageMaxWidth),
      child: child,
    ),
  );
}
