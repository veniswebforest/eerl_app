import 'package:flutter_test/flutter_test.dart';
import 'package:pickup_supervisor/core/utils/contact_launcher.dart';

void main() {
  test('cleans a number for tel: and sms:', () {
    expect(ContactLauncher.cleanNumber('+91 98250 11223'), '+919825011223');
    expect(ContactLauncher.cleanNumber('(0261) 222-333'), '0261222333');
    expect(ContactLauncher.cleanNumber('  '), '');
    expect(ContactLauncher.cleanNumber(null), '');
  });
}
