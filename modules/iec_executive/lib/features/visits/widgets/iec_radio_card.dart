import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:flutter/material.dart';

/// A card with a radio mark; one of a set is chosen.
class IecRadioCard extends StatelessWidget {
  const IecRadioCard({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
    this.outlined = false,
    this.selectedColor = AppColors.primary500,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  /// A grey border instead of a shadow.
  final bool outlined;
  final Color selectedColor;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: outlined ? null : dashboardCardShadow,
      ),
      child: Material(
        color: AppColors.neutral50,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: selected
              ? BorderSide(color: selectedColor)
              : outlined
              ? const BorderSide(color: AppColors.cool400)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(outlined ? 15 : 16),
            child: Row(
              crossAxisAlignment: outlined
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              children: [
                Container(
                  width: 20,
                  height: 20,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.neutral400),
                  ),
                  child: selected
                      ? const DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primary500,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 10),
                Expanded(child: child),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
