import 'dart:convert';

import 'package:eerl_app/core/constants/app_constants.dart';
import 'package:eerl_app/core/network/app_http_client.dart';
import 'package:eerl_app/features/auth/data/auth_session_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Who the server says is free for a trip: the ids it listed. Null when it
/// did not send that list.
class FreeStaff {
  const FreeStaff({this.driverIds, this.labourIds});

  final Set<String>? driverIds;
  final Set<String>? labourIds;
}

/// `GET /pickup-trips/{id}/free-staff` (outbound doc, Change Driver or
/// Labour): the warehouse's active drivers and labour not on another trip
/// that day and shift, the trip's own team included. Unlike the phone it
/// sees other supervisors' trips. Nothing here is stored.
class FreeStaffService {
  FreeStaffService({
    http.Client? client,
    Future<String?> Function()? accessToken,
  }) : _client = client ?? AppHttpClient.instance.client,
       _accessToken = accessToken ?? AuthSessionStorage().getAccessToken;

  /// Replaced in widget tests.
  @visibleForTesting
  static FreeStaffService? testInstance;

  static FreeStaffService get instance => testInstance ?? FreeStaffService();

  static const _timeout = Duration(seconds: 15);

  final http.Client _client;
  final Future<String?> Function() _accessToken;

  /// Null when it cannot be had (offline, refused, not understood): the
  /// screen then keeps what the phone knows.
  Future<FreeStaff?> fetch(String tripId) async {
    try {
      final token = await _accessToken();
      if (token == null || token.isEmpty) return null;
      final response = await _client
          .get(
            Uri.parse(
              '${AppConstants.apiBaseUrl}/mobile/pickup-trips/$tripId/free-staff',
            ),
            headers: {
              'accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_timeout);
      if (response.statusCode != 200) return null;
      final json = jsonDecode(response.body);
      final data = json is Map ? json['data'] ?? json : null;
      if (data is! Map) return null;
      return FreeStaff(
        driverIds: _ids(data['drivers']),
        labourIds: _ids(data['labour'] ?? data['labourers']),
      );
    } catch (_) {
      return null;
    }
  }

  /// A driver is known by their user id, a labourer by the row's own.
  static Set<String>? _ids(Object? list) => list is! List
      ? null
      : {
          for (final row in list)
            if (row is Map)
              for (final key in const ['userId', 'user_id', 'id'])
                if (row[key] case final String id) id,
        };
}
