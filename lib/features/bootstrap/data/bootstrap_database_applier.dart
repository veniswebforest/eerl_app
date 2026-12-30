import 'dart:convert';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/database_tables.dart';
import 'package:eerl_app/core/local_database/outbound/outbound_tables.dart';
import 'package:eerl_app/core/local_database/outbound/route_sync_trail.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_log.dart';
import 'package:eerl_app/features/dashboard/model/bottom_nav_item_model.dart';
import 'package:eerl_app/features/outbound/data/outbound_sync_applier.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

class BootstrapDatabaseApplier {
  BootstrapDatabaseApplier({AppDatabase? database})
    : _database = database ?? AppDatabase.instance;

  final AppDatabase _database;

  static const _referenceWithoutSyncState = <String>{
    DatabaseTables.centers,
    DatabaseTables.items,
    DatabaseTables.centerChannels,
    DatabaseTables.expenseCategories,
    DatabaseTables.expenseSubcategories,
    DatabaseTables.centerPeople,
    DatabaseTables.destinations,
    DatabaseTables.transferVehicles,
    DatabaseTables.zones,
    DatabaseTables.centerPrices,
  };

  static const _referenceWithSyncState = <String>{
    DatabaseTables.centerItems,
    DatabaseTables.vehicles,
    DatabaseTables.mrfPeople,
    DatabaseTables.ragpickers,
  };

  static const _recordWithSyncState = <String>{
    DatabaseTables.collections,
    DatabaseTables.expenses,
    DatabaseTables.cashRequests,
    DatabaseTables.categoryRequests,
    DatabaseTables.priceRequests,
    DatabaseTables.transfers,
    DatabaseTables.tasks,
    DatabaseTables.requests,
    DatabaseTables.walletEntries,
    DatabaseTables.notifications,
  };

  static const _recordWithoutSyncState = <String, String>{
    DatabaseTables.dayCloses: 'id',
    DatabaseTables.centerBalances: 'center_id',
    DatabaseTables.stock: 'id',
  };

  /// Only these API table names are handled by this applier. Keeping this
  /// allow-list also makes the post-commit count query safe for table names.
  static const _bootstrapTableNames = <String>{
    ..._referenceWithoutSyncState,
    ..._referenceWithSyncState,
    ..._recordWithSyncState,
    DatabaseTables.dayCloses,
    DatabaseTables.centerBalances,
    DatabaseTables.stock,
    DatabaseTables.collectionItems,
    DatabaseTables.transferItems,
  };

  static const _recordColumns = <String, Set<String>>{
    DatabaseTables.collections: {
      'id',
      'center_id',
      'agent_id',
      'agent_name',
      'channel',
      'status',
      'slip_number',
      'reference_number',
      'collected_at',
      'vehicle_id',
      'mrf_person_id',
      'ragpicker_id',
      'given_by_name',
      'handed_over_by',
      'paid_by',
      'paid_at',
      'print_count',
      'takes_payment',
      'total_amount',
      'handover_photo_urls',
      'rejection_reason',
      'rejection_remarks',
      'verified_by_name',
      'verified_at',
      'weight_gap',
      'photo_away',
      'updated_at',
      'sync_state',
    },
    DatabaseTables.expenses: {
      'id',
      'center_id',
      'user_id',
      'user_name',
      'category_id',
      'subcategory_id',
      'amount',
      'note',
      'status',
      'number',
      'receipt_photo_urls',
      'decided_by_name',
      'decision_reason',
      'decision_remarks',
      'created_at',
      'updated_at',
      'sync_state',
    },
    DatabaseTables.cashRequests: {
      'id',
      'number',
      'center_id',
      'requested_by',
      'requested_by_name',
      'amount',
      'reason',
      'description',
      'status',
      'decided_by_name',
      'decision_note',
      'decision_remarks',
      'created_at',
      'updated_at',
      'sync_state',
    },
    DatabaseTables.categoryRequests: {
      'id',
      'number',
      'center_id',
      'requested_by',
      'requested_by_name',
      'name',
      'reason',
      'status',
      'decided_by_name',
      'decided_at',
      'decision_reason',
      'created_at',
      'sync_state',
    },
    DatabaseTables.priceRequests: {
      'id',
      'center_id',
      'item_id',
      'current_rate',
      'current_from_name',
      'current_from_level',
      'requested_rate',
      'reason',
      'status',
      'raised_by_id',
      'raised_by_name',
      'raised_at',
      'decided_by_name',
      'decided_at',
      'rejection_reason',
      'updated_at',
      'sync_state',
    },
    DatabaseTables.transfers: {
      'id',
      'center_id',
      'type',
      'status',
      'number',
      'destination_id',
      'destination_name',
      'truck_expected_at',
      'transfer_vehicle_id',
      'planned_vehicle_number',
      'planned_vehicle_ownership',
      'transporter_name',
      'transfer_fee',
      'fixed_qty',
      'estimated_expense',
      'note',
      'dispatch_note',
      'vehicle_plate',
      'driver_name',
      'dispatched_weight',
      'bale_count',
      'vehicle_photo_urls',
      'weighbridge_photo_urls',
      'vehicle_differs',
      'between_llps',
      'requested_by',
      'requested_by_name',
      'requested_at',
      'decided_by_name',
      'approved_at',
      'rejection_reason',
      'rejection_remarks',
      'handed_over_at',
      'updated_at',
      'sync_state',
    },
    DatabaseTables.tasks: {
      'id',
      'number',
      'center_id',
      'assigned_to',
      'assigned_to_name',
      'assigned_by',
      'assigned_by_name',
      'title',
      'note',
      'description',
      'priority',
      'status',
      'due_at',
      'completed_at',
      'photo_urls',
      'reference_photo_urls',
      'created_at',
      'sync_state',
    },
    DatabaseTables.requests: {
      'id',
      'number',
      'center_id',
      'created_by',
      'created_by_name',
      'body',
      'priority',
      'status',
      'follow_up_at',
      'answer',
      'answered_at',
      'photo_urls',
      'answer_photo_urls',
      'created_at',
      'sync_state',
    },
    DatabaseTables.walletEntries: {
      'id',
      'center_id',
      'kind',
      'amount',
      'note',
      'collection_id',
      'expense_id',
      'confirmed_at',
      'created_at',
      'counts_on',
      'sync_state',
    },
    DatabaseTables.notifications: {
      'id',
      'type',
      'title',
      'body',
      'deep_link',
      'role',
      'center_id',
      'created_at',
      'read_at',
      'sync_state',
    },
  };

