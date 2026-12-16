import 'package:flutter/material.dart';

import 'package:eerl_app/core/router/role_home_navigation.dart';
import 'package:eerl_app/features/dashboard/model/bottom_nav_item_model.dart';
import 'package:eerl_app/features/home/widgets/role_switch_card.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/role_switcher/widgets/role_switcher_assets.dart';

/// The role card with Switch Role, for the Driver, Pickup Supervisor and IEC
/// Executive homes: the same card the Collection Agent and Supervisor see.
///
/// It reads the account's roles from the local database and shows only when
/// there is more than one, so a single-role account sees nothing. Tapping
/// Switch Role opens the role switcher and goes to the chosen role's home.
class ActiveRoleSwitchCard extends StatefulWidget {
  const ActiveRoleSwitchCard({
    super.key,
    required this.role,
    this.bottomSpacing = 12,
  });

  /// The role whose home this card sits on.
  final DashboardUserRole role;

  /// Space below the card, only when the card is shown.
  final double bottomSpacing;

  @override
  State<ActiveRoleSwitchCard> createState() => _ActiveRoleSwitchCardState();
}

class _ActiveRoleSwitchCardState extends State<ActiveRoleSwitchCard> {
  late final Future<({int count, String? title})> _roles = _load();

  Future<({int count, String? title})> _load() async {
    try {
      final roles = await EerlLocalRepository.instance.getRoles();
      String? title;
      for (final role in roles) {
        if (DashboardUserRoleX.fromKey(role.roleKey) == widget.role) {
          title = role.roleName;
          break;
        }
      }
      return (count: roles.length, title: title);
    } on Object {
      // No database (a preview or a test): nothing to switch to.
      return (count: 0, title: null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<({int count, String? title})>(
      future: _roles,
      builder: (context, snapshot) {
        final data = snapshot.data;
        if (data == null || data.count < 2) return const SizedBox.shrink();
        return Padding(
          padding: EdgeInsets.only(bottom: widget.bottomSpacing),
          child: RoleSwitchCard(
            key: const Key('active-role-switch-card'),
            roleTitle: data.title ?? _fallbackTitle(widget.role),
            zoneName: '',
            roleIcon: widget.role == DashboardUserRole.pickupSupervisor
                ? RoleSwitcherAssets.supervisor
                : RoleSwitcherAssets.agent,
            onSwitchRoleTap: () => switchRoleFrom(context, widget.role),
          ),
        );
      },
    );
  }

  static String _fallbackTitle(DashboardUserRole role) => switch (role) {
    DashboardUserRole.driver => 'Driver',
    DashboardUserRole.pickupSupervisor => 'Pickup Supervisor',
    DashboardUserRole.iecAgent => 'IEC Executive',
    _ => role.name,
  };
}
