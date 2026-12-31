import 'package:eerl_app/shared/widgets/app_empty_illustration.dart';
import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/widgets/module_status_accent.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/features/driver_labour/widgets/driver_labour_assets.dart';
import 'package:pickup_supervisor/features/driver_labour/widgets/driver_labour_common_widgets.dart';
import 'package:pickup_supervisor/core/utils/contact_launcher.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

class DriverLabourSearchField extends StatelessWidget {
  const DriverLabourSearchField({
    super.key,
    required this.hint,
    required this.controller,
    required this.onChanged,
  });

  final String hint;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 55,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: DriverColors.neutral50,
        border: Border.all(color: DriverColors.cool400),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          SvgPicture.asset(
            DriverLabourAssets.search,
            package: DriverLabourAssets.package,
            width: 24,
            height: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              key: const Key('driver-labour-search'),
              controller: controller,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              style: DriverTextStyles.regular14.copyWith(
                color: DriverColors.neutral950,
              ),
              decoration: driverLabourBareInputDecoration(
                hint: hint,
                hintColor: DriverColors.neutral500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Directory list card: name, phone chip and the open-arrow.
class DriverLabourPersonCard extends StatelessWidget {
  const DriverLabourPersonCard({
    super.key,
    required this.name,
    required this.phone,
    required this.onTap,
    this.inactive = false,
    this.code,
    this.warehouse,
    this.phoneText,
    this.altLine,
  });

  /// What shows for [phone] when it is not the number alone (someone else's:
  /// "98765 00011 · Son").
  final String? phoneText;

  /// Under the phone: a labourer's second number and whose it is.
  final String? altLine;

  /// Live: the person's code and, under it, their warehouse.
  final String? code;
  final String? warehouse;

  final String name;
  final String phone;
  final VoidCallback onTap;
  final bool inactive;

  bool get _hasPhone => ContactLauncher.cleanNumber(phone).isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return ModuleStatusStrip(
      // Active green, inactive red.
      color: inactive ? DriverColors.red600 : DriverColors.primary500,
      radius: 16,
      child: Container(
        decoration: BoxDecoration(
          color: DriverColors.neutral50,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [driverLabourCardShadow],
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 32, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: DriverTextStyles.semibold16.copyWith(
                          color: inactive
                              ? DriverColors.neutral500
                              : DriverColors.neutral950,
                        ),
                      ),
                      if (code != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          code!,
                          style: DriverTextStyles.medium12.copyWith(
                            color: DriverColors.neutral600,
                          ),
                        ),
                      ],
                      if (warehouse != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          warehouse!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: DriverTextStyles.medium12.copyWith(
                            color: DriverColors.neutral700,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          GestureDetector(
                            key: Key('driver-labour-call-$name'),
                            behavior: HitTestBehavior.opaque,
                            // Active people: the phone icon opens the dialer.
                            onTap: inactive || !_hasPhone
                                ? null
                                : () => ContactLauncher.call(context, phone),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: inactive
                                    ? DriverColors.red50
                                    : _hasPhone
                                    ? DriverColors.primary100
                                    : DriverColors.cool100,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: SvgPicture.asset(
                                inactive
                                    ? DriverLabourAssets.deactivate
                                    : DriverLabourAssets.phone,
                                package: DriverLabourAssets.package,
                                width: 20,
                                height: 20,
                                // No number to call: grey, not green.
                                colorFilter: inactive || _hasPhone
                                    ? null
                                    : SharedIcons.tint(DriverColors.cool400),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _hasPhone
                                      ? phoneText ?? phone
                                      : DriverLocalizations.of(
                                          context,
                                        ).liveNoPhone,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DriverTextStyles.medium14.copyWith(
                                    color: inactive
                                        ? DriverColors.neutral600
                                        : DriverColors.neutral700,
                                  ),
                                ),
                                if (altLine != null)
                                  Text(
                                    altLine!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: DriverTextStyles.medium12.copyWith(
                                      color: DriverColors.neutral600,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: SvgPicture.asset(
                    DriverLabourAssets.arrowUpRight,
                    width: 14,
                    height: 14,
                    colorFilter: SharedIcons.tint(DriverColors.cool400),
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

/// "No Details Found" illustration, composed from the three Figma groups.
class DriverLabourEmptyState extends StatelessWidget {
  const DriverLabourEmptyState({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppEmptyIllustration(opacity: .3),
          const SizedBox(height: 16),
          Text(
            message,
            style: DriverTextStyles.semibold16.copyWith(
              color: DriverColors.neutral400,
            ),
          ),
        ],
      ),
    );
  }
}