  /// Diagnostic only: what this page did to `pickup_routes`.
  Future<void> _recordRouteTrail(
    Transaction txn,
    BootstrapData data,
    int before,
  ) async {
    final change = data.tables[OutboundTables.pickupRoutes];
    final after = await RouteSyncTrail.count(txn);
    if (change == null && before == after) return;
    await RouteSyncTrail.add(txn, {
      'event': 'bootstrap',
      'full': data.full,
      'inResponse': change != null,
      'replace': change?.replace.length,
      'upserts': change?.upserts.length,
      'deletes': change?.deletes.length,
      if (change?.deletes.isNotEmpty ?? false)
        'deletedIds': change!.deletes.take(20).toList(),
      'before': before,
      'after': after,
    });
  }

  Future<void> apply(BootstrapData data) async {
    _log('BEGIN page transaction for cursor=${data.cursor}');
    try {
      await _database.runInTransaction((txn) async {
        // Validate the row shape before changing any local table. Foreign-key
        // enforcement is intentionally disabled at the connection level.
        final tables = await _withKnownColumns(txn, data.tables);
        await _validateIncomingRows(txn, tables);
        final routesBefore = await RouteSyncTrail.count(txn);
        await _applyMe(txn, data.me);
        final me = data.me;
        if (me != null) await OutboundSyncApplier.applyMe(txn, me);
        await _applyReferenceTables(txn, tables);
        await _applyRecordUpserts(txn, tables);
        await _applyChildSets(txn, tables);
        await _applyNormalDeletes(txn, tables);
        await _applyParentDeletes(txn, tables);
        // Outbound lines go into the same steps, in the same transaction.
        await OutboundSyncApplier.applyTables(txn, data.tables);
        await _recordRouteTrail(txn, data, routesBefore);
        await _savePageMeta(txn, data);
        // Missing relations are diagnostic only: report exact details without
        // blocking a server-owned Bootstrap page from being committed.
        await _logForeignKeyViolations(txn);
      });
    } catch (error) {
      _log('Page transaction rolled back: $error');
      rethrow;
    }

    _log('Page transaction committed; cursor=${data.cursor}');
    if (kDebugMode) {
      await _logCommittedPage(data);
    }
  }

