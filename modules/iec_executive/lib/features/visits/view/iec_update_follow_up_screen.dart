import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/core/iec_navigation.dart';
import 'package:iec_executive/features/visits/model/iec_lead.dart';
import 'package:iec_executive/features/visits/model/iec_lead_change.dart';
import 'package:iec_executive/features/visits/view/iec_not_interested_screen.dart';
import 'package:iec_executive/features/visits/widgets/iec_follow_up_dialog.dart';
import 'package:iec_executive/features/visits/widgets/iec_lead_page.dart';
import 'package:iec_executive/features/visits/widgets/iec_radio_card.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_fields.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';

enum IecFollowUpAnswer { agreed, moreTime, notInterested }

/// IEC-M02 Update Follow-up: today's visit to a lead. Pops what changed, or
/// nothing on back.
class IecUpdateFollowUpScreen extends StatefulWidget {
  const IecUpdateFollowUpScreen({
    super.key,
    required this.lead,
    required this.today,
  });

  final IecLead lead;
  final DateTime today;

  @override
  State<IecUpdateFollowUpScreen> createState() =>
      _IecUpdateFollowUpScreenState();
}

class _IecUpdateFollowUpScreenState extends State<IecUpdateFollowUpScreen> {
  final _note = TextEditingController();
  IecFollowUpAnswer? _answer;
  var _noteMissing = false;

  @override
  void initState() {
    super.initState();
    _note.addListener(() {
      if (_noteMissing && _note.text.trim().isNotEmpty) {
        setState(() => _noteMissing = false);
      }
    });
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _done(IecLeadChange change) => Navigator.of(context).pop(change);

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final note = _note.text.trim();
    if (note.isEmpty) {
      setState(() => _noteMissing = true);
      return;
    }
    final lead = widget.lead;
    final today = widget.today;
    switch (_answer!) {
      case IecFollowUpAnswer.agreed:
        _done(
          IecLeadChange(
            lead.afterVisit(
              IecLeadVisit(
                date: today,
                state: IecLeadState.interested,
                note: note,
              ),
            ),
            register: true,
          ),
        );
      case IecFollowUpAnswer.moreTime:
        final day = await showIecFollowUpDialog(context, today: today);
        if (day == null || !mounted) return;
        _done(
          IecLeadChange(
            lead.afterVisit(
              IecLeadVisit(
                date: today,
                state: IecLeadState.needsFollowUp,
                note: note,
              ),
              followUpOn: day,
            ),
          ),
        );
      case IecFollowUpAnswer.notInterested:
        final visit = await pushIecScreen<IecLeadVisit>(
          context,
          (_) => IecNotInterestedScreen(lead: lead, today: today, note: note),
        );
        if (visit == null || !mounted) return;
        _done(IecLeadChange(lead.afterVisit(visit)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final regular = AppTextStyles.regularB7_14.copyWith(
      height: 22 / 14,
      color: AppColors.neutral950,
    );
    final answers = [
      (
        IecFollowUpAnswer.agreed,
        l10n.answerAgreed,
        l10n.answerAgreedHelp,
        AppColors.primary500,
      ),
      (
        IecFollowUpAnswer.moreTime,
        l10n.answerMoreTime,
        l10n.answerMoreTimeHelp,
        // Darker amber: yellow 600 text was hard to read on white.
        AppColors.amberDeep,
      ),
      (
        IecFollowUpAnswer.notInterested,
        l10n.outcomeNotInterested,
        l10n.answerNoHelp,
        AppColors.red600,
      ),
    ];

    return IecLeadPage(
      key: const Key('iec-update-follow-up-screen'),
      title: l10n.updateFollowUp,
      bottom: [
        DashboardButton(
          key: const Key('iec-follow-up-save'),
          label: l10n.save,
          radius: 12,
          onPressed: _answer == null ? null : _save,
        ),
        const SizedBox(height: 12),
        DashboardButton(
          label: l10n.back,
          variant: DashboardButtonVariant.neutral,
          radius: 12,
          textStyle: AppTextStyles.semiboldH8_16,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ],
      children: [
        DashboardCard(
          radius: 12,
          padding: const EdgeInsets.all(12),
          color: AppColors.primary50,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.leadLabel,
                style: AppTextStyles.semiboldH9_14.copyWith(
                  color: AppColors.neutral950,
                ),
              ),
              const SizedBox(height: 6),
              Text('${widget.lead.name} · ${widget.lead.area}', style: regular),
            ],
          ),
        ),
        const SizedBox(height: 32),
        Text(
          l10n.whatWasOutcome,
          style: AppTextStyles.semiboldH9_14.copyWith(color: AppColors.inkSoft),
        ),
        for (final (answer, title, help, color) in answers) ...[
          const SizedBox(height: 16),
          IecRadioCard(
            key: Key('iec-answer-${answer.name}'),
            selected: answer == _answer,
            onTap: () => setState(() => _answer = answer),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.boldH7_16.copyWith(
                    fontSize: 14,
                    color: color,
                  ),
                ),
                const SizedBox(height: 6),
                Text(help, style: regular),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        IecField(
          label: l10n.noteLabel,
          error: _noteMissing ? l10n.fieldRequired : null,
          child: DashboardTextArea(
            key: const Key('iec-follow-up-note'),
            controller: _note,
            hint: l10n.notesHint,
            height: 104,
            maxLength: 150,
            footnote: l10n.maxCharacters(150),
            hasError: _noteMissing,
          ),
        ),
      ],
    );
  }
}
