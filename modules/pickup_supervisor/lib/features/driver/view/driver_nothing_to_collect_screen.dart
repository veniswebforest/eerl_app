import 'dart:async';
import 'dart:io';

import 'package:pickup_supervisor/core/layout/driver_layout.dart';
import 'package:eerl_app/shared/widgets/app_photo_capture.dart';
import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/widgets/module_status_accent.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:eerl_app/features/outbound/data/outbound_writes.dart';
import 'package:pickup_supervisor/features/driver/data/driver_stop_entry.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/core/widgets/module_text_fields.dart';
import 'package:pickup_supervisor/features/driver/service/driver_photo_capture.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_dashboard_widgets.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_pickup_form_widgets.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_stops_widgets.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_voice_note_recorder.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

const _package = 'pickup_supervisor';
const _assets = 'assets/icons/driver/stop_detail_v2';

enum _NothingReason {
  closed,
  noMaterial,
  refused,
  notReachable,
  vehicleFull,
  other,
}

class DriverNothingToCollectScreen extends StatelessWidget {
  const DriverNothingToCollectScreen({super.key, this.target});

  /// The live stop; null shows the design preview.
  final DriverStopTarget? target;

  @override
  Widget build(BuildContext context) {
    return DriverLocalizationScope(
      child: _NothingToCollectView(target: target),
    );
  }
}

class _NothingToCollectView extends StatefulWidget {
  const _NothingToCollectView({this.target});

  final DriverStopTarget? target;

  @override
  State<_NothingToCollectView> createState() => _NothingToCollectViewState();
}

class _NothingToCollectViewState extends State<_NothingToCollectView> {
  static const _maximumPhotos = 2;

  /// Per stop, so a photo of another stop is never restored here.
  String get _recoveryId =>
      'driver.pickup.nothing_to_collect.${widget.target?.stopId ?? ''}';

  /// The recorded voice note (live: saved with the entry).
  String? _voicePath;

  final TextEditingController _noteController = TextEditingController();
  final List<XFile> _photos = [];

  /// None until the driver picks: a saved entry cannot be changed.
  _NothingReason? _reason;
  bool _saving = false;

  static const _reasonCodes = {
    _NothingReason.closed: 'CLOSED',
    _NothingReason.noMaterial: 'NO_MATERIAL',
    _NothingReason.refused: 'REFUSED',
    _NothingReason.notReachable: 'NOT_REACHABLE',
    _NothingReason.vehicleFull: 'VEHICLE_FULL',
    _NothingReason.other: 'OTHER',
  };

  /// Saves the stop as 0 kg with its reason.
  Future<void> _saveLive(DriverStopTarget target) async {
    setState(() => _saving = true);
    final saved = await recordDriverStop(
      context,
      target: target,
      outcome: StopOutcome.zeroKg,
      zeroKgReason: _reasonCodes[_reason],
      photoPaths: [for (final photo in _photos) photo.path],
      note: _noteController.text,
      voicePath: _voicePath,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved) Navigator.of(context).pop();
  }