  /// The page without the keys this build has no column for (30 Dec 2026).
  /// One new key used to stop the whole download: nothing was stored and the
  /// cursor did not move. It is skipped and logged instead.
  Future<Map<String, BootstrapTableChange>> _withKnownColumns(
    Transaction txn,
    Map<String, BootstrapTableChange> tables,
  ) async {
    final result = <String, BootstrapTableChange>{...tables};
    for (final table in _bootstrapTableNames) {
      final change = tables[table];
      if (change == null) continue;
      if (change.replace.isEmpty && change.upserts.isEmpty) continue;
      final schema = await txn.rawQuery('PRAGMA table_info("$table")');
      final known = {for (final column in schema) column['name'].toString()};
      final record = _recordColumns[table];
      final skipped = <String>{};
      List<Map<String, Object?>> clean(List<Map<String, Object?>> rows) => [
        for (final row in rows)
          Map.of(row)..removeWhere((column, _) {
            // `known`: the table's columns; `record`: those an upsert writes.
            final keep =
                known.contains(column) &&
                (record == null || record.contains(column));
            if (!keep) skipped.add(column);
            return !keep;
          }),
      ];
      final replace = clean(change.replace);
      final upserts = clean(change.upserts);
      if (skipped.isEmpty) continue;
      BootstrapLog.warning(
        'UNKNOWN_COLUMN skipped: table=$table | columns=${skipped.join(',')}',
      );
      result[table] = BootstrapTableChange(
        hasReplace: change.hasReplace,
        hasUpserts: change.hasUpserts,
        hasDeletes: change.hasDeletes,
        replace: replace,
        upserts: upserts,
        deletes: change.deletes,
      );
    }
    return result;
  }

  Future<void> _validateIncomingRows(
    Transaction txn,
    Map<String, BootstrapTableChange> tables,
  ) async {
    for (final table in _bootstrapTableNames) {
      final change = tables[table];
      if (change == null) continue;
      final usesReplace =
          _referenceWithoutSyncState.contains(table) ||
          _referenceWithSyncState.contains(table);
      final rows = usesReplace ? change.replace : change.upserts;
      if (rows.isEmpty) continue;

      final schema = await txn.rawQuery('PRAGMA table_info("$table")');
      final columns = <String, Map<String, Object?>>{
        for (final column in schema) column['name'].toString(): column,
      };
      for (final serverRow in rows) {
        final row = _normalizedRowForValidation(table, serverRow);
        final rowKey = _rowKeyDescription(row, fallback: '<key unavailable>');
        for (final column in row.keys) {
          if (!columns.containsKey(column)) {
            _throwDataError(
              table: table,
              rowKey: rowKey,
              column: column,
              problem: 'UNKNOWN_COLUMN',
              value: row[column],
            );
          }
        }
        for (final entry in columns.entries) {
          final definition = entry.value;
          final isRequired =
              (definition['notnull'] as num?)?.toInt() == 1 ||
              ((definition['pk'] as num?)?.toInt() ?? 0) != 0;
          if (!isRequired) continue;
          final isPresent = row.containsKey(entry.key);
          if (isPresent && row[entry.key] == null) {
            _throwDataError(
              table: table,
              rowKey: rowKey,
              column: entry.key,
              problem: 'REQUIRED_VALUE_IS_NULL',
            );
          }
          if (!isPresent && definition['dflt_value'] == null) {
            _throwDataError(
              table: table,
              rowKey: rowKey,
              column: entry.key,
              problem: 'REQUIRED_COLUMN_MISSING',
            );
          }
        }
      }
    }
  }

  Map<String, Object?> _normalizedRowForValidation(
    String table,
    Map<String, Object?> serverRow,
  ) {
    final row = <String, Object?>{...serverRow};
    if (_referenceWithSyncState.contains(table) ||
        _recordWithSyncState.contains(table)) {
      row['sync_state'] = 'synced';
    }
    if (table == DatabaseTables.vehicles) {
      row.remove('capacity_kg');
      row.remove('type_id');
      row.remove('type_name');
    }
    if (table == DatabaseTables.transfers) row.remove('photo_urls');
    return row;
  }

  Never _throwDataError({
    required String table,
    required String rowKey,
    required String column,
    required String problem,
    Object? value,
  }) {
    final description =
        'table=$table | row=$rowKey | column=$column | '
        'value=${_logValue(value)} | problem=$problem';
    BootstrapLog.database('DATA_ERROR $description');
    throw BootstrapDataException(description);
  }

