import 'package:eerl_app/core/router/app_routes.dart';
import 'package:go_router/go_router.dart';
import 'dart:async';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/auth/presentation/auth_provider.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/features/dashboard/model/bottom_nav_item_model.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/custom_app_bar.dart';
import 'package:eerl_app/shared/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/router/role_home_navigation.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import '../widgets/auth_responsive_body.dart';
import '../widgets/otp_input.dart';
import '../widgets/primary_button.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({
    super.key,
    required this.phoneNumber,
    this.onAuthenticated,
    this.onNoRoleAccess,
    this.onSetupIssue,
    this.loadInitialRole,
    this.startInitialSync,
  });

  final String phoneNumber;
  final ValueChanged<DashboardUserRole>? onAuthenticated;

  /// Instead of opening the "no access" screen (tests).
  final VoidCallback? onNoRoleAccess;

  /// Given by a test: the server says the person cannot use the app now.
  final ValueChanged<String>? onSetupIssue;
  final Future<DashboardUserRole> Function()? loadInitialRole;
  final Future<void> Function()? startInitialSync;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeIn;
  late Animation<Offset> _slideUp;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _fadeIn = CurvedAnimation(parent: _animController, curve: Curves.easeOut);

    _slideUp = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
        );

    _animController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final authProvider = context.read<AuthProvider>();
      if (widget.phoneNumber.isNotEmpty &&
          authProvider.phoneNumber != widget.phoneNumber) {
        authProvider.setPhoneNumber(widget.phoneNumber);
      }
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  /// A code that was emailed to the customer goes to nobody for approval:
  /// the server's own sentence says so ("A sign-in code has been sent to
  /// your email. Check your inbox.").
  String? get _emailedCodeMessage {
    final auth = context.watch<AuthProvider>();
    final answer = auth.sendOtpResponse;
    if (!auth.usesEmail || answer == null) return null;
    if ((answer.supervisorName ?? '').trim().isNotEmpty) return null;
    final message = answer.message?.trim() ?? '';
    return message.isEmpty ? null : message;
  }

  /// Who the code went to. The server names the reporting manager and their
  /// number; the screen showed the agent's own number as the manager's.
  String get _codeSentMessage {
    final l10n = context.l10n;
    final auth = context.watch<AuthProvider>();
    final answer = auth.sendOtpResponse;
    final name = answer?.supervisorName?.trim() ?? '';
    final phone = _maskNumber(answer?.supervisorPhone?.trim() ?? '');
    if (auth.usesEmail && name.isEmpty) {
      return l10n.otpDescription(_maskedPhone);
    }
    if (name.isNotEmpty && phone.isNotEmpty) {
      return l10n.otpDescriptionManager('$name ($phone)');
    }
    if (name.isNotEmpty || phone.isNotEmpty) {
      return l10n.otpDescriptionManager(name.isNotEmpty ? name : phone);
    }
    final message = answer?.message?.trim() ?? '';
    return message.isNotEmpty ? message : l10n.otpDescriptionNoNumber;
  }

  /// "+91 98****11" from a full number; one already masked is left alone.
  static String _maskNumber(String phone) {
    if (phone.isEmpty || phone.contains('*')) return phone;
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) return phone;
    final local = digits.substring(digits.length - 10);
    return '+91 ${local.substring(0, 2)}****${local.substring(8)}';
  }

  /// Who the code is for: the masked number, or the masked email when the
  /// customer signs in by email.
  String get _maskedPhone {
    final email = context.read<AuthProvider>().email;
    if (email.isNotEmpty) {
      final at = email.indexOf('@');
      if (at <= 1) return email;
      return '${email.substring(0, 2)}****${email.substring(at)}';
    }
    if (widget.phoneNumber.length >= 10) {
      return '+91 ${widget.phoneNumber.substring(0, 2)}****${widget.phoneNumber.substring(8)}';
    }
    return '+91 ${widget.phoneNumber}';
  }

  void _onOtpCompleted(String otp) {
    final authProvider = context.read<AuthProvider>();
    authProvider.setOtp(otp);
  }

  void _onOtpChanged(String otp) {
    final authProvider = context.read<AuthProvider>();
    authProvider.setOtp(otp);
  }

  Future<void> _onVerify() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.verifyOtp();
    if (!mounted) return;

    if (success) {
      // verifyOtp only succeeds after the API returns and its validated session
      // is persisted. Navigation must not wait for Bootstrap or image caching.
      final roleKeys = authProvider.verifyOtpResponse?.roles ?? const [];
      // Only the roles the mobile app has screens for.
      final responseRoles = roleKeys
          .map(DashboardUserRoleX.tryFromKey)
          .whereType<DashboardUserRole>()
          .toSet()
          .toList(growable: false);
      if (roleKeys.isNotEmpty && responseRoles.isEmpty) {
        // The account has roles, and none of them works on the phone: say
        // so on its own screen instead of opening somebody else's home.
        final onNoRole = widget.onNoRoleAccess;
        if (onNoRole != null) {
          onNoRole();
          return;
        }
        await AppDatabase.instance.setSyncMeta('active_role', roleKeys.first);
        if (!mounted) return;
        context.go(
          AppRoutes.noRoleAccess,
          extra: authProvider.usesEmail
              ? authProvider.email
              : '+91 ${widget.phoneNumber}',
        );
        return;
      }
      var role = responseRoles.length == 1
          ? responseRoles.single
          : await (widget.loadInitialRole ?? _storedDashboardRole)();
      if (responseRoles.length > 1 && !responseRoles.contains(role)) {
        role = responseRoles.first;
      }
      if (!mounted) return;
      // `me.setup` (30 Dec 2026): their centre is closed for now, or none is
      // assigned. The server says why; Home would only open empty.
      final issue = authProvider.verifyOtpResponse?.me?.setupIssue;
      if (issue != null) {
        final onSetupIssue = widget.onSetupIssue;
        if (onSetupIssue != null) {
          onSetupIssue(issue);
          return;
        }
        await AppDatabase.instance.setSyncMeta('active_role', role.syncMetaKey);
        if (!mounted) return;
        context.go(AppRoutes.accountSetup, extra: issue);
        return;
      }
      if (responseRoles.length > 1) {
        final selected = await _chooseLoginRole(responseRoles, role);
        if (selected == null || !mounted) return;
        role = selected;
      }
      if (!mounted) return;
      final onAuthenticated = widget.onAuthenticated;
      if (onAuthenticated != null) {
        onAuthenticated(role);
        _startInitialSyncAfterNavigation();
      } else {
        // Driver and Pickup Supervisor always store their role; every home
        // then covers itself with the first-login "Syncing data..." loader.
        if (responseRoles.isNotEmpty ||
            role == DashboardUserRole.driver ||
            role == DashboardUserRole.pickupSupervisor ||
            role == DashboardUserRole.iecAgent ||
            role == DashboardUserRole.source) {
          await AppDatabase.instance.setSyncMeta(
            'active_role',
            role.syncMetaKey,
          );
          if (!mounted) return;
        }
        goToRoleHome(context, role, showInitialLoginLoader: true);
      }
      return;
    }

    final errorMessage = authProvider.errorMessage;
    if (errorMessage != null && errorMessage.isNotEmpty) {
      AppSnackbar.error(
        context,
        title: context.l10n.toastLoginFailed,
        message: errorMessage,
      );
    }
  }

  Future<void> _onResend() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.resendOtp();
    if (!mounted) return;
    if (success) {
      AppSnackbar.success(
        context,
        title: context.l10n.toastOtpSent,
        message: context.l10n.otpResentSuccess,
      );
      return;
    }
    final message = authProvider.errorMessage;
    if (message != null && message.isNotEmpty) {
      AppSnackbar.error(
        context,
        title: context.l10n.toastOtpNotSent,
        message: message,
      );
    }
  }

  Future<DashboardUserRole> _storedDashboardRole() async =>
      DashboardUserRoleX.fromKey(
        await AppDatabase.instance.getSyncMeta('active_role'),
      );

  Future<DashboardUserRole?> _chooseLoginRole(
    List<DashboardUserRole> roles,
    DashboardUserRole initialRole,
  ) => showDialog<DashboardUserRole>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => SimpleDialog(
      title: Text(context.l10n.roleSelectTitle),
      children: [
        for (final role in roles)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(dialogContext, role),
            child: Row(
              children: [
                Icon(
                  role == initialRole
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: AppColors.primary500,
                ),
                const SizedBox(width: 12),
                Text(role.syncMetaKey.replaceAll('_', ' ')),
              ],
            ),
          ),
      ],
    ),
  );

  void _startInitialSyncAfterNavigation() {
    final startSync =
        widget.startInitialSync ??
        () => BootstrapSyncService.instance.triggerBootstrap(
          trigger: BootstrapTrigger.initialLogin,
        );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(startSync());
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = context.isDarkMode;
    final authProvider = context.watch<AuthProvider>();

    final isOtpComplete = authProvider.isOtpComplete;
    final hasError = authProvider.hasOtpError;
    final isLoading = authProvider.isLoading;
    final isResending = authProvider.isResending;
    final isVerified = authProvider.isVerified;
    final resendSeconds = authProvider.resendSeconds;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.backgroundDark
          : AppColors.backgroundLight,
      appBar: const CustomAppBar(),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeIn,
          child: SlideTransition(
            position: _slideUp,
            child: AuthResponsiveBody(
              phonePadding: const EdgeInsets.symmetric(horizontal: 28),
              footer: Padding(
                padding: EdgeInsets.only(
                  top: AuthResponsiveBody.isTablet(context) ? 8 : 0,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PrimaryButton(
                      label: l10n.verifyBtn,
                      isEnabled:
                          isOtpComplete &&
                          !isLoading &&
                          !isVerified &&
                          !hasError,
                      isLoading: isLoading && !isResending,
                      onPressed: _onVerify,
                    ),
                    const SizedBox(height: 16),
                    if (isVerified)
                      Text(
                        l10n.otpExpiresIn('01:13'),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: context.palette.primary,
                        ),
                      )
                    else
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            l10n.didntGetOtp,
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark
                                  ? AppColors.neutral400
                                  : AppColors.neutral600,
                            ),
                          ),
                          const SizedBox(width: 4),
                          InkWell(
                            key: const Key('otp-resend-button'),
                            onTap: resendSeconds == 0 && !isLoading
                                ? _onResend
                                : null,
                            borderRadius: BorderRadius.circular(6),
                            child: Text(
                              resendSeconds > 0
                                  ? l10n.resendOtpCountdown(
                                      l10n.resendOtp,
                                      resendSeconds,
                                    )
                                  : l10n.resendOtp,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: resendSeconds > 0
                                    ? AppColors.neutral300
                                    : context.palette.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    height: AuthResponsiveBody.isTablet(context) ? 0 : 48,
                  ),

                  Text(
                    l10n.otpTitle,
                    style: AppTextStyles.boldH5_24.copyWith(
                      color: context.palette.primary900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _emailedCodeMessage ?? _codeSentMessage,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.regularB7_14.copyWith(
                      color: context.palette.neutral950,
                    ),
                  ),

                  const SizedBox(height: 32),

                  // OTP Input
                  OtpInput(
                    hasError: hasError,
                    isVerified: isVerified,
                    onCompleted: _onOtpCompleted,
                    onChanged: _onOtpChanged,
                    initialOtp: authProvider.otp,
                  ),

                  // Error Message
                  if (hasError)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Text(
                        l10n.invalidOtp,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: context.palette.error,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
