import 'package:flutter/foundation.dart';

/// The `warning` an outbound write's answer carries (an extra pickup on a
/// day that already has a pickup): the docs say to show it after saving,
/// and that it is never an error. The outbox puts it here; the screen in
/// front shows it and clears it.
abstract final class OutboundAnswerWarning {
  static final ValueNotifier<String?> latest = ValueNotifier<String?>(null);

  /// Why the server refused an approval already shown as given, in its own
  /// words ("The day has passed. Decline it with a reply."): the request
  /// waits again. The module's shell shows it and clears it.
  static final ValueNotifier<String?> refused = ValueNotifier<String?>(null);

  /// Reads `warning` from an answer (`{data: {warning}}` or `{warning}`).
  static void fromAnswer(Map<String, Object?> answer) {
    final data = answer['data'];
    final warning = (data is Map ? data['warning'] : null) ?? answer['warning'];
    if (warning is String && warning.trim().isNotEmpty) {
      latest.value = warning.trim();
    }
  }
}
