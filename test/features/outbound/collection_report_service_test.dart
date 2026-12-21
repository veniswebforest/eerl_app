import 'dart:convert';
import 'dart:io';

import 'package:eerl_app/features/outbound/data/collection_report_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  CollectionReportService service(MockClientHandler handler) =>
      CollectionReportService(
        client: MockClient(handler),
        accessToken: () async => 'test-token',
      );
  Matcher fails(CollectionReportFailure reason) => throwsA(
    isA<CollectionReportException>().having((e) => e.reason, 'reason', reason),
  );
  Future<void> fetch(MockClientHandler handler) =>
      service(handler).fetchPdf(from: '2026-10-16', to: '2026-10-22');

  test('asks for the PDF of the days shown and returns its bytes', () async {
    late http.Request sent;
    final pdf = ascii.encode('%PDF-1.7 report');
    final bytes = await service((request) async {
      sent = request;
      return http.Response.bytes(
        pdf,
        200,
        headers: {'content-type': 'application/pdf'},
      );
    }).fetchPdf(from: '2026-10-16', to: '2026-10-22');
    expect(bytes, pdf);
    expect(sent.method, 'GET');
    expect(sent.url.path, endsWith('/mobile/collection-report'));
    expect(sent.url.queryParameters, {
      'from': '2026-10-16',
      'to': '2026-10-22',
      'format': 'pdf',
    });
    expect(sent.headers['Authorization'], 'Bearer test-token');
  });

  test('says why there is no PDF', () async {
    await expectLater(
      fetch((_) async => throw const SocketException('offline')),
      fails(CollectionReportFailure.offline),
    );
    await expectLater(
      fetch(
        (_) async => http.Response('{"error":{"code":"INVALID_PERIOD"}}', 422),
      ),
      fails(CollectionReportFailure.invalidPeriod),
    );
    await expectLater(
      fetch((_) async => http.Response('{}', 500)),
      fails(CollectionReportFailure.failed),
    );
    // A JSON answer never leaves the phone under a .pdf name.
    await expectLater(
      fetch((_) async => http.Response('{"totals":{}}', 200)),
      fails(CollectionReportFailure.failed),
    );
  });
}
