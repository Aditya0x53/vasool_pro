import 'package:sqflite/sqflite.dart';
import 'package:vasool_pro/core/database/app_database.dart';
import 'package:vasool_pro/core/services/sync_service.dart';
import 'package:vasool_pro/core/utils/hash_utils.dart';
import 'package:vasool_pro/data/models/collection_model.dart';

class AuditRepository {
  AuditRepository({required SyncService syncService}) : _syncService = syncService;

  final SyncService _syncService;

  Future<Database> get _db => AppDatabase.instance.database;

  Future<List<AuditLogModel>> getAll({int? limit}) async {
    final db = await _db;
    final rows = await db.query(
      'audit_logs',
      orderBy: 'created_at DESC',
      limit: limit,
    );
    return rows.map(AuditLogModel.fromMap).toList();
  }

  Future<List<AuditLogModel>> getByEntity({
    required String entityType,
    String? entityId,
    int? limit,
  }) async {
    final db = await _db;
    final rows = entityId == null
        ? await db.query(
            'audit_logs',
            where: 'entity_type = ?',
            whereArgs: [entityType],
            orderBy: 'created_at DESC',
            limit: limit,
          )
        : await db.query(
            'audit_logs',
            where: 'entity_type = ? AND entity_id = ?',
            whereArgs: [entityType, entityId],
            orderBy: 'created_at DESC',
            limit: limit,
          );
    return rows.map(AuditLogModel.fromMap).toList();
  }

  Future<List<AuditLogModel>> getByUser(String userId, {int? limit}) async {
    final db = await _db;
    final rows = await db.query(
      'audit_logs',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
      limit: limit,
    );
    return rows.map(AuditLogModel.fromMap).toList();
  }

  Future<AuditLogModel> log({
    required String action,
    required String entityType,
    String? entityId,
    String? userId,
    String? details,
  }) async {
    if (action.trim().isEmpty) {
      throw ArgumentError('Audit action cannot be empty');
    }
    if (entityType.trim().isEmpty) {
      throw ArgumentError('Entity type cannot be empty');
    }

    final log = AuditLogModel(
      id: IdGenerator.uuid(),
      action: action.trim(),
      entityType: entityType.trim(),
      entityId: entityId,
      userId: userId,
      details: details?.trim(),
      createdAt: DateTime.now(),
    );

    final db = await _db;
    await db.insert('audit_logs', log.toMap());
    await _syncService.enqueue(
      tableName: 'audit_logs',
      recordId: log.id,
      operation: 'insert',
      payload: log.toMap(),
    );

    return log;
  }

  Future<void> logLogin({
    required String userId,
    required String username,
    bool success = true,
  }) {
    return log(
      action: success ? 'login' : 'login_failed',
      entityType: 'user',
      entityId: userId,
      userId: userId,
      details: 'User: $username',
    );
  }

  Future<void> logLogout({required String userId}) {
    return log(
      action: 'logout',
      entityType: 'user',
      entityId: userId,
      userId: userId,
    );
  }

  Future<void> logCreate({
    required String entityType,
    required String entityId,
    String? userId,
    String? details,
  }) {
    return log(
      action: 'create',
      entityType: entityType,
      entityId: entityId,
      userId: userId,
      details: details,
    );
  }

  Future<void> logUpdate({
    required String entityType,
    required String entityId,
    String? userId,
    String? details,
  }) {
    return log(
      action: 'update',
      entityType: entityType,
      entityId: entityId,
      userId: userId,
      details: details,
    );
  }

  Future<void> logDelete({
    required String entityType,
    required String entityId,
    String? userId,
    String? details,
  }) {
    return log(
      action: 'delete',
      entityType: entityType,
      entityId: entityId,
      userId: userId,
      details: details,
    );
  }
}
