import 'dart:io';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/driver/data/driver_live_data.dart';
import 'package:pickup_supervisor/features/driver/model/driver_pickup_stop.dart';
import 'package:flutter/services.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/core/widgets/module_detail_page.dart';
import 'package:pickup_supervisor/features/driver/view/driver_collection_correction_screen.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_dashboard_widgets.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

const _package = 'pickup_supervisor';
const _stopImages = 'assets/images/driver/stops_v2';

class DriverCollectedStopDetailScreen extends StatelessWidget {
  const DriverCollectedStopDetailScreen({super.key, this.stopId});

  /// The live stop; null shows the design preview.
  final String? stopId;

  @override
  Widget build(BuildContext context) {
    final id = stopId;
    return DriverLocalizationScope(
      child: id == null
          ? const _CollectedStopDetailView()
          : OutboundLiveBuilder<_LiveRecord?>(
              load: (session) => _LiveRecord.load(session, id),
              fallback: const _CollectedStopDetailView(),
              builder: (context, data, _) =>
                  _CollectedStopDetailView(live: data),
            ),
    );
  }
}

/// A saved stop, read-only (outbound doc, Driver screens · Collection
/// record): what was saved, when, and its photos.
class _LiveRecord {
  const _LiveRecord(this.stop, this.photos, this.correctionRequested);

  final DriverStopLive stop;

  /// Local file paths or server URLs.
  final List<String> photos;
  final bool correctionRequested;

  static Future<_LiveRecord?> load(
    OutboundLiveSession session,
    String id,
  ) async {
    final row = await session.queries.driverStop(id);
    if (row == null) return null;
    final stop = DriverStopLive.fromRow(row, totalStops: 0);
    final photos = <String>[];
    for (final ref in stop.photoUrls) {
      if (ref.startsWith('http')) {
        photos.add(ref);
        continue;
      }
      final rows = await AppDatabase.instance.query(
        'photos',
        columns: const ['local_path', 'remote_url'],
        where: 'id = ?',
        whereArgs: [ref],
      );
      final path = rows.isEmpty
          ? null
          : (rows.single['local_path'] ?? rows.single['remote_url']) as String?;
      if (path != null) photos.add(path);
    }
    return _LiveRecord(
      stop,
      photos,
      await session.queries.correctionRequested(id),
    );
  }
}

class _CollectedStopDetailView extends StatelessWidget {
  const _CollectedStopDetailView({this.live});

  final _LiveRecord? live;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    final live = this.live;
    final stop = live?.stop;
    final requested = live?.correctionRequested ?? false;
    final title = stop != null
        ? l10n.stopCardTitle(
            stop.sourceName,
            stop.pickupType == DriverPickupType.sorted
                ? l10n.sortedMaterial
                : l10n.mixedMaterial,
          )
        : l10n.stopCardTitle(l10n.hotelRajdhani, l10n.sortedMaterial);
    // What was saved, material by material.
    final lines = stop == null
        ? [
            (l10n.petBottles, l10n.petBottlesWeight),
            (l10n.cardboard, l10n.cardboardWeight),
          ]
        : [
            for (final line in stop.entryLines.whereType<Map>())
              (
                '${line['item_name'] ?? ''}',
                '${formatKg((line['quantity'] as num?)?.toDouble() ?? 0)} '
                    '${line['unit'] == 'KG' ? 'kg' : 'pcs'}',
              ),
          ];
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: ModuleDetailPage(
        scrollKey: const Key('driver-collected-stop-detail'),
        title: stop != null
            ? l10n.liveStopCollection(stop.stopOrder)
            : l10n.stopTwoCollection,
        subtitle: title,
        actions: [
          DriverPrimaryButton(
            key: const Key('driver-ask-correction'),
            label: requested
                ? l10n.liveCorrectionRequested
                : l10n.askSupervisorToCorrect,
            radius: 12,
            // Only one correction can wait per stop.
            onPressed: requested
                ? null
                : () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          DriverCollectionCorrectionScreen(stopId: stop?.id),
                    ),
                  ),
          ),
        ],
        children: [
          // Collected: green, as its chip; a correction waiting: amber.
          AppDetailStatusBanner(
            key: const Key('driver-collected-status'),
            tone: requested ? AppDetailTone.pending : AppDetailTone.done,
            title: requested
                ? l10n.liveCorrectionRequested
                : l10n.collectedLabel,
            subtitle: stop != null ? _savedAt(context, stop) : l10n.savedAt,
          ),
          AppDetailHero(
            icon: Icons.monitor_weight_outlined,
            label: l10n.whatYouSaved,
            value: stop != null
                ? l10n.liveKg(formatKg(_kg(stop)))
                : l10n.hotelRajdhaniWeight,
          ),
          if (moduleDetailFacts(lines).isNotEmpty)
            DetailSection(
              child: DetailInfoGrid(entries: moduleDetailFacts(lines)),
            ),
          DetailSection(
            title: l10n.photosMaterialScale,
            child: _Photos(photos: live?.photos),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 18,
                color: DriverColors.neutral500,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.savedCollectionReadonlyMessage,
                  style: DriverTextStyles.medium13.copyWith(
                    color: DriverColors.neutral600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _savedAt(BuildContext context, DriverStopLive stop) {
  final at = DateTime.tryParse(stop.recordedAt ?? '');
  if (at == null) return '';
  final ist = at.toUtc().add(const Duration(hours: 5, minutes: 30));
  return DateFormat('d MMM, h:mm a').format(ist);
}

double _kg(DriverStopLive stop) {
  if (stop.totalKg != null) return stop.totalKg!;
  var total = 0.0;
  for (final line in stop.entryLines.whereType<Map>()) {
    if (line['unit'] == 'KG') {
      total += (line['quantity'] as num?)?.toDouble() ?? 0;
    }
  }
  return total;
}

class _Photos extends StatelessWidget {
  const _Photos({this.photos});

  /// Live photos (paths or URLs); null shows the design samples.
  final List<String>? photos;

  @override
  Widget build(BuildContext context) {
    final photos = this.photos;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        if (photos == null) ...const [
          _Photo('assets/images/driver/pickup/pet_photo.png'),
          _Photo('$_stopImages/scale.png'),
        ] else
          for (final photo in photos)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: photo.startsWith('http')
                  ? Image.network(
                      photo,
                      width: 109,
                      height: 70,
                      fit: BoxFit.cover,
                    )
                  : Image.file(
                      File(photo),
                      width: 109,
                      height: 70,
                      fit: BoxFit.cover,
                    ),
            ),
      ],
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo(this.asset);
  final String asset;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: Image.asset(
      asset,
      package: _package,
      width: 109,
      height: 70,
      fit: BoxFit.cover,
    ),
  );
}
