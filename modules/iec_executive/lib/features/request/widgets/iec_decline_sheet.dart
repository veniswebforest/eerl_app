import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_required_text.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';
import 'package:pickup_supervisor/core/widgets/module_modal.dart';

/// IEC-M05 "Decline with a Reply". Answers the reply, or null on Cancel.
Future<String?> showIecDeclineSheet(
  BuildContext context,
  String sourceName, {
  bool answer = false,
}) => showModuleSheet<String>(
  context,
  builder: (_) => IecLocalizationScope(
    child: _DeclineForm(sourceName: sourceName, answer: answer),
  ),
);

class _DeclineForm extends StatefulWidget {
  const _DeclineForm({required this.sourceName, this.answer = false});

  final String sourceName;

  /// True for a complaint: the same sheet with the words of an answer and
  /// a green button (answering is not a refusal).
  final bool answer;

  @override
  State<_DeclineForm> createState() => _DeclineFormState();
}

class _DeclineFormState extends State<_DeclineForm> {
  final _reply = TextEditingController();

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final style = AppTextStyles.regularB7_14.copyWith(
      height: 22 / 14,
      color: AppColors.neutral950,
    );
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: color),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.answer ? l10n.answerSheetTitle : l10n.declineSheetTitle,
          style: AppTextStyles.semiboldH7_18.copyWith(
            color: AppColors.neutral950,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          widget.answer
              ? l10n.answeredToastMessage(widget.sourceName)
              : l10n.declineSheetSubtitle(widget.sourceName),
          style: AppTextStyles.mediumSH9_12.copyWith(
            color: AppColors.neutral600,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 96,
          child: TextField(
            key: const Key('iec-decline-reply'),
            controller: _reply,
            maxLines: null,
            expands: true,
            textAlignVertical: TextAlignVertical.top,
            textCapitalization: TextCapitalization.sentences,
            // The server takes replies of up to 500 characters.
            maxLength: 500,
            buildCounter:
                (_, {required currentLength, required isFocused, maxLength}) =>
                    null,
            style: style,
            decoration: InputDecoration(
              // The box has no label, so the hint says it is needed.
              hint: AppRequiredText(
                widget.answer ? l10n.answerReplyHint : l10n.declineReplyHint,
                required: true,
                style: style.copyWith(color: AppColors.neutral400),
              ),
              filled: true,
              fillColor: AppColors.neutral50,
              contentPadding: const EdgeInsets.all(12),
              enabledBorder: border(AppColors.cool400),
              focusedBorder: border(AppColors.primary500),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _reply,
          builder: (context, value, _) {
            final text = value.text.trim();
            return DashboardButton(
              key: const Key('iec-decline-and-reply'),
              label: widget.answer ? l10n.answerAndSend : l10n.declineAndReply,
              variant: widget.answer
                  ? DashboardButtonVariant.filled
                  : DashboardButtonVariant.filledDanger,
              radius: 12,
              onPressed: text.isEmpty
                  ? null
                  : () => Navigator.of(context).pop(text),
            );
          },
        ),
        const SizedBox(height: 12),
        DashboardButton(
          key: const Key('iec-decline-cancel'),
          label: l10n.cancel,
          variant: DashboardButtonVariant.neutral,
          height: 48,
          radius: 12,
          textStyle: AppTextStyles.semiboldH8_16,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
