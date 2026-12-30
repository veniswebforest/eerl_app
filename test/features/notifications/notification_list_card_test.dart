import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/notifications/model/notification_destination.dart';
import 'package:eerl_app/features/notifications/widgets/notification_list_card.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('labels notifications that belong to another role', (
    tester,
  ) async {
    const item = NotificationModel(
      id: 'notification-1',
      type: 'TASK',
      title: 'New task',
      role: 'SUPERVISOR',
      forRoleName: 'Supervisor',
      otherRole: true,
      createdAt: '2026-10-20T08:00:00.000Z',
      syncState: 'synced',
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: NotificationListCard(
            items: const [item],
            timeFor: (_) => '10:00 AM',
          ),
        ),
      ),
    );

    expect(find.text('For your Supervisor role'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('notification-role-notification-1')),
      findsOneWidget,
    );
  });

  // QA report, App 23 (29 Dec 2026): read and unread looked the same, and a
  // rejection had a green tick.
  testWidgets('unread has its dot; a rejection is not shown as good news', (
    tester,
  ) async {
    const unread = NotificationModel(
      id: 'n-unread',
      type: 'COLLECTION_VERIFIED',
      title: 'Collection rejected',
      otherRole: false,
      createdAt: '2026-12-30T08:00:00.000Z',
      syncState: 'synced',
    );
    const read = NotificationModel(
      id: 'n-read',
      type: 'COLLECTION_VERIFIED',
      title: 'Collection approved',
      otherRole: false,
      createdAt: '2026-12-30T07:00:00.000Z',
      readAt: '2026-12-30T07:05:00.000Z',
      syncState: 'synced',
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: NotificationListCard(
            items: const [unread, read],
            timeFor: (_) => '10:00 AM',
          ),
        ),
      ),
    );

    expect(
      find.byKey(const ValueKey('notification-unread-n-unread')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('notification-unread-n-read')),
      findsNothing,
    );
    expect(NotificationDestination.isBadNews(unread), isTrue);
    expect(NotificationDestination.isBadNews(read), isFalse);
    // Seen on the phone, 30 Dec: "Cash request refused" had a green tick.
    expect(
      NotificationDestination.isBadNews(
        const NotificationModel(
          id: 'n-refused',
          type: 'CASH_REQUEST_DECIDED',
          title: 'Cash request refused',
          otherRole: false,
          createdAt: '2026-12-30T08:00:00.000Z',
          syncState: 'synced',
        ),
      ),
      isTrue,
    );
  });
}
