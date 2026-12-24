import 'package:eerl_app/core/constants/shared_icons.dart';
import 'dart:ui' as ui;

import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/features/route_detail/model/route_detail_models.dart';
import 'package:pickup_supervisor/features/route_detail/widgets/route_detail_assets.dart';
import 'package:pickup_supervisor/features/route_detail/widgets/route_detail_header_widgets.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

/// Figma draws the map on a 311 x 380 canvas; x positions scale with width.
const _canvasWidth = 311.0;
const _canvasHeight = 380.0;

/// Map card: static map, legend, next-stop line and hint.
class RouteDetailMapCard extends StatelessWidget {
  const RouteDetailMapCard({
    super.key,
    this.points = const [],
    this.map,
    required this.warehouseName,
    required this.nextNumber,
    required this.nextName,
    required this.nextTime,
    required this.nextDistance,
  });

  /// The design preview's pins on the static canvas.
  final List<MapStopPoint> points;

  /// The live trip's real map ([RouteDetailTripMap]); replaces the canvas.
  final Widget? map;
  final String warehouseName;
  final int nextNumber;
  final String nextName;
  final String nextTime;
  final String nextDistance;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: DriverColors.neutral50,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 12,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          map ?? _MapCanvas(points: points, warehouseName: warehouseName),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              _LegendItem.dot(DriverColors.primary500, l10n.rdLegendCollected),
              _LegendItem.dot(DriverColors.slate600, l10n.rdLegendZeroKg),
              _LegendItem.dot(DriverColors.purple600, l10n.rdLegendCancelled),
              _LegendItem(RouteDetailAssets.legendNext, l10n.rdLegendNextStop),
              _LegendItem.dot(DriverColors.yellow600, l10n.rdLegendPending),
              _LegendItem.dot(DriverColors.red600, l10n.rdStatusMissed),
              _LegendItem.dot(_pausedDot, l10n.rdLegendPaused),
              _LegendItem.dot(DriverColors.ink900, l10n.rdLegendWarehouse),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            l10n.rdMapNext(nextNumber, nextName, nextTime, nextDistance),
            style: DriverTextStyles.semibold14.copyWith(
              color: DriverColors.ink900,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.rdMapHint,
            style: DriverTextStyles.regular12.copyWith(
              color: DriverColors.slate600,
            ),
          ),
        ],
      ),
    );
  }
}

/// The paused stop's grey on the map and in its legend.
const _pausedDot = Color(0xFFB8C0C8);

class _LegendItem extends StatelessWidget {
  const _LegendItem(this.icon, this.label) : color = null;

  /// The shared round dot in [color].
  const _LegendItem.dot(Color this.color, this.label) : icon = SharedIcons.dot;

  final String icon;
  final Color? color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        routeDetailIcon(icon, 10, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: DriverTextStyles.medium12.copyWith(
            color: DriverColors.slate600,
          ),
        ),
      ],
    );
  }
}

class _MapCanvas extends StatelessWidget {
  const _MapCanvas({required this.points, required this.warehouseName});

  final List<MapStopPoint> points;
  final String warehouseName;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final sx = constraints.maxWidth / _canvasWidth;

          /// Places [asset] in its element box, expanded by the Figma insets
          /// ([top], [right], [bottom], [left] as fractions of the box).
          Widget layer(
            String asset,
            double left,
            double top,
            double width,
            double height, {
            double insetTop = 0,
            double insetRight = 0,
            double insetBottom = 0,
            double insetLeft = 0,
          }) {
            final l = left * sx + insetLeft * width * sx;
            final t = top + insetTop * height;
            final w = width * sx * (1 - insetLeft - insetRight);
            final h = height * (1 - insetTop - insetBottom);
            return Positioned(
              left: l,
              top: t,
              width: w,
              height: h,
              child: SvgPicture.asset(
                asset,
                package: RouteDetailAssets.package,
                fit: BoxFit.fill,
              ),
            );
          }