  bool _restoredPhoto = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_restoredPhoto) return;
    _restoredPhoto = true;
    unawaited(_restorePhoto());
  }

  Future<void> _restorePhoto() async {
    final recover = DriverPhotoCaptureScope.of(context).recover;
    if (recover == null) return;
    final photo = await recover(_recoveryId);
    if (photo != null && mounted && _photos.length < _maximumPhotos) {
      setState(() => _photos.add(photo));
    }
  }

  Future<void> _capturePhoto() async {
    if (_photos.length >= _maximumPhotos) return;
    // Else the keyboard opens again on the way back from the camera.
    FocusManager.instance.primaryFocus?.unfocus();
    final l10n = DriverLocalizations.of(context);
    final photo = await DriverPhotoCaptureScope.of(
      context,
    ).capture(context, recoveryId: _recoveryId, title: l10n.capturePhoto);
    if (photo != null && mounted && _photos.length < _maximumPhotos) {
      setState(() => _photos.add(photo));
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  String _reasonLabel(DriverLocalizations l10n, _NothingReason reason) {
    return switch (reason) {
      _NothingReason.closed => l10n.reasonClosed,
      _NothingReason.noMaterial => l10n.noMaterialToday,
      _NothingReason.refused => l10n.reasonRefused,
      _NothingReason.notReachable => l10n.reasonNotReachable,
      _NothingReason.vehicleFull => l10n.reasonVehicleFull,
      _NothingReason.other => l10n.otherIssue,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: DriverColors.background,
        // The save button stays in reach however long the form is.
        bottomNavigationBar: DriverLayout.centered(
          SafeArea(
            minimum: const EdgeInsets.fromLTRB(20, 8, 20, 10),
            child: DriverPrimaryButton(
              label: l10n.saveAsZeroKg,
              radius: 12,
              onPressed: _saving || _reason == null
                  ? null
                  : widget.target != null
                  ? () => _saveLive(widget.target!)
                  : () => Navigator.of(context).pop(),
            ),
          ),
        ),
        body: Padding(
          // Scrolled content stays below the status bar.
          padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final pageWidth = DriverLayout.pageWidth(constraints.maxWidth);
              return Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: pageWidth,
                  height: constraints.maxHeight,
                  child: CustomScrollView(
                    key: const Key('driver-nothing-collect-scroll'),
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(20, 18, 20, 16),
                        sliver: SliverList.list(
                          children: [
                            DriverStopsPageHeader(
                              title: l10n.nothingToCollect,
                              gap: 16,
                              backAsset: 'assets/icons/driver_labour/back.svg',
                              onBack: () => Navigator.of(context).pop(),
                            ),
                            const SizedBox(height: 24),
                            _ZeroKgStopCard(
                              title: widget.target == null
                                  ? null
                                  : '${widget.target!.sourceName} · '
                                        '${l10n.stopPosition(widget.target!.stopOrder, widget.target!.totalStops)}',
                            ),
                            const SizedBox(height: 20),
                            _RequiredLabel(
                              key: const Key('driver-zero-reason-label'),
                              label: l10n.whyNothingCollected,
                            ),
                            const SizedBox(height: 8),
                            for (
                              var index = 0;
                              index < _NothingReason.values.length;
                              index += 2
                            ) ...[
                              if (index > 0) const SizedBox(height: 8),
                              Row(
                                children: [
                                  for (final (column, reason)
                                      in _NothingReason.values
                                          .skip(index)
                                          .take(2)
                                          .indexed) ...[
                                    if (column > 0) const SizedBox(width: 8),
                                    Expanded(
                                      child: _ReasonOption(
                                        key: ValueKey(
                                          'driver-zero-reason-${reason.name}',
                                        ),
                                        label: _reasonLabel(l10n, reason),
                                        selected: _reason == reason,
                                        onTap: () =>
                                            setState(() => _reason = reason),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                            const SizedBox(height: 20),
                            Text(
                              l10n.photoOptional,
                              style: DriverTextStyles.medium14.copyWith(
                                color: DriverColors.neutral950,
                              ),
                            ),
                            const SizedBox(height: 8),
                            AppPhotoCapture(
                              captureKey: const Key(
                                'driver-zero-capture-photo',
                              ),
                              label: l10n.capturePhoto,
                              onCapture: _photos.length < _maximumPhotos
                                  ? _capturePhoto
                                  : null,
                              photos: [
                                for (
                                  var index = 0;
                                  index < _photos.length;
                                  index++
                                )
                                  AppCapturedPhoto(
                                    removeKey: const Key('driver-remove-photo'),
                                    image: FileImage(File(_photos[index].path)),
                                    onTap: () => DriverPhotoPreviewDialog.show(
                                      context,
                                      _photos[index].path,
                                    ),
                                    onRemove: () =>
                                        setState(() => _photos.removeAt(index)),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            // "Other" needs a note; any other reason may go without.
                            if (_reason == _NothingReason.other)
                              ModuleFieldLabel(l10n.cpNote, required: true)
                            else
                              ModuleFieldLabel(l10n.noteForSupervisorOptional),
                            const SizedBox(height: 8),
                            _NoteField(
                              controller: _noteController,
                              hint: l10n.typeANote,
                              limit: l10n.max150Characters,
                            ),
                            const SizedBox(height: 8),
                            DriverVoiceNoteRecorder(
                              onRecordingChanged: (path) => _voicePath = path,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ZeroKgStopCard extends StatelessWidget {
  const _ZeroKgStopCard({this.title});

  /// "Source · Stop n of m"; null shows the design sample.
  final String? title;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    return ModuleStatusStrip(
      // Saved as 0 kg: slate, as 0 kg stops everywhere.
      color: DriverColors.neutral800,
      radius: 12,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: DriverColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: DriverColors.cool300,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SvgPicture.asset(
                '$_assets/nothing_scale.svg',
                package: _package,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title ?? l10n.abcStopSixOfSeven,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: DriverTextStyles.semibold16.copyWith(
                      color: DriverColors.neutral950,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.savedAsZeroKgMessage,
                    style: DriverTextStyles.medium12.copyWith(
                      color: DriverColors.neutral700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequiredLabel extends StatelessWidget {
  const _RequiredLabel({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(text: '$label '),
        const TextSpan(
          text: '*',
          style: TextStyle(color: DriverColors.red600),
        ),
      ],
    ),
    style: DriverTextStyles.medium14.copyWith(color: DriverColors.neutral950),
  );
}

class _ReasonOption extends StatelessWidget {
  const _ReasonOption({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? DriverColors.primary50 : DriverColors.surface,
    shape: RoundedRectangleBorder(
      side: BorderSide(
        color: selected ? DriverColors.primary500 : DriverColors.cool400,
      ),
      borderRadius: BorderRadius.circular(12),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              SvgPicture.asset(
                selected ? '$_assets/radio_selected.svg' : '$_assets/radio.svg',
                package: _package,
                width: 20,
                height: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style:
                      (selected
                              ? DriverTextStyles.semibold14
                              : DriverTextStyles.medium14)
                          .copyWith(color: DriverColors.neutral950),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _NoteField extends StatelessWidget {
  const _NoteField({
    required this.controller,
    required this.hint,
    required this.limit,
  });
  final TextEditingController controller;
  final String hint;
  final String limit;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 96,
    child: Stack(
      children: [
        TextField(
          key: const Key('driver-zero-note'),
          controller: controller,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          textCapitalization: TextCapitalization.sentences,
          expands: true,
          maxLines: null,
          maxLength: 150,
          maxLengthEnforcement: MaxLengthEnforcement.enforced,
          textAlignVertical: TextAlignVertical.top,
          style: DriverTextStyles.regular14.copyWith(
            color: DriverColors.neutral950,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: DriverTextStyles.regular14.copyWith(
              color: DriverColors.cool500,
            ),
            counterText: '',
            contentPadding: const EdgeInsets.fromLTRB(16, 16, 16, 30),
            filled: true,
            fillColor: DriverColors.surface,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: DriverColors.cool400),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: DriverColors.primary500),
            ),
          ),
        ),
        Positioned(
          right: 16,
          bottom: 8,
          child: Text(
            limit,
            style: DriverTextStyles.regular12.copyWith(
              color: DriverColors.neutral400,
            ),
          ),
        ),
      ],
    ),
  );
}
