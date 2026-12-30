import 'dart:async';

import 'package:eerl_app/core/constants/app_constants.dart';
import 'package:eerl_app/core/logging/app_logger.dart';
import 'package:eerl_app/features/auth/data/auth_session_storage.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

/// The live signal (docs, 29 Dec 2026): one Socket.IO connection for the whole
/// app, whichever role is on screen, over which the server says only
/// "something changed". The app answers with its usual sync.
///
/// It is a hint: every other sync stays, and when the connection never opens
/// nothing breaks. Nothing is shown to the user and nothing is ever sent.
class LiveSignalService {
  LiveSignalService({
    String? origin,
    required this._accessToken,
    required this._sync,
    required this._endSession,
  }) : _origin = origin ?? Uri.parse(AppConstants.apiBaseUrl).origin;

  static final LiveSignalService instance = LiveSignalService(
    accessToken: AuthSessionStorage().getAccessToken,
    sync: () => BootstrapSyncService.instance.triggerBootstrap(
      trigger: BootstrapTrigger.liveSignal,
    ),
    endSession: BootstrapSyncService.instance.endSession,
  );

  static const path = '/api/v1/mobile/live/';

  /// The codes that mean the session is over, as a `401` from the API.
  static const sessionOverCodes = {
    'MISSING_TOKEN',
    'TOKEN_INVALID',
    'TOKEN_EXPIRED',
    'TOKEN_REVOKED',
  };

  /// The API's origin only: Socket.IO reads a path here as a namespace.
  final String _origin;
  final Future<String?> Function() _accessToken;
  final Future<void> Function() _sync;
  final Future<void> Function(String code, String message) _endSession;

  io.Socket? _socket;
  String? _socketToken;

  /// The token the server refused or ended: only a new sign-in connects again.
  String? _refusedToken;

  /// Counts connects and disconnects, so a connect still reading the token
  /// gives way to a disconnect (or a newer connect) that came after it.
  int _turn = 0;
  bool _inBackground = false;

  bool get isConnected => _socket?.connected ?? false;

  /// The app came to the foreground.
  Future<void> resume() {
    _inBackground = false;
    return connect();
  }

  /// The app went to the background.
  void pause() {
    _inBackground = true;
    disconnect();
  }

  /// Connects with the stored session. Does nothing without one, in the
  /// background, with a token the server refused, or when this token's
  /// connection is already there (the library reconnects it by itself).
  Future<void> connect() async {
    if (_inBackground) return;
    final turn = ++_turn;
    final token = (await _accessToken())?.trim() ?? '';
    if (turn != _turn) return;
    if (token.isEmpty) {
      _close();
      return;
    }
    if (token == _refusedToken) return;
    if (_socket != null && token == _socketToken) return;
    _close();

    final socket = io.io(
      _origin,
      io.OptionBuilder()
          .setPath(path)
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .disableAutoConnect()
          // A new sign-in never reuses the old connection and its token.
          .enableForceNew()
          .enableReconnection()
          .setReconnectionDelay(1000)
          .setReconnectionDelayMax(30000)
          .build(),
    );
    _socket = socket;
    _socketToken = token;

    // The first time and after every reconnect: pick up what was missed.
    socket.onConnect((_) => _signal(socket, 'connected'));
    socket.on('sync', (data) {
      _signal(socket, 'sync ${data is Map ? data['reason'] : ''}');
    });
    socket.on('session_ended', (data) => _over(socket, data));
    socket.onConnectError((error) {
      // Refused: {message, data: {code, message}}. Anything else is the
      // network: the library tries again by itself.
      if (error is Map) _over(socket, error['data']);
    });
    socket.connect();
  }

  /// Closes the connection: the background, sign-out, the end of a session.
  void disconnect() {
    _turn++;
    _close();
  }

  void _close() {
    // dispose, not close: it also removes the listeners.
    _socket?.dispose();
    _socket = null;
    _socketToken = null;
  }

  void _signal(io.Socket socket, String what) {
    if (!identical(socket, _socket)) return;
    AppLogger.diagnostic('LIVE_SIGNAL', what);
    // Its own queue: a signal during a sync is one more sync after it.
    unawaited(_sync());
  }

  void _over(io.Socket socket, Object? data) {
    if (!identical(socket, _socket) || data is! Map) return;
    final code = data['code'];
    if (code is! String) return;
    AppLogger.diagnostic('LIVE_SIGNAL', 'closed by the server: $code');
    // The docs: after a refusal the socket stays closed until the next
    // sign-in. Access switched off now sends the person to sign-in (the sync
    // below gets the same `403`), so a new token connects again.
    _refusedToken = _socketToken;
    disconnect();
    if (sessionOverCodes.contains(code)) {
      // Straight to login. A sync would not get there while something waits
      // in the outbox: it stops before `/bootstrap`, which answers the 401.
      unawaited(_endSession(code, '${data['message'] ?? ''}'));
    } else {
      // Suspended, or not set up for the app: `/bootstrap` answers the same
      // code, and what the app does for it takes over.
      unawaited(_sync());
    }
  }
}
