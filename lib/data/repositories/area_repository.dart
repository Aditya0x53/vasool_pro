import 'package:sqflite/sqflite.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/database/app_database.dart';
import 'package:vasool_pro/core/services/sync_service.dart';
import 'package:vasool_pro/core/utils/hash_utils.dart';
import 'package:vasool_pro/data/models/area_model.dart';

class AreaRepositoryException implements Exception {
  const AreaRepositoryException(this.message);
  final String message;

  @override
  String toString() => message;
}

class AreaRepository {
  AreaRepository({required SyncService syncService}) : _syncService = syncService;

  final SyncService _syncService;

  Future<Database> get _db => AppDatabase.instance.database;

  Future<List<AreaModel>> getAll() async {
    final db = await _db;
    final rows = await db.query('areas', orderBy: 'name ASC');
    return rows.map(AreaModel.fromMap).toList();
  }

  Future<AreaModel?> getById(String id) async {
    final db = await _db;
    final rows = await db.query(
      'areas',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AreaModel.fromMap(rows.first);
  }

  Future<List<AreaModel>> search(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return getAll();

    final db = await _db;
    final pattern = '%$trimmed%';
    final rows = await db.query(
      'areas',
      where: 'name LIKE ? OR description LIKE ?',
      whereArgs: [pattern, pattern],
      orderBy: 'name ASC',
    );
    return rows.map(AreaModel.fromMap).toList();
  }

  Future<AreaModel> create({
    required String name,
    String? description,
  }) async {
    if (name.trim().isEmpty) {
      throw const AreaRepositoryException('Area name is required');
    }

    final now = DateTime.now();
    final area = AreaModel(
      id: IdGenerator.uuid(),
      name: name.trim(),
      description: description?.trim(),
      createdAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
    );

    final db = await _db;
    await db.insert('areas', area.toMap());
    await _enqueueWrite(db, area, 'insert');
    return area;
  }

  Future<AreaModel> update(AreaModel area) async {
    if (area.name.trim().isEmpty) {
      throw const AreaRepositoryException('Area name is required');
    }

    final updated = area.copyWith(
      updatedAt: DateTime.now(),
      syncStatus: SyncStatus.pending,
    );

    final db = await _db;
    final count = await db.update(
      'areas',
      updated.toMap(),
      where: 'id = ?',
      whereArgs: [updated.id],
    );
    if (count == 0) {
      throw AreaRepositoryException('Area not found: ${updated.id}');
    }

    await _enqueueWrite(db, updated, 'update');
    return updated;
  }

  Future<void> delete(String id) async {
    final db = await _db;
    final customers = await db.query(
      'customers',
      where: 'area_id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (customers.isNotEmpty) {
      throw const AreaRepositoryException(
        'Cannot delete area with assigned customers',
      );
    }

    final area = await getById(id);
    if (area == null) {
      throw AreaRepositoryException('Area not found: $id');
    }

    final count = await db.delete(
      'areas',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (count == 0) {
      throw AreaRepositoryException('Area not found: $id');
    }

    await _syncService.enqueue(
      tableName: 'areas',
      recordId: id,
      operation: 'delete',
      payload: area.toMap(),
    );
  }

  Future<void> _enqueueWrite(
    Database db,
    AreaModel area,
    String operation,
  ) async {
    await _syncService.markPending(db, 'areas', area.id);
    await _syncService.enqueue(
      tableName: 'areas',
      recordId: area.id,
      operation: operation,
      payload: area.toMap(),
    );
  }
}
