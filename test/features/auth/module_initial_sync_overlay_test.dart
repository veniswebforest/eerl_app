import 'dart:async';

import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:eerl_app/shared/widgets/initial_login_sync_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Driver and Pickup Supervisor homes show the main app's "Syncing data..."
/// loader after signing in, until the login Bootstrap ends.
void main() {
  Widget app(Widget child) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );

  testWidgets('covers the home while the login sync runs', (tester) async {
    final sync = Completer<void>();
    var taps = 0;
    var busy = true;
    await tester.pumpWidget(
      app(
        InitialLoginSyncOverlay(
          show: true,
          sync: () => sync.future,
          homeBusy: () => busy,
          child: Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => taps++,
                child: const Text('home'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Syncing data...'), findsOneWidget);
    // Nearly solid white.
    final cover = tester.widget<ColoredBox>(
      find.byKey(const Key('module-initial-login-loader-overlay')),
    );
    expect(cover.color.a, closeTo(0.95, 0.01));
    await tester.tap(find.text('home'), warnIfMissed: false);
    expect(taps, 0);

    // Synced, but the home is still reading: the cover stays (no spinner of
    // the home's own shows through as the next screen).
    sync.complete();
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    expect(find.text('Syncing data...'), findsOneWidget);

    busy = false;
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    expect(find.text('Syncing data...'), findsNothing);
    await tester.tap(find.text('home'));
    expect(taps, 1);
  });

  testWidgets('an app reopened while signed in shows no loader', (
    tester,
  ) async {
    var started = false;
    await tester.pumpWidget(
      app(
        InitialLoginSyncOverlay(
          show: false,
          sync: () async => started = true,
          child: const Scaffold(body: Text('home')),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Syncing data...'), findsNothing);
    expect(started, isFalse);
  });
}
