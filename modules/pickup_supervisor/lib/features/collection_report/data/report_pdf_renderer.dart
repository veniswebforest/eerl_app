import 'package:flutter/foundation.dart';
import 'package:pdfx/pdfx.dart';

/// One page of a PDF as a picture; [aspectRatio] is width over height.
typedef PdfPagePicture = ({Uint8List bytes, double aspectRatio});

/// Draws a PDF with the phone's own renderer (Android and iOS).
abstract final class ReportPdfRenderer {
  /// Replaced in widget tests, which have no phone to draw with.
  @visibleForTesting
  static Future<List<PdfPagePicture>> Function(Uint8List pdf) renderer = _draw;

  /// Pixels per PDF point: an A4 page stays sharp when zoomed in.
  static const _scale = 3.0;

  /// The pages in order; throws when the phone cannot read the file.
  static Future<List<PdfPagePicture>> render(Uint8List pdf) => renderer(pdf);

  static Future<List<PdfPagePicture>> _draw(Uint8List pdf) async {
    final document = await PdfDocument.openData(pdf);
    try {
      final pages = <PdfPagePicture>[];
      // Android draws one page at a time.
      for (var i = 1; i <= document.pagesCount; i++) {
        final page = await document.getPage(i);
        try {
          final picture = await page.render(
            width: page.width * _scale,
            height: page.height * _scale,
            format: PdfPageImageFormat.png,
            backgroundColor: '#FFFFFF',
          );
          if (picture == null) throw StateError('page $i was not drawn');
          pages.add((
            bytes: picture.bytes,
            aspectRatio: page.width / page.height,
          ));
        } finally {
          await page.close();
        }
      }
      if (pages.isEmpty) throw StateError('no pages');
      return pages;
    } finally {
      await document.close();
    }
  }
}
