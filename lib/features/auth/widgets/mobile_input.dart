import 'package:flutter/material.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_mobile_number_field.dart';

/// Mobile number input with a separate fixed country-code box.
class MobileNumberInput extends StatelessWidget {
  const MobileNumberInput({
    super.key,
    required this.controller,
    required this.focusNode,
    this.hasError = false,
    this.countryCode = '+91',
    this.hintText,
    this.onChanged,
    this.onCountryCodeTap,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasError;
  final String countryCode;
  final String? hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onCountryCodeTap;

  @override
  Widget build(BuildContext context) => AppMobileNumberField(
    controller: controller,
    focusNode: focusNode,
    hasError: hasError,
    countryCode: countryCode,
    onCountryCodeTap: onCountryCodeTap,
    hintText: hintText,
    onChanged: onChanged,
    height: 55,
    countryCodeWidth: 55,
    spacing: 6,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16.5),
    countryCodeStyle: AppTextStyles.mediumSH8_14.copyWith(
      color: context.palette.neutral900,
    ),
  );
}
