import 'dart:async';
import 'dart:io';

import 'package:pickup_supervisor/core/layout/driver_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:eerl_app/features/outbound/data/outbound_writes.dart';
import 'package:eerl_app/shared/widgets/app_photo_capture.dart';
import 'package:pickup_supervisor/features/driver/data/driver_stop_entry.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/features/driver/service/driver_photo_capture.dart';
import 'package:pickup_supervisor/features/driver/view/driver_pickup_success_screen.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_pickup_form_widgets.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_stops_widgets.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_stop_fix_mixin.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_voice_note_recorder.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

class DriverSortedWasteFormScreen extends StatelessWidget {
  const DriverSortedWasteFormScreen({
    super.key,
    this.locationMatched = true,
    this.target,
  });

  final bool locationMatched;

  /// The live stop; null shows the design preview.
  final DriverStopTarget? target;

  @override
  Widget build(BuildContext context) {
    return DriverLocalizationScope(
      child: _SortedWasteFormView(
        locationMatched: locationMatched,
        target: target,
      ),
    );
  }
}

class _SortedWasteFormView extends StatefulWidget {
  const _SortedWasteFormView({required this.locationMatched, this.target});

  final bool locationMatched;
  final DriverStopTarget? target;

  @override
  State<_SortedWasteFormView> createState() => _SortedWasteFormViewState();
}

