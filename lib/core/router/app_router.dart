import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/router/role_home_navigation.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:eerl_app/features/tasks/model/task_list_item.dart';
import 'package:eerl_app/features/agent_status/view/agent_status_screen.dart';
import 'package:eerl_app/features/auth/view/account_setup_screen.dart';
import 'package:eerl_app/features/auth/view/no_role_access_screen.dart';
import 'package:eerl_app/features/auth/presentation/auth_provider.dart';
import 'package:eerl_app/features/auth/view/app_lock_screen.dart';
import 'package:eerl_app/features/auth/view/login_screen.dart';
import 'package:eerl_app/features/auth/view/otp_screen.dart';
import 'package:eerl_app/features/auth/view/splash_screen.dart';
import 'package:eerl_app/features/dashboard/view/main_dashboard_screen.dart';
import 'package:eerl_app/features/dashboard/model/bottom_nav_item_model.dart';
import 'package:eerl_app/features/d2d_vehicle_management/view/d2d_vehicle_management_screen.dart';
import 'package:eerl_app/features/details/view/details_screen.dart';
import 'package:eerl_app/features/settings/view/settings_screen.dart';
import 'package:eerl_app/features/collection/view/add_collection_screen.dart';
import 'package:eerl_app/features/collection/view/collection_image_preview_screen.dart';
import 'package:eerl_app/features/collection/view/collection_receipt_screen.dart';
import 'package:eerl_app/features/configure_material/view/configure_material_screen.dart';
import 'package:eerl_app/features/end_my_day/view/end_my_day_screen.dart';
import 'package:eerl_app/features/help_support/view/help_support_screen.dart';
import 'package:eerl_app/features/notifications/view/notifications_screen.dart';
import 'package:eerl_app/features/ragpicker_directory/view/ragpicker_directory_screen.dart';
import 'package:eerl_app/features/records/view/collection_detail_screen.dart';
import 'package:eerl_app/features/requests/view/raise_request_screen.dart';
import 'package:eerl_app/features/requests/view/request_detail_screen.dart';
import 'package:eerl_app/features/requests/view/requests_screen.dart';
import 'package:eerl_app/features/role_switcher/view/role_switcher_screen.dart';
import 'package:eerl_app/features/stock/model/stock_item.dart';
import 'package:eerl_app/features/stock/view/stock_detail_screen.dart';
import 'package:eerl_app/features/supervisor_expense/view/supervisor_expense_module_screen.dart';
import 'package:eerl_app/features/supervisor_mrf_people/view/supervisor_mrf_people_screen.dart';
import 'package:eerl_app/features/prices/view/supervisor_prices_screen.dart';
import 'package:eerl_app/features/supervisor_requests/view/supervisor_agent_requests_screen.dart';
import 'package:eerl_app/features/supervisor_requests/view/supervisor_completed_request_screen.dart';
import 'package:eerl_app/features/supervisor_requests/view/supervisor_resolve_request_screen.dart';
import 'package:eerl_app/features/supervisor_tasks/model/supervisor_task_detail_status.dart';
import 'package:eerl_app/features/supervisor_tasks/view/assign_supervisor_task_screen.dart';
import 'package:eerl_app/features/supervisor_tasks/view/supervisor_task_detail_screen.dart';
import 'package:eerl_app/features/supervisor_tasks/view/supervisor_tasks_screen.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/tasks/view/my_tasks_screen.dart';
import 'package:eerl_app/features/tasks/view/task_detail_screen.dart';
import 'package:eerl_app/features/transfer_requests/view/create_transfer_request_screen.dart';
import 'package:eerl_app/features/transfer_requests/view/transfer_request_detail_screen.dart';
import 'package:eerl_app/features/transfer_requests/view/transfer_requests_screen.dart';
import 'package:eerl_app/shared/widgets/initial_login_sync_overlay.dart';
import 'package:eerl_app/features/verification/view/reject_collection_screen.dart';
import 'package:eerl_app/features/verification/view/verification_detail_screen.dart';
import 'package:eerl_app/features/wallet/model/cash_request_detail_status.dart';
import 'package:eerl_app/features/wallet/model/expense_claim_detail_status.dart';
import 'package:eerl_app/features/wallet/view/cash_request_detail_screen.dart';
import 'package:eerl_app/features/wallet/view/expense_claim_detail_screen.dart';
import 'package:eerl_app/features/wallet/view/expense_submitted_screen.dart';
import 'package:eerl_app/features/wallet/view/log_expense_screen.dart';
import 'package:eerl_app/features/wallet/view/request_cash_screen.dart';
import 'package:eerl_app/features/wallet/view/wallet_tab_screen.dart';
import 'package:customer/features/live/customer_live_shell.dart';
import 'package:iec_executive/features/dashboard/view/iec_dashboard_shell.dart';
import 'package:pickup_supervisor/features/driver/view/driver_home_screen.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_dashboard_shell.dart';
import 'app_route_data.dart';
import 'app_routes.dart';

