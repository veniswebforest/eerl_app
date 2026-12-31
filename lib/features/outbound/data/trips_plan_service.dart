import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:eerl_app/core/constants/app_constants.dart';
import 'package:eerl_app/core/network/app_http_client.dart';
import 'package:eerl_app/features/auth/data/auth_session_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Why the plan did not come.
enum TripsPlanFailure { offline, invalidPeriod, failed }

class TripsPlanException implements Exception {
  const TripsPlanException(this.reason, {this.statusCode});

  final TripsPlanFailure reason;
  final int? statusCode;

  @override
  String toString() =>
      'TripsPlanException(${reason.name}, statusCode: $statusCode)';
}

/// The Pickup Supervisor's trips plan beyond tomorrow:
/// `GET /trips-plan?from=&to=` (outbound SQLite doc, Online only). Nothing
/// here is stored on the phone.
class TripsPlanService {
  TripsPlanService({
    http.Client? client,
    Future<String?> Function()? accessToken,
  }) : _client = client ?? AppHttpClient.instance.client,
       _accessToken = accessToken ?? AuthSessionStorage().getAccessToken;

  /// Replaced in widget tests.
  @visibleForTesting
  static TripsPlanService? testInstance;

  static TripsPlanService get instance => testInstance ?? TripsPlanService();

  static const _timeout = Duration(seconds: 30);

  /// How far ahead the server plans: `to` at most this many days from today.
  static const horizonDays = 14;

  final http.Client _client;
  final Future<String?> Function() _accessToken;

  /// The days [from] to [to] (IST, `YYYY-MM-DD`), each `{date, totals,
  /// holidays, trips}`.
  Future<List<Map<String, Object?>>> fetchDays({
    required String from,
    required String to,
  }) async {
    final token = await _accessToken();
    if (token == null || token.isEmpty) {
      throw const TripsPlanException(TripsPlanFailure.failed);
    }
    final uri = Uri.parse(
      '${AppConstants.apiBaseUrl}/mobile/trips-plan',
    ).replace(queryParameters: {'from': from, 'to': to});
    final http.Response response;
    try {
      response = await _client
          .get(
            uri,
            headers: {
              'accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_timeout);
    } on SocketException {
      throw const TripsPlanException(TripsPlanFailure.offline);
    } on TimeoutException {
      throw const TripsPlanException(TripsPlanFailure.offline);
    } on http.ClientException {
      throw const TripsPlanException(TripsPlanFailure.offline);
    }
    final status = response.statusCode;
    if (status < 200 || status >= 300) {
      throw TripsPlanException(
        response.body.contains('INVALID_PERIOD')
            ? TripsPlanFailure.invalidPeriod
            : TripsPlanFailure.failed,
        statusCode: status,
      );
    }
    Object? json;
    try {
      json = jsonDecode(response.body);
    } on FormatException {
      json = null;
    }
    // `{data: {days: […]}}`, or the days themselves under `data`.
    final data = json is Map ? json['data'] ?? json : json;
    final days = data is Map ? data['days'] : data;
    if (days is! List) {
      throw TripsPlanException(TripsPlanFailure.failed, statusCode: status);
    }
    return [
      for (final day in days)
        if (day is Map) Map<String, Object?>.from(day),
    ];
  }
}
