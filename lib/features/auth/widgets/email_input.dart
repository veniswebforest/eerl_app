import 'package:flutter/material.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/core/utils/input_formatters.dart';

/// Email address input on the login screen.
class EmailInput extends StatelessWidget {
  const EmailInput({
    super.key,
    required this.controller,
    this.hasError = false,
    this.hintText,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final bool hasError;
  final String? hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderSide: BorderSide(color: color),
    borderRadius: BorderRadius.circular(10),
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final idleColor = hasError ? palette.error : palette.cool400;
    final activeColor = hasError ? palette.error : palette.primary500;

    return SizedBox(
      height: 55,
      child: TextField(
        controller: controller,
        keyboardType: AppKeyboards.email,
        textInputAction: TextInputAction.done,
        autofillHints: const [AutofillHints.email],
        autocorrect: false,
        enableSuggestions: false,
        inputFormatters: AppInputFormatters.email,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        style: AppTextStyles.regularB7_14.copyWith(color: palette.neutral950),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: AppTextStyles.regularB7_14.copyWith(
            color: palette.cool500,
          ),
          filled: true,
          fillColor: palette.neutral50,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 16.5,
          ),
          border: _border(idleColor),
          enabledBorder: _border(idleColor),
          focusedBorder: _border(activeColor),
        ),
      ),
    );
  }
}
