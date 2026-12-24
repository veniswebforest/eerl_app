import 'package:eerl_app/core/constants/shared_icons.dart';

/// Asset paths for the Driver & Labour directory (PS-M05).
abstract final class DriverLabourAssets {
  static const package = 'pickup_supervisor';

  static const _icons = 'assets/icons/driver_labour';
  static const _images = 'assets/images/driver_labour';

  static const back = '$_icons/back.svg';
  static const chevronRight = '$_icons/chevron_right.svg';
  static const search = '$_icons/search.svg';
  static const phone = '$_icons/phone.svg';

  /// The main app's shared arrow: no package, tinted where it is drawn.
  static const arrowUpRight = SharedIcons.arrowUpRight;
  static const warehouse = '$_icons/warehouse.svg';
  static const deactivate = '$_icons/deactivate.svg';
  static const edit = '$_icons/edit.svg';
  static const reactivate = '$_icons/reactivate.svg';
  static const toastClose = '$_icons/toast_close.svg';
  static const toastErrorMark = '$_icons/toast_error_mark.svg';

  /// Tick shared with the other pickup supervisor success states.
  static const successTick =
      'assets/icons/supervisor/add_route/success_tick.svg';

  static const profilePhoto = '$_images/profile_photo.png';
  static const idCard = '$_images/id_card.png';
}
