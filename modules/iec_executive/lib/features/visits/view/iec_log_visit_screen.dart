import 'package:eerl_app/core/location/device_location_service.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/collection/widgets/collection_step_indicator.dart';
import 'package:eerl_app/shared/widgets/app_square_back_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/in_app_camera_screen.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/core/widgets/iec_save.dart';
import 'package:iec_executive/core/widgets/iec_save_button.dart';
import 'package:iec_executive/features/visits/model/iec_lead.dart';
import 'package:iec_executive/features/visits/model/iec_visit_draft.dart';
import 'package:iec_executive/features/visits/widgets/iec_lead_page.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_check_step.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_details_step.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_outcome_step.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_saved_popup.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:iec_executive/core/iec_layout.dart';

/// How the screen was left after saving.
class IecVisitResult {
  const IecVisitResult({
    required this.lead,
    required this.seeVisits,
    this.register = false,
    this.categoryId,
    this.areaId,
    this.lat,
    this.lng,
    this.photoPath,
  });

  final String? categoryId;
  final String? areaId;
  final double? lat;
  final double? lng;
  final String? photoPath;

  final IecLead lead;
  final bool seeVisits;

  /// "Save and register" was pressed.
  final bool register;
}

/// IEC-M02 Log a Visit, three steps. Opens from Home and My visits; back
/// goes one step, then returns there.
class IecLogVisitScreen extends StatefulWidget {
  const IecLogVisitScreen({
    super.key,
    required this.data,
    this.takePhoto,
    this.locate,
    this.onSave,
  });

  /// Saves the visit (the phone's database and outbox, in the main app) and
  /// answers the lead with its new id. "Visit saved" shows only after it;
  /// when it fails the form stays as filled. Left out on sample data.
  final Future<IecLead> Function(IecVisitResult result)? onSave;

  /// The device's GPS when left out.
  final Future<({double lat, double lng})?> Function()? locate;

  final IecVisitsData data;

  /// The app camera when left out.
  final Future<XFile?> Function(BuildContext context)? takePhoto;

  @override
  State<IecLogVisitScreen> createState() => _IecLogVisitScreenState();
}

class _IecLogVisitScreenState extends State<IecLogVisitScreen> with IecSaver {
  final _draft = IecVisitDraft();
  final _scroll = ScrollController();
  var _step = 1;
  var _showErrors = false;

