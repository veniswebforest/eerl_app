import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:pickup_supervisor/core/layout/driver_layout.dart';
import 'package:flutter/material.dart';
import 'package:eerl_app/shared/widgets/app_language_selector.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:eerl_app/shared/widgets/cached_app_image.dart';
import 'package:pickup_supervisor/features/profile/data/driver_profile_live_data.dart';
import 'package:pickup_supervisor/features/profile/data/sync_status_live.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';
import 'package:eerl_app/shared/widgets/app_version_label.dart';
import 'package:eerl_app/features/profile/widgets/profile_actions_section.dart';

const _package = 'pickup_supervisor';
const _driverIcons = 'assets/icons/driver/profile';
const _driverImages = 'assets/images/driver/profile';
// Shared with the supervisor profile (same Figma components).
const _sharedIcons = 'assets/icons/supervisor/profile';

const _cardShadow = BoxShadow(
  color: Color(0x1A000000),
  blurRadius: 5,
  offset: Offset(0, 2),
);

/// Driver "User Profile" screen (DR-M04). Mirrors the supervisor profile but
/// with driver details (warehouse, driver code) and no End My Day action.
class DriverProfileScreen extends StatelessWidget {
  const DriverProfileScreen({super.key, this.onLogout});

  /// Called when the user confirms logout. The host signs out and navigates
  /// to the login screen.
  final Future<void> Function(BuildContext context)? onLogout;

  @override
  Widget build(BuildContext context) =>
      DriverLocalizationScope(child: _DriverProfileView(onLogout: onLogout));
}

class _DriverProfileView extends StatefulWidget {
  const _DriverProfileView({this.onLogout});

  final Future<void> Function(BuildContext context)? onLogout;

  @override
  State<_DriverProfileView> createState() => _DriverProfileViewState();
}

class _DriverProfileViewState extends State<_DriverProfileView> {
  // The design sample, used only without a live session (previews, tests).
  bool _hasPendingSync = true;

