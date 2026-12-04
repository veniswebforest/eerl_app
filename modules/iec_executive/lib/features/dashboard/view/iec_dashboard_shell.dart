import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/features/dashboard/model/bottom_nav_item_model.dart';
import 'package:eerl_app/features/dashboard/widgets/dynamic_bottom_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/features/dashboard/model/iec_tab.dart';
import 'package:iec_executive/features/home/data/iec_home_mock_data.dart';
import 'package:iec_executive/features/home/model/iec_home_data.dart';
import 'package:iec_executive/features/home/view/iec_home_screen.dart';
import 'package:iec_executive/features/placeholder/view/iec_placeholder_screen.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';

/// The IEC Executive's dashboard: bottom navigation over an [IndexedStack],
/// so each tab keeps its state.
class IecDashboardShell extends StatefulWidget {
  const IecDashboardShell({
    super.key,
    this.homeData,
    this.grantedPermissions = const <String>{},
    this.onLogout,
  });

  /// What Home shows; the mock data when left out.
  final IecHomeData? homeData;

  /// Module keys of the role; empty shows every tab.
  final Set<String> grantedPermissions;

  /// The host signs out and navigates; the module only asks.
  final Future<void> Function(BuildContext context)? onLogout;

  @override
  State<IecDashboardShell> createState() => _IecDashboardShellState();
}

class _IecDashboardShellState extends State<IecDashboardShell> {
  var _selected = IecTab.home;

  @override
  Widget build(BuildContext context) {
    return IecLocalizationScope(
      child: Builder(
        builder: (context) {
          final items = _items(IecLocalizations.of(context))
              .where(
                (item) => item.isVisibleFor(
                  DashboardUserRole.iecAgent,
                  widget.grantedPermissions,
                ),
              )
              .toList(growable: false);
          final found = items.indexWhere(
            (item) => item.pageKey == _selected.pageKey,
          );
          final index = found < 0 ? 0 : found;
          return Scaffold(
            extendBody: true,
            backgroundColor: AppColors.backgroundColor,
            body: IndexedStack(
              index: index,
              children: [
                for (final item in items)
                  KeyedSubtree(
                    key: ValueKey('iec-page-${item.pageKey}'),
                    child: item.page,
                  ),
              ],
            ),
            bottomNavigationBar: DynamicBottomNavBar(
              items: items,
              selectedIndex: index,
              onItemSelected: (i) => _openPage(items[i].pageKey),
            ),
          );
        },
      ),
    );
  }

  void _openPage(String pageKey) =>
      _openTab(IecTab.values.firstWhere((tab) => tab.pageKey == pageKey));

  void _openTab(IecTab tab) => setState(() => _selected = tab);

  List<BottomNavItemModel> _items(IecLocalizations l10n) {
    BottomNavItemModel item(
      IecTab tab, {
      required String title,
      required String icon,
      required Widget page,
    }) => BottomNavItemModel(
      title: title,
      // One export per tab; the bar tints it for the selected state.
      selectedIcon: icon,
      unselectedIcon: icon,
      page: page,
      pageKey: tab.pageKey,
      roles: const {DashboardUserRole.iecAgent},
      permission: tab.permission,
    );

    return [
      item(
        IecTab.home,
        title: l10n.navHome,
        icon: IecAssets.navHome,
        page: IecHomeScreen(
          data: widget.homeData ?? IecHomeMockData.current,
          onOpenTab: _openTab,
        ),
      ),
      item(
        IecTab.myVisits,
        title: l10n.navMyVisits,
        icon: IecAssets.navVisits,
        page: IecPlaceholderScreen(title: l10n.navMyVisits),
      ),
      item(
        IecTab.myRegistrations,
        title: l10n.navMyRegistrations,
        icon: IecAssets.navRegistrations,
        page: IecPlaceholderScreen(title: l10n.navMyRegistrations),
      ),
      item(
        IecTab.profile,
        title: l10n.navProfile,
        icon: IecAssets.navProfile,
        page: IecPlaceholderScreen(
          title: l10n.navProfile,
          onLogout: widget.onLogout,
        ),
      ),
    ];
  }
}
