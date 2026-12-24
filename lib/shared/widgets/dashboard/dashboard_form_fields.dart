import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_required_text.dart';

const Color _valueColor = AppColors.inkSoft;

/// Label above a form field, with a red " *" when it is required.
class DashboardFieldLabel extends StatelessWidget {
  const DashboardFieldLabel(this.label, {super.key, this.required = true});

  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) => AppRequiredText(
    label,
    required: required,
    style: AppTextStyles.mediumSH8_14.copyWith(color: AppColors.neutral950),
  );
}

/// Height of a compact field on the long forms; the others are 55.
const double dashboardCompactFieldHeight = 48;

/// 55px bordered box that opens a picker: its value and a trailing icon.
class DashboardPickerBox extends StatelessWidget {
  const DashboardPickerBox({
    super.key,
    required this.value,
    this.icon,
    required this.onTap,
    this.iconQuarterTurns = 0,
    this.compact = false,
    this.placeholder = false,
  });

  final String value;

  /// SVG asset key of the 24px icon.
  final String? icon;
  final int iconQuarterTurns;
  final VoidCallback onTap;
  final bool compact;

  /// [value] is only the hint ("Choose a date"): drawn grey.
  final bool placeholder;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.neutral50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppColors.cool400),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: compact ? dashboardCompactFieldHeight : 55,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.regularB7_14.copyWith(
                      height: 22 / 14,
                      color: placeholder ? AppColors.cool500 : _valueColor,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (icon != null)
                  RotatedBox(
                    quarterTurns: iconQuarterTurns,
                    child: SvgPicture.asset(icon!, width: 24, height: 24),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bordered multi-line text box of a fixed height.
class DashboardTextArea extends StatelessWidget {
  const DashboardTextArea({
    super.key,
    required this.controller,
    required this.hint,
    this.height = 72,
    this.maxLength = 500,
    this.hasError = false,
    this.footnote,
  });

  final TextEditingController controller;
  final String hint;

  /// Small grey line in the bottom right corner, e.g. the length limit.
  final String? footnote;
  final double height;
  final int maxLength;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.regularB7_14.copyWith(
      height: 22 / 14,
      color: _valueColor,
    );
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: color),
    );
    final field = SizedBox(
      height: height,
      child: TextField(
        controller: controller,
        maxLines: null,
        expands: true,
        maxLength: maxLength,
        buildCounter:
            (_, {required currentLength, required isFocused, maxLength}) =>
                null,
        textAlignVertical: TextAlignVertical.top,
        textCapitalization: TextCapitalization.sentences,
        style: style,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: style.copyWith(color: AppColors.neutral400),
          filled: true,
          fillColor: AppColors.neutral50,
          contentPadding: EdgeInsets.fromLTRB(
            12,
            12,
            12,
            footnote == null ? 12 : 30,
          ),
          enabledBorder: border(
            hasError ? AppColors.red600 : AppColors.cool400,
          ),
          focusedBorder: border(
            hasError ? AppColors.red600 : AppColors.primary500,
          ),
        ),
      ),
    );
    if (footnote == null) return field;
    return Stack(
      children: [
        field,
        Positioned(
          right: 12,
          bottom: 8,
          child: IgnorePointer(
            child: Text(
              footnote!,
              style: AppTextStyles.mediumSH9_12.copyWith(
                color: AppColors.neutral400,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 55px bordered single-line text box.
class DashboardTextField extends StatelessWidget {
  const DashboardTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.maxLength = 80,
    this.hasError = false,
    this.formatters,
    this.keyboardType,
    this.compact = false,
  });

  final TextEditingController controller;
  final String hint;
  final int maxLength;
  final bool hasError;
  final List<TextInputFormatter>? formatters;
  final TextInputType? keyboardType;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.regularB7_14.copyWith(
      color: AppColors.neutral950,
    );
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: color),
    );
    return TextField(
      controller: controller,
      maxLength: maxLength,
      textCapitalization: keyboardType == null
          ? TextCapitalization.words
          : TextCapitalization.none,
      inputFormatters: formatters,
      keyboardType: keyboardType,
      textInputAction: TextInputAction.next,
      style: style,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: style.copyWith(color: AppColors.neutral400),
        counterText: '',
        filled: true,
        fillColor: AppColors.neutral50,
        isDense: compact,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: compact ? 13 : 17,
        ),
        enabledBorder: border(hasError ? AppColors.red600 : AppColors.cool400),
        focusedBorder: border(
          hasError ? AppColors.red600 : AppColors.primary500,
        ),
      ),
    );
  }
}
