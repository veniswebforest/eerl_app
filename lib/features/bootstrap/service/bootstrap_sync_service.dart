import 'dart:async';
import 'dart:io';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/database_tables.dart';
import 'package:eerl_app/core/network/internet_connectivity_service.dart';
import 'package:eerl_app/features/auth/data/auth_session_storage.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_remote_service.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_repository.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_log.dart';
import 'package:eerl_app/features/bootstrap/service/item_image_cache_service.dart';
import 'package:eerl_app/features/bootstrap/service/outgoing_sync_service.dart';
import 'package:flutter/foundation.dart';

enum BootstrapTrigger {
  initialLogin,
  appOpen,
  appResume,
  reconnect,
  localMutation,
  outboxFinished,
  pullToRefresh,

  /// The server said over the live signal that something changed.
  liveSignal,
}

/// Why the phone does not have the server's latest data: the last download
/// failed. [message] is the server's own sentence when it refused the person
/// ("Udhna Transfer Station is closed for now…"), else null.
class DownloadProblem {
  const DownloadProblem({this.message});

  final String? message;
}

class BootstrapSyncService extends ChangeNotifier {
  BootstrapSyncService._({
    required this._gateway,
    required this._database,
    required this._applier,
    required this._itemImageCache,
    required this._accessTokenProvider,
    required this._onSessionExpired,
    required this._internetAccessChecker,
    required this._beforeBootstrap,
    this._outboxSessionRefusal,
  });

  factory BootstrapSyncService.forTesting({
    required BootstrapGateway gateway,
    AppDatabase? database,
    BootstrapDatabaseApplier? applier,
    ItemImageCacheService? itemImageCache,
    required Future<String?> Function() accessTokenProvider,
    Future<void> Function()? onSessionExpired,
    Future<bool> Function()? internetAccessChecker,
    Future<void> Function()? beforeBootstrap,
    BootstrapApiException? Function()? outboxSessionRefusal,
  }) {
    final resolvedDatabase = database ?? AppDatabase.instance;
    return BootstrapSyncService._(
      gateway: gateway,
      database: resolvedDatabase,
      applier: applier ?? BootstrapDatabaseApplier(database: resolvedDatabase),
      itemImageCache:
          itemImageCache ?? ItemImageCacheService(database: resolvedDatabase),
      accessTokenProvider: accessTokenProvider,
      onSessionExpired: onSessionExpired ?? () async {},
      internetAccessChecker: internetAccessChecker ?? () async => true,
      beforeBootstrap: beforeBootstrap ?? () async {},
      outboxSessionRefusal: outboxSessionRefusal,
    );
  }

  static final BootstrapSyncService instance = BootstrapSyncService._(
    gateway: BootstrapRepository(),
    database: AppDatabase.instance,
    applier: BootstrapDatabaseApplier(),
    itemImageCache: ItemImageCacheService.instance,
    accessTokenProvider: AuthSessionStorage().getAccessToken,
    onSessionExpired: AuthSessionStorage().clearSession,
    internetAccessChecker:
        InternetConnectivityService.instance.hasInternetAccess,
    beforeBootstrap: OutgoingSyncService.instance.drainBeforeBootstrap,
    outboxSessionRefusal: () => OutgoingSyncService.instance.sessionRefusal,
  );

  static const _maximumPagesPerRun = 100;

  final BootstrapGateway _gateway;
  final AppDatabase _database;
  final BootstrapDatabaseApplier _applier;
  final ItemImageCacheService _itemImageCache;
  final Future<String?> Function() _accessTokenProvider;
  final Future<void> Function() _onSessionExpired;
  // Nullable so a singleton retained across Flutter hot reload can safely
  // fall back when this field did not exist on the original instance.
  final Future<bool> Function()? _internetAccessChecker;
  final Future<void> Function() _beforeBootstrap;

  /// The `401` or "access switched off" the server gave to a queued change
  /// in the drain just done, if any. Nullable: see the note above.
  final BootstrapApiException? Function()? _outboxSessionRefusal;

  /// Why the session ended, for the sign-in screen to show once: the
  /// server's own words, or empty when it only said the session is over.
  /// Null: nothing to say.
  String? _sessionEndMessage;
  Future<void>? _activeRun;
  bool _running = false;
  bool _runAgain = false;
  bool _disposed = false;
  bool _isSyncing = false;
  int _pageNumber = 0;
  int _revision = 0;
  Object? _lastError;
  DownloadProblem? _downloadProblem;

