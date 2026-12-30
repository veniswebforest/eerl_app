import 'dart:async';

import 'package:eerl_app/features/auth/view/account_setup_screen.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/features/profile/model/sync_data_status.dart';
import 'package:eerl_app/features/profile/widgets/sync_data_dialog.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:eerl_app/shared/widgets/app_online_status_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

/// 30 Dec 2026 docs, part 8: a person whose centre is closed for now sees the
/// server's sentence, on Home, in Sync Data and after sign-in, and never
/// "Data Already Synced" after a failed download.
const _sentence =
    'Udhna Transfer Station is closed for now (suspended). You can use the '
    'app again when your office reopens it.';

/// Only what these screens read.
class _Sync extends ChangeNotifier implements BootstrapSyncService {
  @override
  DownloadProblem? downloadProblem;
  @override
  int revision = 0;
  Future<void> Function() onTrigger = () async {};
  int triggers = 0;

  @override
  Future<void> triggerBootstrap({required BootstrapTrigger trigger}) async {
    triggers++;
    await onTrigger();
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  Future<void> show(
    WidgetTester tester,
    Widget child, {
    _Sync? sync,
    Size size = const Size(390, 844),
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Widget app = MaterialApp(
      key: UniqueKey(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );
    if (sync != null) {
      app = ChangeNotifierProvider<BootstrapSyncService>.value(
        value: sync,
        child: app,
      );
    }
    await tester.pumpWidget(app);
    await tester.pump();
  }

  const syncNow = Key('home-sync-now-button');

  group('the online card on every home', () {
    Widget card({int pending = 0, bool offline = false}) => Scaffold(
      body: AppOnlineStatusCard(
        pendingCount: pending,
        isOffline: offline,
        onSyncNow: () {},
      ),
    );

    testWidgets('a refusal shows the server\'s sentence and Sync Now', (
      tester,
    ) async {
      final sync = _Sync()
        ..downloadProblem = const DownloadProblem(message: _sentence);
      await show(tester, card(), sync: sync);
      expect(find.text(_sentence), findsOneWidget);
      expect(find.text('Data Already Synced'), findsNothing);
      expect(find.byKey(syncNow), findsOneWidget);

      // The office opened the centre again.
      sync.downloadProblem = null;
      await sync.triggerBootstrap(trigger: BootstrapTrigger.appResume);
      await tester.pump();
      expect(find.text(_sentence), findsNothing);
      expect(find.text('Data Already Synced'), findsOneWidget);
      expect(find.byKey(syncNow), findsNothing);
    });

    testWidgets('another failure is not "Data Already Synced" either', (
      tester,
    ) async {
      final sync = _Sync()..downloadProblem = const DownloadProblem();
      await show(tester, card(), sync: sync);
      expect(find.text('Could Not Get the Latest Data'), findsOneWidget);
      expect(find.text('Data Already Synced'), findsNothing);
      // What waits to be sent is said first; offline stays offline.
      await show(tester, card(pending: 2), sync: sync);
      expect(find.text('2 item(s) pending sync'), findsOneWidget);
      await show(tester, card(offline: true), sync: sync);
      expect(find.text('No internet connection'), findsOneWidget);
    });

    for (final width in [320.0, 1024.0]) {
      testWidgets('the sentence is whole at $width', (tester) async {
        final sync = _Sync()
          ..downloadProblem = const DownloadProblem(message: _sentence);
        await show(tester, card(), sync: sync, size: Size(width, 700));
        expect(tester.widget<Text>(find.text(_sentence)).maxLines, isNull);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Sync Data', () {
    Widget dialog(
      _Sync sync, {
      bool online = true,
      SyncDataStatus status = SyncDataStatus.synced,
    }) => Scaffold(
      body: SyncDataDialog(
        initialStatus: status,
        checkServer: true,
        hasInternetAccess: () async => online,
        loadFailedItems: () async => const [],
        refreshAfterSync: () =>
            sync.triggerBootstrap(trigger: BootstrapTrigger.pullToRefresh),
        downloadProblem: () => sync.downloadProblem,
      ),
    );

    testWidgets('with nothing to send it asks the server first', (
      tester,
    ) async {
      final answer = Completer<void>();
      final sync = _Sync()..onTrigger = () => answer.future;
      await show(tester, dialog(sync));
      expect(sync.triggers, 1);
      expect(find.text('Checking for New Data'), findsOneWidget);
      expect(find.text('Data Already Synced'), findsNothing);

      answer.complete();
      await tester.pumpAndSettle();
      expect(find.text('Data Already Synced'), findsOneWidget);
    });

    testWidgets('a refusal is shown; Try again asks again', (tester) async {
      final sync = _Sync();
      sync.onTrigger = () async =>
          sync.downloadProblem = const DownloadProblem(message: _sentence);
      await show(tester, dialog(sync));
      await tester.pumpAndSettle();
      expect(find.text(_sentence), findsOneWidget);
      expect(find.text('Could Not Get the Latest Data'), findsOneWidget);
      expect(find.text('Data Already Synced'), findsNothing);

      sync.onTrigger = () async => sync.downloadProblem = null;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(sync.triggers, 2);
      expect(find.text(_sentence), findsNothing);
      expect(find.text('Data Already Synced'), findsOneWidget);
    });

    testWidgets('offline it asks nothing', (tester) async {
      final sync = _Sync();
      await show(tester, dialog(sync, online: false));
      await tester.pumpAndSettle();
      expect(sync.triggers, 0);
      expect(find.text('Data Already Synced'), findsOneWidget);
    });

    for (final language in ['en', 'gu', 'hi']) {
      testWidgets('fits at 320 px in $language', (tester) async {
        final sync = _Sync()
          ..downloadProblem = const DownloadProblem(message: _sentence);
        await show(
          tester,
          dialog(sync),
          size: const Size(320, 640),
          locale: Locale(language),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('sync-dialog-problem')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('after sign-in', () {
    testWidgets('the sentence; Try again opens Home once it works', (
      tester,
    ) async {
      final sync = _Sync();
      var homes = 0;
      var logouts = 0;
      await show(
        tester,
        AccountSetupScreen(
          issue: _sentence,
          sync: sync,
          onOpenHome: () async => homes++,
          onLogout: () async => logouts++,
        ),
      );
      expect(find.text(_sentence), findsOneWidget);
      expect(find.text('You cannot use the app right now'), findsOneWidget);

      // Still closed, now for good: the newest sentence, no Home.
      const closed = 'Udhna has been closed. Ask your office.';
      sync.onTrigger = () async =>
          sync.downloadProblem = const DownloadProblem(message: closed);
      final retry = find.byKey(const Key('no-role-access-retry'));
      await tester.tap(retry);
      await tester.pumpAndSettle();
      expect(homes, 0);
      expect(find.text(closed), findsOneWidget);

      sync.onTrigger = () async {
        sync
          ..downloadProblem = null
          ..revision += 1;
      };
      await tester.tap(retry);
      await tester.pumpAndSettle();
      expect(homes, 1);

      await tester.tap(find.byKey(const Key('no-role-access-logout')));
      await tester.pumpAndSettle();
      expect(logouts, 1);
    });

    for (final width in [320.0, 1024.0]) {
      for (final language in ['en', 'gu', 'hi']) {
        testWidgets('fits at $width in $language', (tester) async {
          await show(
            tester,
            AccountSetupScreen(
              issue: _sentence,
              sync: _Sync(),
              onOpenHome: () async {},
              onLogout: () async {},
            ),
            size: Size(width, 640),
            locale: Locale(language),
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
