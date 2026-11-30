import 'package:eerl_app/core/utils/phone_dialer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('cleans a number for tel:', () {
    expect(PhoneDialer.cleanNumber('+91 98250 11223'), '+919825011223');
    expect(PhoneDialer.cleanNumber('(0261) 222-333'), '0261222333');
    expect(PhoneDialer.cleanNumber('  '), '');
    expect(PhoneDialer.cleanNumber(null), '');
  });
}
