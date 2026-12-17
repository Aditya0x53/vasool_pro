import 'package:sqflite/sqflite.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/database/app_database.dart';
import 'package:vasool_pro/core/services/sync_service.dart';
import 'package:vasool_pro/core/utils/hash_utils.dart';
import 'package:vasool_pro/data/models/collection_model.dart';
import 'package:vasool_pro/data/models/loan_model.dart';

class CollectionRepositoryException implements Exception {
  const CollectionRepositoryException(this.message);
  final String message;

  @override
  String toString() => message;
}

class CollectionRepository {
  CollectionRepository({required SyncService syncService})
      : _syncService = syncService;

  final SyncService _syncService;

  Future<Database> get _db => AppDatabase.instance.database;

  Future<List<CollectionModel>> getAll({bool includeRevoked = false}) async {
    final db = await _db;
    final rows = await db.query(
      'collections',
      where: includeRevoked ? null : 'is_revoked = 0 OR is_revoked IS NULL',
      orderBy: 'collection_date DESC',
    );
    return rows.map(CollectionModel.fromMap).toList();
  }

  Future<CollectionModel?> getById(String id) async {
    final db = await _db;
    final rows = await db.query(
      'collections',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return CollectionModel.fromMap(rows.first);
  }

  Future<List<CollectionModel>> getByCustomer(
    String customerId, {
    bool includeRevoked = true,
  }) async {
    final db = await _db;
    final rows = await db.query(
      'collections',
      where: includeRevoked
          ? 'customer_id = ?'
          : 'customer_id = ? AND (is_revoked = 0 OR is_revoked IS NULL)',
      whereArgs: [customerId],
      orderBy: 'collection_date DESC',
    );
    return rows.map(CollectionModel.fromMap).toList();
  }

  Future<List<CollectionModel>> getByLoan(
    String loanId, {
    bool includeRevoked = false,
  }) async {
    final db = await _db;
    final rows = await db.query(
      'collections',
      where: includeRevoked
          ? 'loan_id = ?'
          : 'loan_id = ? AND (is_revoked = 0 OR is_revoked IS NULL)',
      whereArgs: [loanId],
      orderBy: 'collection_date DESC',
    );
    return rows.map(CollectionModel.fromMap).toList();
  }

  Future<List<CollectionModel>> getByDateRange({
    required DateTime start,
    required DateTime end,
    bool includeRevoked = false,
  }) async {
    final db = await _db;
    final whereClause = includeRevoked
        ? 'collection_date >= ? AND collection_date <= ?'
        : 'collection_date >= ? AND collection_date <= ? AND (is_revoked = 0 OR is_revoked IS NULL)';
    final rows = await db.query(
      'collections',
      where: whereClause,
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'collection_date DESC',
    );
    return rows.map(CollectionModel.fromMap).toList();
  }

  Future<CollectionModel> recordCollection({
    required String customerId,
    String? loanId,
    String? installmentId,
    required double amount,
    required PaymentType paymentType,
    double penalty = 0,
    String? collectorId,
    String? areaId,
    String? notes,
    DateTime? collectionDate,
    double? latitude,
    double? longitude,
  }) async {
    if (amount <= 0 && penalty <= 0) {
      throw const CollectionRepositoryException(
        'Collection amount or penalty must be greater than zero',
      );
    }

    final db = await _db;
    final customerRows = await db.query(
      'customers',
      where: 'id = ?',
      whereArgs: [customerId],
      limit: 1,
    );
    if (customerRows.isEmpty) {
      throw CollectionRepositoryException('Customer not found: $customerId');
    }
    final customer = customerRows.first;

    LoanModel? loan;
    if (loanId != null) {
      final loanRows = await db.query(
        'loans',
        where: 'id = ?',
        whereArgs: [loanId],
        limit: 1,
      );
      if (loanRows.isEmpty) {
        throw CollectionRepositoryException('Loan not found: $loanId');
      }
      loan = LoanModel.fromMap(loanRows.first);
      if (loan.isClosed) {
        throw const CollectionRepositoryException('Loan is already closed');
      }
    } else {
      final activeLoanRows = await db.query(
        'loans',
        where: 'customer_id = ? AND status = ?',
        whereArgs: [customerId, LoanStatus.active.value],
        limit: 1,
      );
      if (activeLoanRows.isNotEmpty) {
        loan = LoanModel.fromMap(activeLoanRows.first);
        loanId = loan.id;
      }
    }

    final now = DateTime.now();
    final resolvedAreaId = areaId ?? customer['area_id'] as String?;
    final resolvedCollectorId =
        collectorId ?? customer['collector_id'] as String?;

    final updatedInstallments = <InstallmentModel>[];
    LoanModel? updatedLoan;
    String? resolvedInstallmentId = installmentId;
    final collectionId = IdGenerator.uuid();
    final receiptNumber = IdGenerator.receiptNumber();
    late final CollectionModel collection;

    await db.transaction((txn) async {
      if (loan != null && amount > 0 && paymentType != PaymentType.penalty) {
        final applied = await _applyPayment(
          txn: txn,
          loan: loan,
          amount: amount,
          paymentType: paymentType,
          targetInstallmentId: installmentId,
        );
        updatedInstallments.addAll(applied.installments);
        updatedLoan = applied.loan;
        resolvedInstallmentId ??= applied.primaryInstallmentId;
      } else if (loan != null && amount > 0) {
        updatedLoan = loan.copyWith(
          paidAmount: loan.paidAmount + amount,
          updatedAt: now,
          syncStatus: SyncStatus.pending,
        );
        await txn.update(
          'loans',
          updatedLoan!.toMap(),
          where: 'id = ?',
          whereArgs: [loan.id],
        );
      }

      if (updatedLoan != null &&
          updatedLoan!.paidAmount >= updatedLoan!.totalRepayment) {
        updatedLoan = updatedLoan!.copyWith(
          status: LoanStatus.closed,
          paidAmount: updatedLoan!.totalRepayment,
          updatedAt: now,
        );
        await txn.update(
          'loans',
          updatedLoan!.toMap(),
          where: 'id = ?',
          whereArgs: [updatedLoan!.id],
        );
      }

      collection = CollectionModel(
        id: collectionId,
        customerId: customerId,
        loanId: loanId,
        installmentId: resolvedInstallmentId,
        amount: amount,
        collectionDate: collectionDate ?? now,
        collectorId: resolvedCollectorId,
        areaId: resolvedAreaId,
        notes: notes?.trim(),
        receiptNumber: receiptNumber,
        penalty: penalty,
        paymentType: paymentType,
        latitude: latitude,
        longitude: longitude,
        createdAt: now,
        updatedAt: now,
        syncStatus: SyncStatus.pending,
      );

      await txn.insert('collections', collection.toMap());
    });

    await _syncService.markPending(db, 'collections', collection.id);
    await _syncService.enqueue(
      tableName: 'collections',
      recordId: collection.id,
      operation: 'insert',
      payload: collection.toMap(),
    );

    if (updatedLoan != null) {
      await _syncService.markPending(db, 'loans', updatedLoan!.id);
      await _syncService.enqueue(
        tableName: 'loans',
        recordId: updatedLoan!.id,
        operation: 'update',
        payload: updatedLoan!.toMap(),
      );
    }

    for (final installment in updatedInstallments) {
      await _syncService.markPending(db, 'installments', installment.id);
      await _syncService.enqueue(
        tableName: 'installments',
        recordId: installment.id,
        operation: 'update',
        payload: installment.toMap(),
      );
    }

    return collection;
  }

  Future<CollectionModel> revokeCollection({
    required String collectionId,
    required String reason,
    required String userId,
  }) async {
    final db = await _db;
    final now = DateTime.now();

    final rows = await db.query(
      'collections',
      where: 'id = ?',
      whereArgs: [collectionId],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw const CollectionRepositoryException('Collection not found');
    }
    final existing = CollectionModel.fromMap(rows.first);
    if (existing.isRevoked) {
      throw const CollectionRepositoryException(
        'This collection has already been revoked',
      );
    }

    late final CollectionModel revokedCollection;

    await db.transaction((txn) async {
      // 1. Reverse loan balance if applicable
      if (existing.loanId != null && existing.amount > 0) {
        final loanRows = await txn.query(
          'loans',
          where: 'id = ?',
          whereArgs: [existing.loanId!],
          limit: 1,
        );
        if (loanRows.isNotEmpty) {
          final loan = LoanModel.fromMap(loanRows.first);
          final newPaid =
              (loan.paidAmount - existing.amount).clamp(0.0, double.infinity);
          await txn.update(
            'loans',
            {
              'paid_amount': newPaid,
              'status': LoanStatus.active.value,
              'updated_at': now.toIso8601String(),
              'sync_status': SyncStatus.pending.name,
            },
            where: 'id = ?',
            whereArgs: [loan.id],
          );
        }
      }

      // 2. Reverse installment if applicable
      if (existing.installmentId != null && existing.amount > 0) {
        final instRows = await txn.query(
          'installments',
          where: 'id = ?',
          whereArgs: [existing.installmentId!],
          limit: 1,
        );
        if (instRows.isNotEmpty) {
          final inst = instRows.first;
          final currentPaid = (inst['paid_amount'] as num?)?.toDouble() ?? 0.0;
          final targetAmount = (inst['amount'] as num?)?.toDouble() ?? 0.0;
          final newPaid =
              (currentPaid - existing.amount).clamp(0.0, double.infinity);
          final newStatus = newPaid <= 0
              ? InstallmentStatus.pending.value
              : (newPaid < targetAmount
                  ? InstallmentStatus.partial.value
                  : InstallmentStatus.paid.value);
          await txn.update(
            'installments',
            {
              'paid_amount': newPaid,
              'status': newStatus,
              'updated_at': now.toIso8601String(),
              'sync_status': SyncStatus.pending.name,
            },
            where: 'id = ?',
            whereArgs: [existing.installmentId!],
          );
        }
      }

      // 3. Mark collection as revoked
      revokedCollection = existing.copyWith(
        isRevoked: true,
        revokedAt: now,
        revokedBy: userId,
        revokeReason: reason.trim(),
        updatedAt: now,
        syncStatus: SyncStatus.pending,
      );

      await txn.update(
        'collections',
        revokedCollection.toMap(),
        where: 'id = ?',
        whereArgs: [collectionId],
      );

      // 4. Log in audit_logs
      final auditId = IdGenerator.uuid();
      await txn.insert('audit_logs', {
        'id': auditId,
        'action': 'REVOKE_COLLECTION',
        'entity_type': 'collections',
        'entity_id': collectionId,
        'user_id': userId,
        'details':
            'Amount: ${existing.amount}, Receipt: ${existing.receiptNumber}, Reason: $reason',
        'created_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
        'sync_status': 'pending',
      });
    });

    await _syncService.markPending(db, 'collections', collectionId);
    return revokedCollection;
  }

  Future<_PaymentResult> _applyPayment({
    required Transaction txn,
    required LoanModel loan,
    required double amount,
    required PaymentType paymentType,
    String? targetInstallmentId,
  }) async {
    var remaining = amount;
    final updatedInstallments = <InstallmentModel>[];
    String? primaryInstallmentId;
    final now = DateTime.now();

    Future<List<InstallmentModel>> fetchInstallments({
      String? specificId,
      bool advanceOnly = false,
    }) async {
      if (specificId != null) {
        final rows = await txn.query(
          'installments',
          where: 'id = ? AND loan_id = ?',
          whereArgs: [specificId, loan.id],
        );
        return rows.map(InstallmentModel.fromMap).toList();
      }

      final statuses = advanceOnly
          ? [
              InstallmentStatus.pending.value,
              InstallmentStatus.partial.value,
              InstallmentStatus.overdue.value,
            ]
          : [
              InstallmentStatus.pending.value,
              InstallmentStatus.partial.value,
              InstallmentStatus.overdue.value,
            ];

      final rows = await txn.query(
        'installments',
        where: 'loan_id = ? AND status IN (?, ?, ?)',
        whereArgs: [
          loan.id,
          statuses[0],
          statuses[1],
          statuses[2],
        ],
        orderBy: 'week_number ASC',
      );
      return rows.map(InstallmentModel.fromMap).toList();
    }

    List<InstallmentModel> targets;
    if (targetInstallmentId != null) {
      targets = await fetchInstallments(specificId: targetInstallmentId);
      if (targets.isEmpty) {
        throw CollectionRepositoryException(
          'Installment not found: $targetInstallmentId',
        );
      }
    } else if (paymentType == PaymentType.advance) {
      targets = await fetchInstallments(advanceOnly: true);
    } else {
      targets = await fetchInstallments();
      if (targets.isEmpty) {
        throw const CollectionRepositoryException(
          'No pending installments found for this loan',
        );
      }
      if (paymentType == PaymentType.full ||
          paymentType == PaymentType.partial) {
        targets = [targets.first];
      }
    }

    for (final installment in targets) {
      if (remaining <= 0) break;

      final due = installment.amount - installment.paidAmount;
      if (due <= 0) continue;

      final applied = paymentType == PaymentType.partial
          ? remaining.clamp(0, due)
          : remaining >= due
              ? due
              : remaining;

      final newPaid = installment.paidAmount + applied;
      final newStatus = newPaid >= installment.amount
          ? InstallmentStatus.paid
          : InstallmentStatus.partial;

      final updated = installment.copyWith(
        paidAmount: newPaid,
        status: newStatus,
        updatedAt: now,
        syncStatus: SyncStatus.pending,
      );

      await txn.update(
        'installments',
        updated.toMap(),
        where: 'id = ?',
        whereArgs: [installment.id],
      );

      updatedInstallments.add(updated);
      primaryInstallmentId ??= installment.id;
      remaining -= applied;

      if (paymentType == PaymentType.full ||
          paymentType == PaymentType.partial) {
        break;
      }
    }

    final paidDelta = amount - remaining;
    final updatedLoan = loan.copyWith(
      paidAmount: loan.paidAmount + paidDelta,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
    );

    await txn.update(
      'loans',
      updatedLoan.toMap(),
      where: 'id = ?',
      whereArgs: [loan.id],
    );

    return _PaymentResult(
      loan: updatedLoan,
      installments: updatedInstallments,
      primaryInstallmentId: primaryInstallmentId,
    );
  }
}

class _PaymentResult {
  const _PaymentResult({
    required this.loan,
    required this.installments,
    this.primaryInstallmentId,
  });

  final LoanModel loan;
  final List<InstallmentModel> installments;
  final String? primaryInstallmentId;
}
