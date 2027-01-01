import 'package:eerl_app/features/outbound/data/outbound_answer_warning.dart';
import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/widgets/module_toast.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_attention_screens.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';
import 'package:pickup_supervisor/features/cash_payments/view/cash_payments_screen.dart';
import 'package:pickup_supervisor/features/driver_labour/view/driver_labour_directory_screen.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/model/pickup_supervisor_bottom_nav_item.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/model/pickup_supervisor_tab_request.dart';
import 'package:pickup_supervisor/features/issues/view/issues_screen.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_home_screen.dart';
import 'package:pickup_supervisor/features/profile/view/pickup_supervisor_profile_screens.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_routes_screen.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_sources_screens.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/widgets/pickup_supervisor_bottom_navigation.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/widgets/pickup_supervisor_home_drawer.dart';

const _assetRoot = 'assets/icons/supervisor/home';

class PickupSupervisorDashboardShell extends StatefulWidget {
  const PickupSupervisorDashboardShell({
    super.key,
    this.activeRole = PickupSupervisorModuleRole.pickupSupervisor,
    this.grantedPermissions = const <String>{},
    this.onLogout,
  });

  final PickupSupervisorModuleRole activeRole;
  final Set<String> grantedPermissions;

  /// Called when the user confirms logout on the profile. The host signs
  /// out and navigates (e.g. to Login); the module only asks.
  final Future<void> Function(BuildContext context)? onLogout;

  @override
  State<PickupSupervisorDashboardShell> createState() =>
      _PickupSupervisorDashboardShellState();
}

