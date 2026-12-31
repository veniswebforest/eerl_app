import 'dart:convert';
import 'dart:io';

import 'package:eerl_app/core/constants/app_constants.dart';
import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/network/app_http_client.dart';
import 'package:eerl_app/features/auth/data/auth_session_storage.dart';
import 'package:http/http.dart' as http;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/driver_labour/model/driver_labour_person.dart';

/// Drivers and labour of the supervisor's warehouses, from SQLite
/// (`warehouse_drivers`, `warehouse_labour`), with the route each is on.
class LiveDriverLabour {
  const LiveDriverLabour({required this.drivers, required this.labour});

  final List<DriverLabourPerson> drivers;
  final List<DriverLabourPerson> labour;

  List<DriverLabourPerson> of(DriverLabourKind kind) =>
      kind == DriverLabourKind.driver ? drivers : labour;

  static Future<LiveDriverLabour> load(OutboundLiveSession session) async {
    final q = session.queries;
    final routes = await q.activeRoutePeople();
    String? routeOf(String? id, String column) {
      if (id == null) return null;
      for (final r in routes) {
        if (r[column] == id) return r['name'] as String?;
      }
      return null;
    }

    DriverLabourPerson person(Map<String, Object?> row, DriverLabourKind kind) {
      final id =
          (kind == DriverLabourKind.driver ? row['user_id'] : row['id'])
              as String?;
      final phone = (row['phone'] as String?)?.trim();
      return DriverLabourPerson(
        id: id,
        kind: kind,
        name: row['name'] as String? ?? '',
        code: row['number'] as String? ?? '—',
        phone: phone == null || phone.isEmpty ? null : phone,
        altPhone: _text(row['alt_phone']),
        altPhoneRelation: _text(row['alt_phone_relation']),
        idNumber: (row['id_number'] as String?)?.trim().isNotEmpty == true
            ? row['id_number']! as String
            : '—',
        // The server does not send when a person was added.
        dateTime: '—',
        warehouse: row['warehouse_name'] as String?,
        warehouseId: row['warehouse_id'] as String?,
        active: row['is_active'] != 0,
        inUseRoute: routeOf(
          id,
          kind == DriverLabourKind.driver ? 'driver_id' : 'labour_id',
        ),
        photoUrl: row['photo_url'] as String?,
        idProofUrl: row['id_proof_url'] as String?,
      );
    }

    return LiveDriverLabour(
      drivers: [
        for (final r in await q.driverDirectory())
          person(r, DriverLabourKind.driver),
      ],
      labour: [
        for (final r in await q.labourDirectory())
          person(r, DriverLabourKind.labour),
      ],
    );
  }
}

String? _text(Object? value) {
  final text = (value as String?)?.trim() ?? '';
  return text.isEmpty ? null : text;
}

/// A refused online call, in the server's words.
class WarehousePersonException implements Exception {
  const WarehousePersonException(
    this.message, {
    this.code,
    this.field,
    this.details = const [],
  });

  final String message;

  /// The server's error code, e.g. `IN_USE`, `PHONE_IN_USE`, `DUPLICATE_NAME`.
  final String? code;

  /// The field it is about (`error.details[0].field`), e.g. `altPhone`.
  final String? field;

  /// `IN_USE`: the routes the person is on.
  final List<String> details;

  @override
  String toString() => message;
}

/// Add, edit, deactivate and reactivate a driver or labourer: online calls,
/// not queued (outbound doc, Pickup Supervisor writes · Drivers and labour).
/// The lists come back through the next sync.
class WarehousePersonApi {
  WarehousePersonApi({http.Client? client, Future<String?> Function()? token})
    : _client = client ?? AppHttpClient.instance.client,
      _token = token ?? AuthSessionStorage().getAccessToken;

  /// How the screens get the client; widget tests replace it.
  static WarehousePersonApi Function() create = WarehousePersonApi.new;

  final http.Client _client;
  final Future<String?> Function() _token;

  static const _timeout = Duration(seconds: 30);

  static String _base(DriverLabourKind kind) => kind == DriverLabourKind.driver
      ? 'warehouse-drivers'
      : 'warehouse-labour';