          return Container(
            height: _canvasHeight,
            color: DriverColors.mapBackground,
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                layer(
                  RouteDetailAssets.river,
                  0,
                  290,
                  311,
                  18.66,
                  insetTop: -.3568,
                  insetRight: -.0173,
                  insetBottom: -.4286,
                  insetLeft: -.009,
                ),
                layer(
                  RouteDetailAssets.roadH1,
                  0,
                  120,
                  311,
                  20,
                  insetTop: -.1746,
                  insetBottom: -.1746,
                ),
                layer(
                  RouteDetailAssets.roadV1,
                  150,
                  0,
                  20,
                  380,
                  insetRight: -.1748,
                  insetLeft: -.1748,
                ),
                layer(
                  RouteDetailAssets.roadH2,
                  0,
                  210,
                  311,
                  40,
                  insetTop: -.0868,
                  insetRight: -.0014,
                  insetBottom: -.0868,
                  insetLeft: -.0014,
                ),
                layer(
                  RouteDetailAssets.roadDiag,
                  40,
                  0,
                  80,
                  380,
                  insetTop: -.0019,
                  insetRight: -.0428,
                  insetBottom: -.0019,
                  insetLeft: -.0428,
                ),
                layer(
                  RouteDetailAssets.routeDone,
                  55,
                  146,
                  220,
                  204,
                  insetTop: -.0047,
                  insetBottom: -.0098,
                  insetLeft: -.0091,
                ),
                layer(
                  RouteDetailAssets.routeToGo,
                  222,
                  52,
                  53,
                  298,
                  insetTop: -.0127,
                  insetRight: -.0412,
                  insetLeft: -.0414,
                ),
                for (final point in points) _stop(point, sx),
                Positioned(
                  left: 260 * sx,
                  top: 335,
                  child: Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: DriverColors.ink900,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'W',
                      style: DriverTextStyles.bold12.copyWith(
                        color: DriverColors.neutral50,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 114 * sx,
                  top: 320,
                  child: Text(
                    warehouseName,
                    style: DriverTextStyles.semibold12.copyWith(
                      fontSize: 11,
                      color: DriverColors.ink900,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _stop(MapStopPoint point, double sx) {
    final next = point.status == StopStatus.nextStop;
    final size = next ? 30.0 : 24.0;
    return Positioned(
      key: Key('route-detail-map-stop-${point.number}'),
      left: point.left * sx,
      top: point.top,
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SvgPicture.asset(
            _stopAsset(point.status),
            package: RouteDetailAssets.package,
            width: size,
            height: size,
          ),
          Text(
            '${point.number}',
            style: DriverTextStyles.bold12.copyWith(
              color: next ? DriverColors.blue600 : DriverColors.neutral50,
            ),
          ),
        ],
      ),
    );
  }
}

String _stopAsset(StopStatus status) => switch (status) {
  StopStatus.collected => RouteDetailAssets.stopCollected,
  StopStatus.zeroKg => RouteDetailAssets.stopZero,
  StopStatus.cancelledBySource => RouteDetailAssets.stopCancelled,
  StopStatus.nextStop => RouteDetailAssets.stopNext,
  StopStatus.pending => RouteDetailAssets.stopPending,
  StopStatus.missed => RouteDetailAssets.stopMissed,
  StopStatus.inactive => RouteDetailAssets.stopPaused,
};

/// One stop pin on the live trip map: the pickup point's pin
/// (`trip_stops.lat` / `lng`), numbered by `stop_order`.
class TripMapPin {
  const TripMapPin({
    required this.number,
    required this.lat,
    required this.lng,
    required this.status,
    required this.onTap,
  });

  final int number;
  final double lat;
  final double lng;
  final StopStatus status;

  /// Opens the same stop screen as the list.
  final VoidCallback onTap;

  /// Recorded at the stop: the solid line runs through it.
  bool get recorded =>
      status == StopStatus.collected ||
      status == StopStatus.zeroKg ||
      status == StopStatus.cancelledBySource;

  LatLng get position => LatLng(lat, lng);
}

/// The live trip on Google Maps (outbound doc, "The trip map"): a numbered
/// pin per stop in visiting order, coloured as the list shows it, the
/// warehouse pin (`warehouses.lat` / `lng`), and straight lines between them
/// (not roads): solid from the warehouse through the stops already recorded,
/// dashed from there through the rest and back to the warehouse. Tapping a
/// pin opens the stop.
///
/// Needs the Google Maps API key: `MAPS_API_KEY` in `android/local.properties`
/// (Android) and in `ios/Flutter/Secrets.xcconfig` (iOS).
class RouteDetailTripMap extends StatefulWidget {
  const RouteDetailTripMap({
    super.key,
    required this.pins,
    required this.warehouseName,
    this.warehouseLat,
    this.warehouseLng,
    this.height = 380,
  });

  /// Wraps the map; widget tests swap the platform map for a stand-in that
  /// keeps the [GoogleMap] (its markers and lines) to look at.
  @visibleForTesting
  static Widget Function(GoogleMap map) mapBuilder = _platformMap;

  static Widget _platformMap(GoogleMap map) => map;

  final List<TripMapPin> pins;
  final String warehouseName;
  final double? warehouseLat;
  final double? warehouseLng;
  final double height;

  @override
  State<RouteDetailTripMap> createState() => _RouteDetailTripMapState();
}

class _RouteDetailTripMapState extends State<RouteDetailTripMap> {
  static const _warehouseId = 'warehouse';

  /// Pin bitmaps by [_iconKey]; the default Google pin until they are drawn.
  Map<String, BitmapDescriptor> _icons = const {};
  double? _iconRatio;
  String _iconSignature = '';

  /// Satellite imagery (with road and place names) instead of the street map.
  bool _satellite = false;

  LatLng? get _warehouse =>
      widget.warehouseLat == null || widget.warehouseLng == null
      ? null
      : LatLng(widget.warehouseLat!, widget.warehouseLng!);

  List<LatLng> get _all => [
    ?_warehouse,
    for (final pin in widget.pins) pin.position,
  ];

  static String _iconKey(TripMapPin pin) => '${pin.number}-${pin.status.name}';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadIcons();
  }

  @override
  void didUpdateWidget(RouteDetailTripMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    _loadIcons();
  }

  /// Draws the pins once per screen density and set of stops.
  Future<void> _loadIcons() async {
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final signature = [
      widget.warehouseName,
      for (final pin in widget.pins) _iconKey(pin),
    ].join('|');
    if (ratio == _iconRatio && signature == _iconSignature) return;
    _iconRatio = ratio;
    _iconSignature = signature;
    final icons = <String, BitmapDescriptor>{};
    try {
      for (final pin in widget.pins) {
        icons[_iconKey(pin)] = await _TripMapIcons.stop(pin, ratio);
      }
      icons[_warehouseId] = await _TripMapIcons.warehouse(
        widget.warehouseName,
        ratio,
      );
    } catch (_) {
      // The default pins stay: the map still works.
      return;
    }
    if (!mounted || signature != _iconSignature) return;
    setState(() => _icons = icons);
  }

  /// Fits every pin on screen once the map is laid out.
  Future<void> _fit(GoogleMapController controller) async {
    final all = _all;
    if (all.length < 2) return;
    final lats = all.map((p) => p.latitude);
    final lngs = all.map((p) => p.longitude);
    final bounds = LatLngBounds(
      southwest: LatLng(lats.reduce(_min), lngs.reduce(_min)),
      northeast: LatLng(lats.reduce(_max), lngs.reduce(_max)),
    );
    // Android refuses bounds before the map has its size.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    try {
      await controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 56));
    } catch (_) {
      // The starting camera already shows the trip's middle.
    }
  }

  static double _min(double a, double b) => a < b ? a : b;
  static double _max(double a, double b) => a > b ? a : b;

  @override
  Widget build(BuildContext context) {
    final warehouse = _warehouse;
    final pins = widget.pins;
    final stops = [for (final pin in pins) pin.position];
    // The solid part: the warehouse and the leading recorded stops.
    final done = pins.takeWhile((pin) => pin.recorded).length;
    final solid = [?warehouse, ...stops.take(done)];
    final dashed = [
      if (solid.isNotEmpty) solid.last,
      ...stops.skip(done),
      ?warehouse,
    ];
    final all = _all;
    final centre = LatLng(
      all.map((p) => p.latitude).reduce((a, b) => a + b) / all.length,
      all.map((p) => p.longitude).reduce((a, b) => a + b) / all.length,
    );
    final map = GoogleMap(
      initialCameraPosition: CameraPosition(
        target: centre,
        zoom: all.length < 2 ? 15 : 13,
      ),
      onMapCreated: _fit,
      // Pan and zoom the map inside the scrolling page.
      gestureRecognizers: {
        Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new),
      },
      mapType: _satellite ? MapType.hybrid : MapType.normal,
      mapToolbarEnabled: false,
      myLocationButtonEnabled: false,
      compassEnabled: false,
      rotateGesturesEnabled: false,
      tiltGesturesEnabled: false,
      polylines: {
        if (solid.length > 1)
          Polyline(
            polylineId: const PolylineId('done'),
            points: solid,
            width: 5,
            color: DriverColors.primary500,
          ),
        if (dashed.length > 1)
          Polyline(
            polylineId: const PolylineId('to-go'),
            points: dashed,
            width: 4,
            color: _satellite ? Colors.white : DriverColors.slate600,
            patterns: [PatternItem.dash(20), PatternItem.gap(12)],
          ),
      },
      markers: {
        if (warehouse != null)
          Marker(
            markerId: const MarkerId(_warehouseId),
            position: warehouse,
            icon: _icons[_warehouseId] ?? BitmapDescriptor.defaultMarker,
            // The "W" box sits on the point; the name hangs below it.
            anchor: _icons[_warehouseId] == null
                ? const Offset(.5, 1)
                : _TripMapIcons.warehouseAnchor,
            consumeTapEvents: true,
            zIndexInt: 1,
          ),
        for (final pin in pins)
          Marker(
            markerId: MarkerId('stop-${pin.number}'),
            position: pin.position,
            icon: _icons[_iconKey(pin)] ?? BitmapDescriptor.defaultMarker,
            anchor: _icons[_iconKey(pin)] == null
                ? const Offset(.5, 1)
                : const Offset(.5, .5),
            consumeTapEvents: true,
            // The next stop on top.
            zIndexInt: pin.status == StopStatus.nextStop ? 3 : 2,
            onTap: pin.onTap,
          ),
      },
    );
    return ClipRRect(
      key: const Key('route-detail-live-map'),
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: widget.height,
        child: Stack(
          children: [
            Positioned.fill(child: RouteDetailTripMap.mapBuilder(map)),
            Positioned(
              left: 8,
              top: 8,
              child: _MapTypeToggle(
                satellite: _satellite,
                onChanged: (value) => setState(() => _satellite = value),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Map | Satellite" switch over the trip map's corner.
class _MapTypeToggle extends StatelessWidget {
  const _MapTypeToggle({required this.satellite, required this.onChanged});

  final bool satellite;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget option(String label, bool value, Key key) {
      final selected = satellite == value;
      return GestureDetector(
        key: key,
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(value),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? DriverColors.primary500 : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : DriverColors.slate600,
            ),
          ),
        ),
      );
    }

    return Material(
      color: Colors.white,
      elevation: 2,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            option('Map', false, const Key('trip-map-type-map')),
            option('Satellite', true, const Key('trip-map-type-satellite')),
          ],
        ),
      ),
    );
  }
}

