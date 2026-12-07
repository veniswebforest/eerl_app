import 'package:flutter/material.dart';

import 'package:eerl_app/features/home/widgets/home_styles.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';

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
  final String capacity;
  final String? standardName;
  final bool selected;
  final VoidCallback onTap;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColors.neutral50,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(
        color: selected ? AppColors.primary500 : AppColors.cool200,
      ),
      boxShadow: [HomeStyles.cardShadow],
    ),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: Image.asset(
                    'packages/pickup_supervisor/assets/images/driver/pickup/pet_empty.png',
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.mediumSH8_14.copyWith(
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
                    ],
                  ),
                ),
                _SelectionCircle(selected: selected),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.cool200,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                capacity,
                style: AppTextStyles.semiboldH9_14.copyWith(
                  color: AppColors.neutral900,
                ),
              ),
            ),
            if (selected && child != null) ...[
              const SizedBox(height: 16),
              child!,
            ],
          ],
        ),
      ),
    ),
  );
}

class _SelectionCircle extends StatelessWidget {
  const _SelectionCircle({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
    width: 20,
    height: 20,
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: selected ? AppColors.primary500 : AppColors.neutral500,
      ),
    ),
    child: selected
        ? const DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.primary500,
              shape: BoxShape.circle,
            ),
          )
        : null,
  );
}
