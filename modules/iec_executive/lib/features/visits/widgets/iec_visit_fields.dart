import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_labeled_dropdown.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:flutter/material.dart';

/// A label, its field and, when shown, what is missing.
class IecField extends StatelessWidget {
  const IecField({
    super.key,
    required this.label,
    required this.child,
    this.required = true,
    this.error,
    this.compact = false,
  });

  final String label;
  final bool required;
  final Widget child;
  final String? error;
  final bool compact;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      DashboardFieldLabel(label, required: required),
      SizedBox(height: compact ? 6 : 8),
      child,
      if (error != null) IecFieldError(error!),
    ],
  );
}

class IecFieldError extends StatelessWidget {
  const IecFieldError(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Text(
      text,
      style: AppTextStyles.mediumSH9_12.copyWith(color: AppColors.red600),
    ),
  );
}

/// The app's dropdown ([AppLabeledDropdown]) over a list of values.
class IecDropdown<T> extends StatelessWidget {
  const IecDropdown({
    super.key,
    required this.id,
    required this.label,
    required this.hint,
    required this.values,
    required this.value,
    required this.labelOf,
    required this.expanded,
    required this.onToggle,
    required this.onSelected,
    this.required = true,
    this.error,
    this.compact = false,
  });

  /// Names the keys of the box and its options.
  final String id;
  final String label;
  final String hint;
  final List<T> values;
  final T? value;
  final String Function(T) labelOf;
  final bool expanded;
  final bool required;
  final VoidCallback onToggle;
  final ValueChanged<T> onSelected;
  final String? error;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final selected = value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppLabeledDropdown(
          label: label,
          requiredField: required,
          // Shown while open too, so the chosen value stays in the box.
          hint: selected == null ? hint : labelOf(selected),
          options: [for (final option in values) labelOf(option)],
          selectedIndex: selected == null ? -1 : values.indexOf(selected),
          expanded: expanded,
          onToggle: onToggle,
          onSelected: (i) => onSelected(values[i]),
          selectorKey: Key('iec-$id'),
          optionKeyPrefix: 'iec-$id-option',
          borderRadius: 10,
          iconSize: 24,
          compact: compact,
        ),
        if (error != null) IecFieldError(error!),
      ],
    );
  }
}
