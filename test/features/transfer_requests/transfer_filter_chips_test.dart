import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/transfer_requests/model/transfer_request_item.dart';
import 'package:eerl_app/features/transfer_requests/view/transfer_requests_screen.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// All, Pending, Dispatch and Closed are all seen whole, on every width, in
/// every language and with larger text.
void main() {
  for (final width in [320.0, 390.0, 1024.0]) {
    for (final language in ['en', 'gu', 'hi']) {
      for (final scale in [1.0, 1.3]) {
        testWidgets('every chip fits at $width, $language, text x$scale', (
          tester,
        ) async {
          tester.view.physicalSize = Size(width, 800);
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await tester.pumpWidget(
            MaterialApp(
              locale: Locale(language),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: TransferRequestsScreen(
                roleLoader: () async => 'AGENT',
                transferLoader: () async => <TransferModel>[],
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          for (final filter in TransferRequestFilter.values) {
            final chip = find.byKey(Key('transfer-filter-${filter.name}'));
            final place = tester.getRect(chip);
            expect(place.left, greaterThanOrEqualTo(20), reason: filter.name);
            expect(
              place.right,
              lessThanOrEqualTo(width - 20 + .01),
              reason: filter.name,
            );
            // And it can be tapped where it is seen.
            await tester.tap(chip);
            await tester.pump();
          }
        });
      }
    }
  }
}
