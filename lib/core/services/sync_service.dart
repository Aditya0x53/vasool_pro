import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:sqflite/sqflite.dart';
import 'package:vasool_pro/core/database/app_database.dart';

class SyncService {
  SyncService(this._connectivity);

  final Connectivity _connectivity;
  bool _isSyncing = false;

  Future<bool> get isOnline async {
    final result = await _connectivity.checkConnectivity();
    return result.any((r) => r != ConnectivityResult.none);
  }

  Future<void> enqueue({
    required String tableName,
    required String recordId,
    required String operation,
    required Map<String, dynamic> payload,
  }) async {
    final db = await AppDatabase.instance.database;
    await db.insert('sync_queue', {
      'table_name': tableName,
      'record_id': recordId,
      'operation': operation,
      'payload': jsonEncode(payload),
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<int> syncPending() async {
    if (_isSyncing) return 0;
    if (!await isOnline) return 0;

    _isSyncing = true;
    try {
      final db = await AppDatabase.instance.database;
      final queue = await db.query('sync_queue', orderBy: 'id ASC');

      for (final item in queue) {
        // Local sync mechanism - marks as synced when online
        final table = item['table_name'] as String;
        final updates = <String, dynamic>{'sync_status': 'synced'};
        if (table != 'audit_logs') {
          updates['updated_at'] = DateTime.now().toIso8601String();
        }
        await db.update(
          table,
          updates,
          where: 'id = ?',
          whereArgs: [item['record_id']],
        );
        await db.delete('sync_queue', where: 'id = ?', whereArgs: [item['id']]);
      }

      return queue.length;
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> markPending(Database db, String table, String id) async {
    await db.update(
      table,
      {
        'sync_status': 'pending',
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}