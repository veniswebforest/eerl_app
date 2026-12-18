import 'package:eerl_app/shared/widgets/app_top_notification.dart';
import 'package:flutter/widgets.dart';

/// * [success]: saved, sent, approved, switched on.
/// * [error]: rejected, declined, cancelled, deactivated, not saved.
/// * [info]: just something to know.
enum ModuleToastKind { success, error, info }

/// The app's toast bar ([AppTopNotification]) for the Driver, Pickup
/// Supervisor and IEC screens: same icon, layout, timing and slide in / out
/// in every module. A screen gives only its title and message.
abstract final class ModuleToast {
  static void show(
    BuildContext context, {
    required ModuleToastKind kind,
    required String title,
    required String message,
    Duration duration = AppTopNotification.defaultDuration,
  }) => showOn(
    AppTopNotification.overlayOf(context),
    kind: kind,
    title: title,
    message: message,
    duration: duration,
  );

  /// [show] when the screen may be gone by then: take
  /// `AppTopNotification.overlayOf(context)` before the `await` or the pop.
  static void showOn(
    OverlayState? overlay, {
    required ModuleToastKind kind,
    required String title,
    required String message,
    Duration duration = AppTopNotification.defaultDuration,
  }) => AppTopNotification.showOn(
    overlay,
    key: const Key('module-toast'),
    closeButtonKey: const Key('module-toast-close'),
    title: title,
    subtitle: message,
    duration: duration,
    tone: switch (kind) {
      ModuleToastKind.success => AppTopNotificationTone.success,
      ModuleToastKind.error => AppTopNotificationTone.error,
      ModuleToastKind.info => AppTopNotificationTone.info,
    },
  );

  /// Slides the toast on screen away (e.g. when leaving the screen).
  static void dismiss() => AppTopNotification.dismiss();
}
