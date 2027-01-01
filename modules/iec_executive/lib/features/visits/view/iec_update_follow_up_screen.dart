import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/core/iec_navigation.dart';
import 'package:iec_executive/core/widgets/iec_save.dart';
import 'package:iec_executive/core/widgets/iec_save_button.dart';
import 'package:iec_executive/features/visits/model/iec_lead.dart';
import 'package:iec_executive/features/visits/model/iec_lead_change.dart';
import 'package:iec_executive/features/visits/view/iec_not_interested_screen.dart';
import 'package:iec_executive/features/visits/widgets/iec_choice_row.dart';
import 'package:iec_executive/features/visits/widgets/iec_follow_up_dialog.dart';
import 'package:iec_executive/features/visits/widgets/iec_lead_page.dart';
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
    this.onSave,
  });

  /// Saves today's visit before the screen closes. Left out on sample data.
  final Future<void> Function(IecLead lead)? onSave;

  final IecLead lead;
  final DateTime today;

  @override
  State<IecUpdateFollowUpScreen> createState() =>
      _IecUpdateFollowUpScreenState();
}

class _IecUpdateFollowUpScreenState extends State<IecUpdateFollowUpScreen>
    with IecSaver {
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

  Future<void> _done(IecLeadChange change) async {
    final save = widget.onSave;
    final saved = await saveFirst(
      save == null ? null : () => save(change.lead),
      failedTitle: IecLocalizations.of(context).visitNotSaved,
    );
    if (saved && mounted) Navigator.of(context).pop(change);
  }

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
        await _done(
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
        await _done(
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
        await _done(IecLeadChange(lead.afterVisit(visit)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final lead = widget.lead;
    final about = [
      lead.area,
      lead.contact,
    ].where((part) => part.trim().isNotEmpty).join(' · ');
    final answers = [
      (
        IecFollowUpAnswer.agreed,
        Icons.handshake_outlined,
        AppColors.primary600,
        l10n.answerAgreed,
        l10n.answerAgreedHelp,
      ),
      (
        IecFollowUpAnswer.moreTime,
        Icons.event_repeat_outlined,
        AppStatusColors.pendingText,
        l10n.answerMoreTime,
        l10n.answerMoreTimeHelp,
      ),
      (
        IecFollowUpAnswer.notInterested,
        Icons.cancel_outlined,
        AppColors.red600,
        l10n.outcomeNotInterested,
        l10n.answerNoHelp,
      ),
    ];

    return IecLeadPage(
      key: const Key('iec-update-follow-up-screen'),
      title: l10n.updateFollowUp,
      headerGap: 16,
      pinBottom: true,
      bottom: [
        // Grey until an answer is chosen. The header's arrow goes back.
        IecSaveButton(
          saving: saving,
          button: DashboardButton(
            key: const Key('iec-follow-up-save'),
            label: l10n.save,
            variant: _answer == null
                ? DashboardButtonVariant.muted
                : DashboardButtonVariant.filled,
            radius: 12,
            onPressed: _answer == null ? null : _save,
          ),
        ),
      ],
      children: [
        // 1. Who this is about.
        DetailSectionCardShell(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: SvgPicture.asset(
                  IecAssets.leadRoute,
                  colorFilter: SharedIcons.tint(AppColors.primary500),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lead.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.semiboldH8_16.copyWith(
                        color: AppColors.neutral950,
                      ),
                    ),
                    if (about.isNotEmpty)
                      Text(
                        about,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.mediumSH9_12.copyWith(
                          color: AppColors.neutral600,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // 2. The answer, each with what happens next.
        DashboardFieldLabel(l10n.whatWasOutcome),
        for (final (answer, icon, color, title, help) in answers) ...[
          const SizedBox(height: 8),
          IecChoiceRow(
            key: Key('iec-answer-${answer.name}'),
            icon: icon,
            color: color,
            title: title,
            help: help,
            selected: answer == _answer,
            onTap: () => setState(() => _answer = answer),
          ),
        ],
        const SizedBox(height: 16),
        // 3. What was said.
        IecField(
          label: l10n.noteLabel,
          error: _noteMissing ? l10n.fieldRequired : null,
          compact: true,
          child: DashboardTextArea(
            key: const Key('iec-follow-up-note'),
            controller: _note,
            hint: l10n.notesHint,
            height: 88,
            maxLength: 150,
            footnote: l10n.maxCharacters(150),
            hasError: _noteMissing,
          ),
        ),
      ],
    );
  }
}
