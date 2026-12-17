import 'dart:async';

import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:eerl_app/shared/widgets/app_online_status_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget card, {Locale locale = const Locale('en')}) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: card),
);

const _sync = Key('home-sync-now-button');

void main() {
  testWidgets('outbox entries: the count and Sync Now on the right', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(AppOnlineStatusCard(pendingCount: 3, onSyncNow: () => taps++)),
    );

    expect(find.text('You’re Online'), findsOneWidget);
    expect(find.text('3 item(s) pending sync'), findsOneWidget);
    expect(find.byKey(_sync), findsOneWidget);
    expect(
      tester.getCenter(find.byKey(_sync)).dx,
      greaterThan(tester.getCenter(find.text('You’re Online')).dx),
    );
    await tester.tap(find.byKey(_sync));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('empty outbox: already synced and no button', (tester) async {
    await tester.pumpWidget(
      _app(AppOnlineStatusCard(pendingCount: 0, onSyncNow: () {})),
    );

    expect(find.text('Data Already Synced'), findsOneWidget);
    expect(find.byKey(_sync), findsNothing);
  });

  testWidgets('offline: red Offline, the count, no button', (tester) async {
    await tester.pumpWidget(
      _app(
        AppOnlineStatusCard(isOffline: true, pendingCount: 3, onSyncNow: () {}),
      ),
    );

    expect(find.text('Offline'), findsOneWidget);
    expect(find.text('3 item(s) pending sync'), findsOneWidget);
    expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
    expect(find.byKey(_sync), findsNothing);
  });

  testWidgets('offline with nothing waiting: no internet connection', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const AppOnlineStatusCard(isOffline: true, pendingCount: 0)),
    );

    expect(find.text('No internet connection'), findsOneWidget);
  });

  testWidgets('a role keeps its own button key; busy while sending', (
    tester,
  ) async {
    final done = Completer<void>();
    await tester.pumpWidget(
      _app(
        AppOnlineStatusCard(
          pendingCount: 2,
          syncKey: const Key('driver-sync-now'),
          onSyncNow: () => done.future,
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('driver-sync-now')));
    await tester.pump();
    expect(find.byKey(const Key('app-sync-busy')), findsOneWidget);
    done.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('app-sync-busy')), findsNothing);
  });

  testWidgets('the same words in Hindi', (tester) async {
    await tester.pumpWidget(
      _app(
        AppOnlineStatusCard(pendingCount: 4, onSyncNow: () {}),
        locale: const Locale('hi'),
      ),
    );

    expect(find.text('आप ऑनलाइन हैं'), findsOneWidget);
    expect(find.text('4 एंट्री सिंक होना बाकी'), findsOneWidget);
    expect(find.text('अभी सिंक करें'), findsOneWidget);
  });
}
