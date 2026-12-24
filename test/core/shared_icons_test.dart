import 'dart:io';

import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The modules keep no copy of a shared icon, so a path that is missing from
/// the main app's bundle leaves a blank on their screens.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every shared icon is in the main app bundle', () async {
    for (final path in SharedIcons.all) {
      expect(File(path).existsSync(), isTrue, reason: path);
      final data = await rootBundle.load(path);
      expect(data.lengthInBytes, greaterThan(0), reason: path);
    }
  });

  test('a shared icon loads without a package, a module icon with its own', () {
    expect(SharedIcons.packageOf(SharedIcons.dot, 'pickup_supervisor'), isNull);
    expect(
      SharedIcons.packageOf(
        'assets/icons/driver/back.svg',
        'pickup_supervisor',
      ),
      'pickup_supervisor',
    );
  });

  test('no module keeps its own copy of a shared icon', () {
    final shared = {
      for (final path in SharedIcons.all)
        File(path).readAsStringSync().replaceAll(RegExp(r'\s+'), ''),
    };
    final copies = <String>[];
    for (final root in [
      'modules/pickup_supervisor/assets',
      'modules/iec_executive/assets',
    ]) {
      for (final file in Directory(root).listSync(recursive: true)) {
        if (file is! File || !file.path.endsWith('.svg')) continue;
        final text = file.readAsStringSync().replaceAll(RegExp(r'\s+'), '');
        if (shared.contains(text)) copies.add(file.path);
      }
    }
    expect(copies, isEmpty);
  });
}
