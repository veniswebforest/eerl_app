import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';

/// Bordered search box of the role list screens.
class DashboardSearchField extends StatelessWidget {
  const DashboardSearchField({
    super.key,
    required this.icon,
    required this.hint,
    required this.onChanged,
  });

  /// SVG asset key of the 24px magnifier.
  final String icon;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.regularB7_14.copyWith(
      height: 22 / 14,
      color: AppColors.neutral950,
    );
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color),
    );
    return TextField(
      onChanged: onChanged,
      style: style,
      textInputAction: TextInputAction.search,
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: style.copyWith(color: AppColors.neutral500),
        filled: true,
        fillColor: AppColors.neutral50,
        isDense: true,
        // 55px tall with the 22px line.
        contentPadding: const EdgeInsets.symmetric(vertical: 16.5),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 16, right: 12),
          child: SvgPicture.asset(icon, width: 24, height: 24),
        ),
        prefixIconConstraints: const BoxConstraints(minHeight: 24),
        enabledBorder: border(AppColors.cool400),
        focusedBorder: border(AppColors.primary500),
      ),
    );
  }
}
