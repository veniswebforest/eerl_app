import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The module's screens run inside the main app, where the module's own
/// files are found only under `packages/pickup_supervisor/...`. A plain
/// `SvgPicture.asset('assets/…')` works in this module's tests but fails in
/// the app ("Unable to load asset"), as the Routes screen's Add button did.
/// Every load of a literal `assets/` path must name the package.
void main() {
  test('every module asset load names its package', () {
    final call = RegExp(
      r'(SvgPicture\.asset|Image\.asset|AssetImage|ExactAssetImage)\s*\(',
    );
    final offenders = <String>[];
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .where((file) => !file.path.contains('generated'));
    for (final file in files) {
      final source = file.readAsStringSync();
      for (final match in call.allMatches(source)) {
        final args = _arguments(source, match.end - 1);
        final literal = RegExp(r'''^\s*['"]assets/''').hasMatch(args);
        if (!literal) continue;
        if (args.contains('package:')) continue;
        final line = '\n'.allMatches(source.substring(0, match.start)).length;
        offenders.add('${file.path}:${line + 1}');
      }
    }
    expect(offenders, isEmpty, reason: 'add package: driverAssetPackage');
  });
}

/// The text between the call's parentheses.
String _arguments(String source, int open) {
  var depth = 0;
  for (var i = open; i < source.length; i++) {
    if (source[i] == '(') depth++;
    if (source[i] == ')' && --depth == 0) {
      return source.substring(open + 1, i);
    }
  }
  return source.substring(open + 1);
}
