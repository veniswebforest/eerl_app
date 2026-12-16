import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/core/layout/driver_layout.dart';

const _successTick = 'assets/icons/supervisor/add_route/success_tick.svg';
const _errorMark = 'assets/icons/driver_labour/toast_error_mark.svg';
const _close = 'assets/icons/driver_labour/toast_close.svg';

enum ModuleToastKind { success, error }

/// Top banner toast (Deactivated, Reactive, Source Skipped …). Shows and
/// hides like the main app's top notification: it slides down from above
/// the screen while fading in, and slides back up when it closes (on its
/// own, or with ✕). Only one is shown at a time.
abstract final class ModuleToast {
  static OverlayEntry? _active;
  static _ToastEntryState? _activeState;

  static void show(
    BuildContext context, {
    required ModuleToastKind kind,
    required String title,
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    final overlay = Overlay.of(context, rootOverlay: true);
    // A new toast replaces the one on screen.
    _remove();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _ToastEntry(
        kind: kind,
        title: title,
        message: message,
        duration: duration,
        onRemoved: () {
          if (entry.mounted) entry.remove();
          if (identical(_active, entry)) {
            _active = null;
            _activeState = null;
          }
        },
      ),
    );
    _active = entry;
    overlay.insert(entry);
  }

  /// Slides the toast on screen away (e.g. when leaving the screen).
  static void dismiss() => _activeState?._dismiss();

  static void _remove() {
    final entry = _active;
    _active = null;
    _activeState = null;
    if (entry != null && entry.mounted) entry.remove();
  }
}

class _ToastEntry extends StatefulWidget {
  const _ToastEntry({
    required this.kind,
    required this.title,
    required this.message,
    required this.duration,
    required this.onRemoved,
  });

  final ModuleToastKind kind;
  final String title;
  final String message;
  final Duration duration;
  final VoidCallback onRemoved;

  @override
  State<_ToastEntry> createState() => _ToastEntryState();
}

class _ToastEntryState extends State<_ToastEntry>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _opacity;
  Timer? _timer;
  bool _dismissing = false;

  @override
  void initState() {
    super.initState();
    ModuleToast._activeState = this;
    // The main app's timings and curves (AppTopNotification).
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      reverseDuration: const Duration(milliseconds: 220),
    );
    final curve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, -1.35),
      end: Offset.zero,
    ).animate(curve);
    _opacity = Tween<double>(begin: 0, end: 1).animate(curve);
    _controller.forward();
    _timer = Timer(widget.duration, _dismiss);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    if (identical(ModuleToast._activeState, this)) {
      ModuleToast._activeState = null;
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
  Widget build(BuildContext context) => Positioned(
    top: MediaQuery.paddingOf(context).top + 14,
    left: 20,
    right: 20,
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: DriverLayout.popupMaxWidth),
        child: SlideTransition(
          position: _slide,
          child: FadeTransition(
            opacity: _opacity,
            child: _ToastCard(
              kind: widget.kind,
              title: widget.title,
              message: widget.message,
              onClose: _dismiss,
            ),
          ),
        ),
      ),
    ),
  );
}

class _ToastCard extends StatelessWidget {
  const _ToastCard({
    required this.kind,
    required this.title,
    required this.message,
    required this.onClose,
  });

  final ModuleToastKind kind;
  final String title;
  final String message;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final success = kind == ModuleToastKind.success;
    // The main app's toast shadow, so it lifts off the page while sliding.
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x24000000),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        key: const Key('module-toast'),
        color: success ? DriverColors.primary50 : DriverColors.red50,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: DriverColors.cool300),
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: success
                          ? DriverColors.primary400
                          : DriverColors.red500,
                      shape: BoxShape.circle,
                    ),
                    child: SvgPicture.asset(
                      success ? _successTick : _errorMark,
                      package: 'pickup_supervisor',
                      width: success ? 30 : 19.5,
                      height: success ? 30 : 19.5,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: DriverTextStyles.semibold16.copyWith(
                              color: DriverColors.neutral950,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            message,
                            style: DriverTextStyles.medium14.copyWith(
                              color: DriverColors.neutral600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 10,
              right: 11,
              child: GestureDetector(
                key: const Key('module-toast-close'),
                onTap: onClose,
                child: SvgPicture.asset(
                  _close,
                  package: 'pickup_supervisor',
                  width: 20,
                  height: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
