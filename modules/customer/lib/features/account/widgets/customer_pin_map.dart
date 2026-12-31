import 'package:customer/core/customer_assets.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

// The map types a test needs to drive the stand-in.
export 'package:google_maps_flutter/google_maps_flutter.dart'
    show CameraPosition, GoogleMap, LatLng;

/// "21.1959° N, 72.7933° E".
String customerCoordinates(double lat, double lng) =>
    '${lat.abs().toStringAsFixed(4)}° ${lat >= 0 ? 'N' : 'S'}, '
    '${lng.abs().toStringAsFixed(4)}° ${lng >= 0 ? 'E' : 'W'}';

/// Moves a [CustomerPinMap] from outside: "Use my current location".
class CustomerPinMapController {
  Future<void> Function(double lat, double lng)? _move;

  /// Puts the pin on [lat], [lng] and brings the map there.
  Future<void> moveTo(double lat, double lng) async => _move?.call(lat, lng);
}

/// The map of the address form: the pin stays in the middle and the map is
/// dragged under it, so the pin ends up on the gate. The coordinates under
/// the pin follow the map.
class CustomerPinMap extends StatefulWidget {
  const CustomerPinMap({
    super.key,
    required this.lat,
    required this.lng,
    required this.onChanged,
    this.controller,
    this.height = 140,
  });

  /// Where the pin starts.
  final double lat;
  final double lng;

  /// The pin's place once the map comes to rest.
  final void Function(double lat, double lng) onChanged;
  final CustomerPinMapController? controller;
  final double height;

  /// Wraps the map; widget tests swap the platform map for a stand-in that
  /// keeps the [GoogleMap] (and its camera callbacks) to drive.
  @visibleForTesting
  static Widget Function(GoogleMap map) mapBuilder = _platformMap;

  static Widget _platformMap(GoogleMap map) => map;

  /// The drawing's pale green behind the map while it loads.
  static const _backdrop = Color(0xFFE8EFE9);

  @override
  State<CustomerPinMap> createState() => _CustomerPinMapState();
}

class _CustomerPinMapState extends State<CustomerPinMap> {
  GoogleMapController? _map;
  late var _centre = LatLng(widget.lat, widget.lng);

  @override
  void initState() {
    super.initState();
    widget.controller?._move = _moveTo;
  }

  @override
  void didUpdateWidget(CustomerPinMap old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller?._move = null;
      widget.controller?._move = _moveTo;
    }
  }

  @override
  void dispose() {
    widget.controller?._move = null;
    _map?.dispose();
    super.dispose();
  }

  Future<void> _moveTo(double lat, double lng) async {
    final target = LatLng(lat, lng);
    setState(() => _centre = target);
    widget.onChanged(lat, lng);
    await _map?.animateCamera(CameraUpdate.newLatLng(target));
  }

  @override
  Widget build(BuildContext context) {
    final map = GoogleMap(
      initialCameraPosition: CameraPosition(target: _centre, zoom: 17),
      onMapCreated: (controller) => _map = controller,
      onCameraMove: (position) => setState(() => _centre = position.target),
      onCameraIdle: () => widget.onChanged(_centre.latitude, _centre.longitude),
      // The map sits in a page that scrolls: it takes the drags itself.
      gestureRecognizers: {
        Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new),
      },
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
      compassEnabled: false,
      tiltGesturesEnabled: false,
      rotateGesturesEnabled: false,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: widget.height,
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Positioned.fill(
              child: ColoredBox(color: CustomerPinMap._backdrop),
            ),
            Positioned.fill(child: CustomerPinMap.mapBuilder(map)),
            // The pin's tip marks the middle of the map; taps and drags go
            // through it to the map.
            IgnorePointer(
              child: Transform.translate(
                offset: const Offset(0, -16),
                child: SvgPicture.asset(
                  CustomerAssets.pin,
                  width: 32,
                  height: 32,
                ),
              ),
            ),
            // At the top: the map's own mark and buttons sit at its foot.
            Positioned(
              top: 10,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.neutral50.withValues(alpha: .85),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    customerCoordinates(_centre.latitude, _centre.longitude),
                    key: const Key('customer-pin-coordinates'),
                    style: AppTextStyles.mediumSH9_12.copyWith(
                      color: AppColors.neutral700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The pickup point's place on a map that cannot be moved (My pickup
/// point). [child], the pin with its coordinates, is drawn over the map and
/// alone where the map does not load.
class CustomerPointMap extends StatelessWidget {
  const CustomerPointMap({
    super.key,
    required this.lat,
    required this.lng,
    required this.child,
    this.height = 140,
  });

  final double lat;
  final double lng;
  final Widget child;
  final double height;

  /// Widget tests draw the box without the platform map.
  @visibleForTesting
  static bool showMap = true;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: height,
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Positioned.fill(
              child: ColoredBox(color: CustomerPinMap._backdrop),
            ),
            if (showMap)
              Positioned.fill(
                child: IgnorePointer(
                  child: GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: LatLng(lat, lng),
                      zoom: 16,
                    ),
                    liteModeEnabled: true,
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: false,
                    mapToolbarEnabled: false,
                    compassEnabled: false,
                    scrollGesturesEnabled: false,
                    zoomGesturesEnabled: false,
                    tiltGesturesEnabled: false,
                    rotateGesturesEnabled: false,
                  ),
                ),
              ),
            child,
          ],
        ),
      ),
    );
  }
}
