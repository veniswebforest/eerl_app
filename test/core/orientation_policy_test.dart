import 'package:eerl_app/core/utils/orientation_policy.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const portrait = [
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ];

  test('phones stay portrait', () {
    expect(OrientationPolicy.orientationsFor(const Size(375, 812)), portrait);
    expect(OrientationPolicy.orientationsFor(const Size(430, 932)), portrait);
    // A phone lying down is still a phone.
    expect(OrientationPolicy.orientationsFor(const Size(932, 430)), portrait);
  });

  test('iPad and Android tablets may turn every way', () {
    expect(OrientationPolicy.orientationsFor(const Size(744, 1133)), isEmpty);
    expect(OrientationPolicy.orientationsFor(const Size(820, 1180)), isEmpty);
    expect(OrientationPolicy.orientationsFor(const Size(1280, 800)), isEmpty);
    expect(OrientationPolicy.orientationsFor(const Size(600, 960)), isEmpty);
  });
}
