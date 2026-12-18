import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/shared/widgets/app_message_banner.dart';
import 'package:eerl_app/core/theme/app_layout.dart';

// The Driver & Pickup Supervisor package's copies: they load from every
// project, so one bar serves all roles.
const _tickIcon =
    'packages/pickup_supervisor/assets/icons/supervisor/add_route/success_tick.svg';
const _stopIcon =
    'packages/pickup_supervisor/assets/icons/driver_labour/toast_error_mark.svg';
const _closeIcon =
    'packages/pickup_supervisor/assets/icons/driver_labour/toast_close.svg';

/// What the toast bar is about.
///
/// * [success]: saved, sent, approved, switched on. Green with a tick.
/// * [error]: rejected, declined, cancelled, deactivated, removed, not
///   saved. Red with a stop sign.
/// * [info]: nothing was done; just something to know. Blue.
enum AppTopNotificationTone { success, error, info }

/// The one toast bar of the app, for every role and module.
///
/// It slides down from the top while fading in, stays for [defaultDuration]
/// and slides back up, on its own or with ✕. It lies above the screen (and
/// above dialogs and sheets) and never moves the page. Only one is on screen
/// at a time.
///
/// The icon, colours, layout and timing are fixed by the [AppTopNotificationTone];
/// a module gives only its title and subtitle.
abstract final class AppTopNotification {
  /// How long the bar stays, in every module.
  static const defaultDuration = Duration(seconds: 3);

  static OverlayEntry? _activeEntry;
  static _AppTopNotificationEntryState? _activeState;

  static void show(
    BuildContext context, {
    required String title,
    required String subtitle,
    AppTopNotificationTone tone = AppTopNotificationTone.info,
    Duration duration = defaultDuration,
    Key? key,
    Key? closeButtonKey,
  }) => showOn(
    overlayOf(context),
    title: title,
    subtitle: subtitle,
    tone: tone,
    duration: duration,
    key: key,
    closeButtonKey: closeButtonKey,
  );

  /// The layer the bar is drawn on. Take it before an `await` or a pop, then
  /// call [showOn], when the calling screen may be gone by then.
  static OverlayState? overlayOf(BuildContext context) =>
      Overlay.maybeOf(context, rootOverlay: true);

  /// [show] on a layer taken earlier with [overlayOf].
  static void showOn(
    OverlayState? overlay, {
    required String title,
    required String subtitle,
    AppTopNotificationTone tone = AppTopNotificationTone.info,
    Duration duration = defaultDuration,
    Key? key,
    Key? closeButtonKey,
  }) {
    if (overlay == null || !overlay.mounted) return;
    // A new bar takes the place of the one on screen.
    _removeNow();

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (overlayContext) => _AppTopNotificationEntry(
        notificationKey: key,
        title: title,
        subtitle: tone == AppTopNotificationTone.error
            ? readableError(subtitle)
            : subtitle,
        tone: tone,
        duration: duration,
        closeButtonKey: closeButtonKey,
        onRemoved: () {
          if (entry.mounted) entry.remove();
          if (identical(_activeEntry, entry)) _activeEntry = null;
        },
      ),
    );
    _activeEntry = entry;
    overlay.insert(entry);
  }

  /// Slides the bar on screen away, as ✕ does.
  static void dismiss() {
    final state = _activeState;
    state == null ? _removeNow() : state._dismiss();
  }

  static void _removeNow() {
    final entry = _activeEntry;
    _activeEntry = null;
    _activeState = null;
    if (entry != null && entry.mounted) entry.remove();
  }

  /// An error's own words, without Dart's class name in front
  /// ("Bad state: A ragpicker is required." → "A ragpicker is required.").
  static String readableError(String message) => message.trim().replaceFirst(
    RegExp(r'^(Exception|FormatException|Bad state|Invalid argument\(s\)): '),
    '',
  );
}

