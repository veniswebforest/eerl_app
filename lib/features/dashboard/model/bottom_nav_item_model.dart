import 'package:flutter/widgets.dart';

/// Application roles that can be used to filter dashboard navigation.
enum DashboardUserRole {
  collectionAgent,
  collectionManager,
  iecAgent,
  supervisor,
  pickupSupervisor,
  admin,
  driver,

  /// The customer at a pickup point (the server's role key is SOURCE).
  source,
}

extension DashboardUserRoleX on DashboardUserRole {
  String get syncMetaKey => switch (this) {
    DashboardUserRole.supervisor => 'SUPERVISOR',
    DashboardUserRole.pickupSupervisor => 'PICKUP_SUPERVISOR',
    DashboardUserRole.admin => 'ADMIN',
    DashboardUserRole.collectionManager => 'COLLECTION_MANAGER',
    DashboardUserRole.iecAgent => 'IEC_AGENT',
    DashboardUserRole.collectionAgent => 'AGENT',
    DashboardUserRole.driver => 'DRIVER',
    DashboardUserRole.source => 'SOURCE',
  };

  /// The role a server key stands for, or null when the mobile app has no
  /// screens for it (a web-only role, or one added later).
  static DashboardUserRole? tryFromKey(String? key) {
    final normalized = key
        ?.trim()
        .toUpperCase()
        .replaceAll('-', '_')
        .replaceAll(' ', '_');
    return switch (normalized) {
      'SUPERVISOR' => DashboardUserRole.supervisor,
      'PICKUP_SUPERVISOR' => DashboardUserRole.pickupSupervisor,
      'ADMIN' => DashboardUserRole.admin,
      'COLLECTION_MANAGER' => DashboardUserRole.collectionManager,
      'IEC' || 'IEC_AGENT' => DashboardUserRole.iecAgent,
      'DRIVER' => DashboardUserRole.driver,
      'SOURCE' => DashboardUserRole.source,
      'AGENT' || 'COLLECTION_AGENT' => DashboardUserRole.collectionAgent,
      _ => null,
    };
  }

  /// True when [key] names a role and the mobile app has none for it.
  static bool isUnknownKey(String? key) =>
      (key?.trim().isNotEmpty ?? false) && tryFromKey(key) == null;

  static DashboardUserRole fromKey(String? key) {
    if (key == null) return DashboardUserRole.collectionAgent;
    final normalized = key
        .trim()
        .toUpperCase()
        .replaceAll('-', '_')
        .replaceAll(' ', '_');
    return switch (normalized) {
      'SUPERVISOR' => DashboardUserRole.supervisor,
      'PICKUP_SUPERVISOR' => DashboardUserRole.pickupSupervisor,
      'ADMIN' => DashboardUserRole.admin,
      'COLLECTION_MANAGER' => DashboardUserRole.collectionManager,
      // The server's role key is IEC.
      'IEC' || 'IEC_AGENT' => DashboardUserRole.iecAgent,
      'DRIVER' => DashboardUserRole.driver,
      'SOURCE' => DashboardUserRole.source,
      'AGENT' || 'COLLECTION_AGENT' => DashboardUserRole.collectionAgent,
      _ => DashboardUserRole.collectionAgent,
    };
  }
}

/// Describes a single dashboard destination independently of its UI.
class BottomNavItemModel {
  const BottomNavItemModel({
    required this.title,
    required this.selectedIcon,
    required this.unselectedIcon,
    required this.page,
    required this.pageKey,
    required this.roles,
    this.permission,
  });

  final String title;
  final String selectedIcon;
  final String unselectedIcon;
  final Widget page;
  final String pageKey;
  final Set<DashboardUserRole> roles;
  final String? permission;

  bool isVisibleFor(DashboardUserRole role, Set<String> grantedPermissions) {
    if (!roles.contains(role)) return false;
    return permission == null ||
        grantedPermissions.isEmpty ||
        grantedPermissions.contains(permission);
  }
}
