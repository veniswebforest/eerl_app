import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:eerl_app/core/constants/app_constants.dart';
import 'package:eerl_app/core/network/app_http_client.dart';
import 'package:eerl_app/features/auth/data/auth_session_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Why an online call of the Source app did not answer.
enum SourceRemoteFailure { offline, refused, failed }

class SourceRemoteException implements Exception {
  const SourceRemoteException(
    this.reason, {
    this.statusCode,
    this.code,
    this.message,
  });

  final SourceRemoteFailure reason;
  final int? statusCode;

  /// The server's `error.code` (e.g. `NO_IEC`, `UNKNOWN_AREA`).
  final String? code;

  /// The server's sentence, to show as it comes.
  final String? message;

  @override
  String toString() =>
      'SourceRemoteException(${reason.name}, $statusCode, $code)';
}

/// The Source (customer) app's online-only calls: nothing here is stored on
/// the phone (outbound SQLite doc, 4 Dec 2026).
///
/// * `GET /source/collection?period=today|yesterday|week|month|year`
/// * `PUT /source/recommendations/{id}`
class SourceRemoteService {
  SourceRemoteService({
    http.Client? client,
    Future<String?> Function()? accessToken,
  }) : _client = client ?? AppHttpClient.instance.client,
       _accessToken = accessToken ?? AuthSessionStorage().getAccessToken;

  /// Replaced in widget tests.
  @visibleForTesting
  static SourceRemoteService? testInstance;

  static SourceRemoteService get instance =>
      testInstance ?? SourceRemoteService();

  static const _timeout = Duration(seconds: 30);

  final http.Client _client;
  final Future<String?> Function() _accessToken;

  /// My collection for [period]: `{period, from, to, totalKg, pickups,
  /// previous, changePct, chart, byItem, milestones}`.
  Future<Map<String, Object?>> collection(String period) => _send(
    'GET',
    Uri.parse(
      '${AppConstants.apiBaseUrl}/mobile/source/collection',
    ).replace(queryParameters: {'period': period}),
  );

  /// Recommend a business. [id] is made by the app: a retry with the same
  /// id answers the saved one. Answers `{id, name, …, iec: {name, phone}}`.
  Future<Map<String, Object?>> recommend({
    required String id,
    required String name,
    required String contactPhone,
    required String areaId,
    String? contactName,
    String? categoryId,
    String? address,
    String? notes,
  }) => _send(
    'PUT',
    Uri.parse('${AppConstants.apiBaseUrl}/mobile/source/recommendations/$id'),
    body: {
      'name': name,
      'contactPhone': contactPhone,
      'areaId': areaId,
      'contactName': ?_filled(contactName),
      'categoryId': ?_filled(categoryId),
      'address': ?_filled(address),
      'notes': ?_filled(notes),
    },
  );

  static String? _filled(String? value) {
    final text = value?.trim() ?? '';
    return text.isEmpty ? null : text;
  }

  Future<Map<String, Object?>> _send(
    String method,
    Uri uri, {
    Map<String, Object?>? body,
  }) async {
    final token = await _accessToken();
    if (token == null || token.isEmpty) {
      throw const SourceRemoteException(SourceRemoteFailure.failed);
    }
    final headers = {
      'accept': 'application/json',
      'Authorization': 'Bearer $token',
      if (body != null) 'Content-Type': 'application/json',
    };
    final http.Response response;
    try {
      response =
          await (method == 'GET'
                  ? _client.get(uri, headers: headers)
                  : _client.put(uri, headers: headers, body: jsonEncode(body)))
              .timeout(_timeout);
    } on SocketException {
      throw const SourceRemoteException(SourceRemoteFailure.offline);
    } on TimeoutException {
      throw const SourceRemoteException(SourceRemoteFailure.offline);
    } on http.ClientException {
      throw const SourceRemoteException(SourceRemoteFailure.offline);
    }
    Object? decoded;
    try {
      decoded = response.body.isEmpty ? null : jsonDecode(response.body);
    } on FormatException {
      decoded = null;
    }
    final json = decoded is Map
        ? Map<String, Object?>.from(decoded)
        : const <String, Object?>{};
    final status = response.statusCode;
    if (status < 200 || status >= 300) {
      final error = json['error'];
      throw SourceRemoteException(
        status >= 400 && status < 500
            ? SourceRemoteFailure.refused
            : SourceRemoteFailure.failed,
        statusCode: status,
        code: error is Map ? error['code']?.toString() : null,
        message: error is Map ? error['message']?.toString() : null,
      );
    }
    final data = json['data'];
    return data is Map ? Map<String, Object?>.from(data) : json;
  }
}