  bool get isSyncing => _isSyncing;
  int get pageNumber => _pageNumber;
  int get revision => _revision;
  Object? get lastError => _lastError;

  /// Set when a download fails and kept until one succeeds, also while the
  /// next try runs: "Data Already Synced" would not be true meanwhile. Null
  /// when the session ended (sign-in says why then).
  DownloadProblem? get downloadProblem => _downloadProblem;
  bool get sessionExpired =>
      _lastError is BootstrapApiException &&
      (_lastError as BootstrapApiException).endsSession;

  /// Why the app went to sign-in, given once: the server's sentence ("Your
  /// phone app access is switched off…"), empty when the session simply
  /// ended, null when there is nothing to say.
  String? takeSessionEndMessage() {
    final message = _sessionEndMessage;
    _sessionEndMessage = null;
    return message;
  }

  Future<void> triggerBootstrap({required BootstrapTrigger trigger}) {
    _log('Trigger received: ${trigger.name}');
    if (_running) {
      _runAgain = true;
      _log('Sync already running; queued one additional run');
      return _activeRun ?? Future<void>.value();
    }

    final run = _runQueued(trigger);
    _activeRun = run;
    return run;
  }

  Future<void> triggerAfterOutboxFinished() {
    return triggerBootstrap(trigger: BootstrapTrigger.outboxFinished);
  }

  /// Starts the outgoing queue after a local transaction has committed.
  ///
  /// The configured outgoing sync uploads blocking photos first, sends the
  /// queued API request, and then Bootstrap refreshes the local server state.
  Future<void> triggerAfterLocalMutation() {
    return triggerBootstrap(trigger: BootstrapTrigger.localMutation);
  }

  /// The server ended the session outside a `/bootstrap` (the live signal):
  /// the same as its `401`. The session is cleared, [sessionExpired] turns
  /// true and the app goes to login; SQLite and the outbox stay.
  Future<void> endSession(String code, String message) async {
    await _onSessionExpired();
    _sessionEndMessage = message.trim();
    _lastError = BootstrapApiException(
      message: message,
      code: code,
      statusCode: 401,
    );
    if (!_disposed) notifyListeners();
  }

  Future<void> _runQueued(BootstrapTrigger initialTrigger) async {
    _running = true;
    var trigger = initialTrigger;
    try {
      do {
        _runAgain = false;
        _setSyncState(syncing: true, page: 0, error: null);
        try {
          final bootstrapCompleted = await _performBootstrap(trigger);
          if (bootstrapCompleted) {
            _revision++;
            _downloadProblem = null;
            _log('Bootstrap finished');
          }
        } catch (error) {
          _lastError = error;
          _downloadProblem = _problemOf(error);
          // A `401`, or the office switched the account or its phone
          // access off (the docs, 1 Dec 2026): show the server's message,
          // keep the outbox, go to sign-in.
          if (error is BootstrapApiException && error.endsSession) {
            final message = error.message.trim();
            _sessionEndMessage = error.isAccessOff ? message : '';
            await _onSessionExpired();
          }
          BootstrapLog.error('Bootstrap stopped safely: $error');
        } finally {
          _setSyncState(syncing: false, page: _pageNumber);
        }
        trigger = BootstrapTrigger.outboxFinished;
      } while (_runAgain);
    } finally {
      _running = false;
      _activeRun = null;
    }
  }

  static DownloadProblem? _problemOf(Object error) {
    if (error is! BootstrapApiException) return const DownloadProblem();
    if (error.endsSession) return null;
    final message = error.message.trim();
    // A person who may not use the app now: no centre or warehouse, a closed
    // centre, no permission. Anything else is said in the app's own words.
    final refused = const {403, 409}.contains(error.statusCode);
    return DownloadProblem(
      message: refused && message.isNotEmpty ? message : null,
    );
  }

