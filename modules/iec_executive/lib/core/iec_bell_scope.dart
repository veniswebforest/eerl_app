import 'package:flutter/widgets.dart';
import 'package:iec_executive/core/iec_coming_soon.dart';

/// Lets a bell anywhere under the dashboard open Notifications.
class IecBellScope extends InheritedWidget {
  const IecBellScope({
    super.key,
    required this.onBell,
    required super.child,
    this.unread = true,
  });

  final VoidCallback onBell;

  /// Something is not read yet: every bell shows the red dot.
  final bool unread;

  static bool unreadOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<IecBellScope>()?.unread ??
      true;

  static void ring(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<IecBellScope>();
    scope == null ? showIecComingSoon(context) : scope.onBell();
  }

  @override
  bool updateShouldNotify(IecBellScope oldWidget) => oldWidget.unread != unread;
}
