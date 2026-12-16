import 'package:flutter/material.dart';
import 'package:eerl_app/shared/widgets/status_accent.dart';

import 'package:eerl_app/features/home/widgets/home_styles.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/home/widgets/home_assets.dart';

class AgentStatusCard extends StatelessWidget {
  const AgentStatusCard({
    super.key,
    required this.item,
    required this.activeLabel,
    required this.offlineLabel,
  });

  final AgentStatusModel item;
  final String activeLabel;
  final String offlineLabel;

  @override
  Widget build(BuildContext context) => StatusAccent(
    // Active green, offline grey: as its label.
    color: item.lastCollectionAt != null
        ? StatusAccentColors.done
        : StatusAccentColors.inactive,
    radius: 12,
    child: Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [HomeStyles.cardShadow],
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.primary50,
                child: Text(
                  item.name.isEmpty ? '?' : item.name[0].toUpperCase(),
                  style: AppTextStyles.semiboldH8_16.copyWith(
                    color: AppColors.primary500,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.regularB7_14.copyWith(
                        color: AppColors.neutral950,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.phone,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.regularB8_12.copyWith(
                        color: AppColors.neutral600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _AgentStatusChip(
                active: item.lastCollectionAt != null,
                label: item.lastCollectionAt != null
                    ? activeLabel
                    : offlineLabel,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.cool100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                SvgPicture.asset(HomeAssets.zone, width: 24, height: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.centerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.semiboldH9_14.copyWith(
                      color: AppColors.neutral950,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _AgentStatusChip extends StatelessWidget {
  const _AgentStatusChip({required this.active, required this.label});

  final bool active;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    height: 32,
    padding: const EdgeInsets.symmetric(horizontal: 8),
    decoration: BoxDecoration(
      color: active ? AppColors.primary50 : AppColors.cool200,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: active ? AppColors.primary500 : AppColors.cool600,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTextStyles.semiboldH10_12.copyWith(
            color: active ? AppColors.primary500 : AppColors.cool600,
          ),
        ),
      ],
    ),
  );
}
