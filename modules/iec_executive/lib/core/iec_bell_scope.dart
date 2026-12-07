import 'package:flutter/widgets.dart';
import 'package:iec_executive/core/iec_coming_soon.dart';

/// Lets a bell anywhere under the dashboard open Notifications.
class IecBellScope extends InheritedWidget {
  const IecBellScope({super.key, required this.onBell, required super.child});

  final VoidCallback onBell;

  static void ring(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<IecBellScope>();
    scope == null ? showIecComingSoon(context) : scope.onBell();
  }

  @override
  bool updateShouldNotify(IecBellScope oldWidget) => false;
}