  Future<void> _logForeignKeyViolations(Transaction txn) async {
    // Outbound links a phone cannot always follow (a driver's phone holds no
    // routes, vans or pickup points; people live on the server) are normal,
    // not sync errors (outbound SQLite doc, "Links a phone cannot always
    // follow"), so only fixed-point tables are reported.
    final violations = (await txn.rawQuery('PRAGMA foreign_key_check'))
        .where(
          (row) => !OutboundTables.values.contains(row['table']?.toString()),
        )
        .toList(growable: false);
    if (violations.isEmpty) return;

    final descriptions = <String>[];
    for (final violation in violations.take(20)) {
      final table = violation['table']?.toString() ?? '<unknown-table>';
      final parent = violation['parent']?.toString() ?? '<unknown-parent>';
      final rowId = violation['rowid'];
      final foreignKeyId = (violation['fkid'] as num?)?.toInt();
      final foreignKeys = await txn.rawQuery(
        'PRAGMA foreign_key_list("$table")',
      );
      final matchingKeys = foreignKeys
          .where((row) {
            return (row['id'] as num?)?.toInt() == foreignKeyId;
          })
          .toList(growable: false);

      Map<String, Object?>? badRow;
      if (rowId != null) {
        final rows = await txn.rawQuery(
          'SELECT * FROM "$table" WHERE rowid = ? LIMIT 1',
          [rowId],
        );
        if (rows.isNotEmpty) badRow = rows.single;
      }

      final rowKey = _rowKeyDescription(badRow, fallback: 'rowid=$rowId');
      final relationships = matchingKeys.isEmpty
          ? 'foreign_key_id=$foreignKeyId -> table=$parent'
          : matchingKeys
                .map((key) {
                  final column = key['from']?.toString() ?? '<unknown-column>';
                  final parentColumn =
                      key['to']?.toString() ?? '<unknown-column>';
                  final value = _logValue(badRow?[column]);
                  return 'column=$column value=$value -> $parent.$parentColumn';
                })
                .join(', ');
      final description =
          'table=$table | row=$rowKey | problem=FOREIGN_KEY_REFERENCE_MISSING | '
          '$relationships';
      descriptions.add(description);
      BootstrapLog.database('DATA_WARNING $description');
    }

    final hiddenCount = violations.length - descriptions.length;
    final summary = StringBuffer(
      'Bootstrap page has ${violations.length} foreign-key violation(s): '
      '${descriptions.join(' ; ')}',
    );
    if (hiddenCount > 0) {
      summary.write(' ; and $hiddenCount more violation(s)');
    }
    BootstrapLog.warning('$summary; page will still be committed');
  }

  static String _rowKeyDescription(
    Map<String, Object?>? row, {
    required String fallback,
  }) {
    if (row == null) return fallback;
    const preferredKeys = <String>[
      'id',
      'user_id',
      'collection_id',
      'transfer_id',
      'center_id',
      'key',
    ];
    final values = <String>[];
    for (final key in preferredKeys) {
      final value = row[key];
      if (value == null) continue;
      values.add('$key=${_logValue(value)}');
      if (key == 'id') break;
    }
    return values.isEmpty ? fallback : values.join(',');
  }

  static String _logValue(Object? value) {
    if (value == null) return '<null>';
    final text = value.toString().replaceAll(RegExp(r'[\r\n]+'), ' ');
    return text.length <= 120 ? text : '${text.substring(0, 117)}...';
  }

  /// Re-reads committed data from SQLite so this log confirms persisted data,
  /// rather than only reporting how many rows arrived in the API response.
  Future<void> _logCommittedPage(BootstrapData data) async {
    try {
      if (data.me != null) {
        final storedRoles = await _rowCount(DatabaseTables.myRoles);
        final storedCenters = await _rowCount(DatabaseTables.myCenters);
        BootstrapLog.databaseCommit(
          'STORED section=me '
          'api_roles=${data.me!.roles.length} sqlite_roles=$storedRoles '
          'api_centers=${data.me!.centers.length} '
          'sqlite_centers=$storedCenters',
        );
      }

      var verifiedTableCount = 0;
      for (final entry in data.tables.entries) {
        final table = entry.key;
        if (!_bootstrapTableNames.contains(table)) {
          BootstrapLog.warning(
            'SQLite commit verification skipped for unsupported API '
            'table=$table',
          );
          continue;
        }

        final change = entry.value;
        final storedRows = await _rowCount(table);
        BootstrapLog.databaseCommit(
          'STORED table=$table '
          'replace_received=${change.replace.length} '
          'upserts_received=${change.upserts.length} '
          'deletes_received=${change.deletes.length} '
          'sqlite_total=$storedRows',
        );
        verifiedTableCount++;
      }

      final storedCursor = await _database.getSyncMeta('cursor');
      if (storedCursor == data.cursor) {
        BootstrapLog.databaseCommit(
          'PAGE_STORED cursor=${data.cursor} cursor_verified=true '
          'tables_verified=$verifiedTableCount',
        );
      } else {
        BootstrapLog.error(
          'SQLITE COMMIT VERIFY_FAILED expected_cursor=${data.cursor} '
          'stored_cursor=${storedCursor ?? 'null'}',
        );
      }
    } catch (error) {
      // The page is already committed. A diagnostic query failure must not
      // make the successful sync retry or claim the transaction rolled back.
      BootstrapLog.error('SQLITE COMMIT LOG_FAILED error=$error');
    }
  }

