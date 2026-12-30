import 'dart:convert';
import 'dart:io';

import 'package:eerl_app/core/location/device_location_service.dart';
import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/database_tables.dart';
import 'package:eerl_app/core/local_database/mobile_write_validator.dart';
import 'package:eerl_app/core/local_database/outbox_queue.dart';
import 'package:eerl_app/core/logging/app_logger.dart';
import 'package:eerl_app/core/utils/uuid_generator.dart';
import 'package:eerl_app/core/utils/vehicle_registration_number.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

class CollectionLocationUnavailableException implements Exception {
  const CollectionLocationUnavailableException();

  @override
  String toString() => 'A valid location is required to submit a collection.';
}

class CollectionAlreadySubmittedException implements Exception {
  const CollectionAlreadySubmittedException();

  @override
  String toString() => 'This collection has already been submitted.';
}

class TransferStockUnavailableException implements Exception {
  const TransferStockUnavailableException({
    required this.itemId,
    required this.requestedQuantity,
    required this.freeQuantity,
  });

  final String itemId;
  final double requestedQuantity;
  final double freeQuantity;

  @override
  String toString() =>
      'TransferStockUnavailableException(itemId: $itemId, '
      'requested: $requestedQuantity, free: $freeQuantity)';
}

class TransferDispatchValidationException implements Exception {
  const TransferDispatchValidationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class TransferDispatchStockExceededException implements Exception {
  const TransferDispatchStockExceededException({
    required this.itemId,
    required this.itemName,
    required this.unitCode,
    required this.attemptedQuantity,
    required this.availableQuantity,
  });

  final String itemId;
  final String itemName;
  final String unitCode;
  final double attemptedQuantity;
  final double availableQuantity;

  @override
  String toString() =>
      'This center holds ${_displayQuantity(availableQuantity)} '
      '${unitCode.toLowerCase()} of $itemName.';
}

String _displayQuantity(double value) {
  final fixed = value.toStringAsFixed(3);
  return fixed.replaceFirst(RegExp(r'\.?0+$'), '');
}

class TransferDecisionValidationException implements Exception {
  const TransferDecisionValidationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ExpenseBalanceUnavailableException implements Exception {
  const ExpenseBalanceUnavailableException({
    required this.requestedAmount,
    required this.availableBalance,
  });

  final double requestedAmount;
  final double availableBalance;

  @override
  String toString() =>
      'Expense amount ₹${requestedAmount.toStringAsFixed(2)} exceeds the '
      'available balance ₹${availableBalance.toStringAsFixed(2)}.';
}

class ExpenseDecisionValidationException implements Exception {
  const ExpenseDecisionValidationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class CashRequestBalanceUnavailableException implements Exception {
  const CashRequestBalanceUnavailableException({
    required this.requestedAmount,
    required this.availableBalance,
  });

  final double requestedAmount;
  final double availableBalance;

  @override
  String toString() =>
      'Cash request amount ₹${requestedAmount.toStringAsFixed(2)} exceeds '
      'the available cash balance ₹${availableBalance.toStringAsFixed(2)}. '
      'Enter an amount equal to or below the available balance.';
}

class EerlLocalDataSource {
  EerlLocalDataSource({AppDatabase? database})
    : _database = database ?? AppDatabase.instance;

  final AppDatabase _database;

  Future<String?> get currentUserId => _database.getSyncMeta('user_id');

  Future<String?> get activeRole => _database.getSyncMeta('active_role');

  Future<String?> get activeCenterId async {
    final saved = await _database.getSyncMeta('active_center_id');
    if (saved != null && saved.isNotEmpty) return saved;
    final rows = await _database.rawQuery('''
      SELECT center_id
      FROM ${DatabaseTables.myCenters}
      ORDER BY is_primary DESC, center_id
      LIMIT 1
    ''');
    if (rows.isEmpty) return null;
    final centerId = rows.first['center_id'] as String?;
    if (centerId != null) {
      await _database.setSyncMeta('active_center_id', centerId);
    }
    return centerId;
  }

  Future<void> selectCenter(String centerId) =>
      _database.setSyncMeta('active_center_id', centerId);

  Future<List<MyRoleModel>> getRoles() async => (await _database.query(
    DatabaseTables.myRoles,
    orderBy: 'role_name',
  )).map(MyRoleModel.fromMap).toList(growable: false);

  Future<List<CenterModel>> getCenters() => getMyCenters();

  Future<List<CenterModel>> getMyCenters() async {
    final rows = await _database.rawQuery('''
      SELECT c.*, mc.is_primary
      FROM ${DatabaseTables.myCenters} mc
      JOIN ${DatabaseTables.centers} c ON c.id = mc.center_id
      ORDER BY mc.is_primary DESC, c.name COLLATE NOCASE
    ''');
    return rows.map(CenterModel.fromMap).toList(growable: false);
  }

  Future<List<CenterModel>> getMrfCenters() async {
    final rows = await _database.rawQuery('''
      SELECT DISTINCT c.*
      FROM ${DatabaseTables.centers} c
      JOIN ${DatabaseTables.mrfPeople} p ON p.center_id = c.id
      ORDER BY c.name COLLATE NOCASE
    ''');
    return rows.map(CenterModel.fromMap).toList(growable: false);
  }

  Future<List<CenterModel>> getAllCenters() async => (await _database.query(
    DatabaseTables.centers,
    orderBy: 'name COLLATE NOCASE',
  )).map(CenterModel.fromMap).toList(growable: false);

  Future<CenterModel?> getCenter(String id) async {
    final rows = await _database.rawQuery(
      '''
      SELECT c.*, COALESCE(mc.is_primary, 0) AS is_primary
      FROM ${DatabaseTables.centers} c
      LEFT JOIN ${DatabaseTables.myCenters} mc ON mc.center_id = c.id
      WHERE c.id = ?
      LIMIT 1
      ''',
      [id],
    );
    return rows.isEmpty ? null : CenterModel.fromMap(rows.first);
  }

  /// Help & Support's Call Support: the EERL office number
  /// (`me.outbound.supportPhone`), else the reporting manager's phone.
  Future<String?> getSupportPhone() async {
    final rows = await _database.rawQuery('''
      SELECT
        MAX(CASE WHEN key = 'outbound_support_phone' THEN value END) AS support_phone,
        MAX(CASE WHEN key = 'supervisor_phone' THEN value END) AS supervisor_phone
      FROM ${DatabaseTables.syncMeta}
    ''');
    final row = rows.single;
    final support = (row['support_phone'] as String?)?.trim();
    if (support != null && support.isNotEmpty) return support;
    return row['supervisor_phone'] as String?;
  }

  Future<ProfileModel> getProfile() async {
    final rows = await _database.rawQuery('''
      SELECT
        MAX(CASE WHEN key = 'user_name' THEN value END) AS user_name,
        MAX(CASE WHEN key = 'user_phone' THEN value END) AS user_phone,
        MAX(CASE WHEN key = 'user_photo_url' THEN value END) AS user_photo_url,
        MAX(CASE WHEN key = 'supervisor_name' THEN value END) AS supervisor_name,
        MAX(CASE WHEN key = 'supervisor_phone' THEN value END) AS supervisor_phone,
        MAX(CASE WHEN key = 'supervisor_photo_url' THEN value END) AS supervisor_photo_url,
        MAX(CASE WHEN key = 'session_expires_at' THEN value END) AS session_expires_at
      FROM ${DatabaseTables.syncMeta}
    ''');
    final row = rows.single;
    return ProfileModel(
      userName: row['user_name'] as String?,
      userPhone: row['user_phone'] as String?,
      userPhotoUrl: row['user_photo_url'] as String?,
      supervisorName: row['supervisor_name'] as String?,
      supervisorPhone: row['supervisor_phone'] as String?,
      supervisorPhotoUrl: row['supervisor_photo_url'] as String?,
      sessionExpiresAt: row['session_expires_at'] as String?,
    );
  }

  Future<AgentHomeSummaryModel> getAgentHomeSummary() async {
    final userId = await currentUserId;
    final centerId = await activeCenterId;
    if (userId == null || centerId == null) {
      return const AgentHomeSummaryModel(
        verifiedEntries: 0,
        collectedKg: 0,
        collectedPcs: 0,
        transferRequests: 0,
        drafts: 0,
        toFix: 0,
      );
    }
    final todayStart = _startOfIstDayUtc();
    final rows = await _database.rawQuery(
      '''
      SELECT
        (SELECT COUNT(*) FROM ${DatabaseTables.collections}
          WHERE agent_id = ? AND center_id = ?
            AND UPPER(status) IN ('VERIFIED', 'APPROVED')
            AND collected_at >= ?) AS verified_entries,
        (SELECT COALESCE(SUM(CASE WHEN UPPER(COALESCE(i.unit_code, 'KG')) = 'PCS'
          THEN 0 ELSE COALESCE(ci.verified_qty, ci.qty) END), 0)
          FROM ${DatabaseTables.collectionItems} ci
          JOIN ${DatabaseTables.collections} c ON c.id = ci.collection_id
          JOIN ${DatabaseTables.items} i ON i.id = ci.item_id
          WHERE c.agent_id = ? AND c.center_id = ?
            -- A rejected one gave its stock back (30 Dec 2026).
            AND c.status NOT IN ('DRAFT', 'REJECTED')
            AND c.collected_at >= ?) AS collected_kg,
        (SELECT COALESCE(SUM(CASE WHEN UPPER(COALESCE(i.unit_code, 'KG')) = 'PCS'
          THEN COALESCE(ci.verified_qty, ci.qty) ELSE 0 END), 0)
          FROM ${DatabaseTables.collectionItems} ci
          JOIN ${DatabaseTables.collections} c ON c.id = ci.collection_id
          JOIN ${DatabaseTables.items} i ON i.id = ci.item_id
          WHERE c.agent_id = ? AND c.center_id = ?
            -- A rejected one gave its stock back (30 Dec 2026).
            AND c.status NOT IN ('DRAFT', 'REJECTED')
            AND c.collected_at >= ?) AS collected_pcs,
        (SELECT COUNT(*) FROM ${DatabaseTables.transfers}
          WHERE requested_by = ? AND center_id = ?
            AND requested_at >= ?) AS transfer_requests,
        (SELECT COUNT(*) FROM ${DatabaseTables.collections}
          WHERE agent_id = ? AND center_id = ? AND status = 'DRAFT') AS drafts,
        (SELECT COUNT(*) FROM ${DatabaseTables.collections}
          WHERE agent_id = ? AND center_id = ? AND status = 'REJECTED') AS to_fix
    ''',
      [
        userId,
        centerId,
        todayStart,
        userId,
        centerId,
        todayStart,
        userId,
        centerId,
        todayStart,
        userId,
        centerId,
        todayStart,
        userId,
        centerId,
        userId,
        centerId,
      ],
    );
    return AgentHomeSummaryModel.fromMap(rows.single);
  }

  Future<SupervisorHomeSummaryModel> getSupervisorHomeSummary({
    String? centerId,
  }) async {
    final resolvedCenter = centerId ?? await activeCenterId;
    if (resolvedCenter == null) {
      return const SupervisorHomeSummaryModel(
        activeAgents: 0,
        transfersDone: 0,
        totalTransfers: 0,
        stockKg: 0,
        pendingExpenses: 0,
      );
    }
    final todayStart = _startOfIstDayUtc();
    final rows = await _database.rawQuery(
      '''
      SELECT
        (SELECT COUNT(DISTINCT cp.user_id)
          FROM ${DatabaseTables.centerPeople} cp
          JOIN ${DatabaseTables.collections} col
            ON col.agent_id = cp.user_id
           AND col.center_id = cp.center_id
           AND col.status != 'DRAFT'
           AND col.collected_at >= ?
          WHERE cp.center_id = ? AND cp.is_agent = 1) AS active_agents,
        (SELECT COUNT(*) FROM ${DatabaseTables.transfers} t
          WHERE t.center_id = ? AND t.requested_at >= ?
            AND UPPER(t.status) IN
              ('DISPATCHED', 'COMPLETED', 'CLOSED', 'HANDED_OVER'))
          AS transfers_done,
        (SELECT COUNT(*) FROM ${DatabaseTables.transfers} t
          WHERE t.center_id = ? AND t.requested_at >= ?
            AND UPPER(t.status) != 'CANCELLED') AS total_transfers,
        -- What waits for this supervisor, for the badges on the tiles.
        (SELECT COUNT(*) FROM ${DatabaseTables.collections} c
          WHERE c.center_id = ? AND c.status = 'SUBMITTED')
          AS waiting_verification,
        (SELECT COUNT(*) FROM ${DatabaseTables.transfers} t
          WHERE t.center_id = ? AND UPPER(t.status) = 'REQUESTED')
          AS waiting_transfers,
        (SELECT COUNT(*) FROM ${DatabaseTables.cashRequests} cr
          WHERE cr.center_id = ? AND UPPER(cr.status) = 'PENDING')
          AS waiting_cash_requests,
        (SELECT COUNT(*) FROM ${DatabaseTables.categoryRequests} cg
          WHERE cg.center_id = ? AND UPPER(cg.status) = 'PENDING')
          AS waiting_category_requests,
        (SELECT COALESCE(SUM(CASE WHEN UPPER(i.unit_code) = 'KG'
          THEN s.qty ELSE 0 END), 0)
          FROM ${DatabaseTables.stock} s
          JOIN ${DatabaseTables.items} i ON i.id = s.item_id
          WHERE s.center_id = ?) AS stock_kg,
        (SELECT COUNT(*) FROM ${DatabaseTables.expenses} e
          WHERE e.center_id = ? AND UPPER(e.status) IN
            ('PENDING', 'WAITING_SUPERVISOR', 'PENDING_REVIEW'))
          AS pending_expenses
    ''',
      [
        todayStart,
        resolvedCenter,
        resolvedCenter,
        todayStart,
        resolvedCenter,
        todayStart,
        resolvedCenter,
        resolvedCenter,
        resolvedCenter,
        resolvedCenter,
        resolvedCenter,
        resolvedCenter,
      ],
    );
    // The same rows the Stock screen lists (getStock), summed per unit.
    final stockRows = await _database.rawQuery(
      '''
      SELECT COALESCE(NULLIF(UPPER(TRIM(i.unit_code)), ''), 'KG') AS unit,
             SUM(s.qty) AS total
      FROM ${DatabaseTables.stock} s
      JOIN ${DatabaseTables.items} i ON i.id = s.item_id
      JOIN ${DatabaseTables.centers} c ON c.id = s.center_id
      WHERE s.center_id = ?
      GROUP BY unit
    ''',
      [resolvedCenter],
    );
    return SupervisorHomeSummaryModel.fromMap(
      rows.single,
      stockByUnit: {
        for (final row in stockRows)
          row['unit'] as String: (row['total'] as num?)?.toDouble() ?? 0,
      },
    );
  }

  Future<List<CenterChannelModel>> getChannels({String? centerId}) async {
    final resolvedCenter = centerId ?? await activeCenterId;
    if (resolvedCenter == null) return const [];
    final rows = await _database.rawQuery(
      '''
      SELECT ch.*
      FROM ${DatabaseTables.centerChannels} ch
      WHERE ch.center_id = ?
        AND (NOT EXISTS (
               SELECT 1 FROM ${DatabaseTables.myAssignments} a
               WHERE a.center_id = ?
             )
             OR ch.channel IN (
               SELECT a.channel FROM ${DatabaseTables.myAssignments} a
               WHERE a.center_id = ?
             ))
      ORDER BY CASE ch.channel WHEN 'D2D' THEN 1 WHEN 'MRF' THEN 2 ELSE 3 END
    ''',
      [resolvedCenter, resolvedCenter, resolvedCenter],
    );
    return rows.map(CenterChannelModel.fromMap).toList(growable: false);
  }

  Future<List<String>> getAssignedZoneNames({
    String? centerId,
    required String channel,
  }) async {
    final resolvedCenter = centerId ?? await activeCenterId;
    if (resolvedCenter == null) return const [];
    final zoneIds = await _assignedZoneIds(
      centerId: resolvedCenter,
      channel: channel,
    );
    if (zoneIds == null) return const [];
    final placeholders = List.filled(zoneIds.length, '?').join(', ');
    final rows = await _database.query(
      DatabaseTables.zones,
      columns: const ['name'],
      where: 'id IN ($placeholders)',
      whereArgs: zoneIds.toList(growable: false),
      orderBy: 'name COLLATE NOCASE',
    );
    return rows
        .map((row) => row['name'])
        .whereType<String>()
        .where((name) => name.trim().isNotEmpty)
        .toList(growable: false);
  }

  /// 1 for a material (`ci`) that is not offered because it has no price
  /// (the user's rule, 30 Dec 2026): no rate, or a rate of 0, whether the
  /// centre shows prices for the collection type or not. The docs say the
  /// server sends no rate where prices are hidden; the user was told that
  /// such a type then lists nothing, and decided it this way.
  static const _priceMissingSql =
      '(CASE WHEN COALESCE(ci.rate, 0) <= 0 THEN 1 ELSE 0 END)';

  Future<List<ItemModel>> getItems({
    String? centerId,
    required String channel,
    bool selectedOnly = false,
  }) async {
    final resolvedCenter = centerId ?? await activeCenterId;
    if (resolvedCenter == null) return const [];
    final rows = await _database.rawQuery(
      '''
      SELECT i.*,
        CASE WHEN COALESCE(ch.show_price, 0) = 1 THEN ci.rate END AS rate,
        ci.local_name,
        ci.unit_name AS centre_unit,
        ci.unit_factor,
        CASE WHEN ch.show_price = 1 AND ci.unit_factor IS NOT NULL
             THEN ROUND(ci.rate * ci.unit_factor, 2) END AS rate_per_centre_unit,
        COALESCE(ci.is_selected, 0) AS is_selected,
        $_priceMissingSql AS price_missing,
        ci.sort_order,
        ci.item_id AS configured_item_id
      FROM ${DatabaseTables.centerItems} ci
      JOIN ${DatabaseTables.items} i ON i.id = ci.item_id
      JOIN ${DatabaseTables.centerChannels} ch
        ON ch.center_id = ci.center_id AND ch.channel = ci.channel
      WHERE ci.center_id = ? AND ci.channel = ? AND i.is_active = 1
        ${selectedOnly ? 'AND COALESCE(ci.is_selected, 0) = 1' : ''}
      ORDER BY
        CASE WHEN ci.sort_order IS NULL THEN 1 ELSE 0 END,
        ci.sort_order,
        i.name COLLATE NOCASE
    ''',
      [resolvedCenter, channel],
    );
    if (kDebugMode) {
      final configured = rows
          .where((row) => row['configured_item_id'] != null)
          .length;
      final selected = rows
          .where((row) => (row['is_selected'] as num?)?.toInt() == 1)
          .length;
      AppLogger.sqlite(
        'LOAD_ITEMS',
        'center=$resolvedCenter channel=$channel total=${rows.length} '
            'configured=$configured selected=$selected',
      );
    }
    return rows.map(ItemModel.fromMap).toList(growable: false);
  }

  /// The materials New collection offers on [channel]: the ones ticked in
  /// Configure Materials, in their saved order. With [allActive] (23 Dec
  /// 2026, "Add another material") every active material of the channel,
  /// the ticked ones first in their order, then the rest by name.
  /// The materials New collection offers. One without a price is left out
  /// ([_priceMissingSql]); a draft or a rejected collection
  /// ([keepCollectionId]) still gets the lines it has.
  Future<List<ItemModel>> getCollectionMaterials({
    String? centerId,
    required String channel,
    bool allActive = false,
    String? keepCollectionId,
  }) async {
    final resolvedCenter = centerId ?? await activeCenterId;
    if (resolvedCenter == null) return const [];
    final rows = await _database.rawQuery(
      '''
      SELECT i.*,
        CASE WHEN ch.show_price = 1 THEN ci.rate END AS rate,
        ci.local_name,
        ci.unit_name AS centre_unit,
        ci.unit_factor,
        CASE WHEN ch.show_price = 1 AND ci.unit_factor IS NOT NULL
             THEN ROUND(ci.rate * ci.unit_factor, 2) END AS rate_per_centre_unit,
        ci.is_selected,
        ci.sort_order
      FROM ${DatabaseTables.centerItems} ci
      JOIN ${DatabaseTables.items} i ON i.id = ci.item_id
      JOIN ${DatabaseTables.centerChannels} ch
        ON ch.center_id = ci.center_id AND ch.channel = ci.channel
      WHERE ci.center_id = ?
        AND ci.channel = ?
        ${allActive ? '' : 'AND ci.is_selected = 1'}
        AND i.is_active = 1
        AND ($_priceMissingSql = 0
          OR ci.item_id IN (
            SELECT kept.item_id FROM ${DatabaseTables.collectionItems} kept
            WHERE kept.collection_id = ?))
      ORDER BY ${allActive ? 'ci.is_selected DESC, CASE WHEN ci.is_selected = 1 THEN ci.sort_order END,' : 'ci.sort_order,'} i.name COLLATE NOCASE
      ''',
      [resolvedCenter, channel, keepCollectionId],
    );
    if (kDebugMode) {
      AppLogger.sqlite(
        'LOAD_CENTER_ITEMS',
        'center=$resolvedCenter channel=$channel selected_items=${rows.length}',
      );
    }
    return rows.map(ItemModel.fromMap).toList(growable: false);
  }

