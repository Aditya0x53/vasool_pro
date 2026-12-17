import 'package:sqflite/sqflite.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/database/app_database.dart';
import 'package:vasool_pro/core/services/sync_service.dart';
import 'package:vasool_pro/core/utils/hash_utils.dart';
import 'package:vasool_pro/data/models/customer_model.dart';
import 'package:vasool_pro/data/models/loan_model.dart';

class CustomerRepositoryException implements Exception {
  const CustomerRepositoryException(this.message);
  final String message;

  @override
  String toString() => message;
}

class CustomerWithLoans {
  const CustomerWithLoans({
    required this.customer,
    required this.loans,
  });

  final CustomerModel customer;
  final List<LoanModel> loans;

  bool get hasActiveLoan =>
      loans.any((loan) => loan.status == LoanStatus.active);
}

class CustomerRepository {
  CustomerRepository({required SyncService syncService})
      : _syncService = syncService;

  final SyncService _syncService;

  Future<Database> get _db => AppDatabase.instance.database;

  Future<List<CustomerModel>> getAll() async {
    final db = await _db;
    final rows = await db.query(
      'customers',
      orderBy: 'stop_order ASC, name ASC',
    );
    return rows.map(CustomerModel.fromMap).toList();
  }

  Future<List<CustomerModel>> getByDay(int day, {String? areaId}) async {
    final db = await _db;
    if (areaId != null && areaId.isNotEmpty) {
      final rows = await db.query(
        'customers',
        where: 'collection_day = ? AND area_id = ?',
        whereArgs: [day, areaId],
        orderBy: 'stop_order ASC, name ASC',
      );
      return rows.map(CustomerModel.fromMap).toList();
    } else {
      final rows = await db.query(
        'customers',
        where: 'collection_day = ?',
        whereArgs: [day],
        orderBy: 'stop_order ASC, name ASC',
      );
      return rows.map(CustomerModel.fromMap).toList();
    }
  }

  Future<CustomerModel?> getById(String id) async {
    final db = await _db;
    final rows = await db.query(
      'customers',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return CustomerModel.fromMap(rows.first);
  }

  Future<List<CustomerModel>> search(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return getAll();

    final db = await _db;
    final pattern = '%$trimmed%';
    final rows = await db.query(
      'customers',
      where:
          'name LIKE ? OR phone LIKE ? OR alt_phone LIKE ? OR father_name LIKE ? OR address LIKE ?',
      whereArgs: [pattern, pattern, pattern, pattern, pattern],
      orderBy: 'name ASC',
    );
    return rows.map(CustomerModel.fromMap).toList();
  }

  Future<List<CustomerModel>> filterByArea(String areaId) async {
    final db = await _db;
    final rows = await db.query(
      'customers',
      where: 'area_id = ?',
      whereArgs: [areaId],
      orderBy: 'stop_order ASC, name ASC',
    );
    return rows.map(CustomerModel.fromMap).toList();
  }

  Future<List<CustomerModel>> filterByCollector(String collectorId) async {
    final db = await _db;
    final rows = await db.query(
      'customers',
      where: 'collector_id = ?',
      whereArgs: [collectorId],
      orderBy: 'name ASC',
    );
    return rows.map(CustomerModel.fromMap).toList();
  }

  Future<List<CustomerModel>> filter({
    String? areaId,
    String? collectorId,
    String? searchQuery,
    int? collectionDay,
  }) async {
    final conditions = <String>[];
    final args = <Object?>[];

    if (areaId != null && areaId.isNotEmpty) {
      conditions.add('area_id = ?');
      args.add(areaId);
    }

    if (collectorId != null && collectorId.isNotEmpty) {
      conditions.add('collector_id = ?');
      args.add(collectorId);
    }

    if (collectionDay != null) {
      conditions.add('collection_day = ?');
      args.add(collectionDay);
    }

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final pattern = '%${searchQuery.trim()}%';
      conditions.add(
        '(name LIKE ? OR phone LIKE ? OR father_name LIKE ? OR address LIKE ?)',
      );
      args.addAll([pattern, pattern, pattern, pattern]);
    }

    final db = await _db;
    final rows = await db.query(
      'customers',
      where: conditions.isEmpty ? null : conditions.join(' AND '),
      whereArgs: conditions.isEmpty ? null : args,
      orderBy: 'stop_order ASC, name ASC',
    );
    return rows.map(CustomerModel.fromMap).toList();
  }

