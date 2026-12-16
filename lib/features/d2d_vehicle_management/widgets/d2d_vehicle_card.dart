import 'package:flutter/material.dart';
import 'package:eerl_app/shared/widgets/status_accent.dart';

import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';

class D2dVehicleCard extends StatelessWidget {
  const D2dVehicleCard({
    super.key,
    required this.item,
    required this.activeLabel,
    required this.deactivatedLabel,
    required this.onTap,
  });

  final VehicleModel item;
  final String activeLabel;
  final String deactivatedLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final active = item.isActive;
    final color = active ? AppColors.primary500 : AppColors.red500;
    return StatusAccent(
      // Active green, deactivated red: as its label.
      color: color,
      radius: 16,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey('d2d-vehicle-${item.plateNumber}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            constraints: const BoxConstraints(minHeight: 72),
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1F000000),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.plateNumber,
                      style: AppTextStyles.semiboldH8_16.copyWith(
                        color: AppColors.neutral950,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 32,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: active ? AppColors.primary50 : AppColors.red50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgPicture.asset(
                            active
                                ? 'assets/icons/d2d_vehicle_active.svg'
                                : 'assets/icons/ragpicker_deactivated.svg',
                            width: 20,
                            height: 20,
                            colorFilter: active
                                ? null
                                : ColorFilter.mode(color, BlendMode.srcIn),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            active ? activeLabel : deactivatedLabel,
                            style: AppTextStyles.semiboldH10_12.copyWith(
                              color: color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: SvgPicture.asset(
                    'assets/icons/ragpicker_open_details.svg',
                    width: 14,
                    height: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