class _SortedWasteFormViewState extends State<_SortedWasteFormView>
    with DriverStopFixMixin {
  static const _maximumPhotos = 2;
  late final int _count = widget.target?.items.length ?? 3;
  late final List<List<XFile>> _photos = List.generate(
    _count,
    (_) => <XFile>[],
  );
  late final List<TextEditingController> _collectedControllers = List.generate(
    _count,
    (_) => TextEditingController(),
  );
  bool _saving = false;
  final TextEditingController _noteController = TextEditingController();
  bool _restoredPhotos = false;

  /// The recorded voice note (live: saved with the entry).
  String? _voicePath;

  bool get _canSave =>
      // At least one material and scale photo for the stop; a photo of
      // each item is optional (outbound doc, "Outcomes").
      _photos.any((photos) => photos.isNotEmpty) &&
      // Each amount is required and must be more than 0.
      _collectedControllers.every((controller) => _positive(controller.text));

  static bool _positive(String text) => (double.tryParse(text.trim()) ?? 0) > 0;

  @override
  void initState() {
    super.initState();
    for (final controller in _collectedControllers) {
      controller.addListener(_refreshForm);
    }
    startStopFix(widget.target);
  }

  void _refreshForm() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_restoredPhotos) return;
    _restoredPhotos = true;
    unawaited(_restorePhotos());
  }

  Future<void> _restorePhotos() async {
    final recover = DriverPhotoCaptureScope.of(context).recover;
    if (recover == null) return;
    for (var index = 0; index < _photos.length; index++) {
      final photo = await recover(_recoveryId(index));
      if (photo != null && mounted && _photos[index].length < _maximumPhotos) {
        setState(() {
          _photos[index].add(photo);
          _applyMockCollectedValue(index);
        });
      }
    }
  }

  Future<void> _capturePhoto({
    required int index,
    required String title,
  }) async {
    if (_photos[index].length >= _maximumPhotos) return;
    // Else the keyboard opens again on the way back from the camera.
    FocusManager.instance.primaryFocus?.unfocus();
    final photo = await DriverPhotoCaptureScope.of(
      context,
    ).capture(context, recoveryId: _recoveryId(index), title: title);
    if (photo == null || !mounted) return;
    setState(() {
      if (_photos[index].length < _maximumPhotos) {
        _photos[index].add(photo);
        _applyMockCollectedValue(index);
      }
    });
  }

  void _applyMockCollectedValue(int index) {
    if (widget.target != null) return;
    if (_collectedControllers[index].text.isNotEmpty) return;
    _collectedControllers[index].text = index == 2 ? '25' : '270.00';
  }

  @override
  void dispose() {
    for (final controller in _collectedControllers) {
      controller
        ..removeListener(_refreshForm)
        ..dispose();
    }
    _noteController.dispose();
    super.dispose();
  }

  String _recoveryId(int index) =>
      'driver.pickup.sorted.${widget.target?.stopId ?? ''}.$index';

  /// Saves a Collected Sorted entry: each item of the stop once, in its unit.
  Future<void> _saveLive(DriverStopTarget target) async {
    setState(() => _saving = true);
    final saved = await recordDriverStop(
      context,
      target: target,
      outcome: StopOutcome.collected,
      lines: [
        for (var i = 0; i < target.items.length; i++)
          DriverEntryLineInput(
            itemId: target.items[i]['id']! as String,
            itemName: target.items[i]['name'] as String? ?? '',
            unit: target.items[i]['unit_code'] == 'KG' ? 'KG' : 'PCS',
            quantity: double.parse(_collectedControllers[i].text.trim()),
            photoPaths: [for (final photo in _photos[i]) photo.path],
          ),
      ],
      note: _noteController.text,
      voicePath: _voicePath,
      fix: checkingFix ? null : stopFix,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (!saved) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => DriverPickupSuccessScreen(
          isLastStop: target.isLastOpen,
          tripId: target.tripId,
          stopId: target.stopId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    final target = widget.target;
    final materials = target != null
        ? [
            for (final item in target.items)
              item['unit_code'] == 'KG'
                  ? _SortedMaterialData(
                      name: item['name'] as String? ?? '',
                      unit: l10n.kgUnit,
                      emptyImage: '$driverPickupImageRoot/pet_empty.png',
                      filledImage: 'assets/images/driver/pickup/pet_empty.png',
                      allowDecimal: true,
                    )
                  : _SortedMaterialData(
                      name: item['name'] as String? ?? '',
                      unit: l10n.pcsUnit,
                      emptyImage: '$driverPickupImageRoot/ewaste_empty.png',
                      filledImage:
                          'assets/images/driver/pickup/ewaste_empty.png',
                      allowDecimal: false,
                    ),
          ]
        : [
            _SortedMaterialData(
              name: l10n.petBottles,
              unit: l10n.kgUnit,
              emptyImage: '$driverPickupImageRoot/pet_empty.png',
              filledImage: 'assets/images/driver/pickup/pet_empty.png',
              allowDecimal: true,
            ),
            _SortedMaterialData(
              name: l10n.hdpeRigid,
              unit: l10n.kgUnit,
              emptyImage: '$driverPickupImageRoot/hdpe_empty.png',
              filledImage: 'assets/images/driver/pickup/hdpe_empty.png',
              allowDecimal: true,
            ),
            _SortedMaterialData(
              name: l10n.eWaste,
              unit: l10n.pcsUnit,
              emptyImage: '$driverPickupImageRoot/ewaste_empty.png',
              filledImage: 'assets/images/driver/pickup/ewaste_empty.png',
              allowDecimal: false,
            ),
          ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: DriverColors.background,
        // The save button stays in reach however long the form is.
        bottomNavigationBar: DriverLayout.centered(
          SafeArea(
            minimum: const EdgeInsets.fromLTRB(20, 8, 20, 10),
            child: DriverFormButton(
              label: l10n.savePickup,
              enabled: _canSave && !_saving,
              onPressed: target != null
                  ? () => _saveLive(target)
                  : () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const DriverPickupSuccessScreen(),
                      ),
                    ),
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
                    key: const Key('driver-sorted-form'),
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(20, 18, 20, 16),
                        sliver: SliverList.list(
                          children: [
                            DriverStopsPageHeader(
                              title: l10n.sortedWasteForm,
                              gap: 16,
                              backAsset: 'assets/icons/driver_labour/back.svg',
                              onBack: () => Navigator.of(context).pop(),
                            ),
                            const SizedBox(height: 24),
                            DriverPickupStopSummary(
                              title: target?.sourceName ?? l10n.abcTextileMills,
                              subtitle: target != null
                                  ? l10n.stopPosition(
                                      target.stopOrder,
                                      target.totalStops,
                                    )
                                  : l10n.sortedStopSixOfSeven,
                              locationLabel: fixLabel(
                                l10n,
                                target,
                                preview: widget.locationMatched,
                              ),
                              locationMatched: fixMatched(
                                target,
                                preview: widget.locationMatched,
                              ),
                            ),
                            if (fixMismatch(
                              target,
                              preview: widget.locationMatched,
                            )) ...[
                              const SizedBox(height: 16),
                              DriverLocationMismatchNotice(
                                message: l10n.recordedLaterWarning,
                              ),
                            ],
                            const SizedBox(height: 32),
                            DriverRequiredLabel(
                              label: l10n.captureMaterialScalePhoto,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.atLeastOnePhoto,
                              style: DriverTextStyles.medium12.copyWith(
                                color: DriverColors.neutral500,
                              ),
                            ),
                            const SizedBox(height: 12),
                            for (
                              var index = 0;
                              index < materials.length;
                              index++
                            ) ...[
                              _SortedMaterialCard(
                                data: materials[index],
                                controller: _collectedControllers[index],
                                photos: _photos[index],
                                collectedLabel: l10n.collectedLabel,
                                placeholder: l10n.exampleWeight,
                                captureLabel: l10n.capturePhoto,
                                captureKey: Key('driver-capture-photo-$index'),
                                onCapture: () => _capturePhoto(
                                  index: index,
                                  title:
                                      '${l10n.capturePhoto} - ${materials[index].name}',
                                ),
                                onRemove: (photoIndex) => setState(
                                  () => _photos[index].removeAt(photoIndex),
                                ),
                              ),
                              if (index != materials.length - 1)
                                const SizedBox(height: 16),
                            ],
                            const SizedBox(height: 32),
                            Text(
                              l10n.noteForSupervisorOptional,
                              style: DriverTextStyles.medium14.copyWith(
                                color: DriverColors.neutral950,
                              ),
                            ),
                            const SizedBox(height: 8),
                            DriverSupervisorNoteField(
                              controller: _noteController,
                              hint: l10n.typeANote,
                              limitLabel: l10n.max150Characters,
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

class _SortedMaterialData {
  const _SortedMaterialData({
    required this.name,
    required this.unit,
    required this.emptyImage,
    required this.filledImage,
    required this.allowDecimal,
  });

  final String name;
  final String unit;
  final String emptyImage;
  final String filledImage;
  final bool allowDecimal;
}

class _SortedMaterialCard extends StatelessWidget {
  const _SortedMaterialCard({
    required this.data,
    required this.controller,
    required this.photos,
    required this.collectedLabel,
    required this.placeholder,
    required this.captureLabel,
    required this.captureKey,
    required this.onCapture,
    required this.onRemove,
  });

  final _SortedMaterialData data;
  final TextEditingController controller;
  final List<XFile> photos;
  final String collectedLabel;
  final String placeholder;
  final String captureLabel;
  final Key captureKey;
  final VoidCallback onCapture;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final isFilled = photos.isNotEmpty;
    final canCapture = photos.length < _SortedWasteFormViewState._maximumPhotos;
    return Container(
      decoration: BoxDecoration(
        color: DriverColors.surface,
        border: Border.all(color: DriverColors.cool400),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: DriverColors.cool200,
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.asset(
                    isFilled ? data.filledImage : data.emptyImage,
                    package: driverAssetPackage,
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    '${data.name}  •  ${data.unit}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: DriverTextStyles.semibold14.copyWith(
                      color: DriverColors.cool950,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DriverRequiredLabel(label: collectedLabel),
                const SizedBox(height: 8),
                DriverEditableValueField(
                  controller: controller,
                  prefix: data.unit,
                  placeholder: placeholder,
                  allowDecimal: data.allowDecimal,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 1,
                  child: SvgPicture.asset(
                    '$driverPickupIconRoot/sorted_divider.svg',
                    package: driverAssetPackage,
                    fit: BoxFit.fill,
                  ),
                ),
                const SizedBox(height: 16),
                AppPhotoCapture(
                  captureKey: captureKey,
                  label: captureLabel,
                  onCapture: canCapture ? onCapture : null,
                  photos: [
                    for (var index = 0; index < photos.length; index++)
                      AppCapturedPhoto(
                        key: ValueKey(photos[index].path),
                        removeKey: const Key('driver-remove-photo'),
                        image: FileImage(File(photos[index].path)),
                        onTap: () => DriverPhotoPreviewDialog.show(
                          context,
                          photos[index].path,
                        ),
                        onRemove: () => onRemove(index),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
