import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:flutter/widgets.dart';

/// Reads a screen's rows again once a sync brought new data, for a list that
/// loads by itself instead of through `LocalQueryController`. The list on
/// screen stays until the new rows are there: no spinner.
mixin ReloadAfterSync<T extends StatefulWidget> on State<T> {
  late final BootstrapSyncService _sync;
  late int _syncRevision;

  BootstrapSyncService get syncService => BootstrapSyncService.instance;

  /// Reads the rows again, quietly.
  void reloadAfterSync();

  @override
  void initState() {
    super.initState();
    _sync = syncService..addListener(_onSync);
    _syncRevision = _sync.revision;
  }

  void _onSync() {
    if (!mounted || _sync.revision == _syncRevision) return;
    _syncRevision = _sync.revision;
    reloadAfterSync();
  }

  @override
  void dispose() {
    _sync.removeListener(_onSync);
    super.dispose();
  }
}
