import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// One of a few answers: an icon in its own colour, the answer, what happens
/// next, and a tick. The same compact look as the Select Role and Select
/// Items rows; the chosen row turns green.
class IecChoiceRow extends StatelessWidget {
  const IecChoiceRow({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.help,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String help;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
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
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.semiboldH8_16.copyWith(
                        color: AppColors.neutral950,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      help,
                      style: AppTextStyles.mediumSH9_12.copyWith(
                        color: AppColors.neutral600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              IecTick(selected: selected),
            ],
          ),
        ),
      ),
    ),
  );
}

/// 22px round tick: green when on, an empty grey ring when not.
class IecTick extends StatelessWidget {
  const IecTick({super.key, required this.selected});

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
        ? const Icon(Icons.check_rounded, size: 16, color: AppColors.neutral50)
        : null,
  );
}
