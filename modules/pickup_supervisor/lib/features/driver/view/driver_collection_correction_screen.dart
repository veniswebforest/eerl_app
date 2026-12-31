import 'package:eerl_app/shared/widgets/app_top_notification.dart';
import 'package:pickup_supervisor/core/widgets/module_toast.dart';
import 'dart:math' as math;

import 'package:pickup_supervisor/core/layout/driver_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:eerl_app/core/local_database/mobile_write_validator.dart';
import 'package:eerl_app/features/outbound/data/outbound_writes.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/driver/data/driver_live_data.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_pickup_form_widgets.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/features/driver/view/driver_correction_request_sent_screen.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_stops_widgets.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

const _package = 'pickup_supervisor';

enum _CorrectionType { weight, item, photo, other }

class DriverCollectionCorrectionScreen extends StatelessWidget {
  const DriverCollectionCorrectionScreen({super.key, this.stopId});

  /// The collected stop to correct; null shows the design preview.
  final String? stopId;

  @override
  Widget build(BuildContext context) {
    final id = stopId;
    return DriverLocalizationScope(
      child: id == null
          ? const _CollectionCorrectionView()
          : OutboundLiveBuilder<_LiveCorrection?>(
              load: (session) => _LiveCorrection.load(session, id),
              fallback: const _CollectionCorrectionView(),
              builder: (context, data, session) => data == null
                  ? const _CollectionCorrectionView()
                  : _CollectionCorrectionView(
                      key: ValueKey('driver-correction-${data.stop.id}'),
                      live: data,
                      session: session,
                    ),
            ),
    );
  }
}

/// The saved record a correction starts from (outbound doc, Driver screens
/// · Ask supervisor to correct): its lines or weight, and the supervisor.
class _LiveCorrection {
  const _LiveCorrection(this.stop, this.supervisorName);

  final DriverStopLive stop;
  final String? supervisorName;

  bool get isSorted => stop.materialMode == 'SORTED' && lines.isNotEmpty;

  /// The saved Sorted lines: item_id, item_name, quantity, unit.
  List<Map<String, Object?>> get lines => [
    for (final line in stop.entryLines)
      if (line is Map) Map<String, Object?>.from(line),
  ];

  static Future<_LiveCorrection?> load(
    OutboundLiveSession session,
    String stopId,
  ) async {
    final row = await session.queries.driverStop(stopId);
    if (row == null) return null;
    final supervisor = await session.queries.contactSupervisor();
    return _LiveCorrection(
      DriverStopLive.fromRow(row, totalStops: 0),
      supervisor?['name'] as String?,
    );
  }
}

class _CollectionCorrectionView extends StatefulWidget {
  const _CollectionCorrectionView({super.key, this.live, this.session});

  final _LiveCorrection? live;
  final OutboundLiveSession? session;

  @override
  State<_CollectionCorrectionView> createState() =>
      _CollectionCorrectionViewState();
}

class _CollectionCorrectionViewState extends State<_CollectionCorrectionView> {
  final TextEditingController _noteController = TextEditingController();
  final Set<_CorrectionType> _selected = {_CorrectionType.weight};

  /// Live: what the record should read, one field per saved line (Sorted)
  /// or one weight (Mixed), filled with what was saved.
  final List<TextEditingController> _values = [];
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    final live = widget.live;
    if (live == null) return;
    if (live.isSorted) {
      for (final line in live.lines) {
        _values.add(TextEditingController(text: _figure(line['quantity'])));
      }
    } else {
      _values.add(TextEditingController(text: formatKg(live.stop.recordedKg)));
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    for (final controller in _values) {
      controller.dispose();
    }
    super.dispose();
  }

  static String _figure(Object? value) =>
      value is num ? formatKg(value.toDouble()) : '';

  static String _unit(DriverLocalizations l10n, Object? unit) =>
      unit == null || unit == 'KG' ? 'kg' : l10n.livePcsUnit;

