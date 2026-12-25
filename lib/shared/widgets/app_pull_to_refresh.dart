import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Pull down to refresh, the same on every Home and list screen of every
/// role: the green spinner comes down from the top while [onRefresh] runs
/// (send what waits in the outbox, then download with `/bootstrap`).
///
/// Wrap the screen's body (or the whole screen). Any list inside that
/// scrolls up and down can be pulled, however deep it sits, and a list too
/// short to scroll (or an empty state in a scroll view) can be pulled too:
/// that is when people pull most.
///
/// With [onRefresh] null the child shows as it is (sample data, a preview).
class AppPullToRefresh extends StatelessWidget {
  const AppPullToRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  final Future<void> Function()? onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final refresh = onRefresh;
    if (refresh == null) return child;
    return RefreshIndicator(
      key: const Key('app-pull-to-refresh'),
      color: AppColors.primary500,
      backgroundColor: AppColors.neutral50,
      // A failed sync must not leave the spinner up or throw into the
      // gesture: the screens show their own offline and error states.
      onRefresh: () async {
        try {
          await refresh();
        } on Object {
          // Nothing to add here.
        }
      },
      // Any vertical list of the screen, not only the outermost one; a
      // sideways row of chips never starts a refresh.
      notificationPredicate: (notification) =>
          notification.metrics.axis == Axis.vertical,
      child: ScrollConfiguration(
        behavior: _AlwaysPullable(ScrollConfiguration.of(context)),
        child: child,
      ),
    );
  }
}

/// The surrounding scroll behaviour, with lists that can always be pulled.
class _AlwaysPullable extends ScrollBehavior {
  const _AlwaysPullable(this.base);

  final ScrollBehavior base;

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      AlwaysScrollableScrollPhysics(parent: base.getScrollPhysics(context));

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => base.buildOverscrollIndicator(context, child, details);

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => base.buildScrollbar(context, child, details);

  @override
  TargetPlatform getPlatform(BuildContext context) => base.getPlatform(context);

  @override
  Set<PointerDeviceKind> get dragDevices => base.dragDevices;

  @override
  bool shouldNotify(_AlwaysPullable oldDelegate) => base != oldDelegate.base;
}
