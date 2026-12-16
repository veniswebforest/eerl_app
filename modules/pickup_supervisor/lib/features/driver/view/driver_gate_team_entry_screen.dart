import 'dart:async';
import 'dart:math' as math;

import 'package:pickup_supervisor/core/layout/driver_layout.dart';
import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/widgets/module_status_accent.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pickup_supervisor/core/widgets/module_text_fields.dart';
import 'package:pickup_supervisor/core/forms/module_input_rules.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/features/driver/service/driver_photo_capture.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_dashboard_widgets.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_pickup_form_widgets.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_stops_widgets.dart';
import 'package:eerl_app/features/outbound/data/outbound_writes.dart'
    show StopOutcome;
import 'package:pickup_supervisor/features/driver/data/driver_stop_entry.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_voice_note_recorder.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

const _package = 'pickup_supervisor';
const _assets = 'assets/icons/driver/location_flow';

class DriverGateTeamEntryScreen extends StatelessWidget {
  const DriverGateTeamEntryScreen({super.key, this.target});

  /// The live stop; null shows the design preview.
  final DriverStopTarget? target;

  @override
  Widget build(BuildContext context) {
    return DriverLocalizationScope(child: _GateTeamEntryView(target: target));
  }
}

class _GateTeamEntryView extends StatefulWidget {
  const _GateTeamEntryView({this.target});

  final DriverStopTarget? target;

  @override
  State<_GateTeamEntryView> createState() => _GateTeamEntryViewState();
}

class _GateTeamEntryViewState extends State<_GateTeamEntryView> {
  static const _maximumPhotos = 2;

  /// Per stop, so a photo of another stop is never restored here.
  String get _recoveryId =>
      'driver.pickup.gate_team.${widget.target?.stopId ?? ''}';

  /// The recorded voice note (live: saved with the entry).
  String? _voicePath;
  bool _saving = false;

  /// "Gate team will enter" (outcome `GATE`): the stop waits for the gate;
  /// the weight the driver noted goes as a rough `totalKg`.
  Future<void> _saveLive(DriverStopTarget target) async {
    final text = _weightController.text.trim();
    setState(() => _saving = true);
    final saved = await recordDriverStop(
      context,
      target: target,
      outcome: StopOutcome.gate,
      totalKg: text.isEmpty ? null : double.tryParse(text),
      photoPaths: [for (final photo in _photos) photo.path],
      note: _noteController.text,
      voicePath: _voicePath,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved) Navigator.of(context).pop();
  }

