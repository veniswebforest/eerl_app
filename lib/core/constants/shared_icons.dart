import 'dart:ui';

/// Icons that more than one project draws. There is one copy, here in the main
/// app; `@driver-ps` and `@iec` load it from this path instead of keeping
/// their own file, and give the colour in code ([tint]).

/// These are main-app keys, so they are loaded without a `package:`
/// ([packageOf] says which for a list that mixes them with a module's icons).
abstract final class SharedIcons {
  static const _root = 'assets/icons/shared';

  /// 14 px waiting clock, bold line (2), in the common pending text colour.
  static const waiting = '$_root/waiting.svg';

  /// 14 px clock, thin line (1.25), in the common pending text colour.
  static const clock = '$_root/clock.svg';

  /// The same clock for a large icon (18 to 24 px): line 1 on its 14 px
  /// box, which draws about 1.7 at 24 px, as the other module icons. The
  /// 14 px clocks above look two to three times too thick at that size.
  static const clockLarge = '$_root/clock_large.svg';

  /// 45 px bell alone: draw it with `AppUnreadBell`, which adds the round
  /// background and the red unread dot.
  static const notificationUnread = '$_root/notification_unread.svg';

  /// 14 px alert (a circle with an exclamation mark), thin line (1.25), red.
  static const alert = '$_root/alert.svg';

  /// 20 px weighing scale, thin line (1.25), black.
  static const scale = '$_root/scale.svg';

  /// The three parts of the empty-state drawing: draw them with
  /// `AppEmptyIllustration`.
  static const emptyBin = '$_root/empty_bin.svg';
  static const emptyWorker = '$_root/empty_worker.svg';
  static const emptyShadow = '$_root/empty_shadow.svg';

  /// 24 px month arrows of the date picker, green.
  static const monthPrev = '$_root/month_prev.svg';
  static const monthNext = '$_root/month_next.svg';

  /// 64 px white tick on a green circle, for a success popup.
  static const successTick = '$_root/success_tick.svg';

  /// 24 px route, grey.
  static const route = '$_root/route.svg';

  /// 24 px logout, red.
  static const logout = 'assets/icons/home/drawer_logout.svg';

  /// 24 px sync arrows, grey.
  static const sync = 'assets/icons/home/drawer_sync_status.svg';

  /// 10 px round dot, green.
  static const dot = 'assets/icons/prices/status_dot.svg';

  /// 28 px open eye, green.
  static const summaryEye = 'assets/icons/home/supervisor/summary_eye.svg';

  /// 14 px arrow pointing up and right, blue.
  static const arrowUpRight = 'assets/icons/prices/open_blue.svg';

  /// 20 px map pin, grey.
  static const location = 'assets/icons/role_switcher/location.svg';

  /// Every shared icon.
  /// The phone of a Call button (white, 14 px).
  static const call = '$_root/call.svg';

  static const all = {
    waiting,
    clock,
    clockLarge,
    notificationUnread,
    alert,
    scale,
    emptyBin,
    emptyWorker,
    emptyShadow,
    monthPrev,
    monthNext,
    successTick,
    route,
    logout,
    sync,
    dot,
    summaryEye,
    arrowUpRight,
    location,
    call,
  };

  /// The `package:` to load [asset] with: none for a shared icon, else the
  /// module's own.
  static String? packageOf(String asset, String modulePackage) =>
      all.contains(asset) ? null : modulePackage;

  /// Draws a one-colour icon in [color].
  static ColorFilter tint(Color color) =>
      ColorFilter.mode(color, BlendMode.srcIn);
}
