import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:eerl_app/core/constants/app_constants.dart';
import 'package:eerl_app/core/network/app_http_client.dart';
import 'package:eerl_app/features/auth/data/auth_session_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Why the report's PDF did not come.
enum CollectionReportFailure { offline, invalidPeriod, failed }

class CollectionReportException implements Exception {
  const CollectionReportException(this.reason, {this.statusCode});

  final CollectionReportFailure reason;
  final int? statusCode;

  @override
  String toString() =>
      'CollectionReportException(${reason.name}, statusCode: $statusCode)';
}

/// The Pickup Supervisor's collection report as the one-page A4 PDF the
/// server makes: `GET /collection-report?from=&to=&format=pdf`. Online only.
class CollectionReportService {
  CollectionReportService({
    http.Client? client,
    Future<String?> Function()? accessToken,
  }) : _client = client ?? AppHttpClient.instance.client,
       _accessToken = accessToken ?? AuthSessionStorage().getAccessToken;

  /// Replaced in widget tests.
  @visibleForTesting
  static CollectionReportService? testInstance;

  static CollectionReportService get instance =>
      testInstance ?? CollectionReportService();

  static const _timeout = Duration(seconds: 60);

  final http.Client _client;
  final Future<String?> Function() _accessToken;

  /// [from] and [to] are IST days, `YYYY-MM-DD`, at most 366 apart.
  Future<Uint8List> fetchPdf({required String from, required String to}) async {
    final token = await _accessToken();
    if (token == null || token.isEmpty) {
      throw const CollectionReportException(CollectionReportFailure.failed);
    }
    final uri = Uri.parse(
      '${AppConstants.apiBaseUrl}/mobile/collection-report',
    ).replace(queryParameters: {'from': from, 'to': to, 'format': 'pdf'});
    final http.Response response;
    try {
      response = await _client
          .get(
            uri,
            headers: {
              'accept': 'application/pdf, application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_timeout);
    } on SocketException {
      throw const CollectionReportException(CollectionReportFailure.offline);
    } on TimeoutException {
      throw const CollectionReportException(CollectionReportFailure.offline);
    } on http.ClientException {
      throw const CollectionReportException(CollectionReportFailure.offline);
    }
    final status = response.statusCode;
    if (status < 200 || status >= 300) {
      throw CollectionReportException(
        response.body.contains('INVALID_PERIOD')
            ? CollectionReportFailure.invalidPeriod
            : CollectionReportFailure.failed,
        statusCode: status,
      );
    }
    final bytes = response.bodyBytes;
    // Never share a JSON or HTML answer under a .pdf name.
    if (bytes.length < 5 ||
        ascii.decode(bytes.sublist(0, 5), allowInvalid: true) != '%PDF-') {
      throw CollectionReportException(
        CollectionReportFailure.failed,
        statusCode: status,
      );
    }
    return bytes;
  }
}
