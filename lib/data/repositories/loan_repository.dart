import 'package:sqflite/sqflite.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/database/app_database.dart';
import 'package:vasool_pro/core/services/sync_service.dart';
import 'package:vasool_pro/core/utils/formatters.dart';
import 'package:vasool_pro/core/utils/hash_utils.dart';
import 'package:vasool_pro/data/models/loan_model.dart';

class LoanRepositoryException implements Exception {
  const LoanRepositoryException(this.message);
  final String message;

  @override
  String toString() => message;
}

class LoanWithInstallments {
  const LoanWithInstallments({
    required this.loan,
    required this.installments,
  });

  final LoanModel loan;
  final List<InstallmentModel> installments;
}

class LoanRepository {
  LoanRepository({required SyncService syncService}) : _syncService = syncService;

  final SyncService _syncService;

  Future<Database> get _db => AppDatabase.instance.database;

  Future<LoanModel?> getById(String id) async {
    final db = await _db;
    final rows = await db.query(
      'loans',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return LoanModel.fromMap(rows.first);
  }

  Future<List<LoanModel>> getByCustomer(String customerId) async {
    final db = await _db;
    final rows = await db.query(
      'loans',
      where: 'customer_id = ?',
      whereArgs: [customerId],
      orderBy: 'loan_date DESC',
    );
    return rows.map(LoanModel.fromMap).toList();
  }

  Future<List<LoanModel>> getActiveLoans() async {
    final db = await _db;
    final rows = await db.query(
      'loans',
      where: 'status = ?',
      whereArgs: [LoanStatus.active.value],
      orderBy: 'loan_date DESC',
    );
    return rows.map(LoanModel.fromMap).toList();
  }

  Future<LoanWithInstallments?> getWithInstallments(String loanId) async {
    final loan = await getById(loanId);
    if (loan == null) return null;

    final installments = await getInstallments(loanId);
    return LoanWithInstallments(loan: loan, installments: installments);
  }

  Future<List<InstallmentModel>> getInstallments(String loanId) async {
    final db = await _db;
    final rows = await db.query(
      'installments',
      where: 'loan_id = ?',
      whereArgs: [loanId],
      orderBy: 'week_number ASC',
    );
    return rows.map(InstallmentModel.fromMap).toList();
  }

  Future<LoanWithInstallments> createLoan({
    required String customerId,
    required double principal,
    double interestRate = AppConstants.defaultInterestRate,
    int durationWeeks = AppConstants.defaultDurationWeeks,
    double processingFee = 0,
    DateTime? loanDate,
  }) async {
    if (principal <= 0) {
      throw const LoanRepositoryException('Principal must be greater than zero');
    }
    if (durationWeeks <= 0) {
      throw const LoanRepositoryException('Duration must be at least 1 week');
    }

    final db = await _db;
    final customer = await db.query(
      'customers',
      where: 'id = ?',
      whereArgs: [customerId],
      limit: 1,
    );
    if (customer.isEmpty) {
      throw LoanRepositoryException('Customer not found: $customerId');
    }

    final activeLoan = await db.query(
      'loans',
      where: 'customer_id = ? AND status = ?',
      whereArgs: [customerId, LoanStatus.active.value],
      limit: 1,
    );
    if (activeLoan.isNotEmpty) {
      throw const LoanRepositoryException(
        'Customer already has an active loan',
      );
    }

    final loanCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM loans'),
    ) ?? 0;

    final startDate = loanDate ?? DateTime.now();
    final totalRepayment =
        LoanCalculator.totalRepayment(principal, interestRate);
    final weeklyInstallment = LoanCalculator.weeklyInstallment(
      principal,
      interestRate,
      durationWeeks,
    );
    final schedule = LoanCalculator.generateSchedule(
      principal: principal,
      interestRate: interestRate,
      weeks: durationWeeks,
      startDate: startDate,
    );

    final now = DateTime.now();
    final loanId = IdGenerator.uuid();
    final loan = LoanModel(
      id: loanId,
      customerId: customerId,
      loanNumber: IdGenerator.loanNumber(loanCount + 1),
      principal: principal,
      interestRate: interestRate,
      durationWeeks: durationWeeks,
      processingFee: processingFee,
      loanDate: startDate,
      totalRepayment: totalRepayment,
      weeklyInstallment: weeklyInstallment,
      createdAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
    );

    final installments = schedule.map((item) {
      return InstallmentModel(
        id: IdGenerator.uuid(),
        loanId: loanId,
        weekNumber: item.weekNumber,
        dueDate: item.dueDate,
        amount: item.amount,
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.pending,
      );
    }).toList();

    await db.transaction((txn) async {
      await txn.insert('loans', loan.toMap());
      for (final installment in installments) {
        await txn.insert('installments', installment.toMap());
      }
    });

    await _syncService.markPending(db, 'loans', loan.id);
    await _syncService.enqueue(
      tableName: 'loans',
      recordId: loan.id,
      operation: 'insert',
      payload: loan.toMap(),
    );

    for (final installment in installments) {
      await _syncService.markPending(db, 'installments', installment.id);
      await _syncService.enqueue(
        tableName: 'installments',
        recordId: installment.id,
        operation: 'insert',
        payload: installment.toMap(),
      );
    }

    return LoanWithInstallments(loan: loan, installments: installments);
  }

