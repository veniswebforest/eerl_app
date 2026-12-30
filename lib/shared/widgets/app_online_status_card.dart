import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:eerl_app/core/providers/network_provider.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/features/home/widgets/home_styles.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';

/// The online status card at the top of every role's home: the same look,
/// the same words and the same Sync Now rule for the Collection Agent,
/// Collection Supervisor, Driver, Pickup Supervisor and IEC Executive.
///
/// * Online, nothing waiting: "You're Online" · "Data Already Synced", no
///   button.
/// * Online, changes waiting in the outbox: "You're Online" ·
///   "3 item(s) pending sync", and **Sync Now** on the right.
/// * Online, but the last download failed: the server's sentence when it
///   refused the person (their centre is closed for now), else that the
///   latest data could not be fetched, and **Sync Now** to try again.
/// * Offline: "Offline" in red · "No internet connection" (or the waiting
///   count), no button: nothing can be sent without the internet.
///
/// Sync Now shows only when the outbox has entries ([pendingCount] > 0) or
/// the last download failed,
/// the phone is online and the screen can sync ([onSyncNow] not null).
/// While [onSyncNow] runs, the button shows a spinner and ignores taps.
///
/// [isOffline]: pass the role's own network state; leave null to follow the
/// app's [NetworkProvider] (online when there is none, e.g. a module's own
/// tests).
class AppOnlineStatusCard extends StatefulWidget {
  const AppOnlineStatusCard({
    super.key,
    required this.pendingCount,
    this.isOffline,
    this.onSyncNow,
    this.syncKey = const Key('home-sync-now-button'),
  });

  /// Entries in the outbox not sent yet (queued, sending or failed).
  final int pendingCount;
  final bool? isOffline;
  final FutureOr<void> Function()? onSyncNow;

  /// The Sync Now button's key; each role keeps the key its tests use.
  final Key syncKey;

  @override
  State<AppOnlineStatusCard> createState() => _AppOnlineStatusCardState();
}

class _AppOnlineStatusCardState extends State<AppOnlineStatusCard> {
  bool _syncing = false;

  Future<void> _sync() async {
    final onSyncNow = widget.onSyncNow;
    if (onSyncNow == null || _syncing) return;
    setState(() => _syncing = true);
    try {
      await onSyncNow();
    } catch (_) {
      // Offline or the server is down: the entries stay in the outbox and
      // the count still shows them.
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final offline =
        widget.isOffline ??
        context.watch<NetworkProvider?>()?.isOffline ??
        false;
    final pending = widget.pendingCount;
    final problem = offline
        ? null
        : context.watch<BootstrapSyncService?>()?.downloadProblem;
    final title = offline
        ? l10n?.offlineStatus ?? 'Offline'
        : l10n?.onlineStatus ?? 'You’re Online';
    final subtitle = problem?.message != null
        ? problem!.message!
        : pending > 0
        ? l10n?.syncPendingItems(pending) ?? '$pending item(s) pending sync'
        : offline
        ? l10n?.offlineStatusSubtitle ?? 'No internet connection'
        : problem != null
        ? l10n?.syncDownloadFailedTitle ?? 'Could Not Get the Latest Data'
        : l10n?.syncAlreadySyncedTitle ?? 'Data Already Synced';
    final showSync =
        !offline &&
        (pending > 0 || problem != null) &&
        widget.onSyncNow != null;
    final colour = offline ? AppColors.red600 : AppColors.primary500;

    // The server's sentence is long: it gets the card's width, and the
    // button goes under it.
    final stacked = problem?.message != null;
    final button = ElevatedButton(
      key: widget.syncKey,
      onPressed: _sync,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary500,
        foregroundColor: AppColors.neutral50,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        minimumSize: const Size(0, 40),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 0,
        textStyle: AppTextStyles.boldH9_12,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // The label keeps the width while the spinner shows.
          Opacity(
            opacity: _syncing ? 0 : 1,
            child: Text(l10n?.syncNow ?? 'Sync Now'),
          ),
          if (_syncing)
            const SizedBox(
              key: Key('app-sync-busy'),
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            ),
        ],
      ),
    );

    return Semantics(
      container: true,
      label: '$title. $subtitle',
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
        decoration: BoxDecoration(
          color: AppColors.neutral50,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [HomeStyles.cardShadow],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colour.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    offline ? Icons.wifi_off_rounded : Icons.wifi_rounded,
                    color: colour,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ExcludeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.semiboldH8_16.copyWith(
                            color: colour,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          // The server's sentence is shown whole.
                          maxLines: problem == null ? 2 : null,
                          overflow: problem == null
                              ? TextOverflow.ellipsis
                              : null,
                          style: AppTextStyles.mediumSH8_14.copyWith(
                            color: problem == null
                                ? AppColors.neutral600
                                : AppColors.red600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // No outbox entries: nothing to send, so no button at all
                // (not a disabled one).
                if (showSync && !stacked) ...[const SizedBox(width: 8), button],
              ],
            ),
            if (showSync && stacked) ...[
              const SizedBox(height: 10),
              Align(alignment: AlignmentDirectional.centerEnd, child: button),
            ],
          ],
        ),
      ),
    );
  }
}
