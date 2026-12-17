import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/auth/widgets/otp_input.dart';
import 'package:eerl_app/shared/widgets/app_square_back_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/core/iec_coming_soon.dart';
import 'package:iec_executive/core/iec_layout.dart';
import 'package:iec_executive/features/profile/model/iec_profile.dart';
import 'package:iec_executive/features/profile/widgets/iec_profile_popups.dart';
import 'package:iec_executive/features/visits/widgets/iec_lead_page.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:pickup_supervisor/core/widgets/module_empty_state.dart';

enum _Step { warning, code, deleted }

/// IEC-M04 Delete account: the warning, the code the Collection Head gets,
/// and "Account deleted". Pops true from there ("Back to sign in").
class IecDeleteAccountFlow extends StatefulWidget {
  const IecDeleteAccountFlow({super.key, required this.profile});

  final IecProfile profile;

  @override
  State<IecDeleteAccountFlow> createState() => _IecDeleteAccountFlowState();
}

class _IecDeleteAccountFlowState extends State<IecDeleteAccountFlow> {
  var _step = _Step.warning;
  var _code = '';

  Future<void> _continue() async {
    final yes = await showIecDeleteAccountPopup(
      context,
      headName: widget.profile.headName,
    );
    if (yes == true && mounted) setState(() => _step = _Step.code);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    // The account is gone: only "Back to sign in" leaves.
    canPop: _step == _Step.warning,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && _step == _Step.code) {
        setState(() => _step = _Step.warning);
      }
    },
    child: switch (_step) {
      _Step.warning => _warning(context),
      _Step.code => _codePage(context),
      _Step.deleted => _deleted(context),
    },
  );

  Widget _warning(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    return IecLeadPage(
      key: const Key('iec-delete-account-screen'),
      title: l10n.deleteAccount,
      bottom: [
        Row(
          children: [
            Expanded(
              child: DashboardButton(
                label: l10n.cancel,
                variant: DashboardButtonVariant.outlined,
                radius: 12,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DashboardButton(
                key: const Key('iec-delete-continue'),
                label: l10n.continueLabel,
                radius: 12,
                onPressed: _continue,
              ),
            ),
          ],
        ),
      ],
      children: [
        Center(
          child: SizedBox(
            width: 126,
            height: 120,
            child: Stack(
              children: [
                ClipOval(
                  child: Image.asset(
                    IecAssets.drawerAvatar,
                    width: 120,
                    height: 120,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 2,
                  child: Container(
                    width: 40,
                    height: 40,
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: AppColors.red600,
                      shape: BoxShape.circle,
                    ),
                    child: SvgPicture.asset(IecAssets.deleteBadge),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 32),
        Text(
          l10n.deleteYourAccount,
          textAlign: TextAlign.center,
          style: AppTextStyles.boldH6_20.copyWith(color: AppColors.neutral950),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.actionPermanent,
          textAlign: TextAlign.center,
          style: AppTextStyles.mediumSH8_14.copyWith(
            color: AppColors.neutral600,
          ),
        ),
        const SizedBox(height: 24),
        for (final (icon, text) in [
          (IecAssets.deleteNoAccess, l10n.loseAccess),
          (IecAssets.deleteData, l10n.dataRemoved),
          (IecAssets.deleteForever, l10n.cannotUndo),
        ]) ...[
          DashboardCard(
            radius: 12,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                SvgPicture.asset(icon, width: 24, height: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    text,
                    style: AppTextStyles.mediumSH8_14.copyWith(
                      color: AppColors.neutral700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }

  Widget _codePage(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final phone = widget.profile.headPhone.split(' ').first;
    return Scaffold(
      key: const Key('iec-delete-code-screen'),
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: IecLayout.pageMaxWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: AppSquareBackButton(
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.enterTheCode,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.boldH5_24.copyWith(
                      color: AppColors.primary900,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.codeSentTo(
                      widget.profile.headName,
                      '+91 $phone *****',
                    ),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.regularB7_14.copyWith(
                      color: AppColors.neutral950,
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Six boxes and the button stay phone-sized on a tablet.
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: _codeWidth),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          OtpInput(
                            onCompleted: (code) => setState(() => _code = code),
                            onChanged: (code) => setState(() => _code = code),
                          ),
                          const SizedBox(height: 32),
                          DashboardButton(
                            key: const Key('iec-delete-verify'),
                            label: l10n.verify,
                            radius: 12,
                            // Static: any six digits are taken.
                            onPressed: _code.length == 6
                                ? () => setState(() => _step = _Step.deleted)
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => showIecComingSoon(context),
                    child: Text(
                      l10n.resendCode,
                      style: AppTextStyles.mediumSH8_14.copyWith(
                        color: AppColors.neutral950,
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

  Widget _deleted(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    return Scaffold(
      key: const Key('iec-account-deleted-screen'),
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _codeWidth),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            const ApprovalsEmptyIllustration(),
                            const SizedBox(height: 40),
                            Text(
                              l10n.accountDeleted,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.boldH5_24.copyWith(
                                color: AppColors.primary900,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n.accountDeletedMessage,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.regularB7_14.copyWith(
                                color: AppColors.neutral950,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  DashboardButton(
                    key: const Key('iec-back-to-sign-in'),
                    label: l10n.backToSignIn,
                    radius: 12,
                    // Leaves past the PopScope.
                    onPressed: () => Navigator.of(context).pop(true),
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

/// Width of the code boxes, the Verify button and the Account deleted page
/// on a tablet: a phone's width, so the six boxes stay close together.
const double _codeWidth = 420;
