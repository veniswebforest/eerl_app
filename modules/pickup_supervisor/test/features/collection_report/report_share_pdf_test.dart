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

/// Share PDF opens the phone's share dialog with the server's PDF.
void main() {
  final pdf = Uint8List.fromList(ascii.encode('%PDF-1.7 report'));
  final button = find.byKey(const Key('report-share-pdf'));
  final launcher = FileSharer.launcher;
  final files = <String>[];
  final origins = <Rect?>[];

  setUp(() {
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
    CollectionReportService.testInstance = null;
  });

  Future<void> pump(
    WidgetTester tester, {
    bool signedIn = true,
    Size size = const Size(390, 844),
    Locale locale = const Locale('en'),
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
    await tester.pumpAndSettle();
  }

  for (final size in const [Size(320, 568), Size(390, 844), Size(1024, 768)]) {
    testWidgets('opens the share dialog at ${size.width}', (tester) async {
      final service = _FakeService(() async => pdf);
      CollectionReportService.testInstance = service;
      await pump(tester, size: size);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(service.asked, [('2026-10-16', '2026-10-22')]);
      expect(files, ['Collection-report_2026-10-16_to_2026-10-22.pdf']);
      // An iPad opens nothing without the button's place.
      expect(origins.single, tester.getRect(button));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('waits with a spinner and ignores a second tap', (tester) async {
    final answer = Completer<Uint8List>();
    final service = _FakeService(() => answer.future);
    CollectionReportService.testInstance = service;
    await pump(tester);
    await tester.tap(button);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(button, warnIfMissed: false);
    await tester.pump();
    expect(service.asked, hasLength(1));
    answer.complete(pdf);
    await tester.pumpAndSettle();
    expect(files, hasLength(1));
    expect(find.text('Share PDF'), findsOneWidget);
  });

  for (final (reason, message) in const [
    (CollectionReportFailure.offline, 'Needs a connection'),
    (CollectionReportFailure.invalidPeriod, '366 days'),
    (CollectionReportFailure.failed, 'could not be made'),
  ]) {
    testWidgets('${reason.name}: says why, and can be tried again', (
      tester,
    ) async {
      CollectionReportService.testInstance = _FakeService(
        () async => throw CollectionReportException(reason),
      );
      await pump(tester);
      await tester.tap(button);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Report Not Shared'), findsOneWidget);
      expect(find.textContaining(message), findsOneWidget);
      expect(files, isEmpty);
      expect(find.text('Share PDF'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 4));
    });
  }

  testWidgets('the design sample is never shared', (tester) async {
    final service = _FakeService(() async => pdf);
    CollectionReportService.testInstance = service;
    await pump(tester, signedIn: false);
    await tester.tap(button);
    await tester.pumpAndSettle(const Duration(seconds: 4));
    expect(service.asked, isEmpty);
    expect(files, isEmpty);
  });
}
