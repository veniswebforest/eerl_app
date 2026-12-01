import 'dart:io';

import 'package:eerl_app/core/utils/image_compressor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pickup_supervisor/features/driver/service/driver_photo_capture.dart';

/// Driver / Pickup Supervisor photos come through the main app's camera and
/// are always within its 5 MB limit: a big one is compressed, a small one
/// (already compressed by the camera) is kept, not encoded twice.
void main() {
  late Directory dir;
  late XFile small;
  late XFile big;
  late XFile shrunk;

  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('driver_photo_capture');
    Future<XFile> file(String name, int bytes) async {
      final f = File('${dir.path}/$name');
      await f.writeAsBytes(List<int>.filled(bytes, 1));
      return XFile(f.path);
    }

    small = await file('small.jpg', 300 * 1024);
    big = await file('big.jpg', ImageCompressor.maxFileSizeBytes + 1);
    shrunk = await file('shrunk.jpg', 400 * 1024);
  });

  tearDownAll(() => dir.delete(recursive: true));

  ({DriverPhotoCaptureAdapter adapter, List<String> compressed}) adapter(
    XFile? taken, {
    XFile? recovered,
    bool compressFails = false,
  }) {
    final compressed = <String>[];
    return (
      adapter: DriverPhotoCaptureAdapter(
        capture: (_, {required recoveryId, required title}) async => taken,
        recover: (_) async => recovered,
        compress: (photo) async {
          compressed.add(photo.path);
          return compressFails ? null : shrunk;
        },
      ),
      compressed: compressed,
    );
  }

  Future<XFile?> take(WidgetTester tester, DriverPhotoCaptureAdapter a) async {
    late BuildContext context;
    await tester.pumpWidget(
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
    );
    return (await tester.runAsync<XFile?>(
      () => a.capture(context, recoveryId: 'stop.1', title: 'Photo'),
    ));
  }

  testWidgets('a photo already under 5 MB is kept as it is', (tester) async {
    final a = adapter(small);
    final photo = await take(tester, a.adapter);
    expect(photo!.path, small.path);
    expect(a.compressed, isEmpty);
  });

  testWidgets('a photo of 5 MB or more is compressed', (tester) async {
    final a = adapter(big);
    final photo = await take(tester, a.adapter);
    expect(a.compressed, [big.path]);
    expect(photo!.path, shrunk.path);
  });

  testWidgets('compression failing keeps the photo', (tester) async {
    final a = adapter(big, compressFails: true);
    final photo = await take(tester, a.adapter);
    expect(photo!.path, big.path);
  });

  testWidgets('backing out of the camera gives nothing', (tester) async {
    final a = adapter(null);
    expect(await take(tester, a.adapter), isNull);
    expect(a.compressed, isEmpty);
  });

  test('a recovered photo is checked the same way', () async {
    final a = adapter(null, recovered: big);
    final photo = await a.adapter.recover!('stop.1');
    expect(a.compressed, [big.path]);
    expect(photo!.path, shrunk.path);
  });

  testWidgets('without a host adapter the main app camera is used', (
    tester,
  ) async {
    late BuildContext context;
    await tester.pumpWidget(
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
    );
    expect(
      DriverPhotoCaptureScope.of(context),
      same(DriverPhotoCaptureAdapter.mainApp),
    );
    expect(DriverPhotoCaptureAdapter.mainApp.recover, isNotNull);
  });
}
