import 'package:flutter/widgets.dart';

/// A request to show one of the dashboard's bottom-bar tabs, from a screen
/// pushed above it (e.g. Trip details › Add sources opens Sources).
class PickupSupervisorTabRequest {
  const PickupSupervisorTabRequest(this.pageKey, {this.sourcesTab = 0});

  /// The tab's `pageKey`: home, sources, routes, profile.
  final String pageKey;

  /// On the Sources tab: 0 Sources, 1 Extra Pickups.
  final int sourcesTab;

  /// The dashboard listens and switches tab.
  static final request = ValueNotifier<PickupSupervisorTabRequest?>(null);

  /// Back to the dashboard (the first route) on [pageKey].
  static void open(BuildContext context, String pageKey, {int sourcesTab = 0}) {
    request.value = PickupSupervisorTabRequest(pageKey, sourcesTab: sourcesTab);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}
