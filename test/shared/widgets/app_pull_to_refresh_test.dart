import 'package:eerl_app/shared/widgets/app_pull_to_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pull to refresh, as every Home and list screen uses it.
void main() {
  Future<void> pump(
    WidgetTester tester, {
    required Future<void> Function()? onRefresh,
    required Widget child,
  }) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: AppPullToRefresh(onRefresh: onRefresh, child: child),
      ),
    ),
  );

  Future<void> pull(WidgetTester tester, Finder list) async {
    await tester.drag(list, const Offset(0, 300));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  testWidgets('a list too short to scroll can still be pulled', (tester) async {
    var refreshed = 0;
    await pump(
      tester,
      onRefresh: () async => refreshed++,
      child: ListView(children: const [ListTile(title: Text('Only one'))]),
    );
    await pull(tester, find.byType(ListView));
    expect(refreshed, 1);
  });

  testWidgets('a list inside the screen (not the outermost widget) pulls '
      'too', (tester) async {
    var refreshed = 0;
    await pump(
      tester,
      onRefresh: () async => refreshed++,
      child: Column(
        children: [
          const Text('Header'),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [for (var i = 0; i < 3; i++) Text('Row $i')],
              ),
            ),
          ),
        ],
      ),
    );
    await pull(tester, find.byType(SingleChildScrollView));
    expect(refreshed, 1);
  });

  testWidgets('a sideways row never starts a refresh', (tester) async {
    var refreshed = 0;
    await pump(
      tester,
      onRefresh: () async => refreshed++,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [for (var i = 0; i < 30; i++) Chip(label: Text('Chip $i'))],
        ),
      ),
    );
    await tester.drag(find.byType(SingleChildScrollView), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(refreshed, 0);
  });

  testWidgets('a sync that fails does not throw or leave the spinner up', (
    tester,
  ) async {
    await pump(
      tester,
      onRefresh: () async => throw StateError('offline'),
      child: ListView(children: const [ListTile(title: Text('Row'))]),
    );
    await pull(tester, find.byType(ListView));
    expect(tester.takeException(), isNull);
    expect(find.byType(RefreshProgressIndicator), findsNothing);
  });

  testWidgets('with nothing to refresh the child shows as it is', (
    tester,
  ) async {
    await pump(
      tester,
      onRefresh: null,
      child: ListView(children: const [ListTile(title: Text('Row'))]),
    );
    expect(find.byType(RefreshIndicator), findsNothing);
    expect(find.text('Row'), findsOneWidget);
  });
}