class _PickupSupervisorDashboardShellState
    extends State<PickupSupervisorDashboardShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  var _selectedIndex = 0;
  var _drawerOpen = false;

  /// Back closes the drawer first, then goes to Home; it leaves the app only
  /// from Home (as the main dashboard does).
  void _onBack(bool didPop, Object? _) {
    if (didPop) return;
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      _scaffoldKey.currentState!.closeDrawer();
    } else {
      setState(() => _selectedIndex = 0);
    }
  }

  /// The Sources tab's own tab: 0 Sources, 1 Extra pickups.
  final _sourcesTab = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    PickupSupervisorTabRequest.request.addListener(_onTabRequest);
    OutboundAnswerWarning.latest.addListener(_showWarning);
    OutboundAnswerWarning.refused.addListener(_showRefused);
  }

  /// What the server adds to a saved extra pickup ("Already has a pickup on
  /// Thu 22 Oct, 08:00–10:00."): shown after saving; it is not an error.
  void _showWarning() {
    final warning = OutboundAnswerWarning.latest.value;
    if (warning == null || !mounted) return;
    OutboundAnswerWarning.latest.value = null;
    ModuleToast.show(
      context,
      kind: ModuleToastKind.info,
      title: lookupDriverLocalizations(
        Localizations.localeOf(context),
      ).exAddedTitle,
      message: warning,
    );
  }

  /// An approval the server refused: the request waits again, and why.
  void _showRefused() {
    final reason = OutboundAnswerWarning.refused.value;
    if (reason == null || !mounted) return;
    OutboundAnswerWarning.refused.value = null;
    ModuleToast.show(
      context,
      kind: ModuleToastKind.error,
      title: lookupDriverLocalizations(
        Localizations.localeOf(context),
      ).toastAnswerNotSent,
      message: reason,
    );
  }

  /// A pushed screen asked for a tab (e.g. Add sources → Sources).
  void _onTabRequest() {
    final asked = PickupSupervisorTabRequest.request.value;
    if (asked == null || !mounted) return;
    PickupSupervisorTabRequest.request.value = null;
    final l10n = lookupDriverLocalizations(Localizations.localeOf(context));
    final items = _items(l10n)
        .where(
          (item) =>
              item.isVisibleFor(widget.activeRole, widget.grantedPermissions),
        )
        .toList(growable: false);
    final index = items.indexWhere((i) => i.pageKey == asked.pageKey);
    if (index < 0) return;
    if (asked.pageKey == 'sources') _sourcesTab.value = asked.sourcesTab;
    setState(() => _selectedIndex = index);
  }

  @override
  void dispose() {
    OutboundAnswerWarning.latest.removeListener(_showWarning);
    OutboundAnswerWarning.refused.removeListener(_showRefused);
    PickupSupervisorTabRequest.request.removeListener(_onTabRequest);
    _sourcesTab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DriverLocalizationScope(
      child: Builder(
        builder: (context) {
          final l10n = DriverLocalizations.of(context);
          final items = _items(l10n)
              .where(
                (item) => item.isVisibleFor(
                  widget.activeRole,
                  widget.grantedPermissions,
                ),
              )
              .toList(growable: false);
          final selectedIndex = _selectedIndex.clamp(0, items.length - 1);
          return PopScope(
            canPop: selectedIndex == 0 && !_drawerOpen,
            onPopInvokedWithResult: _onBack,
            child: Scaffold(
              key: _scaffoldKey,
              onDrawerChanged: (open) => setState(() => _drawerOpen = open),
              extendBody: true,
              backgroundColor: DriverColors.background,
              drawer: PickupSupervisorHomeDrawer(
                onItemSelected: (item) {
                  // Unassigned sources and Routes are bottom-bar tabs.
                  void openTab(String pageKey) {
                    final index = items.indexWhere((i) => i.pageKey == pageKey);
                    if (index >= 0) setState(() => _selectedIndex = index);
                  }

                  if (item == 'unassigned-sources') {
                    _sourcesTab.value = 0;
                    openTab('sources');
                  } else if (item == 'routes') {
                    openTab('routes');
                  } else if (item == 'extra-pickup') {
                    // Docs, 25 Dec 2026: they wait under Approval requests ›
                    // To approve; Unassigned holds only accepted pickups.
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            const PickupSupervisorApprovalRequestsScreen(),
                      ),
                    );
                  } else if (item == 'sync-status') {
                    showSupervisorSyncDialog(context);
                  } else if (item == 'notifications') {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const DriverLocalizationScope(
                          child: PickupSupervisorNotificationsScreen(),
                        ),
                      ),
                    );
                  } else if (item == 'help-support') {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const DriverLocalizationScope(
                          child: PickupSupervisorHelpSupportScreen(),
                        ),
                      ),
                    );
                  } else if (item == 'issues') {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const PickupSupervisorIssuesScreen(),
                      ),
                    );
                  } else if (item == 'cash-payments') {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const CashPaymentsScreen(),
                      ),
                    );
                  } else if (item == 'drivers-labour') {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const DriverLabourDirectoryScreen(),
                      ),
                    );
                  } else if (item == 'logout') {
                    showSupervisorLogoutDialog(
                      context,
                      onLogout: widget.onLogout,
                    );
                  }
                },
              ),
              drawerScrimColor: Colors.black.withValues(alpha: .6),
              body: IndexedStack(
                index: selectedIndex,
                children: items
                    .map(
                      (item) => KeyedSubtree(
                        key: PageStorageKey<String>(item.pageKey),
                        child: item.page,
                      ),
                    )
                    .toList(growable: false),
              ),
              bottomNavigationBar: PickupSupervisorBottomNavigation(
                items: items,
                selectedIndex: selectedIndex,
                onItemSelected: (index) =>
                    setState(() => _selectedIndex = index),
              ),
            ),
          );
        },
      ),
    );
  }

  List<PickupSupervisorBottomNavItem> _items(DriverLocalizations l10n) => [
    PickupSupervisorBottomNavItem(
      title: l10n.supervisorHome,
      selectedIcon: '$_assetRoot/nav_home.svg',
      unselectedIcon: '$_assetRoot/nav_home.svg',
      page: PickupSupervisorHomeScreen(
        showBottomNavigation: false,
        onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
        onNavigationSelected: (index) => setState(() => _selectedIndex = index),
      ),
      pageKey: 'home',
      roles: const {PickupSupervisorModuleRole.pickupSupervisor},
    ),
    PickupSupervisorBottomNavItem(
      title: l10n.sourcesNavLabel,
      selectedIcon: '$_assetRoot/nav_trips.svg',
      unselectedIcon: '$_assetRoot/nav_trips.svg',
      page: PickupSupervisorSourcesScreen(
        showBottomNavigation: false,
        selectedTab: _sourcesTab,
      ),
      pageKey: 'sources',
      roles: const {PickupSupervisorModuleRole.pickupSupervisor},
    ),
    PickupSupervisorBottomNavItem(
      title: l10n.sourcesRoutesNavLabel,
      selectedIcon: '$_assetRoot/nav_sources.svg',
      unselectedIcon: '$_assetRoot/nav_sources.svg',
      page: const PickupSupervisorRoutesScreen(showBottomNavigation: false),
      pageKey: 'routes',
      roles: const {PickupSupervisorModuleRole.pickupSupervisor},
    ),
    PickupSupervisorBottomNavItem(
      title: l10n.sourcesProfileNavLabel,
      selectedIcon: '$_assetRoot/nav_profile.svg',
      unselectedIcon: '$_assetRoot/nav_profile.svg',
      page: PickupSupervisorProfileScreen(onLogout: widget.onLogout),
      pageKey: 'profile',
      roles: const {PickupSupervisorModuleRole.pickupSupervisor},
    ),
  ];
}
