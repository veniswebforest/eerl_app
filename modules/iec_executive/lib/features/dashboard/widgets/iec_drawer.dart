import 'package:eerl_app/shared/widgets/dashboard/dashboard_drawer.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/features/dashboard/model/iec_drawer_action.dart';
import 'package:iec_executive/features/home/model/iec_home_data.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';

/// IEC-M01 side drawer. Picking an entry closes the drawer, then reports it.
class IecDrawer extends StatelessWidget {
  const IecDrawer({super.key, required this.data, required this.onSelected});

  final IecHomeData data;
  final ValueChanged<IecDrawerAction> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);

    DashboardDrawerEntry entry(
      IecDrawerAction action,
      String key,
      String label,
      String icon, {
      int badge = 0,
      bool destructive = false,
    }) => DashboardDrawerEntry(
      key: Key('iec-drawer-$key'),
      label: label,
      icon: icon,
      badge: badge,
      destructive: destructive,
      onTap: () {
        Navigator.of(context).pop();
        onSelected(action);
      },
    );

    return DashboardDrawer(
      key: const Key('iec-drawer'),
      headerBackground: IecAssets.drawerHeader,
      avatar: Image.asset(IecAssets.drawerAvatar, fit: BoxFit.cover),
      name: data.userName,
      role: l10n.iecExecutiveRole,
      chevron: IecAssets.drawerChevron,
      destructiveChevron: IecAssets.drawerLogoutChevron,
      footer: l10n.drawerPoweredBy,
      entries: [
        entry(
          IecDrawerAction.myVisits,
          'my-visits',
          l10n.navMyVisits,
          IecAssets.drawerMyVisits,
        ),
        entry(
          IecDrawerAction.myRegistrations,
          'my-registrations',
          l10n.navMyRegistrations,
          IecAssets.drawerMyRegistrations,
        ),
        entry(
          IecDrawerAction.myPickupPoints,
          'my-pickup-points',
          l10n.myPickupPoints,
          IecAssets.drawerPickupPoints,
        ),
        // Everything that waits there, as Home counts it.
        entry(
          IecDrawerAction.inbox,
          'inbox',
          l10n.inbox,
          IecAssets.drawerInbox,
          badge:
              data.inbox.toApprove +
              data.inbox.complaints +
              data.inbox.escalations,
        ),
        entry(
          IecDrawerAction.myRequests,
          'my-requests',
          l10n.myRequests,
          IecAssets.drawerMyRequests,
        ),
        entry(
          IecDrawerAction.syncStatus,
          'sync-status',
          l10n.drawerSyncStatus,
          IecAssets.drawerSyncStatus,
        ),
        entry(
          IecDrawerAction.notifications,
          'notifications',
          l10n.notifications,
          IecAssets.drawerNotifications,
          badge: data.unreadNotifications,
        ),
        entry(
          IecDrawerAction.helpSupport,
          'help-support',
          l10n.drawerHelpSupport,
          IecAssets.drawerHelpSupport,
        ),
        entry(
          IecDrawerAction.logout,
          'logout',
          l10n.drawerLogout,
          IecAssets.drawerLogout,
          destructive: true,
        ),
      ],
    );
  }
}
