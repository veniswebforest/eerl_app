import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_layout.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_empty_illustration.dart';
import 'package:flutter/material.dart';

/// Shown after sign-in when the person cannot use the app: none of the
/// account's roles has screens here (it says so and offers only Log out), or
/// the server says why in [message] (their centre is closed for now, none is
/// assigned yet) and [onRetry] asks again.
class NoRoleAccessScreen extends StatefulWidget {
  const NoRoleAccessScreen({
    super.key,
    this.identifier,
    this.title,
    this.message,
    this.onRetry,
    required this.onLogout,
  });

  /// The number (or email) that signed in, when it is known.
  final String? identifier;

  /// The server's own title and sentence instead of the "no role" ones.
  final String? title;
  final String? message;

  /// Asks the server again; opens the app when the answer has changed.
  final Future<void> Function()? onRetry;

  /// Signs out and returns to the login screen.
  final Future<void> Function() onLogout;

  @override
  State<NoRoleAccessScreen> createState() => _NoRoleAccessScreenState();
}

class _NoRoleAccessScreenState extends State<NoRoleAccessScreen> {
  var _leaving = false;
  var _retrying = false;

  Future<void> _retry() async {
    if (_retrying || _leaving) return;
    setState(() => _retrying = true);
    try {
      await widget.onRetry!();
    } finally {
      if (mounted) setState(() => _retrying = false);
    }
  }

  Future<void> _logout() async {
    if (_leaving) return;
    setState(() => _leaving = true);
    try {
      await widget.onLogout();
    } finally {
      if (mounted) setState(() => _leaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final who = widget.identifier?.trim() ?? '';
    return PopScope(
      // Nothing is behind this screen: back does not return to a home.
      canPop: false,
      child: Scaffold(
        key: const Key('no-role-access-screen'),
        backgroundColor: AppColors.backgroundColor,
        body: SafeArea(
          child: AppLayout.centered(
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const AppEmptyIllustration(),
                            const SizedBox(height: 24),
                            Text(
                              widget.title ?? l10n.noRoleAccessTitle,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.semiboldH6_20.copyWith(
                                color: AppColors.neutral950,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              widget.message ??
                                  (who.isEmpty
                                      ? l10n.noRoleAccessMessage
                                      : l10n.noRoleAccessMessageFor(who)),
                              key: const Key('no-role-access-message'),
                              textAlign: TextAlign.center,
                              style: AppTextStyles.mediumSH8_14.copyWith(
                                color: AppColors.neutral600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (widget.onRetry != null) ...[
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton(
                        key: const Key('no-role-access-retry'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary600,
                          side: const BorderSide(color: AppColors.primary500),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _retrying || _leaving ? null : _retry,
                        child: _retrying
                            ? const SizedBox.square(
                                dimension: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  color: AppColors.primary500,
                                ),
                              )
                            : Text(
                                l10n.uiTryAgain,
                                style: AppTextStyles.boldH8_14,
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      key: const Key('no-role-access-logout'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary500,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _leaving ? null : _logout,
                      child: _leaving
                          ? const SizedBox.square(
                              dimension: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: AppColors.neutral50,
                              ),
                            )
                          : Text(
                              l10n.drawerLogout,
                              style: AppTextStyles.boldH8_14.copyWith(
                                color: AppColors.neutral50,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
