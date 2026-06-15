import 'package:sqflite/sqflite.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/database/app_database.dart';
import 'package:vasool_pro/core/services/sync_service.dart';
import 'package:vasool_pro/core/utils/hash_utils.dart';
import 'package:vasool_pro/data/models/collection_model.dart';

class ExpenseRepositoryException implements Exception {
  const ExpenseRepositoryException(this.message);
  final String message;

  @override
  String toString() => message;
}

class ExpenseRepository {
  ExpenseRepository({required SyncService syncService})
      : _syncService = syncService;

  final SyncService _syncService;

  Future<Database> get _db => AppDatabase.instance.database;

  Future<List<ExpenseModel>> getAll() async {
    final db = await _db;
    final rows = await db.query(
      'expenses',
      orderBy: 'expense_date DESC',
    );
    return rows.map(ExpenseModel.fromMap).toList();
  }

  Future<ExpenseModel?> getById(String id) async {
    final db = await _db;
    final rows = await db.query(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return ExpenseModel.fromMap(rows.first);
  }

  Future<List<ExpenseModel>> getByCategory(ExpenseCategory category) async {
    final db = await _db;
    final rows = await db.query(
      'expenses',
      where: 'category = ?',
      whereArgs: [category.value],
      orderBy: 'expense_date DESC',
    );
    return rows.map(ExpenseModel.fromMap).toList();
  }

  Future<List<ExpenseModel>> getByDateRange({
    required DateTime start,
    required DateTime end,
  }) async {
    final db = await _db;
    final rows = await db.query(
      'expenses',
      where: 'expense_date >= ? AND expense_date <= ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'expense_date DESC',
    );
    return rows.map(ExpenseModel.fromMap).toList();
  }

  Future<ExpenseModel> create({
    required ExpenseCategory category,
    required double amount,
    required DateTime expenseDate,
    String? notes,
    String? createdBy,
  }) async {
    if (amount <= 0) {
      throw const ExpenseRepositoryException(
        'Expense amount must be greater than zero',
      );
    }

    final now = DateTime.now();
    final expense = ExpenseModel(
      id: IdGenerator.uuid(),
      category: category,
      amount: amount,
      expenseDate: expenseDate,
      notes: notes?.trim(),
      createdBy: createdBy,
      createdAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
    );

    final db = await _db;
    await db.insert('expenses', expense.toMap());
    await _enqueueWrite(db, expense, 'insert');
    return expense;
  }

  Future<ExpenseModel> update(ExpenseModel expense) async {
    if (expense.amount <= 0) {
      throw const ExpenseRepositoryException(
        'Expense amount must be greater than zero',
      );
    }

    final updated = expense.copyWith(
      updatedAt: DateTime.now(),
      syncStatus: SyncStatus.pending,
    );

    final db = await _db;
    final count = await db.update(
      'expenses',
      updated.toMap(),
      where: 'id = ?',
      whereArgs: [updated.id],
    );
    if (count == 0) {
      throw ExpenseRepositoryException('Expense not found: ${updated.id}');
    }

    await _enqueueWrite(db, updated, 'update');
    return updated;
  }

  Future<void> delete(String id) async {
    final expense = await getById(id);
    if (expense == null) {
      throw ExpenseRepositoryException('Expense not found: $id');
    }

    final db = await _db;
    final count = await db.delete(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (count == 0) {
      throw ExpenseRepositoryException('Expense not found: $id');
    }

    await _syncService.enqueue(
      tableName: 'expenses',
      recordId: id,
      operation: 'delete',
      payload: expense.toMap(),
    );
  }

  Future<void> _enqueueWrite(
    Database db,
    ExpenseModel expense,
    String operation,
  ) async {
    await _syncService.markPending(db, 'expenses', expense.id);
    await _syncService.enqueue(
      tableName: 'expenses',
      recordId: expense.id,
      operation: operation,
      payload: expense.toMap(),
    );
  }
}

extension ExpenseModelCopyWith on ExpenseModel {
  ExpenseModel copyWith({
    String? id,
    ExpenseCategory? category,
    double? amount,
    DateTime? expenseDate,
    String? notes,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    SyncStatus? syncStatus,
  }) {
    return ExpenseModel(
      id: id ?? this.id,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      expenseDate: expenseDate ?? this.expenseDate,
      notes: notes ?? this.notes,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }
}