  @override
  void dispose() {
    _draft.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _goTo(int step) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _step = step;
      _showErrors = false;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _continue() {
    final complete = _step == 1
        ? _draft.detailsComplete
        : _draft.outcomeComplete;
    if (!complete) {
      setState(() => _showErrors = true);
      return;
    }
    _goTo(_step + 1);
  }

  IecLead _lead() => IecLead(
    name: _draft.business.text.trim(),
    type: _draft.type ?? IecLeadType.other,
    categoryName: _draft.category?.name,
    contact: _draft.contact.text.trim(),
    role: _draft.role,
    mobile: _draft.mobile.text,
    address: _draft.address.text.trim(),
    street: _draft.address.text.trim().split(',').first,
    area: _draft.area!,
    visits: [
      IecLeadVisit(
        date: widget.data.today,
        state: switch (_draft.outcome!) {
          IecVisitOutcome.interested => IecLeadState.interested,
          IecVisitOutcome.needsFollowUp => IecLeadState.needsFollowUp,
          IecVisitOutcome.notInterested => IecLeadState.notInterested,
        },
        note: _draft.notes.text.trim(),
        reason: _draft.outcome == IecVisitOutcome.notInterested
            ? _draft.reason
            : null,
        photo: _draft.photo,
      ),
    ],
    followUpOn: _draft.needsFollowUpDate ? _draft.followUpOn : null,
  );

  IecVisitResult _result(
    IecLead lead, {
    required bool seeVisits,
    bool register = false,
  }) => IecVisitResult(
    lead: lead,
    seeVisits: seeVisits,
    register: register,
    categoryId: _draft.category?.id,
    areaId: widget.data.areaChoices
        .where((a) => a.name == _draft.area)
        .firstOrNull
        ?.id,
    lat: _draft.lat,
    lng: _draft.lng,
    photoPath: _draft.photo?.path,
  );

  Future<void> _save({bool register = false}) async {
    final l10n = IecLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    var lead = _lead();
    final save = widget.onSave;
    final saved = await saveFirst(
      save == null
          ? null
          : () async => lead = await save(
              _result(lead, seeVisits: true, register: register),
            ),
      failedTitle: l10n.visitNotSaved,
    );
    if (!saved || !mounted) return;
    if (register) {
      Navigator.of(context).pop(_result(lead, seeVisits: true, register: true));
      return;
    }
    final seeVisits = await showIecVisitSavedPopup(
      context,
      message: lead.followUpOn == null
          ? l10n.visitSavedClosed(lead.name)
          : l10n.visitSavedFollowUp(
              lead.name,
              DateFormat('EEE d MMM', locale).format(lead.followUpOn!),
            ),
    );
    if (!mounted) return;
    Navigator.of(context).pop(_result(lead, seeVisits: seeVisits ?? false));
  }

  Future<({double lat, double lng})?> _gps() async {
    final fix = await DeviceLocationService().bestAvailableCoordinates();
    return fix == null ? null : (lat: fix.latitude, lng: fix.longitude);
  }

  Future<XFile?> _camera(BuildContext context) =>
      InAppCameraScreen.capture(context, recoveryId: 'iec.visit.photo');

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final padding = MediaQuery.paddingOf(context);

    return PopScope(
      canPop: _step == 1 && !saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !saving) _goTo(_step - 1);
      },
      child: Scaffold(
        key: const Key('iec-log-visit-screen'),
        backgroundColor: AppColors.backgroundColor,
        // The step's button stays in reach, as on the other IEC forms.
        bottomNavigationBar: IecBottomBar(children: _buttons(l10n)),
        body: SingleChildScrollView(
          controller: _scroll,
          padding: EdgeInsets.fromLTRB(20, padding.top + 18, 20, 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: IecLayout.pageMaxWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Back and the title, as on the other IEC pages, so every
                  // step says where it is.
                  Row(
                    children: [
                      AppSquareBackButton(
                        onTap: () => Navigator.of(context).maybePop(),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          l10n.logVisit,
                          style: AppTextStyles.semiboldH6_20.copyWith(
                            color: AppColors.neutral950,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  CollectionStepIndicator(currentStep: _step),
                  const SizedBox(height: 12),
                  Text(
                    l10n.logVisitStep(_step, 3, switch (_step) {
                      1 => l10n.visitStepDetails,
                      2 => l10n.outcomeLabel,
                      _ => l10n.checkAndSave,
                    }),
                    style: AppTextStyles.semiboldH9_14.copyWith(
                      color: AppColors.primary700,
                    ),
                  ),
                  const SizedBox(height: 20),
                  switch (_step) {
                    1 => IecVisitDetailsStep(
                      draft: _draft,
                      data: widget.data,
                      showErrors: _showErrors,
                      locate: widget.locate ?? _gps,
                    ),
                    2 => IecVisitOutcomeStep(
                      draft: _draft,
                      today: widget.data.today,
                      showErrors: _showErrors,
                      takePhoto: widget.takePhoto ?? _camera,
                    ),
                    _ => IecVisitCheckStep(draft: _draft),
                  },
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buttons(IecLocalizations l10n) {
    if (_step < 3) {
      return [
        DashboardButton(
          key: const Key('iec-visit-continue'),
          label: l10n.continueLabel,
          trailingIcon: IecAssets.continueArrow,
          radius: 12,
          onPressed: _continue,
        ),
      ];
    }
    return [
      IecSaveButton(
        saving: saving,
        button: DashboardButton(
          key: const Key('iec-save-visit'),
          label: l10n.saveVisit,
          radius: 12,
          onPressed: _save,
        ),
      ),
      // Registering is only for a business that said yes.
      if (!saving && _draft.outcome == IecVisitOutcome.interested) ...[
        const SizedBox(height: 12),
        DashboardButton(
          key: const Key('iec-save-register'),
          label: l10n.saveAndRegister,
          variant: DashboardButtonVariant.outlined,
          radius: 12,
          onPressed: () => _save(register: true),
        ),
      ],
    ];
  }
}
