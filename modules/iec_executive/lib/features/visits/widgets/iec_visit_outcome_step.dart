import 'dart:io';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/shared/widgets/app_image_preview_dialog.dart';
import 'package:eerl_app/shared/widgets/app_photo_capture.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_date_picker.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/features/visits/model/iec_lead.dart';
import 'package:iec_executive/features/visits/model/iec_visit_draft.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_fields.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_labels.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

/// Step 2: how the visit went.
class IecVisitOutcomeStep extends StatefulWidget {
  const IecVisitOutcomeStep({
    super.key,
    required this.draft,
    required this.today,
    required this.showErrors,
    required this.takePhoto,
  });

  final IecVisitDraft draft;
  final DateTime today;
  final bool showErrors;
  final Future<XFile?> Function(BuildContext context) takePhoto;

  @override
  State<IecVisitOutcomeStep> createState() => _IecVisitOutcomeStepState();
}

class _IecVisitOutcomeStepState extends State<IecVisitOutcomeStep> {
  /// The one open dropdown or the calendar.
  String? _open;

  void _toggle(String id) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _open = _open == id ? null : id);
  }

  Future<void> _takePhoto() async {
    final photo = await widget.takePhoto(context);
    if (photo != null && mounted) setState(() => widget.draft.photo = photo);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final draft = widget.draft;
    String? missing(bool isMissing) =>
        widget.showErrors && isMissing ? l10n.fieldRequired : null;
    const gap = SizedBox(height: 24);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IecDropdown<IecVisitOutcome>(
          id: 'visit-outcome',
          label: l10n.outcomeLabel,
          hint: l10n.select,
          values: IecVisitOutcome.values,
          value: draft.outcome,
          labelOf: (outcome) => iecOutcomeLabel(l10n, outcome),
          expanded: _open == 'outcome',
          onToggle: () => _toggle('outcome'),
          onSelected: (outcome) => setState(() {
            draft.outcome = outcome;
            _open = null;
          }),
          error: missing(draft.outcome == null),
        ),
        // Not interested asks why instead of when to come back.
        if (draft.outcome == IecVisitOutcome.notInterested) ...[
          gap,
          IecDropdown<IecNoReason>(
            id: 'visit-reason',
            label: l10n.reasonLabel,
            hint: l10n.select,
            values: IecNoReason.values,
            value: draft.reason,
            labelOf: (reason) => iecReasonLabel(l10n, reason),
            expanded: _open == 'reason',
            onToggle: () => _toggle('reason'),
            onSelected: (reason) => setState(() {
              draft.reason = reason;
              _open = null;
            }),
            error: missing(draft.reason == null),
          ),
        ],
        gap,
        ListenableBuilder(
          listenable: draft.notes,
          builder: (_, _) {
            final error = missing(draft.notes.text.trim().isEmpty);
            return IecField(
              label: l10n.notesLabel,
              error: error,
              child: DashboardTextArea(
                key: const Key('iec-visit-notes'),
                controller: draft.notes,
                hint: l10n.notesHint,
                height: 104,
                maxLength: 150,
                footnote: l10n.maxCharacters(150),
                hasError: error != null,
              ),
            );
          },
        ),
        if (draft.needsFollowUpDate) ...[
          gap,
          IecField(
            label: l10n.nextFollowUpDateLabel,
            error: missing(draft.followUpOn == null),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DashboardPickerBox(
                  key: const Key('iec-visit-follow-up'),
                  value: draft.followUpOn == null
                      ? l10n.selectDate
                      : DateFormat(
                          'EEE d MMM yyyy',
                          locale,
                        ).format(draft.followUpOn!),
                  icon: IecAssets.calendar,
                  onTap: () => _toggle('date'),
                ),
                if (_open == 'date') ...[
                  const SizedBox(height: 4),
                  DashboardDatePicker(
                    today: widget.today,
                    selected: draft.followUpOn,
                    note: l10n.pastDaysNote,
                    cancelLabel: l10n.cancel,
                    doneLabel: l10n.done,
                    previousIcon: IecAssets.monthPrev,
                    nextIcon: IecAssets.monthNext,
                    onCancel: () => setState(() => _open = null),
                    onDone: (day) => setState(() {
                      draft.followUpOn = day;
                      _open = null;
                    }),
                  ),
                ],
              ],
            ),
          ),
        ],
        gap,
        _photoField(l10n),
      ],
    );
  }

  /// One photo at most: once taken it shows as a small square that opens
  /// large, with a remove button; removing it brings the capture row back.
  Widget _photoField(IecLocalizations l10n) {
    final photo = widget.draft.photo;
    return IecField(
      label: l10n.photoOptionalLabel,
      required: false,
      child: AppPhotoCapture(
        captureKey: const Key('iec-visit-photo'),
        label: l10n.takePhoto,
        hint: l10n.photoHelp,
        // As before, taking a photo again replaces the one there: the add
        // square stays beside the photo.
        onCapture: _takePhoto,
        photos: [
          if (photo != null)
            AppCapturedPhoto(
              image: FileImage(File(photo.path)),
              onTap: () => AppImagePreviewDialog.show(
                context,
                imageProvider: FileImage(File(photo.path)),
              ),
              onRemove: () => setState(() => widget.draft.photo = null),
              removeKey: const Key('iec-visit-remove-photo'),
            ),
        ],
      ),
    );
  }
}

/// Thumbnail of the photo taken; a tap shows it large.
class IecVisitPhoto extends StatelessWidget {
  const IecVisitPhoto({
    super.key,
    required this.photo,
    required this.width,
    required this.height,
  });

  final XFile photo;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => AppImagePreviewDialog.show(
      context,
      imageProvider: FileImage(File(photo.path)),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Image.file(
        File(photo.path),
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) =>
            Container(width: width, height: height, color: AppColors.cool200),
      ),
    ),
  );
}
