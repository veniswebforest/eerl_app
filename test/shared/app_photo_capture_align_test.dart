import 'dart:typed_data';

import 'package:eerl_app/shared/widgets/app_photo_capture.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// A taken photo and the square to add another sit on one line: same top,
/// same bottom, same size.
void main() {
  // A 1 × 1 transparent PNG.
  final png = Uint8List.fromList(const [
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
    0x00,
    0x00,
    0x00,
    0x0D,
    0x49,
    0x48,
    0x44,
    0x52,
    0x00,
    0x00,
    0x00,
    0x01,
    0x00,
    0x00,
    0x00,
    0x01,
    0x08,
    0x06,
    0x00,
    0x00,
    0x00,
    0x1F,
    0x15,
    0xC4,
    0x89,
    0x00,
    0x00,
    0x00,
    0x0D,
    0x49,
    0x44,
    0x41,
    0x54,
    0x78,
    0x9C,
    0x63,
    0x00,
    0x01,
    0x00,
    0x00,
    0x05,
    0x00,
    0x01,
    0x0D,
    0x0A,
    0x2D,
    0xB4,
    0x00,
    0x00,
    0x00,
    0x00,
    0x49,
    0x45,
    0x4E,
    0x44,
    0xAE,
    0x42,
    0x60,
    0x82,
  ]);

  testWidgets('photo and add square line up', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: AppPhotoCapture(
              label: 'Capture Photo',
              captureKey: const Key('add'),
              onCapture: () {},
              photos: [
                AppCapturedPhoto(
                  key: const Key('photo'),
                  image: MemoryImage(png),
                  onRemove: () {},
                  removeKey: const Key('remove'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final image = tester.getRect(
      find.descendant(
        of: find.byKey(const Key('photo')),
        matching: find.byType(InkWell),
      ),
    );
    final add = tester.getRect(find.byKey(const Key('add')));
    expect(image.size, const Size.square(AppPhotoCapture.tileSize));
    expect(add.size, image.size);
    expect(add.top, image.top);
    expect(add.bottom, image.bottom);
    // The remove button stays on the photo's corner, inside the row.
    final remove = tester.getRect(find.byKey(const Key('remove')));
    expect(remove.top, lessThan(image.top));
    expect(remove.right, greaterThan(image.right));
    // A finger's size, and clear of the middle, which opens the photo.
    expect(remove.size, const Size.square(44));
    expect(remove.contains(image.center), isFalse);
    expect(tester.takeException(), isNull);
  });
}
