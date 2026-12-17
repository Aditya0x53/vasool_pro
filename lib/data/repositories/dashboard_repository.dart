import 'package:sqflite/sqflite.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/database/app_database.dart';
import 'package:vasool_pro/data/models/collection_model.dart';

class DashboardRepository {
  Future<Database> get _db => AppDatabase.instance.database;

  Future<DashboardStats> getDashboardStats() async {
    final db = await _db;
    final now = DateTime.now();

    final todayStart = DateTime(now.year, now.month, now.day);
    final todayEnd = todayStart.add(const Duration(days: 1));
    final weekStart = todayStart.subtract(Duration(days: now.weekday - 1));
    final monthStart = DateTime(now.year, now.month, 1);

    final totalCustomers = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM customers'),
        ) ??
        0;

    final activeLoans = Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM loans WHERE status = ?',
            [LoanStatus.active.value],
          ),
        ) ??
        0;

    final completedLoans = Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM loans WHERE status = ?',
            [LoanStatus.closed.value],
          ),
        ) ??
        0;

    final todayCollection = await _sumCollections(
      db,
      todayStart,
      todayEnd,
    );

    final weekCollection = await _sumCollections(
      db,
      weekStart,
      todayEnd,
    );

    final monthCollection = await _sumCollections(
      db,
      monthStart,
      todayEnd,
    );

    final outstandingRow = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(total_repayment - paid_amount), 0) AS outstanding
      FROM loans
      WHERE status = ?
    ''',
      [LoanStatus.active.value],
    );
    final outstandingAmount =
        (outstandingRow.first['outstanding'] as num?)?.toDouble() ?? 0;

    final overdueCount = Sqflite.firstIntValue(
          await db.rawQuery('''
        SELECT COUNT(*) FROM installments i
        INNER JOIN loans l ON i.loan_id = l.id
        WHERE l.status = ?
          AND (
            i.status = ?
            OR (i.status IN (?, ?) AND i.due_date < ?)
          )
      ''', [
            LoanStatus.active.value,
            InstallmentStatus.overdue.value,
            InstallmentStatus.pending.value,
            InstallmentStatus.partial.value,
            now.toIso8601String(),
          ]),
        ) ??
        0;

    final weeklyTrend = await _getWeeklyTrend(db, todayStart);
    final areaPerformance = await _getAreaPerformance(db, monthStart, todayEnd);
    final collectorPerformance =
        await _getCollectorPerformance(db, monthStart, todayEnd);

    return DashboardStats(
      totalCustomers: totalCustomers,
      activeLoans: activeLoans,
      todayCollection: todayCollection,
      weekCollection: weekCollection,
      monthCollection: monthCollection,
      outstandingAmount: outstandingAmount,
      overdueCount: overdueCount,
      completedLoans: completedLoans,
      weeklyTrend: weeklyTrend,
      areaPerformance: areaPerformance,
      collectorPerformance: collectorPerformance,
    );
  }

  Future<double> _sumCollections(
    Database db,
    DateTime start,
    DateTime end,
  ) async {
    final rows = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(amount + penalty), 0) AS total
      FROM collections
      WHERE collection_date >= ? AND collection_date < ?
        AND (is_revoked = 0 OR is_revoked IS NULL)
    ''',
      [start.toIso8601String(), end.toIso8601String()],
    );

    return (rows.first['total'] as num?)?.toDouble() ?? 0;
  }

  Future<List<double>> _getWeeklyTrend(
    Database db,
    DateTime todayStart,
  ) async {
    final trend = <double>[];

    for (var i = 6; i >= 0; i--) {
      final dayStart = todayStart.subtract(Duration(days: i));
      final dayEnd = dayStart.add(const Duration(days: 1));
      final total = await _sumCollections(db, dayStart, dayEnd);
      trend.add(total);
    }

    return trend;
  }

  Future<Map<String, double>> _getAreaPerformance(
    Database db,
    DateTime start,
    DateTime end,
  ) async {
    final rows = await db.rawQuery(
      '''
      SELECT a.name AS label, COALESCE(SUM(c.amount + c.penalty), 0) AS total
      FROM collections c
      LEFT JOIN areas a ON c.area_id = a.id
      WHERE c.collection_date >= ? AND c.collection_date < ?
        AND (c.is_revoked = 0 OR c.is_revoked IS NULL)
      GROUP BY c.area_id, a.name
      ORDER BY total DESC
    ''',
      [start.toIso8601String(), end.toIso8601String()],
    );

    return {
      for (final row in rows)
        (row['label'] as String? ?? 'Unknown'):
            (row['total'] as num?)?.toDouble() ?? 0,
    };
  }

  Future<Map<String, double>> _getCollectorPerformance(
    Database db,
    DateTime start,
    DateTime end,
  ) async {
    final rows = await db.rawQuery(
      '''
      SELECT u.name AS label, COALESCE(SUM(c.amount + c.penalty), 0) AS total
      FROM collections c
      LEFT JOIN users u ON c.collector_id = u.id
      WHERE c.collection_date >= ? AND c.collection_date < ?
        AND (c.is_revoked = 0 OR c.is_revoked IS NULL)
      GROUP BY c.collector_id, u.name
      ORDER BY total DESC
    ''',
      [start.toIso8601String(), end.toIso8601String()],
    );

    return {
      for (final row in rows)
        (row['label'] as String? ?? 'Unknown'):
            (row['total'] as num?)?.toDouble() ?? 0,
    };
  }
}
