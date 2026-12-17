import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/dashboard/model/bottom_nav_item_model.dart';
import '../widgets/role_switcher_assets.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/local_data/presentation/local_query_controller.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';

class RoleSwitcherScreen extends StatefulWidget {
  const RoleSwitcherScreen({super.key, required this.initialRole});

  final DashboardUserRole initialRole;

  @override
  State<RoleSwitcherScreen> createState() => _RoleSwitcherScreenState();
}

class _RoleSwitcherScreenState extends State<RoleSwitcherScreen> {
  late DashboardUserRole _selectedRole = widget.initialRole;
  late final LocalQueryController<
    ({
      List<MyRoleModel> roles,
      List<CenterModel> centers,
      Map<String, int> unreadCounts,
    })
  >
  _controller;

  @override
  void initState() {
    super.initState();
    _controller = LocalQueryController(() async {
      final values = await Future.wait([
        EerlLocalRepository.instance.getRoles(),
        EerlLocalRepository.instance.getCenters(),
        EerlLocalRepository.instance.getOtherRoleUnreadNotificationCounts(),
      ]);
      return (
        roles: values[0] as List<MyRoleModel>,
        centers: values[1] as List<CenterModel>,
        unreadCounts: values[2] as Map<String, int>,
      );
    })..load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  DashboardUserRole _role(String key) => DashboardUserRoleX.fromKey(key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            final data = _controller.data;
            final roles = data?.roles ?? const <MyRoleModel>[];
            // Every role works at the same centres: say them once, under the
            // title, instead of on each role.
            final centerNames =
                data?.centers.map((center) => center.name).join(', ') ?? '';
            return AppDetailBody(
              header: AppDetailHeader(
                title: context.l10n.roleSelectTitle,
                subtitle: centerNames.isEmpty ? null : centerNames,
                backKey: const Key('role-switcher-back'),
              ),
              actions: AppDetailActionBar(
                children: [
                  FilledButton(
                    key: const Key('role-switcher-submit'),
                    onPressed: () => Navigator.of(context).pop(_selectedRole),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary500,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          context.l10n.roleSwitchAction,
                          style: AppTextStyles.boldH7_16.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 8),
                        SvgPicture.asset(
                          RoleSwitcherAssets.arrowRight,
                          width: 20,
                          height: 20,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              children: [
                for (final item in roles)
                  _RoleOptionCard(
                    key: ValueKey(item.roleKey),
                    title: item.roleName,
                    icon: _icon(_role(item.roleKey)),
                    selected: _selectedRole == _role(item.roleKey),
                    unreadCount: data?.unreadCounts[item.roleKey] ?? 0,
                    onTap: () =>
                        setState(() => _selectedRole = _role(item.roleKey)),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _icon(DashboardUserRole role) =>
      role == DashboardUserRole.supervisor ||
          role == DashboardUserRole.pickupSupervisor
      ? RoleSwitcherAssets.supervisor
      : RoleSwitcherAssets.agent;
}

/// One role: icon, name, unread count, and a tick when it is the one chosen.
/// 64 px tall, white like the other cards, green when selected.
class _RoleOptionCard extends StatelessWidget {
  const _RoleOptionCard({
    super.key,
    required this.title,
    required this.icon,
    required this.selected,
    required this.unreadCount,
    required this.onTap,
  });

  final String title;
  final String icon;
  final bool selected;
  final int unreadCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.primary50 : AppColors.neutral50,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? AppColors.primary500 : AppColors.cool200,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.primary200
                          : AppColors.cool100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SvgPicture.asset(
                      icon,
                      colorFilter: ColorFilter.mode(
                        selected ? AppColors.primary800 : AppColors.cool500,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.semiboldH8_16.copyWith(
                        color: AppColors.neutral950,
                      ),
                    ),
                  ),
                  if (unreadCount > 0) ...[
                    const SizedBox(width: 8),
                    Container(
                      key: ValueKey('role-unread-count-$title'),
                      constraints: const BoxConstraints(minWidth: 22),
                      height: 22,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.red500,
                        borderRadius: BorderRadius.all(Radius.circular(11)),
                      ),
                      child: Text(
                        unreadCount > 99 ? '99+' : '$unreadCount',
                        style: AppTextStyles.mediumSH9_12.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(width: 12),
                  Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primary500 : null,
                      shape: BoxShape.circle,
                      border: selected
                          ? null
                          : Border.all(color: AppColors.cool400, width: 1.5),
                    ),
                    child: selected
                        ? SvgPicture.asset(
                            RoleSwitcherAssets.check,
                            width: 14,
                            height: 14,
                          )
                        : null,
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
