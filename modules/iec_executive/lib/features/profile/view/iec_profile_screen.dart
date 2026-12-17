import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_language_selector.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/core/iec_bell_scope.dart';
import 'package:iec_executive/features/profile/model/iec_profile.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/intl.dart';
import 'package:iec_executive/core/iec_layout.dart';
import 'package:eerl_app/shared/widgets/app_version_label.dart';

/// IEC-M04 Profile, the fourth tab.
class IecProfileScreen extends StatelessWidget {
  const IecProfileScreen({
    super.key,
    required this.profile,
    required this.onSync,
    required this.onLogout,
    required this.onDeleteAccount,
  });

  final IecProfile profile;
  final VoidCallback onSync;
  final VoidCallback onLogout;
  final VoidCallback onDeleteAccount;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final padding = MediaQuery.paddingOf(context);
    final info = [
      (IecAssets.profileAreas, l10n.myAreas, profile.areas.join(', ')),
      (IecAssets.profileMobile, l10n.mobileLabel, profile.mobile),
      (IecAssets.profileRole, l10n.roleOnlyLabel, l10n.iecExecutiveRole),
      (
        IecAssets.profileRole,
        l10n.collectionHead,
        '${profile.headName} · ${profile.headPhone}',
      ),
      if (profile.signedInUntil != null)
        (
          IecAssets.profileSession,
          l10n.signedInUntil,
          DateFormat('EEE d MMM', locale).format(profile.signedInUntil!),
        ),
    ];
    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 12),
      child: Text(
        title,
        style: AppTextStyles.mediumSH8_14.copyWith(color: AppColors.neutral950),
      ),
    );

    return DecoratedBox(
      key: const Key('iec-profile-screen'),
      decoration: const BoxDecoration(
        color: AppColors.backgroundColor,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.center,
          colors: [AppColors.headerGradientMiddle, AppColors.backgroundColor],
          stops: [0, 0.6],
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: IecLayout.pageMaxWidth),
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              20,
              padding.top + 18,
              20,
              padding.bottom + 24,
            ),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.navProfile,
                          style: AppTextStyles.semiboldH6_20.copyWith(
                            color: AppColors.neutral950,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.yourAccount,
                          style: AppTextStyles.mediumSH8_14.copyWith(
                            color: AppColors.neutral600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // The same language box as every other role's profile.
                  const AppLanguageSelector(),
                  const SizedBox(width: 12),
                  Semantics(
                    button: true,
                    label: l10n.notifications,
                    child: InkResponse(
                      key: const Key('iec-profile-bell'),
                      onTap: () => IecBellScope.ring(context),
                      child: SvgPicture.asset(
                        IecAssets.notificationUnread,
                        width: 45,
                        height: 45,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // One compact row: photo, then the name and the role under it.
              DashboardCard(
                radius: 16,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    ClipOval(
                      child: Image.asset(
                        IecAssets.drawerAvatar,
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.semiboldH7_18.copyWith(
                              color: AppColors.neutral950,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary100,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              l10n.iecExecutiveRole,
                              style: AppTextStyles.semiboldH10_12.copyWith(
                                color: AppColors.primary500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              section(l10n.accountInformation),
              DashboardCard(
                radius: 12,
                child: Column(
                  children: [
                    for (final (i, (icon, label, value)) in info.indexed) ...[
                      if (i > 0)
                        const Divider(height: 25, color: AppColors.cool400),
                      Row(
                        children: [
                          _IconBox(icon: icon),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  label,
                                  style: AppTextStyles.mediumSH8_14.copyWith(
                                    color: AppColors.neutral600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  value,
                                  style: AppTextStyles.mediumSH7_16.copyWith(
                                    color: AppColors.neutral950,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              section(l10n.actions),
              _Action(
                key: const Key('iec-profile-sync'),
                icon: IecAssets.profileSync,
                title: l10n.syncNow,
                subtitle: l10n.syncNowHelp,
                onTap: onSync,
              ),
              section(l10n.account),
              _Action(
                key: const Key('iec-profile-logout'),
                icon: IecAssets.profileLogout,
                title: l10n.logout,
                subtitle: l10n.logoutHelp,
                danger: true,
                onTap: onLogout,
              ),
              const SizedBox(height: 16),
              _Action(
                key: const Key('iec-profile-delete'),
                icon: IecAssets.profileDelete,
                title: l10n.deleteAccount,
                subtitle: l10n.deleteAccountHelp,
                danger: true,
                onTap: onDeleteAccount,
              ),
              const AppVersionLabel(),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconBox extends StatelessWidget {
  const _IconBox({required this.icon, this.danger = false});

  final String icon;
  final bool danger;

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: danger ? AppColors.red100 : AppColors.primary50,
      borderRadius: BorderRadius.circular(10),
    ),
    child: SvgPicture.asset(icon),
  );
}

class _Action extends StatelessWidget {
  const _Action({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.danger = false,
  });

  final String icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) => DashboardCard(
    radius: 12,
    onTap: onTap,
    child: Row(
      children: [
        _IconBox(icon: icon, danger: danger),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.semiboldH8_16.copyWith(
                  color: danger ? AppColors.red600 : AppColors.neutral950,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: AppTextStyles.mediumSH8_14.copyWith(
                  color: AppColors.neutral600,
                ),
              ),
            ],
          ),
        ),
        SvgPicture.asset(
          danger ? IecAssets.profileArrowRed : IecAssets.profileArrow,
          width: 20,
          height: 20,
        ),
      ],
    ),
  );
}