  /// Sends `ENTRY_CORRECTION` (queued) and shows Request sent.
  Future<void> _send(DriverLocalizations l10n) async {
    final live = widget.live!;
    final session = widget.session!;
    final overlay = AppTopNotification.overlayOf(context);
    void say(String text) => ModuleToast.showOn(
      overlay,
      kind: ModuleToastKind.error,
      title: l10n.toastCorrectionNotSent,
      message: text,
    );
    final note = _noteController.text.trim();
    if (_selected.isEmpty || note.isEmpty) {
      say(l10n.liveCorrectionNeedsNote);
      return;
    }
    final entryId = live.stop.entryId;
    if (entryId == null) {
      say(l10n.liveCorrectionNotSaved);
      return;
    }
    final values = [
      for (final controller in _values)
        double.tryParse(controller.text.trim().replaceAll(',', '.')),
    ];
    if (values.any((v) => v == null || v <= 0 || v > 100000)) {
      say(l10n.liveCorrectionBadValue);
      return;
    }
    final changes = <String>[];
    final Map<String, Object?> correction;
    if (live.isSorted) {
      final lines = live.lines;
      correction = {
        'lines': [
          for (var i = 0; i < lines.length; i++)
            {'itemId': lines[i]['item_id'], 'quantity': values[i]},
        ],
      };
      for (var i = 0; i < lines.length; i++) {
        final before = (lines[i]['quantity'] as num?)?.toDouble();
        if (before != values[i]) {
          final unit = _unit(l10n, lines[i]['unit']);
          changes.add(
            '${lines[i]['item_name'] ?? ''} '
            '${_figure(before)} $unit → ${formatKg(values[i]!)} $unit',
          );
        }
      }
    } else {
      correction = {'totalKg': values.single};
      if (live.stop.recordedKg != values.single) {
        changes.add(
          '${formatKg(live.stop.recordedKg)} kg → '
          '${formatKg(values.single!)} kg',
        );
      }
    }
    final types = [
      for (final type in _CorrectionType.values)
        if (_selected.contains(type)) _label(l10n, type),
    ].join(', ');
    setState(() => _sending = true);
    try {
      // Through change(): the outbox starts sending and the screens (the
      // home card's sync status) reload, as every other driver action does.
      await session.change(
        () => session.writes.askRequest(
          OutboundRequestDraft(
            id: session.newId(),
            kind: 'ENTRY_CORRECTION',
            raisedAs: 'DRIVER',
            sendTo: 'SUPERVISOR',
            details: '$types: $note',
            entryId: entryId,
            duePickupId: live.stop.id,
            tripId: live.stop.tripId.isEmpty ? null : live.stop.tripId,
            sourceName: live.stop.sourceName,
            correction: correction,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _sending = false);
      say(
        error is LocalWriteValidationException
            ? error.message
            : l10n.liveCorrectionFailed,
      );
      return;
    }
    if (!mounted) return;
    final summary = [
      live.stop.sourceName,
      types,
      ...changes,
    ].where((part) => part.trim().isNotEmpty).join(' · ');
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => DriverCorrectionRequestSentScreen(
          summary: summary,
          supervisorName: live.supervisorName,
        ),
      ),
    );
  }

  void _toggle(_CorrectionType type) {
    setState(() {
      if (!_selected.remove(type)) _selected.add(type);
    });
  }

  String _label(DriverLocalizations l10n, _CorrectionType type) {
    return switch (type) {
      _CorrectionType.weight => l10n.correctionWeight,
      _CorrectionType.item => l10n.correctionItem,
      _CorrectionType.photo => l10n.correctionPhoto,
      _CorrectionType.other => l10n.correctionOther,
    };
  }

