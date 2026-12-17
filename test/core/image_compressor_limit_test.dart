import 'dart:io';
import 'dart:math';

import 'package:eerl_app/core/utils/image_compressor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

void main() {
  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('eerl_photo'));
  tearDown(() async => dir.delete(recursive: true));

  /// A large, noisy photo-like JPEG (noise compresses badly, like a real
  /// camera picture).
  File bigPhoto() {
    final random = Random(7);
    final image = img.Image(width: 3000, height: 4000);
    for (final pixel in image) {
      pixel
        ..r = random.nextInt(256)
        ..g = random.nextInt(256)
        ..b = random.nextInt(256);
    }
    return File('${dir.path}/big.jpg')
      ..writeAsBytesSync(img.encodeJpg(image, quality: 100));
  }

  test(
    'a big camera photo comes back under the limit, 1080 x 1920 at most',
    () async {
      final source = bigPhoto();
      const limit = 400 * 1024;
      expect(source.lengthSync(), greaterThan(limit));

      final result = await ImageCompressor.ensureUnderLimit(
        XFile(source.path),
        maxBytes: limit,
      );

      expect(result, isNotNull);
      final bytes = await result!.readAsBytes();
      expect(bytes.length, lessThan(limit));
      final decoded = img.decodeJpg(bytes)!;
      expect(decoded.width, lessThanOrEqualTo(1080));
      expect(decoded.height, lessThanOrEqualTo(1920));
    },
  );

  test('a file that is not a picture and is too big is never used', () async {
    final file = File('${dir.path}/broken.jpg')
      ..writeAsBytesSync(List.filled(2048, 1));
    final result = await ImageCompressor.ensureUnderLimit(
      XFile(file.path),
      maxBytes: 1024,
    );
    expect(result, isNull);
  });
}
