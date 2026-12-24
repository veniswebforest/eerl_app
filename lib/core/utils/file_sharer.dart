import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:share_plus/share_plus.dart';

/// Opens the phone's share dialog (WhatsApp, mail, Save to Files) for a file
/// made in memory.
abstract final class FileSharer {
  /// Replaced in widget tests to see what would be shared.
  @visibleForTesting
  static Future<void> Function(ShareParams params) launcher = _launch;

  static Future<void> _launch(ShareParams params) =>
      SharePlus.instance.share(params);

  /// Where the dialog points from. An iPad needs it, or nothing opens: pass
  /// the context of the button.
  static Rect? originOf(BuildContext context) {
    final box = context.findRenderObject();
    return box is RenderBox && box.hasSize && !box.size.isEmpty
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
  }

  static Future<void> share({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
    required String title,
    String? text,
    Rect? origin,
  }) => launcher(
    ShareParams(
      files: [XFile.fromData(bytes, mimeType: mimeType, name: fileName)],
      fileNameOverrides: [fileName],
      text: text,
      title: title,
      subject: title,
      sharePositionOrigin: origin,
    ),
  );
}
