import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iec_executive/core/iec_assets.dart';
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
  });

  final DateTime today;
  final IecLead? lead;

  /// A kept form being edited or continued.
  final IecSourceDraft? form;

  @override
  State<IecRegisterSourceScreen> createState() =>
      _IecRegisterSourceScreenState();
}

class _IecRegisterSourceScreenState extends State<IecRegisterSourceScreen> {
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
    const gap = SizedBox(height: 24);

    return ListenableBuilder(
      listenable: _draft,
      builder: (context, _) => IecLeadPage(
        key: const Key('iec-register-source-screen'),
        title: l10n.registerSourceButton,
        bottom: [
          // Grey until every required field is filled.
          DashboardButton(
            key: const Key('iec-source-submit'),
            label: l10n.submitForApproval,
            variant: _draft.complete
                ? DashboardButtonVariant.filled
                : DashboardButtonVariant.muted,
            radius: 12,
            onPressed: _draft.complete ? _submit : null,
          ),
          // A draft has no table on the phone yet, so it is not offered
          // with server data.
          if (!_draft.live) const SizedBox(height: 12),
          if (!_draft.live)
            DashboardButton(
              key: const Key('iec-source-draft'),
              label: l10n.saveAsDraft,
              variant: DashboardButtonVariant.outlined,
              radius: 12,
              onPressed: () => _leave(IecRegisterResult.draft),
            ),
        ],
        children: [
          if (lead != null) ...[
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
                    child: SvgPicture.asset(IecAssets.leadRoute),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.fromYourLead(lead.name),
                      style: AppTextStyles.semiboldH8_16.copyWith(
                        color: AppColors.neutral900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            gap,
          ],
          IecBusinessSection(draft: _draft),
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
      ),
    );
  }
}
