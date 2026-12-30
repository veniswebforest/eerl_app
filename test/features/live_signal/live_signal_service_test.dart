import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:eerl_app/core/constants/app_constants.dart';
import 'package:eerl_app/features/live_signal/service/live_signal_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// A small Socket.IO 4 server on this machine, so the real client is tested:
/// the path, the transport, the token and the events.
class _Server {
  _Server._(this._http);

  final HttpServer _http;
  final requests = <Uri>[];
  final headers = <String?>[];
  final tokens = <Object?>[];
  final received = <String>[];
  final open = <WebSocket>[];

  /// When set, a connection is refused with this code.
  String? refuseWith;

  static Future<_Server> start() async {
    final server = _Server._(
      await HttpServer.bind(InternetAddress.loopbackIPv4, 0),
    );
    server._http.listen(server._accept);
    return server;
  }

  String get origin => 'http://127.0.0.1:${_http.port}';

  Future<void> _accept(HttpRequest request) async {
    requests.add(request.uri);
    headers.add(request.headers.value('authorization'));
    final socket = await WebSocketTransformer.upgrade(request);
    open.add(socket);
    socket.add(
      '0${jsonEncode({'sid': 's${requests.length}', 'upgrades': <String>[], 'pingInterval': 25000, 'pingTimeout': 20000, 'maxPayload': 1000000})}',
    );
    socket.listen((data) {
      final text = '$data';
      if (text.startsWith('40')) {
        tokens.add((jsonDecode(text.substring(2)) as Map)['token']);
        final code = refuseWith;
        socket.add(
          code == null
              ? '40{"sid":"c${requests.length}"}'
              : '44${jsonEncode({
                  'message': 'refused',
                  'data': {'code': code, 'message': 'Refused: $code'},
                })}',
        );
      } else if (text != '3') {
        received.add(text);
      }
    }, onDone: () => open.remove(socket));
  }

  void emit(String event, Object? data) =>
      open.last.add('42${jsonEncode([event, data])}');

  Future<void> stop() => _http.close(force: true);
}

Future<void> _until(bool Function() done, {int seconds = 5}) async {
  final end = DateTime.now().add(Duration(seconds: seconds));
  while (!done()) {
    if (DateTime.now().isAfter(end)) fail('Timed out waiting');
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

/// Long enough for a wrong extra call to show itself.
Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 250));

void main() {
  late _Server server;
  late LiveSignalService live;
  late String? token;
  late int syncs;
  late List<(String, String)> ended;

  setUp(() async {
    server = await _Server.start();
    token = 'token-1';
    syncs = 0;
    ended = [];
    live = LiveSignalService(
      origin: server.origin,
      accessToken: () async => token,
      sync: () async => syncs++,
      endSession: (code, message) async => ended.add((code, message)),
    );
  });

  tearDown(() async {
    live.disconnect();
    await server.stop();
  });

  Future<void> connected() async {
    await live.connect();
    await _until(() => live.isConnected && syncs == 1);
  }

  test('connects as the docs say and syncs once connected', () async {
    await connected();

    final uri = server.requests.single;
    expect(uri.path, LiveSignalService.path);
    expect(uri.queryParameters['transport'], 'websocket');
    expect(uri.queryParameters['EIO'], '4');
    // The token goes in `auth`, never in the address or a header.
    expect(server.tokens, ['token-1']);
    expect('$uri', isNot(contains('token-1')));
    expect(server.headers.single, isNull);
    expect(
      Uri.parse(AppConstants.apiBaseUrl).origin,
      'https://api.eco-vision.in',
    );
  });

  test(
    'every sync reason syncs; other events do not; nothing is sent',
    () async {
      await connected();
      for (final reason in ['RECORDS', 'NOTIFICATION', 'REFERENCE', 'SCOPE']) {
        server.emit('sync', {
          'reason': reason,
          'at': '2026-12-29T10:15:02.000Z',
        });
      }
      server.emit('something_new', {'a': 1});
      await _until(() => syncs == 5);
      await _settle();

      expect(syncs, 5);
      expect(ended, isEmpty);
      expect(server.received, isEmpty);
    },
  );

  test('a second connect keeps the one connection', () async {
    await connected();
    await live.connect();
    await live.resume();
    await _settle();

    expect(server.requests, hasLength(1));
    expect(syncs, 1);
  });

  test('without a session nothing connects', () async {
    token = null;
    await live.connect();
    await _settle();

    expect(server.requests, isEmpty);
  });

  test('the background closes it, the foreground connects and syncs', () async {
    await connected();
    live.pause();
    await _until(() => server.open.isEmpty);
    // A sync that ends in the background does not connect it again.
    await live.connect();
    await _settle();
    expect(server.requests, hasLength(1));

    await live.resume();
    await _until(() => syncs == 2);
    expect(server.requests, hasLength(2));
  });

  test(
    'sign-out while the token is still being read does not connect',
    () async {
      final reading = Completer<String?>();
      final slow = LiveSignalService(
        origin: server.origin,
        accessToken: () => reading.future,
        sync: () async => syncs++,
        endSession: (_, _) async {},
      );
      final connecting = slow.connect();
      slow.disconnect();
      reading.complete('token-1');
      await connecting;
      await _settle();

      expect(server.requests, isEmpty);
    },
  );

  test('a dropped connection comes back by itself and syncs', () async {
    await connected();
    await server.open.single.close();
    await _until(() => syncs == 2, seconds: 8);

    expect(server.requests, hasLength(2));
    expect(ended, isEmpty);
  });

  test('a server that is away ends nothing', () async {
    await server.stop();
    await live.connect();
    await _settle();

    expect(ended, isEmpty);
    expect(syncs, 0);
  });

  for (final code in LiveSignalService.sessionOverCodes) {
    test('refused with $code: the session ends, no second try', () async {
      server.refuseWith = code;
      await live.connect();
      await _until(() => ended.isNotEmpty);
      expect(ended, [(code, 'Refused: $code')]);
      expect(syncs, 0);

      // The same token never tries again; a new sign-in does.
      await live.resume();
      await _settle();
      expect(server.requests, hasLength(1));
      server.refuseWith = null;
      token = 'token-2';
      await live.connect();
      await _until(() => syncs == 1);
      expect(server.tokens, ['token-1', 'token-2']);
    });
  }

  test('session_ended closes it and ends the session', () async {
    await connected();
    server.emit('session_ended', {'code': 'TOKEN_REVOKED', 'message': 'Bye'});
    await _until(() => ended.isNotEmpty && server.open.isEmpty);

    expect(ended, [('TOKEN_REVOKED', 'Bye')]);
    expect(live.isConnected, isFalse);
    expect(syncs, 1);
  });

  for (final code in ['ACCOUNT_SUSPENDED', 'NO_CENTER_ASSIGNED', 'FORBIDDEN']) {
    test(
      '$code runs one sync for the API to answer, then stays closed',
      () async {
        await connected();
        server.emit('session_ended', {'code': code, 'message': ''});
        await _until(() => syncs == 2 && server.open.isEmpty);
        await live.connect();
        await _settle();

        expect(ended, isEmpty);
        expect(syncs, 2);
        expect(server.requests, hasLength(1));
      },
    );
  }
}
