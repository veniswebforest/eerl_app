import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/network/internet_connectivity_service.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/features/bootstrap/service/outgoing_sync_service.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';

import 'package:eerl_app/shared/widgets/app_confirmation_dialog.dart';
import 'package:eerl_app/shared/widgets/app_top_notification.dart';

import '../model/sync_data_status.dart';
import 'profile_assets.dart';
import 'sync_failed_items.dart';

Future<void> showSyncDataDialog(
  BuildContext context, {
  int? pendingCount,
}) async {
  final count =
      pendingCount ??
      (await EerlLocalRepository.instance.getSyncStatus()).outboxCount;
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.56),
    builder: (_) => SyncDataDialog(
      initialStatus: count == 0
          ? SyncDataStatus.synced
          : SyncDataStatus.pending,
      pendingCount: count,
      // Nothing to send: ask the server before saying all is synced.
      checkServer: count == 0,
    ),
  );
}

class SyncDataDialog extends StatefulWidget {
  const SyncDataDialog({
    super.key,
    this.initialStatus = SyncDataStatus.pending,
    this.pendingCount = 0,
    this.hasInternetAccess,
    this.syncPendingEntries,
    this.loadSyncStatus,
    this.refreshAfterSync,
    this.loadFailedItems,
    this.discardFailedItem,
    this.checkServer = false,
    this.downloadProblem,
  });

  /// Downloads when it opens, and says so if that fails (30 Dec 2026).
  final bool checkServer;

  /// Why the last download failed; the sync service's own when not given.
  final DownloadProblem? Function()? downloadProblem;

  final SyncDataStatus initialStatus;
  final int pendingCount;
  final Future<bool> Function()? hasInternetAccess;
  final Future<void> Function()? syncPendingEntries;
  final Future<SyncStatusModel> Function()? loadSyncStatus;
  final Future<void> Function()? refreshAfterSync;

  /// The changes the server refused; the phone's own when not given.
  final Future<List<FailedOutboxItemModel>> Function()? loadFailedItems;
  final Future<bool> Function(int seq)? discardFailedItem;

  @override
  State<SyncDataDialog> createState() => _SyncDataDialogState();
}