  /// One row per saved line (item name, field with its unit), or the weight.
  List<Widget> _valueRows(DriverLocalizations l10n) {
    final live = widget.live!;
    final rows = <Widget>[];
    final lines = live.isSorted ? live.lines : const <Map<String, Object?>>[];
    for (var i = 0; i < _values.length; i++) {
      final name = live.isSorted
          ? '${lines[i]['item_name'] ?? ''}'
          : l10n.mixedMaterial;
      final unit = live.isSorted ? _unit(l10n, lines[i]['unit']) : 'kg';
      if (i > 0) rows.add(const SizedBox(height: 8));
      rows.add(
        Row(
          children: [
            Expanded(
              child: Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: DriverTextStyles.medium14.copyWith(
                  color: DriverColors.neutral950,
                ),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 140,
              child: DriverEditableValueField(
                key: ValueKey('driver-correction-value-$i'),
                controller: _values[i],
                prefix: unit,
                placeholder: '0',
              ),
            ),
          ],
        ),
      );
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    final mediaPadding = MediaQuery.paddingOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: DriverColors.background,
        body: Padding(
          // Scrolled content stays below the status bar.
          padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final pageWidth = DriverLayout.pageWidth(constraints.maxWidth);
              const topPadding = 18.0;
              final bottomPadding = math.max(mediaPadding.bottom, 10.0);
              return Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: pageWidth,
                  height: constraints.maxHeight,
                  child: SingleChildScrollView(
                    key: const Key('driver-collection-correction-scroll'),
                    padding: EdgeInsets.fromLTRB(
                      20,
                      topPadding,
                      20,
                      bottomPadding,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight:
                            constraints.maxHeight - topPadding - bottomPadding,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DriverStopsPageHeader(
                              title: l10n.askToCorrect,
                              gap: 16,
                              backAsset: 'assets/icons/driver_labour/back.svg',
                              onBack: () => Navigator.of(context).pop(),
                            ),
                            const SizedBox(height: 24),
                            _RequiredLabel(
                              key: const Key('driver-correction-problem-label'),
                              label: widget.live == null
                                  ? l10n.whatIsWrongAtStop
                                  : l10n.liveWhatIsWrongAt(
                                      widget.live!.stop.sourceName,
                                      widget.live!.stop.stopOrder,
                                    ),
                            ),
                            const SizedBox(height: 8),
                            for (
                              var index = 0;
                              index < _CorrectionType.values.length;
                              index++
                            ) ...[
                              _CorrectionOption(
                                key: ValueKey(
                                  'driver-correction-${_CorrectionType.values[index].name}',
                                ),
                                label: _label(
                                  l10n,
                                  _CorrectionType.values[index],
                                ),
                                selected: _selected.contains(
                                  _CorrectionType.values[index],
                                ),
                                onTap: () =>
                                    _toggle(_CorrectionType.values[index]),
                              ),
                              if (index != _CorrectionType.values.length - 1)
                                const SizedBox(height: 8),
                            ],
                            if (widget.live != null) ...[
                              const SizedBox(height: 24),
                              _RequiredLabel(
                                key: const Key(
                                  'driver-correction-values-label',
                                ),
                                label: l10n.liveShouldRead,
                              ),
                              const SizedBox(height: 8),
                              ..._valueRows(l10n),
                            ],
                            const SizedBox(height: 24),
                            _RequiredLabel(
                              key: const Key('driver-correction-note-label'),
                              label: l10n.rightValueAndNote,
                            ),
                            const SizedBox(height: 8),
                            _CorrectionNoteField(
                              controller: _noteController,
                              hint: widget.live == null
                                  ? l10n.correctionNoteExample
                                  : l10n.liveCorrectionNoteHint,
                              limitLabel: l10n.max150Characters,
                            ),
                            const Spacer(),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: FilledButton(
                                key: const Key('driver-send-correction'),
                                onPressed: widget.live == null
                                    ? () => Navigator.of(context).pushReplacement(
                                        MaterialPageRoute<void>(
                                          builder: (_) =>
                                              const DriverCorrectionRequestSentScreen(),
                                        ),
                                      )
                                    : _sending || widget.session == null
                                    ? null
                                    : () => _send(l10n),
                                style: FilledButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  backgroundColor: DriverColors.primary500,
                                  foregroundColor: DriverColors.surface,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  textStyle: DriverTextStyles.bold16,
                                ),
                                child: Text(l10n.sendToSupervisor),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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

class _CorrectionOption extends StatelessWidget {
  const _CorrectionOption({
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
    color: DriverColors.surface,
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
        height: 52,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: selected
                      ? DriverColors.primary500
                      : DriverColors.surface,
                  border: selected
                      ? null
                      : Border.all(color: DriverColors.neutral400),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: selected
                    ? SvgPicture.asset(
                        'assets/icons/stop_detail/check.svg',
                        package: _package,
                      )
                    : null,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DriverTextStyles.regular14.copyWith(
                    color: DriverColors.neutral950,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _CorrectionNoteField extends StatelessWidget {
  const _CorrectionNoteField({
    required this.controller,
    required this.hint,
    required this.limitLabel,
  });
  final TextEditingController controller;
  final String hint;
  final String limitLabel;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 135,
    child: Stack(
      children: [
        TextField(
          key: const Key('driver-correction-note'),
          controller: controller,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          textCapitalization: TextCapitalization.sentences,
          maxLines: null,
          expands: true,
          maxLength: 150,
          maxLengthEnforcement: MaxLengthEnforcement.enforced,
          textAlignVertical: TextAlignVertical.top,
          style: DriverTextStyles.regular14.copyWith(
            color: DriverColors.neutral950,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintMaxLines: 3,
            hintStyle: DriverTextStyles.regular14.copyWith(
              color: DriverColors.cool500,
            ),
            contentPadding: const EdgeInsets.fromLTRB(16, 16, 16, 34),
            counterText: '',
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: DriverColors.cool400),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: DriverColors.primary500),
            ),
            filled: true,
            fillColor: DriverColors.surface,
          ),
        ),
        Positioned(
          right: 16,
          bottom: 8,
          child: Text(
            limitLabel,
            style: DriverTextStyles.regular12.copyWith(
              color: DriverColors.neutral400,
            ),
          ),
        ),
      ],
    ),
  );
}
