import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/features/auth/view/no_role_access_screen.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:flutter/material.dart';

/// Shown after sign-in when `me.setup` says the person cannot use the app now
/// (docs, 30 Dec 2026): their centre is closed, or none is assigned. It shows
/// the server's sentence; Try again downloads, and opens Home once that works.
class AccountSetupScreen extends StatefulWidget {
  const AccountSetupScreen({
    super.key,
    required this.issue,
    required this.onOpenHome,
    required this.onLogout,
    this.sync,
  });

  final String issue;
  final Future<void> Function() onOpenHome;
  final Future<void> Function() onLogout;

  /// The app's own sync service when not given.
  final BootstrapSyncService? sync;

  @override
  State<AccountSetupScreen> createState() => _AccountSetupScreenState();
}

class _AccountSetupScreenState extends State<AccountSetupScreen> {
  late String _issue = widget.issue;

  Future<void> _retry() async {
    final sync = widget.sync ?? BootstrapSyncService.instance;
    final before = sync.revision;
    await sync.triggerBootstrap(trigger: BootstrapTrigger.pullToRefresh);
    if (!mounted) return;
    if (sync.revision > before) {
      await widget.onOpenHome();
      return;
    }
    // Still refused, perhaps for another reason: the newest sentence.
    final message = sync.downloadProblem?.message;
    if (message != null) setState(() => _issue = message);
  }

  @override
  Widget build(BuildContext context) => NoRoleAccessScreen(
    title: context.l10n.accountSetupTitle,
    message: _issue,
    onRetry: _retry,
    onLogout: widget.onLogout,
  );
}