  Future<bool> _performBootstrap(BootstrapTrigger trigger) async {
    if (!await _hasInternetAccess()) {
      _log('Skipped ${trigger.name}: internet is unavailable');
      return false;
    }
    final accessToken = await _accessTokenProvider();
    if (accessToken == null || accessToken.trim().isEmpty) {
      _log('Skipped ${trigger.name}: no authenticated session');
      return false;
    }

    _log('Authentication ready; authorization will be attached to the request');
    _log('Outgoing phase start: trigger=${trigger.name}');
    await _beforeBootstrap();
    // The server refused a queued change because the session is over. The
    // change stays queued, so the count below would never let `/bootstrap`
    // answer the same thing: end the session here.
    final refusal = _outboxSessionRefusal?.call();
    if (refusal != null) throw refusal;
    // Bootstrap is the final phase of a sync run. It waits while a local
    // change can still be sent. A change the server refused does not hold it
    // up, nor does one queued behind it for the same record (the docs: mark
    // it failed, show the message in Sync Status, carry on with the rest):
    // one refused record used to stop every download for good. The refused
    // row keeps the person's version until they retry or discard it.
    final remainingOutboxCount = await _sendableOutboxCount();
    if (remainingOutboxCount > 0) {
      _log(
        'Bootstrap postponed: $remainingOutboxCount outgoing item(s) '
        'still remain in the queue',
      );
      return false;
    }

    _log('Bootstrap start: trigger=${trigger.name}');

    final itemImagesNeedRefetch =
        await _database.getSyncMeta('item_images_refetch_required') == '1';
    final transferDispatchNeedsRefetch =
        await _database.getSyncMeta('transfer_dispatch_refetch_required') ==
        '1';
    final cashRequestsNeedRefetch =
        await _database.getSyncMeta('cash_requests_refetch_required') == '1';
    final fixedPointNeedsRefetch =
        await _database.getSyncMeta('fixed_point_refetch_required') == '1';
    final expenseSubcategoriesNeedRefetch =
        await _database.getSyncMeta('expense_subcategories_refetch_required') ==
        '1';
    final centreSettingsNeedRefetch =
        await _database.getSyncMeta('centre_settings_refetch_required') == '1';
    final schemaRefetchRequired =
        itemImagesNeedRefetch ||
        transferDispatchNeedsRefetch ||
        cashRequestsNeedRefetch ||
        fixedPointNeedsRefetch ||
        expenseSubcategoriesNeedRefetch ||
        centreSettingsNeedRefetch;
    var schemaResetDone = false;
    String? cursor = await _database.getSyncMeta('cursor');
    if (cursor != null && cursor.isEmpty) cursor = null;
    _log(cursor == null ? 'Starting full/first sync' : 'Starting cursor sync');

    var page = 0;
    var invalidCursorResetUsed = false;
    var identityResetCount = 0;

    while (true) {
      page++;
      if (page > _maximumPagesPerRun) {
        throw StateError('Bootstrap exceeded $_maximumPagesPerRun pages');
      }
      _setSyncState(syncing: true, page: page);
      _log('Request page $page; has cursor: ${cursor == null ? 'no' : 'yes'}');

      BootstrapResponse response;
      try {
        response = await _gateway.fetch(
          accessToken: accessToken,
          since: cursor,
        );
      } on BootstrapApiException catch (error) {
        if (error.isInvalidCursor &&
            cursor != null &&
            !invalidCursorResetUsed) {
          _log('Server rejected cursor; resetting server-backed scope');
          invalidCursorResetUsed = true;
          await _requireDrainedOutboxForReset();
          await _database.scopeReset();
          cursor = null;
          page = 0;
          continue;
        }
        rethrow;
      }

      // Wait for one successful network response before clearing synced data.
      // This preserves the existing offline catalogue when the app is upgraded
      // without connectivity. The fetched page is intentionally discarded;
      // the next request is a full download without a cursor.
      if (schemaRefetchRequired && !schemaResetDone) {
        _log(
          'Local schema upgraded and network is available; resetting scope '
          'for a full Bootstrap fetch',
        );
        await _requireDrainedOutboxForReset();
        await _database.scopeReset();
        cursor = null;
        page = 0;
        schemaResetDone = true;
        continue;
      }

      final data = response.data;
      _logPage(data);

      final resetReason = await _identityResetReason(data.me);
      if (resetReason != null) {
        identityResetCount++;
        if (identityResetCount > 2) {
          throw StateError('Bootstrap identity kept changing: $resetReason');
        }
        _log('$resetReason; resetting and downloading without cursor');
        if (resetReason == 'Different authenticated user') {
          await _fullUserReset();
        } else {
          await _requireDrainedOutboxForReset();
          await _database.scopeReset();
        }
        cursor = null;
        page = 0;
        continue;
      }

      await _applier.apply(data);

      if (!data.hasMore) break;
      if (data.cursor == cursor) {
        throw StateError(
          'Bootstrap returned the same cursor while hasMore was true',
        );
      }
      cursor = data.cursor;
    }
    await _itemImageCache.reconcile();
    if (schemaResetDone) {
      if (itemImagesNeedRefetch) {
        await _database.setSyncMeta('item_images_refetch_required', '0');
      }
      if (transferDispatchNeedsRefetch) {
        await _database.setSyncMeta('transfer_dispatch_refetch_required', '0');
      }
      if (cashRequestsNeedRefetch) {
        await _database.setSyncMeta('cash_requests_refetch_required', '0');
      }
      if (fixedPointNeedsRefetch) {
        await _database.setSyncMeta('fixed_point_refetch_required', '0');
      }
      if (expenseSubcategoriesNeedRefetch) {
        await _database.setSyncMeta(
          'expense_subcategories_refetch_required',
          '0',
        );
      }
      if (centreSettingsNeedRefetch) {
        await _database.setSyncMeta('centre_settings_refetch_required', '0');
      }
      _log('One-time schema full refetch completed');
    }
    return true;
  }

