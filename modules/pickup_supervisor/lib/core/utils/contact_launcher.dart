import 'package:eerl_app/shared/widgets/app_top_notification.dart';
import 'package:pickup_supervisor/core/widgets/module_toast.dart';
import 'package:flutter/material.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the phone's own apps for a contact: the dialer with the number
/// filled in (Call) or the SMS app with the number as the recipient
/// (Message). Works the same on Android and iOS through `url_launcher`.
class ContactLauncher {
  const ContactLauncher._();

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

  /// The dialer with [phone] filled in; the user presses call.
  static Future<bool> call(BuildContext context, String? phone) =>
      _open(context, phone, 'tel');

  /// The SMS app, a new message to [phone].
  static Future<bool> message(BuildContext context, String? phone) =>
      _open(context, phone, 'sms');

  /// A WhatsApp chat with [phone] (`https://wa.me/<digits>`): the app when
  /// installed, else the browser.
  static Future<bool> whatsapp(BuildContext context, String? phone) async {
    final overlay = AppTopNotification.overlayOf(context);
    final l10n = Localizations.of<DriverLocalizations>(
      context,
      DriverLocalizations,
    );
    final digits = cleanNumber(phone).replaceAll('+', '');
    if (digits.isEmpty) {
      ModuleToast.showOn(
        overlay,
        kind: ModuleToastKind.error,
        title: l10n?.toastCannotMessage ?? 'Cannot Open Messages',
        message: l10n?.liveNoPhone ?? 'No phone number',
      );
      return false;
    }
    var opened = false;
    try {
      opened = await launcher(Uri.https('wa.me', '/$digits'));
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      ModuleToast.showOn(
        overlay,
        kind: ModuleToastKind.error,
        title: l10n?.toastCannotMessage ?? 'Cannot Open Messages',
        message:
            l10n?.liveCannotMessage(digits) ??
            'Could not open messages for $digits',
      );
    }
    return opened;
  }

  static Future<bool> _open(
    BuildContext context,
    String? phone,
    String scheme,
  ) async {
    final overlay = AppTopNotification.overlayOf(context);
    final l10n = Localizations.of<DriverLocalizations>(
      context,
      DriverLocalizations,
    );
    final number = cleanNumber(phone);
    if (number.isEmpty) {
      ModuleToast.showOn(
        overlay,
        kind: ModuleToastKind.error,
        title: scheme == 'tel'
            ? (l10n?.toastCannotCall ?? 'Cannot Call')
            : (l10n?.toastCannotMessage ?? 'Cannot Open Messages'),
        message: l10n?.liveNoPhone ?? 'No phone number',
      );
      return false;
    }
    var opened = false;
    try {
      opened = await launcher(Uri(scheme: scheme, path: number));
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      ModuleToast.showOn(
        overlay,
        kind: ModuleToastKind.error,
        title: scheme == 'tel'
            ? (l10n?.toastCannotCall ?? 'Cannot Call')
            : (l10n?.toastCannotMessage ?? 'Cannot Open Messages'),
        message: scheme == 'tel'
            ? (l10n?.liveCannotCall(number) ??
                  'Could not open the dialer for $number')
            : (l10n?.liveCannotMessage(number) ??
                  'Could not open messages for $number'),
      );
    }
    return opened;
  }
}
