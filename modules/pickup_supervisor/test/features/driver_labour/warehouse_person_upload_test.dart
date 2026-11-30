import 'dart:convert';
import 'dart:io';

import 'package:eerl_app/core/network/app_http_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pickup_supervisor/features/driver_labour/data/driver_labour_live_data.dart';

/// A driver's photo is binary (not UTF-8): uploading it through the app's
/// logging HTTP client must not throw, and the file goes up as it is.
void main() {
  test('uploads a binary photo through the logging client', () async {
    final dir = await Directory.systemTemp.createTemp('person_upload');
    addTearDown(() => dir.delete(recursive: true));
    // JPEG starts with 0xFF 0xD8: invalid UTF-8 at offset 0.
    final bytes = [0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10, 0x80, 0x81];
    final photo = File('${dir.path}/photo.jpg')..writeAsBytesSync(bytes);

    List<int>? uploaded;
    final server = MockClient((request) async {
      if (request.url.path.endsWith('/uploads/batch')) {
        return http.Response(
          jsonEncode({
            'data': {
              'items': [
                {
                  'uploadUrl': 'https://files.example/put/1',
                  'fileUrl': 'https://files.example/1.jpg',
                },
              ],
            },
          }),
          200,
        );
      }
      uploaded = request.bodyBytes;
      return http.Response('', 200);
    });
    final api = WarehousePersonApi(
      client: ApiLoggingHttpClient(server),
      token: () async => 'token',
    );

    final url = await api.uploadPhoto(photo.path);

    expect(url, 'https://files.example/1.jpg');
    expect(uploaded, bytes);
  });
}