  Future<CustomerWithLoans?> getWithLoans(String customerId) async {
    final customer = await getById(customerId);
    if (customer == null) return null;

    final db = await _db;
    final loanRows = await db.query(
      'loans',
      where: 'customer_id = ?',
      whereArgs: [customerId],
      orderBy: 'loan_date DESC',
    );

    return CustomerWithLoans(
      customer: customer,
      loans: loanRows.map(LoanModel.fromMap).toList(),
    );
  }

  Future<List<CustomerWithLoans>> getAllWithLoans() async {
    final customers = await getAll();
    final db = await _db;
    final result = <CustomerWithLoans>[];

    for (final customer in customers) {
      final loanRows = await db.query(
        'loans',
        where: 'customer_id = ?',
        whereArgs: [customer.id],
        orderBy: 'loan_date DESC',
      );
      result.add(
        CustomerWithLoans(
          customer: customer,
          loans: loanRows.map(LoanModel.fromMap).toList(),
        ),
      );
    }
    return result;
  }

  Future<CustomerModel> create({
    required String name,
    String? fatherName,
    required String phone,
    String? altPhone,
    String? address,
    String? aadhar,
    String? areaId,
    String? collectorId,
    String? photoPath,
    String? notes,
    double? latitude,
    double? longitude,
    int collectionDay = 1,
    int stopOrder = 0,
  }) async {
    if (name.trim().isEmpty) {
      throw const CustomerRepositoryException('Customer name is required');
    }
    if (phone.trim().isEmpty) {
      throw const CustomerRepositoryException('Phone number is required');
    }

    final now = DateTime.now();
    final customer = CustomerModel(
      id: IdGenerator.uuid(),
      name: name.trim(),
      fatherName: fatherName?.trim(),
      phone: phone.trim(),
      altPhone: altPhone?.trim(),
      address: address?.trim(),
      aadhar: aadhar?.trim(),
      areaId: areaId,
      collectorId: collectorId,
      photoPath: photoPath,
      notes: notes?.trim(),
      latitude: latitude,
      longitude: longitude,
      collectionDay: collectionDay,
      stopOrder: stopOrder,
      createdAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
    );

    final db = await _db;
    await db.insert('customers', customer.toMap());
    await _enqueueWrite(db, customer, 'insert');
    return customer;
  }

  Future<CustomerModel> update(CustomerModel customer) async {
    if (customer.name.trim().isEmpty || customer.phone.trim().isEmpty) {
      throw const CustomerRepositoryException('Name and phone are required');
    }

    final updated = customer.copyWith(
      updatedAt: DateTime.now(),
      syncStatus: SyncStatus.pending,
    );

    final db = await _db;
    final count = await db.update(
      'customers',
      updated.toMap(),
      where: 'id = ?',
      whereArgs: [updated.id],
    );
    if (count == 0) {
      throw CustomerRepositoryException('Customer not found: ${updated.id}');
    }

    await _enqueueWrite(db, updated, 'update');
    return updated;
  }

  Future<void> delete(String id) async {
    final db = await _db;

    final activeLoans = await db.query(
      'loans',
      where: 'customer_id = ? AND status = ?',
      whereArgs: [id, LoanStatus.active.value],
      limit: 1,
    );
    if (activeLoans.isNotEmpty) {
      throw const CustomerRepositoryException(
        'Cannot delete customer with active loans',
      );
    }

    final customer = await getById(id);
    if (customer == null) {
      throw CustomerRepositoryException('Customer not found: $id');
    }

    final count = await db.delete(
      'customers',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (count == 0) {
      throw CustomerRepositoryException('Customer not found: $id');
    }

    await _syncService.enqueue(
      tableName: 'customers',
      recordId: id,
      operation: 'delete',
      payload: customer.toMap(),
    );
  }

  Future<void> _enqueueWrite(
    Database db,
    CustomerModel customer,
    String operation,
  ) async {
    await _syncService.markPending(db, 'customers', customer.id);
    await _syncService.enqueue(
      tableName: 'customers',
      recordId: customer.id,
      operation: operation,
      payload: customer.toMap(),
    );
  }
}
