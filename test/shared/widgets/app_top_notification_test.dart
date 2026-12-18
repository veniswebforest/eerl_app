import 'dart:io';

import 'package:eerl_app/core/theme/app_layout.dart';
import 'package:eerl_app/features/collection/widgets/collection_draft_saved_notification.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:eerl_app/shared/widgets/app_snackbar.dart';
import 'package:eerl_app/shared/widgets/app_top_notification.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'shows above the screen without layout shift and hides after three seconds',
    (tester) async {
      const markerKey = Key('screen-layout-marker');
      const notificationKey = Key('top-notification');

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Column(
                children: [
                  const SizedBox(key: markerKey, width: 100, height: 80),
                  ElevatedButton(
                    onPressed: () => AppTopNotification.show(
                      context,
                      key: notificationKey,
                      title: 'Vehicle Deactivated!',
                      subtitle: 'SMC vehicle removed from active list.',
                      tone: AppTopNotificationTone.error,
                    ),
                    child: const Text('Show'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      final markerBefore = tester.getTopLeft(find.byKey(markerKey));
      await tester.tap(find.text('Show'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(notificationKey), findsOneWidget);
      final rejectedIcon = find.byKey(
        const Key('app-top-notification-rejected-icon'),
      );
      expect(rejectedIcon, findsOneWidget);
      expect(tester.widget<SvgPicture>(rejectedIcon).width, isNull);
      expect(tester.getSize(rejectedIcon).width, closeTo(19.5, 0.01));
      expect(tester.getSize(rejectedIcon).height, closeTo(19.5, 0.01));
      expect(
        find.byKey(const Key('app-top-notification-close-icon')),
        findsOneWidget,
      );
      expect(tester.getTopLeft(find.byKey(markerKey)), markerBefore);

      await tester.pump(const Duration(seconds: 3));
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.byKey(notificationKey), findsNothing);
      expect(tester.getTopLeft(find.byKey(markerKey)), markerBefore);
    },
  );

  testWidgets('success overlay uses the exact Figma approved icon', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => AppTopNotification.show(
                context,
                key: const Key('success-top-notification'),
                title: 'Approved',
                subtitle: 'Request approved successfully.',
                tone: AppTopNotificationTone.success,
              ),
              child: const Text('Show success'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Show success'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final approvedIcon = find.byKey(
      const Key('app-top-notification-approved-icon'),
    );
    expect(approvedIcon, findsOneWidget);
    expect(tester.widget<SvgPicture>(approvedIcon).width, isNull);
    expect(tester.getSize(approvedIcon), const Size(30, 30));
    expect(
      find.byKey(const Key('app-top-notification-rejected-icon')),
      findsNothing,
    );

    // dismiss() slides it away, as ✕ does.
    AppTopNotification.dismiss();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 110));
    expect(approvedIcon, findsOneWidget);
    await tester.pump(const Duration(milliseconds: 200));
    expect(approvedIcon, findsNothing);
  });

  testWidgets('collection draft success uses the shared overlay', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => showCollectionDraftSavedNotification(context),
              child: const Text('Save draft'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Save draft'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      find.byKey(const Key('collection-draft-saved-notification')),
      findsOneWidget,
    );
    expect(find.text('Draft Saved!'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 250));

    expect(
      find.byKey(const Key('collection-draft-saved-notification')),
      findsNothing,
    );
  });

  testWidgets('snackbar helper always displays title and subtitle', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => AppSnackbar.error(
                context,
                message: 'Unable to save the task.',
              ),
              child: const Text('Show error'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Show error'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Error'), findsOneWidget);
    expect(find.text('Unable to save the task.'), findsOneWidget);
  });

  group('the one toast bar', () {
    late BuildContext page;

    Future<void> pumpPage(WidgetTester tester, {Size? size}) async {
      tester.view.physicalSize = size ?? const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              page = context;
              return const Scaffold();
            },
          ),
        ),
      );
    }

    void show(
      String subtitle, {
      String title = 'Expense Rejected!',
      AppTopNotificationTone tone = AppTopNotificationTone.error,
    }) => AppTopNotification.show(
      page,
      key: const Key('toast'),
      closeButtonKey: const Key('toast-close'),
      title: title,
      subtitle: subtitle,
      tone: tone,
    );

    double opacity(WidgetTester tester) => tester
        .widget<FadeTransition>(
          find.ancestor(
            of: find.byKey(const Key('toast')),
            matching: find.byType(FadeTransition),
          ),
        )
        .opacity
        .value;

    testWidgets('✕ slides it up and away, it does not just vanish', (
      tester,
    ) async {
      await pumpPage(tester);
      show('Request rejected.');
      await tester.pump();
      expect(opacity(tester), 0);
      await tester.pump(const Duration(milliseconds: 300));
      expect(opacity(tester), 1);
      final top = tester.getTopLeft(find.byKey(const Key('toast'))).dy;

      await tester.tap(find.byKey(const Key('toast-close')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 110));
      expect(find.text('Expense Rejected!'), findsOneWidget);
      expect(opacity(tester), inExclusiveRange(0, 1));
      expect(
        tester.getTopLeft(find.byKey(const Key('toast'))).dy,
        lessThan(top),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Expense Rejected!'), findsNothing);
    });

    testWidgets('a long error shows in full and drops the Dart prefix', (
      tester,
    ) async {
      const reason =
          'This ragpicker has an open collection. Complete or discard it '
          'before deactivating the ragpicker.';
      await pumpPage(tester, size: const Size(390, 844));
      show('Bad state: $reason');
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(reason), findsOneWidget);
      expect(
        tester
            .renderObject<RenderParagraph>(find.text(reason))
            .didExceedMaxLines,
        isFalse,
      );
      expect(tester.takeException(), isNull);
      AppTopNotification.dismiss();
      await tester.pumpAndSettle();
    });

    testWidgets('every tone has the same place, size and close button', (
      tester,
    ) async {
      for (final size in const [Size(375, 812), Size(1024, 1366)]) {
        await pumpPage(tester, size: size);
        final rects = <Rect>{};
        for (final tone in AppTopNotificationTone.values) {
          show('Saved.', tone: tone);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          rects.add(tester.getRect(find.byKey(const Key('toast'))));
          expect(
            tester.getSize(find.byKey(const Key('toast-close'))).shortestSide,
            greaterThanOrEqualTo(44),
          );
        }
        expect(rects, hasLength(1));
        // In the middle of a tablet, never edge to edge.
        expect(rects.single.center.dx, size.width / 2);
        expect(rects.single.width, lessThanOrEqualTo(AppLayout.popupMaxWidth));
        AppTopNotification.dismiss();
        await tester.pumpAndSettle();
      }
    });

    testWidgets('still shows when its screen closed in between', (
      tester,
    ) async {
      await pumpPage(tester);
      final overlay = AppTopNotification.overlayOf(page);
      await tester.pumpWidget(const SizedBox());
      // The whole app is gone: nothing to draw on, and no error.
      AppTopNotification.showOn(overlay, title: 'Saved', subtitle: 'Saved');
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  // Success and reject messages must look the same in every role, so no
  // screen may bring back the plain black bar.
  test('no screen in any project shows a plain SnackBar', () {
    final plain = RegExp(r'showSnackBar\(|[^A-Za-z]SnackBar\(');
    final found = [
      for (final root in const [
        'lib',
        'modules/pickup_supervisor/lib',
        'modules/iec_executive/lib',
      ])
        for (final file in Directory(root).listSync(recursive: true))
          if (file is File &&
              file.path.endsWith('.dart') &&
              plain.hasMatch(file.readAsStringSync()))
            file.path,
    ];
    expect(found, isEmpty);
  });

  test('every screen gives the toast its own title', () {
    final call = RegExp(r'AppSnackbar\.(error|success|show)\(');
    final found = [
      for (final root in const ['lib', 'modules/iec_executive/lib'])
        for (final file in Directory(root).listSync(recursive: true))
          if (file is File &&
              file.path.endsWith('.dart') &&
              // The style sample page.
              !file.path.endsWith('details_screen.dart'))
            for (final m in call.allMatches(file.readAsStringSync()))
              if (!file
                  .readAsStringSync()
                  .substring(m.end)
                  .split('message:')
                  .first
                  .contains('title:'))
                file.path,
    ];
    expect(found, isEmpty);
  });
}
