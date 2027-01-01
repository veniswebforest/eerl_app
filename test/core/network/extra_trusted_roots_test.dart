import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:eerl_app/core/network/extra_trusted_roots.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the certificate in the app is ISRG Root X1, unchanged', () {
    final pem = ExtraTrustedRoots.isrgRootX1Pem;
    expect('-----BEGIN CERTIFICATE-----'.allMatches(pem), hasLength(1));

    final der = base64.decode(
      pem
          .split('\n')
          .where((line) => line.isNotEmpty && !line.startsWith('-----'))
          .join(),
    );
    // The fingerprint Let's Encrypt publishes for ISRG Root X1.
    expect(sha256.convert(der).toString(), ExtraTrustedRoots.isrgRootX1Sha256);
    expect(
      ExtraTrustedRoots.isrgRootX1Sha256,
      '96bcec06264976f37460779acf28c5a7cfe8a3c0aae11a8ffcee05c0bddf08c6',
    );
  });

  test('a trust list takes the certificate, also a second time', () {
    final context = SecurityContext(withTrustedRoots: false);
    expect(ExtraTrustedRoots.addTo(context), isTrue);
    // A phone that already has the root: adding it again must not throw.
    expect(() => ExtraTrustedRoots.addTo(context), returnsNormally);
  });
}
