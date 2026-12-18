import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/role_switcher/widgets/role_switcher_assets.dart';

/// One material in stock on the Select Items to Transfer screen, in the
/// same compact style as the Select Role rows: icon, name (with the standard
/// name under a centre's own name), stock in hand, and a tick. Tapping the
/// row picks it; the picked row turns green and opens [child] (the quantity
/// field) underneath.
class TransferMaterialCard extends StatelessWidget {
  const TransferMaterialCard({
    super.key,
    required this.name,
    required this.capacity,
    this.standardName,
    required this.selected,
    required this.onTap,
    this.child,
  });

  final String name;

  /// "Stock in Hand 245.50 KG".
  final String capacity;
  final String? standardName;
  final bool selected;
  final VoidCallback onTap;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(
        color: selected ? AppColors.primary500 : AppColors.cool200,
        width: selected ? 1.5 : 1,
      ),
    );
    return Material(
      color: selected ? AppColors.primary50 : AppColors.neutral50,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Only the row toggles: typing in the quantity field below must
          // not unpick the material.
          Semantics(
            button: true,
            selected: selected,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 64),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primary200
                              : AppColors.cool100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.inventory_2_outlined,
                          size: 20,
                          color: selected
                              ? AppColors.primary800
                              : AppColors.cool500,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.semiboldH8_16.copyWith(
                                color: AppColors.neutral950,
                              ),
                            ),
                            if (standardName != null)
                              Text(
                                standardName!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.mediumSH9_12.copyWith(
                                  color: AppColors.neutral600,
                                ),
                              ),
                            const SizedBox(height: 2),
                            Text(
                              capacity,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.semiboldH9_14.copyWith(
                                color: selected
                                    ? AppColors.primary800
                                    : AppColors.neutral700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      _Tick(selected: selected),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (selected && child != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: child,
            ),
        ],
      ),
    );
  }
}

/// The same 22 px tick as the Select Role rows.
class _Tick extends StatelessWidget {
  const _Tick({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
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
        ? SvgPicture.asset(RoleSwitcherAssets.check, width: 14, height: 14)
        : null,
  );
}
