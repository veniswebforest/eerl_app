import 'package:flutter/material.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/shared/widgets/app_top_notification.dart';

/// Short way to the toast bar ([AppTopNotification]).
///
/// Give the module's own [title] ("Expense Not Saved"); without one the bar
/// only says "Success", "Error" or "Information".
abstract final class AppSnackbar {
  /// Something to know; nothing was done.
  static void show(
    BuildContext context, {
    String? title,
    required String message,
  }) => AppTopNotification.show(
    context,
    title: title ?? context.l10n.toastInfoTitle,
    subtitle: message,
    tone: AppTopNotificationTone.info,
  );

  /// Saved, sent or approved.
  static void success(
    BuildContext context, {
    String? title,
    required String message,
  }) => AppTopNotification.show(
    context,
    title: title ?? context.l10n.toastSuccessTitle,
    subtitle: message,
    tone: AppTopNotificationTone.success,
  );

  /// Not saved, not allowed or wrong.
  static void error(
    BuildContext context, {
    String? title,
    required String message,
  }) => AppTopNotification.show(
    context,
    title: title ?? context.l10n.error,
    subtitle: message,
    tone: AppTopNotificationTone.error,
  );
}
