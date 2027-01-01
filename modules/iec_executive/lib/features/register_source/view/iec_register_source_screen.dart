import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/core/widgets/iec_save.dart';
import 'package:iec_executive/core/widgets/iec_save_button.dart';
import 'package:iec_executive/features/register_source/model/iec_source_draft.dart';
import 'package:iec_executive/features/register_source/widgets/iec_business_sections.dart';
import 'package:iec_executive/features/register_source/widgets/iec_schedule_section.dart';
import 'package:iec_executive/features/register_source/widgets/iec_sent_for_approval_popup.dart';
import 'package:iec_executive/features/register_source/widgets/iec_terms_sections.dart';
import 'package:iec_executive/features/visits/model/iec_lead.dart';
import 'package:iec_executive/features/visits/widgets/iec_lead_page.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';

/// How the form was left.
enum IecRegisterResult { draft, seeRegistrations, home }

/// The result and the filled form, which the registration keeps.
class IecRegisterOutcome {
  const IecRegisterOutcome(this.result, this.form);

  final IecRegisterResult result;
  final IecSourceDraft form;
}

/// IEC-M02 Register a Source. Opens from a lead (filled from it) or from Home
/// (empty); back returns there.
class IecRegisterSourceScreen extends StatefulWidget {
  const IecRegisterSourceScreen({
    super.key,
    required this.today,
    this.lead,
    this.form,
    this.onSubmit,
  });

  /// Saves the registration (the phone's database and outbox, in the main
  /// app). "Sent for approval" shows only after it; when it fails the form
  /// stays as filled. Left out on sample data.
  final Future<void> Function(IecSourceDraft form)? onSubmit;

  final DateTime today;
  final IecLead? lead;

  /// A kept form being edited or continued.
  final IecSourceDraft? form;

  @override
  State<IecRegisterSourceScreen> createState() =>
      _IecRegisterSourceScreenState();
}

class _IecRegisterSourceScreenState extends State<IecRegisterSourceScreen>
    with IecSaver {
  late final _draft =
      widget.form ?? IecSourceDraft(today: widget.today, lead: widget.lead);

  /// Set once the form is handed to a registration, which then owns it.
  var _kept = false;

  @override
  void dispose() {
    if (!_kept && widget.form == null) _draft.dispose();
    super.dispose();
  }

  void _leave(IecRegisterResult result) {
    _kept = true;
    Navigator.of(context).pop(IecRegisterOutcome(result, _draft));
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final save = widget.onSubmit;
    final saved = await saveFirst(
      save == null ? null : () => save(_draft),
      failedTitle: IecLocalizations.of(context).registrationNotSent,
    );
    if (!saved || !mounted) return;
    final see = await showIecSentForApprovalPopup(
      context,
      name: _draft.business.text.trim(),
    );
    if (!mounted) return;
    _leave(
      see == true ? IecRegisterResult.seeRegistrations : IecRegisterResult.home,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final lead = _draft.lead;
    const gap = SizedBox(height: 12);

    return ListenableBuilder(
      listenable: _draft,
      builder: (context, _) {
        // Says why Submit is grey.
        final missing = [
          if (!_draft.businessComplete) l10n.businessLabel,
          if (!_draft.personComplete) l10n.personSection,
          if (!_draft.locationComplete) l10n.locationSection,
          if (!_draft.scheduleComplete) l10n.scheduleSection,
          if (!_draft.materialComplete) l10n.materialSection,
          if (!_draft.paymentComplete) l10n.paymentSection,
          if (!_draft.documentsValid) l10n.gstinAndPan,
        ].join(', ');
        return IecLeadPage(
          key: const Key('iec-register-source-screen'),
          title: l10n.registerSourceButton,
          subtitle: lead == null ? null : l10n.fromYourLead(lead.name),
          headerGap: 16,
          pinBottom: true,
          bottom: [
            // Leaves its room to the form while the keyboard is open.
            if (missing.isNotEmpty &&
                MediaQuery.viewInsetsOf(context).bottom == 0) ...[
              Text(
                l10n.stillToFill(missing),
                key: const Key('iec-source-missing'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.mediumSH9_12.copyWith(
                  color: AppStatusColors.pendingText,
                ),
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                // A draft has no table on the phone yet, so it is not offered
                // with server data.
                if (!_draft.live) ...[
                  Expanded(
                    flex: 2,
                    child: DashboardButton(
                      key: const Key('iec-source-draft'),
                      label: l10n.saveAsDraft,
                      variant: DashboardButtonVariant.outlined,
                      radius: 12,
                      textStyle: AppTextStyles.boldH8_14,
                      onPressed: () => _leave(IecRegisterResult.draft),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                // Grey until every required field is filled.
                Expanded(
                  flex: 3,
                  child: IecSaveButton(
                    saving: saving,
                    button: DashboardButton(
                      key: const Key('iec-source-submit'),
                      label: l10n.submitForApproval,
                      variant: _draft.complete
                          ? DashboardButtonVariant.filled
                          : DashboardButtonVariant.muted,
                      radius: 12,
                      textStyle: AppTextStyles.boldH8_14,
                      onPressed: _draft.complete ? _submit : null,
                    ),
                  ),
                ),
              ],
            ),
          ],
          children: [
            IecBusinessSection(draft: _draft),
            gap,
            IecPersonSection(draft: _draft),
            gap,
            IecLocationSection(draft: _draft),
            gap,
            IecScheduleSection(draft: _draft),
            gap,
            IecMaterialSection(draft: _draft),
            gap,
            IecPaymentSection(draft: _draft),
            gap,
            IecDocumentsSection(draft: _draft),
          ],
        );
      },
    );
  }
}
