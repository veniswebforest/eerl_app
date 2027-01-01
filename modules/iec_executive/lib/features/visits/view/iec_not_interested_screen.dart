import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/features/visits/model/iec_lead.dart';
import 'package:iec_executive/features/visits/widgets/iec_lead_page.dart';
import 'package:iec_executive/features/visits/widgets/iec_radio_card.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_fields.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_labels.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';

/// IEC-M02 Not Interested: the reason that closes a lead. Pops the closing
/// visit, or nothing on back.
class IecNotInterestedScreen extends StatefulWidget {
  const IecNotInterestedScreen({
    super.key,
    required this.lead,
    required this.today,
    this.note = '',
  });

  final IecLead lead;
  final DateTime today;

  /// What was already written on Update follow-up.
  final String note;

  @override
  State<IecNotInterestedScreen> createState() => _IecNotInterestedScreenState();
}

class _IecNotInterestedScreenState extends State<IecNotInterestedScreen> {
  late final _note = TextEditingController(text: widget.note);
  IecNoReason? _reason;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final reason = _reason;
    return IecLeadPage(
      key: const Key('iec-not-interested-screen'),
      title: l10n.outcomeNotInterested,
      pinBottom: true,
      bottom: [
        DashboardButton(
          key: const Key('iec-close-lead'),
          label: l10n.closeTheLead,
          variant: DashboardButtonVariant.filledDanger,
          radius: 12,
          onPressed: reason == null
              ? null
              : () => Navigator.of(context).pop(
                  IecLeadVisit(
                    date: widget.today,
                    state: IecLeadState.notInterested,
                    reason: reason,
                    note: _note.text.trim(),
                  ),
                ),
        ),
      ],
      children: [
        DashboardCard(
          radius: 12,
          padding: const EdgeInsets.all(8),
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
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  [
                    widget.lead.name,
                    widget.lead.area,
                  ].where((part) => part.trim().isNotEmpty).join(' · '),
                  style: AppTextStyles.semiboldH8_16.copyWith(
                    color: AppColors.neutral900,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        DashboardFieldLabel(l10n.reasonLabel),
        for (final option in IecNoReason.values) ...[
          const SizedBox(height: 8),
          IecRadioCard(
            key: Key('iec-reason-${option.name}'),
            outlined: true,
            selectedColor: AppColors.red400,
            selected: option == reason,
            onTap: () => setState(() => _reason = option),
            child: Text(
              iecReasonLabel(l10n, option),
              style: AppTextStyles.regularB7_14.copyWith(
                color: AppColors.neutral950,
              ),
            ),
          ),
        ],
        const SizedBox(height: 24),
        IecField(
          label: l10n.noteOptionalLabel,
          required: false,
          child: DashboardTextArea(
            controller: _note,
            hint: l10n.notesHint,
            height: 104,
            maxLength: 150,
            footnote: l10n.maxCharacters(150),
          ),
        ),
      ],
    );
  }
}
