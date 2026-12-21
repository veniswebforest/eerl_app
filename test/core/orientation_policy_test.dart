import 'dart:io';

import 'package:eerl_app/core/utils/orientation_policy.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Portrait only on every phone and tablet, in the app and in both native
/// files: iPadOS and Android 16 go by those on a tablet.
void main() {
  testWidgets('the app asks for portrait only', (tester) async {
    final calls = <MethodCall>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      calls.add(call);
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await OrientationPolicy.apply();
    expect(calls.single.method, 'SystemChrome.setPreferredOrientations');
    expect(calls.single.arguments, [
      'DeviceOrientation.portraitUp',
      'DeviceOrientation.portraitDown',
    ]);
  });

  test('iPhone and iPad list no landscape, and iPad runs full screen', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    expect(plist, isNot(contains('UIInterfaceOrientationLandscape')));
    expect(
      plist,
      matches(RegExp(r'<key>UIRequiresFullScreen</key>\s*<true/>')),
    );
  });

  test('Android 16 keeps the lock on a tablet', () {
    final manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    expect(
      manifest,
      matches(
        RegExp(
          r'PROPERTY_COMPAT_ALLOW_RESTRICTED_RESIZABILITY"\s+'
          'android:value="true"',
        ),
      ),
    );
  });
}