  Future<T?> _dialog<T>(Widget child) => showDialog<T>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: .58),
    builder: (_) => DriverLocalizationScope(child: child),
  );

  /// Sync data: the outbox count and the last sync from SQLite. "Sync Now"
  /// sends the outbox and syncs; the result says whether it all went.
  Future<void> _showSync() async {
    final session = OutboundLiveSession.of(context);
    if (session == null) {
      final synced = await _dialog<bool>(const _SyncOfflineDialog());
      if (!mounted || synced != true) return;
      setState(() => _hasPendingSync = false);
      await _dialog<void>(const _AlreadySyncedDialog());
      return;
    }
    var status = await SyncStatusLive.load(session);
    if (!mounted) return;
    if (!status.allSent) {
      // Sync Now sends every outbox entry to its API (as the main app's Sync
      // data does) while the dialog shows a loader; the download of fresh
      // server data then runs on in the background.
      final go = await _dialog<bool>(
        _SyncOfflineDialog(
          status: status,
          onSync: () => session.syncNow(waitForRefresh: false),
        ),
      );
      if (!mounted || go != true) return;
      status = await SyncStatusLive.load(session);
      if (!mounted) return;
      if (!status.allSent) {
        await _dialog<void>(_SyncNotDoneDialog(status: status));
        return;
      }
    }
    await _dialog<void>(_AlreadySyncedDialog(status: status));
  }

  /// Logout warns with the live count of changes not sent yet.
  Future<void> _showLogout() async {
    final session = OutboundLiveSession.of(context);
    final status = session == null ? null : await SyncStatusLive.load(session);
    if (!mounted) return;
    await _dialog<void>(
      _LogoutDialog(
        showPendingWarning: status == null
            ? _hasPendingSync
            : status.notSent > 0,
        notSent: status?.notSent,
        onLogout: widget.onLogout == null
            ? null
            : () => widget.onLogout!(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    return Scaffold(
      backgroundColor: DriverColors.backgroundColor,
      body: Container(
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              DriverColors.primary200,
              DriverColors.primary100,
              DriverColors.cool50,
              DriverColors.cool50,
            ],
            stops: [0, .25, .45, 1],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            key: const Key('driver-profile-scroll'),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: DriverLayout.pageWidth(
                    MediaQuery.sizeOf(context).width,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _Header(),
                    const SizedBox(height: 16),
                    OutboundLiveBuilder<DriverProfileLive>(
                      load: DriverProfileLive.load,
                      fallback: _Hero(l10n: l10n),
                      builder: (context, live, _) =>
                          _Hero(l10n: l10n, live: live),
                    ),
                    const SizedBox(height: 16),
                    _SectionTitle(l10n.profileAccountInformation),
                    const SizedBox(height: 12),
                    OutboundLiveBuilder<DriverProfileLive>(
                      load: DriverProfileLive.load,
                      fallback: _InfoCard(l10n: l10n),
                      builder: (context, live, _) =>
                          _InfoCard(l10n: l10n, live: live),
                    ),
                    const SizedBox(height: 18),
                    ProfileActionsSection(
                      keyPrefix: 'driver-profile',
                      onSync: _showSync,
                      onLogout: _showLogout,
                    ),
                    const AppVersionLabel(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    return Row(
      children: [
        Material(
          color: DriverColors.primary500,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            key: const Key('driver-profile-back'),
            onTap: () => Navigator.of(context).maybePop(),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: SvgPicture.asset(
                'assets/icons/driver/stops_v2/back.svg',
                package: _package,
                width: 20,
                height: 20,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.profileTitle,
                style: DriverTextStyles.semibold20.copyWith(
                  color: DriverColors.neutral950,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.profileSubtitle,
                style: DriverTextStyles.medium14.copyWith(
                  color: DriverColors.neutral600,
                ),
              ),
            ],
          ),
        ),
        const AppLanguageSelector(),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.l10n, this.live});
  final DriverLocalizations l10n;

  /// The signed-in driver; null shows the design sample.
  final DriverProfileLive? live;

  @override
  Widget build(BuildContext context) {
    final live = this.live;
    final name = live == null ? l10n.driverProfileUserName : live.name;
    final role = live == null
        ? l10n.driverProfileRoleValue
        : (live.roleName ?? l10n.driverProfileRoleValue);
    final initial = Container(
      width: 64,
      height: 64,
      alignment: Alignment.center,
      color: DriverColors.primary100,
      child: Text(
        name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase(),
        key: const Key('driver-profile-initial'),
        style: DriverTextStyles.semibold20.copyWith(
          color: DriverColors.primary500,
          fontSize: 26,
        ),
      ),
    );
    final Widget photo;
    if (live == null) {
      photo = Image.asset(
        '$_driverImages/ramesh_kumar.png',
        package: _package,
        width: 64,
        height: 64,
        fit: BoxFit.cover,
      );
    } else if ((live.photoUrl ?? '').trim().isEmpty) {
      photo = initial;
    } else {
      photo = CachedAppImage(
        source: live.photoUrl,
        width: 64,
        height: 64,
        placeholder: initial,
      );
    }
    // One compact row: photo, then the name and the role under it.
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: DriverColors.neutral50,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [_cardShadow],
      ),
      child: Row(
        children: [
          ClipOval(child: photo),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  key: const Key('driver-profile-name'),
                  style: DriverTextStyles.semibold18.copyWith(
                    color: DriverColors.neutral950,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: DriverColors.primary100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    role,
                    style: DriverTextStyles.bold12.copyWith(
                      color: DriverColors.primary400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: DriverTextStyles.semibold14.copyWith(color: DriverColors.neutral950),
  );
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.l10n, this.live});
  final DriverLocalizations l10n;

  /// The signed-in driver; null shows the design sample.
  final DriverProfileLive? live;

  @override
  Widget build(BuildContext context) {
    final live = this.live;
    // Live: what the phone has; "—" when the server has not sent it.
    String value(String? text, String sample) => live == null
        ? sample
        : ((text ?? '').trim().isEmpty ? '—' : text!.trim());
    final rows = [
      _InfoRow(
        '$_driverIcons/warehouse.svg',
        l10n.driverProfileWarehouseLabel,
        value(live?.warehouse, l10n.driverProfileWarehouseValue),
      ),
      _InfoRow(
        '$_driverIcons/driver_code.svg',
        l10n.driverProfileDriverCodeLabel,
        value(live?.driverCode, l10n.driverProfileDriverCodeValue),
      ),
      _InfoRow(
        '$_sharedIcons/mobile.svg',
        l10n.profileMobileNumber,
        value(live?.phone, l10n.driverProfileMobileValue),
      ),
      _InfoRow(
        '$_sharedIcons/role.svg',
        l10n.profileRoleLabel,
        value(
          live?.roleName ?? (live == null ? null : l10n.driverProfileRoleValue),
          l10n.driverProfileRoleValue,
        ),
      ),
      _InfoRow(
        '$_sharedIcons/session_expiry.svg',
        l10n.profileSessionExpires,
        value(live?.sessionExpires, l10n.profileSessionValue),
      ),
    ];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: DriverColors.neutral50,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [_cardShadow],
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            rows[i],
            if (i != rows.length - 1) ...const [
              SizedBox(height: 16),
              Divider(height: 1, color: DriverColors.cool400),
              SizedBox(height: 16),
            ],
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.label, this.value);
  final String icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 40,
        height: 40,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: DriverColors.primary50,
          borderRadius: BorderRadius.circular(10),
        ),
        child: SvgPicture.asset(icon, package: _package),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: DriverTextStyles.semibold14.copyWith(
                color: DriverColors.neutral600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DriverTextStyles.medium14.copyWith(
                fontSize: 16,
                height: 20 / 16,
                color: DriverColors.neutral950,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _SyncOfflineDialog extends StatefulWidget {
  const _SyncOfflineDialog({this.status, this.onSync});

  /// Live outbox and last sync; null shows the design sample.
  final SyncStatusLive? status;

  /// Sends the outbox (live); the dialog closes with true when it is done,
  /// sent or not (the next dialog says which). Null: closes at once.
  final Future<void> Function()? onSync;

  @override
  State<_SyncOfflineDialog> createState() => _SyncOfflineDialogState();
}

class _SyncOfflineDialogState extends State<_SyncOfflineDialog> {
  bool _syncing = false;

  Future<void> _sync() async {
    if (_syncing) return;
    final onSync = widget.onSync;
    if (onSync != null) {
      setState(() => _syncing = true);
      try {
        await onSync();
      } catch (_) {
        // Offline or the server is down: the next dialog counts what is left.
      }
    }
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    final status = widget.status;
    return PopScope(
      canPop: !_syncing,
      child: _ProfileDialog(
        iconAsset: '$_sharedIcons/sync_cloud.svg',
        onClose: () {
          if (!_syncing) Navigator.pop(context);
        },
        title: l10n.profileSyncOfflineData,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: DriverColors.cool400),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  if (status == null)
                    _PendingLine(text: l10n.profileChangesNotSent)
                  else ...[
                    if (status.waiting > 0)
                      _PendingLine(
                        key: const Key('driver-sync-waiting'),
                        text: l10n.liveSyncWaiting(status.waiting),
                      ),
                    if (status.waiting > 0 && status.failed > 0)
                      const SizedBox(height: 12),
                    if (status.failed > 0)
                      _PendingLine(
                        key: const Key('driver-sync-failed'),
                        text: l10n.liveSyncFailed(status.failed),
                        failed: true,
                      ),
                  ],
                  const SizedBox(height: 16),
                  _DialogButton(
                    key: const Key('driver-profile-sync-now'),
                    label: l10n.profileSyncNow,
                    iconAsset: '$_sharedIcons/sync_refresh.svg',
                    busy: _syncing,
                    onPressed: _sync,
                  ),
                ],
              ),
            ),
            if (status != null) ...[
              const SizedBox(height: 12),
              _LastSynced(status: status),
            ],
          ],
        ),
      ),
    );
  }
}

/// After Sync Now, when changes are still on the phone (offline, or the
/// server refused some).
class _SyncNotDoneDialog extends StatelessWidget {
  const _SyncNotDoneDialog({required this.status});
  final SyncStatusLive status;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    return _ProfileDialog(
      iconAsset: '$_sharedIcons/sync_cloud.svg',
      onClose: () => Navigator.pop(context),
      title: l10n.liveSyncNotDoneTitle,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: DriverColors.cool400),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                if (status.waiting > 0)
                  _PendingLine(
                    key: const Key('driver-sync-still-waiting'),
                    text: l10n.liveSyncWaiting(status.waiting),
                  ),
                if (status.waiting > 0 && status.failed > 0)
                  const SizedBox(height: 12),
                if (status.failed > 0)
                  _PendingLine(
                    key: const Key('driver-sync-still-failed'),
                    text: l10n.liveSyncFailed(status.failed),
                    failed: true,
                  ),
                if (status.waiting > 0) ...[
                  const SizedBox(height: 12),
                  Text(
                    l10n.liveSyncOfflineHint,
                    key: const Key('driver-sync-offline-hint'),
                    textAlign: TextAlign.center,
                    style: DriverTextStyles.medium14.copyWith(
                      color: DriverColors.cool700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          _LastSynced(status: status),
          const SizedBox(height: 16),
          _DialogButton(
            key: const Key('driver-profile-sync-not-done-back'),
            label: l10n.profileBack,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}

class _AlreadySyncedDialog extends StatelessWidget {
  const _AlreadySyncedDialog({this.status});

  /// Live last sync; null shows the design (Back only).
  final SyncStatusLive? status;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    final status = this.status;
    return _ProfileDialog(
      iconAsset: '$_sharedIcons/sync_cloud.svg',
      onClose: () => Navigator.pop(context),
      title: l10n.profileDataAlreadySynced,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (status != null) ...[
            Text(
              l10n.liveSyncAllSentHint,
              key: const Key('driver-sync-all-sent'),
              textAlign: TextAlign.center,
              style: DriverTextStyles.medium14.copyWith(
                color: DriverColors.cool950,
              ),
            ),
            const SizedBox(height: 8),
            _LastSynced(status: status),
            const SizedBox(height: 16),
          ],
          _DialogButton(
            key: const Key('driver-profile-synced-back'),
            label: l10n.profileBack,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}

/// One count in the sync box: yellow while waiting, red when refused.
class _PendingLine extends StatelessWidget {
  const _PendingLine({super.key, required this.text, this.failed = false});
  final String text;
  final bool failed;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 40,
        height: 40,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: failed ? DriverColors.red50 : AppStatusColors.pendingSoft,
          borderRadius: BorderRadius.circular(10),
        ),
        child: SvgPicture.asset(
          failed
              ? '$_sharedIcons/logout_warning.svg'
              : '$_sharedIcons/sync_pending_collection.svg',
          package: _package,
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Text(
          text,
          style: DriverTextStyles.semibold16.copyWith(
            color: failed ? DriverColors.red600 : DriverColors.neutral950,
          ),
        ),
      ),
    ],
  );
}

/// "Last synced: 27 Nov 2026, 09:30 PM", or "Not synced yet".
class _LastSynced extends StatelessWidget {
  const _LastSynced({required this.status});
  final SyncStatusLive status;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    return Text(
      status.lastSynced.isEmpty
          ? l10n.liveNeverSynced
          : l10n.liveLastSynced(status.lastSynced),
      key: const Key('driver-sync-last-synced'),
      textAlign: TextAlign.center,
      style: DriverTextStyles.medium12.copyWith(color: DriverColors.cool700),
    );
  }
}

class _LogoutDialog extends StatelessWidget {
  const _LogoutDialog({
    required this.showPendingWarning,
    this.notSent,
    this.onLogout,
  });
  final bool showPendingWarning;

  /// Live count of changes not sent; null shows the design sample.
  final int? notSent;
  final Future<void> Function()? onLogout;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      backgroundColor: DriverColors.neutral50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 335),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                '$_sharedIcons/logout_dialog.svg',
                package: _package,
                width: 57.8123,
                height: 55.5,
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Text(
                  l10n.profileLogoutQuestion,
                  textAlign: TextAlign.center,
                  style: DriverTextStyles.bold20.copyWith(
                    color: DriverColors.neutral950,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.profileLogoutMessage,
                textAlign: TextAlign.center,
                style: DriverTextStyles.medium14.copyWith(
                  color: DriverColors.cool950,
                ),
              ),
              if (showPendingWarning) ...[
                const SizedBox(height: 16),
                Container(
                  key: const Key('driver-profile-logout-warning'),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: DriverColors.red50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(
                        '$_sharedIcons/logout_warning.svg',
                        package: _package,
                        width: 20,
                        height: 20,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          notSent == null
                              ? l10n.driverProfileLogoutWarning
                              : l10n.liveLogoutNotSent(notSent!),
                          style: DriverTextStyles.bold14.copyWith(
                            color: DriverColors.red600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _DialogButton(
                      key: const Key('driver-profile-logout-no'),
                      label: l10n.profileNo,
                      color: DriverColors.cool200,
                      foreground: DriverColors.cool950,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DialogButton(
                      key: const Key('driver-profile-logout-yes'),
                      label: l10n.profileYes,
                      color: DriverColors.red500,
                      onPressed: () async {
                        final logout = onLogout;
                        Navigator.pop(context);
                        if (logout != null) await logout();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileDialog extends StatelessWidget {
  const _ProfileDialog({
    required this.iconAsset,
    required this.title,
    required this.child,
    required this.onClose,
  });
  final String iconAsset;
  final String title;
  final Widget child;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Dialog(
    insetPadding: const EdgeInsets.symmetric(horizontal: 20),
    backgroundColor: DriverColors.neutral50,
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
                  iconAsset,
                  package: _package,
                  width: 79,
                  height: 53,
                ),
                const SizedBox(height: 24),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: DriverTextStyles.bold20.copyWith(
                    color: DriverColors.neutral950,
                  ),
                ),
                const SizedBox(height: 16),
                child,
              ],
            ),
            Positioned(
              right: 0,
              top: 0,
              child: InkWell(
                key: const Key('driver-profile-dialog-close'),
                onTap: onClose,
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: SvgPicture.asset(
                    '$_sharedIcons/sync_close.svg',
                    package: _package,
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

class _DialogButton extends StatelessWidget {
  const _DialogButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.iconAsset,
    this.color = DriverColors.primary500,
    this.foreground = DriverColors.neutral50,
    this.busy = false,
  });
  final String label;
  final VoidCallback onPressed;
  final String? iconAsset;
  final Color color;
  final Color foreground;

  /// Working (Sync Now sending): a loader in place of the icon, taps ignored.
  final bool busy;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 52,
    child: ElevatedButton(
      onPressed: busy ? () {} : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: foreground,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // A long Gujarati / Hindi label shrinks a little to fit the
          // button instead of running past it.
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: DriverTextStyles.bold16.copyWith(color: foreground),
              ),
            ),
          ),
          if (busy) ...[
            const SizedBox(width: 8),
            SizedBox(
              key: const Key('driver-dialog-button-busy'),
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: foreground,
              ),
            ),
          ] else if (iconAsset != null) ...[
            const SizedBox(width: 8),
            SvgPicture.asset(
              iconAsset!,
              package: _package,
              width: 20,
              height: 20,
            ),
          ],
        ],
      ),
    ),
  );
}
