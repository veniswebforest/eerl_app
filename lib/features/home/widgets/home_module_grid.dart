import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'home_styles.dart';

/// One module on the Home grid.
class HomeModuleData {
  const HomeModuleData({
    required this.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.badge,
    this.badgeKey,
  });

  final Key key;
  final String label;
  final String icon;

  /// The module's colour: the icon is drawn in it, on a light tint of it.
  final Color color;
  final VoidCallback onTap;

  /// A count shown on the icon; hidden when null or 0.
  final int? badge;
  final Key? badgeKey;
}

/// The role's main modules on Home, four to a row, icon above the name, so
/// the daily work is one tap away instead of inside the drawer. Shared by the
/// collection agent and the collection supervisor homes.
class HomeModuleGrid extends StatelessWidget {
  const HomeModuleGrid({super.key, required this.modules});

  final List<HomeModuleData> modules;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
      decoration: BoxDecoration(
        color: AppColors.neutral50,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [HomeStyles.cardShadow],
      ),
      // Four to a row on a phone; on a tablet's full width, eight.
      child: LayoutBuilder(
        builder: (context, constraints) {
          final perRow = constraints.maxWidth >= 700 ? 8 : 4;
          return Column(
            children: [
              for (var i = 0; i < modules.length; i += perRow)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var j = i; j < i + perRow; j++)
                      Expanded(
                        child: j < modules.length
                            ? _HomeModuleTile(data: modules[j])
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}

class _HomeModuleTile extends StatelessWidget {
  const _HomeModuleTile({required this.data});

  final HomeModuleData data;

  @override
  Widget build(BuildContext context) {
    final badge = data.badge;
    return Semantics(
      key: data.key,
      button: true,
      label: data.label,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: data.onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(2, 6, 2, 8),
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: data.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: SvgPicture.asset(
                      data.icon,
                      colorFilter: ColorFilter.mode(
                        data.color,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  if (badge != null && badge > 0)
                    Positioned(
                      right: -6,
                      top: -6,
                      child: Container(
                        key: data.badgeKey,
                        constraints: const BoxConstraints(minWidth: 20),
                        height: 20,
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppStatusColors.pending,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        child: Text(
                          badge > 99 ? '99+' : '$badge',
                          style: AppTextStyles.semiboldH10_12.copyWith(
                            color: Colors.white,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              ExcludeSemantics(
                child: Text(
                  data.label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.mediumSH9_12.copyWith(
                    color: AppColors.neutral900,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
