import 'dart:async';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/shared/widgets/loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';

/// The first-login "Syncing data..." cover for a role's home that lives in a
/// module (Driver, Pickup Supervisor). The same sync and loader as the main
/// home screen: it starts the login Bootstrap and covers [child] until that
/// run ends.
class InitialLoginSyncOverlay extends StatefulWidget {
  const InitialLoginSyncOverlay({
    super.key,
    required this.show,
    required this.child,
    this.sync,
    this.homeBusy,
  });

  /// True only when the home is opened straight from signing in.
  final bool show;
  final Widget child;

  /// Replaces the login Bootstrap (tests).
  final Future<void> Function()? sync;

  /// Whether [child] is still reading its first data (tests).
  final bool Function()? homeBusy;

  @override
  State<InitialLoginSyncOverlay> createState() =>
      _InitialLoginSyncOverlayState();
}

class _InitialLoginSyncOverlayState extends State<InitialLoginSyncOverlay> {
  late bool _syncing = widget.show;

  @override
  void initState() {
    super.initState();
    if (_syncing) {
      // No spinner of the home's own behind the see-through cover.
      OutboundLiveLoading.covered = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_run()));
    }
  }

  Future<void> _run() async {
    final sync =
        widget.sync ??
        () => BootstrapSyncService.instance.triggerBootstrap(
          trigger: BootstrapTrigger.initialLogin,
        );
    try {
      await Future.wait<void>([
        sync(),
        Future<void>.delayed(const Duration(milliseconds: 500)),
      ]);
      await _waitForHome();
    } finally {
      OutboundLiveLoading.covered = false;
      if (mounted) setState(() => _syncing = false);
    }
  }

  @override
  void dispose() {
    if (_syncing) OutboundLiveLoading.covered = false;
    super.dispose();
  }

  /// After the sync the home still opens the session and reads SQLite: the
  /// cover stays until that is done (two quiet checks running), so no second
  /// spinner shows. Never longer than [_homeTimeout].
  Future<void> _waitForHome() async {
    final busy = widget.homeBusy ?? () => OutboundLiveLoading.busy;
    var quiet = 0;
    for (
      var waited = Duration.zero;
      mounted && quiet < 2 && waited < _homeTimeout;
      waited += _homeCheck
    ) {
      await Future<void>.delayed(_homeCheck);
      quiet = busy() ? 0 : quiet + 1;
    }
  }

  static const _homeCheck = Duration(milliseconds: 150);
  static const _homeTimeout = Duration(seconds: 10);

  @override
  Widget build(BuildContext context) => PopScope(
    // Back does not leave the app half way through the first download.
    canPop: !_syncing,
    child: Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (_syncing)
          Positioned.fill(
            key: const Key('module-initial-login-loader'),
            child: ColoredBox(
              key: const Key('module-initial-login-loader-overlay'),
              // The home (zeros until synced) shows faintly behind.
              color: Colors.white.withValues(alpha: 0.95),
              child: SafeArea(
                child: Material(
                  type: MaterialType.transparency,
                  child: LoadingWidget(
                    isLoading: true,
                    message: context.l10n.homeInitialDataSyncing,
                    subtitle: context.l10n.homeInitialDataSyncingSubtitle,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
