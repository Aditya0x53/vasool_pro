import 'package:vasool_pro/core/constants/app_constants.dart';

class CollectionModel {
  const CollectionModel({
    required this.id,
    required this.customerId,
    this.loanId,
    this.installmentId,
    required this.amount,
    required this.collectionDate,
    this.collectorId,
    this.areaId,
    this.notes,
    required this.receiptNumber,
    this.penalty = 0,
    this.paymentType = PaymentType.full,
    this.latitude,
    this.longitude,
    this.isRevoked = false,
    this.revokedAt,
    this.revokedBy,
    this.revokeReason,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus = SyncStatus.synced,
  });

  final String id;
  final String customerId;
  final String? loanId;
  final String? installmentId;
  final double amount;
  final DateTime collectionDate;
  final String? collectorId;
  final String? areaId;
  final String? notes;
  final String receiptNumber;
  final double penalty;
  final PaymentType paymentType;
  final double? latitude;
  final double? longitude;
  final bool isRevoked;
  final DateTime? revokedAt;
  final String? revokedBy;
  final String? revokeReason;
  final DateTime createdAt;
  final DateTime updatedAt;
  final SyncStatus syncStatus;

  CollectionModel copyWith({
    String? id,
    String? customerId,
    String? loanId,
    String? installmentId,
    double? amount,
    DateTime? collectionDate,
    String? collectorId,
    String? areaId,
    String? notes,
    String? receiptNumber,
    double? penalty,
    PaymentType? paymentType,
    double? latitude,
    double? longitude,
    bool? isRevoked,
    DateTime? revokedAt,
    String? revokedBy,
    String? revokeReason,
    DateTime? createdAt,
    DateTime? updatedAt,
    SyncStatus? syncStatus,
  }) {
    return CollectionModel(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      loanId: loanId ?? this.loanId,
      installmentId: installmentId ?? this.installmentId,
      amount: amount ?? this.amount,
      collectionDate: collectionDate ?? this.collectionDate,
      collectorId: collectorId ?? this.collectorId,
      areaId: areaId ?? this.areaId,
      notes: notes ?? this.notes,
      receiptNumber: receiptNumber ?? this.receiptNumber,
      penalty: penalty ?? this.penalty,
      paymentType: paymentType ?? this.paymentType,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isRevoked: isRevoked ?? this.isRevoked,
      revokedAt: revokedAt ?? this.revokedAt,
      revokedBy: revokedBy ?? this.revokedBy,
      revokeReason: revokeReason ?? this.revokeReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'customer_id': customerId,
        'loan_id': loanId,
        'installment_id': installmentId,
        'amount': amount,
        'collection_date': collectionDate.toIso8601String(),
        'collector_id': collectorId,
        'area_id': areaId,
        'notes': notes,
        'receipt_number': receiptNumber,
        'penalty': penalty,
        'payment_type': paymentType.value,
        'latitude': latitude,
        'longitude': longitude,
        'is_revoked': isRevoked ? 1 : 0,
        'revoked_at': revokedAt?.toIso8601String(),
        'revoked_by': revokedBy,
        'revoke_reason': revokeReason,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'sync_status': syncStatus.name,
      };

  factory CollectionModel.fromMap(Map<String, dynamic> map) {
    return CollectionModel(
      id: map['id'] as String,
      customerId: map['customer_id'] as String,
      loanId: map['loan_id'] as String?,
      installmentId: map['installment_id'] as String?,
      amount: (map['amount'] as num).toDouble(),
      collectionDate: DateTime.parse(map['collection_date'] as String),
      collectorId: map['collector_id'] as String?,
      areaId: map['area_id'] as String?,
      notes: map['notes'] as String?,
      receiptNumber: map['receipt_number'] as String,
      penalty: (map['penalty'] as num?)?.toDouble() ?? 0,
      paymentType: PaymentTypeX.fromString(map['payment_type'] as String),
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      isRevoked: (map['is_revoked'] as num?)?.toInt() == 1,
      revokedAt: map['revoked_at'] != null
          ? DateTime.parse(map['revoked_at'] as String)
          : null,
      revokedBy: map['revoked_by'] as String?,
      revokeReason: map['revoke_reason'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      syncStatus: SyncStatus.values.firstWhere(
        (e) => e.name == map['sync_status'],
        orElse: () => SyncStatus.synced,
      ),
    );
  }
}

class ExpenseModel {
  const ExpenseModel({
    required this.id,
    required this.category,
    required this.amount,
    required this.expenseDate,
    this.notes,
    this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus = SyncStatus.synced,
  });

  final String id;
  final ExpenseCategory category;
  final double amount;
  final DateTime expenseDate;
  final String? notes;
  final String? createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final SyncStatus syncStatus;

  Map<String, dynamic> toMap() => {
        'id': id,
        'category': category.value,
        'amount': amount,
        'expense_date': expenseDate.toIso8601String(),
        'notes': notes,
        'created_by': createdBy,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'sync_status': syncStatus.name,
      };

  factory ExpenseModel.fromMap(Map<String, dynamic> map) {
    return ExpenseModel(
      id: map['id'] as String,
      category: ExpenseCategoryX.fromString(map['category'] as String),
      amount: (map['amount'] as num).toDouble(),
      expenseDate: DateTime.parse(map['expense_date'] as String),
      notes: map['notes'] as String?,
      createdBy: map['created_by'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      syncStatus: SyncStatus.values.firstWhere(
        (e) => e.name == map['sync_status'],
        orElse: () => SyncStatus.synced,
      ),
    );
  }
}

class AuditLogModel {
  const AuditLogModel({
    required this.id,
    required this.action,
    required this.entityType,
    this.entityId,
    this.userId,
    this.details,
    required this.createdAt,
  });

  final String id;
  final String action;
  final String entityType;
  final String? entityId;
  final String? userId;
  final String? details;
  final DateTime createdAt;

  Map<String, dynamic> toMap() => {
        'id': id,
        'action': action,
        'entity_type': entityType,
        'entity_id': entityId,
        'user_id': userId,
        'details': details,
        'created_at': createdAt.toIso8601String(),
        'sync_status': 'synced',
      };

  factory AuditLogModel.fromMap(Map<String, dynamic> map) {
    return AuditLogModel(
      id: map['id'] as String,
      action: map['action'] as String,
      entityType: map['entity_type'] as String,
      entityId: map['entity_id'] as String?,
      userId: map['user_id'] as String?,
      details: map['details'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}

class DocumentModel {
  const DocumentModel({
    required this.id,
    required this.customerId,
    required this.docType,
    required this.filePath,
    required this.createdAt,
  });

  final String id;
  final String customerId;
  final String docType;
  final String filePath;
  final DateTime createdAt;

  Map<String, dynamic> toMap() => {
        'id': id,
        'customer_id': customerId,
        'doc_type': docType,
        'file_path': filePath,
        'created_at': createdAt.toIso8601String(),
        'sync_status': 'synced',
      };

  factory DocumentModel.fromMap(Map<String, dynamic> map) {
    return DocumentModel(
      id: map['id'] as String,
      customerId: map['customer_id'] as String,
      docType: map['doc_type'] as String,
      filePath: map['file_path'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}

class DashboardStats {
  const DashboardStats({
    required this.totalCustomers,
    required this.activeLoans,
    required this.todayCollection,
    required this.weekCollection,
    required this.monthCollection,
    required this.outstandingAmount,
    required this.overdueCount,
    required this.completedLoans,
    required this.weeklyTrend,
    required this.areaPerformance,
    required this.collectorPerformance,
  });

  final int totalCustomers;
  final int activeLoans;
  final double todayCollection;
  final double weekCollection;
  final double monthCollection;
  final double outstandingAmount;
  final int overdueCount;
  final int completedLoans;
  final List<double> weeklyTrend;
  final Map<String, double> areaPerformance;
  final Map<String, double> collectorPerformance;
}