/// The trip map's pins, drawn as bitmaps in the list's colours (the same as
/// the route_detail stop icons).
class _TripMapIcons {
  const _TripMapIcons._();

  static const _boxSize = 30.0;
  static const _labelGap = 4.0;
  static const _labelHeight = 20.0;
  static const _warehouseWidth = 160.0;

  /// The "W" box's centre within the warehouse bitmap.
  static const warehouseAnchor = Offset(
    .5,
    (_boxSize / 2) / (_boxSize + _labelGap + _labelHeight),
  );

  static Color _fill(StopStatus status) => switch (status) {
    StopStatus.collected => const Color(0xFF39AE51),
    StopStatus.zeroKg => const Color(0xFF5B6470),
    StopStatus.cancelledBySource => const Color(0xFF7A3FD1),
    StopStatus.nextStop => Colors.white,
    StopStatus.pending => AppStatusColors.pending,
    StopStatus.missed => DriverColors.red600,
    StopStatus.inactive => const Color(0xFFB8C0C8),
  };

  static Future<BitmapDescriptor> stop(TripMapPin pin, double ratio) {
    final next = pin.status == StopStatus.nextStop;
    final size = next ? 34.0 : 28.0;
    return _draw(Size(size, size), ratio, (canvas) {
      final centre = Offset(size / 2, size / 2);
      final ring = next ? 3.0 : 2.0;
      canvas.drawCircle(
        centre,
        size / 2,
        Paint()..color = next ? DriverColors.blue600 : Colors.white,
      );
      canvas.drawCircle(
        centre,
        size / 2 - ring,
        Paint()..color = _fill(pin.status),
      );
      _text(
        canvas,
        '${pin.number}',
        DriverTextStyles.bold12.copyWith(
          fontSize: next ? 14 : 12,
          color: next ? DriverColors.blue600 : Colors.white,
        ),
        Rect.fromLTWH(0, 0, size, size),
      );
    });
  }

