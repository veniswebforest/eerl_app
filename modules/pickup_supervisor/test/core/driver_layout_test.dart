import 'package:flutter_test/flutter_test.dart';
import 'package:pickup_supervisor/core/layout/driver_layout.dart';

void main() {
  test('phones keep the page they were designed for', () {
    expect(DriverLayout.pageWidth(320), 320);
    expect(DriverLayout.pageWidth(390), 390);
    expect(DriverLayout.pageWidth(540), 480);
    expect(DriverLayout.isTablet(430), isFalse);
  });

  test('an iPad uses its width standing up, 840 centred lying down', () {
    expect(DriverLayout.isTablet(744), isTrue);
    expect(DriverLayout.pageWidth(744), 744); // iPad mini standing
    expect(DriverLayout.pageWidth(820), 820); // iPad Air standing
    expect(DriverLayout.pageWidth(1180), 840); // iPad Air lying down
    expect(DriverLayout.pageWidth(1366), 840); // iPad Pro 13 lying down
  });
}