  Future<void> saveItemConfiguration({
    String? centerId,
    required String channel,
    required String tab,
    required List<ItemModel> items,
  }) async {
    final resolvedCenter = centerId ?? await activeCenterId;
    if (resolvedCenter == null) {
      throw StateError('No active center is available.');
    }
    final normalizedChannel = channel.trim().toUpperCase();
    final normalizedTab = tab.trim().toUpperCase();
    if (!const {'MRF', 'D2D', 'RAMP'}.contains(normalizedChannel)) {
      throw const LocalWriteValidationException(
        'Choose a valid collection channel.',
        field: 'collectionChannel',
      );
    }
    if (!const {'PLASTIC', 'NON_PLASTIC'}.contains(normalizedTab)) {
      throw const LocalWriteValidationException(
        'Choose the Plastic or Non-Plastic tab.',
        field: 'tab',
      );
    }
    if (items.isEmpty) {
      throw const LocalWriteValidationException(
        'Add at least one material before saving.',
        field: 'items',
      );
    }
    final itemIds = items.map((item) => item.id).toList(growable: false);
    if (itemIds.toSet().length != itemIds.length) {
      throw ArgumentError('Material configuration contains duplicate items.');
    }
    final now = DateTime.now().toUtc().toIso8601String();
    final entityId = '$resolvedCenter:$normalizedChannel:$normalizedTab';
    final refs = <String>[resolvedCenter, ...itemIds];
    final body = <String, Object?>{
      'centerId': resolvedCenter,
      'collectionChannel': normalizedChannel,
      'tab': normalizedTab,
      'items': [
        for (var index = 0; index < items.length; index++)
          {
            'itemId': items[index].id,
            'isSelected': items[index].isSelected == true,
            'sortOrder': index,
          },
      ],
    };
    await _database.transaction((txn) async {
      if (itemIds.isNotEmpty) {
        final placeholders = List.filled(itemIds.length, '?').join(',');
        final sourceItemCount = Sqflite.firstIntValue(
          await txn.rawQuery(
            'SELECT COUNT(*) FROM ${DatabaseTables.items} '
            'WHERE id IN ($placeholders) AND is_active = 1 '
            "AND CASE WHEN ? = 'PLASTIC' THEN material_type = 'PLASTIC' "
            "ELSE material_type IN ('NON_PLASTIC', 'MIXED') END",
            [...itemIds, normalizedTab],
          ),
        );
        if (sourceItemCount != itemIds.length) {
          throw StateError(
            'Material configuration contains an item missing from the '
            '${DatabaseTables.items} table.',
          );
        }
      }

      for (var index = 0; index < items.length; index++) {
        final item = items[index];
        await txn.insert(DatabaseTables.centerItems, {
          'center_id': resolvedCenter,
          'channel': normalizedChannel,
          'item_id': item.id,
          'is_selected': item.isSelected == true ? 1 : 0,
          'sort_order': index,
          'rate': item.rate,
          'sync_state': 'pending',
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
        final values = <String, Object?>{
          'is_selected': item.isSelected == true ? 1 : 0,
          'sort_order': index,
          'sync_state': 'pending',
        };
        if (item.rate != null) values['rate'] = item.rate;
        final changed = await txn.update(
          DatabaseTables.centerItems,
          values,
          where: 'center_id = ? AND channel = ? AND item_id = ?',
          whereArgs: [resolvedCenter, normalizedChannel, item.id],
        );
        if (changed != 1) {
          throw StateError(
            'Material configuration could not be stored for '
            '$resolvedCenter/$normalizedChannel/${item.id}.',
          );
        }
      }

      final updated = await OutboxQueue.updateQueued(
        txn,
        entity: DatabaseTables.centerItems,
        entityId: entityId,
        kind: 'item_config',
        body: body,
        refs: refs,
      );
      if (updated == 0) {
        await OutboxQueue.enqueue(
          txn,
          method: 'PUT',
          path: '/item-config',
          body: body,
          entity: DatabaseTables.centerItems,
          entityId: entityId,
          kind: 'item_config',
          refs: refs,
          createdAt: now,
        );
      }
    });
    if (kDebugMode) {
      await _debugLogMaterialConfigCommit(
        centerId: resolvedCenter,
        channel: normalizedChannel,
        tab: normalizedTab,
        itemIds: itemIds,
      );
    }
  }

  Future<void> _debugLogMaterialConfigCommit({
    required String centerId,
    required String channel,
    required String tab,
    required List<String> itemIds,
  }) async {
    try {
      final entityId = '$centerId:$channel:$tab';
      final placeholders = List.filled(itemIds.length, '?').join(',');
      final counts = itemIds.isEmpty
          ? <String, Object?>{
              'stored_count': 0,
              'selected_count': 0,
              'pending_count': 0,
            }
          : (await _database.rawQuery(
              '''
              SELECT COUNT(*) AS stored_count,
                SUM(CASE WHEN is_selected = 1 THEN 1 ELSE 0 END)
                  AS selected_count,
                SUM(CASE WHEN sync_state = 'pending' THEN 1 ELSE 0 END)
                  AS pending_count
              FROM ${DatabaseTables.centerItems}
              WHERE center_id = ? AND channel = ?
                AND item_id IN ($placeholders)
              ''',
              [centerId, channel, ...itemIds],
            )).single;
      final outbox = await _database.query(
        DatabaseTables.outbox,
        columns: const ['seq', 'method', 'path', 'kind', 'status'],
        where: 'entity = ? AND entity_id = ? AND kind = ?',
        whereArgs: [DatabaseTables.centerItems, entityId, 'item_config'],
        orderBy: 'seq DESC',
        limit: 1,
      );
      final storedCount = (counts['stored_count'] as num?)?.toInt() ?? 0;
      if (storedCount != itemIds.length || outbox.isEmpty) {
        AppLogger.sqliteError(
          'VERIFY',
          'Material configuration commit failed | '
              'center=$centerId channel=$channel tab=$tab '
              'rows=$storedCount/${itemIds.length} '
              'outbox_stored=${outbox.isNotEmpty}',
        );
        return;
      }

      final queued = outbox.single;
      AppLogger.sqlite(
        'COMMIT',
        'Material configuration stored | '
            'center=$centerId channel=$channel tab=$tab '
            'rows=$storedCount selected=${counts['selected_count'] ?? 0} '
            'pending=${counts['pending_count'] ?? 0} '
            'outbox_seq=${queued['seq']} method=${queued['method']} '
            'kind=${queued['kind']} queue_status=${queued['status']} '
            'path=${queued['path']}',
      );
    } catch (error) {
      AppLogger.sqliteError(
        'VERIFY',
        'Material configuration verification log failed | '
            'center=$centerId channel=$channel tab=$tab error=$error',
      );
    }
  }

  Future<List<VehicleModel>> getVehicles({
    String? centerId,
    bool activeOnly = true,
  }) async {
    final resolvedCenter = centerId ?? await activeCenterId;
    if (resolvedCenter == null) return const [];
    final zoneIds = await _assignedZoneIds(
      centerId: resolvedCenter,
      channel: 'D2D',
    );
    final zoneFilter = zoneIds == null
        ? ''
        : 'AND (v.zone_id IS NULL OR v.zone_id IN '
              '(${List.filled(zoneIds.length, '?').join(', ')}))';
    final rows = await _database.rawQuery(
      '''
      SELECT v.* FROM ${DatabaseTables.vehicles} v
      WHERE (v.center_id = ? OR v.center_id IS NULL)
        ${activeOnly ? 'AND v.is_active = 1' : ''}
        $zoneFilter
      ORDER BY v.center_id IS NULL, v.plate_number COLLATE NOCASE
    ''',
      [resolvedCenter, ...?zoneIds],
    );
    return rows.map(VehicleModel.fromMap).toList(growable: false);
  }

  Future<void> saveVehicle(VehicleModel vehicle, {required bool isNew}) async {
    final plateNumber = VehicleRegistrationNumber.normalize(
      vehicle.plateNumber,
    );
    if (plateNumber == null) {
      throw ArgumentError.value(
        vehicle.plateNumber,
        'plateNumber',
        'Enter the vehicle number in the format GJ-05-BX-1234.',
      );
    }
    if (isNew && vehicle.centerId?.trim().isNotEmpty != true) {
      throw ArgumentError.value(
        vehicle.centerId,
        'centerId',
        'Collection center is required.',
      );
    }
    final now = DateTime.now().toUtc().toIso8601String();
    final driverName = vehicle.driverName?.trim();
    final normalizedDriverName = driverName?.isEmpty == true
        ? null
        : driverName;
    if ((normalizedDriverName?.length ?? 0) > 100) {
      throw const LocalWriteValidationException(
        'Driver name must be 100 characters or fewer.',
        field: 'driverName',
      );
    }
    final refs = <String>[if (vehicle.centerId != null) vehicle.centerId!];
    await _database.transaction((txn) async {
      final duplicateRows = await txn.rawQuery(
        '''
        SELECT id
        FROM ${DatabaseTables.vehicles}
        WHERE REPLACE(REPLACE(UPPER(plate_number), '-', ''), ' ', '') =
              REPLACE(REPLACE(UPPER(?), '-', ''), ' ', '')
          AND id <> ?
        LIMIT 1
        ''',
        [plateNumber, vehicle.id],
      );
      if (duplicateRows.isNotEmpty) {
        throw DuplicateVehicleRegistrationException(plateNumber);
      }
      final storedRows = await txn.query(
        DatabaseTables.vehicles,
        where: 'id = ?',
        whereArgs: [vehicle.id],
        limit: 1,
      );
      final stored = storedRows.isEmpty ? null : storedRows.single;
      final queuedUpserts = await txn.query(
        DatabaseTables.outbox,
        columns: const ['method', 'body'],
        where:
            "entity = ? AND entity_id = ? AND kind = 'upsert' "
            "AND status = 'queued'",
        whereArgs: [DatabaseTables.vehicles, vehicle.id],
        limit: 1,
      );
      final queuedPut =
          queuedUpserts.isNotEmpty && queuedUpserts.single['method'] == 'PUT';
      final storedDriver = stored?['driver_name']?.toString().trim();
      final normalizedStoredDriver = storedDriver?.isEmpty == true
          ? null
          : storedDriver;
      final keepsExistingDriver =
          !isNew && !queuedPut && normalizedDriverName == null;
      final effectiveDriverName = keepsExistingDriver
          ? normalizedStoredDriver
          : normalizedDriverName;
      var body = <String, Object?>{};
      if (isNew || queuedPut) {
        body.addAll({
          'centerId': vehicle.centerId,
          'plateNumber': plateNumber,
          'driverName': ?normalizedDriverName,
        });
      } else {
        if (stored == null || stored['plate_number'] != plateNumber) {
          body['plateNumber'] = plateNumber;
        }
        if (normalizedDriverName != null &&
            (stored == null ||
                normalizedStoredDriver != normalizedDriverName)) {
          body['driverName'] = normalizedDriverName;
        }
        if (queuedUpserts.isNotEmpty) {
          final rawQueuedBody = queuedUpserts.single['body'] as String?;
          final decodedQueuedBody = rawQueuedBody == null
              ? null
              : jsonDecode(rawQueuedBody);
          if (decodedQueuedBody is Map) {
            final cumulativeBody = Map<String, Object?>.from(decodedQueuedBody);
            if (cumulativeBody.containsKey('plateNumber')) {
              cumulativeBody['plateNumber'] = plateNumber;
            }
            if (normalizedDriverName != null &&
                cumulativeBody.containsKey('driverName')) {
              cumulativeBody['driverName'] = normalizedDriverName;
            }
            cumulativeBody.addAll(body);
            body = cumulativeBody;
          }
        }
      }

      if (body.isEmpty) return;
      await _upsertById(txn, DatabaseTables.vehicles, {
        ...vehicle.toMap(),
        'plate_number': plateNumber,
        'driver_name': effectiveDriverName,
        'sync_state': 'pending',
      });

      final updated = await OutboxQueue.updateQueued(
        txn,
        entity: DatabaseTables.vehicles,
        entityId: vehicle.id,
        kind: 'upsert',
        body: body,
        refs: refs,
      );
      if (updated == 0) {
        await OutboxQueue.enqueue(
          txn,
          method: isNew ? 'PUT' : 'PATCH',
          path: '/vehicles/${vehicle.id}',
          body: body,
          entity: DatabaseTables.vehicles,
          entityId: vehicle.id,
          kind: 'upsert',
          refs: refs,
          createdAt: now,
        );
      }
    });
    if (kDebugMode) await _debugLogVehicleCommit(vehicle.id);
  }

  Future<void> _debugLogVehicleCommit(String vehicleId) async {
    try {
      final vehicles = await _database.query(
        DatabaseTables.vehicles,
        columns: const [
          'id',
          'center_id',
          'plate_number',
          'is_active',
          'sync_state',
        ],
        where: 'id = ?',
        whereArgs: [vehicleId],
        limit: 1,
      );
      final outbox = await _database.query(
        DatabaseTables.outbox,
        columns: const ['seq', 'method', 'path', 'kind', 'status'],
        where: 'entity = ? AND entity_id = ? AND kind = ?',
        whereArgs: [DatabaseTables.vehicles, vehicleId, 'upsert'],
        orderBy: 'seq DESC',
        limit: 1,
      );
      if (vehicles.isEmpty || outbox.isEmpty) {
        AppLogger.sqliteError(
          'VERIFY',
          'Vehicle commit failed | '
              'vehicle_id=$vehicleId vehicle_stored=${vehicles.isNotEmpty} '
              'outbox_stored=${outbox.isNotEmpty}',
        );
        return;
      }

      final vehicle = vehicles.single;
      final queued = outbox.single;
      AppLogger.sqlite(
        'COMMIT',
        'Vehicle stored | '
            'vehicle_id=$vehicleId center=${vehicle['center_id']} '
            'plate=${vehicle['plate_number']} '
            'is_active=${vehicle['is_active']} '
            'sync_state=${vehicle['sync_state']} '
            'outbox_seq=${queued['seq']} method=${queued['method']} '
            'kind=${queued['kind']} queue_status=${queued['status']} '
            'path=${queued['path']}',
      );
    } catch (error) {
      AppLogger.sqliteError(
        'VERIFY',
        'Vehicle verification log failed | '
            'vehicle_id=$vehicleId error=$error',
      );
    }
  }

  Future<void> setVehicleActive(VehicleModel vehicle, bool active) async {
    final now = DateTime.now().toUtc().toIso8601String();
    await _database.transaction((txn) async {
      await txn.update(
        DatabaseTables.vehicles,
        {'is_active': active ? 1 : 0, 'sync_state': 'pending'},
        where: 'id = ?',
        whereArgs: [vehicle.id],
      );
      await OutboxQueue.enqueue(
        txn,
        method: 'POST',
        path: '/vehicles/${vehicle.id}/status',
        body: {'isActive': active},
        entity: DatabaseTables.vehicles,
        entityId: vehicle.id,
        kind: 'status',
        createdAt: now,
      );
    });
  }

  Future<List<MrfPersonModel>> getMrfPeople({
    String? centerId,
    String? role,
    bool activeOnly = true,
    bool? isActive,
    bool allCenters = false,
  }) async {
    final conditions = <String>[];
    final args = <Object?>[];
    String? resolvedCenter;
    if (!allCenters) {
      resolvedCenter = centerId ?? await activeCenterId;
      if (resolvedCenter == null) return const [];
      conditions.add('center_id = ?');
      args.add(resolvedCenter);
    }
    if (isActive != null) {
      conditions.add('is_active = ?');
      args.add(isActive ? 1 : 0);
    } else if (activeOnly) {
      conditions.add('is_active = 1');
    }
    if (role != null && role.isNotEmpty) {
      conditions.add('role = ?');
      args.add(role);
    }
    if (!allCenters && role?.toUpperCase() == 'LABOUR') {
      final zoneIds = await _assignedZoneIds(
        centerId: resolvedCenter!,
        channel: 'MRF',
      );
      if (zoneIds != null) {
        conditions.add(
          '(zone_id IS NULL OR zone_id IN '
          '(${List.filled(zoneIds.length, '?').join(', ')}))',
        );
        args.addAll(zoneIds);
      }
    }
    final rows = await _database.query(
      DatabaseTables.mrfPeople,
      where: conditions.join(' AND '),
      whereArgs: args,
      orderBy:
          '${allCenters ? 'center_id, ' : ''}'
          "CASE UPPER(role) WHEN 'SUPERVISOR' THEN 0 ELSE 1 END, "
          'name COLLATE NOCASE',
    );
    return rows.map(MrfPersonModel.fromMap).toList(growable: false);
  }

  Future<MrfPersonModel?> getOtherActiveMrfSupervisor({
    required String centerId,
    required String personId,
  }) async {
    final rows = await _database.query(
      DatabaseTables.mrfPeople,
      columns: const [
        'id',
        'number',
        'center_id',
        'name',
        'phone',
        'id_number',
        'photo_url',
        'is_active',
        'role',
        'sync_state',
      ],
      where:
          "center_id = ? AND UPPER(role) = 'SUPERVISOR' "
          'AND is_active = 1 AND id <> ?',
      whereArgs: [centerId, personId],
      orderBy: 'name COLLATE NOCASE',
      limit: 1,
    );
    return rows.isEmpty ? null : MrfPersonModel.fromMap(rows.single);
  }

  Future<void> saveMrfPerson(
    MrfPersonModel person, {
    required bool isNew,
  }) async {
    final normalizedName = person.name.trim();
    if (normalizedName.length < 2 || normalizedName.length > 255) {
      throw const LocalWriteValidationException(
        'Full name must be between 2 and 255 characters.',
        field: 'name',
      );
    }
    final normalizedCenterId = person.centerId.trim();
    if (normalizedCenterId.isEmpty) {
      throw ArgumentError.value(
        person.centerId,
        'centerId',
        'Center is required.',
      );
    }
    final normalizedPhone = _normalizeIndianPhone(person.phone);
    final normalizedRole = person.role.trim().toUpperCase() == 'SUPERVISOR'
        ? 'SUPERVISOR'
        : 'LABOUR';
    final normalizedIdNumber = person.idNumber?.trim();
    final normalizedPhotoUrl = person.photoUrl?.trim();
    if ((normalizedIdNumber?.length ?? 0) > 100) {
      throw const LocalWriteValidationException(
        'ID number must be 100 characters or fewer.',
        field: 'idNumber',
      );
    }
    if (normalizedRole == 'SUPERVISOR' && person.isActive) {
      final conflict = await getOtherActiveMrfSupervisor(
        centerId: normalizedCenterId,
        personId: person.id,
      );
      if (conflict != null) {
        throw StateError(
          '${conflict.name} is already the active MRF supervisor for this center.',
        );
      }
    }

    final personBody = <String, Object?>{
      'name': normalizedName,
      'phone': normalizedPhone,
      if (normalizedIdNumber?.isNotEmpty == true)
        'idNumber': normalizedIdNumber,
      if (normalizedPhotoUrl?.isNotEmpty == true)
        'photoUrl': normalizedPhotoUrl,
      'role': normalizedRole,
    };
    final now = DateTime.now().toUtc().toIso8601String();
    await _database.transaction((txn) async {
      final center = await txn.query(
        DatabaseTables.centers,
        columns: const ['id'],
        where: 'id = ?',
        whereArgs: [normalizedCenterId],
        limit: 1,
      );
      if (center.isEmpty) {
        throw StateError('The selected center is not available locally.');
      }
      final duplicateName = await txn.query(
        DatabaseTables.mrfPeople,
        columns: const ['id'],
        where: 'center_id = ? AND LOWER(TRIM(name)) = LOWER(?) AND id <> ?',
        whereArgs: [normalizedCenterId, normalizedName, person.id],
        limit: 1,
      );
      if (duplicateName.isNotEmpty) {
        throw const LocalWriteValidationException(
          'An MRF person with this name already exists at this center.',
          field: 'name',
        );
      }
      final queuedUpserts = await txn.query(
        DatabaseTables.outbox,
        columns: const ['method'],
        where:
            "entity = ? AND entity_id = ? AND kind = 'upsert' "
            "AND status = 'queued'",
        whereArgs: [DatabaseTables.mrfPeople, person.id],
        limit: 1,
      );
      final queuedPut =
          queuedUpserts.isNotEmpty && queuedUpserts.single['method'] == 'PUT';
      final body = <String, Object?>{
        if (isNew || queuedPut) 'centerId': normalizedCenterId,
        ...personBody,
      };
      await _upsertById(txn, DatabaseTables.mrfPeople, {
        ...person.toMap(),
        'center_id': normalizedCenterId,
        'name': normalizedName,
        'phone': normalizedPhone,
        'id_number': normalizedIdNumber?.isEmpty == true
            ? null
            : normalizedIdNumber,
        'photo_url': normalizedPhotoUrl?.isEmpty == true
            ? null
            : normalizedPhotoUrl,
        'role': normalizedRole,
        'sync_state': 'pending',
      });
      final updated = await OutboxQueue.updateQueued(
        txn,
        entity: DatabaseTables.mrfPeople,
        entityId: person.id,
        kind: 'upsert',
        body: body,
        refs: [normalizedCenterId],
      );
      if (updated == 0) {
        await OutboxQueue.enqueue(
          txn,
          method: isNew ? 'PUT' : 'PATCH',
          path: '/mrf-people/${person.id}',
          body: body,
          entity: DatabaseTables.mrfPeople,
          entityId: person.id,
          kind: 'upsert',
          refs: [normalizedCenterId],
          createdAt: now,
        );
      }
    });
  }

  Future<void> setMrfPersonActive(MrfPersonModel person, bool active) async {
    final now = DateTime.now().toUtc().toIso8601String();
    await _database.transaction((txn) async {
      if (active && person.role.trim().toUpperCase() == 'SUPERVISOR') {
        final conflicts = await txn.query(
          DatabaseTables.mrfPeople,
          columns: const ['id'],
          where:
              "center_id = ? AND UPPER(role) = 'SUPERVISOR' AND is_active = 1 AND id <> ?",
          whereArgs: [person.centerId, person.id],
          limit: 1,
        );
        if (conflicts.isNotEmpty) {
          throw const LocalWriteValidationException(
            'This center already has an active MRF supervisor.',
            field: 'isActive',
          );
        }
      }
      final changed = await txn.update(
        DatabaseTables.mrfPeople,
        {'is_active': active ? 1 : 0, 'sync_state': 'pending'},
        where: 'id = ?',
        whereArgs: [person.id],
      );
      if (changed != 1) {
        throw StateError('MRF person is not available locally.');
      }
      await OutboxQueue.enqueue(
        txn,
        method: 'POST',
        path: '/mrf-people/${person.id}/status',
        body: {'isActive': active},
        entity: DatabaseTables.mrfPeople,
        entityId: person.id,
        kind: 'status',
        refs: [person.centerId],
        createdAt: now,
      );
    });
  }

  String _normalizeIndianPhone(String? phone) {
    final digits = (phone ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    final normalized = digits.length == 12 && digits.startsWith('91')
        ? digits.substring(2)
        : digits;
    if (RegExp(r'^[6-9][0-9]{9}$').hasMatch(normalized)) {
      return normalized;
    }
    throw ArgumentError.value(
      phone,
      'phone',
      'Enter a valid 10-digit Indian mobile number.',
    );
  }

  Future<List<RagpickerModel>> getRagpickers({
    String? centerId,
    String search = '',
    bool activeOnly = false,
  }) async {
    final resolvedCenter = centerId ?? await activeCenterId;
    if (resolvedCenter == null) return const [];
    final conditions = <String>['center_id = ?'];
    final args = <Object?>[resolvedCenter];
    if (activeOnly) conditions.add('is_active = 1');
    final zoneIds = await _assignedZoneIds(
      centerId: resolvedCenter,
      channel: 'RAMP',
    );
    if (zoneIds != null) {
      conditions.add(
        '(zone_id IS NULL OR zone_id IN '
        '(${List.filled(zoneIds.length, '?').join(', ')}))',
      );
      args.addAll(zoneIds);
    }
    if (search.trim().isNotEmpty) {
      conditions.add('(name LIKE ? OR phone LIKE ?)');
      final like = '%${search.trim()}%';
      args.addAll([like, like]);
    }
    final rows = await _database.query(
      DatabaseTables.ragpickers,
      where: conditions.join(' AND '),
      whereArgs: args,
      orderBy: 'is_active DESC, name COLLATE NOCASE',
    );
    return rows.map(RagpickerModel.fromMap).toList(growable: false);
  }

  /// Android's system SQLite is not guaranteed to include the JSON1 extension,
  /// so assignment JSON is decoded in Dart instead of queried with json_each().
  /// A null result means there is no non-empty zone restriction for the channel.
  Future<Set<String>?> _assignedZoneIds({
    required String centerId,
    required String channel,
  }) async {
    final rows = await _database.query(
      DatabaseTables.myAssignments,
      columns: const ['zone_ids'],
      where: 'center_id = ? AND channel = ?',
      whereArgs: [centerId, channel.trim().toUpperCase()],
    );
    final zoneIds = <String>{};
    for (final row in rows) {
      final encoded = row['zone_ids'] as String?;
      if (encoded == null || encoded.trim().isEmpty) continue;
      try {
        final decoded = jsonDecode(encoded);
        if (decoded is! List) continue;
        for (final value in decoded) {
          if (value is String && value.trim().isNotEmpty) {
            zoneIds.add(value);
          }
        }
      } on FormatException {
        AppLogger.sqliteError(
          'ASSIGNMENTS',
          'Ignoring malformed zone_ids for center=$centerId channel=$channel',
        );
      }
    }
    return zoneIds.isEmpty ? null : zoneIds;
  }

  Future<void> saveRagpicker(
    RagpickerModel ragpicker, {
    String? localPhotoPath,
    List<String>? localPhotoPaths,
  }) async {
    final normalizedName = ragpicker.name.trim();
    if (normalizedName.length < 2 || normalizedName.length > 255) {
      throw const LocalWriteValidationException(
        'Name must be between 2 and 255 characters.',
        field: 'name',
      );
    }
    final phoneDigits = (ragpicker.phone ?? '').replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );
    final normalizedPhone = phoneDigits.length > 10
        ? phoneDigits.substring(phoneDigits.length - 10)
        : phoneDigits;
    if (!RegExp(r'^[6-9][0-9]{9}$').hasMatch(normalizedPhone)) {
      throw const LocalWriteValidationException(
        'Enter a valid 10-digit Indian mobile number.',
        field: 'phone',
      );
    }
    final normalizedIdNumber = ragpicker.idNumber?.trim();
    if ((normalizedIdNumber?.length ?? 0) > 100) {
      throw const LocalWriteValidationException(
        'ID number must be 100 characters or fewer.',
        field: 'idNumber',
      );
    }
    final effectiveLocalPaths =
        (localPhotoPaths ??
                (localPhotoPath != null ? [localPhotoPath] : const <String>[]))
            .map((p) => p.trim())
            .where((p) => p.isNotEmpty)
            .toList(growable: false);
    final hasNewPhotos = effectiveLocalPaths.isNotEmpty;
    final now = DateTime.now().toUtc().toIso8601String();
    final photoIds = <String>[];
    final photoSizes = <String, int?>{};
    for (final path in effectiveLocalPaths) {
      photoIds.add(UuidGenerator.v4());
      photoSizes[path] = await _localFileSize(path);
    }
    final blockingPhotoIds = photoIds;
    final primaryPhotoRef = photoIds.isNotEmpty
        ? photoIds.first
        : (ragpicker.photoUrls.isNotEmpty
              ? ragpicker.photoUrls.first
              : ragpicker.photoUrl);
    final body = <String, Object?>{
      'centerId': ragpicker.centerId,
      'name': normalizedName,
      'phone': normalizedPhone,
      'idNumber': normalizedIdNumber?.isEmpty == true
          ? null
          : normalizedIdNumber,
      'photoUrl': primaryPhotoRef,
    };
    var outboxSeq = -1;
    await _database.transaction((txn) async {
      final duplicateName = await txn.query(
        DatabaseTables.ragpickers,
        columns: const ['id'],
        where: 'center_id = ? AND LOWER(TRIM(name)) = LOWER(?) AND id <> ?',
        whereArgs: [ragpicker.centerId, normalizedName, ragpicker.id],
        limit: 1,
      );
      if (duplicateName.isNotEmpty) {
        throw const LocalWriteValidationException(
          'A ragpicker with this name already exists at this center.',
          field: 'name',
        );
      }
      for (var i = 0; i < effectiveLocalPaths.length; i++) {
        final path = effectiveLocalPaths[i];
        final id = photoIds[i];
        await txn.insert(DatabaseTables.photos, {
          'id': id,
          'owner_table': DatabaseTables.ragpickers,
          'owner_id': ragpicker.id,
          'field': 'profile',
          // Exact enum documented by POST /mobile/uploads/batch.
          'purpose': 'RAGPICKER',
          'content_type': 'image/jpeg',
          'local_path': path,
          'status': 'local',
          'size_bytes': photoSizes[path],
          'created_at': now,
        });
      }
      final storedPhotoUrl = () {
        if (ragpicker.photoUrls.isNotEmpty) {
          return ragpicker.photoUrls.length == 1
              ? ragpicker.photoUrls.first
              : jsonEncode(ragpicker.photoUrls);
        }
        if (hasNewPhotos) {
          return effectiveLocalPaths.length == 1
              ? effectiveLocalPaths.first
              : jsonEncode(effectiveLocalPaths);
        }
        return ragpicker.photoUrl;
      }();
      await _upsertById(txn, DatabaseTables.ragpickers, {
        ...ragpicker.toMap(),
        'name': normalizedName,
        'phone': normalizedPhone,
        'id_number': normalizedIdNumber?.isEmpty == true
            ? null
            : normalizedIdNumber,
        'photo_url': storedPhotoUrl,
        'sync_state': 'pending',
      });
      final updated = await OutboxQueue.updateQueued(
        txn,
        entity: DatabaseTables.ragpickers,
        entityId: ragpicker.id,
        kind: 'upsert',
        body: body,
        refs: [ragpicker.centerId],
        blockingPhotoIds: blockingPhotoIds,
      );
      if (updated == 0) {
        outboxSeq = await OutboxQueue.enqueue(
          txn,
          method: 'PUT',
          path: '/ragpickers/${ragpicker.id}',
          body: body,
          entity: DatabaseTables.ragpickers,
          entityId: ragpicker.id,
          kind: 'upsert',
          refs: [ragpicker.centerId],
          blockingPhotoIds: blockingPhotoIds,
          createdAt: now,
        );
      } else {
        await txn.update(
          DatabaseTables.outbox,
          {'method': 'PUT', 'path': '/ragpickers/${ragpicker.id}'},
          where:
              "entity = ? AND entity_id = ? AND kind = 'upsert' "
              "AND status = 'queued'",
          whereArgs: [DatabaseTables.ragpickers, ragpicker.id],
        );
      }
      await txn.delete(
        DatabaseTables.photos,
        where:
            'owner_table = ? AND owner_id = ? '
            "AND status IN ('local', 'failed')"
            '${photoIds.isEmpty ? '' : ' AND id NOT IN (${List.filled(photoIds.length, '?').join(', ')})'}',
        whereArgs: [DatabaseTables.ragpickers, ragpicker.id, ...photoIds],
      );
    });
    if (kDebugMode) {
      AppLogger.sqlite(
        'COMMIT',
        'Ragpicker stored | '
            'ragpicker_id=${ragpicker.id} center=${ragpicker.centerId} '
            'photo=${photoIds.isNotEmpty ? 'queued' : 'none'} '
            'sync_state=pending '
            '${outboxSeq < 0 ? 'outbox=updated' : 'outbox_seq=$outboxSeq'} '
            'method=PUT '
            'path=/ragpickers/${ragpicker.id}',
      );
    }
  }

  Future<List<String>> getRagpickerPhotoSources(String ragpickerId) async {
    final rows = await _database.query(
      DatabaseTables.ragpickers,
      columns: const ['photo_url'],
      where: 'id = ?',
      whereArgs: [ragpickerId],
      limit: 1,
    );
    final stored = rows.isEmpty
        ? const <String>[]
        : _decodeStringListOrSingle(rows.single['photo_url']);
    final photoRows = await _database.query(
      DatabaseTables.photos,
      columns: const ['id', 'local_path', 'remote_url', 'created_at'],
      where: 'owner_table = ? AND owner_id = ?',
      whereArgs: [DatabaseTables.ragpickers, ragpickerId],
      orderBy: 'created_at ASC',
    );
    return _photoSourcesForReferences(stored, photoRows);
  }

  static List<String> _decodeStringListOrSingle(Object? value) {
    if (value is List) {
      return value.map((item) => item.toString()).toList(growable: false);
    }
    if (value is! String || value.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(value);
      if (decoded is List) {
        return decoded.map((item) => item.toString()).toList(growable: false);
      }
    } catch (_) {}
    return [value];
  }

  Future<void> setRagpickerActive(RagpickerModel ragpicker, bool active) async {
    final now = DateTime.now().toUtc().toIso8601String();
    await _database.transaction((txn) async {
      if (!active) {
        final openCollections = await txn.query(
          DatabaseTables.collections,
          columns: const ['id'],
          where: "ragpicker_id = ? AND UPPER(status) IN ('DRAFT', 'SUBMITTED')",
          whereArgs: [ragpicker.id],
          limit: 1,
        );
        if (openCollections.isNotEmpty) {
          throw const LocalWriteValidationException(
            'This ragpicker has an open collection and cannot be deactivated yet.',
            field: 'isActive',
          );
        }
      }
      await txn.update(
        DatabaseTables.ragpickers,
        {'is_active': active ? 1 : 0, 'sync_state': 'pending'},
        where: 'id = ?',
        whereArgs: [ragpicker.id],
      );
      await OutboxQueue.enqueue(
        txn,
        method: 'POST',
        path: '/ragpickers/${ragpicker.id}/status',
        body: {'isActive': active},
        entity: DatabaseTables.ragpickers,
        entityId: ragpicker.id,
        kind: 'status',
        createdAt: now,
      );
    });
  }

  Future<List<ExpenseCategoryModel>> getExpenseCategories({
    String? centerId,
  }) async {
    final resolvedCenter = centerId ?? await activeCenterId;
    if (resolvedCenter == null) return const [];
    final rows = await _database.query(
      DatabaseTables.expenseCategories,
      where: 'center_id = ? AND is_active = 1',
      whereArgs: [resolvedCenter],
      orderBy: 'name COLLATE NOCASE',
    );
    return rows.map(ExpenseCategoryModel.fromMap).toList(growable: false);
  }

  /// The chosen category's active subcategories; empty: no second picker.
  Future<List<ExpenseSubcategoryModel>> getExpenseSubcategories(
    String categoryId,
  ) async {
    final rows = await _database.query(
      DatabaseTables.expenseSubcategories,
      where: 'category_id = ? AND is_active = 1',
      whereArgs: [categoryId],
      orderBy: 'name COLLATE NOCASE',
    );
    return rows.map(ExpenseSubcategoryModel.fromMap).toList(growable: false);
  }

  Future<List<CenterPersonModel>> getCenterPeople({
    String? centerId,
    bool agentsOnly = false,
  }) async {
    final resolvedCenter = centerId ?? await activeCenterId;
    if (resolvedCenter == null) return const [];
    final rows = await _database.query(
      DatabaseTables.centerPeople,
      where: 'center_id = ?${agentsOnly ? ' AND is_agent = 1' : ''}',
      whereArgs: [resolvedCenter],
      orderBy: 'name COLLATE NOCASE',
    );
    return rows.map(CenterPersonModel.fromMap).toList(growable: false);
  }

  Future<List<DestinationModel>> getDestinations() async {
    final centerId = await activeCenterId;
    final rows = await _database.query(
      DatabaseTables.destinations,
      where: centerId == null ? null : 'id <> ?',
      whereArgs: centerId == null ? null : [centerId],
      orderBy: 'company_code IS NOT NULL, name COLLATE NOCASE',
    );
    return rows.map(DestinationModel.fromMap).toList(growable: false);
  }

  Future<List<CenterPriceModel>> getCenterPrices({String? centerId}) async {
    final resolvedCenter = centerId ?? await activeCenterId;
    if (resolvedCenter == null) return const [];
    final rows = await _database.rawQuery(
      '''
      SELECT p.*, i.name AS item_name, i.category_name, i.unit_code,
        (SELECT r.requested_rate FROM ${DatabaseTables.priceRequests} r
         WHERE r.center_id = p.center_id AND r.item_id = p.item_id
           AND r.status = 'PENDING' LIMIT 1) AS waiting_rate
      FROM ${DatabaseTables.centerPrices} p
      JOIN ${DatabaseTables.items} i ON i.id = p.item_id
      WHERE p.center_id = ? AND i.is_active = 1
      ORDER BY i.category_name COLLATE NOCASE, i.name COLLATE NOCASE
    ''',
      [resolvedCenter],
    );
    return rows.map(CenterPriceModel.fromMap).toList(growable: false);
  }

  Future<List<PriceRequestModel>> getPriceRequests({String? centerId}) async {
    final resolvedCenter = centerId ?? await activeCenterId;
    if (resolvedCenter == null) return const [];
    final rows = await _database.rawQuery(
      '''
      SELECT r.*, i.name AS item_name, i.unit_code, c.name AS center_name
      FROM ${DatabaseTables.priceRequests} r
      JOIN ${DatabaseTables.items} i ON i.id = r.item_id
      JOIN ${DatabaseTables.centers} c ON c.id = r.center_id
      WHERE r.center_id = ?
      ORDER BY CASE r.status WHEN 'PENDING' THEN 0 ELSE 1 END,
               r.raised_at DESC
    ''',
      [resolvedCenter],
    );
    return rows.map(PriceRequestModel.fromMap).toList(growable: false);
  }

  Future<PriceRequestModel?> getPriceRequest(String id) async {
    final rows = await _database.rawQuery(
      '''
      SELECT r.*, i.name AS item_name, i.unit_code, c.name AS center_name
      FROM ${DatabaseTables.priceRequests} r
      JOIN ${DatabaseTables.items} i ON i.id = r.item_id
      JOIN ${DatabaseTables.centers} c ON c.id = r.center_id
      WHERE r.id = ?
      LIMIT 1
      ''',
      [id],
    );
    return rows.isEmpty ? null : PriceRequestModel.fromMap(rows.single);
  }

  Future<String> savePriceRequest({
    required String itemId,
    required double requestedRate,
    required String reason,
  }) async {
    if (!requestedRate.isFinite ||
        requestedRate < 0 ||
        requestedRate > 99999999.99 ||
        !_hasAtMostDecimalPlaces(requestedRate, 2)) {
      throw const LocalWriteValidationException(
        'Enter a price from 0 to 99,999,999.99 with up to 2 decimals.',
        field: 'requestedRate',
      );
    }
    final normalizedReason = reason.trim();
    if (normalizedReason.isEmpty || normalizedReason.length > 1000) {
      throw const LocalWriteValidationException(
        'Enter a reason of up to 1000 characters.',
        field: 'reason',
      );
    }
    final centerId = await activeCenterId;
    final userId = await currentUserId;
    final profile = await getProfile();
    if (centerId == null || userId == null) {
      throw StateError('Profile or active center is unavailable.');
    }
    final id = UuidGenerator.v4();
    final now = DateTime.now().toUtc().toIso8601String();
    await _database.runInTransaction((txn) async {
      final pending = await txn.query(
        DatabaseTables.priceRequests,
        columns: const ['id'],
        where: "center_id = ? AND item_id = ? AND status = 'PENDING'",
        whereArgs: [centerId, itemId],
        limit: 1,
      );
      if (pending.isNotEmpty) {
        throw const LocalWriteValidationException(
          'A change of this price is already waiting for a decision.',
          field: 'materialItemId',
        );
      }
      final prices = await txn.query(
        DatabaseTables.centerPrices,
        where: 'center_id = ? AND item_id = ?',
        whereArgs: [centerId, itemId],
        limit: 1,
      );
      if (prices.isEmpty) {
        throw StateError('This material has no price record at the center.');
      }
      final price = prices.single;
      await txn.insert(DatabaseTables.priceRequests, {
        'id': id,
        'center_id': centerId,
        'item_id': itemId,
        'current_rate': price['rate'],
        'current_from_name': price['from_name'],
        'current_from_level': price['from_level'],
        'requested_rate': requestedRate,
        'reason': normalizedReason,
        'status': 'PENDING',
        'raised_by_id': userId,
        'raised_by_name': profile.userName ?? '',
        'raised_at': now,
        'updated_at': now,
        'sync_state': 'pending',
      });
      await OutboxQueue.enqueue(
        txn,
        method: 'PUT',
        path: '/price-requests/$id',
        body: {
          'centerId': centerId,
          'materialItemId': itemId,
          'requestedRate': requestedRate,
          'reason': normalizedReason,
        },
        entity: DatabaseTables.priceRequests,
        entityId: id,
        kind: 'create',
        refs: [centerId, itemId],
        createdAt: now,
      );
    });
    AppLogger.sqlite(
      'PRICE_REQUEST_COMMIT',
      'Stored price request locally | id=$id | center=$centerId | '
          'item=$itemId | status=PENDING | sync_state=pending | '
          'outbox=PUT /price-requests/$id',
    );
    return id;
  }

  Future<List<CollectionModel>> getAgentCollections({
    String? centerId,
    bool drafts = false,
    String? channel,
    String search = '',
  }) async {
    final userId = await currentUserId;
    final resolvedCenter = centerId ?? await activeCenterId;
    if (userId == null || resolvedCenter == null) return const [];
    final conditions = <String>[
      'c.agent_id = ?',
      'c.center_id = ?',
      drafts ? "c.status = 'DRAFT'" : "c.status != 'DRAFT'",
    ];
    final args = <Object?>[userId, resolvedCenter];
    if (!drafts) {
      conditions.add('c.collected_at >= ?');
      args.add(_startOfIstDayUtc(daysAgo: 6));
    }
    if (channel != null && channel.isNotEmpty) {
      conditions.add('c.channel = ?');
      args.add(channel);
    }
    if (search.trim().isNotEmpty) {
      final like = '%${search.trim()}%';
      conditions.add(
        '(c.slip_number LIKE ? OR c.agent_name LIKE ? OR c.channel LIKE ? OR c.given_by_name LIKE ? OR c.handed_over_by LIKE ? OR EXISTS (SELECT 1 FROM ${DatabaseTables.vehicles} v WHERE v.id = c.vehicle_id AND v.plate_number LIKE ?) OR EXISTS (SELECT 1 FROM ${DatabaseTables.ragpickers} r WHERE r.id = c.ragpicker_id AND r.name LIKE ?) OR EXISTS (SELECT 1 FROM ${DatabaseTables.mrfPeople} m WHERE m.id = c.mrf_person_id AND m.name LIKE ?) OR EXISTS (SELECT 1 FROM ${DatabaseTables.collectionItems} ci2 JOIN ${DatabaseTables.items} itm ON itm.id = ci2.item_id WHERE ci2.collection_id = c.id AND itm.name LIKE ?))',
      );
      args.addAll([like, like, like, like, like, like, like, like, like]);
    }
    final rows = await _database.rawQuery('''
      SELECT c.*,
        ce.name AS center_name,
        (SELECT v.plate_number FROM ${DatabaseTables.vehicles} v
          WHERE v.id = c.vehicle_id) AS vehicle_plate_number,
        (SELECT m.name FROM ${DatabaseTables.mrfPeople} m
          WHERE m.id = c.mrf_person_id) AS mrf_person_name,
        (SELECT r.name FROM ${DatabaseTables.ragpickers} r
          WHERE r.id = c.ragpicker_id) AS ragpicker_name,
        COALESCE(ch.show_price, 0) AS show_price,
        COALESCE(SUM(COALESCE(ci.verified_qty, ci.qty)), 0) AS total_qty,
        COALESCE(SUM(CASE WHEN UPPER(COALESCE(itm.unit_code, 'KG')) = 'PCS' THEN 0 ELSE COALESCE(ci.verified_qty, ci.qty) END), 0) AS total_kg,
        COALESCE(SUM(CASE WHEN UPPER(COALESCE(itm.unit_code, 'KG')) = 'PCS' THEN COALESCE(ci.verified_qty, ci.qty) ELSE 0 END), 0) AS total_pcs,
        COUNT(ci.id) AS item_count
      FROM ${DatabaseTables.collections} c
      LEFT JOIN ${DatabaseTables.centers} ce ON ce.id = c.center_id
      LEFT JOIN ${DatabaseTables.centerChannels} ch
        ON ch.center_id = c.center_id AND ch.channel = c.channel
      LEFT JOIN ${DatabaseTables.collectionItems} ci ON ci.collection_id = c.id
      LEFT JOIN ${DatabaseTables.items} itm ON itm.id = ci.item_id
      WHERE ${conditions.join(' AND ')}
      GROUP BY c.id
      ORDER BY ${drafts ? 'c.updated_at' : 'c.collected_at'} DESC
    ''', args);
    if (kDebugMode) {
      AppLogger.sqlite(
        'LOAD_COLLECTIONS',
        'center=$resolvedCenter agent=$userId '
            'view=${drafts ? 'drafts' : 'history'} channel=${channel ?? 'ALL'} '
            'rows=${rows.length}',
      );
    }
    return rows.map(CollectionModel.fromMap).toList(growable: false);
  }

  Future<List<CollectionModel>> getVerificationCollections({
    required bool pending,
    String? channel,
    String search = '',
  }) async {
    final centerId = await activeCenterId;
    if (centerId == null) return const [];
    final conditions = <String>[
      'c.center_id = ?',
      pending
          ? "c.status = 'SUBMITTED'"
          : "c.status IN ('APPROVED', 'REJECTED')",
    ];
    final args = <Object?>[centerId];
    if (channel != null && channel.isNotEmpty) {
      conditions.add('c.channel = ?');
      args.add(channel);
    }
    if (search.trim().isNotEmpty) {
      // 30 Dec 2026: the slip, the document number, the agent, who handed it
      // over and the vehicle.
      conditions.add('''
        (c.slip_number LIKE ? OR c.reference_number LIKE ?
          OR c.agent_name LIKE ? OR c.handed_over_by LIKE ?
          OR c.given_by_name LIKE ?
          OR EXISTS (SELECT 1 FROM ${DatabaseTables.vehicles} v
            WHERE v.id = c.vehicle_id AND v.plate_number LIKE ?))''');
      args.addAll(List.filled(6, '%${search.trim()}%'));
    }
    final rows = await _database.rawQuery('''
      SELECT c.*, ct.name AS center_name,
        COALESCE(ch.show_price, 0) AS show_price,
        COALESCE(SUM(COALESCE(ci.verified_qty, ci.qty)), 0) AS total_qty,
        COALESCE(SUM(CASE WHEN UPPER(COALESCE(itm.unit_code, 'KG')) = 'PCS' THEN 0 ELSE COALESCE(ci.verified_qty, ci.qty) END), 0) AS total_kg,
        COALESCE(SUM(CASE WHEN UPPER(COALESCE(itm.unit_code, 'KG')) = 'PCS' THEN COALESCE(ci.verified_qty, ci.qty) ELSE 0 END), 0) AS total_pcs,
        COUNT(ci.id) AS item_count
      FROM ${DatabaseTables.collections} c
      JOIN ${DatabaseTables.centers} ct ON ct.id = c.center_id
      LEFT JOIN ${DatabaseTables.centerChannels} ch
        ON ch.center_id = c.center_id AND ch.channel = c.channel
      LEFT JOIN ${DatabaseTables.collectionItems} ci ON ci.collection_id = c.id
      LEFT JOIN ${DatabaseTables.items} itm ON itm.id = ci.item_id
      WHERE ${conditions.join(' AND ')}
      GROUP BY c.id
      ORDER BY c.collected_at ${pending ? 'ASC' : 'DESC'}
    ''', args);
    // Waiting slips oldest first (the docs' query), so the longest wait is
    // on top; decided ones newest first.
    return rows.map(CollectionModel.fromMap).toList(growable: false);
  }

  Future<CollectionModel?> getCollection(String id) async {
    final centerId = await activeCenterId;
    if (centerId == null) return null;
    final rows = await _database.rawQuery(
      '''
      SELECT c.*, ct.name AS center_name,
        v.plate_number AS vehicle_plate_number,
        (SELECT m.name FROM ${DatabaseTables.mrfPeople} m
          WHERE m.id = c.mrf_person_id) AS mrf_person_name,
        (SELECT r.name FROM ${DatabaseTables.ragpickers} r
          WHERE r.id = c.ragpicker_id) AS ragpicker_name,
        COALESCE(ch.show_price, 0) AS show_price,
        COALESCE(SUM(COALESCE(ci.verified_qty, ci.qty)), 0) AS total_qty,
        COALESCE(SUM(CASE WHEN UPPER(COALESCE(itm.unit_code, 'KG')) = 'PCS' THEN 0 ELSE COALESCE(ci.verified_qty, ci.qty) END), 0) AS total_kg,
        COALESCE(SUM(CASE WHEN UPPER(COALESCE(itm.unit_code, 'KG')) = 'PCS' THEN COALESCE(ci.verified_qty, ci.qty) ELSE 0 END), 0) AS total_pcs,
        COUNT(ci.id) AS item_count
      FROM ${DatabaseTables.collections} c
      LEFT JOIN ${DatabaseTables.centers} ct ON ct.id = c.center_id
      LEFT JOIN ${DatabaseTables.vehicles} v ON v.id = c.vehicle_id
      LEFT JOIN ${DatabaseTables.centerChannels} ch
        ON ch.center_id = c.center_id AND ch.channel = c.channel
      LEFT JOIN ${DatabaseTables.collectionItems} ci ON ci.collection_id = c.id
      LEFT JOIN ${DatabaseTables.items} itm ON itm.id = ci.item_id
      WHERE c.id = ? AND c.center_id = ?
      GROUP BY c.id
      LIMIT 1
    ''',
      [id, centerId],
    );
    if (rows.isEmpty) return null;
    final photoRows = await _database.query(
      DatabaseTables.photos,
      columns: const ['id', 'local_path', 'remote_url', 'created_at'],
      where: 'owner_table = ? AND owner_id = ? AND field = ?',
      whereArgs: [DatabaseTables.collections, id, 'handover'],
      orderBy: 'created_at ASC',
    );
    final sources = _photoSourcesForReferences(
      _decodeStringList(rows.first['handover_photo_urls']),
      photoRows,
    );
    return CollectionModel.fromMap({
      ...rows.first,
      'handover_photo_urls': jsonEncode(sources),
    });
  }

  Future<List<CollectionItemModel>> getCollectionItems(
    String collectionId,
  ) async {
    final centerId = await activeCenterId;
    if (centerId == null) return const [];
    final rows = await _database.rawQuery(
      '''
      SELECT ci.*, i.name, i.unit_code, i.unit_name,
        ci.unit_name AS centre_unit_name,
        i.image_url AS item_image_url,
        cit.local_name AS local_name,
        COALESCE(ch.show_price, 0) AS show_price
      FROM ${DatabaseTables.collectionItems} ci
      JOIN ${DatabaseTables.items} i ON i.id = ci.item_id
      JOIN ${DatabaseTables.collections} c ON c.id = ci.collection_id
      LEFT JOIN ${DatabaseTables.centerChannels} ch
        ON ch.center_id = c.center_id AND ch.channel = c.channel
      LEFT JOIN ${DatabaseTables.centerItems} cit
        ON cit.center_id = c.center_id AND cit.channel = c.channel
        AND cit.item_id = ci.item_id
      WHERE ci.collection_id = ? AND c.center_id = ?
      ORDER BY ci.sort_order, i.name COLLATE NOCASE
    ''',
      [collectionId, centerId],
    );
    if (rows.isEmpty) return const [];
    final itemIds = rows.map((row) => row['id']).whereType<String>().toList();
    final marks = List.filled(itemIds.length, '?').join(',');
    final photoRows = await _database.rawQuery(
      '''
      SELECT id, owner_id, local_path, remote_url, created_at
      FROM ${DatabaseTables.photos}
      WHERE owner_table = ? AND owner_id IN ($marks) AND field = ?
      ORDER BY created_at ASC
      ''',
      [DatabaseTables.collectionItems, ...itemIds, 'item'],
    );
    final photosByItem = <String, List<Map<String, Object?>>>{};
    for (final photo in photoRows) {
      final ownerId = photo['owner_id'] as String?;
      if (ownerId != null) {
        photosByItem.putIfAbsent(ownerId, () => []).add(photo);
      }
    }
    return rows
        .map((row) {
          final itemId = row['id'] as String;
          final sources = _photoSourcesForReferences(
            _decodeStringList(row['photo_urls']),
            photosByItem[itemId] ?? const [],
          );
          return CollectionItemModel.fromMap({
            ...row,
            if (row['show_price'] != 1) 'rate': null,
            if (row['show_price'] != 1) 'amount': null,
            'photo_urls': jsonEncode(sources),
          });
        })
        .toList(growable: false);
  }

  List<String> _photoSourcesForReferences(
    List<String> references,
    List<Map<String, Object?>> photoRows,
  ) {
    final sourceById = <String, String>{};
    final orderedSources = <String>[];
    for (final row in photoRows) {
      final localPath = (row['local_path'] as String?)?.trim();
      final remoteUrl = (row['remote_url'] as String?)?.trim();
      final source = localPath?.isNotEmpty == true
          ? localPath!
          : remoteUrl?.isNotEmpty == true
          ? remoteUrl!
          : null;
      if (source == null) continue;
      final photoId = row['id'] as String?;
      if (photoId != null) sourceById[photoId] = source;
      if (localPath?.isNotEmpty == true) sourceById[localPath!] = source;
      if (remoteUrl?.isNotEmpty == true) sourceById[remoteUrl!] = source;
      orderedSources.add(source);
    }
    return <String>{
      for (final reference in references)
        if ((sourceById[reference] ?? reference).trim().isNotEmpty)
          sourceById[reference] ?? reference,
      ...orderedSources,
    }.toList(growable: false);
  }

  Future<void> approveCollection(String collectionId) =>
      _saveCollectionReview(collectionId: collectionId, approved: true);

  Future<void> rejectCollection(
    String collectionId,
    String reason, {
    String? remarks,
  }) {
    final normalizedReason = reason.trim();
    final normalizedRemarks = remarks?.trim();
    if (normalizedReason.isEmpty) {
      throw ArgumentError.value(reason, 'reason', 'Reject reason is required.');
    }
    if (normalizedReason.length > 1000 ||
        (normalizedRemarks?.length ?? 0) > 1000) {
      throw ArgumentError(
        'Reason and remarks must be 1000 characters or fewer.',
      );
    }
    return _saveCollectionReview(
      collectionId: collectionId,
      approved: false,
      reason: normalizedReason,
      remarks: normalizedRemarks,
    );
  }

  /// Approves the ticked collections in one go (SUP-M02, the docs of
  /// 18 Dec 2026): `POST /collections/approve` with up to 200 ids a call.
  /// One that is no longer waiting is left out. Returns how many it took.
  Future<int> approveCollections(Iterable<String> collectionIds) async {
    final ids = collectionIds.toSet().toList(growable: false);
    if (ids.isEmpty) return 0;
    final now = DateTime.now().toUtc().toIso8601String();
    final profile = await getProfile();
    final approved = <String>[];
    await _database.runInTransaction((txn) async {
      for (final id in ids) {
        final updated = await txn.update(
          DatabaseTables.collections,
          {
            'status': 'APPROVED',
            'rejection_reason': null,
            'rejection_remarks': null,
            'verified_by_name': profile.userName,
            'verified_at': now,
            'updated_at': now,
            'sync_state': 'pending',
          },
          where: "id = ? AND status = 'SUBMITTED'",
          whereArgs: [id],
        );
        if (updated == 1) approved.add(id);
      }
      if (approved.length == 1) {
        // One alone goes as it always has.
        await OutboxQueue.enqueue(
          txn,
          method: 'POST',
          path: '/collections/${approved.single}/approve',
          entity: DatabaseTables.collections,
          entityId: approved.single,
          kind: 'approve',
          refs: approved,
          createdAt: now,
        );
        return;
      }
      for (var start = 0; start < approved.length; start += 200) {
        final chunk = approved.sublist(
          start,
          start + 200 > approved.length ? approved.length : start + 200,
        );
        await OutboxQueue.enqueue(
          txn,
          method: 'POST',
          path: '/collections/approve',
          entity: DatabaseTables.collections,
          entityId: chunk.first,
          kind: 'approve_many',
          body: {'ids': chunk},
          refs: chunk,
          createdAt: now,
        );
      }
    });
    if (kDebugMode) {
      AppLogger.sqlite(
        'COMMIT',
        'Collections approved together | asked=${ids.length} '
            'approved=${approved.length}',
      );
    }
    return approved.length;
  }

  /// Rejects the ticked collections with the same reasons, each with its own
  /// `POST /collections/{id}/reject` (the server has no call for several).
  /// One that is no longer waiting is left out. Returns how many it took.
  Future<int> rejectCollections(
    Iterable<String> collectionIds,
    String reason, {
    String? remarks,
  }) async {
    var rejected = 0;
    for (final id in collectionIds.toSet()) {
      try {
        await rejectCollection(id, reason, remarks: remarks);
        rejected++;
      } on StateError {
        // Decided meanwhile, by someone else or from the slip's own page.
      }
    }
    return rejected;
  }

  Future<void> _saveCollectionReview({
    required String collectionId,
    required bool approved,
    String? reason,
    String? remarks,
  }) async {
    final now = DateTime.now().toUtc().toIso8601String();
    final kind = approved ? 'approve' : 'reject';
    final profile = await getProfile();
    await _database.runInTransaction((txn) async {
      final rows = await txn.query(
        DatabaseTables.collections,
        columns: const ['status'],
        where: 'id = ?',
        whereArgs: [collectionId],
        limit: 1,
      );
      if (rows.isEmpty) {
        throw StateError('Collection $collectionId was not found.');
      }
      if (rows.single['status'] != 'SUBMITTED') {
        throw StateError(
          'Only a submitted collection can be approved or rejected.',
        );
      }

      final updated = await txn.update(
        DatabaseTables.collections,
        {
          'status': approved ? 'APPROVED' : 'REJECTED',
          'rejection_reason': approved ? null : reason,
          'rejection_remarks': approved || remarks?.isEmpty == true
              ? null
              : remarks,
          'verified_by_name': profile.userName,
          'verified_at': now,
          'updated_at': now,
          'sync_state': 'pending',
        },
        where: "id = ? AND status = 'SUBMITTED'",
        whereArgs: [collectionId],
      );
      if (updated != 1) {
        throw StateError(
          'Collection review state changed before it was saved.',
        );
      }

      await OutboxQueue.enqueue(
        txn,
        method: 'POST',
        path: '/collections/$collectionId/$kind',
        entity: DatabaseTables.collections,
        entityId: collectionId,
        kind: kind,
        body: approved
            ? null
            : {
                'reason': reason,
                if (remarks?.isNotEmpty == true) 'remarks': remarks,
              },
        refs: [collectionId],
        createdAt: now,
      );
    });
    if (kDebugMode) {
      AppLogger.sqlite(
        'COMMIT',
        'Collection review ${kind.toUpperCase()} stored | '
            'collection_id=$collectionId status=${approved ? 'APPROVED' : 'REJECTED'} '
            'outbox_path=/collections/$collectionId/$kind',
      );
    }
  }

  Future<void> saveCollection({
    required CollectionModel collection,
    required List<CollectionItemModel> items,
    required bool submit,
  }) async {
    final channel = collection.channel.trim().toUpperCase();
    if (!const {'D2D', 'MRF', 'RAMP'}.contains(channel)) {
      throw ArgumentError.value(
        collection.channel,
        'collection.channel',
        'Collection type must be D2D, MRF, or RAMP.',
      );
    }
    if (submit && items.isEmpty) {
      throw ArgumentError.value(
        items,
        'items',
        'At least one item is required.',
      );
    }
    if (items.length > 100) {
      throw const LocalWriteValidationException(
        'A collection can contain up to 100 material lines.',
        field: 'lines',
      );
    }
    if (collection.handoverPhotoUrls.length > 10) {
      throw const LocalWriteValidationException(
        'You can add up to 10 handover photos.',
        field: 'handoverPhotoUrls',
      );
    }
    // The signed-in agent's own settings (23 Dec 2026): photos and the
    // Door to door name may be optional.
    final settingRows = submit
        ? await _database.query(
            DatabaseTables.centerChannels,
            columns: const ['giver_name_required', 'photos_required'],
            where: 'center_id = ? AND channel = ?',
            whereArgs: [collection.centerId, channel],
            limit: 1,
          )
        : const <Map<String, Object?>>[];
    final photosRequired =
        settingRows.isEmpty || settingRows.single['photos_required'] != 0;
    final giverNameRequired =
        settingRows.isEmpty || settingRows.single['giver_name_required'] != 0;
    final submittedItemIds = <String>{};
    for (final item in items) {
      if (item.collectionId != collection.id ||
          !item.qty.isFinite ||
          item.qty < (submit ? 0.0000001 : 0) ||
          item.qty > 999999.999 ||
          !_hasAtMostDecimalPlaces(item.qty, 3)) {
        throw ArgumentError('Collection item identity or quantity is invalid.');
      }
      if (!submittedItemIds.add(item.itemId)) {
        throw const LocalWriteValidationException(
          'Each material can be added only once.',
          field: 'lines.itemId',
        );
      }
      if (submit &&
          (item.verifiedQty == null ||
              !item.verifiedQty!.isFinite ||
              item.verifiedQty! < 0 ||
              item.verifiedQty! > 999999.999 ||
              !_hasAtMostDecimalPlaces(item.verifiedQty!, 3))) {
        throw ArgumentError('Verified quantity is required before submission.');
      }
      if (submit &&
          ((photosRequired && item.photoUrls.isEmpty) ||
              item.photoUrls.length > 10)) {
        throw ArgumentError('An item photo is required before submission.');
      }
      if (item.rate != null &&
          (!item.rate!.isFinite ||
              item.rate! < 0 ||
              item.rate! > 99999999.99 ||
              !_hasAtMostDecimalPlaces(item.rate!, 2))) {
        throw const LocalWriteValidationException(
          'Material rate must be a valid amount with up to 2 decimal places.',
          field: 'lines.rate',
        );
      }
    }
    final now = DateTime.now().toUtc().toIso8601String();
    final locationRows = submit
        ? await _database.query(
            DatabaseTables.collections,
            columns: const ['status', 'gps_lat', 'gps_lng'],
            where: 'id = ?',
            whereArgs: [collection.id],
            limit: 1,
          )
        : const <Map<String, Object?>>[];
    if (submit &&
        locationRows.isNotEmpty &&
        !_canSubmitCollectionStatus(locationRows.single['status'])) {
      throw const CollectionAlreadySubmittedException();
    }
    final resubmittingRejected =
        locationRows.isNotEmpty && locationRows.single['status'] == 'REJECTED';
    final existingLocation = locationRows.isEmpty ? null : locationRows.single;
    final hasStoredGps = _isValidGps(
      (existingLocation?['gps_lat'] as num?)?.toDouble(),
      (existingLocation?['gps_lng'] as num?)?.toDouble(),
    );
    final suppliedGps = _isValidGps(collection.gpsLat, collection.gpsLng)
        ? DeviceCoordinates(
            latitude: collection.gpsLat!,
            longitude: collection.gpsLng!,
            capturedAt: DateTime.now().toUtc(),
          )
        : null;
    final capturedGps = submit && (!resubmittingRejected || !hasStoredGps)
        ? suppliedGps ??
              await DeviceLocationService.instance.bestAvailableCoordinates(
                requestPermission: true,
              )
        : null;
    if (submit && !hasStoredGps && capturedGps == null) {
      throw const CollectionLocationUnavailableException();
    }
    final photoIds = <String>[];
    final savedItemIds = <String>[];
    final photoSizes = <String, int?>{};
    for (final path in <String>{
      ...collection.handoverPhotoUrls,
      for (final item in items) ...item.photoUrls,
    }) {
      photoSizes[path] = await _localFileSize(path);
    }
    await _database.transaction((txn) async {
      final existing = await txn.query(
        DatabaseTables.collections,
        columns: const [
          'status',
          'slip_number',
          'collected_at',
          'gps_lat',
          'gps_lng',
        ],
        where: 'id = ?',
        whereArgs: [collection.id],
        limit: 1,
      );
      final existingRow = existing.isEmpty ? null : existing.single;
      if (existingRow != null &&
          !_canSubmitCollectionStatus(existingRow['status'])) {
        throw const CollectionAlreadySubmittedException();
      }

      final channelRows = await txn.query(
        DatabaseTables.centerChannels,
        columns: const ['takes_payment', 'show_price'],
        where: 'center_id = ? AND channel = ?',
        whereArgs: [collection.centerId, channel],
        limit: 1,
      );
      final takesPayment = channelRows.isEmpty
          ? collection.takesPayment
          : channelRows.single['takes_payment'] == 1;
      final showPrice =
          channelRows.isNotEmpty && channelRows.single['show_price'] == 1;
      if (submit && channel == 'D2D') {
        final vehicleId = collection.vehicleId?.trim();
        if (vehicleId == null || vehicleId.isEmpty) {
          throw StateError('A D2D vehicle is required.');
        }
        final vehicles = await txn.query(
          DatabaseTables.vehicles,
          columns: const ['id'],
          where: 'id = ? AND (center_id = ? OR center_id IS NULL)',
          whereArgs: [vehicleId, collection.centerId],
          limit: 1,
        );
        if (vehicles.isEmpty) {
          throw StateError('The selected D2D vehicle is unavailable.');
        }
        if (giverNameRequired &&
            collection.givenByName?.trim().isEmpty != false) {
          throw StateError(
            'The person handing over the collection is required.',
          );
        }
      }
      if (submit && channel == 'MRF') {
        final supervisors = await txn.query(
          DatabaseTables.mrfPeople,
          columns: const ['id'],
          where:
              "center_id = ? AND UPPER(role) = 'SUPERVISOR' AND is_active = 1",
          whereArgs: [collection.centerId],
          limit: 1,
        );
        if (supervisors.isEmpty) {
          throw StateError('An active MRF supervisor is required.');
        }
        final labourId = collection.mrfPersonId?.trim();
        if (labourId == null || labourId.isEmpty) {
          throw StateError('An MRF labour person is required.');
        }
        final labours = await txn.query(
          DatabaseTables.mrfPeople,
          columns: const ['id'],
          where: "id = ? AND center_id = ? AND UPPER(role) = 'LABOUR'",
          whereArgs: [labourId, collection.centerId],
          limit: 1,
        );
        if (labours.isEmpty) {
          throw StateError('The selected MRF labour person is unavailable.');
        }
      }
      if (submit && channel == 'RAMP') {
        final ragpickerId = collection.ragpickerId?.trim();
        if (ragpickerId == null || ragpickerId.isEmpty) {
          throw StateError('A ragpicker is required.');
        }
        final ragpickers = await txn.query(
          DatabaseTables.ragpickers,
          columns: const ['id'],
          where: 'id = ? AND center_id = ?',
          whereArgs: [ragpickerId, collection.centerId],
          limit: 1,
        );
        if (ragpickers.isEmpty) {
          throw StateError('The selected ragpicker is unavailable.');
        }
      }
      if (submit && channel == 'RAMP') {
        if (photosRequired && collection.handoverPhotoUrls.isEmpty) {
          throw StateError('A handover photo is required.');
        }
      }
      if (submit) {
        final paidBy = collection.paidBy?.trim().toUpperCase();
        if (takesPayment == true &&
            !const {'CASH', 'UPI', 'PENDING'}.contains(paidBy)) {
          throw StateError('Select a valid payment mode.');
        }
        if (takesPayment != true && paidBy != null && paidBy.isNotEmpty) {
          throw const LocalWriteValidationException(
            'Payment mode is not used for this collection type at this center.',
            field: 'paidBy',
          );
        }
        for (final item in items) {
          if (showPrice && item.rate == null) {
            throw const LocalWriteValidationException(
              'A rate is required for every material when prices are enabled.',
              field: 'lines.rate',
            );
          }
          if (!showPrice && item.rate != null) {
            throw const LocalWriteValidationException(
              'Rates must be empty because prices are hidden at this center.',
              field: 'lines.rate',
            );
          }
        }
      }
      final isResubmission = existingRow?['status'] == 'REJECTED';
      var slipNumber =
          collection.slipNumber ?? existingRow?['slip_number'] as String?;
      var collectedAt =
          collection.collectedAt ?? existingRow?['collected_at'] as String?;
      final gpsLat = submit
          ? (isResubmission
                ? (existingRow?['gps_lat'] as num?)?.toDouble() ??
                      capturedGps?.latitude
                : capturedGps?.latitude)
          : suppliedGps?.latitude ??
                (existingRow?['gps_lat'] as num?)?.toDouble();
      final gpsLng = submit
          ? (isResubmission
                ? (existingRow?['gps_lng'] as num?)?.toDouble() ??
                      capturedGps?.longitude
                : capturedGps?.longitude)
          : suppliedGps?.longitude ??
                (existingRow?['gps_lng'] as num?)?.toDouble();

      if (submit && !isResubmission && slipNumber == null) {
        final centerRows = await txn.rawQuery(
          '''
          SELECT c.code, m.agent_number, m.slip_date, m.slip_last_count
          FROM ${DatabaseTables.myCenters} m
          JOIN ${DatabaseTables.centers} c ON c.id = m.center_id
          WHERE m.center_id = ?
          LIMIT 1
        ''',
          [collection.centerId],
        );
        if (centerRows.isEmpty) {
          throw StateError('Cannot create a slip for an unavailable center.');
        }
        final istNow = DateTime.now().toUtc().add(
          const Duration(hours: 5, minutes: 30),
        );
        final today = _dateKey(istNow);
        final center = centerRows.single;
        final lastCount = center['slip_date'] == today
            ? ((center['slip_last_count'] as num?)?.toInt() ?? 0)
            : 0;
        final nextCount = lastCount + 1;
        final code = (center['code'] as String?)?.trim();
        final agentNumber = (center['agent_number'] as num?)?.toInt();
        if (code == null || code.isEmpty || agentNumber == null) {
          throw StateError('Center code or agent number is missing.');
        }
        if (agentNumber < 1 || agentNumber > 99 || nextCount > 999) {
          throw const LocalWriteValidationException(
            'A collection slip number cannot be created for this center today.',
            field: 'slipNumber',
          );
        }
        final compactDate =
            '${today.substring(2, 4)}${today.substring(5, 7)}${today.substring(8, 10)}';
        slipNumber =
            '$code-$compactDate-${agentNumber.toString().padLeft(2, '0')}-${nextCount.toString().padLeft(3, '0')}';
        await txn.update(
          DatabaseTables.myCenters,
          {'slip_date': today, 'slip_last_count': nextCount},
          where: 'center_id = ?',
          whereArgs: [collection.centerId],
        );
      }
      if (submit) collectedAt ??= now;
      // Door to door with the name optional and left empty: "Driver 07-012"
      // from the slip number's agent number and count (23 Dec 2026). A
      // resubmitted one keeps its slip number, so it gets the same words.
      final typedName = collection.givenByName?.trim() ?? '';
      final givenByName = channel != 'D2D'
          ? collection.givenByName
          : submit &&
                typedName.isEmpty &&
                !giverNameRequired &&
                slipNumber != null &&
                slipNumber.length >= 6
          ? 'Driver ${slipNumber.substring(slipNumber.length - 6)}'
          : (typedName.isEmpty ? null : typedName);

      final collectionRow = <String, Object?>{
        ...collection.toMap(),
        'channel': channel,
        'given_by_name': givenByName,
        'status': submit ? 'SUBMITTED' : 'DRAFT',
        'slip_number': slipNumber,
        'collected_at': collectedAt,
        'takes_payment': takesPayment == null ? null : (takesPayment ? 1 : 0),
        'rejection_reason': submit ? null : collection.rejectionReason,
        'rejection_remarks': submit ? null : collection.rejectionRemarks,
        'gps_lat': gpsLat,
        'gps_lng': gpsLng,
        'updated_at': now,
        'sync_state': 'pending',
      };
      await _upsertById(txn, DatabaseTables.collections, collectionRow);

      // Collection ids are generated on the phone. Read the saved parent row
      // back before writing its complete child set so every line is linked to
      // an id that is present in `collections` inside this transaction.
      final savedParents = await txn.query(
        DatabaseTables.collections,
        columns: const ['id'],
        where: 'id = ?',
        whereArgs: [collection.id],
        limit: 1,
      );
      if (savedParents.isEmpty) {
        throw StateError('Collection parent row was not saved.');
      }
      final savedCollectionId = savedParents.single['id']! as String;

      final previousPhotoRows = await txn.rawQuery(
        '''
        SELECT id
        FROM ${DatabaseTables.photos}
        WHERE (owner_table = ? AND owner_id = ?)
           OR (owner_table = ? AND owner_id IN (
             SELECT id
             FROM ${DatabaseTables.collectionItems}
             WHERE collection_id = ?
           ))
        ''',
        [
          DatabaseTables.collections,
          savedCollectionId,
          DatabaseTables.collectionItems,
          savedCollectionId,
        ],
      );
      final previousPhotoIds = previousPhotoRows
          .map((row) => row['id'])
          .whereType<String>()
          .toList(growable: false);

      await txn.delete(
        DatabaseTables.collectionItems,
        where: 'collection_id = ?',
        whereArgs: [savedCollectionId],
      );
      final handoverPhotoIds = <String>[];
      for (
        var index = 0;
        index < collection.handoverPhotoUrls.length;
        index++
      ) {
        final photoId = await _registerCollectionPhoto(
          txn,
          path: collection.handoverPhotoUrls[index],
          ownerTable: DatabaseTables.collections,
          ownerId: collection.id,
          field: 'handover',
          purpose: 'COLLECTION_HANDOVER',
          sizeBytes: photoSizes[collection.handoverPhotoUrls[index]],
          now: now,
        );
        handoverPhotoIds.add(photoId);
        photoIds.add(photoId);
      }
      final bodyItems = <Map<String, Object?>>[];
      for (final item in items) {
        final itemPhotoIds = <String>[];
        final normalizedItem = <String, Object?>{
          ...item.toMap(),
          // The data source owns the parent/child relationship. Never rely on
          // a caller-provided map value when persisting the child list.
          'collection_id': savedCollectionId,
          'amount': item.rate == null || item.verifiedQty == null
              ? null
              : double.parse(
                  (item.verifiedQty! * item.rate!).toStringAsFixed(2),
                ),
        };
        await txn.insert(DatabaseTables.collectionItems, normalizedItem);
        savedItemIds.add(item.id);
        for (var index = 0; index < item.photoUrls.length; index++) {
          final path = item.photoUrls[index];
          final photoId = await _registerCollectionPhoto(
            txn,
            path: path,
            ownerTable: DatabaseTables.collectionItems,
            ownerId: item.id,
            field: 'item',
            purpose: 'COLLECTION_LINE',
            sizeBytes: photoSizes[path],
            now: now,
          );
          itemPhotoIds.add(photoId);
          photoIds.add(photoId);
        }
        bodyItems.add({...normalizedItem, 'photo_urls': itemPhotoIds});
      }

      final savedItemCount = Sqflite.firstIntValue(
        await txn.rawQuery(
          'SELECT COUNT(*) FROM ${DatabaseTables.collectionItems} '
          'WHERE collection_id = ?',
          [savedCollectionId],
        ),
      );
      if (savedItemCount != items.length) {
        throw StateError(
          'Collection item set was not saved completely '
          '(${savedItemCount ?? 0}/${items.length}).',
        );
      }
      final body = submit
          ? _collectionSubmitBody(
              collectionRow: collectionRow,
              handoverPhotoIds: handoverPhotoIds,
              items: bodyItems,
            )
          : _collectionDraftBody(
              collectionRow: collectionRow,
              handoverPhotoIds: handoverPhotoIds,
              items: bodyItems,
            );

      final hasDraftOutbox = await OutboxQueue.hasQueued(
        txn,
        entity: DatabaseTables.collections,
        entityId: savedCollectionId,
        kind: 'draft_save',
      );
      if (!submit && hasDraftOutbox) {
        await OutboxQueue.updateQueued(
          txn,
          entity: DatabaseTables.collections,
          entityId: savedCollectionId,
          kind: 'draft_save',
          body: body,
          refs: photoIds,
          blockingPhotoIds: photoIds,
        );
        await _deleteUnreferencedPhotoRows(txn, previousPhotoIds);
        return;
      }
      if (submit && hasDraftOutbox) {
        await OutboxQueue.removeQueued(
          txn,
          entity: DatabaseTables.collections,
          entityId: savedCollectionId,
          kind: 'draft_save',
        );
      }
      final hasSubmitOutbox =
          submit &&
          await OutboxQueue.hasQueued(
            txn,
            entity: DatabaseTables.collections,
            entityId: savedCollectionId,
            kind: 'submit',
          );
      if (hasSubmitOutbox) {
        await OutboxQueue.updateQueued(
          txn,
          entity: DatabaseTables.collections,
          entityId: savedCollectionId,
          kind: 'submit',
          body: body,
          refs: photoIds,
          blockingPhotoIds: photoIds,
        );
        await txn.update(
          DatabaseTables.outbox,
          {'method': 'POST', 'path': '/collections/$savedCollectionId/submit'},
          where:
              "entity = ? AND entity_id = ? AND kind = 'submit' "
              "AND status = 'queued'",
          whereArgs: [DatabaseTables.collections, savedCollectionId],
        );
        await _deleteUnreferencedPhotoRows(txn, previousPhotoIds);
        return;
      }

      await OutboxQueue.enqueue(
        txn,
        method: submit ? 'POST' : 'PUT',
        path: submit
            ? '/collections/$savedCollectionId/submit'
            : '/collections/$savedCollectionId',
        body: body,
        entity: DatabaseTables.collections,
        entityId: savedCollectionId,
        kind: submit ? 'submit' : 'draft_save',
        refs: photoIds,
        blockingPhotoIds: photoIds,
        createdAt: now,
      );
      await _deleteUnreferencedPhotoRows(txn, previousPhotoIds);
    });
    if (kDebugMode) {
      await _debugLogCollectionCommit(
        collectionId: collection.id,
        centerId: collection.centerId,
        channel: channel,
        expectedItemIds: savedItemIds,
      );
    }
  }

  bool _canSubmitCollectionStatus(Object? status) {
    final normalized = status?.toString().trim().toUpperCase();
    return normalized == 'DRAFT' || normalized == 'REJECTED';
  }

  Future<void> _debugLogCollectionCommit({
    required String collectionId,
    required String centerId,
    required String channel,
    required List<String> expectedItemIds,
  }) async {
    final graphRows = await _database.rawQuery(
      '''
      SELECT c.id, c.status, c.sync_state, c.gps_lat, c.gps_lng,
        (SELECT COUNT(*)
         FROM ${DatabaseTables.collectionItems} ci
         WHERE ci.collection_id = c.id) AS item_count,
        (SELECT COUNT(*)
         FROM ${DatabaseTables.photos} p
         WHERE (p.owner_table = ? AND p.owner_id = c.id)
            OR (p.owner_table = ? AND p.owner_id IN (
              SELECT ci.id
              FROM ${DatabaseTables.collectionItems} ci
              WHERE ci.collection_id = c.id
            ))) AS photo_count
      FROM ${DatabaseTables.collections} c
      WHERE c.id = ?
      LIMIT 1
    ''',
      [
        DatabaseTables.collections,
        DatabaseTables.collectionItems,
        collectionId,
      ],
    );
    final outboxRows = await _database.query(
      DatabaseTables.outbox,
      columns: const ['seq', 'method', 'path', 'kind', 'status'],
      where: 'entity = ? AND entity_id = ?',
      whereArgs: [DatabaseTables.collections, collectionId],
      orderBy: 'seq DESC',
      limit: 1,
    );
    if (graphRows.isEmpty || outboxRows.isEmpty) {
      AppLogger.sqliteError(
        'VERIFY',
        'Collection commit failed | '
            'collection_id=$collectionId collection_stored=${graphRows.isNotEmpty} '
            'outbox_stored=${outboxRows.isNotEmpty}',
      );
      return;
    }

    final graph = graphRows.single;
    final outbox = outboxRows.single;
    final outboxSeq = (outbox['seq'] as num).toInt();
    final blockedPhotos =
        Sqflite.firstIntValue(
          await _database.rawQuery(
            'SELECT COUNT(*) FROM ${DatabaseTables.outboxPhotos} '
            'WHERE outbox_seq = ?',
            [outboxSeq],
          ),
        ) ??
        0;
    AppLogger.sqlite(
      'COMMIT',
      'Collection stored | '
          'collection_id=$collectionId center=$centerId channel=$channel '
          'status=${graph['status']} sync_state=${graph['sync_state']} '
          'gps={lat:${graph['gps_lat']},lng:${graph['gps_lng']}} '
          'collection_items=${graph['item_count']} '
          'item_ids=${expectedItemIds.join(',')} photos=${graph['photo_count']} '
          'outbox_seq=$outboxSeq method=${outbox['method']} '
          'kind=${outbox['kind']} queue_status=${outbox['status']} '
          'outbox_photos=$blockedPhotos path=${outbox['path']}',
    );
  }

  Future<int?> _localFileSize(String path) async {
    if (path.trim().isEmpty) return null;
    try {
      final size = await File(path).length();
      if (size > 5 * 1024 * 1024) {
        throw const LocalWriteValidationException(
          'Each photo must be 5 MB or smaller.',
          field: 'photo',
        );
      }
      return size > 0 ? size : null;
    } on FileSystemException {
      return null;
    }
  }

  Map<String, Object?> _collectionSubmitBody({
    required Map<String, Object?> collectionRow,
    required List<String> handoverPhotoIds,
    required List<Map<String, Object?>> items,
  }) {
    final vehicleId = collectionRow['vehicle_id'];
    final givenByName = collectionRow['given_by_name'];
    final mrfLabourId = collectionRow['mrf_person_id'];
    final ragpickerId = collectionRow['ragpicker_id'];
    final paidBy = collectionRow['paid_by'];
    final gpsLat = (collectionRow['gps_lat'] as num?)?.toDouble();
    final gpsLng = (collectionRow['gps_lng'] as num?)?.toDouble();
    if (!_isValidGps(gpsLat, gpsLng)) {
      throw const CollectionLocationUnavailableException();
    }
    return <String, Object?>{
      'centerId': collectionRow['center_id'],
      'type': collectionRow['channel'],
      'slipNumber': collectionRow['slip_number'],
      'collectedAt': collectionRow['collected_at'],
      if (collectionRow['channel'] == 'D2D') ...{
        'vehicleId': vehicleId,
        'givenByName': givenByName,
      },
      if (collectionRow['channel'] == 'MRF') 'mrfLabourId': mrfLabourId,
      if (collectionRow['channel'] == 'RAMP') 'ragpickerId': ragpickerId,
      if (handoverPhotoIds.isNotEmpty) 'handoverPhotoUrls': handoverPhotoIds,
      'paidBy': ?paidBy,
      'lines': [
        for (final item in items)
          {
            'itemId': item['item_id'],
            'collectedQty': item['qty'],
            'verifiedQty': item['verified_qty'],
            'rate': item['rate'],
            'amount': item['amount'],
            'photoUrls': item['photo_urls'],
            if (item['unit_name'] != null)
              'unit': {
                'name': item['unit_name'],
                'factor': item['unit_factor'],
                'collectedQty': item['unit_qty'],
                'verifiedQty': item['unit_verified_qty'],
              },
          },
      ],
      'gps': {'lat': gpsLat, 'lng': gpsLng},
    };
  }

  bool _isValidGps(double? latitude, double? longitude) =>
      latitude != null &&
      longitude != null &&
      latitude.isFinite &&
      longitude.isFinite &&
      latitude >= -90 &&
      latitude <= 90 &&
      longitude >= -180 &&
      longitude <= 180;

  bool _hasAtMostDecimalPlaces(num value, int places) {
    final factor = places == 2 ? 100.0 : 1000.0;
    final scaled = value.toDouble() * factor;
    return (scaled - scaled.round()).abs() <= 0.000001;
  }

  Map<String, Object?> _collectionDraftBody({
    required Map<String, Object?> collectionRow,
    required List<String> handoverPhotoIds,
    required List<Map<String, Object?>> items,
  }) {
    final vehicleId = collectionRow['vehicle_id'];
    final givenByName = collectionRow['given_by_name'];
    final mrfLabourId = collectionRow['mrf_person_id'];
    final ragpickerId = collectionRow['ragpicker_id'];
    final paidBy = collectionRow['paid_by'];
    final gpsLat = (collectionRow['gps_lat'] as num?)?.toDouble();
    final gpsLng = (collectionRow['gps_lng'] as num?)?.toDouble();
    return <String, Object?>{
      'centerId': collectionRow['center_id'],
      'type': collectionRow['channel'],
      if (collectionRow['channel'] == 'D2D') ...{
        'vehicleId': vehicleId,
        'givenByName': givenByName,
      },
      if (collectionRow['channel'] == 'MRF') 'mrfLabourId': mrfLabourId,
      if (collectionRow['channel'] == 'RAMP') 'ragpickerId': ragpickerId,
      if (handoverPhotoIds.isNotEmpty) 'handoverPhotoUrls': handoverPhotoIds,
      'paidBy': ?paidBy,
      'lines': [
        for (final item in items)
          {
            'itemId': item['item_id'],
            'collectedQty': item['qty'],
            'verifiedQty': item['verified_qty'],
            'rate': item['rate'],
            'amount': item['amount'],
            'photoUrls': item['photo_urls'],
            if (item['unit_name'] != null)
              'unit': {
                'name': item['unit_name'],
                'factor': item['unit_factor'],
                'collectedQty': item['unit_qty'],
                'verifiedQty': item['unit_verified_qty'],
              },
          },
      ],
      if (_isValidGps(gpsLat, gpsLng)) 'gps': {'lat': gpsLat, 'lng': gpsLng},
    };
  }

  /// Writes one photo of a collection being saved and returns its id.
  ///
  /// A photo taken now is a file on the phone, queued to upload. One that is
  /// on the server already (a rejected collection opened to be corrected
  /// carries its photos as URLs) is kept as uploaded: it was written as a
  /// file to upload, which is not on the phone, so the collection sent
  /// again waited for its photos for ever (seen 30 Dec 2026).
  Future<String> _registerCollectionPhoto(
    Transaction txn, {
    required String path,
    required String ownerTable,
    required String ownerId,
    required String field,
    required String purpose,
    required int? sizeBytes,
    required String now,
  }) async {
    final uri = Uri.tryParse(path.trim());
    final onServer =
        uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
    if (!onServer) {
      final photoId = UuidGenerator.v4();
      await _upsertById(txn, DatabaseTables.photos, {
        'id': photoId,
        'owner_table': ownerTable,
        'owner_id': ownerId,
        'field': field,
        'purpose': purpose,
        'content_type': 'image/jpeg',
        'local_path': path,
        'status': 'local',
        'size_bytes': sizeBytes,
        'created_at': now,
      });
      return photoId;
    }
    final url = path.trim();
    final known = await txn.query(
      DatabaseTables.photos,
      columns: const ['id'],
      where: 'remote_url = ?',
      whereArgs: [url],
      limit: 1,
    );
    final photoId = known.isEmpty
        ? UuidGenerator.v4()
        : known.single['id']! as String;
    await _upsertById(txn, DatabaseTables.photos, {
      'id': photoId,
      'owner_table': ownerTable,
      'owner_id': ownerId,
      'field': field,
      'purpose': purpose,
      'content_type': 'image/jpeg',
      'remote_url': url,
      'status': 'uploaded',
      if (known.isEmpty) 'created_at': now,
    });
    return photoId;
  }

  Future<void> _deleteUnreferencedPhotoRows(
    Transaction txn,
    List<String> photoIds,
  ) async {
    if (photoIds.isEmpty) return;
    final marks = List.filled(photoIds.length, '?').join(',');
    await txn.rawDelete('''
      DELETE FROM ${DatabaseTables.photos}
      WHERE id IN ($marks)
        AND NOT EXISTS (
          SELECT 1
          FROM ${DatabaseTables.outboxPhotos} op
          WHERE op.photo_id = ${DatabaseTables.photos}.id
        )
      ''', photoIds);
  }

  Future<void> discardDraft(String collectionId) =>
      _database.runInTransaction((txn) async {
        await OutboxQueue.removeQueued(
          txn,
          entity: DatabaseTables.collections,
          entityId: collectionId,
          kind: 'draft_save',
        );
        await txn.delete(
          DatabaseTables.collectionItems,
          where: 'collection_id = ?',
          whereArgs: [collectionId],
        );
        await txn.delete(
          DatabaseTables.collections,
          where: "id = ? AND status = 'DRAFT'",
          whereArgs: [collectionId],
        );
        await OutboxQueue.enqueue(
          txn,
          method: 'DELETE',
          path: '/collections/$collectionId',
          entity: DatabaseTables.collections,
          entityId: collectionId,
          kind: 'discard',
        );
      });

  Future<List<ExpenseModel>> getExpenses({
    bool supervisor = false,
    String? status,
  }) async {
    final userId = await currentUserId;
    if (!supervisor && userId == null) return const [];
    final centerId = await activeCenterId;
    if (centerId == null) return const [];
    final conditions = <String>[
      supervisor ? 'e.center_id = ?' : 'e.user_id = ? AND e.center_id = ?',
    ];
    final args = <Object?>[
      if (supervisor) centerId else ...[userId, centerId],
    ];
    if (status != null && status.isNotEmpty) {
      conditions.add('e.status = ?');
      args.add(status);
    }
    final rows = await _database.rawQuery('''
      SELECT e.*, ec.name AS category_name, es.name AS subcategory_name
      FROM ${DatabaseTables.expenses} e
      LEFT JOIN ${DatabaseTables.expenseCategories} ec ON ec.id = e.category_id
      LEFT JOIN ${DatabaseTables.expenseSubcategories} es
        ON es.id = e.subcategory_id
      WHERE ${conditions.join(' AND ')}
      ORDER BY CASE
        WHEN UPPER(e.status) IN ('PENDING', 'WAITING_SUPERVISOR', 'PENDING_REVIEW')
          THEN 0
        ELSE 1
      END, e.created_at DESC
    ''', args);
    return rows.map(ExpenseModel.fromMap).toList(growable: false);
  }

  Future<ExpenseModel?> getExpense(String expenseId) async {
    final centerId = await activeCenterId;
    if (centerId == null) return null;
    final rows = await _database.rawQuery(
      '''
      SELECT e.*, ec.name AS category_name, es.name AS subcategory_name
      FROM ${DatabaseTables.expenses} e
      LEFT JOIN ${DatabaseTables.expenseCategories} ec ON ec.id = e.category_id
      LEFT JOIN ${DatabaseTables.expenseSubcategories} es
        ON es.id = e.subcategory_id
      WHERE e.id = ? AND e.center_id = ?
      LIMIT 1
    ''',
      [expenseId, centerId],
    );
    return rows.isEmpty ? null : ExpenseModel.fromMap(rows.first);
  }

  Future<void> decideExpense({
    required String expenseId,
    required String outcome,
    String? reason,
    String? remarks,
  }) async {
    final normalizedId = expenseId.trim();
    final normalizedOutcome = outcome.trim().toUpperCase();
    final normalizedReason = reason?.trim();
    final normalizedRemarks = remarks?.trim();
    if (normalizedId.isEmpty) {
      throw const ExpenseDecisionValidationException('Expense is required.');
    }
    if (normalizedOutcome != 'APPROVED' && normalizedOutcome != 'REJECTED') {
      throw const ExpenseDecisionValidationException(
        'Expense outcome must be APPROVED or REJECTED.',
      );
    }
    if (normalizedOutcome == 'REJECTED' &&
        (normalizedReason == null || normalizedReason.isEmpty)) {
      throw const ExpenseDecisionValidationException(
        'A rejection reason is required.',
      );
    }
    if ((normalizedReason?.length ?? 0) > 1000 ||
        (normalizedRemarks?.length ?? 0) > 1000) {
      throw const ExpenseDecisionValidationException(
        'Reason and remarks must be 1000 characters or fewer.',
      );
    }

    final centerId = await activeCenterId;
    if (centerId == null) {
      throw const ExpenseDecisionValidationException(
        'An active center is required.',
      );
    }
    final profile = await getProfile();
    final now = DateTime.now().toUtc().toIso8601String();

    await _database.runInTransaction((txn) async {
      final rows = await txn.query(
        DatabaseTables.expenses,
        columns: const ['id', 'status'],
        where: 'id = ? AND center_id = ?',
        whereArgs: [normalizedId, centerId],
        limit: 1,
      );
      if (rows.isEmpty) {
        throw const ExpenseDecisionValidationException(
          'Expense was not found for the active center.',
        );
      }
      final currentStatus = (rows.first['status'] as String).toUpperCase();
      const pendingStatuses = {
        'PENDING',
        'WAITING_SUPERVISOR',
        'PENDING_REVIEW',
      };
      if (!pendingStatuses.contains(currentStatus)) {
        throw const ExpenseDecisionValidationException(
          'Only an expense pending review can be decided.',
        );
      }

      await txn.update(
        DatabaseTables.expenses,
        {
          'status': normalizedOutcome,
          'decided_by_name': profile.userName,
          'decision_reason': normalizedOutcome == 'REJECTED'
              ? normalizedReason
              : null,
          'decision_remarks':
              normalizedOutcome == 'REJECTED' &&
                  normalizedRemarks?.isNotEmpty == true
              ? normalizedRemarks
              : null,
          'updated_at': now,
          'sync_state': 'pending',
        },
        where: 'id = ? AND center_id = ?',
        whereArgs: [normalizedId, centerId],
      );
      await OutboxQueue.enqueue(
        txn,
        method: 'POST',
        path: '/expenses/$normalizedId/decide',
        entity: DatabaseTables.expenses,
        entityId: normalizedId,
        kind: 'decide',
        body: <String, Object?>{
          'outcome': normalizedOutcome,
          if (normalizedOutcome == 'REJECTED') 'reason': normalizedReason,
          if (normalizedOutcome == 'REJECTED' &&
              normalizedRemarks?.isNotEmpty == true)
            'remarks': normalizedRemarks,
        },
        refs: [normalizedId, centerId],
        createdAt: now,
      );
    });

    if (kDebugMode) {
      AppLogger.sqlite(
        'COMMIT',
        'Expense decision stored | expense_id=$normalizedId '
            'center=$centerId outcome=$normalizedOutcome sync_state=pending '
            'method=POST path=/expenses/$normalizedId/decide',
      );
    }
  }

  Future<List<String>> getExpenseReceiptSources(String expenseId) async {
    final photoRows = await _database.query(
      DatabaseTables.photos,
      columns: const ['id', 'local_path', 'remote_url', 'created_at'],
      where: 'owner_table = ? AND owner_id = ? AND field = ?',
      whereArgs: [DatabaseTables.expenses, expenseId, 'receipt'],
      orderBy: 'created_at ASC',
    );
    final sourceById = <String, String>{};
    final orderedSources = <String>[];
    for (final row in photoRows) {
      final localPath = (row['local_path'] as String?)?.trim();
      final remoteUrl = (row['remote_url'] as String?)?.trim();
      final source = localPath?.isNotEmpty == true
          ? localPath!
          : remoteUrl?.isNotEmpty == true
          ? remoteUrl!
          : null;
      if (source == null) continue;
      sourceById[row['id']! as String] = source;
      if (localPath?.isNotEmpty == true) sourceById[localPath!] = source;
      if (remoteUrl?.isNotEmpty == true) sourceById[remoteUrl!] = source;
      orderedSources.add(source);
    }

    final expenseRows = await _database.query(
      DatabaseTables.expenses,
      columns: const ['receipt_photo_urls'],
      where: 'id = ?',
      whereArgs: [expenseId],
      limit: 1,
    );
    final storedReferences = expenseRows.isEmpty
        ? const <String>[]
        : _decodeStringList(expenseRows.first['receipt_photo_urls']);
    final resolved = <String>[
      for (final reference in storedReferences)
        sourceById[reference] ?? reference,
      ...orderedSources,
    ];
    return resolved
        .map((source) => source.trim())
        .where((source) => source.isNotEmpty)
        .toSet()
        .toList(growable: false);
  }

  Future<String> saveExpense({
    required String categoryId,
    String? subcategoryId,
    required double amount,
    required List<String> receiptPaths,
    String? note,
    String? collectionId,
  }) async {
    if (categoryId.trim().isEmpty) {
      throw ArgumentError.value(
        categoryId,
        'categoryId',
        'Category is required.',
      );
    }
    if (!amount.isFinite ||
        amount <= 0 ||
        amount > 9999999 ||
        !_hasAtMostDecimalPlaces(amount, 2)) {
      throw ArgumentError.value(
        amount,
        'amount',
        'Amount must be greater than zero, within ₹99,99,999, and use up to 2 decimal places.',
      );
    }

    final centerId = await activeCenterId;
    final userId = await currentUserId;
    if (centerId == null || userId == null) {
      throw StateError('Active center and signed-in user are required.');
    }
    final categoryRows = await _database.query(
      DatabaseTables.expenseCategories,
      columns: const ['id'],
      where: 'id = ? AND center_id = ? AND is_active = 1',
      whereArgs: [categoryId, centerId],
      limit: 1,
    );
    if (categoryRows.isEmpty) {
      throw StateError('The selected expense category is unavailable.');
    }
    if (subcategoryId != null) {
      final rows = await _database.query(
        DatabaseTables.expenseSubcategories,
        columns: const ['id'],
        where: 'id = ? AND category_id = ? AND is_active = 1',
        whereArgs: [subcategoryId, categoryId],
        limit: 1,
      );
      if (rows.isEmpty) {
        throw const LocalWriteValidationException(
          'The selected subcategory is not part of this category.',
          field: 'subcategoryId',
        );
      }
    }
    final wallet = await getWalletSummary(centerId: centerId);
    if (amount > wallet.balanceNow) {
      throw ExpenseBalanceUnavailableException(
        requestedAmount: amount,
        availableBalance: wallet.balanceNow,
      );
    }

    final expenseId = UuidGenerator.v4();
    final now = DateTime.now().toUtc().toIso8601String();
    final profile = await getProfile();
    final normalizedNote = note?.trim();
    final normalizedCollectionId = collectionId?.trim();
    if ((normalizedNote?.length ?? 0) > 255) {
      throw const LocalWriteValidationException(
        'Expense note must be 255 characters or fewer.',
        field: 'note',
      );
    }
    final uniqueReceiptPaths = receiptPaths
        .map((path) => path.trim())
        .where((path) => path.isNotEmpty)
        .toSet()
        .toList(growable: false);
    if (uniqueReceiptPaths.length > 5) {
      throw const LocalWriteValidationException(
        'You can add up to 5 receipt photos.',
        field: 'photoUrls',
      );
    }
    if (normalizedCollectionId?.isNotEmpty == true) {
      final collectionRows = await _database.query(
        DatabaseTables.collections,
        columns: const ['id'],
        where: 'id = ? AND center_id = ?',
        whereArgs: [normalizedCollectionId, centerId],
        limit: 1,
      );
      if (collectionRows.isEmpty) {
        throw const LocalWriteValidationException(
          'The selected collection does not belong to this center.',
          field: 'collectionId',
        );
      }
    }
    final photoSizes = <String, int?>{
      for (final path in uniqueReceiptPaths) path: await _localFileSize(path),
    };
    final photoIds = <String>[];
    late final int outboxSeq;

    await _database.runInTransaction((txn) async {
      for (final path in uniqueReceiptPaths) {
        final photoId = UuidGenerator.v4();
        photoIds.add(photoId);
        await txn.insert(DatabaseTables.photos, {
          'id': photoId,
          'owner_table': DatabaseTables.expenses,
          'owner_id': expenseId,
          'field': 'receipt',
          'purpose': 'EXPENSE_RECEIPT',
          'content_type': 'image/jpeg',
          'local_path': path,
          'status': 'local',
          'size_bytes': photoSizes[path],
          'created_at': now,
        });
      }

      await txn.insert(DatabaseTables.expenses, {
        'id': expenseId,
        'center_id': centerId,
        'user_id': userId,
        'user_name': profile.userName,
        'category_id': categoryId,
        'subcategory_id': subcategoryId,
        'amount': amount,
        'note': normalizedNote?.isEmpty == true ? null : normalizedNote,
        'status': 'PENDING',
        'receipt_photo_urls': jsonEncode(photoIds),
        'created_at': now,
        'updated_at': now,
        'sync_state': 'pending',
      });

      outboxSeq = await OutboxQueue.enqueue(
        txn,
        method: 'PUT',
        path: '/expenses/$expenseId',
        entity: DatabaseTables.expenses,
        entityId: expenseId,
        kind: 'create',
        body: <String, Object?>{
          'centerId': centerId,
          'categoryId': categoryId,
          'subcategoryId': ?subcategoryId,
          'amount': amount,
          'spentAt': now,
          if (normalizedNote?.isNotEmpty == true) 'note': normalizedNote,
          if (normalizedCollectionId?.isNotEmpty == true)
            'collectionId': normalizedCollectionId,
          'photoUrls': photoIds,
        },
        refs: [
          centerId,
          categoryId,
          if (normalizedCollectionId?.isNotEmpty == true)
            normalizedCollectionId,
        ],
        blockingPhotoIds: photoIds,
        createdAt: now,
      );
    });

    if (kDebugMode) {
      AppLogger.sqlite(
        'COMMIT',
        'Expense stored | '
            'expense_id=$expenseId center=$centerId category=$categoryId '
            'amount=$amount status=PENDING sync_state=pending '
            'photos=${photoIds.length} outbox_seq=$outboxSeq '
            'method=PUT path=/expenses/$expenseId',
      );
    }
    return expenseId;
  }

  Future<List<CashRequestModel>> getCashRequests({
    bool supervisor = false,
  }) async {
    final userId = await currentUserId;
    if (!supervisor && userId == null) return const [];
    final centerId = await activeCenterId;
    if (centerId == null) return const [];
    final rows = await _database.query(
      DatabaseTables.cashRequests,
      where: supervisor
          ? 'center_id = ?'
          : 'requested_by = ? AND center_id = ?',
      whereArgs: supervisor ? [centerId] : [userId, centerId],
      orderBy: 'created_at DESC',
    );
    return rows.map(CashRequestModel.fromMap).toList(growable: false);
  }

  Future<void> decideCashRequest({
    required String requestId,
    required String outcome,
    String? reason,
    String? remarks,
  }) async {
    final normalizedId = requestId.trim();
    final normalizedOutcome = outcome.trim().toUpperCase();
    final normalizedReason = reason?.trim();
    final normalizedRemarks = remarks?.trim();
    if (normalizedId.isEmpty ||
        !const {'APPROVED', 'REJECTED'}.contains(normalizedOutcome)) {
      throw ArgumentError('A cash request and valid outcome are required.');
    }
    if (normalizedOutcome == 'REJECTED' &&
        (normalizedReason == null || normalizedReason.isEmpty)) {
      throw ArgumentError.value(reason, 'reason', 'Reject reason is required.');
    }
    if ((normalizedReason?.length ?? 0) > 1000 ||
        (normalizedRemarks?.length ?? 0) > 1000) {
      throw ArgumentError(
        'Reason and remarks must be 1000 characters or fewer.',
      );
    }
    final centerId = await activeCenterId;
    if (centerId == null) throw StateError('An active center is required.');
    final profile = await getProfile();
    final now = DateTime.now().toUtc().toIso8601String();
    await _database.runInTransaction((txn) async {
      final updated = await txn.update(
        DatabaseTables.cashRequests,
        {
          'status': normalizedOutcome,
          'decided_by_name': profile.userName,
          'decision_note': normalizedOutcome == 'REJECTED'
              ? normalizedReason
              : null,
          'decision_remarks':
              normalizedOutcome == 'REJECTED' &&
                  normalizedRemarks?.isNotEmpty == true
              ? normalizedRemarks
              : null,
          'updated_at': now,
          'sync_state': 'pending',
        },
        where:
            "id = ? AND center_id = ? AND UPPER(status) IN ('PENDING', 'WAITING_SUPERVISOR', 'PENDING_REVIEW')",
        whereArgs: [normalizedId, centerId],
      );
      if (updated != 1) {
        throw StateError(
          'Only a pending cash request at the active center can be decided.',
        );
      }
      await OutboxQueue.enqueue(
        txn,
        method: 'POST',
        path: '/cash-requests/$normalizedId/decide',
        entity: DatabaseTables.cashRequests,
        entityId: normalizedId,
        kind: 'decide',
        body: {
          'outcome': normalizedOutcome,
          if (normalizedOutcome == 'REJECTED') 'reason': normalizedReason,
          if (normalizedOutcome == 'REJECTED' &&
              normalizedRemarks?.isNotEmpty == true)
            'remarks': normalizedRemarks,
        },
        refs: [normalizedId, centerId],
        createdAt: now,
      );
    });
  }

  Future<String> saveCashRequest({
    required double amount,
    required String reason,
    String? description,
  }) async {
    if (!amount.isFinite ||
        amount <= 0 ||
        amount > 9999999 ||
        !_hasAtMostDecimalPlaces(amount, 2)) {
      throw ArgumentError.value(
        amount,
        'amount',
        'Requested amount must be greater than zero, within ₹99,99,999, and use up to 2 decimal places.',
      );
    }
    final normalizedReason = reason.trim();
    final normalizedDescription = description?.trim();
    if (normalizedReason.isEmpty || normalizedReason.length > 255) {
      throw const LocalWriteValidationException(
        'Reason is required and must be 255 characters or fewer.',
        field: 'reason',
      );
    }
    if ((normalizedDescription?.length ?? 0) > 255) {
      throw const LocalWriteValidationException(
        'Description must be 255 characters or fewer.',
        field: 'description',
      );
    }

    final centerId = await activeCenterId;
    final userId = await currentUserId;
    if (centerId == null || userId == null) {
      throw StateError('Active center and signed-in user are required.');
    }
    final profile = await getProfile();
    final requestId = UuidGenerator.v4();
    final now = DateTime.now().toUtc().toIso8601String();
    late final int outboxSeq;

    await _database.runInTransaction((txn) async {
      await txn.insert(DatabaseTables.cashRequests, {
        'id': requestId,
        'center_id': centerId,
        'requested_by': userId,
        'requested_by_name': profile.userName,
        'amount': amount,
        'reason': normalizedReason,
        'description': normalizedDescription?.isEmpty == true
            ? null
            : normalizedDescription,
        'status': 'PENDING',
        'created_at': now,
        'updated_at': now,
        'sync_state': 'pending',
      });
      outboxSeq = await OutboxQueue.enqueue(
        txn,
        method: 'PUT',
        path: '/cash-requests/$requestId',
        entity: DatabaseTables.cashRequests,
        entityId: requestId,
        kind: 'create',
        body: {
          'centerId': centerId,
          'amount': amount,
          'reason': normalizedReason,
          if (normalizedDescription?.isNotEmpty == true)
            'description': normalizedDescription,
        },
        refs: [centerId],
        createdAt: now,
      );
    });

    if (kDebugMode) {
      AppLogger.sqlite(
        'COMMIT',
        'Cash request stored | '
            'request_id=$requestId center=$centerId amount=$amount '
            'status=PENDING sync_state=pending outbox_seq=$outboxSeq '
            'method=PUT path=/cash-requests/$requestId',
      );
    }
    return requestId;
  }

  Future<List<CategoryRequestModel>> getCategoryRequests({
    bool supervisor = false,
  }) async {
    final userId = await currentUserId;
    if (!supervisor && userId == null) return const [];
    final centerId = await activeCenterId;
    if (!supervisor && centerId == null) return const [];
    final rows = supervisor
        ? await _database.rawQuery(
            '''
            SELECT r.*, c.name AS center_name
            FROM ${DatabaseTables.categoryRequests} r
            JOIN ${DatabaseTables.centers} c ON c.id = r.center_id
            WHERE r.center_id IN (
              SELECT center_id FROM ${DatabaseTables.myCenters}
            )
              AND (? IS NULL OR r.center_id = ?)
            ORDER BY
              CASE WHEN UPPER(r.status) = 'PENDING' THEN 0 ELSE 1 END,
              CASE WHEN UPPER(r.status) = 'PENDING' THEN r.created_at END ASC,
              CASE WHEN UPPER(r.status) IN ('APPROVED', 'REJECTED')
                   THEN COALESCE(r.decided_at, r.created_at) END DESC,
              r.id
          ''',
            [centerId, centerId],
          )
        : await _database.query(
            DatabaseTables.categoryRequests,
            where: 'requested_by = ? AND center_id = ?',
            whereArgs: [userId, centerId],
            orderBy: 'created_at DESC',
          );
    return rows.map(CategoryRequestModel.fromMap).toList(growable: false);
  }

  Future<void> decideCategoryRequest({
    required String requestId,
    required String outcome,
    String? reason,
  }) async {
    final normalizedId = requestId.trim();
    final normalizedOutcome = outcome.trim().toUpperCase();
    final normalizedReason = reason?.trim();
    if (normalizedId.isEmpty ||
        !const {'APPROVED', 'REJECTED'}.contains(normalizedOutcome)) {
      throw ArgumentError(
        'An expense category request and valid outcome are required.',
      );
    }
    if (normalizedOutcome == 'REJECTED' &&
        (normalizedReason == null || normalizedReason.length < 3)) {
      throw ArgumentError.value(
        reason,
        'reason',
        'Reject reason must be at least 3 characters.',
      );
    }
    if ((normalizedReason?.length ?? 0) > 1000) {
      throw ArgumentError.value(
        reason,
        'reason',
        'Reject reason must be 1000 characters or fewer.',
      );
    }
    final centerId = await activeCenterId;
    if (centerId == null) throw StateError('An active center is required.');
    final profile = await getProfile();
    final now = DateTime.now().toUtc().toIso8601String();
    await _database.runInTransaction((txn) async {
      final updated = await txn.update(
        DatabaseTables.categoryRequests,
        {
          'status': normalizedOutcome,
          'decided_by_name': profile.userName,
          'decided_at': now,
          'decision_reason': normalizedOutcome == 'REJECTED'
              ? normalizedReason
              : null,
          'sync_state': 'pending',
        },
        where: "id = ? AND center_id = ? AND UPPER(status) = 'PENDING'",
        whereArgs: [normalizedId, centerId],
      );
      if (updated != 1) {
        throw StateError(
          'Only a pending category request at the active center can be decided.',
        );
      }
      await OutboxQueue.enqueue(
        txn,
        method: 'POST',
        path: '/expense-categories/requests/$normalizedId/decide',
        entity: DatabaseTables.categoryRequests,
        entityId: normalizedId,
        kind: 'decide',
        body: {
          'outcome': normalizedOutcome,
          if (normalizedOutcome == 'REJECTED') 'reason': normalizedReason,
        },
        refs: [normalizedId, centerId],
        createdAt: now,
      );
    });
  }

  Future<String> saveCategoryRequest({
    required String name,
    String? reason,
  }) async {
    final normalizedName = name.trim();
    if (normalizedName.length < 2 || normalizedName.length > 100) {
      throw const LocalWriteValidationException(
        'Category name must be between 2 and 100 characters.',
        field: 'name',
      );
    }
    final centerId = await activeCenterId;
    final userId = await currentUserId;
    if (centerId == null || userId == null) {
      throw StateError('Active center and signed-in user are required.');
    }
    final profile = await getProfile();

    final requestId = UuidGenerator.v4();
    final now = DateTime.now().toUtc().toIso8601String();
    final normalizedReason = reason?.trim();
    if ((normalizedReason?.length ?? 0) > 255) {
      throw const LocalWriteValidationException(
        'Reason must be 255 characters or fewer.',
        field: 'reason',
      );
    }
    final body = <String, Object?>{
      'centerId': centerId,
      'name': normalizedName,
      'reason': normalizedReason?.isEmpty == true ? null : normalizedReason,
    };

    await _database.runInTransaction((txn) async {
      final categories = await txn.query(
        DatabaseTables.expenseCategories,
        columns: const ['id'],
        where: 'center_id = ? AND LOWER(TRIM(name)) = LOWER(?)',
        whereArgs: [centerId, normalizedName],
        limit: 1,
      );
      if (categories.isNotEmpty) {
        throw const LocalWriteValidationException(
          'This expense category already exists at the center.',
          field: 'name',
        );
      }
      final pending = await txn.query(
        DatabaseTables.categoryRequests,
        columns: const ['id'],
        where:
            "center_id = ? AND LOWER(TRIM(name)) = LOWER(?) AND UPPER(status) IN ('PENDING', 'OPEN')",
        whereArgs: [centerId, normalizedName],
        limit: 1,
      );
      if (pending.isNotEmpty) {
        throw const LocalWriteValidationException(
          'A request for this category is already pending.',
          field: 'name',
        );
      }
      await txn.insert(DatabaseTables.categoryRequests, {
        'id': requestId,
        'center_id': centerId,
        'requested_by': userId,
        'requested_by_name': profile.userName,
        'name': normalizedName,
        'reason': normalizedReason?.isEmpty == true ? null : normalizedReason,
        'status': 'PENDING',
        'created_at': now,
        'sync_state': 'pending',
      });
      await OutboxQueue.enqueue(
        txn,
        method: 'PUT',
        path: '/expense-categories/requests/$requestId',
        entity: DatabaseTables.categoryRequests,
        entityId: requestId,
        kind: 'create',
        body: body,
        refs: [centerId],
        createdAt: now,
      );
    });

    if (kDebugMode) {
      AppLogger.sqlite(
        'COMMIT',
        'Category request stored | '
            'request_id=$requestId center=$centerId '
            'status=PENDING sync_state=pending '
            'method=PUT path=/expense-categories/requests/$requestId',
      );
    }
    return requestId;
  }

  Future<List<TransferModel>> getTransfers({
    bool supervisor = false,
    String? status,
    bool allCenters = false,
  }) async {
    final conditions = <String>[];
    final args = <Object?>[];
    if (!allCenters) {
      final centerId = await activeCenterId;
      if (!supervisor && centerId == null) return const [];
      conditions.add(
        supervisor
            ? 't.center_id IN (SELECT center_id FROM ${DatabaseTables.myCenters})'
            : 't.center_id = ?',
      );
      if (!supervisor) args.add(centerId);
    }
    if (status != null && status.isNotEmpty) {
      conditions.add('t.status = ?');
      args.add(status);
    }
    final rows = await _database.rawQuery('''
      SELECT t.*, c.name AS center_name, COUNT(ti.id) AS lines,
             COALESCE(SUM(COALESCE(ti.dispatched_qty, ti.qty)), 0) AS total_qty,
             COALESCE(SUM(CASE WHEN UPPER(COALESCE(i.unit_code, 'KG')) = 'PCS'
               THEN 0 ELSE COALESCE(ti.dispatched_qty, ti.qty) END), 0)
               AS total_kg,
             COALESCE(SUM(CASE WHEN UPPER(COALESCE(i.unit_code, 'KG')) = 'PCS'
               THEN COALESCE(ti.dispatched_qty, ti.qty) ELSE 0 END), 0)
               AS total_pcs
      FROM ${DatabaseTables.transfers} t
      LEFT JOIN ${DatabaseTables.centers} c ON c.id = t.center_id
      LEFT JOIN ${DatabaseTables.transferItems} ti ON ti.transfer_id = t.id
      LEFT JOIN ${DatabaseTables.items} i ON i.id = ti.item_id
      ${conditions.isEmpty ? '' : 'WHERE ${conditions.join(' AND ')}'}
      GROUP BY t.id
      ORDER BY t.requested_at DESC
    ''', args);
    return rows.map(TransferModel.fromMap).toList(growable: false);
  }

  Future<List<TransferVehicleModel>> getTransferVehicles() async {
    final rows = await _database.query(
      DatabaseTables.transferVehicles,
      orderBy: 'number COLLATE NOCASE',
    );
    return rows.map(TransferVehicleModel.fromMap).toList(growable: false);
  }

  Future<void> approveTransfer({
    required String transferId,
    required String destinationId,
    String? transferVehicleId,
    String? vehicleNumber,
    String? transporterName,
    double? transferFee,
    DateTime? vehicleArrivalTime,
    String? note,
  }) async {
    final normalizedDestinationId = destinationId.trim();
    if (normalizedDestinationId.isEmpty) {
      throw const TransferDecisionValidationException(
        'Choose where the material is going.',
      );
    }
    final centerId = await activeCenterId;
    if (centerId != null && normalizedDestinationId == centerId) {
      throw const TransferDecisionValidationException(
        'Choose a destination other than the current center.',
      );
    }

    final destinationRows = await _database.query(
      DatabaseTables.destinations,
      where: 'id = ?',
      whereArgs: [normalizedDestinationId],
      limit: 1,
    );
    if (destinationRows.isEmpty) {
      throw const TransferDecisionValidationException(
        'Choose where the material is going.',
      );
    }
    final destinationName = destinationRows.single['name'] as String;
    final destinationCompanyCode =
        (destinationRows.single['company_code'] as String?)?.trim();
    final destinationLabel = destinationCompanyCode?.isNotEmpty == true
        ? '$destinationName ($destinationCompanyCode)'
        : destinationName;

    TransferVehicleModel? listedVehicle;
    final normalizedVehicleId = transferVehicleId?.trim();
    if (normalizedVehicleId != null && normalizedVehicleId.isNotEmpty) {
      final vehicleRows = await _database.query(
        DatabaseTables.transferVehicles,
        where: 'id = ?',
        whereArgs: [normalizedVehicleId],
        limit: 1,
      );
      if (vehicleRows.isNotEmpty) {
        listedVehicle = TransferVehicleModel.fromMap(vehicleRows.single);
      }
      if (listedVehicle == null) {
        throw const TransferDecisionValidationException(
          'Choose the truck that will take it.',
        );
      }
    }

    final normalizedNumber = (listedVehicle?.number ?? vehicleNumber ?? '')
        .trim()
        .toUpperCase();
    if (normalizedNumber.length < 4 || normalizedNumber.length > 20) {
      throw const TransferDecisionValidationException(
        'Enter the number as on the plate.',
      );
    }
    final ownership = listedVehicle?.ownership.toUpperCase() ?? 'HIRED';
    final normalizedTransporter =
        (listedVehicle?.transporterName ?? transporterName)?.trim();
    if ((normalizedTransporter?.length ?? 0) > 255) {
      throw const TransferDecisionValidationException(
        'Transporter name must be 255 characters or fewer.',
      );
    }
    final fee = ownership == 'COMPANY' ? 0.0 : transferFee;
    if (fee == null ||
        !fee.isFinite ||
        fee < 0 ||
        ((fee * 100).roundToDouble() - (fee * 100)).abs() > 0.000001) {
      throw const TransferDecisionValidationException(
        'Enter the fee in rupees for this hired truck.',
      );
    }
    final normalizedNote = note?.trim();
    if ((normalizedNote?.length ?? 0) > 255) {
      throw const TransferDecisionValidationException(
        'Note must be 255 characters or fewer.',
      );
    }
    if (vehicleArrivalTime != null &&
        vehicleArrivalTime.isBefore(DateTime.now())) {
      throw const TransferDecisionValidationException(
        'Vehicle arrival date and time cannot be in the past.',
      );
    }
    // transporterName is optional on approval (POST /transfers/{id}/approve,
    // choice 2); only its length is checked above.

    final profile = await getProfile();
    final now = DateTime.now().toUtc().toIso8601String();
    final arrival = vehicleArrivalTime?.toUtc().toIso8601String();
    final vehicleBody = listedVehicle == null
        ? <String, Object?>{
            'vehicleNumber': normalizedNumber,
            'transporterName': normalizedTransporter?.isEmpty == true
                ? null
                : normalizedTransporter,
            'transferFee': fee,
          }
        : <String, Object?>{
            'transferVehicleId': listedVehicle.id,
            if (listedVehicle.isHired) 'transferFee': fee,
          };
    final body = <String, Object?>{
      'destinationFacilityId': normalizedDestinationId,
      'vehicleArrivalTime': ?arrival,
      'vehicle': vehicleBody,
      if (normalizedNote?.isNotEmpty == true) 'note': normalizedNote,
    };

    await _database.runInTransaction((txn) async {
      final updated = await txn.update(
        DatabaseTables.transfers,
        {
          'status': 'APPROVED',
          'destination_id': normalizedDestinationId,
          'destination_name': destinationLabel,
          'truck_expected_at': arrival,
          'transfer_vehicle_id': listedVehicle?.id,
          'planned_vehicle_number': normalizedNumber,
          'planned_vehicle_ownership': ownership,
          'transporter_name': ownership == 'COMPANY'
              ? null
              : normalizedTransporter,
          'transfer_fee': fee,
          'dispatch_note': normalizedNote?.isEmpty == true
              ? null
              : normalizedNote,
          'decided_by_name': profile.userName,
          'approved_at': now,
          'sync_state': 'pending',
        },
        where: "id = ? AND status IN ('REQUESTED', 'PENDING')",
        whereArgs: [transferId],
      );
      if (updated != 1) {
        throw StateError('This transfer is no longer waiting for approval.');
      }
      await OutboxQueue.enqueue(
        txn,
        method: 'POST',
        path: '/transfers/$transferId/approve',
        entity: DatabaseTables.transfers,
        entityId: transferId,
        kind: 'approve',
        body: body,
        refs: [
          normalizedDestinationId,
          if (listedVehicle != null) listedVehicle.id,
        ],
        createdAt: now,
      );
    });
  }

  Future<void> rejectTransfer({
    required String transferId,
    required String reason,
    String? remarks,
  }) async {
    final normalizedReason = reason.trim();
    final normalizedRemarks = remarks?.trim();
    if (normalizedReason.length < 3 || normalizedReason.length > 1000) {
      throw const TransferDecisionValidationException(
        'Rejection reason must be between 3 and 1000 characters.',
      );
    }
    if ((normalizedRemarks?.length ?? 0) > 1000) {
      throw const TransferDecisionValidationException(
        'Rejection remarks must be 1000 characters or fewer.',
      );
    }
    final profile = await getProfile();
    final now = DateTime.now().toUtc().toIso8601String();
    await _database.runInTransaction((txn) async {
      final updated = await txn.update(
        DatabaseTables.transfers,
        {
          'status': 'REJECTED',
          'rejection_reason': normalizedReason,
          'rejection_remarks': normalizedRemarks?.isEmpty == true
              ? null
              : normalizedRemarks,
          'decided_by_name': profile.userName,
          'approved_at': now,
          'sync_state': 'pending',
        },
        where: "id = ? AND status IN ('REQUESTED', 'PENDING')",
        whereArgs: [transferId],
      );
      if (updated != 1) {
        throw StateError('This transfer is no longer waiting for approval.');
      }
      await OutboxQueue.enqueue(
        txn,
        method: 'POST',
        path: '/transfers/$transferId/reject',
        entity: DatabaseTables.transfers,
        entityId: transferId,
        kind: 'reject',
        body: {
          'reason': normalizedReason,
          'remarks': normalizedRemarks?.isEmpty == true
              ? null
              : normalizedRemarks,
        },
        createdAt: now,
      );
    });
  }

  Future<String> saveTransferRequest({
    required Map<String, double> itemQuantities,
    // Optional per PUT /transfers; null is sent as "not given".
    double? estimatedExpense,
    String? note,
  }) async {
    // Also repair an already-open version-1 database (for example after a hot
    // reload) before writing fields recently added to the baseline schema.
    await _database.ensureCurrentSchema();

    final normalizedItems = Map<String, double>.fromEntries(
      itemQuantities.entries.where(
        (entry) => entry.key.trim().isNotEmpty && entry.value > 0,
      ),
    );
    if (normalizedItems.isEmpty) {
      throw ArgumentError('At least one transfer item is required.');
    }
    if (normalizedItems.length > 50) {
      throw ArgumentError('A transfer can contain up to 50 items.');
    }
    for (final entry in normalizedItems.entries) {
      if (!entry.value.isFinite ||
          entry.value <= 0 ||
          entry.value > 999999.999 ||
          !_hasAtMostDecimalPlaces(entry.value, 3)) {
        throw const LocalWriteValidationException(
          'Each transfer quantity must be greater than zero and use up to 3 decimal places.',
          field: 'items.quantity',
        );
      }
    }
    if (estimatedExpense != null &&
        (!estimatedExpense.isFinite ||
            estimatedExpense < 0 ||
            estimatedExpense > 9999999)) {
      throw ArgumentError.value(
        estimatedExpense,
        'estimatedExpense',
        'Estimated expense must be zero or greater.',
      );
    }

    final centerId = await activeCenterId;
    final userId = await currentUserId;
    final profile = await getProfile();
    if (centerId == null || userId == null) {
      throw StateError('Active center and signed-in user are required.');
    }

    final transferId = UuidGenerator.v4();
    final now = DateTime.now().toUtc().toIso8601String();
    final normalizedNote = note?.trim();
    if ((normalizedNote?.length ?? 0) > 255) {
      throw const LocalWriteValidationException(
        'Transfer note must be 255 characters or fewer.',
        field: 'note',
      );
    }
    final totalQty = normalizedItems.values.fold<double>(0, (a, b) => a + b);
    final body = <String, Object?>{
      'centerId': centerId,
      'items': [
        for (final item in normalizedItems.entries)
          {'itemId': item.key, 'quantity': item.value},
      ],
      'estimatedExpense': estimatedExpense,
      'note': normalizedNote?.isEmpty == true ? null : normalizedNote,
    };

    await _database.runInTransaction((txn) async {
      for (final item in normalizedItems.entries) {
        final freeQuantity = await _transferFreeQuantity(
          txn,
          centerId: centerId,
          itemId: item.key,
        );
        if (item.value > freeQuantity) {
          throw TransferStockUnavailableException(
            itemId: item.key,
            requestedQuantity: item.value,
            freeQuantity: freeQuantity,
          );
        }
      }

      await txn.insert(DatabaseTables.transfers, {
        'id': transferId,
        'center_id': centerId,
        'type': 'STOCK_TRANSFER',
        'status': 'PENDING',
        'fixed_qty': totalQty,
        'estimated_expense': estimatedExpense,
        'note': normalizedNote?.isEmpty == true ? null : normalizedNote,
        'requested_by': userId,
        'requested_by_name': profile.userName ?? '',
        'requested_at': now,
        'updated_at': now,
        'sync_state': 'pending',
      });
      for (final item in normalizedItems.entries) {
        await txn.insert(DatabaseTables.transferItems, {
          'id': UuidGenerator.v4(),
          'transfer_id': transferId,
          'item_id': item.key,
          'qty': item.value,
          'dispatched_qty': null,
        });
      }
      await OutboxQueue.enqueue(
        txn,
        method: 'PUT',
        path: '/transfers/$transferId',
        entity: DatabaseTables.transfers,
        entityId: transferId,
        kind: 'create',
        body: body,
        refs: [centerId, ...normalizedItems.keys],
        createdAt: now,
      );
    });

    if (kDebugMode) {
      AppLogger.sqlite(
        'COMMIT',
        'Transfer stored | '
            'transfer_id=$transferId center=$centerId status=PENDING '
            'items=${normalizedItems.length} total_qty=$totalQty '
            'estimated_expense=$estimatedExpense outbox_path=/transfers/$transferId',
      );
    }
    return transferId;
  }

  Future<TransferModel?> getTransfer(String transferId) async {
    final centerId = await activeCenterId;
    if (centerId == null) return null;
    final rows = await _database.rawQuery(
      '''
      SELECT t.*, c.name AS center_name, COUNT(ti.id) AS lines,
             COALESCE(SUM(COALESCE(ti.dispatched_qty, ti.qty)), 0) AS total_qty
      FROM ${DatabaseTables.transfers} t
      LEFT JOIN ${DatabaseTables.centers} c ON c.id = t.center_id
      LEFT JOIN ${DatabaseTables.transferItems} ti ON ti.transfer_id = t.id
      WHERE t.id = ? AND t.center_id = ?
      GROUP BY t.id
      LIMIT 1
      ''',
      [transferId, centerId],
    );
    return rows.isEmpty ? null : TransferModel.fromMap(rows.single);
  }

  Future<List<TransferItemModel>> getTransferItems(String transferId) async {
    final centerId = await activeCenterId;
    if (centerId == null) return const [];
    final rows = await _database.rawQuery(
      '''
      SELECT ti.*, i.name, i.unit_code,
             (SELECT MAX(cn.local_name) FROM ${DatabaseTables.centerItems} cn
               WHERE cn.center_id = t.center_id AND cn.item_id = ti.item_id)
               AS local_name
      FROM ${DatabaseTables.transferItems} ti
      LEFT JOIN ${DatabaseTables.items} i ON i.id = ti.item_id
      JOIN ${DatabaseTables.transfers} t ON t.id = ti.transfer_id
      WHERE ti.transfer_id = ? AND t.center_id = ?
      ORDER BY i.name COLLATE NOCASE
    ''',
      [transferId, centerId],
    );
    return rows.map(TransferItemModel.fromMap).toList(growable: false);
  }

  Future<TransferDispatchDraftModel> getTransferDispatchDraft(
    String transferId,
  ) async {
    final centerId = await activeCenterId;
    String? vehicleNumber;
    String? driverName;
    final transferRows = await _database.query(
      DatabaseTables.transfers,
      columns: const ['vehicle_plate', 'planned_vehicle_number', 'driver_name'],
      where: 'id = ? AND center_id = ?',
      whereArgs: [transferId, centerId],
      limit: 1,
    );
    if (transferRows.isNotEmpty) {
      vehicleNumber =
          transferRows.single['vehicle_plate'] as String? ??
          transferRows.single['planned_vehicle_number'] as String?;
      driverName = transferRows.single['driver_name'] as String?;
    }
    final photoRows = await _database.query(
      DatabaseTables.photos,
      where: 'owner_table = ? AND owner_id = ? AND field IN (?, ?)',
      whereArgs: [
        DatabaseTables.transfers,
        transferId,
        'vehicle',
        'weighbridge',
      ],
      orderBy: 'created_at, id',
    );
    return TransferDispatchDraftModel(
      vehicleNumber: vehicleNumber,
      driverName: driverName,
      photos: photoRows
          .map(TransferDispatchPhotoModel.fromMap)
          .toList(growable: false),
    );
  }

  Future<void> saveTransferDispatchDraft({
    required String transferId,
    required String vehicleNumber,
    required String driverName,
  }) async {
    final plate = vehicleNumber.trim();
    final driver = driverName.trim();
    if (plate.length < 4 ||
        plate.length > 20 ||
        driver.isEmpty ||
        driver.length > 255) {
      throw const TransferDispatchValidationException(
        'Enter a valid vehicle number and driver name.',
      );
    }
    final vehiclePhotos = await _database.query(
      DatabaseTables.photos,
      columns: const ['id'],
      where: 'owner_table = ? AND owner_id = ? AND field = ?',
      whereArgs: [DatabaseTables.transfers, transferId, 'vehicle'],
      orderBy: 'created_at, id',
    );
    if (vehiclePhotos.isEmpty || vehiclePhotos.length > 10) {
      throw const TransferDispatchValidationException(
        'Add between 1 and 10 vehicle photos.',
      );
    }
    final updated = await _database.update(
      DatabaseTables.transfers,
      {
        'vehicle_plate': plate,
        'driver_name': driver,
        'vehicle_photo_urls': jsonEncode(
          vehiclePhotos.map((row) => row['id']).toList(growable: false),
        ),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
        'sync_state': 'pending',
      },
      where: 'id = ? AND status = ?',
      whereArgs: [transferId, 'APPROVED'],
    );
    if (updated != 1) {
      throw const TransferDispatchValidationException(
        'Only an approved transfer can start loading.',
      );
    }
    if (kDebugMode) {
      AppLogger.sqlite(
        'UPDATE_TRANSFER',
        'Loading details stored | '
            'transfer_id=$transferId '
            'photos=${vehiclePhotos.length} table=transfers api_call=false',
      );
    }
  }

  Future<TransferDispatchPhotoModel> addTransferDispatchPhoto({
    required String transferId,
    required String field,
    required String localPath,
  }) async {
    final sizeBytes = await _localFileSize(localPath);
    if (field != 'vehicle' && field != 'weighbridge') {
      throw ArgumentError.value(
        field,
        'field',
        'Unsupported dispatch photo field',
      );
    }
    final existing = await _database.rawQuery(
      'SELECT COUNT(*) AS total FROM ${DatabaseTables.photos} '
      'WHERE owner_table = ? AND owner_id = ? AND field = ?',
      [DatabaseTables.transfers, transferId, field],
    );
    if (((existing.single['total'] as num?)?.toInt() ?? 0) >= 10) {
      throw const TransferDispatchValidationException(
        'A maximum of 10 photos is allowed.',
      );
    }
    final id = UuidGenerator.v4();
    await _database.insert(DatabaseTables.photos, {
      'id': id,
      'owner_table': DatabaseTables.transfers,
      'owner_id': transferId,
      'field': field,
      'purpose': 'TRANSFER_HANDOVER',
      'content_type': 'image/jpeg',
      'local_path': localPath,
      'status': 'local',
      'size_bytes': sizeBytes,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });
    if (kDebugMode) {
      AppLogger.sqlite(
        'INSERT_PHOTO',
        'transfer_id=$transferId '
            'photo_id=$id field=$field',
      );
    }
    return TransferDispatchPhotoModel(
      id: id,
      field: field,
      localPath: localPath,
      status: 'local',
    );
  }

  Future<void> removeTransferDispatchPhoto(String photoId) async {
    await _database.delete(
      DatabaseTables.photos,
      where: 'id = ?',
      whereArgs: [photoId],
    );
  }

  Future<void> submitTransferDispatch({
    required String transferId,
    required String vehicleNumber,
    required String driverName,
    required double dispatchedWeight,
    int? baleCount,
    double? piecesLoaded,
  }) async {
    final plate = vehicleNumber.trim();
    final driver = driverName.trim();
    if (plate.length < 4 || plate.length > 20) {
      throw const TransferDispatchValidationException(
        'Vehicle number must be 4 to 20 characters.',
      );
    }
    if (driver.isEmpty || driver.length > 255) {
      throw const TransferDispatchValidationException(
        'Driver name is required and must be 255 characters or fewer.',
      );
    }
    if (!dispatchedWeight.isFinite ||
        dispatchedWeight <= 0 ||
        dispatchedWeight > 999999.999 ||
        !_hasAtMostDecimalPlaces(dispatchedWeight, 3)) {
      throw const TransferDispatchValidationException(
        'Loaded weight must be more than zero.',
      );
    }
    if (baleCount != null && (baleCount < 1 || baleCount > 9999)) {
      throw const TransferDispatchValidationException(
        'Bales must be between 1 and 9999.',
      );
    }

    final transferRows = await _database.query(
      DatabaseTables.transfers,
      columns: const ['center_id', 'status', 'note'],
      where: 'id = ?',
      whereArgs: [transferId],
      limit: 1,
    );
    if (transferRows.isEmpty || transferRows.single['status'] != 'APPROVED') {
      throw const TransferDispatchValidationException(
        'Only an approved transfer can be dispatched.',
      );
    }
    final itemRows = await _database.rawQuery(
      '''
      SELECT ti.id, ti.item_id, ti.qty, ti.dispatched_qty, i.unit_code
      FROM ${DatabaseTables.transferItems} ti
      LEFT JOIN ${DatabaseTables.items} i ON i.id = ti.item_id
      WHERE ti.transfer_id = ?
      ORDER BY ti.id
      ''',
      [transferId],
    );
    if (itemRows.isEmpty) {
      throw const TransferDispatchValidationException(
        'A transfer dispatch must contain at least one item.',
      );
    }
    final singleItemIsPieces =
        itemRows.length == 1 &&
        itemRows.single['unit_code']?.toString().toUpperCase() == 'PCS';
    if (singleItemIsPieces &&
        (piecesLoaded == null ||
            !piecesLoaded.isFinite ||
            piecesLoaded <= 0 ||
            piecesLoaded != piecesLoaded.roundToDouble())) {
      throw const TransferDispatchValidationException(
        'Enter how many pieces went.',
      );
    }
    final dispatchItems = [
      for (final item in itemRows)
        {
          'itemId': item['item_id'],
          'quantity': itemRows.length == 1
              ? (singleItemIsPieces ? piecesLoaded : dispatchedWeight)
              : ((item['dispatched_qty'] ?? item['qty']) as num).toDouble(),
        },
    ];
    final photos = await _database.query(
      DatabaseTables.photos,
      columns: const ['id', 'field'],
      where: 'owner_table = ? AND owner_id = ? AND field IN (?, ?)',
      whereArgs: [
        DatabaseTables.transfers,
        transferId,
        'vehicle',
        'weighbridge',
      ],
      orderBy: 'created_at, id',
    );
    final vehiclePhotoIds = photos
        .where((row) => row['field'] == 'vehicle')
        .map((row) => row['id']! as String)
        .toList(growable: false);
    final weighbridgePhotoIds = photos
        .where((row) => row['field'] == 'weighbridge')
        .map((row) => row['id']! as String)
        .toList(growable: false);
    if (vehiclePhotoIds.isEmpty || vehiclePhotoIds.length > 10) {
      throw const TransferDispatchValidationException(
        'Add between 1 and 10 vehicle photos.',
      );
    }
    if (weighbridgePhotoIds.length > 10) {
      throw const TransferDispatchValidationException(
        'A maximum of 10 weighbridge photos is allowed.',
      );
    }

    final coordinates = await DeviceLocationService.instance
        .bestAvailableCoordinates(requestPermission: true);
    final now = DateTime.now().toUtc().toIso8601String();
    final body = <String, Object?>{
      'centerId': transferRows.single['center_id'],
      'handedOverAt': now,
      'vehicleNumber': plate,
      'driverName': driver,
      'vehiclePhotoUrls': vehiclePhotoIds,
      'dispatchedWeight': dispatchedWeight,
      ...(baleCount == null
          ? const <String, Object?>{}
          : <String, Object?>{'baleCount': baleCount}),
      'weighbridgePhotoUrls': weighbridgePhotoIds,
      'items': dispatchItems,
      'note': transferRows.single['note'],
      if (coordinates != null)
        'gps': {'lat': coordinates.latitude, 'lng': coordinates.longitude},
    };
    await _database.runInTransaction((txn) async {
      final stockByItem = {
        for (final stock in await _getTransferDispatchStock(
          txn,
          transferId: transferId,
          centerId: transferRows.single['center_id']! as String,
        ))
          stock.itemId: stock,
      };
      for (final dispatchItem in dispatchItems) {
        final itemId = dispatchItem['itemId']! as String;
        final attempted = (dispatchItem['quantity']! as num).toDouble();
        final stock = stockByItem[itemId];
        final available = stock?.quantityCanGo ?? 0;
        if ((attempted * 1000).round() > (available * 1000).round()) {
          throw TransferDispatchStockExceededException(
            itemId: itemId,
            itemName: stock?.name ?? 'Removed item',
            unitCode: stock?.unitCode ?? 'KG',
            attemptedQuantity: attempted,
            availableQuantity: available,
          );
        }
      }
      final updated = await txn.update(
        DatabaseTables.transfers,
        {
          'status': 'DISPATCHED',
          'handed_over_at': now,
          'vehicle_plate': plate,
          'driver_name': driver,
          'dispatched_weight': dispatchedWeight,
          'bale_count': baleCount,
          'gps_lat': coordinates?.latitude,
          'gps_lng': coordinates?.longitude,
          'vehicle_photo_urls': jsonEncode(vehiclePhotoIds),
          'weighbridge_photo_urls': jsonEncode(weighbridgePhotoIds),
          'updated_at': now,
          'sync_state': 'pending',
        },
        where: 'id = ? AND status = ?',
        whereArgs: [transferId, 'APPROVED'],
      );
      if (updated != 1) {
        throw const TransferDispatchValidationException(
          'Transfer is no longer approved.',
        );
      }
      for (var index = 0; index < itemRows.length; index++) {
        await txn.update(
          DatabaseTables.transferItems,
          {'dispatched_qty': dispatchItems[index]['quantity']},
          where: 'id = ?',
          whereArgs: [itemRows[index]['id']],
        );
      }
      await OutboxQueue.enqueue(
        txn,
        method: 'POST',
        path: '/transfers/$transferId/handover',
        entity: DatabaseTables.transfers,
        entityId: transferId,
        kind: 'handover',
        body: body,
        blockingPhotoIds: [...vehiclePhotoIds, ...weighbridgePhotoIds],
        createdAt: now,
      );
    });
    if (kDebugMode) {
      AppLogger.sqlite(
        'COMMIT',
        'Transfer dispatched | '
            'transfer_id=$transferId vehicle_photos=${vehiclePhotoIds.length} '
            'weighbridge_photos=${weighbridgePhotoIds.length} '
            'outbox_path=/transfers/$transferId/handover',
      );
    }
  }

  Future<List<TransferDispatchStockModel>> getTransferDispatchStock(
    String transferId,
  ) async {
    final transfer = await _database.query(
      DatabaseTables.transfers,
      columns: const ['center_id'],
      where: 'id = ?',
      whereArgs: [transferId],
      limit: 1,
    );
    if (transfer.isEmpty || transfer.single['center_id'] == null) {
      return const [];
    }
    return _getTransferDispatchStock(
      await _database.database,
      transferId: transferId,
      centerId: transfer.single['center_id']! as String,
    );
  }

  Future<List<TransferDispatchStockModel>> _getTransferDispatchStock(
    DatabaseExecutor executor, {
    required String transferId,
    required String centerId,
  }) async {
    final rows = await executor.rawQuery(
      '''
      WITH line AS (
        SELECT item_id
        FROM ${DatabaseTables.transferItems}
        WHERE transfer_id = ?
      ), in_hand AS (
        SELECT s.item_id,
               SUM(s.qty) + COALESCE((
                 SELECT SUM(ci.verified_qty)
                 FROM ${DatabaseTables.collectionItems} ci
                 JOIN ${DatabaseTables.collections} c
                   ON c.id = ci.collection_id
                 WHERE c.center_id = s.center_id
                   AND ci.item_id = s.item_id
                   AND c.sync_state = 'pending'
                   AND c.status = 'SUBMITTED'
               ), 0) AS qty_now
        FROM ${DatabaseTables.stock} s
        WHERE s.center_id = ?
          AND s.stage = 'RM'
          AND s.item_id IN (SELECT item_id FROM line)
        GROUP BY s.item_id
      ), loading_elsewhere AS (
        SELECT ti.item_id, SUM(ti.dispatched_qty) AS qty
        FROM ${DatabaseTables.transferItems} ti
        JOIN ${DatabaseTables.transfers} t ON t.id = ti.transfer_id
        WHERE t.center_id = ?
          AND t.id <> ?
          AND t.status = 'DISPATCHED'
          AND t.sync_state = 'pending'
        GROUP BY ti.item_id
      )
      SELECT l.item_id, i.name, i.unit_code,
             MAX(COALESCE(h.qty_now, 0) - COALESCE(e.qty, 0), 0)
               AS qty_can_go
      FROM line l
      JOIN ${DatabaseTables.items} i ON i.id = l.item_id
      LEFT JOIN in_hand h ON h.item_id = l.item_id
      LEFT JOIN loading_elsewhere e ON e.item_id = l.item_id
      ''',
      [transferId, centerId, centerId, transferId],
    );
    return rows.map(TransferDispatchStockModel.fromMap).toList(growable: false);
  }

  Future<List<TaskModel>> getTasks({
    bool supervisor = false,
    String search = '',
  }) async {
    final userId = await currentUserId;
    if (!supervisor && userId == null) return const [];
    final centerId = await activeCenterId;
    if (!supervisor && centerId == null) return const [];
    final conditions = <String>[
      // The supervisor's list and its Home counts are the chosen centre's
      // (the docs, 29 Oct 2026); every centre only when none is chosen.
      supervisor
          ? (centerId == null
                ? 'center_id IN '
                      '(SELECT center_id FROM ${DatabaseTables.myCenters})'
                : 'center_id = ?')
          : 'assigned_to = ? AND center_id = ?',
    ];
    final args = <Object?>[
      if (!supervisor) ...[userId, centerId] else ?centerId,
    ];
    if (search.trim().isNotEmpty) {
      conditions.add('(title LIKE ? OR description LIKE ? OR note LIKE ?)');
      final like = '%${search.trim()}%';
      args.addAll([like, like, like]);
    }
    final rows = await _database.query(
      DatabaseTables.tasks,
      where: conditions.join(' AND '),
      whereArgs: args,
      orderBy: supervisor
          ? "CASE status WHEN 'PENDING' THEN 0 ELSE 1 END, due_at"
          : "CASE status WHEN 'PENDING' THEN 0 ELSE 1 END, "
                "CASE priority WHEN 'HIGH' THEN 0 WHEN 'NORMAL' THEN 1 ELSE 2 END, created_at DESC",
    );
    return rows.map(TaskModel.fromMap).toList(growable: false);
  }

  Future<TaskModel?> getTask(String taskId) async {
    final normalizedTaskId = taskId.trim();
    if (normalizedTaskId.isEmpty) return null;
    final rows = await _database.rawQuery(
      '''
      SELECT t.*, c.name AS center_name
      FROM ${DatabaseTables.tasks} t
      LEFT JOIN ${DatabaseTables.centers} c ON c.id = t.center_id
      WHERE t.id = ?
      LIMIT 1
      ''',
      [normalizedTaskId],
    );
    if (rows.isEmpty) return null;
    final row = Map<String, Object?>.from(rows.single);
    final assignmentSources = <String>[..._decodeStringList(row['photo_urls'])];
    final localReferences = await _database.query(
      DatabaseTables.photos,
      columns: const ['local_path', 'remote_url'],
      where: 'owner_table = ? AND owner_id = ? AND field = ?',
      whereArgs: [DatabaseTables.tasks, normalizedTaskId, 'reference'],
      orderBy: 'created_at',
    );
    for (final photo in localReferences) {
      final source = (photo['remote_url'] as String?)?.trim().isNotEmpty == true
          ? photo['remote_url'] as String
          : photo['local_path'] as String?;
      if (source?.trim().isNotEmpty == true &&
          !assignmentSources.contains(source)) {
        assignmentSources.add(source!);
      }
    }
    row['photo_urls'] = jsonEncode(assignmentSources);

    final completionSources = <String>[
      ..._decodeStringList(row['reference_photo_urls']),
    ];
    final localCompletions = await _database.query(
      DatabaseTables.photos,
      columns: const ['local_path', 'remote_url'],
      where: 'owner_table = ? AND owner_id = ? AND field = ?',
      whereArgs: [DatabaseTables.tasks, normalizedTaskId, 'completion'],
      orderBy: 'created_at',
    );
    for (final photo in localCompletions) {
      final source = (photo['remote_url'] as String?)?.trim().isNotEmpty == true
          ? photo['remote_url'] as String
          : photo['local_path'] as String?;
      if (source?.trim().isNotEmpty == true &&
          !completionSources.contains(source)) {
        completionSources.add(source!);
      }
    }
    row['reference_photo_urls'] = jsonEncode(completionSources);
    return TaskModel.fromMap(row);
  }

  Future<String> assignTask({
    required String centerId,
    required String assignedToId,
    required String title,
    required String description,
    required String priority,
    required DateTime dueDate,
    required List<String> photoPaths,
  }) async {
    final normalizedCenterId = centerId.trim();
    final normalizedAssignedToId = assignedToId.trim();
    final normalizedTitle = title.trim();
    final normalizedDescription = description.trim();
    final normalizedPriority = priority.trim().toUpperCase();
    final uniquePhotoPaths = photoPaths
        .map((path) => path.trim())
        .where((path) => path.isNotEmpty)
        .toSet()
        .toList(growable: false);

    if (normalizedCenterId.isEmpty) {
      throw ArgumentError.value(centerId, 'centerId', 'Center is required.');
    }
    if (normalizedAssignedToId.isEmpty) {
      throw ArgumentError.value(
        assignedToId,
        'assignedToId',
        'Agent is required.',
      );
    }
    if (normalizedTitle.length < 3 || normalizedTitle.length > 255) {
      throw const LocalWriteValidationException(
        'Task title must be between 3 and 255 characters.',
        field: 'title',
      );
    }
    if (normalizedDescription.length > 2000) {
      throw const LocalWriteValidationException(
        'Task description must be 2000 characters or fewer.',
        field: 'description',
      );
    }
    if (!const {'LOW', 'NORMAL', 'HIGH'}.contains(normalizedPriority)) {
      throw ArgumentError.value(
        priority,
        'priority',
        'Priority must be LOW, NORMAL, or HIGH.',
      );
    }
    if (!dueDate.isAfter(DateTime.now())) {
      throw ArgumentError.value(
        dueDate,
        'dueDate',
        'Due date and time must be in the future.',
      );
    }
    if (uniquePhotoPaths.length > 5) {
      throw const LocalWriteValidationException(
        'You can add up to 5 task reference photos.',
        field: 'photoUrls',
      );
    }

    final userId = await currentUserId;
    if (userId == null || userId.trim().isEmpty) {
      throw StateError('A signed-in supervisor is required.');
    }
    final profile = await getProfile();
    final centerRows = await _database.rawQuery(
      '''
      SELECT 1
      FROM ${DatabaseTables.myCenters}
      WHERE center_id = ?
      LIMIT 1
      ''',
      [normalizedCenterId],
    );
    if (centerRows.isEmpty) {
      throw StateError('The selected center is unavailable.');
    }
    final agentRows = await _database.query(
      DatabaseTables.centerPeople,
      columns: const ['name'],
      where: 'center_id = ? AND user_id = ? AND is_agent = 1',
      whereArgs: [normalizedCenterId, normalizedAssignedToId],
      limit: 1,
    );
    if (agentRows.isEmpty) {
      throw StateError('The selected agent is unavailable at this center.');
    }

    final taskId = UuidGenerator.v4();
    final now = DateTime.now().toUtc().toIso8601String();
    final dueDateUtc = dueDate.toUtc().toIso8601String();
    final photoSizes = <String, int?>{
      for (final path in uniquePhotoPaths) path: await _localFileSize(path),
    };
    final photoIds = <String>[];
    late final int outboxSeq;
    await _database.runInTransaction((txn) async {
      await txn.insert(DatabaseTables.tasks, {
        'id': taskId,
        'center_id': normalizedCenterId,
        'assigned_to': normalizedAssignedToId,
        'assigned_to_name': agentRows.single['name'],
        'assigned_by': userId,
        'assigned_by_name': profile.userName,
        'title': normalizedTitle,
        'description': normalizedDescription,
        'priority': normalizedPriority,
        'status': 'PENDING',
        'due_at': dueDateUtc,
        'photo_urls': jsonEncode(uniquePhotoPaths),
        'reference_photo_urls': '[]',
        'created_at': now,
        'sync_state': 'pending',
      });

      for (final path in uniquePhotoPaths) {
        final photoId = UuidGenerator.v4();
        photoIds.add(photoId);
        await txn.insert(DatabaseTables.photos, {
          'id': photoId,
          'owner_table': DatabaseTables.tasks,
          'owner_id': taskId,
          'field': 'reference',
          // TASK_COMPLETION is the server-supported task upload purpose and is
          // also used for the supervisor's task reference attachments.
          'purpose': 'TASK_COMPLETION',
          'content_type': 'image/jpeg',
          'local_path': path,
          'status': 'local',
          'size_bytes': photoSizes[path],
          'created_at': now,
        });
      }

      outboxSeq = await OutboxQueue.enqueue(
        txn,
        method: 'PUT',
        path: '/tasks/$taskId',
        entity: DatabaseTables.tasks,
        entityId: taskId,
        kind: 'assign',
        body: {
          'assignedToId': normalizedAssignedToId,
          'centerId': normalizedCenterId,
          'title': normalizedTitle,
          'description': normalizedDescription,
          'priority': normalizedPriority,
          'dueDate': dueDateUtc,
          'photoUrls': photoIds,
        },
        refs: [normalizedCenterId, normalizedAssignedToId],
        blockingPhotoIds: photoIds,
        createdAt: now,
      );
    });

    if (kDebugMode) {
      AppLogger.sqlite(
        'COMMIT',
        'Task assigned | task_id=$taskId center=$normalizedCenterId '
            'agent=$normalizedAssignedToId due_at=$dueDateUtc '
            'photos=${photoIds.length} '
            'outbox_seq=$outboxSeq method=PUT path=/tasks/$taskId',
      );
    }
    return taskId;
  }

  Future<void> completeTask({
    required String taskId,
    required String note,
    required List<String> photoPaths,
  }) async {
    final normalizedNote = note.trim();
    if (normalizedNote.length > 255) {
      throw const LocalWriteValidationException(
        'Completion note must be 255 characters or fewer.',
        field: 'note',
      );
    }
    final uniquePhotoPaths = photoPaths
        .map((path) => path.trim())
        .where((path) => path.isNotEmpty)
        .toSet()
        .toList(growable: false);
    if (uniquePhotoPaths.length > 5) {
      throw const LocalWriteValidationException(
        'You can add up to 5 completion photos.',
        field: 'photoUrls',
      );
    }

    final now = DateTime.now().toUtc().toIso8601String();
    final photoSizes = <String, int?>{
      for (final path in uniquePhotoPaths) path: await _localFileSize(path),
    };
    final photoIds = <String>[];
    late final int outboxSeq;

    await _database.runInTransaction((txn) async {
      final rows = await txn.query(
        DatabaseTables.tasks,
        columns: const ['status'],
        where: 'id = ?',
        whereArgs: [taskId],
        limit: 1,
      );
      if (rows.isEmpty) throw StateError('Task $taskId was not found.');
      final status = rows.single['status']?.toString().toUpperCase();
      if (status == 'COMPLETED' || status == 'CLOSED') {
        throw StateError('Task $taskId is already completed.');
      }

      for (final path in uniquePhotoPaths) {
        final photoId = UuidGenerator.v4();
        photoIds.add(photoId);
        await txn.insert(DatabaseTables.photos, {
          'id': photoId,
          'owner_table': DatabaseTables.tasks,
          'owner_id': taskId,
          'field': 'completion',
          'purpose': 'TASK_COMPLETION',
          'content_type': 'image/jpeg',
          'local_path': path,
          'status': 'local',
          'size_bytes': photoSizes[path],
          'created_at': now,
        });
      }

      final updated = await txn.update(
        DatabaseTables.tasks,
        {
          'status': 'COMPLETED',
          'note': normalizedNote,
          'completed_at': now,
          'reference_photo_urls': jsonEncode(uniquePhotoPaths),
          'sync_state': 'pending',
        },
        where: "id = ? AND UPPER(status) NOT IN ('COMPLETED', 'CLOSED')",
        whereArgs: [taskId],
      );
      if (updated != 1) {
        throw StateError('Task $taskId changed before completion was saved.');
      }

      outboxSeq = await OutboxQueue.enqueue(
        txn,
        method: 'POST',
        path: '/tasks/$taskId/complete',
        entity: DatabaseTables.tasks,
        entityId: taskId,
        kind: 'complete',
        body: {'note': normalizedNote, 'photoUrls': photoIds},
        refs: [taskId],
        blockingPhotoIds: photoIds,
        createdAt: now,
      );
    });

    if (kDebugMode) {
      AppLogger.sqlite(
        'COMMIT',
        'Task completion stored | task_id=$taskId status=COMPLETED '
            'photos=${photoIds.length} outbox_seq=$outboxSeq '
            'method=POST path=/tasks/$taskId/complete',
      );
    }
  }

  Future<void> cancelTask(String taskId) async {
    final normalizedTaskId = taskId.trim();
    if (normalizedTaskId.isEmpty) {
      throw ArgumentError.value(taskId, 'taskId', 'Task is required.');
    }
    final now = DateTime.now().toUtc().toIso8601String();
    late final int outboxSeq;
    await _database.runInTransaction((txn) async {
      final updated = await txn.rawUpdate(
        '''
        UPDATE ${DatabaseTables.tasks}
        SET status = 'CANCELLED', sync_state = 'pending'
        WHERE id = ?
          AND UPPER(status) = 'PENDING'
          AND center_id IN (
            SELECT center_id FROM ${DatabaseTables.myCenters}
          )
        ''',
        [normalizedTaskId],
      );
      if (updated != 1) {
        throw StateError(
          'Only a pending task at your centers can be cancelled.',
        );
      }
      outboxSeq = await OutboxQueue.enqueue(
        txn,
        method: 'POST',
        path: '/tasks/$normalizedTaskId/cancel',
        entity: DatabaseTables.tasks,
        entityId: normalizedTaskId,
        kind: 'cancel',
        refs: [normalizedTaskId],
        createdAt: now,
      );
    });
    if (kDebugMode) {
      AppLogger.sqlite(
        'COMMIT',
        'Task cancelled | task_id=$normalizedTaskId outbox_seq=$outboxSeq '
            'method=POST path=/tasks/$normalizedTaskId/cancel',
      );
    }
  }

  Future<List<RequestModel>> getRequests({
    bool supervisor = false,
    String search = '',
  }) async {
    final userId = await currentUserId;
    if (!supervisor && userId == null) return const [];
    final centerId = await activeCenterId;
    if (!supervisor && centerId == null) return const [];
    final conditions = <String>[
      supervisor
          ? 'center_id IN (SELECT center_id FROM ${DatabaseTables.myCenters})'
          : 'created_by = ? AND center_id = ?',
    ];
    final args = <Object?>[
      if (!supervisor) ...[userId, centerId],
    ];
    if (search.trim().isNotEmpty) {
      conditions.add('(body LIKE ? OR created_by_name LIKE ?)');
      final like = '%${search.trim()}%';
      args.addAll([like, like]);
    }
    final rows = supervisor
        ? await _database.rawQuery(
            '''
            SELECT r.*,
              (SELECT value FROM ${DatabaseTables.syncMeta}
                WHERE key = 'supervisor_name') AS supervisor_name,
              (SELECT value FROM ${DatabaseTables.syncMeta}
                WHERE key = 'supervisor_photo_url') AS supervisor_photo_url,
              (r.follow_up_at IS NOT NULL
                AND r.follow_up_at < ?
                AND UPPER(r.status) IN ('OPEN', 'PENDING')) AS overdue
            FROM ${DatabaseTables.requests} r
            WHERE ${conditions.join(' AND ')}
            ORDER BY
              CASE UPPER(r.status) WHEN 'OPEN' THEN 0 WHEN 'PENDING' THEN 0 ELSE 1 END,
              CASE r.priority WHEN 'HIGH' THEN 0 WHEN 'NORMAL' THEN 1 ELSE 2 END,
              r.created_at DESC
            ''',
            [DateTime.now().toUtc().toIso8601String(), ...args],
          )
        : await _database.rawQuery('''
            SELECT r.*,
              (SELECT value FROM ${DatabaseTables.syncMeta}
                WHERE key = 'supervisor_name') AS supervisor_name,
              (SELECT value FROM ${DatabaseTables.syncMeta}
                WHERE key = 'supervisor_photo_url') AS supervisor_photo_url
            FROM ${DatabaseTables.requests} r
            WHERE ${conditions.join(' AND ')}
            ORDER BY r.created_at DESC
            ''', args);
    return rows.map(RequestModel.fromMap).toList(growable: false);
  }

  Future<RequestModel?> getRequest(String requestId) async {
    final normalizedRequestId = requestId.trim();
    if (normalizedRequestId.isEmpty) return null;
    final rows = await _database.rawQuery(
      '''
      SELECT r.*,
        (SELECT value FROM ${DatabaseTables.syncMeta}
          WHERE key = 'supervisor_name') AS supervisor_name,
        (SELECT value FROM ${DatabaseTables.syncMeta}
          WHERE key = 'supervisor_photo_url') AS supervisor_photo_url
      FROM ${DatabaseTables.requests} r
      WHERE r.id = ?
      LIMIT 1
      ''',
      [normalizedRequestId],
    );
    return rows.isEmpty ? null : RequestModel.fromMap(rows.single);
  }

  Future<void> answerRequest({
    required String requestId,
    required String notes,
  }) async {
    final normalizedRequestId = requestId.trim();
    final normalizedNotes = notes.trim();
    if (normalizedRequestId.isEmpty) {
      throw ArgumentError.value(requestId, 'requestId', 'Request is required.');
    }
    if (normalizedNotes.length < 3 || normalizedNotes.length > 2000) {
      throw ArgumentError.value(
        notes,
        'notes',
        'Answer notes must be between 3 and 2000 characters.',
      );
    }
    final now = DateTime.now().toUtc().toIso8601String();
    late final int outboxSeq;
    await _database.runInTransaction((txn) async {
      final proofRows = await txn.query(
        DatabaseTables.photos,
        columns: const ['id'],
        where: 'owner_table = ? AND owner_id = ? AND field = ?',
        whereArgs: [DatabaseTables.requests, normalizedRequestId, 'answer'],
        orderBy: 'created_at ASC',
      );
      final proofPhotoIds = proofRows
          .map((row) => row['id'])
          .whereType<String>()
          .toList(growable: false);
      final updated = await txn.rawUpdate(
        '''
        UPDATE ${DatabaseTables.requests}
        SET status = 'CLOSED', answer = ?, answered_at = ?, sync_state = 'pending'
        WHERE id = ?
          AND UPPER(status) = 'OPEN'
          AND center_id IN (
            SELECT center_id FROM ${DatabaseTables.myCenters}
          )
        ''',
        [normalizedNotes, now, normalizedRequestId],
      );
      if (updated != 1) {
        throw StateError(
          'Only an open request at your centers can be answered.',
        );
      }
      outboxSeq = await OutboxQueue.enqueue(
        txn,
        method: 'POST',
        path: '/requests/$normalizedRequestId/answer',
        entity: DatabaseTables.requests,
        entityId: normalizedRequestId,
        kind: 'answer',
        body: {'notes': normalizedNotes, 'photoUrls': proofPhotoIds},
        refs: [normalizedRequestId],
        blockingPhotoIds: proofPhotoIds,
        createdAt: now,
      );
    });
    if (kDebugMode) {
      AppLogger.sqlite(
        'COMMIT',
        'Request answered | request_id=$normalizedRequestId '
            'outbox_seq=$outboxSeq method=POST '
            'path=/requests/$normalizedRequestId/answer',
      );
    }
  }

  Future<String> stageRequestAnswerPhoto({
    required String requestId,
    required String path,
  }) async {
    final normalizedRequestId = requestId.trim();
    final normalizedPath = path.trim();
    if (normalizedRequestId.isEmpty || normalizedPath.isEmpty) {
      throw ArgumentError('Request and proof photo are required.');
    }
    final requestRows = await _database.rawQuery(
      '''
      SELECT 1
      FROM ${DatabaseTables.requests}
      WHERE id = ?
        AND UPPER(status) IN ('OPEN', 'PENDING')
        AND center_id IN (
          SELECT center_id FROM ${DatabaseTables.myCenters}
        )
      LIMIT 1
      ''',
      [normalizedRequestId],
    );
    if (requestRows.isEmpty) {
      throw StateError('Only an open request at your centers can be answered.');
    }
    final photoId = UuidGenerator.v4();
    final now = DateTime.now().toUtc().toIso8601String();
    await _database.insert(DatabaseTables.photos, {
      'id': photoId,
      'owner_table': DatabaseTables.requests,
      'owner_id': normalizedRequestId,
      'field': 'answer',
      'purpose': 'REQUEST',
      'content_type': 'image/jpeg',
      'local_path': normalizedPath,
      'status': 'local',
      'size_bytes': await _localFileSize(normalizedPath),
      'created_at': now,
    });
    return photoId;
  }

  Future<void> removeRequestAnswerPhoto({
    required String requestId,
    required String photoId,
  }) async {
    await _database.delete(
      DatabaseTables.photos,
      where:
          'id = ? AND owner_table = ? AND owner_id = ? '
          "AND field = 'answer' AND status = 'local'",
      whereArgs: [photoId, DatabaseTables.requests, requestId],
    );
  }

  Future<List<String>> getRequestAnswerPhotoSources(String requestId) async {
    final rows = await _database.query(
      DatabaseTables.requests,
      columns: const ['answer_photo_urls'],
      where: 'id = ?',
      whereArgs: [requestId],
      limit: 1,
    );
    final stored = rows.isEmpty
        ? const <String>[]
        : _decodeStringList(rows.single['answer_photo_urls']);
    final photoRows = await _database.query(
      DatabaseTables.photos,
      columns: const ['id', 'local_path', 'remote_url', 'created_at'],
      where: 'owner_table = ? AND owner_id = ? AND field = ?',
      whereArgs: [DatabaseTables.requests, requestId, 'answer'],
      orderBy: 'created_at ASC',
    );
    return _photoSourcesForReferences(stored, photoRows);
  }

  Future<List<String>> getRequestPhotoSources(String requestId) async {
    final rows = await _database.query(
      DatabaseTables.requests,
      columns: const ['photo_urls'],
      where: 'id = ?',
      whereArgs: [requestId],
      limit: 1,
    );
    final stored = rows.isEmpty
        ? const <String>[]
        : _decodeStringList(rows.single['photo_urls']);
    final photoRows = await _database.query(
      DatabaseTables.photos,
      columns: const ['id', 'local_path', 'remote_url', 'created_at'],
      where: 'owner_table = ? AND owner_id = ? AND field = ?',
      whereArgs: [DatabaseTables.requests, requestId, 'request'],
      orderBy: 'created_at ASC',
    );
    return _photoSourcesForReferences(stored, photoRows);
  }

  Future<String> raiseRequest({
    required String body,
    required String priority,
    required DateTime followUpAt,
    required List<String> photoPaths,
  }) async {
    final normalizedBody = body.trim();
    if (normalizedBody.length < 3 || normalizedBody.length > 2000) {
      throw const LocalWriteValidationException(
        'Request description must be between 3 and 2000 characters.',
        field: 'body',
      );
    }
    final normalizedPriority = priority.trim().toUpperCase();
    if (!const {'LOW', 'NORMAL', 'HIGH'}.contains(normalizedPriority)) {
      throw ArgumentError.value(
        priority,
        'priority',
        'Invalid request priority.',
      );
    }
    if (!followUpAt.isAfter(DateTime.now())) {
      throw ArgumentError.value(
        followUpAt,
        'followUpAt',
        'Follow-up date and time must be in the future.',
      );
    }
    final uniquePhotoPaths = photoPaths
        .map((path) => path.trim())
        .where((path) => path.isNotEmpty)
        .toSet()
        .toList(growable: false);
    if (uniquePhotoPaths.length > 5) {
      throw const LocalWriteValidationException(
        'You can add up to 5 request photos.',
        field: 'photoUrls',
      );
    }

    final centerId = await activeCenterId;
    final userId = await currentUserId;
    if (centerId == null || userId == null) {
      throw StateError('Active center and signed-in user are required.');
    }
    final profile = await getProfile();
    final requestId = UuidGenerator.v4();
    final now = DateTime.now().toUtc().toIso8601String();
    final followUpAtUtc = followUpAt.toUtc().toIso8601String();
    final photoSizes = <String, int?>{
      for (final path in uniquePhotoPaths) path: await _localFileSize(path),
    };
    final photoIds = <String>[];
    late final int outboxSeq;

    await _database.runInTransaction((txn) async {
      for (final path in uniquePhotoPaths) {
        final photoId = UuidGenerator.v4();
        photoIds.add(photoId);
        await txn.insert(DatabaseTables.photos, {
          'id': photoId,
          'owner_table': DatabaseTables.requests,
          'owner_id': requestId,
          'field': 'request',
          'purpose': 'REQUEST',
          'content_type': 'image/jpeg',
          'local_path': path,
          'status': 'local',
          'size_bytes': photoSizes[path],
          'created_at': now,
        });
      }

      await txn.insert(DatabaseTables.requests, {
        'id': requestId,
        'center_id': centerId,
        'created_by': userId,
        'created_by_name': profile.userName,
        'body': normalizedBody,
        'priority': normalizedPriority,
        'status': 'OPEN',
        'follow_up_at': followUpAtUtc,
        // Keep the captured files visible while they are waiting to upload.
        // OutgoingSyncService replaces these paths with the uploaded URLs.
        'photo_urls': jsonEncode(uniquePhotoPaths),
        'created_at': now,
        'sync_state': 'pending',
      });

      outboxSeq = await OutboxQueue.enqueue(
        txn,
        method: 'PUT',
        path: '/requests/$requestId',
        entity: DatabaseTables.requests,
        entityId: requestId,
        kind: 'raise',
        body: {
          'centerId': centerId,
          'body': normalizedBody,
          'priority': normalizedPriority,
          'followUpAt': followUpAtUtc,
          'photoUrls': photoIds,
        },
        refs: [centerId],
        blockingPhotoIds: photoIds,
        createdAt: now,
      );
    });

    if (kDebugMode) {
      AppLogger.sqlite(
        'COMMIT',
        'Request stored | request_id=$requestId center=$centerId '
            'follow_up_at=$followUpAtUtc photos=${photoIds.length} '
            'outbox_seq=$outboxSeq method=PUT path=/requests/$requestId',
      );
    }
    return requestId;
  }

  Future<WalletSummaryModel> getWalletSummary({String? centerId}) async {
    final resolvedCenter = centerId ?? await activeCenterId;
    if (resolvedCenter == null) {
      return const WalletSummaryModel(
        balanceNow: 0,
        cashIn: 0,
        paidOut: 0,
        spent: 0,
      );
    }
    final today = _dateKey(
      DateTime.now().toUtc().add(const Duration(hours: 5, minutes: 30)),
    );
    final rows = await _database.rawQuery(
      '''
      SELECT
        COALESCE((SELECT balance FROM ${DatabaseTables.centerBalances}
          WHERE center_id = ?), 0)
          - COALESCE((SELECT SUM(amount) FROM ${DatabaseTables.expenses}
              WHERE center_id = ? AND sync_state = 'pending'), 0)
          - COALESCE((SELECT SUM(total_amount) FROM ${DatabaseTables.collections}
              WHERE center_id = ? AND sync_state = 'pending'
                AND status = 'SUBMITTED' AND takes_payment = 1
                -- Pending (pay later) takes nothing until it is paid.
                AND paid_by IN ('CASH', 'UPI')), 0) AS balance_now,
        COALESCE(SUM(CASE WHEN w.kind = 'TOP_UP' THEN w.amount END), 0)
          AS cash_in,
        -COALESCE(SUM(CASE WHEN w.kind IN (
          'COLLECTION_PAYMENT', 'COLLECTION_REVERSAL'
        ) THEN w.amount END), 0) AS paid_out,
        -COALESCE(SUM(CASE WHEN w.kind IN (
          'EXPENSE', 'EXPENSE_REVERSAL'
        ) THEN w.amount END), 0) AS spent
      FROM ${DatabaseTables.walletEntries} w
      WHERE w.center_id = ?
        -- Today's movement: what the office counts on today (30 Dec 2026). A
        -- refund counts today only when the payment it undoes also does. A row
        -- without `counts_on` counts on the IST day it was made.
        AND COALESCE(w.counts_on, date(w.created_at, '+330 minutes')) = ?
        AND (
          w.kind NOT IN ('COLLECTION_REVERSAL', 'EXPENSE_REVERSAL')
          OR (
            SELECT COALESCE(p.counts_on, date(p.created_at, '+330 minutes'))
            FROM ${DatabaseTables.walletEntries} p
            WHERE p.created_at <= w.created_at
              AND (
                (w.kind = 'COLLECTION_REVERSAL'
                  AND p.kind = 'COLLECTION_PAYMENT'
                  AND p.collection_id = w.collection_id)
                OR (w.kind = 'EXPENSE_REVERSAL'
                  AND p.kind = 'EXPENSE'
                  AND p.expense_id = w.expense_id)
              )
            ORDER BY p.created_at DESC
            LIMIT 1
          ) = ?
        )
    ''',
      [
        resolvedCenter,
        resolvedCenter,
        resolvedCenter,
        resolvedCenter,
        today,
        today,
      ],
    );
    return WalletSummaryModel.fromMap(rows.single);
  }

  Future<List<WalletEntryModel>> getWalletEntries({String? centerId}) async {
    final resolvedCenter = centerId ?? await activeCenterId;
    if (resolvedCenter == null) return const [];
    final rows = await _database.rawQuery(
      '''
      SELECT w.*, c.slip_number, e.number AS expense_number
      FROM ${DatabaseTables.walletEntries} w
      LEFT JOIN ${DatabaseTables.collections} c ON c.id = w.collection_id
      LEFT JOIN ${DatabaseTables.expenses} e ON e.id = w.expense_id
      WHERE w.center_id = ?
      ORDER BY w.created_at DESC
    ''',
      [resolvedCenter],
    );
    return rows.map(WalletEntryModel.fromMap).toList(growable: false);
  }

  Future<List<DayCloseModel>> getDayCloses({String? centerId}) async {
    final resolvedCenter = centerId ?? await activeCenterId;
    if (resolvedCenter == null) return const [];
    final rows = await _database.query(
      DatabaseTables.dayCloses,
      where: 'center_id = ?',
      whereArgs: [resolvedCenter],
      orderBy: 'date DESC',
    );
    return rows.map(DayCloseModel.fromMap).toList(growable: false);
  }

  /// The notification list: only the active role's, the rows the bell counts.
  /// The older ones that carry no role (before 20 Oct 2026) are left out of
  /// both. Another role's notifications show after switching to that role; the
  /// role switcher has their count.
  Future<List<NotificationModel>> getNotifications() async {
    final role = await activeRole;
    final rows = await _database.rawQuery(
      '''
      SELECT n.*, r.role_name AS for_role_name, 0 AS other_role
      FROM ${DatabaseTables.notifications} n
      LEFT JOIN ${DatabaseTables.myRoles} r ON r.role_key = n.role
      WHERE n.role = ?
      ORDER BY n.created_at DESC
    ''',
      [role],
    );
    return rows.map(NotificationModel.fromMap).toList(growable: false);
  }

  Future<NotificationModel?> getNotification(String id) async {
    final role = await activeRole;
    final rows = await _database.rawQuery(
      '''
      SELECT n.*, r.role_name AS for_role_name,
        CASE WHEN n.role IS NULL OR n.role = ? THEN 0 ELSE 1 END AS other_role
      FROM ${DatabaseTables.notifications} n
      LEFT JOIN ${DatabaseTables.myRoles} r ON r.role_key = n.role
      WHERE n.id = ?
      LIMIT 1
    ''',
      [role, id],
    );
    return rows.isEmpty ? null : NotificationModel.fromMap(rows.single);
  }

  Future<int> getActiveRoleUnreadNotificationCount() async {
    final role = await activeRole;
    final rows = await _database.rawQuery(
      '''
      SELECT COUNT(*)
      FROM ${DatabaseTables.notifications}
      WHERE read_at IS NULL AND role = ?
    ''',
      [role],
    );
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  Future<Map<String, int>> getOtherRoleUnreadNotificationCounts() async {
    final role = await activeRole;
    final rows = await _database.rawQuery(
      '''
      SELECT role, COUNT(*) AS unread
      FROM ${DatabaseTables.notifications}
      WHERE read_at IS NULL AND role IS NOT NULL AND role <> ?
      GROUP BY role
    ''',
      [role],
    );
    return {
      for (final row in rows)
        if (row['role'] case final String roleKey)
          roleKey: (row['unread'] as num?)?.toInt() ?? 0,
    };
  }

  Future<void> markNotificationRead(String id) =>
      _database.runInTransaction((txn) async {
        final now = DateTime.now().toUtc().toIso8601String();
        final changed = await txn.update(
          DatabaseTables.notifications,
          {'read_at': now, 'sync_state': 'pending'},
          where: 'id = ? AND read_at IS NULL',
          whereArgs: [id],
        );
        if (changed == 0) return;
        await OutboxQueue.enqueue(
          txn,
          method: 'POST',
          path: '/notifications/$id/read',
          entity: DatabaseTables.notifications,
          entityId: id,
          kind: 'read',
          createdAt: now,
        );
      });

  /// Marks every unread notification of the role in use as read, each with
  /// its own `POST /notifications/{id}/read`: another role's bell keeps its
  /// count. Returns how many were marked.
  Future<int> markActiveRoleNotificationsRead() async {
    final role = await activeRole;
    return _database.runInTransaction((txn) async {
      final rows = await txn.query(
        DatabaseTables.notifications,
        columns: const ['id'],
        where: 'read_at IS NULL AND role = ?',
        whereArgs: [role],
      );
      final now = DateTime.now().toUtc().toIso8601String();
      for (final row in rows) {
        final id = row['id']! as String;
        await txn.update(
          DatabaseTables.notifications,
          {'read_at': now, 'sync_state': 'pending'},
          where: 'id = ?',
          whereArgs: [id],
        );
        await OutboxQueue.enqueue(
          txn,
          method: 'POST',
          path: '/notifications/$id/read',
          entity: DatabaseTables.notifications,
          entityId: id,
          kind: 'read',
          createdAt: now,
        );
      }
      return rows.length;
    });
  }

  Future<List<StockModel>> getStock({String? centerId, String? stage}) async {
    final resolvedCenter = centerId ?? await activeCenterId;
    if (resolvedCenter == null) return const [];
    final conditions = <String>['s.center_id = ?'];
    final args = <Object?>[resolvedCenter];
    if (stage != null && stage.isNotEmpty) {
      conditions.add('s.stage = ?');
      args.add(stage);
    }
    final rows = await _database.rawQuery('''
      SELECT s.*, i.name, i.unit_code, i.image_url, c.name AS center_name,
             (SELECT MAX(cn.local_name) FROM ${DatabaseTables.centerItems} cn
               WHERE cn.center_id = s.center_id AND cn.item_id = s.item_id) AS local_name
      FROM ${DatabaseTables.stock} s
      JOIN ${DatabaseTables.items} i ON i.id = s.item_id
      JOIN ${DatabaseTables.centers} c ON c.id = s.center_id
      WHERE ${conditions.join(' AND ')}
      ORDER BY s.stage, i.name COLLATE NOCASE
    ''', args);
    return rows.map(StockModel.fromMap).toList(growable: false);
  }

  /// RM stock currently free for a transfer. The server stock snapshot is
  /// combined with submitted collections that are still pending in outbox,
  /// then quantities promised to other open transfers are subtracted.
  Future<List<StockModel>> getTransferStockInHand({String? centerId}) async {
    final resolvedCenter = centerId ?? await activeCenterId;
    if (resolvedCenter == null) return const [];
    final rows = await _database.rawQuery(
      '''
      SELECT MIN(s.id) AS id, s.center_id, s.item_id, s.stage,
             i.name, i.unit_code, (SELECT MAX(cn.local_name) FROM ${DatabaseTables.centerItems} cn
               WHERE cn.center_id = s.center_id AND cn.item_id = s.item_id) AS local_name,
             SUM(s.qty) + COALESCE((
               SELECT SUM(ci.verified_qty)
               FROM ${DatabaseTables.collectionItems} ci
               JOIN ${DatabaseTables.collections} col
                 ON col.id = ci.collection_id
               WHERE col.center_id = s.center_id
                 AND ci.item_id = s.item_id
                 AND col.sync_state = 'pending'
                 AND col.status = 'SUBMITTED'
             ), 0) - COALESCE((
               SELECT SUM(ti.qty)
               FROM ${DatabaseTables.transferItems} ti
               JOIN ${DatabaseTables.transfers} t ON t.id = ti.transfer_id
               WHERE t.center_id = s.center_id
                 AND ti.item_id = s.item_id
                 AND UPPER(t.status) IN ('PENDING', 'REQUESTED', 'APPROVED')
             ), 0) AS qty
      FROM ${DatabaseTables.stock} s
      JOIN ${DatabaseTables.items} i ON i.id = s.item_id
      WHERE s.center_id = ? AND s.stage = 'RM'
      GROUP BY s.center_id, s.item_id, s.stage, i.name, i.unit_code
      ORDER BY qty DESC
      ''',
      [resolvedCenter],
    );
    return rows
        .map((row) {
          final normalized = Map<String, Object?>.from(row);
          final quantity = (normalized['qty'] as num?)?.toDouble() ?? 0;
          normalized['qty'] = quantity < 0 ? 0.0 : quantity;
          return StockModel.fromMap(normalized);
        })
        .toList(growable: false);
  }

  /// For each line of a transfer: the stock in hand at its centre and what
  /// is free to send, leaving this transfer itself out of what other open
  /// transfers already claim (the docs' detail query). Keyed by item id.
  Future<Map<String, ({double inHand, double free})>> getTransferLineStock(
    String transferId,
  ) async {
    final rows = await _database.rawQuery(
      '''
      SELECT ti.item_id,
        COALESCE((
          SELECT SUM(s.qty) FROM ${DatabaseTables.stock} s
          WHERE s.center_id = t.center_id AND s.item_id = ti.item_id
            AND s.stage = 'RM'
        ), 0) + COALESCE((
          SELECT SUM(ci.verified_qty)
          FROM ${DatabaseTables.collectionItems} ci
          JOIN ${DatabaseTables.collections} col ON col.id = ci.collection_id
          WHERE col.center_id = t.center_id AND ci.item_id = ti.item_id
            AND col.sync_state = 'pending' AND col.status = 'SUBMITTED'
        ), 0) AS qty_now,
        COALESCE((
          SELECT SUM(o.qty)
          FROM ${DatabaseTables.transferItems} o
          JOIN ${DatabaseTables.transfers} ot ON ot.id = o.transfer_id
          WHERE ot.center_id = t.center_id AND o.item_id = ti.item_id
            AND UPPER(ot.status) IN ('PENDING', 'REQUESTED', 'APPROVED')
            AND ot.id <> t.id
        ), 0) AS promised
      FROM ${DatabaseTables.transferItems} ti
      JOIN ${DatabaseTables.transfers} t ON t.id = ti.transfer_id
      WHERE ti.transfer_id = ?
      ''',
      [transferId],
    );
    return {
      for (final row in rows)
        row['item_id']! as String: () {
          final inHand = (row['qty_now'] as num?)?.toDouble() ?? 0;
          final promised = (row['promised'] as num?)?.toDouble() ?? 0;
          final free = inHand - promised;
          return (
            inHand: inHand < 0 ? 0.0 : inHand,
            free: free < 0 ? 0.0 : free,
          );
        }(),
    };
  }

  Future<double> _transferFreeQuantity(
    DatabaseExecutor executor, {
    required String centerId,
    required String itemId,
  }) async {
    final rows = await executor.rawQuery(
      '''
      SELECT MAX(
        COALESCE((
          SELECT SUM(s.qty)
          FROM ${DatabaseTables.stock} s
          WHERE s.center_id = ? AND s.item_id = ? AND s.stage = 'RM'
        ), 0) + COALESCE((
          SELECT SUM(ci.verified_qty)
          FROM ${DatabaseTables.collectionItems} ci
          JOIN ${DatabaseTables.collections} col ON col.id = ci.collection_id
          WHERE col.center_id = ?
            AND ci.item_id = ?
            AND col.sync_state = 'pending'
            AND col.status = 'SUBMITTED'
        ), 0) - COALESCE((
          SELECT SUM(ti.qty)
          FROM ${DatabaseTables.transferItems} ti
          JOIN ${DatabaseTables.transfers} t ON t.id = ti.transfer_id
          WHERE t.center_id = ?
            AND ti.item_id = ?
            AND UPPER(t.status) IN ('PENDING', 'REQUESTED', 'APPROVED')
        ), 0),
        0
      ) AS qty_free
      ''',
      [centerId, itemId, centerId, itemId, centerId, itemId],
    );
    return (rows.single['qty_free'] as num?)?.toDouble() ?? 0;
  }

  Future<List<AgentStatusModel>> getAgentStatus({String? centerId}) async {
    final todayStart = _startOfIstDayUtc();
    final rows = await _database.rawQuery(
      '''
      SELECT cp.user_id, cp.name, cp.phone, c.name AS center_name,
        COUNT(col.id) AS collections_today,
        MAX(col.collected_at) AS last_collection_at,
        SUM(CASE WHEN col.status = 'SUBMITTED' THEN 1 ELSE 0 END) AS waiting_review
      FROM ${DatabaseTables.centerPeople} cp
      JOIN ${DatabaseTables.centers} c ON c.id = cp.center_id
      LEFT JOIN ${DatabaseTables.collections} col
        ON col.agent_id = cp.user_id AND col.center_id = cp.center_id
        -- Rejected ones are left out (30 Dec 2026).
        AND col.status NOT IN ('DRAFT', 'REJECTED') AND col.collected_at >= ?
      WHERE cp.is_agent = 1
        AND (? IS NULL OR cp.center_id = ?)
      GROUP BY cp.user_id, cp.center_id
      ORDER BY c.name COLLATE NOCASE, cp.name COLLATE NOCASE
    ''',
      [todayStart, centerId, centerId],
    );
    return rows.map(AgentStatusModel.fromMap).toList(growable: false);
  }

  Future<SyncStatusModel> getSyncStatus() async {
    final rows = await _database.rawQuery('''
      SELECT
        (SELECT value FROM ${DatabaseTables.syncMeta}
          WHERE key = 'last_bootstrap_at') AS last_bootstrap_at,
        (SELECT COUNT(*) FROM ${DatabaseTables.outbox}
          WHERE status = 'queued') AS queued_count,
        (SELECT COUNT(*) FROM ${DatabaseTables.outbox}
          WHERE status = 'sending') AS sending_count,
        (SELECT COUNT(*) FROM ${DatabaseTables.outbox}
          WHERE status = 'failed') AS failed_count,
        (SELECT COUNT(*) FROM ${DatabaseTables.photos}
          WHERE status IN ('local', 'uploading', 'failed')) AS waiting_photo_count
    ''');
    return SyncStatusModel.fromMap(rows.single);
  }

  Future<List<FailedOutboxItemModel>> getFailedOutboxItems() async =>
      (await _database.query(
        DatabaseTables.outbox,
        columns: const [
          'seq',
          'method',
          'path',
          'entity',
          'entity_id',
          'kind',
          'attempts',
          'last_error',
        ],
        where: "status = 'failed'",
        orderBy: 'seq',
      )).map(FailedOutboxItemModel.fromMap).toList(growable: false);

  Future<void> retryFailedOutboxItem(int seq) => _database.update(
    DatabaseTables.outbox,
    {'status': 'queued', 'next_attempt_at': null},
    where: "seq = ? AND status = 'failed'",
    whereArgs: [seq],
  );

  static Future<void> _upsertById(
    Transaction txn,
    String table,
    Map<String, Object?> values,
  ) async {
    final id = values['id'];
    if (id == null) throw ArgumentError('$table upsert requires an id.');

    final updates = <String, Object?>{...values}..remove('id');
    final changed = await txn.update(
      table,
      updates,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (changed == 0) {
      await txn.insert(table, values);
    }
  }

  static List<String> _decodeStringList(Object? value) {
    if (value is List) {
      return value.map((item) => item.toString()).toList(growable: false);
    }
    if (value is! String || value.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(value);
      if (decoded is! List) return const [];
      return decoded.map((item) => item.toString()).toList(growable: false);
    } on FormatException {
      return const [];
    }
  }

  static String _startOfIstDayUtc({int daysAgo = 0}) {
    final istNow = DateTime.now().toUtc().add(
      const Duration(hours: 5, minutes: 30),
    );
    final istStart = DateTime.utc(
      istNow.year,
      istNow.month,
      istNow.day,
    ).subtract(Duration(days: daysAgo));
    return istStart
        .subtract(const Duration(hours: 5, minutes: 30))
        .toIso8601String();
  }

  static String _dateKey(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';
}