  static Future<BitmapDescriptor> warehouse(String name, double ratio) {
    const height = _boxSize + _labelGap + _labelHeight;
    return _draw(const Size(_warehouseWidth, height), ratio, (canvas) {
      const left = (_warehouseWidth - _boxSize) / 2;
      final box = RRect.fromRectAndRadius(
        const Rect.fromLTWH(left, 0, _boxSize, _boxSize),
        const Radius.circular(8),
      );
      canvas.drawRRect(box.inflate(1.5), Paint()..color = Colors.white);
      canvas.drawRRect(box, Paint()..color = DriverColors.ink900);
      _text(
        canvas,
        'W',
        DriverTextStyles.bold12.copyWith(color: Colors.white),
        box.outerRect,
      );
      if (name.trim().isEmpty) return;
      final label = TextPainter(
        text: TextSpan(
          text: name,
          style: DriverTextStyles.semibold12.copyWith(
            fontSize: 11,
            color: DriverColors.ink900,
          ),
        ),
        maxLines: 1,
        ellipsis: '…',
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: _warehouseWidth - 12);
      final width = label.width + 12;
      final chip = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          (_warehouseWidth - width) / 2,
          _boxSize + _labelGap,
          width,
          _labelHeight,
        ),
        const Radius.circular(6),
      );
      canvas.drawRRect(chip, Paint()..color = const Color(0xE6FFFFFF));
      label.paint(
        canvas,
        Offset(chip.left + 6, chip.top + (_labelHeight - label.height) / 2),
      );
    });
  }

  static void _text(Canvas canvas, String text, TextStyle style, Rect box) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      box.center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  /// Paints at the screen's density and hands Google Maps the PNG, shown at
  /// [size] logical pixels.
  static Future<BitmapDescriptor> _draw(
    Size size,
    double ratio,
    void Function(Canvas canvas) paint,
  ) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(ratio);
    paint(canvas);
    final picture = recorder.endRecording();
    final image = await picture.toImage(
      (size.width * ratio).ceil(),
      (size.height * ratio).ceil(),
    );
    picture.dispose();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return BitmapDescriptor.bytes(
      bytes!.buffer.asUint8List(),
      imagePixelRatio: ratio,
    );
  }
}
