import 'package:flutter/material.dart';

import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:eerl_app/core/router/role_home_navigation.dart';
import 'package:eerl_app/features/dashboard/model/bottom_nav_item_model.dart';
import 'package:eerl_app/features/home/widgets/role_switch_card.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/role_switcher/widgets/role_switcher_assets.dart';

/// The role card for the Driver, Pickup Supervisor and IEC Executive homes:
/// the same card, in the same place (right under the "Welcome back" header),
/// that the Collection Agent and Supervisor see.
///
/// It shows only when the account holds more than one role (read from the
/// local database): the role with Switch Role beside it, which opens the
/// role switcher and goes to the chosen role's home. With a single role there
/// is nothing to choose, so the card (and its spacing) is left out.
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
        final canSwitch = (data?.count ?? 0) > 1;
        // One role (or not known yet): no card at all.
        if (!canSwitch) return const SizedBox.shrink();
        return Padding(
          padding: EdgeInsets.only(bottom: widget.bottomSpacing),
          child: RoleSwitchCard(
            key: const Key('active-role-switch-card'),
            roleTitle: data?.title ?? _fallbackTitle(context, widget.role),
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

  /// The role's name in the chosen language. The module apps run their own
  /// screens without the main app's texts (tests, previews), so English is
  /// used when those are missing.
  static String _fallbackTitle(BuildContext context, DashboardUserRole role) {
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    return switch (role) {
      DashboardUserRole.driver => l10n?.roleDriver ?? 'Driver',
      DashboardUserRole.pickupSupervisor =>
        l10n?.rolePickupSupervisor ?? 'Pickup Supervisor',
      DashboardUserRole.iecAgent => l10n?.roleIecExecutive ?? 'IEC Executive',
      _ => role.name,
    };
  }
}
