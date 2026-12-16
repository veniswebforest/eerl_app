import 'package:flutter/material.dart';
import 'package:eerl_app/shared/widgets/status_accent.dart';

import 'package:eerl_app/features/home/widgets/home_styles.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/core/utils/phone_dialer.dart';

class RagpickerDirectoryCard extends StatelessWidget {
  const RagpickerDirectoryCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  final RagpickerModel item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => StatusAccent(
    // Active green, deactivated grey.
    color: item.isActive
        ? StatusAccentColors.done
        : StatusAccentColors.inactive,
    radius: 16,
    child: Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      elevation: 0,
      shadowColor: Colors.black.withValues(alpha: .12),
      child: InkWell(
        key: ValueKey('ragpicker-${item.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 80),
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [HomeStyles.cardShadow],
          ),
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: AppTextStyles.semiboldH8_16.copyWith(
                      color: AppColors.neutral950,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      GestureDetector(
                        key: Key('ragpicker-call-${item.id}'),
                        behavior: HitTestBehavior.opaque,
                        // Active ragpickers: the phone icon opens the dialer.
                        onTap: item.isActive
                            ? () => PhoneDialer.call(context, item.phone)
                            : null,
                        child: Container(
                          width: 32,
                          height: 32,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: item.isActive
                                ? AppColors.primary100
                                : AppColors.red50,
                            shape: BoxShape.circle,
                          ),
                          child: SvgPicture.asset(
                            item.isActive
                                ? 'assets/icons/ragpicker_call_supervisor.svg'
                                : 'assets/icons/ragpicker_deactivated.svg',
                            colorFilter: item.isActive
                                ? null
                                : const ColorFilter.mode(
                                    AppColors.red500,
                                    BlendMode.srcIn,
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          item.phone ?? '',
                          style: AppTextStyles.mediumSH8_14.copyWith(
                            color: AppColors.neutral700,
                          ),
                        ),
                      ),
                    ],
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
