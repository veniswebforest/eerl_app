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

import '../model/sync_data_status.dart';
import 'profile_assets.dart';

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
  });

  final SyncDataStatus initialStatus;
  final int pendingCount;
  final Future<bool> Function()? hasInternetAccess;
  final Future<void> Function()? syncPendingEntries;
  final Future<SyncStatusModel> Function()? loadSyncStatus;
  final Future<void> Function()? refreshAfterSync;

  @override
  State<SyncDataDialog> createState() => _SyncDataDialogState();
}

class _SyncDataDialogState extends State<SyncDataDialog> {
  late SyncDataStatus _status = widget.initialStatus;
  late int _pendingCount = widget.pendingCount;
  bool _syncing = false;
  bool _internetUnavailable = false;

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
      if (!mounted) return;
      setState(() {
        _pendingCount = status.outboxCount;
        _status = status.hasOutboxEntries
            ? SyncDataStatus.pending
            : SyncDataStatus.success;
      });
      if (!status.hasOutboxEntries) {
        unawaited(_refreshInBackground());
      }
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
      // The outgoing queue is already drained. A background refresh failure
      // must not hide the successful sync confirmation from the user.
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPending = _status == SyncDataStatus.pending;
    final title = switch (_status) {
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
                    key: _status == SyncDataStatus.success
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
                          const SizedBox(height: 16),
                          _SyncButton(
                            label: context.l10n.syncNow,
                            icon: ProfileAssets.syncRefresh,
                            isLoading: _syncing,
                            onTap: _syncAll,
                          ),
                        ],
                      ),
                    )
                  else
                    _SyncButton(
                      label: context.l10n.syncBack,
                      onTap: () => Navigator.pop(context),
                    ),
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
                Text(label, style: AppTextStyles.boldH7_16),
                if (icon != null) ...[
                  const SizedBox(width: 8),
                  SvgPicture.asset(icon!, width: 20, height: 20),
                ],
              ],
            ),
    ),
  );
}