class _AppTopNotificationEntry extends StatefulWidget {
  const _AppTopNotificationEntry({
    required this.notificationKey,
    required this.title,
    required this.subtitle,
    required this.tone,
    required this.duration,
    required this.closeButtonKey,
    required this.onRemoved,
  });

  final Key? notificationKey;
  final String title;
  final String subtitle;
  final AppTopNotificationTone tone;
  final Duration duration;
  final Key? closeButtonKey;
  final VoidCallback onRemoved;

  @override
  State<_AppTopNotificationEntry> createState() =>
      _AppTopNotificationEntryState();
}

class _AppTopNotificationEntryState extends State<_AppTopNotificationEntry>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _opacity;
  Timer? _timer;
  bool _dismissing = false;

  @override
  void initState() {
    super.initState();
    AppTopNotification._activeState = this;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      reverseDuration: const Duration(milliseconds: 220),
    );
    final animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, -1.35),
      end: Offset.zero,
    ).animate(animation);
    _opacity = Tween<double>(begin: 0, end: 1).animate(animation);
    _controller.forward();
    _timer = Timer(widget.duration, _dismiss);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    if (identical(AppTopNotification._activeState, this)) {
      AppTopNotification._activeState = null;
    }
    super.dispose();
  }

  Future<void> _dismiss() async {
    if (_dismissing || !mounted) return;
    _dismissing = true;
    _timer?.cancel();
    await _controller.reverse();
    widget.onRemoved();
  }

  @override
  Widget build(BuildContext context) {
    final palette = switch (widget.tone) {
      AppTopNotificationTone.success => (
        color: AppColors.primary400,
        background: AppColors.primary50,
        iconPadding: EdgeInsets.zero,
        icon: SvgPicture.asset(
          _tickIcon,
          key: const Key('app-top-notification-approved-icon'),
        ),
      ),
      AppTopNotificationTone.error => (
        color: AppColors.red500,
        background: AppColors.red50,
        iconPadding: const EdgeInsets.all(5.25),
        icon: SvgPicture.asset(
          _stopIcon,
          key: const Key('app-top-notification-rejected-icon'),
        ),
      ),
      AppTopNotificationTone.info => (
        color: AppColors.secondary500,
        background: AppColors.secondary50,
        iconPadding: const EdgeInsets.all(5),
        icon: const Icon(
          Icons.info_outline_rounded,
          key: Key('app-top-notification-info-icon'),
          size: 20,
          color: Colors.white,
        ),
      ),
    };
    return Positioned(
      top: MediaQuery.paddingOf(context).top + 12,
      left: 16,
      right: 16,
      child: SafeArea(
        top: false,
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppLayout.popupMaxWidth,
            ),
            child: SlideTransition(
              position: _slide,
              child: FadeTransition(
                opacity: _opacity,
                // Screen readers say it when it appears.
                child: Semantics(
                  container: true,
                  liveRegion: true,
                  child: Material(
                    type: MaterialType.transparency,
                    child: AppMessageBanner(
                      key: widget.notificationKey,
                      title: widget.title,
                      subtitle: widget.subtitle,
                      // A longer error, or Hindi / Gujarati, wraps in full.
                      titleMaxLines: 2,
                      subtitleMaxLines: 8,
                      color: palette.color,
                      backgroundColor: palette.background,
                      borderColor: AppColors.cool400,
                      padding: const EdgeInsets.fromLTRB(12, 10, 2, 10),
                      leadingGap: 12,
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x24000000),
                          blurRadius: 18,
                          offset: Offset(0, 6),
                        ),
                      ],
                      iconBackgroundColor: palette.color,
                      iconPadding: palette.iconPadding,
                      icon: palette.icon,
                      autoDismiss: false,
                      closeButtonKey: widget.closeButtonKey,
                      closePadding: const EdgeInsets.all(12),
                      closeIcon: SvgPicture.asset(
                        _closeIcon,
                        key: const Key('app-top-notification-close-icon'),
                        width: 20,
                        height: 20,
                      ),
                      onClose: _dismiss,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
