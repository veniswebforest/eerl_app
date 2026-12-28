import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/router/app_route_data.dart';
import 'package:eerl_app/core/router/app_routes.dart';
import 'package:eerl_app/features/dashboard/model/bottom_nav_item_model.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Sends each authenticated role to the dashboard owned by that role.
void goToRoleHome(
  BuildContext context,
  DashboardUserRole role, {
  bool showInitialLoginLoader = false,
}) {
  switch (role) {
    case DashboardUserRole.driver:
    case DashboardUserRole.pickupSupervisor:
    case DashboardUserRole.iecAgent:
    case DashboardUserRole.source:
      context.go(
        homeLocationForRole(role),
        extra: HomeRouteData(
          role: role,
          showInitialLoginLoader: showInitialLoginLoader,
        ),
      );
      return;
    case DashboardUserRole.collectionAgent:
    case DashboardUserRole.collectionManager:
    case DashboardUserRole.supervisor:
    case DashboardUserRole.admin:
      context.go(
        AppRoutes.home,
        extra: HomeRouteData(
          role: role,
          showInitialLoginLoader: showInitialLoginLoader,
        ),
      );
      return;
  }
}

/// Opens the home of the role stored as active, or the "no access" screen
/// when that role is one the mobile app has no screens for.
void goToStoredRoleHome(BuildContext context, String? storedRoleKey) {
  if (DashboardUserRoleX.isUnknownKey(storedRoleKey)) {
    context.go(AppRoutes.noRoleAccess);
    return;
  }
  goToRoleHome(context, DashboardUserRoleX.fromKey(storedRoleKey));
}

String homeLocationForRole(DashboardUserRole role) => switch (role) {
  DashboardUserRole.driver => AppRoutes.driverHome,
  DashboardUserRole.pickupSupervisor => AppRoutes.pickupSupervisorHome,
  DashboardUserRole.iecAgent => AppRoutes.iecExecutiveHome,
  DashboardUserRole.source => AppRoutes.customerHome,
  _ => AppRoutes.home,
};

/// Opens the role switcher from the home of [current] and goes to the role
/// picked there. [onFixedRole] lets the Collection home change between its
/// own roles in place; without it every role opens its own home.
Future<void> switchRoleFrom(
  BuildContext context,
  DashboardUserRole current, {
  void Function(DashboardUserRole role)? onFixedRole,
}) async {
  final role = await context.push<DashboardUserRole>(
    AppRoutes.roleSwitcher,
    extra: current,
  );
  if (!context.mounted || role == null || role == current) return;
  await AppDatabase.instance.setSyncMeta('active_role', role.syncMetaKey);
  if (!context.mounted) return;
  final outbound =
      role == DashboardUserRole.driver ||
      role == DashboardUserRole.pickupSupervisor ||
      role == DashboardUserRole.iecAgent ||
      role == DashboardUserRole.source;
  if (!outbound && onFixedRole != null) {
    onFixedRole(role);
    return;
  }
  goToRoleHome(context, role);
}
