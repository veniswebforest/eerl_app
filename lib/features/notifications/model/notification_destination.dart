import 'package:eerl_app/core/router/app_routes.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';

/// Where a tapped notification goes: a route and what it is opened with.
class NotificationDestination {
  const NotificationDestination(this.route, [this.extra]);

  final String route;
  final Object? extra;

  /// Reads the notification's `deep_link`. The server sends
  /// `eerl://collections/<id>` and the like (the docs: "Open deep_link on
  /// tap"); the phone's own notices use a path such as `/tasks`. Until now
  /// only a path was opened, so a tap on a server notification did nothing.
  ///
  /// A record the phone does not hold opens its list instead; an unknown
  /// link opens nothing.
  static Future<NotificationDestination?> of(
    NotificationModel item, {
    required bool supervisor,
    EerlLocalRepository? repository,
  }) async {
    final link = item.deepLink?.trim() ?? '';
    // No link (seen on the phone, 30 Dec: "Task done" comes without one):
    // the list its type belongs to.
    if (link.isEmpty) return _byType(item.type, supervisor: supervisor);
    final uri = Uri.tryParse(link);
    if (uri == null) return null;
    final parts = <String>[
      if (uri.scheme == 'eerl' && uri.host.isNotEmpty) uri.host,
      ...uri.pathSegments.where((part) => part.isNotEmpty),
    ];
    if (parts.isEmpty) return null;
    final kind = parts.first.toLowerCase();
    final id = parts.length > 1 ? parts[1] : null;
    final local = repository ?? EerlLocalRepository.instance;

    switch (kind) {
      case 'collections':
        final collection = id == null ? null : await local.getCollection(id);
        if (collection == null) {
          return NotificationDestination(
            supervisor ? AppRoutes.home : AppRoutes.collectionRecords,
          );
        }
        return NotificationDestination(
          supervisor
              ? AppRoutes.verificationDetail
              : AppRoutes.collectionDetail,
          collection.id,
        );
      case 'transfers' || 'transfer-requests':
        final transfer = id == null ? null : await local.getTransfer(id);
        return transfer == null
            ? const NotificationDestination(AppRoutes.transferRequests)
            : NotificationDestination(
                AppRoutes.transferRequestDetail,
                transfer.id,
              );
      case 'tasks':
        final task = id == null ? null : await local.getTask(id);
        if (task == null) {
          return NotificationDestination(
            supervisor ? AppRoutes.supervisorTasks : AppRoutes.tasks,
          );
        }
        return NotificationDestination(
          supervisor ? AppRoutes.supervisorTaskDetail : AppRoutes.taskDetail,
          task,
        );
      case 'expenses':
        if (supervisor) {
          return const NotificationDestination(AppRoutes.supervisorExpense);
        }
        final expense = id == null ? null : await local.getExpense(id);
        return expense == null
            ? const NotificationDestination(AppRoutes.wallet)
            : NotificationDestination(AppRoutes.expenseClaimDetail, expense);
      case 'cash-requests' || 'cash_requests':
        if (supervisor) {
          return const NotificationDestination(AppRoutes.supervisorExpense);
        }
        final requests = await local.getCashRequests();
        final request = requests.where((row) => row.id == id).firstOrNull;
        return request == null
            ? const NotificationDestination(AppRoutes.wallet)
            : NotificationDestination(AppRoutes.cashRequestDetail, request);
      case 'wallet' || 'wallet-entries':
        return NotificationDestination(
          supervisor ? AppRoutes.supervisorExpense : AppRoutes.wallet,
        );
      case 'requests':
        final request = id == null ? null : await local.getRequest(id);
        if (supervisor) {
          return const NotificationDestination(AppRoutes.supervisorRequests);
        }
        return request == null
            ? const NotificationDestination(AppRoutes.requests)
            : NotificationDestination(AppRoutes.requestDetail, request);
      case 'price-requests' || 'prices':
        return supervisor
            ? const NotificationDestination(AppRoutes.supervisorPrices)
            : null;
    }
    // The phone's own notices carry a path the router knows.
    return link.startsWith('/') ? NotificationDestination(link) : null;
  }

  /// The list a notification's type belongs to, when it names no record.
  static NotificationDestination? _byType(
    String type, {
    required bool supervisor,
  }) {
    final kind = type.trim().toUpperCase();
    if (kind.startsWith('TASK')) {
      return NotificationDestination(
        supervisor ? AppRoutes.supervisorTasks : AppRoutes.tasks,
      );
    }
    if (kind.startsWith('TRANSFER') || kind.startsWith('STOCK_TRANSFER')) {
      return const NotificationDestination(AppRoutes.transferRequests);
    }
    if (kind.startsWith('PRICE')) {
      return supervisor
          ? const NotificationDestination(AppRoutes.supervisorPrices)
          : null;
    }
    if (kind.startsWith('EXPENSE') ||
        kind.startsWith('CASH') ||
        kind.startsWith('WALLET') ||
        kind.startsWith('TOP_UP') ||
        kind.startsWith('CATEGORY')) {
      return NotificationDestination(
        supervisor ? AppRoutes.supervisorExpense : AppRoutes.wallet,
      );
    }
    if (kind.startsWith('REQUEST')) {
      return NotificationDestination(
        supervisor ? AppRoutes.supervisorRequests : AppRoutes.requests,
      );
    }
    if (kind.startsWith('COLLECTION') && !supervisor) {
      return const NotificationDestination(AppRoutes.collectionRecords);
    }
    return null;
  }

  /// Bad news (a rejection, a cancellation) is not shown with a green tick.
  static bool isBadNews(NotificationModel item) {
    final type = item.type.toUpperCase();
    if (type.contains('REJECT') ||
        type.contains('CANCEL') ||
        type.contains('REFUS')) {
      return true;
    }
    final title = item.title.toLowerCase();
    return title.contains('reject') ||
        title.contains('cancel') ||
        title.contains('declin') ||
        title.contains('refus') ||
        title.contains('not approved') ||
        title.contains('called off');
  }
}