  Future<Map<String, String>> _headers() async {
    final token = await _token();
    if (token == null || token.trim().isEmpty) {
      throw const WarehousePersonException('Sign in again to continue.');
    }
    return {
      'accept': 'application/json',
      'content-type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Uri _uri(String path) => Uri.parse('${AppConstants.apiBaseUrl}/mobile$path');

  Future<Map<String, Object?>> _call(
    String method,
    String path,
    Map<String, Object?>? body,
  ) async {
    final http.Response response;
    try {
      final request = http.Request(method, _uri(path))
        ..headers.addAll(await _headers());
      if (body != null) request.body = jsonEncode(body);
      response = await http.Response.fromStream(
        await _client.send(request).timeout(_timeout),
      );
    } on WarehousePersonException {
      rethrow;
    } catch (_) {
      throw const WarehousePersonException(
        'Needs a connection. Try again when online.',
      );
    }
    final decoded = response.body.isEmpty
        ? const <String, Object?>{}
        : (jsonDecode(response.body) as Map?)?.cast<String, Object?>() ??
              const {};
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }
    final error = decoded['error'] is Map
        ? (decoded['error']! as Map).cast<String, Object?>()
        : decoded;
    final code = error['code']?.toString();
    final message = (error['message'] ?? code)?.toString();
    throw WarehousePersonException(
      message ?? 'Could not save (HTTP ${response.statusCode}).',
      code: code,
      field: _field(error['details']),
      details: _names(error['details']),
    );
  }

  static String? _field(Object? details) => switch (details) {
    [{'field': final String field}, ...] => field,
    _ => null,
  };

  /// `details` as names: a list of names or of `{name}` maps, or a map
  /// holding `routes`.
  static List<String> _names(Object? details) {
    final list = details is Map
        ? (details['routes'] ?? details['items'])
        : details;
    if (list is! List) return const [];
    return [
      for (final item in list)
        if (item is Map && item['name'] != null)
          '${item['name']}'
        else if (item is String)
          item,
    ];
  }

  /// Uploads a photo (`WAREHOUSE_PERSON`) and returns its file URL.
  Future<String> uploadPhoto(String localPath) async {
    final file = File(localPath);
    if (!await file.exists()) {
      throw const WarehousePersonException('The photo is no longer there.');
    }
    final type = localPath.toLowerCase().endsWith('.png')
        ? 'image/png'
        : 'image/jpeg';
    final batch = await _call('POST', '/uploads/batch', {
      'photos': [
        {
          'purpose': 'WAREHOUSE_PERSON',
          'contentType': type,
          'sizeBytes': await file.length(),
        },
      ],
    });
    final data = batch['data'];
    final raw = data is Map
        ? (data['items'] ?? data['uploads'] ?? data['files'])
        : (batch['items'] ?? batch['uploads'] ?? batch['files']);
    final first = raw is List && raw.isNotEmpty && raw.first is Map
        ? (raw.first as Map).cast<String, Object?>()
        : null;
    final uploadUrl = (first?['uploadUrl'] ?? first?['upload_url'])?.toString();
    final fileUrl = (first?['fileUrl'] ?? first?['file_url'])?.toString();
    if (uploadUrl == null || fileUrl == null) {
      throw const WarehousePersonException('Could not upload the photo.');
    }
    // Streamed, as the outbox sends photos: the file is never read as text.
    try {
      final request = http.StreamedRequest('PUT', Uri.parse(uploadUrl))
        ..headers['content-type'] = type
        ..contentLength = await file.length();
      final response = _client.send(request).timeout(_timeout);
      await file.openRead().pipe(request.sink);
      final put = await response;
      await put.stream.drain<void>();
      if (put.statusCode < 200 || put.statusCode >= 300) {
        throw const WarehousePersonException('Could not upload the photo.');
      }
    } on WarehousePersonException {
      rethrow;
    } catch (_) {
      throw const WarehousePersonException('Could not upload the photo.');
    }
    return fileUrl;
  }

  /// `PUT /warehouse-drivers/{id}` or `/warehouse-labour/{id}`. A key left
  /// out keeps what is saved; an empty [phone] or [altPhone] removes it (a
  /// labourer's only).
  Future<void> save({
    required DriverLabourKind kind,
    required String id,
    required String warehouseId,
    required String name,
    String? phone,
    String? altPhone,
    String? altPhoneRelation,
    String? idNumber,
    String? photoUrl,
    String? idProofUrl,
  }) => _call('PUT', '/${_base(kind)}/$id', {
    'warehouseId': warehouseId,
    'name': name,
    'phone': ?phone,
    'altPhone': ?altPhone,
    'altPhoneRelation': ?altPhoneRelation,
    'idNumber': ?idNumber,
    'photoUrl': ?photoUrl,
    'idProofUrl': ?idProofUrl,
  });

  /// `POST …/deactivate` or `/activate`: a driver's names the warehouse, a
  /// labourer's takes no body.
  Future<void> setActive({
    required DriverLabourKind kind,
    required String id,
    required String warehouseId,
    required bool active,
  }) async {
    await _call(
      'POST',
      '/${_base(kind)}/$id/${active ? 'activate' : 'deactivate'}',
      kind == DriverLabourKind.driver ? {'warehouseId': warehouseId} : null,
    );
    // The lists show the change at once; the next sync confirms it.
    try {
      await AppDatabase.instance.rawUpdate(
        kind == DriverLabourKind.driver
            ? 'UPDATE warehouse_drivers SET is_active = ? '
                  'WHERE user_id = ? AND warehouse_id = ?'
            : 'UPDATE warehouse_labour SET is_active = ? WHERE id = ?',
        [
          if (active) 1 else 0,
          id,
          if (kind == DriverLabourKind.driver) warehouseId,
        ],
      );
    } catch (_) {
      // The sync brings it anyway.
    }
  }
}