class _SyncDataDialogState extends State<SyncDataDialog> {
  late SyncDataStatus _status = widget.initialStatus;
  late int _pendingCount = widget.pendingCount;
  bool _syncing = false;
  bool _internetUnavailable = false;
  bool _checking = false;
  DownloadProblem? _problem;
  List<FailedOutboxItemModel> _failed = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_loadFailed());
    if (widget.checkServer) {
      _checking = true;
      unawaited(_check());
    }
  }

  /// Asks the server for the latest data. Offline there is nothing to ask:
  /// what was true before stays.
  Future<void> _check() async {
    if (!_checking) setState(() => _checking = true);
    try {
      final hasInternet =
          await (widget.hasInternetAccess ??
              InternetConnectivityService.instance.hasInternetAccess)();
      if (hasInternet) await _refreshInBackground();
    } finally {
      if (mounted) {
        setState(() {
          _checking = false;
          _problem = _currentProblem();
        });
      }
    }
  }

  DownloadProblem? _currentProblem() =>
      (widget.downloadProblem ??
      () => BootstrapSyncService.instance.downloadProblem)();

  Future<void> _loadFailed() async {
    try {
      final failed =
          await (widget.loadFailedItems ??
              EerlLocalRepository.instance.getFailedOutboxItems)();
      if (mounted) setState(() => _failed = failed);
    } catch (_) {
      // The count above still says something waits.
    }
  }

  /// Discard my change: asks first, then the refused record leaves the
  /// phone and the next download brings the server's version.
  Future<void> _discard(FailedOutboxItemModel item) async {
    final l10n = context.l10n;
    final name = SyncFailedItems.nameOf(l10n, item);
    final confirmed = await AppConfirmationDialog.show(
      context: context,
      title: l10n.syncDiscardTitle,
      message: l10n.syncDiscardMessage,
      cancelLabel: l10n.cancel,
      confirmLabel: l10n.syncFailedDiscard,
      confirmColor: AppColors.red600,
      dialogKey: const Key('sync-discard-dialog'),
      confirmButtonKey: const Key('sync-discard-confirm'),
    );
    if (!confirmed || !mounted) return;
    setState(() => _syncing = true);
    try {
      await (widget.discardFailedItem ??
          OutgoingSyncService.instance.discardFailedItem)(item.seq);
      final status =
          await (widget.loadSyncStatus ??
              EerlLocalRepository.instance.getSyncStatus)();
      await _loadFailed();
      if (!mounted) return;
      setState(() {
        _pendingCount = status.outboxCount;
        _status = status.hasOutboxEntries
            ? SyncDataStatus.pending
            : SyncDataStatus.success;
      });
      AppTopNotification.show(
        context,
        key: const Key('sync-discarded-banner'),
        title: l10n.syncDiscardedTitle,
        subtitle: l10n.syncDiscardedSubtitle(name),
        tone: AppTopNotificationTone.error,
      );
      unawaited(_refreshInBackground());
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  Future<void> _syncAll() async {
    if (_syncing) return;
    final hasInternet =
        await (widget.hasInternetAccess ??
            InternetConnectivityService.instance.hasInternetAccess)();
    if (!mounted) return;
    if (!hasInternet) {
      setState(() => _internetUnavailable = true);
      return;
    }
    setState(() {
      _syncing = true;
      _internetUnavailable = false;
    });
    try {
      await (widget.syncPendingEntries ??
          OutgoingSyncService.instance.retryAllAndDrain)();
      final status =
          await (widget.loadSyncStatus ??
              EerlLocalRepository.instance.getSyncStatus)();
      await _loadFailed();
      if (!mounted) return;
      setState(() {
        _pendingCount = status.outboxCount;
        _status = status.hasOutboxEntries
            ? SyncDataStatus.pending
            : SyncDataStatus.success;
      });
      // Also with a refused change left: the download no longer waits for it.
      unawaited(_refreshInBackground());
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  Future<void> _refreshInBackground() async {
    try {
      await (widget.refreshAfterSync ??
          () => BootstrapSyncService.instance.triggerBootstrap(
            trigger: BootstrapTrigger.pullToRefresh,
          ))();
    } catch (_) {
      // Read from the sync service below.
    }
    // What was sent stays sent, but a failed download is not "synced".
    if (mounted) setState(() => _problem = _currentProblem());
  }

  @override
  Widget build(BuildContext context) {
    final isPending = _status == SyncDataStatus.pending;
    final failed = !isPending && !_checking && _problem != null;
    final title = _checking
        ? context.l10n.syncCheckingTitle
        : failed
        ? context.l10n.syncDownloadFailedTitle
        : switch (_status) {
            SyncDataStatus.pending => context.l10n.syncOfflineDataTitle,
            SyncDataStatus.synced => context.l10n.syncAlreadySyncedTitle,
            SyncDataStatus.success => context.l10n.syncSuccessfulTitle,
          };
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      backgroundColor: AppColors.neutral50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 335),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Stack(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    ProfileAssets.syncCloud,
                    width: 79,
                    height: 53,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    title,
                    key: _status == SyncDataStatus.success && !failed
                        ? const Key('sync-dialog-success')
                        : null,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.boldH6_20.copyWith(
                      color: AppColors.neutral950,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (isPending)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.cool400),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppStatusColors.pendingSoft,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: SvgPicture.asset(
                                  ProfileAssets.syncPendingCollection,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  context.l10n.syncPendingItems(_pendingCount),
                                  key: const Key('sync-dialog-pending-count'),
                                  style: AppTextStyles.semiboldH8_16.copyWith(
                                    color: AppColors.neutral950,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (_internetUnavailable) ...[
                            const SizedBox(height: 12),
                            Text(
                              context.l10n.syncInternetRequired,
                              key: const Key('sync-dialog-offline-message'),
                              textAlign: TextAlign.center,
                              style: AppTextStyles.mediumSH9_12.copyWith(
                                color: AppColors.red600,
                              ),
                            ),
                          ],
                          if (_problem != null && !_syncing) ...[
                            const SizedBox(height: 12),
                            Text(
                              _problem?.message ??
                                  context.l10n.syncDownloadFailedMessage,
                              key: const Key('sync-dialog-problem'),
                              textAlign: TextAlign.center,
                              style: AppTextStyles.mediumSH9_12.copyWith(
                                color: AppColors.red600,
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          _SyncButton(
                            label: context.l10n.syncNow,
                            icon: ProfileAssets.syncRefresh,
                            isLoading: _syncing,
                            onTap: _syncAll,
                          ),
                          if (_failed.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxHeight:
                                    MediaQuery.sizeOf(context).height * .36,
                              ),
                              child: SingleChildScrollView(
                                child: SyncFailedItems(
                                  items: _failed,
                                  busy: _syncing,
                                  onRetry: (_) => _syncAll(),
                                  onDiscard: _discard,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    )
                  else ...[
                    if (failed) ...[
                      Text(
                        _problem?.message ??
                            context.l10n.syncDownloadFailedMessage,
                        key: const Key('sync-dialog-problem'),
                        textAlign: TextAlign.center,
                        style: AppTextStyles.mediumSH8_14.copyWith(
                          color: AppColors.neutral600,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (_checking || failed)
                      _SyncButton(
                        label: context.l10n.uiTryAgain,
                        icon: ProfileAssets.syncRefresh,
                        isLoading: _checking,
                        onTap: _check,
                      )
                    else
                      _SyncButton(
                        label: context.l10n.syncBack,
                        onTap: () => Navigator.pop(context),
                      ),
                  ],
                ],
              ),
              Positioned(
                right: 0,
                top: 0,
                child: InkWell(
                  key: const Key('sync-dialog-close'),
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: SvgPicture.asset(
                      ProfileAssets.syncClose,
                      width: 24,
                      height: 24,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SyncButton extends StatelessWidget {
  const _SyncButton({
    required this.label,
    required this.onTap,
    this.icon,
    this.isLoading = false,
  });
  final String label;
  final FutureOr<void> Function() onTap;
  final String? icon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 52,
    child: ElevatedButton(
      key: ValueKey(icon == null ? 'sync-back-button' : 'sync-now-button'),
      onPressed: isLoading ? null : onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary500,
        foregroundColor: AppColors.neutral50,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: isLoading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.neutral50,
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.boldH7_16,
                  ),
                ),
                if (icon != null) ...[
                  const SizedBox(width: 8),
                  SvgPicture.asset(icon!, width: 20, height: 20),
                ],
              ],
            ),
    ),
  );
}