/// Application router configuration built with [GoRouter].
///
/// Uses a single [GoRoute] for the home shell which houses [MainDashboardScreen].
/// [MainDashboardScreen] preserves bottom-navigation tabs with [IndexedStack].
/// Feature pages are pushed onto the root navigator so toolbar and system back
/// actions share the same stack behavior.
class AppRouter {
  AppRouter._();

  static final GoRouter router = createRouter();

  /// Creates an isolated router. The optional home builder keeps widget tests
  /// on the same production route table while allowing a specific dashboard
  /// role or initial tab to be exercised.
  static GoRouter createRouter({
    String initialLocation = AppRoutes.splash,
    WidgetBuilder? homeBuilder,
  }) {
    final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
    return GoRouter(
      navigatorKey: rootNavigatorKey,
      restorationScopeId: 'eerl-router',
      extraCodec: const AppRouteExtraCodec(),
      initialLocation: initialLocation,
      routes: _routes(rootNavigatorKey, homeBuilder),
      errorBuilder: (context, state) => const _ErrorPage(),
    );
  }

  /// Whether a module home was opened straight from signing in.
  static bool _fromLogin(Object? extra) =>
      extra is HomeRouteData && extra.showInitialLoginLoader;

  static List<RouteBase> _routes(
    GlobalKey<NavigatorState> rootNavigatorKey,
    WidgetBuilder? homeBuilder,
  ) => [
    // ── Main dashboard shell (owns bottom nav + overlays) ─────────
    GoRoute(
      path: AppRoutes.home,
      name: 'home',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) {
        final extra = state.extra;
        final data = extra is HomeRouteData ? extra : null;
        return homeBuilder?.call(context) ??
            MainDashboardScreen(
              userRole:
                  data?.role ??
                  (extra is DashboardUserRole
                      ? extra
                      : DashboardUserRole.collectionAgent),
              showInitialLoginLoader: data?.showInitialLoginLoader ?? false,
            );
      },
    ),

