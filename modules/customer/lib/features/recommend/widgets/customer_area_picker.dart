import 'package:customer/core/customer_assets.dart';
import 'package:customer/features/home/model/customer_home_data.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The company's areas: a box that opens the list under it. The picked area
/// is green with a tick.
class CustomerAreaPicker extends StatelessWidget {
  const CustomerAreaPicker({
    super.key,
    required this.areas,
    required this.selected,
    required this.open,
    required this.onToggle,
    required this.onSelected,
  });

  final List<CustomerOption> areas;
  final CustomerOption? selected;
  final bool open;
  final VoidCallback onToggle;
  final ValueChanged<CustomerOption> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    final selected = this.selected;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DashboardFieldLabel(l10n.areaLabel),
        const SizedBox(height: 8),
        Material(
          color: AppColors.neutral50,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(
              color: open ? AppColors.primary500 : AppColors.cool400,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const Key('customer-area'),
            onTap: onToggle,
            child: Container(
              constraints: const BoxConstraints(minHeight: 54),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      selected?.name ?? l10n.chooseArea,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.regularB7_14.copyWith(
                        color: selected == null
                            ? AppColors.cool500
                            : AppColors.neutral950,
                      ),
                    ),
                  ),
                  // The module's chevron, turned to point down.
                  RotatedBox(
                    quarterTurns: 1,
                    child: SvgPicture.asset(
                      CustomerAssets.chevron,
                      width: 24,
                      height: 24,
                      colorFilter: SharedIcons.tint(AppColors.neutral600),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (open) ...[
          const SizedBox(height: 8),
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: AppColors.neutral50,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: const BorderSide(color: AppColors.cool400),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final area in areas)
                    _AreaRow(
                      area: area,
                      selected: area.id == selected?.id,
                      onTap: () => onSelected(area),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _AreaRow extends StatelessWidget {
  const _AreaRow({
    required this.area,
    required this.selected,
    required this.onTap,
  });

  final CustomerOption area;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.primary50 : AppColors.neutral50,
        child: InkWell(
          key: Key('customer-area-${area.id}'),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    area.name,
                    style:
                        (selected
                                ? AppTextStyles.semiboldH9_14
                                : AppTextStyles.mediumSH8_14)
                            .copyWith(
                              color: selected
                                  ? AppColors.primary500
                                  : AppColors.neutral950,
                            ),
                  ),
                ),
                if (selected)
                  SvgPicture.asset(CustomerAssets.check, width: 18, height: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
