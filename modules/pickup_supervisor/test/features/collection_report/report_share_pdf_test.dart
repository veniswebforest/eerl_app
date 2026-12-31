import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/utils/file_sharer.dart';
import 'package:eerl_app/features/outbound/data/collection_report_service.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/collection_report/data/report_pdf_renderer.dart';
import 'package:pickup_supervisor/features/collection_report/model/collection_report_mock_data.dart';
import 'package:pickup_supervisor/features/collection_report/model/collection_report_models.dart';
import 'package:pickup_supervisor/features/collection_report/view/collection_report_pdf_screen.dart';

class _FakeService extends CollectionReportService {
  _FakeService(this.answer) : super(accessToken: () async => 'test-token');

  final Future<Uint8List> Function() answer;
  final asked = <(String, String)>[];

  @override
  Future<Uint8List> fetchPdf({required String from, required String to}) {
    asked.add((from, to));
    return answer();
  }
}

/// Report PDF shows the server's own PDF, and Share PDF shares that very file.
void main() {
  final pdf = Uint8List.fromList(ascii.encode('%PDF-1.7 report'));
  final button = find.byKey(const Key('report-share-pdf'));
  final launcher = FileSharer.launcher;
  // A 1 x 1 picture stands for a page: tests have no phone to draw with.
  final dot = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
  );
  final viewer = find.byKey(const Key('report-pdf-viewer'));
  final sample = find.text('Ecovision Environmental Resources LLP');
  final renderer = ReportPdfRenderer.renderer;
  final drawn = <Uint8List>[];
  final files = <String>[];
  final origins = <Rect?>[];

  setUp(() {
    drawn.clear();
    ReportPdfRenderer.renderer = (bytes) async {
      drawn.add(bytes);
      return [(bytes: dot, aspectRatio: 595 / 842)];
    };
    files.clear();
    origins.clear();
    FileSharer.launcher = (params) async {
      files.addAll(params.fileNameOverrides ?? const []);
      origins.add(params.sharePositionOrigin);
      expect(await params.files!.single.readAsBytes(), pdf);
      expect(params.files!.single.mimeType, 'application/pdf');
    };
  });
  tearDown(() {
    FileSharer.launcher = launcher;
    ReportPdfRenderer.renderer = renderer;
    CollectionReportService.testInstance = null;
  });

  Future<void> pump(
    WidgetTester tester, {
    bool signedIn = true,
    Size size = const Size(390, 844),
    Locale locale = const Locale('en'),
    bool settle = true,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    final screen = CollectionReportPdfScreen(
      period: ReportPeriod.week,
      data: CollectionReportMockData.forPeriod(ReportPeriod.week),
    );
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        locale: locale,
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale('en'), Locale('gu'), Locale('hi')],
        home: signedIn
            ? OutboundLiveScope(
                session: OutboundLiveSession.forTesting(
                  actor: const OutboundActor(id: 'u-1', name: 'Test'),
                  database: AppDatabase.instance,
                  clock: OutboundClock(),
                ),
                child: screen,
              )
            : screen,
      ),
    );
    settle ? await tester.pumpAndSettle() : await tester.pump();
  }

  for (final size in const [Size(320, 568), Size(390, 844), Size(1024, 768)]) {
    testWidgets('shows the server\'s PDF and shares that file at '
        '${size.width}', (tester) async {
      final service = _FakeService(() async => pdf);
      CollectionReportService.testInstance = service;
      await pump(tester, size: size);
      expect(drawn, [pdf]);
      expect(viewer, findsOneWidget);
      expect(find.text('Page 1 of 1 · pinch to zoom'), findsOneWidget);
      // The page drawn on the phone is only the design's sample.
      expect(sample, findsNothing);
      // The whole page fits, as an A4 sheet.
      final page = tester.getSize(find.byType(Image));
      expect(page.width / page.height, closeTo(595 / 842, 0.01));

      await tester.tap(button);
      await tester.pumpAndSettle();
      // Asked once: the file shown is the file shared.
      expect(service.asked, [('2026-10-16', '2026-10-22')]);
      expect(files, ['Collection-report_2026-10-16_to_2026-10-22.pdf']);
      // An iPad opens nothing without the button's place.
      expect(origins.single, tester.getRect(button));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('waits with a spinner; nothing to share until it came', (
    tester,
  ) async {
    final answer = Completer<Uint8List>();
    final service = _FakeService(() => answer.future);
    CollectionReportService.testInstance = service;
    await pump(tester, settle: false);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(button, warnIfMissed: false);
    await tester.pump();
    expect(files, isEmpty);
    answer.complete(pdf);
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(service.asked, hasLength(1));
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(files, hasLength(1));
  });

  testWidgets('left while it loads: nothing breaks', (tester) async {
    final answer = Completer<Uint8List>();
    CollectionReportService.testInstance = _FakeService(() => answer.future);
    await pump(tester, settle: false);
    await tester.pumpWidget(const SizedBox());
    answer.complete(pdf);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  for (final locale in const [Locale('en'), Locale('gu'), Locale('hi')]) {
    for (final reason in CollectionReportFailure.values) {
      testWidgets('${reason.name} in ${locale.languageCode}: says why', (
        tester,
      ) async {
        var fails = true;
        CollectionReportService.testInstance = _FakeService(
          () async => fails ? throw CollectionReportException(reason) : pdf,
        );
        await pump(tester, locale: locale, size: const Size(320, 568));
        expect(find.byKey(const Key('report-pdf-message')), findsOneWidget);
        if (locale.languageCode == 'en') {
          expect(
            find.textContaining(switch (reason) {
              CollectionReportFailure.offline => 'Needs a connection',
              CollectionReportFailure.invalidPeriod => '366 days',
              CollectionReportFailure.failed => 'could not be made',
            }),
            findsOneWidget,
          );
        }
        expect(viewer, findsNothing);
        await tester.tap(button, warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(files, isEmpty);

        final retry = find.byKey(const Key('report-pdf-retry'));
        if (reason == CollectionReportFailure.invalidPeriod) {
          expect(retry, findsNothing);
          return;
        }
        fails = false;
        await tester.tap(retry);
        await tester.pumpAndSettle();
        expect(viewer, findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('a PDF the phone cannot draw can still be shared', (
    tester,
  ) async {
    CollectionReportService.testInstance = _FakeService(() async => pdf);
    ReportPdfRenderer.renderer = (_) async => throw StateError('no');
    await pump(tester);
    expect(find.textContaining('could not show the PDF'), findsOneWidget);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(files, hasLength(1));
  });

  testWidgets('the design sample is never shared', (tester) async {
    final service = _FakeService(() async => pdf);
    CollectionReportService.testInstance = service;
    await pump(tester, signedIn: false);
    expect(sample, findsOneWidget);
    await tester.tap(button);
    await tester.pumpAndSettle(const Duration(seconds: 4));
    expect(service.asked, isEmpty);
    expect(files, isEmpty);
  });
}
