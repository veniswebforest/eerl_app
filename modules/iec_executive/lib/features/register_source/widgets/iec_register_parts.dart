import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/features/visits/widgets/iec_follow_up_dialog.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_fields.dart';
import 'package:intl/intl.dart';

/// Section heading with an optional line under it.
class IecSectionHeading extends StatelessWidget {
  const IecSectionHeading(this.title, {super.key, this.help});

  final String title;
  final String? help;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        title,
        style: AppTextStyles.semiboldH8_16.copyWith(
          color: AppColors.neutral950,
        ),
      ),
      if (help != null) ...[
        const SizedBox(height: 8),
        Text(
          help!,
          style: AppTextStyles.mediumSH9_12.copyWith(
            color: AppColors.neutral600,
          ),
        ),
      ],
    ],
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
  });

  final String id;
  final String label;
  final TextEditingController controller;
  final String hint;
  final bool required;
  final int maxLength;
  final List<TextInputFormatter>? formatters;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) => IecField(
    label: label,
    required: required,
    child: DashboardTextField(
      key: Key('iec-source-$id'),
      controller: controller,
      hint: hint,
      maxLength: maxLength,
      formatters: formatters,
      keyboardType: keyboardType,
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
  });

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
      child: DashboardPickerBox(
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
