import 'package:vasool_pro/core/constants/app_constants.dart';

class LoanModel {
  const LoanModel({
    required this.id,
    required this.customerId,
    required this.loanNumber,
    required this.principal,
    required this.interestRate,
    required this.durationWeeks,
    this.processingFee = 0,
    required this.loanDate,
    required this.totalRepayment,
    required this.weeklyInstallment,
    this.paidAmount = 0,
    this.status = LoanStatus.active,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus = SyncStatus.synced,
  });

  final String id;
  final String customerId;
  final String loanNumber;
  final double principal;
  final double interestRate;
  final int durationWeeks;
  final double processingFee;
  final DateTime loanDate;
  final double totalRepayment;
  final double weeklyInstallment;
  final double paidAmount;
  final LoanStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final SyncStatus syncStatus;

  double get remainingAmount => totalRepayment - paidAmount;
  bool get isClosed => status == LoanStatus.closed;

  LoanModel copyWith({
    String? id,
    String? customerId,
    String? loanNumber,
    double? principal,
    double? interestRate,
    int? durationWeeks,
    double? processingFee,
    DateTime? loanDate,
    double? totalRepayment,
    double? weeklyInstallment,
    double? paidAmount,
    LoanStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    SyncStatus? syncStatus,
  }) {
    return LoanModel(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      loanNumber: loanNumber ?? this.loanNumber,
      principal: principal ?? this.principal,
      interestRate: interestRate ?? this.interestRate,
      durationWeeks: durationWeeks ?? this.durationWeeks,
      processingFee: processingFee ?? this.processingFee,
      loanDate: loanDate ?? this.loanDate,
      totalRepayment: totalRepayment ?? this.totalRepayment,
      weeklyInstallment: weeklyInstallment ?? this.weeklyInstallment,
      paidAmount: paidAmount ?? this.paidAmount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'customer_id': customerId,
        'loan_number': loanNumber,
        'principal': principal,
        'interest_rate': interestRate,
        'duration_weeks': durationWeeks,
        'processing_fee': processingFee,
        'loan_date': loanDate.toIso8601String(),
        'total_repayment': totalRepayment,
        'weekly_installment': weeklyInstallment,
        'paid_amount': paidAmount,
        'status': status.value,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'sync_status': syncStatus.name,
      };

  factory LoanModel.fromMap(Map<String, dynamic> map) {
    return LoanModel(
      id: map['id'] as String,
      customerId: map['customer_id'] as String,
      loanNumber: map['loan_number'] as String,
      principal: (map['principal'] as num).toDouble(),
      interestRate: (map['interest_rate'] as num).toDouble(),
      durationWeeks: map['duration_weeks'] as int,
      processingFee: (map['processing_fee'] as num?)?.toDouble() ?? 0,
      loanDate: DateTime.parse(map['loan_date'] as String),
      totalRepayment: (map['total_repayment'] as num).toDouble(),
      weeklyInstallment: (map['weekly_installment'] as num).toDouble(),
      paidAmount: (map['paid_amount'] as num?)?.toDouble() ?? 0,
      status: LoanStatusX.fromString(map['status'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      syncStatus: SyncStatus.values.firstWhere(
        (e) => e.name == map['sync_status'],
        orElse: () => SyncStatus.synced,
      ),
    );
  }
}

class InstallmentModel {
  const InstallmentModel({
    required this.id,
    required this.loanId,
    required this.weekNumber,
    required this.dueDate,
    required this.amount,
    this.paidAmount = 0,
    this.status = InstallmentStatus.pending,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus = SyncStatus.synced,
  });

  final String id;
  final String loanId;
  final int weekNumber;
  final DateTime dueDate;
  final double amount;
  final double paidAmount;
  final InstallmentStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final SyncStatus syncStatus;

  double get remaining => amount - paidAmount;

  InstallmentModel copyWith({
    String? id,
    String? loanId,
    int? weekNumber,
    DateTime? dueDate,
    double? amount,
    double? paidAmount,
    InstallmentStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    SyncStatus? syncStatus,
  }) {
    return InstallmentModel(
      id: id ?? this.id,
      loanId: loanId ?? this.loanId,
      weekNumber: weekNumber ?? this.weekNumber,
      dueDate: dueDate ?? this.dueDate,
      amount: amount ?? this.amount,
      paidAmount: paidAmount ?? this.paidAmount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'loan_id': loanId,
        'week_number': weekNumber,
        'due_date': dueDate.toIso8601String(),
        'amount': amount,
        'paid_amount': paidAmount,
        'status': status.value,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'sync_status': syncStatus.name,
      };

  factory InstallmentModel.fromMap(Map<String, dynamic> map) {
    return InstallmentModel(
      id: map['id'] as String,
      loanId: map['loan_id'] as String,
      weekNumber: map['week_number'] as int,
      dueDate: DateTime.parse(map['due_date'] as String),
      amount: (map['amount'] as num).toDouble(),
      paidAmount: (map['paid_amount'] as num?)?.toDouble() ?? 0,
      status: InstallmentStatusX.fromString(map['status'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      syncStatus: SyncStatus.values.firstWhere(
        (e) => e.name == map['sync_status'],
        orElse: () => SyncStatus.synced,
      ),
    );
  }
}
