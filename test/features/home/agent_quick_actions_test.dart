import 'package:eerl_app/features/home/widgets/quick_actions.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('pending task badge uses current agent task results', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var tasks = <TaskModel>[
      _task('open-1', 'OPEN'),
      _task('pending-2', 'PENDING'),
      _task('completed-1', 'COMPLETED'),
      _task('cancelled-1', 'CANCELLED'),
    ];

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: QuickActions(
              taskLoader: () async => tasks,
              onTasksTap: () async {
                tasks = [_task('open-1', 'COMPLETED')];
              },
              onLogExpenseTap: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-start-collection-card')), findsNothing);
    // Compact grid: tasks and wallet are tiles named "My Tasks" and
    // "Wallet & Log Expense".
    expect(find.text('My Tasks'), findsOneWidget);
    expect(find.text('Wallet & Log Expense'), findsOneWidget);

    final taskCard = find.byKey(const Key('home-pending-task-card'));
    final walletCard = find.byKey(const Key('home-wallet-expense-card'));
    expect(tester.getTopLeft(taskCard).dy, tester.getTopLeft(walletCard).dy);
    expect(tester.getSize(taskCard).width, lessThan(100));

    expect(
      find.descendant(
        of: find.byKey(const Key('agent-pending-task-count')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );
    expect(find.text('3'), findsNothing);

    await tester.tap(taskCard);
    await tester.pumpAndSettle();

    // Nothing pending any more: the badge goes away.
    expect(find.byKey(const Key('agent-pending-task-count')), findsNothing);
  });

  testWidgets('main modules sit four to a row and open their screens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final opened = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: QuickActions(
              taskLoader: () async => const [],
              onTasksTap: () async => opened.add('tasks'),
              onLogExpenseTap: () => opened.add('wallet'),
              onTransfersTap: () => opened.add('transfers'),
              onRequestsTap: () => opened.add('requests'),
              onReceiptsTap: () => opened.add('receipts'),
              onRagpickersTap: () => opened.add('ragpickers'),
              onMaterialsTap: () => opened.add('materials'),
              onEndMyDayTap: () => opened.add('end-day'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    const keys = [
      'home-pending-task-card',
      'home-wallet-expense-card',
      'home-transfers-card',
      'home-requests-card',
      'home-receipts-card',
      'home-ragpickers-card',
      'home-materials-card',
      'home-end-my-day-button',
    ];
    final tops = [
      for (final key in keys) tester.getTopLeft(find.byKey(Key(key))).dy,
    ];
    expect(tops.sublist(0, 4).toSet(), hasLength(1));
    expect(tops.sublist(4).toSet(), hasLength(1));
    expect(tops[4], greaterThan(tops[0]));

    for (final key in keys) {
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }
    expect(opened, [
      'tasks',
      'wallet',
      'transfers',
      'requests',
      'receipts',
      'ragpickers',
      'materials',
      'end-day',
    ]);
  });
}

TaskModel _task(String id, String status) => TaskModel(
  id: id,
  centerId: 'center-id',
  assignedTo: 'agent-id',
  assignedBy: 'supervisor-id',
  title: 'Task $id',
  priority: 'NORMAL',
  status: status,
  photoUrls: const [],
  createdAt: '2026-10-27T00:00:00.000Z',
  syncState: 'synced',
);
