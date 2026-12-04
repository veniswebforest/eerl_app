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

String homeLocationForRole(DashboardUserRole role) => switch (role) {
  DashboardUserRole.driver => AppRoutes.driverHome,
  DashboardUserRole.pickupSupervisor => AppRoutes.pickupSupervisorHome,
  DashboardUserRole.iecAgent => AppRoutes.iecExecutiveHome,
  _ => AppRoutes.home,
};
