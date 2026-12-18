import 'package:eerl_app/shared/widgets/app_top_notification.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:eerl_app/l10n/generated/app_localizations.dart';

/// Opens the phone's dialer with a number filled in; the user presses call.
/// Same behaviour as the pickup module's `ContactLauncher`, with the main
/// app's own messages.
class PhoneDialer {
  const PhoneDialer._();

  /// Replaced in widget tests to see what would open.
  @visibleForTesting
  static Future<bool> Function(Uri uri) launcher = _launch;

  static Future<bool> _launch(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);

  /// "+91 98250 11223" → "+919825011223": digits, with a leading +.
  static String cleanNumber(String? phone) {
    final value = (phone ?? '').trim();
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '';
    return value.startsWith('+') ? '+$digits' : digits;
  }

  static Future<bool> call(BuildContext context, String? phone) async {
    final overlay = AppTopNotification.overlayOf(context);
    final l10n = AppLocalizations.of(context);
    final number = cleanNumber(phone);
    if (number.isEmpty) {
      AppTopNotification.showOn(
        overlay,
        title: l10n?.toastCannotCall ?? 'Cannot Call',
        subtitle: l10n?.dialerNoPhone ?? 'No phone number',
        tone: AppTopNotificationTone.error,
      );
      return false;
    }
    var opened = false;
    try {
      opened = await launcher(Uri(scheme: 'tel', path: number));
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      AppTopNotification.showOn(
        overlay,
        title: l10n?.toastCannotCall ?? 'Cannot Call',
        subtitle:
            l10n?.dialerCannotOpen(number) ??
            'Could not open the dialer for $number',
        tone: AppTopNotificationTone.error,
      );
    }
    return opened;
  }
}