    // ── Feature routes ──────────────────────────────────────────
    GoRoute(
      path: AppRoutes.noRoleAccess,
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => NoRoleAccessScreen(
        identifier: state.extra as String?,
        onLogout: () async {
          await context.read<AuthProvider>().logout();
          router.go(AppRoutes.login);
        },
      ),
    ),
    GoRoute(
      path: AppRoutes.accountSetup,
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => AccountSetupScreen(
        issue: state.extra as String? ?? '',
        onOpenHome: () async {
          final role = await AppDatabase.instance.getSyncMeta('active_role');
          if (context.mounted) goToStoredRoleHome(context, role);
        },
        onLogout: () async {
          await context.read<AuthProvider>().logout();
          router.go(AppRoutes.login);
        },
      ),
    ),
    GoRoute(
      path: AppRoutes.roleSwitcher,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) => RoleSwitcherScreen(
        initialRole:
            state.extra as DashboardUserRole? ??
            DashboardUserRole.collectionAgent,
      ),
    ),
    GoRoute(
      path: AppRoutes.driverHome,
      name: 'driverHome',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) => InitialLoginSyncOverlay(
        show: _fromLogin(state.extra),
        child: DriverHomeScreen(
          onLogout: (context) async {
            final router = GoRouter.of(context);
            await context.read<AuthProvider>().logout();
            router.go(AppRoutes.login);
          },
        ),
      ),
    ),
    GoRoute(
      path: AppRoutes.pickupSupervisorHome,
      name: 'pickupSupervisorHome',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) => InitialLoginSyncOverlay(
        show: _fromLogin(state.extra),
        child: PickupSupervisorDashboardShell(
          onLogout: (context) async {
            final router = GoRouter.of(context);
            await context.read<AuthProvider>().logout();
            router.go(AppRoutes.login);
          },
        ),
      ),
    ),
    GoRoute(
      path: AppRoutes.iecExecutiveHome,
      name: 'iecExecutiveHome',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) => InitialLoginSyncOverlay(
        show: _fromLogin(state.extra),
        child: IecDashboardShell(
          live: true,
          onLogout: (context) async {
            final router = GoRouter.of(context);
            await context.read<AuthProvider>().logout();
            router.go(AppRoutes.login);
          },
        ),
      ),
    ),
    GoRoute(
      path: AppRoutes.customerHome,
      name: 'customerHome',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) => InitialLoginSyncOverlay(
        show: _fromLogin(state.extra),
        child: CustomerLiveShell(
          onLogout: (context) async {
            final router = GoRouter.of(context);
            await context.read<AuthProvider>().logout();
            router.go(AppRoutes.login);
          },
        ),
      ),
    ),
    GoRoute(
      path: AppRoutes.wallet,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const WalletTabScreen(),
    ),
    GoRoute(
      path: AppRoutes.logExpense,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const LogExpenseScreen(),
    ),
    GoRoute(
      path: AppRoutes.requestCash,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const RequestCashScreen(),
    ),
    GoRoute(
      path: AppRoutes.expenseSubmitted,
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (_, state) {
        final data = state.extra as ExpenseSubmittedRouteData?;
        return CustomTransitionPage<void>(
          key: state.pageKey,
          opaque: false,
          barrierColor: Colors.transparent,
          transitionDuration: const Duration(milliseconds: 180),
          reverseTransitionDuration: const Duration(milliseconds: 140),
          transitionsBuilder: (_, animation, _, child) => FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: child,
          ),
          child: data == null
              ? const _ErrorPage()
              : ExpenseSubmittedScreen(
                  amount: data.amount,
                  remainingBalance: data.remainingBalance,
                ),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.expenseClaimDetail,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) {
        final extra = state.extra;
        final expense = extra is ExpenseModel ? extra : null;
        final status = expense == null
            ? extra is ExpenseClaimDetailStatus
                  ? extra
                  : ExpenseClaimDetailStatus.pending
            : switch (expense.status.toUpperCase()) {
                'APPROVED' || 'VERIFIED' => ExpenseClaimDetailStatus.verified,
                'REJECTED' => ExpenseClaimDetailStatus.rejected,
                _ => ExpenseClaimDetailStatus.pending,
              };
        return ExpenseClaimDetailScreen(expense: expense, status: status);
      },
    ),
    GoRoute(
      path: AppRoutes.cashRequestDetail,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) {
        final extra = state.extra;
        final request = extra is CashRequestModel ? extra : null;
        if (request == null) return const _ErrorPage();
        final status = switch (request.status.toUpperCase()) {
          'APPROVED' || 'CREDITED' => CashRequestDetailStatus.approved,
          'REJECTED' => CashRequestDetailStatus.rejected,
          _ => CashRequestDetailStatus.pending,
        };
        return CashRequestDetailScreen(cashRequest: request, status: status);
      },
    ),
    GoRoute(
      path: AppRoutes.addCollection,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) {
        final data =
            state.extra as AddCollectionRouteData? ??
            const AddCollectionRouteData();
        return AddCollectionScreen(
          initialStep: data.initialStep,
          initialType: data.initialType,
          initialSelectedItems: data.initialSelectedItems,
          initialCollectionId: data.collectionId,
        );
      },
    ),
    GoRoute(
      path: AppRoutes.collectionRecords,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const MainDashboardScreen(initialPageKey: 'records'),
    ),
    GoRoute(
      path: AppRoutes.collectionDetail,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) =>
          CollectionDetailScreen(collectionId: state.extra! as String),
    ),
    GoRoute(
      path: AppRoutes.collectionReceipt,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) =>
          CollectionReceiptScreen(collectionId: state.extra! as String),
    ),
    GoRoute(
      path: AppRoutes.collectionImagePreview,
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (_, state) => CustomTransitionPage<void>(
        key: state.pageKey,
        opaque: false,
        barrierColor: Colors.black.withValues(alpha: 0.9),
        transitionDuration: const Duration(milliseconds: 180),
        reverseTransitionDuration: const Duration(milliseconds: 140),
        transitionsBuilder: (_, animation, _, child) => FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        ),
        child: CollectionImagePreviewScreen(
          imageProvider: state.extra! as ImageProvider,
        ),
      ),
    ),
    GoRoute(
      path: AppRoutes.configureMaterials,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const ConfigureMaterialScreen(),
    ),
    GoRoute(
      path: AppRoutes.ragpickerDirectory,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) =>
          RagpickerDirectoryScreen(isSupervisor: state.extra == true),
    ),
    GoRoute(
      path: AppRoutes.d2dVehicleManagement,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const D2dVehicleManagementScreen(),
    ),
    GoRoute(
      path: AppRoutes.agentStatus,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const AgentStatusScreen(),
    ),
    GoRoute(
      path: AppRoutes.notifications,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) => NotificationsScreen(
        initialNotificationId: state.uri.queryParameters['notificationId'],
      ),
    ),
    GoRoute(
      path: AppRoutes.endMyDay,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) => EndMyDayScreen(isSupervisor: state.extra == true),
    ),
    GoRoute(
      path: AppRoutes.helpSupport,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const HelpSupportScreen(),
    ),
    GoRoute(
      path: AppRoutes.tasks,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const MyTasksScreen(),
    ),
    GoRoute(
      path: AppRoutes.taskDetail,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) => TaskDetailScreen(task: state.extra! as TaskModel),
    ),
    GoRoute(
      path: AppRoutes.supervisorTasks,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) => SupervisorTasksScreen(
        initialStatus: state.extra is TaskListStatus
            ? state.extra! as TaskListStatus
            : TaskListStatus.open,
      ),
    ),
    GoRoute(
      path: AppRoutes.assignSupervisorTask,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const AssignSupervisorTaskScreen(),
    ),
    GoRoute(
      path: AppRoutes.supervisorTaskDetail,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) => state.extra is TaskModel
          ? SupervisorTaskDetailScreen(task: state.extra! as TaskModel)
          : SupervisorTaskDetailScreen(
              status:
                  state.extra as SupervisorTaskDetailStatus? ??
                  SupervisorTaskDetailStatus.inProgress,
            ),
    ),
    GoRoute(
      path: AppRoutes.requests,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const RequestsScreen(),
    ),
    GoRoute(
      path: AppRoutes.raiseRequest,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const RaiseRequestScreen(),
    ),
    GoRoute(
      path: AppRoutes.requestDetail,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) =>
          RequestDetailScreen(request: state.extra! as RequestModel),
    ),
    GoRoute(
      path: AppRoutes.supervisorRequests,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const SupervisorAgentRequestsScreen(),
    ),
    GoRoute(
      path: AppRoutes.supervisorResolveRequest,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) =>
          SupervisorResolveRequestScreen(request: state.extra! as RequestModel),
    ),
    GoRoute(
      path: AppRoutes.supervisorCompletedRequest,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) => SupervisorCompletedRequestScreen(
        request: state.extra! as RequestModel,
      ),
    ),
    GoRoute(
      path: AppRoutes.transferRequests,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const TransferRequestsScreen(),
    ),
    GoRoute(
      path: AppRoutes.transferNotifications,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const TransferRequestsScreen(),
    ),
    GoRoute(
      path: AppRoutes.createTransferRequest,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const CreateTransferRequestScreen(),
    ),
    GoRoute(
      path: AppRoutes.transferRequestDetail,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) =>
          TransferRequestDetailScreen(transferId: state.extra! as String),
    ),
    GoRoute(
      path: AppRoutes.stockDetail,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) => StockDetailScreen(
        stage: state.extra as StockStage? ?? StockStage.rawMaterial,
      ),
    ),
    GoRoute(
      path: AppRoutes.verificationDetail,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) =>
          VerificationDetailScreen(collectionId: state.extra! as String),
    ),
    GoRoute(
      path: AppRoutes.rejectCollection,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) =>
          RejectCollectionScreen(collectionNumber: state.extra as String?),
    ),
    GoRoute(
      path: AppRoutes.supervisorExpense,
      parentNavigatorKey: rootNavigatorKey,
      // `extra: true` (Home's "Pending expenses"): open on Pending.
      builder: (_, state) =>
          SupervisorExpenseModuleScreen(pendingOnly: state.extra == true),
    ),
    GoRoute(
      path: AppRoutes.supervisorMrfPeople,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const SupervisorMrfPeopleScreen(),
    ),
    GoRoute(
      path: AppRoutes.supervisorPrices,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const SupervisorPricesScreen(),
    ),

    // ── Auth routes ──────────────────────────────────────────────
    GoRoute(
      path: AppRoutes.splash,
      name: 'splash',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: AppRoutes.login,
      name: 'login',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: AppRoutes.otp,
      name: 'otp',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) {
        final phone = state.uri.queryParameters['phone'] ?? '';
        return OtpScreen(phoneNumber: phone);
      },
    ),
    GoRoute(
      path: AppRoutes.appLock,
      name: 'appLock',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const AppLockScreen(),
    ),

    // ── Miscellaneous standalone routes ──────────────────────────
    GoRoute(
      path: AppRoutes.settings,
      name: 'settings',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: AppRoutes.details,
      name: 'details',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) {
        final featureName = state.uri.queryParameters['feature'] ?? '';
        return DetailsScreen(featureName: featureName);
      },
    ),
  ];
}

// ═══════════════════════════════════════════════════════════════════
//  ERROR / 404 PAGE
// ═══════════════════════════════════════════════════════════════════

class _ErrorPage extends StatelessWidget {
  const _ErrorPage();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                size: 80,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: 24),
              Text(
                '404',
                style: theme.textTheme.displayMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.error,
                ),
              ),
              const SizedBox(height: 8),
              Text(l10n.pageNotFound, style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                l10n.pageNotFoundMessage,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () => context.go(AppRoutes.home),
                icon: const Icon(Icons.home),
                label: Text(l10n.returnHome),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
