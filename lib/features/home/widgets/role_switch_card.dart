import 'package:flutter/material.dart';

import 'package:eerl_app/features/home/widgets/home_styles.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/role_switcher/widgets/role_switcher_assets.dart';

/// One compact card for who you are and where you work: the role with
/// Switch Role beside it, and the centre underneath. Pass [centerSelector] to
/// make the centre choosable in place; otherwise [zoneName] is shown as
/// plain text.
///
/// The role row shows only when the account holds more than one role
/// ([canSwitchRole]): with a single role there is nothing to choose, so the
/// card is just the centre, or nothing at all when there is no centre.
class RoleSwitchCard extends StatelessWidget {
  const RoleSwitchCard({
    super.key,
    required this.onSwitchRoleTap,
    required this.roleTitle,
    required this.zoneName,
    this.canSwitchRole = true,
    this.roleIcon = RoleSwitcherAssets.agent,
    this.centerSelector,
  });

  final VoidCallback? onSwitchRoleTap;
  final String roleTitle;
  final String zoneName;
  final bool canSwitchRole;
  final String roleIcon;
  final Widget? centerSelector;

  @override
  Widget build(BuildContext context) {
    final hasCentre = centerSelector != null || zoneName.isNotEmpty;
    if (!canSwitchRole && !hasCentre) return const SizedBox.shrink();
    return Container(
      key: const Key('home-role-switch-card'),
      decoration: BoxDecoration(
        color: AppColors.neutral50,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [HomeStyles.cardShadow],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (canSwitchRole)
            Padding(
              key: const Key('home-role-details'),
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.primary500.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: SvgPicture.asset(
                        roleIcon,
                        colorFilter: const ColorFilter.mode(
                          AppColors.primary500,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        roleTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.semiboldH9_14.copyWith(
                          color: AppColors.neutral950,
                        ),
                      ),
                    ),
                    ...[
                      const SizedBox(width: 8),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 140),
                        child: OutlinedButton(
                          key: const Key('home-switch-role-button'),
                          onPressed: onSwitchRoleTap,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 44),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            foregroundColor: AppColors.primary500,
                            side: const BorderSide(color: AppColors.primary500),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            context.l10n.roleSwitchAction,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.boldH8_14,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          // A role without a centre (Driver, Pickup Supervisor, IEC) shows
          // the role row alone.
          if (hasCentre) ...[
            if (canSwitchRole)
              const Divider(height: 1, color: AppColors.primary100),
            centerSelector ??
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: _RoleDetailRow(
                    icon: RoleSwitcherAssets.location,
                    label: zoneName,
                  ),
                ),
          ],
        ],
      ),
    );
  }
}

class _RoleDetailRow extends StatelessWidget {
  const _RoleDetailRow({required this.icon, required this.label});

  final String icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SvgPicture.asset(
          icon,
          width: 20,
          height: 20,
          colorFilter: const ColorFilter.mode(
            AppColors.primary500,
            BlendMode.srcIn,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.mediumSH8_14.copyWith(
              color: AppColors.neutral950,
            ),
          ),
        ),
      ],
    );
  }
}
