import 'package:eerl_app/features/tasks/model/task_list_item.dart';
import 'package:eerl_app/features/home/widgets/supervisor_quick_actions.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('assigned task summary uses task table results', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: SupervisorQuickActions(
              taskLoader: () async => [
                _task('pending-1', 'PENDING'),
                _task('pending-2', 'PENDING'),
                _task('completed-1', 'COMPLETED'),
                _task('closed-1', 'CLOSED'),
                _task('cancelled-1', 'CANCELLED'),
              ],
              expenseLoader: () async => [
                _expense('pending-1', 'PENDING'),
                _expense('pending-2', 'WAITING_SUPERVISOR'),
                _expense('pending-3', 'PENDING_REVIEW'),
                _expense('approved-1', 'APPROVED'),
                _expense('rejected-1', 'REJECTED'),
              ],
              onAssignTaskTap: () async {},
              onAgentsStatusTap: () {},
              onCheckStockTap: () {},
              onApprovalsTap: () async {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const Key('supervisor-pending-task-count')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        // Completed, closed and cancelled: the list's Closed tab.
        of: find.byKey(const Key('supervisor-completed-task-count')),
        matching: find.text('3'),
      ),
      findsOneWidget,
    );
    expect(find.text('03'), findsNothing);
    expect(find.text('05'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('supervisor-approvals-card')),
        matching: find.text('3'),
      ),
      findsOneWidget,
    );
    expect(find.text('12'), findsNothing);
  });

  testWidgets('Pending and Completed counts open the task list on their tab', (
    tester,
  ) async {
    final opened = <TaskListStatus>[];
    var loads = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: SupervisorQuickActions(
              taskLoader: () async {
                loads++;
                return [_task('pending-1', 'PENDING')];
              },
              expenseLoader: () async => const [],
              onAssignTaskTap: () async {},
              onTasksTap: (status) async => opened.add(status),
              onAgentsStatusTap: () {},
              onCheckStockTap: () {},
              onApprovalsTap: () async {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(loads, 1);

    await tester.tap(find.byKey(const Key('supervisor-pending-task-count')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('supervisor-completed-task-count')));
    await tester.pumpAndSettle();

    expect(opened, [TaskListStatus.open, TaskListStatus.closed]);
    // The counts are read again after coming back from the list.
    expect(loads, 3);
    expect(
      tester
          .getSize(find.byKey(const Key('supervisor-pending-task-count')))
          .height,
      greaterThanOrEqualTo(44),
    );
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
            child: SupervisorQuickActions(
              taskLoader: () async => const [],
              expenseLoader: () async => const [],
              onAssignTaskTap: () async => opened.add('assign'),
              onAgentsStatusTap: () => opened.add('agents'),
              onCheckStockTap: () => opened.add('stock'),
              onApprovalsTap: () async => opened.add('approvals'),
              onVerificationTap: () => opened.add('verification'),
              onTransfersTap: () => opened.add('transfers'),
              onRequestsTap: () => opened.add('requests'),
              onMrfPeopleTap: () => opened.add('mrf'),
              onRagpickersTap: () => opened.add('ragpickers'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    const keys = [
      'supervisor-verification-card',
      'supervisor-check-stock-card',
      'supervisor-approvals-card',
      'supervisor-transfers-card',
      'supervisor-agents-status-card',
      'supervisor-requests-card',
      'supervisor-mrf-people-card',
      'supervisor-ragpickers-card',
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
    await tester.tap(find.byKey(const Key('supervisor-assign-task-button')));
    await tester.pumpAndSettle();
    expect(opened, [
      'verification',
      'stock',
      'approvals',
      'transfers',
      'agents',
      'requests',
      'mrf',
      'ragpickers',
      'assign',
    ]);
  });
}

TaskModel _task(String id, String status) => TaskModel(
  id: id,
  assignedTo: 'agent-id',
  assignedBy: 'supervisor-id',
  title: 'Task $id',
  priority: 'NORMAL',
  status: status,
  photoUrls: const [],
  createdAt: '2026-10-26T00:00:00.000Z',
  syncState: 'synced',
);

ExpenseModel _expense(String id, String status) => ExpenseModel(
  id: id,
  centerId: 'center-id',
  userId: 'agent-id',
  categoryId: 'category-id',
  amount: 100,
  status: status,
  receiptPhotoUrls: const [],
  createdAt: '2026-10-26T00:00:00.000Z',
  syncState: 'synced',
);