  final TextEditingController _weightController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _weightController.addListener(() => setState(() {}));
  }

  final TextEditingController _noteController = TextEditingController();
  final List<XFile> _photos = [];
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
    final photo = await DriverPhotoCaptureScope.of(context).capture(
      context,
      recoveryId: _recoveryId,
      title: DriverLocalizations.of(context).capturePhoto,
    );
    if (photo != null && mounted && _photos.length < _maximumPhotos) {
      setState(() => _photos.add(photo));
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    final topInset = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: DriverColors.background,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final pageWidth = DriverLayout.pageWidth(constraints.maxWidth);
            return Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: pageWidth,
                height: constraints.maxHeight,
                child: CustomScrollView(
                  key: const Key('driver-gate-team-scroll'),
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        topInset + 18,
                        20,
                        math.max(MediaQuery.paddingOf(context).bottom, 20),
                      ),
                      sliver: SliverList.list(
                        children: [
                          DriverStopsPageHeader(
                            title: l10n.gateTeamWillEnter,
                            gap: 16,
                            backAsset: 'assets/icons/driver_labour/back.svg',
                            onBack: () => Navigator.of(context).pop(),
                          ),
                          const SizedBox(height: 24),
                          _GateStopCard(target: widget.target),
                          const SizedBox(height: 20),
                          Text(
                            l10n.weightYouNotedOptional,
                            style: DriverTextStyles.medium14.copyWith(
                              color: DriverColors.neutral950,
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Optional; a typed weight must be more than 0.
                          ModuleFieldError(
                            errorText: ModuleValidators.positiveDecimal(
                              l10n,
                              _weightController.text,
                            ),
                            child: _WeightField(controller: _weightController),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.gateWeightHelp,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: DriverTextStyles.medium12.copyWith(
                              color: DriverColors.neutral500,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            l10n.photoOptional,
                            style: DriverTextStyles.medium14.copyWith(
                              color: DriverColors.neutral950,
                            ),
                          ),
                          const SizedBox(height: 8),
                          DriverCaptureArea(
                            label: l10n.capturePhoto,
                            icon: '$_assets/camera.svg',
                            iconSize: 22,
                            active: _photos.length < _maximumPhotos,
                            captureKey: const Key('driver-gate-capture-photo'),
                            onTap: _capturePhoto,
                          ),
                          if (_photos.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (
                                  var index = 0;
                                  index < _photos.length;
                                  index++
                                )
                                  DriverPhotoThumbnail(
                                    filePath: _photos[index].path,
                                    removeIcon:
                                        '$driverPickupIconRoot/photo_remove.svg',
                                    onRemove: () =>
                                        setState(() => _photos.removeAt(index)),
                                    onPreview: () =>
                                        DriverPhotoPreviewDialog.show(
                                          context,
                                          _photos[index].path,
                                        ),
                                  ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 20),
                          Text(
                            l10n.noteForSupervisorOptional,
                            style: DriverTextStyles.medium14.copyWith(
                              color: DriverColors.neutral950,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _GateNoteField(controller: _noteController),
                          const SizedBox(height: 8),
                          DriverVoiceNoteRecorder(
                            onRecordingChanged: (path) => _voicePath = path,
                          ),
                          const SizedBox(height: 28),
                          DriverPrimaryButton(
                            key: const Key('driver-mark-gate-team'),
                            label: l10n.markForGateTeam,
                            radius: 12,
                            onPressed: _saving
                                ? null
                                : () {
                                    if (_weightController.text
                                            .trim()
                                            .isNotEmpty &&
                                        ModuleValidators.positiveDecimal(
                                              l10n,
                                              _weightController.text,
                                            ) !=
                                            null) {
                                      return;
                                    }
                                    final target = widget.target;
                                    if (target == null) {
                                      Navigator.of(context).pop();
                                    } else {
                                      _saveLive(target);
                                    }
                                  },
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
    );
  }
}

class _GateStopCard extends StatelessWidget {
  const _GateStopCard({this.target});

  final DriverStopTarget? target;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    return ModuleStatusStrip(
      // At the gate: slate, as on the stop detail.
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
              child: SvgPicture.asset('$_assets/gate.svg', package: _package),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    target == null
                        ? l10n.shreeSaiStopSeven
                        : '${target!.sourceName} · '
                              '${l10n.stopPosition(target!.stopOrder, target!.totalStops)}',
                    key: const Key('driver-gate-stop-title'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DriverTextStyles.semibold16.copyWith(
                      color: DriverColors.neutral950,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.gateTeamEntryMessage,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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

class _WeightField extends StatelessWidget {
  const _WeightField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    return SizedBox(
      height: 50,
      child: TextField(
        key: const Key('driver-gate-weight'),
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textInputAction: TextInputAction.next,
        inputFormatters: [const ModuleDecimalFormatter(3)],
        style: DriverTextStyles.regular14.copyWith(
          color: DriverColors.neutral950,
        ),
        decoration: InputDecoration(
          prefixText: 'KG   ',
          prefixStyle: DriverTextStyles.semibold16.copyWith(
            color: DriverColors.neutral950,
          ),
          hintText: l10n.aboutThreeHundred,
          hintStyle: DriverTextStyles.regular14.copyWith(
            color: DriverColors.cool500,
          ),
          filled: true,
          fillColor: DriverColors.surface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 14,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: DriverColors.cool400),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: DriverColors.primary500),
          ),
        ),
      ),
    );
  }
}

class _GateNoteField extends StatelessWidget {
  const _GateNoteField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    return SizedBox(
      height: 96,
      child: TextField(
        key: const Key('driver-gate-note'),
        controller: controller,
        keyboardType: TextInputType.multiline,
        textInputAction: TextInputAction.newline,
        textCapitalization: TextCapitalization.sentences,
        maxLength: 150,
        maxLines: null,
        expands: true,
        textAlignVertical: TextAlignVertical.top,
        inputFormatters: [LengthLimitingTextInputFormatter(150)],
        style: DriverTextStyles.regular14.copyWith(
          color: DriverColors.neutral950,
        ),
        decoration: InputDecoration(
          hintText: l10n.typeANote,
          hintStyle: DriverTextStyles.regular14.copyWith(
            color: DriverColors.cool500,
          ),
          counterText: '',
          filled: true,
          fillColor: DriverColors.surface,
          contentPadding: const EdgeInsets.all(16),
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
    );
  }
}
