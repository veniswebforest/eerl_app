import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_required_text.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_choice_chips.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/core/widgets/iec_error_on_leave.dart';
import 'package:iec_executive/features/visits/widgets/iec_choice_row.dart';
import 'package:iec_executive/features/visits/widgets/iec_follow_up_dialog.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_fields.dart';
import 'package:intl/intl.dart';

/// One topic of the form as a white card: its icon and name, a green tick
/// once everything it needs is filled, and its fields. With [onToggle] the
/// fields fold away, for what may be left out.
class IecFormSection extends StatelessWidget {
  const IecFormSection({
    super.key,
    required this.icon,
    required this.title,
    required this.children,
    this.help,
    this.required = false,
    this.complete,
    this.expanded = true,
    this.onToggle,
  });

  final IconData icon;
  final String title;
  final String? help;
  final List<Widget> children;

  /// A red "*" after the title, for a card that must be filled but has no
  /// field label of its own.
  final bool required;

  /// Null shows no tick, e.g. for an optional card.
  final bool? complete;
  final bool expanded;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final heading = Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primary500.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: AppColors.primary600),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppRequiredText(
                title,
                required: required,
                style: AppTextStyles.semiboldH8_16.copyWith(
                  color: AppColors.neutral950,
                ),
              ),
              if (help != null) ...[
                const SizedBox(height: 2),
                Text(
                  help!,
                  style: AppTextStyles.mediumSH9_12.copyWith(
                    color: AppColors.neutral600,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (complete != null) ...[
          const SizedBox(width: 12),
          IecTick(selected: complete!),
        ],
        if (onToggle != null) ...[
          const SizedBox(width: 12),
          Icon(
            expanded
                ? Icons.keyboard_arrow_up_rounded
                : Icons.keyboard_arrow_down_rounded,
            color: AppColors.neutral900,
          ),
        ],
      ],
    );
    return DetailSectionCardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (onToggle == null)
            heading
          else
            Semantics(
              button: true,
              expanded: expanded,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onToggle,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: heading,
                ),
              ),
            ),
          if (expanded)
            for (final child in children) ...[
              const SizedBox(height: 14),
              child,
            ],
        ],
      ),
    );
  }
}

/// Two fields side by side where there is room (a tablet), else one under
/// the other.
class IecFieldPair extends StatelessWidget {
  const IecFieldPair(this.first, this.second, {super.key});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => constraints.maxWidth >= 520
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: first),
              const SizedBox(width: 16),
              Expanded(child: second),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [first, const SizedBox(height: 14), second],
          ),
  );
}

/// A labelled choice of a few short answers, all in sight and picked with
/// one tap. Pills are keyed `iec-<id>-option-0`, …
class IecChipField<T> extends StatelessWidget {
  const IecChipField({
    super.key,
    required this.id,
    required this.label,
    required this.values,
    required this.value,
    required this.labelOf,
    required this.onSelected,
  });

  final String id;
  final String label;
  final List<T> values;
  final T? value;
  final String Function(T) labelOf;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => IecField(
    label: label,
    compact: true,
    child: DashboardChoiceChips<T?>(
      checkIcon: IecAssets.choiceCheck,
      keyPrefix: 'iec-$id-option',
      minHeight: 44,
      selected: value,
      onSelected: (picked) => onSelected(picked as T),
      choices: [for (final option in values) (option, labelOf(option))],
    ),
  );
}

/// Labelled single-line box of the form.
class IecTextRow extends StatelessWidget {
  const IecTextRow({
    super.key,
    required this.id,
    required this.label,
    required this.controller,
    required this.hint,
    this.required = true,
    this.maxLength = 80,
    this.formatters,
    this.keyboardType,
    this.error,
  });

  /// What is wrong with what is typed; shown once the field is left.
  final String? error;
  final String id;
  final String label;
  final TextEditingController controller;
  final String hint;
  final bool required;
  final int maxLength;
  final List<TextInputFormatter>? formatters;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) => IecErrorOnLeave(
    error: error,
    builder: (error) => IecField(
      label: label,
      required: required,
      compact: true,
      error: error,
      child: DashboardTextField(
        compact: true,
        hasError: error != null,
        key: Key('iec-source-$id'),
        controller: controller,
        hint: hint,
        maxLength: maxLength,
        formatters: formatters,
        keyboardType: keyboardType,
      ),
    ),
  );
}

/// Labelled date box opening the shared calendar.
class IecDateRow extends StatelessWidget {
  const IecDateRow({
    super.key,
    required this.id,
    required this.label,
    required this.hint,
    required this.value,
    required this.today,
    required this.onPicked,
    this.lastDate,
    this.required = true,
    this.error,
  });

  final String? error;

  final String id;
  final String label;
  final String hint;
  final DateTime? value;
  final DateTime today;
  final DateTime? lastDate;
  final bool required;
  final ValueChanged<DateTime> onPicked;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    return IecField(
      label: label,
      required: required,
      compact: true,
      error: error,
      child: DashboardPickerBox(
        compact: true,
        key: Key('iec-source-$id'),
        value: value == null
            ? hint
            : DateFormat('EEE d MMM yyyy', locale).format(value!),
        icon: IecAssets.calendar,
        onTap: () async {
          FocusManager.instance.primaryFocus?.unfocus();
          final day = await showIecFollowUpDialog(
            context,
            today: today,
            lastDate: lastDate,
          );
          if (day != null) onPicked(day);
        },
      ),
    );
  }
}

/// Pale green box with a caption and a bold line, e.g. the next pickups.
class IecSummaryBox extends StatelessWidget {
  const IecSummaryBox({super.key, required this.text, this.caption});

  final String? caption;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: AppColors.primary50,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (caption != null) ...[
          Text(
            caption!,
            style: AppTextStyles.mediumSH9_12.copyWith(
              color: AppColors.mutedText,
            ),
          ),
          const SizedBox(height: 2),
        ],
        Text(
          text,
          style: AppTextStyles.semiboldH9_14.copyWith(
            color: AppColors.neutral950,
          ),
        ),
      ],
    ),
  );
}
