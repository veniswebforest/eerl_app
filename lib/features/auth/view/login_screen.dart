import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/features/auth/presentation/auth_provider.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/loader_widget.dart';
import 'package:eerl_app/shared/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/router/app_routes.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/utils/input_validators.dart';
import '../widgets/auth_responsive_body.dart';
import '../widgets/email_input.dart';
import '../widgets/mobile_input.dart';
import '../widgets/primary_button.dart';
import '../widgets/validation_message.dart';

/// Login screen using AuthProvider for state management.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _phoneController = TextEditingController();
  final _phoneFocusNode = FocusNode();
  final _emailController = TextEditingController();

  bool _useEmail = false;
  bool _hasEmailError = false;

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

    // The office ended the session or switched access off: say why, in the
    // server's own words where it gave some (the screen used to say nothing).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final notice = BootstrapSyncService.instance.takeSessionEndMessage();
      if (notice == null) return;
      AppSnackbar.error(
        context,
        title: context.l10n.toastSignedOut,
        message: notice.isEmpty ? context.l10n.sessionEndedMessage : notice,
      );
    });

    _phoneFocusNode.addListener(() => setState(() {}));

    _phoneController.addListener(() {
      context.read<AuthProvider>().setPhoneNumber(_phoneController.text);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      final savedPhone = authProvider.phoneNumber;
      if (savedPhone.isNotEmpty) {
        _phoneController.text = savedPhone;
        return;
      }
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _phoneFocusNode.dispose();
    _emailController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _toggleLoginMethod() {
    FocusManager.instance.primaryFocus?.unfocus();
    final authProvider = context.read<AuthProvider>();
    // Re-setting the same number drops a stale phone validation message.
    authProvider.setPhoneNumber(authProvider.phoneNumber);
    setState(() {
      _useEmail = !_useEmail;
      _hasEmailError = false;
    });
  }

  void _onEmailChanged(String _) {
    if (_hasEmailError) setState(() => _hasEmailError = false);
  }

  /// Sign-in by email (a customer's login). The server says why when it
  /// sends no code (an unknown or staff email, a switched-off login): its
  /// sentence is shown as it comes and the email screen stays.
  Future<void> _onEmailContinue() async {
    final email = _emailController.text.trim();
    final isValid = InputValidators.isValidEmail(email);
    setState(() => _hasEmailError = !isValid);
    if (!isValid) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.sendEmailCode(email);
    if (!mounted) return;
    if (success) {
      // The email stays in the provider, not in the route.
      context.push(AppRoutes.otp);
      return;
    }
    final errorMessage = authProvider.errorMessage;
    if (errorMessage != null && errorMessage.isNotEmpty) {
      AppSnackbar.error(
        context,
        title: context.l10n.toastOtpNotSent,
        message: errorMessage,
      );
    }
  }

  void _onContinue() async {
    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.sendOtp();
    if (!mounted) return;

    if (success) {
      context.push('${AppRoutes.otp}?phone=${authProvider.phoneNumber}');
      return;
    }

    final errorMessage = authProvider.errorMessage;
    if (errorMessage != null && errorMessage.isNotEmpty) {
      AppSnackbar.error(
        context,
        title: context.l10n.toastOtpNotSent,
        message: errorMessage,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = context.isDarkMode;
    final authProvider = context.watch<AuthProvider>();

    final hasError = _useEmail ? _hasEmailError : authProvider.hasLoginError;
    final isLoading = authProvider.isLoading;
    final labelStyle = AppTextStyles.mediumSH8_14.copyWith(
      color: context.palette.neutral950,
    );

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.backgroundDark
          : AppColors.backgroundLight,
      body: Stack(
        children: [
          SafeArea(
            child: FadeTransition(
              opacity: _fadeIn,
              child: SlideTransition(
                position: _slideUp,
                child: AuthResponsiveBody(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Image.asset(
                          'assets/images/ic_logo.png',
                          width: 141,
                          height: 50,
                        ),
                      ),
                      const SizedBox(height: 32),
                      Text(
                        l10n.loginWelcome,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.boldH3_32.copyWith(
                          color: context.palette.primary900,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _useEmail
                            ? l10n.loginEmailSubtitle
                            : l10n.loginSubtitle,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.regularB7_14.copyWith(
                          color: context.palette.neutral950,
                        ),
                      ),
                      const SizedBox(height: 32),
                      Text(
                        _useEmail ? l10n.emailLabel : l10n.mobileNumberLabel,
                        style: labelStyle,
                      ),
                      const SizedBox(height: 8),
                      if (_useEmail)
                        EmailInput(
                          key: const Key('login-email-field'),
                          controller: _emailController,
                          hasError: hasError,
                          hintText: l10n.emailHint,
                          onChanged: _onEmailChanged,
                          onSubmitted: (_) => _onEmailContinue(),
                        )
                      else
                        MobileNumberInput(
                          controller: _phoneController,
                          focusNode: _phoneFocusNode,
                          hasError: hasError,
                          hintText: l10n.mobileNumberHint,
                        ),
                      if (hasError)
                        ValidationMessage(
                          message: _useEmail
                              ? l10n.invalidEmail
                              : l10n.invalidMobileNumber,
                          showIcon: false,
                        ),
                      const SizedBox(height: 32),
                      PrimaryButton(
                        label: l10n.continueBtn,
                        isEnabled: !isLoading,
                        isLoading: isLoading,
                        showShadow: false,
                        onPressed: _useEmail ? _onEmailContinue : _onContinue,
                      ),
                      const SizedBox(height: 20),
                      Center(
                        child: InkWell(
                          key: const Key('login-method-toggle'),
                          onTap: isLoading ? null : _toggleLoginMethod,
                          borderRadius: BorderRadius.circular(6),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              _useEmail
                                  ? l10n.usePhoneInstead
                                  : l10n.useEmailInstead,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.semiboldH9_14.copyWith(
                                color: context.palette.primary500,
                              ),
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

          LoadingWidget(isLoading: isLoading),
        ],
      ),
    );
  }
}