  Future<int> _rowCount(String table) async {
    final rows = await _database.rawQuery('SELECT COUNT(*) FROM "$table"');
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  Future<void> _applyMe(Transaction txn, BootstrapMe? me) async {
    if (me == null) {
      _log('ME skipped: section not present');
      return;
    }

    _log('ME apply: roles=${me.roles.length}, centers=${me.centers.length}');

    await txn.delete(DatabaseTables.myRoles);
    await txn.delete(DatabaseTables.myAssignments);
    final roleKeys = <String>[];
    for (final role in me.roles) {
      final key = role.key;
      final name = role.name;
      if (key == null || key.isEmpty || name == null || name.isEmpty) continue;
      roleKeys.add(key);
      await txn.insert(DatabaseTables.myRoles, <String, Object?>{
        'role_key': key,
        'role_name': name,
        'modules': jsonEncode(role.modules ?? const <Object?>[]),
      });
    }

    final existingActiveRole = await _getMeta(txn, 'active_role');
    final availableRoles = roleKeys.map(DashboardUserRoleX.fromKey).toSet();
    if (roleKeys.length == 1) {
      await _setMeta(txn, 'active_role', roleKeys.single);
    } else if (existingActiveRole != null) {
      final existingRole = DashboardUserRoleX.fromKey(existingActiveRole);
      if (!availableRoles.contains(existingRole)) {
        await _setMeta(txn, 'active_role', null);
      }
    }

    final incomingCenterIds = <String>[];
    String? primaryCenterId;
    for (final center in me.centers) {
      final centerId = center.id;
      if (centerId == null || centerId.isEmpty) continue;
      incomingCenterIds.add(centerId);
      if (center.isPrimary) primaryCenterId = centerId;
      await txn.rawInsert(
        '''
        INSERT INTO ${DatabaseTables.myCenters} (
          center_id, is_primary, agent_number, slip_date, slip_last_count
        ) VALUES (?, ?, ?, ?, ?)
        ON CONFLICT (center_id) DO UPDATE SET
          is_primary = excluded.is_primary,
          agent_number = excluded.agent_number,
          slip_last_count = CASE
            WHEN excluded.slip_date IS NULL
              THEN ${DatabaseTables.myCenters}.slip_last_count
            WHEN ${DatabaseTables.myCenters}.slip_date IS NULL
              THEN excluded.slip_last_count
            WHEN ${DatabaseTables.myCenters}.slip_date = excluded.slip_date
              THEN MAX(
                ${DatabaseTables.myCenters}.slip_last_count,
                excluded.slip_last_count
              )
            WHEN ${DatabaseTables.myCenters}.slip_date > excluded.slip_date
              THEN ${DatabaseTables.myCenters}.slip_last_count
            ELSE excluded.slip_last_count
          END,
          slip_date = CASE
            WHEN excluded.slip_date IS NULL
              THEN ${DatabaseTables.myCenters}.slip_date
            WHEN ${DatabaseTables.myCenters}.slip_date IS NULL
              THEN excluded.slip_date
            ELSE MAX(
              ${DatabaseTables.myCenters}.slip_date,
              excluded.slip_date
            )
          END
        ''',
        <Object?>[
          centerId,
          center.isPrimary ? 1 : 0,
          center.agentNumber,
          center.slipCounter?.date,
          center.slipCounter?.lastCount ?? 0,
        ],
      );
      for (final assignment in center.assignments) {
        final channel = assignment.channel?.trim().toUpperCase();
        if (channel == null || channel.isEmpty) continue;
        await txn.insert(DatabaseTables.myAssignments, <String, Object?>{
          'center_id': centerId,
          'channel': channel,
          'zone_ids': jsonEncode(assignment.zoneIds),
        });
      }
    }
    await _deleteMissingCenters(txn, incomingCenterIds);

    final activeCenterId = await _getMeta(txn, 'active_center_id');
    if (activeCenterId == null || !incomingCenterIds.contains(activeCenterId)) {
      await _setMeta(
        txn,
        'active_center_id',
        primaryCenterId ??
            (incomingCenterIds.isEmpty ? null : incomingCenterIds.first),
      );
    }

    await _setMeta(txn, 'user_id', me.user?.id);
    await _setMeta(txn, 'user_name', me.user?.name);
    await _setMeta(txn, 'user_phone', me.user?.phone);
    await _setMeta(txn, 'user_photo_url', me.user?.photoUrl);
    await _setMeta(txn, 'supervisor_name', me.supervisor?.name);
    await _setMeta(txn, 'supervisor_phone', me.supervisor?.phone);
    await _setMeta(txn, 'supervisor_photo_url', me.supervisor?.photoUrl);
    await _setMeta(txn, 'session_expires_at', me.session?.expiresAt);
  }

  Future<void> _deleteMissingCenters(
    Transaction txn,
    List<String> incomingIds,
  ) async {
    if (incomingIds.isEmpty) {
      await txn.delete(DatabaseTables.myCenters);
      return;
    }
    final placeholders = List.filled(incomingIds.length, '?').join(', ');
    await txn.delete(
      DatabaseTables.myCenters,
      where: 'center_id NOT IN ($placeholders)',
      whereArgs: incomingIds,
    );
  }

  Future<void> _applyReferenceTables(
    Transaction txn,
    Map<String, BootstrapTableChange> tables,
  ) async {
    for (final table in _referenceWithoutSyncState) {
      final change = tables[table];
      if (change == null || !change.hasReplace) continue;
      if (table == DatabaseTables.transferVehicles) {
        await _detachRetiredTransferVehicles(txn, change.replace);
      }
      await txn.delete(table);
      final batch = txn.batch();
      for (final row in change.replace) {
        batch.insert(table, row);
      }
      await batch.commit(noResult: true);
      _log('$table reference replace committed: ${change.replace.length} rows');
    }

    for (final table in _referenceWithSyncState) {
      final change = tables[table];
      if (change == null || !change.hasReplace) continue;
      await txn.delete(
        table,
        where: 'sync_state = ?',
        whereArgs: const ['synced'],
      );
      final batch = txn.batch();
      for (final row in change.replace) {
        final values = <String, Object?>{...row, 'sync_state': 'synced'};
        if (table == DatabaseTables.vehicles) {
          values.remove('capacity_kg');
          values.remove('type_id');
          values.remove('type_name');
        }
        batch.insert(
          table,
          values,
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
      await batch.commit(noResult: true);
      _log(
        '$table protected reference replace: ${change.replace.length} '
        'server rows; pending/failed rows preserved',
      );
    }
  }

  /// A transfer keeps the selected vehicle's number, ownership and
  /// transporter as snapshot columns. The bootstrap vehicle list, however,
  /// only contains vehicles that are currently selectable. Clear the optional
  /// relation before replacing that list so a historical or locally failed
  /// transfer cannot make the page fail its deferred foreign-key check.
  Future<void> _detachRetiredTransferVehicles(
    Transaction txn,
    List<Map<String, Object?>> incomingVehicles,
  ) async {
    final incomingIds = incomingVehicles
        .map((row) => row['id'])
        .whereType<String>()
        .where((id) => id.isNotEmpty)
        .toList(growable: false);
    final where = incomingIds.isEmpty
        ? 'transfer_vehicle_id IS NOT NULL'
        : 'transfer_vehicle_id IS NOT NULL AND transfer_vehicle_id NOT IN '
              '(${List.filled(incomingIds.length, '?').join(', ')})';
    final changed = await txn.update(
      DatabaseTables.transfers,
      const <String, Object?>{'transfer_vehicle_id': null},
      where: where,
      whereArgs: incomingIds,
    );
    if (changed > 0) {
      _log(
        'Detached $changed transfer(s) from retired transfer vehicles; '
        'planned vehicle snapshot preserved',
      );
    }
  }

  Future<void> _applyRecordUpserts(
    Transaction txn,
    Map<String, BootstrapTableChange> tables,
  ) async {
    const orderedSyncTables = <String>[
      DatabaseTables.collections,
      DatabaseTables.transfers,
      DatabaseTables.expenses,
      DatabaseTables.cashRequests,
      DatabaseTables.categoryRequests,
      DatabaseTables.priceRequests,
      DatabaseTables.tasks,
      DatabaseTables.requests,
      DatabaseTables.walletEntries,
      DatabaseTables.notifications,
    ];
    for (final table in orderedSyncTables) {
      final change = tables[table];
      if (change == null || !change.hasUpserts) continue;
      for (final row in change.upserts) {
        await _upsertSyncedRecord(txn, table, row);
      }
      _log('$table protected upserts applied: ${change.upserts.length} rows');
    }

    for (final entry in _recordWithoutSyncState.entries) {
      final change = tables[entry.key];
      if (change == null || !change.hasUpserts) continue;
      for (final row in change.upserts) {
        await txn.insert(
          entry.key,
          row,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      _log(
        '${entry.key} server upserts applied: ${change.upserts.length} rows',
      );
    }
  }

  Future<void> _upsertSyncedRecord(
    Transaction txn,
    String table,
    Map<String, Object?> serverRow,
  ) async {
    final values = <String, Object?>{...serverRow, 'sync_state': 'synced'};
    // Old Bootstrap pages can still contain this legacy transfer field. It is
    // deliberately ignored: dispatch now has two field-specific photo lists.
    if (table == DatabaseTables.transfers) values.remove('photo_urls');
    if (table == DatabaseTables.transfers) {
      final transferVehicleId = values['transfer_vehicle_id'];
      if (transferVehicleId is String && transferVehicleId.isNotEmpty) {
        final vehicle = await txn.query(
          DatabaseTables.transferVehicles,
          columns: const ['id'],
          where: 'id = ?',
          whereArgs: [transferVehicleId],
          limit: 1,
        );
        if (vehicle.isEmpty) {
          values['transfer_vehicle_id'] = null;
          BootstrapLog.warning(
            'Transfer ${values['id']} references unavailable transfer vehicle '
            '$transferVehicleId; snapshot fields were kept',
          );
        }
      }
    }
    final allowedColumns = _recordColumns[table]!;
    final unknownColumns = values.keys
        .where((column) => !allowedColumns.contains(column))
        .toList(growable: false);
    if (unknownColumns.isNotEmpty) {
      _throwDataError(
        table: table,
        rowKey: _rowKeyDescription(values, fallback: '<key unavailable>'),
        column: unknownColumns.join(','),
        problem: 'UNSUPPORTED_RECORD_COLUMN',
      );
    }
    if (!values.containsKey('id')) {
      _throwDataError(
        table: table,
        rowKey: '<key unavailable>',
        column: 'id',
        problem: 'REQUIRED_COLUMN_MISSING',
      );
    }

    final columns = values.keys.toList(growable: false);
    final quotedColumns = columns.map((column) => '"$column"').join(', ');
    final placeholders = List.filled(columns.length, '?').join(', ');
    final updates = columns
        .where((column) => column != 'id')
        .map(
          (column) =>
              table == DatabaseTables.collections && column == 'print_count'
              // Prints are only ever added: never lower the count.
              ? '"print_count" = MAX("$table".print_count, excluded.print_count)'
              : '"$column" = excluded."$column"',
        )
        .join(', ');
    await txn.rawInsert('''
      INSERT INTO "$table" ($quotedColumns)
      VALUES ($placeholders)
      ON CONFLICT (id) DO UPDATE SET $updates
      WHERE "$table".sync_state = 'synced'
      ''', columns.map((column) => values[column]).toList(growable: false));
  }

  Future<void> _applyChildSets(
    Transaction txn,
    Map<String, BootstrapTableChange> tables,
  ) async {
    await _replaceChildGroups(
      txn,
      change: tables[DatabaseTables.collectionItems],
      childTable: DatabaseTables.collectionItems,
      childParentColumn: 'collection_id',
      parentTable: DatabaseTables.collections,
    );
    await _replaceChildGroups(
      txn,
      change: tables[DatabaseTables.transferItems],
      childTable: DatabaseTables.transferItems,
      childParentColumn: 'transfer_id',
      parentTable: DatabaseTables.transfers,
    );
  }

  Future<void> _replaceChildGroups(
    Transaction txn, {
    required BootstrapTableChange? change,
    required String childTable,
    required String childParentColumn,
    required String parentTable,
  }) async {
    if (change == null || !change.hasUpserts) return;
    final groups = <String, List<Map<String, Object?>>>{};
    for (final row in change.upserts) {
      final parentId = row[childParentColumn];
      if (parentId is! String || parentId.isEmpty) continue;
      groups.putIfAbsent(parentId, () => []).add(row);
    }

    for (final entry in groups.entries) {
      if (!await _isSyncedParent(txn, parentTable, entry.key)) continue;
      await txn.delete(
        childTable,
        where: '$childParentColumn = ?',
        whereArgs: [entry.key],
      );
      final batch = txn.batch();
      for (final row in entry.value) {
        batch.insert(childTable, row);
      }
      await batch.commit(noResult: true);
      _log(
        '$childTable child set replaced for ${entry.key}: '
        '${entry.value.length} rows',
      );
    }
  }

  Future<void> _applyNormalDeletes(
    Transaction txn,
    Map<String, BootstrapTableChange> tables,
  ) async {
    for (final table in _recordWithSyncState) {
      if (table == DatabaseTables.collections ||
          table == DatabaseTables.transfers) {
        continue;
      }
      final deletes = tables[table]?.deletes ?? const <String>[];
      await _deleteSyncedIds(txn, table, 'id', deletes);
      if (deletes.isNotEmpty) {
        _log('$table protected deletes requested: ${deletes.length} ids');
      }
    }

    for (final entry in _recordWithoutSyncState.entries) {
      final deletes = tables[entry.key]?.deletes ?? const <String>[];
      await _deleteIds(txn, entry.key, entry.value, deletes);
      if (deletes.isNotEmpty) {
        _log('${entry.key} deletes applied: ${deletes.length} ids');
      }
    }

    await _deleteEligibleChildren(
      txn,
      change: tables[DatabaseTables.collectionItems],
      childTable: DatabaseTables.collectionItems,
      childParentColumn: 'collection_id',
      parentTable: DatabaseTables.collections,
    );
    await _deleteEligibleChildren(
      txn,
      change: tables[DatabaseTables.transferItems],
      childTable: DatabaseTables.transferItems,
      childParentColumn: 'transfer_id',
      parentTable: DatabaseTables.transfers,
    );
  }

  Future<void> _deleteEligibleChildren(
    Transaction txn, {
    required BootstrapTableChange? change,
    required String childTable,
    required String childParentColumn,
    required String parentTable,
  }) async {
    if (change == null || !change.hasDeletes) return;
    for (final id in change.deletes) {
      final rows = await txn.query(
        childTable,
        columns: ['id', childParentColumn],
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (rows.isEmpty) continue;
      final parentId = rows.single[childParentColumn];
      if (parentId is String &&
          await _isSyncedParent(txn, parentTable, parentId)) {
        await txn.delete(childTable, where: 'id = ?', whereArgs: [id]);
      }
    }
  }

  Future<void> _applyParentDeletes(
    Transaction txn,
    Map<String, BootstrapTableChange> tables,
  ) async {
    for (final id
        in tables[DatabaseTables.collections]?.deletes ?? const <String>[]) {
      await _deleteParentGraph(
        txn,
        parentTable: DatabaseTables.collections,
        parentId: id,
        childTable: DatabaseTables.collectionItems,
        childParentColumn: 'collection_id',
      );
    }
    for (final id
        in tables[DatabaseTables.transfers]?.deletes ?? const <String>[]) {
      await _deleteParentGraph(
        txn,
        parentTable: DatabaseTables.transfers,
        parentId: id,
        childTable: DatabaseTables.transferItems,
        childParentColumn: 'transfer_id',
      );
    }
  }

  Future<void> _deleteParentGraph(
    Transaction txn, {
    required String parentTable,
    required String parentId,
    required String childTable,
    required String childParentColumn,
  }) async {
    if (!await _isSyncedParent(txn, parentTable, parentId)) return;
    final childRows = await txn.query(
      childTable,
      columns: const ['id'],
      where: '$childParentColumn = ?',
      whereArgs: [parentId],
    );
    for (final row in childRows) {
      await txn.delete(
        DatabaseTables.photos,
        where: 'owner_table = ? AND owner_id = ? AND status = ?',
        whereArgs: [childTable, row['id'], 'uploaded'],
      );
    }
    await txn.delete(
      childTable,
      where: '$childParentColumn = ?',
      whereArgs: [parentId],
    );
    await txn.delete(
      DatabaseTables.photos,
      where: 'owner_table = ? AND owner_id = ? AND status = ?',
      whereArgs: [parentTable, parentId, 'uploaded'],
    );
    await txn.delete(parentTable, where: 'id = ?', whereArgs: [parentId]);
    _log('$parentTable synced parent graph deleted: $parentId');
  }

  Future<bool> _isSyncedParent(Transaction txn, String table, String id) async {
    final rows = await txn.query(
      table,
      columns: const ['sync_state'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isNotEmpty && rows.single['sync_state'] == 'synced';
  }

  Future<void> _deleteSyncedIds(
    Transaction txn,
    String table,
    String primaryKey,
    List<String> ids,
  ) async {
    for (final chunk in _chunks(ids)) {
      final placeholders = List.filled(chunk.length, '?').join(', ');
      await txn.delete(
        table,
        where: '$primaryKey IN ($placeholders) AND sync_state = ?',
        whereArgs: <Object?>[...chunk, 'synced'],
      );
    }
  }

  Future<void> _deleteIds(
    Transaction txn,
    String table,
    String primaryKey,
    List<String> ids,
  ) async {
    for (final chunk in _chunks(ids)) {
      final placeholders = List.filled(chunk.length, '?').join(', ');
      await txn.delete(
        table,
        where: '$primaryKey IN ($placeholders)',
        whereArgs: chunk,
      );
    }
  }

  Iterable<List<String>> _chunks(List<String> values) sync* {
    const size = 400;
    for (var index = 0; index < values.length; index += size) {
      final end = (index + size).clamp(0, values.length);
      yield values.sublist(index, end);
    }
  }

  Future<void> _savePageMeta(Transaction txn, BootstrapData data) async {
    await _setMeta(txn, 'cursor', data.cursor);
    if (data.me != null) {
      await _setMeta(txn, 'scope_key', data.me!.scopeKey);
    }
    await _setMeta(txn, 'last_bootstrap_at', data.serverTime);
    _log('META saved: cursor, scope_key, last_bootstrap_at');
  }

  Future<String?> _getMeta(Transaction txn, String key) async {
    final rows = await txn.query(
      DatabaseTables.syncMeta,
      columns: const ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.single['value'] as String?;
  }

  Future<void> _setMeta(Transaction txn, String key, String? value) async {
    await txn.rawInsert(
      'INSERT OR REPLACE INTO ${DatabaseTables.syncMeta} (key, value) '
      'VALUES (?, ?)',
      [key, value],
    );
  }

  static void _log(String message) {
    BootstrapLog.database(message);
  }
}

class BootstrapDataException implements Exception {
  const BootstrapDataException(this.message);

  final String message;

  @override
  String toString() => 'BootstrapDataException: $message';
}
