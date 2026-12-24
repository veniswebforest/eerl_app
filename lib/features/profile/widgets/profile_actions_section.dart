import 'dart:async';

import 'package:eerl_app/core/extensions/app_localization_scope.dart';
import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/logging/app_logger.dart';
import 'package:eerl_app/core/providers/app_lock_provider.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/profile/service/outbox_export_service.dart';
import 'package:eerl_app/features/profile/view/delete_account_screen.dart';
import 'package:eerl_app/features/profile/widgets/profile_action_card.dart';
import 'package:eerl_app/features/profile/widgets/profile_assets.dart';
import 'package:eerl_app/shared/widgets/app_snackbar.dart';
import 'package:eerl_app/shared/widgets/app_top_notification.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

/// The Actions and Account part of the Profile screen, the same for every
/// role: Sync Data, Export Outbox, App Lock, then Logout and Delete Account.
///
/// A role gives only its own sync and logout popups. [keyPrefix] starts the
/// keys of the rows (`<prefix>-sync-data`, `<prefix>-logout`, …).
class ProfileActionsSection extends StatelessWidget {
  const ProfileActionsSection({
    super.key,
    required this.onSync,
    required this.onLogout,
    this.onDeleteAccount,
    this.keyPrefix = 'profile',
  });

  final VoidCallback onSync;
  final VoidCallback onLogout;

  /// Null opens [DeleteAccountScreen].
  final VoidCallback? onDeleteAccount;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) => AppLocalizationScope(
    child: Builder(
      builder: (context) {
        final l10n = context.l10n;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionTitle(l10n.profileActions),
            const SizedBox(height: 12),
            ProfileActionCard(
              key: Key('$keyPrefix-sync-data'),
              icon: ProfileAssets.syncData,
              iconColor: AppColors.primary500,
              arrowIcon: ProfileAssets.arrowRight,
              title: l10n.profileSyncData,
              subtitle: l10n.profileSyncSubtitle,
              onTap: onSync,
            ),
            const SizedBox(height: 12),
            _ExportOutboxCard(keyPrefix: keyPrefix),
            const SizedBox(height: 12),
            _AppLockCard(keyPrefix: keyPrefix),
            const SizedBox(height: 16),
            _SectionTitle(l10n.profileAccount),
            const SizedBox(height: 12),
            ProfileActionCard(
              key: Key('$keyPrefix-logout'),
              icon: ProfileAssets.logout,
              arrowIcon: ProfileAssets.logoutArrowRight,
              title: l10n.drawerLogout,
              subtitle: l10n.profileLogoutSubtitle,
              destructive: true,
              onTap: onLogout,
            ),
            const SizedBox(height: 12),
            ProfileActionCard(
              key: Key('$keyPrefix-delete-account'),
              icon: ProfileAssets.deleteAccount,
              arrowIcon: ProfileAssets.logoutArrowRight,
              title: l10n.profileDeleteAccount,
              subtitle: l10n.profileDeleteAccountSubtitle,
              destructive: true,
              onTap: onDeleteAccount ?? () => DeleteAccountScreen.open(context),
            ),
          ],
        );
      },
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: AppTextStyles.semiboldH9_14.copyWith(color: AppColors.neutral950),
  );
}

/// Shares the rows still waiting in the outbox as a text file.
class _ExportOutboxCard extends StatefulWidget {
  const _ExportOutboxCard({required this.keyPrefix});

  final String keyPrefix;

  @override
  State<_ExportOutboxCard> createState() => _ExportOutboxCardState();
}

class _ExportOutboxCardState extends State<_ExportOutboxCard> {
  bool _exporting = false;

  Future<void> _export() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    final l10n = context.l10n;
    try {
      final bytes = await OutboxExportService().buildTextExport();
      if (!mounted) return;
      // An iPad opens the share popover from this card.
      final box = context.findRenderObject();
      final origin = box is RenderBox && box.hasSize
          ? box.localToGlobal(Offset.zero) & box.size
          : null;
      final timestamp = DateTime.now().toUtc().toIso8601String().replaceAll(
        RegExp(r'[:.]'),
        '-',
      );
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: 'text/plain')],
          fileNameOverrides: ['eerl_outbox_$timestamp.txt'],
          title: l10n.profileExportOutbox,
          subject: l10n.profileExportOutbox,
          sharePositionOrigin: origin,
        ),
      );
    } catch (error) {
      AppLogger.error('OUTBOX_EXPORT', error.toString());
      if (!mounted) return;
      AppTopNotification.show(
        context,
        key: Key('${widget.keyPrefix}-export-outbox-error'),
        title: l10n.toastExportFailed,
        subtitle: l10n.profileExportOutboxFailed,
        tone: AppTopNotificationTone.error,
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) => ProfileActionCard(
    key: Key('${widget.keyPrefix}-export-outbox'),
    iconData: Icons.ios_share_rounded,
    arrowIcon: ProfileAssets.arrowRight,
    title: context.l10n.profileExportOutbox,
    subtitle: context.l10n.profileExportOutboxSubtitle,
    onTap: _exporting ? null : () => unawaited(_export()),
  );
}

/// Opens the app with the phone's own lock. One setting per phone.
class _AppLockCard extends StatelessWidget {
  const _AppLockCard({required this.keyPrefix});

  final String keyPrefix;

  Future<void> _change(
    BuildContext context,
    AppLockProvider lock,
    bool on,
  ) async {
    final l10n = context.l10n;
    final success = await lock.setLockEnabled(on);
    if (!context.mounted) return;
    if (success) {
      AppSnackbar.success(
        context,
        title: on ? l10n.toastAppLockOn : l10n.toastAppLockOff,
        message: on ? l10n.toastAppLockOnMessage : l10n.toastAppLockOffMessage,
      );
    } else if (on) {
      AppSnackbar.error(
        context,
        title: l10n.toastAppLockNotOn,
        message: lock.lastErrorMessage ?? l10n.profileAppLockNotConfirmed,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Null only where the module runs alone, without the app around it.
    final lock = context.watch<AppLockProvider?>();
    final on = lock?.isLockEnabled ?? false;
    return ProfileActionCard(
      key: Key('$keyPrefix-app-lock'),
      iconData: Icons.lock_outline_rounded,
      title: context.l10n.uiAppLock,
      subtitle: on
          ? context.l10n.profileAppLockOn
          : context.l10n.profileAppLockOff,
      trailing: Switch.adaptive(
        key: Key('$keyPrefix-app-lock-switch'),
        value: on,
        activeThumbColor: AppColors.primary500,
        activeTrackColor: AppColors.primary500.withValues(alpha: 0.8),
        onChanged: lock == null
            ? null
            : (value) => unawaited(_change(context, lock, value)),
      ),
    );
  }
}