  Future<bool> _hasInternetAccess() async {
    try {
      final checker = _internetAccessChecker;
      return await (checker ??
          InternetConnectivityService.instance.hasInternetAccess)();
    } on Object catch (error) {
      _log('Internet check failed safely: $error');
      return false;
    }
  }

  Future<String?> _identityResetReason(BootstrapMe? me) async {
    if (me == null) return null;
    final storedUserId = await _database.getSyncMeta('user_id');
    final incomingUserId = me.user?.id;
    if (storedUserId != null &&
        incomingUserId != null &&
        storedUserId != incomingUserId) {
      return 'Different authenticated user';
    }

    final storedScopeKey = await _database.getSyncMeta('scope_key');
    final incomingScopeKey = me.scopeKey;
    if (storedScopeKey != null &&
        incomingScopeKey != null &&
        storedScopeKey != incomingScopeKey) {
      return 'Bootstrap scope changed';
    }
    return null;
  }

  Future<void> clearForLogout() async {
    await _requireDrainedOutboxForReset();
    await _fullUserReset();
    _downloadProblem = null;
  }

  /// Items that still wait to be sent: not refused, and not behind a
  /// refused change of the same record.
  Future<int> _sendableOutboxCount() async {
    final rows = await _database.rawQuery('''
      SELECT COUNT(*) AS total FROM ${DatabaseTables.outbox} o
      WHERE o.status <> 'failed'
        AND NOT EXISTS (
          SELECT 1 FROM ${DatabaseTables.outbox} refused
          WHERE refused.status = 'failed'
            AND refused.entity = o.entity
            AND refused.entity_id = o.entity_id
        )
    ''');
    return (rows.single['total'] as num?)?.toInt() ?? 0;
  }

  Future<int> _outboxCount({String? where}) async {
    final rows = await _database.rawQuery(
      'SELECT COUNT(*) AS total FROM ${DatabaseTables.outbox}'
      '${where == null ? '' : ' WHERE $where'}',
    );
    return (rows.single['total'] as num?)?.toInt() ?? 0;
  }

  Future<void> _requireDrainedOutboxForReset() async {
    final count = await _outboxCount();
    if (count != 0) {
      throw StateError(
        'Scope reset postponed until all $count outgoing item(s) are resolved.',
      );
    }
  }

  Future<void> _fullUserReset() async {
    final photoRows = await _database.query(
      DatabaseTables.photos,
      columns: const ['local_path'],
      where: 'local_path IS NOT NULL',
    );
    await _database.clearDatabaseOnLogout();
    await _itemImageCache.clear();
    for (final row in photoRows) {
      final path = row['local_path'];
      if (path is! String || path.isEmpty) continue;
      try {
        final file = File(path);
        if (await file.exists()) await file.delete();
      } on FileSystemException catch (error) {
        _log('Could not remove a local photo during reset: $error');
      }
    }
  }

  void _logPage(BootstrapData data) {
    _log(
      'Response cursor=${data.cursor}, hasMore=${data.hasMore}, '
      'full=${data.full}, tables=${data.tables.keys.join(',')}',
    );
    for (final entry in data.tables.entries) {
      _log(
        '${entry.key}: replace=${entry.value.replace.length}, '
        'upserts=${entry.value.upserts.length}, '
        'deletes=${entry.value.deletes.length}',
      );
    }
  }

  void _setSyncState({
    required bool syncing,
    required int page,
    Object? error,
  }) {
    _isSyncing = syncing;
    _pageNumber = page;
    if (error != null || syncing) _lastError = error;
    if (!_disposed) notifyListeners();
  }

  static void _log(String message) {
    BootstrapLog.sync(message);
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
