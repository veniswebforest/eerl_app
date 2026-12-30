import 'package:eerl_app/features/bootstrap/data/bootstrap_repository.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/features/local_data/presentation/reload_after_sync.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _NoGateway implements BootstrapGateway {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');

  @override
  Future<BootstrapResponse> fetch({
    required String accessToken,
    String? since,
  }) => throw UnimplementedError();
}

/// Only the revision and the listeners are used.
class _Sync extends ChangeNotifier implements BootstrapSyncService {
  @override
  int revision = 0;

  void finish({bool changed = true}) {
    if (changed) revision++;
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _List extends StatefulWidget {
  const _List(this.sync, this.onReload);

  final _Sync sync;
  final VoidCallback onReload;

  @override
  State<_List> createState() => _ListState();
}

class _ListState extends State<_List> with ReloadAfterSync {
  @override
  BootstrapSyncService get syncService => widget.sync;

  @override
  void reloadAfterSync() => widget.onReload();

  @override
  Widget build(BuildContext context) => const SizedBox();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the end of a session clears it and sends the app to login', () async {
    var cleared = 0;
    final service = BootstrapSyncService.forTesting(
      gateway: _NoGateway(),
      accessTokenProvider: () async => 'token',
      onSessionExpired: () async => cleared++,
    );
    final seen = <bool>[];
    service.addListener(() => seen.add(service.sessionExpired));

    await service.endSession('TOKEN_REVOKED', 'Signed out by the office');

    expect(cleared, 1);
    // main.dart goes to login when the listener finds this true.
    expect(seen, [true]);
  });

  testWidgets('a list reads again only when a sync brought data', (
    tester,
  ) async {
    final sync = _Sync();
    var reloads = 0;
    await tester.pumpWidget(_List(sync, () => reloads++));

    sync.finish(changed: false);
    expect(reloads, 0);
    sync.finish();
    expect(reloads, 1);

    await tester.pumpWidget(const SizedBox());
    sync.finish();
    expect(reloads, 1);
  });
}