  Future<LoanModel> closeLoan(String loanId) async {
    final db = await _db;
    final loan = await getById(loanId);
    if (loan == null) {
      throw LoanRepositoryException('Loan not found: $loanId');
    }
    if (loan.isClosed) return loan;

    final now = DateTime.now();
    final updated = loan.copyWith(
      status: LoanStatus.closed,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
    );

    await db.transaction((txn) async {
      await txn.update(
        'loans',
        updated.toMap(),
        where: 'id = ?',
        whereArgs: [loanId],
      );

      final pendingInstallments = await txn.query(
        'installments',
        where: 'loan_id = ? AND status IN (?, ?, ?)',
        whereArgs: [
          loanId,
          InstallmentStatus.pending.value,
          InstallmentStatus.partial.value,
          InstallmentStatus.overdue.value,
        ],
      );

      for (final row in pendingInstallments) {
        final installment = InstallmentModel.fromMap(row);
        final closedInstallment = installment.copyWith(
          status: InstallmentStatus.paid,
          paidAmount: installment.amount,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
        );
        await txn.update(
          'installments',
          closedInstallment.toMap(),
          where: 'id = ?',
          whereArgs: [installment.id],
        );
      }
    });

    await _syncService.markPending(db, 'loans', loanId);
    await _syncService.enqueue(
      tableName: 'loans',
      recordId: loanId,
      operation: 'update',
      payload: updated.toMap(),
    );

    return updated;
  }

  Future<void> updateOverdueInstallments() async {
    final db = await _db;
    final now = DateTime.now().toIso8601String();

    final overdueRows = await db.query(
      'installments',
      where: 'status IN (?, ?) AND due_date < ?',
      whereArgs: [
        InstallmentStatus.pending.value,
        InstallmentStatus.partial.value,
        now,
      ],
    );

    for (final row in overdueRows) {
      final installment = InstallmentModel.fromMap(row);
      final updated = installment.copyWith(
        status: InstallmentStatus.overdue,
        updatedAt: DateTime.now(),
        syncStatus: SyncStatus.pending,
      );
      await db.update(
        'installments',
        updated.toMap(),
        where: 'id = ?',
        whereArgs: [installment.id],
      );
      await _syncService.markPending(db, 'installments', installment.id);
      await _syncService.enqueue(
        tableName: 'installments',
        recordId: installment.id,
        operation: 'update',
        payload: updated.toMap(),
      );
    }
  }
}
