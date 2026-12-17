import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/database/app_database.dart';
import 'package:vasool_pro/core/services/export_service.dart';
import 'package:vasool_pro/core/utils/formatters.dart';
import 'package:vasool_pro/data/models/area_model.dart';

enum ReportKind {
  today,
  week,
  month,
  collection,
  outstanding,
  area,
  finance,
}

class PaymentReportEntry {
  const PaymentReportEntry({
    required this.collectionId,
    required this.receiptNumber,
    required this.collectionDate,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.areaName,
    required this.loanNumber,
    required this.amount,
    required this.penalty,
    required this.paymentType,
    required this.remainingBalance,
    required this.collectorName,
    required this.notes,
  });

  final String collectionId;
  final String receiptNumber;
  final DateTime collectionDate;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String areaName;
  final String loanNumber;
  final double amount;
  final double penalty;
  final String paymentType;
  final double remainingBalance;
  final String collectorName;
  final String notes;

  double get totalPaid => amount + penalty;
}

class OutstandingReportEntry {
  const OutstandingReportEntry({
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.areaName,
    required this.loanNumber,
    required this.loanDate,
    required this.totalRepayment,
    required this.paidAmount,
    required this.weeklyInstallment,
  });

  final String customerId;
  final String customerName;
  final String customerPhone;
  final String areaName;
  final String loanNumber;
  final DateTime loanDate;
  final double totalRepayment;
  final double paidAmount;
  final double weeklyInstallment;

  double get remainingBalance =>
      (totalRepayment - paidAmount).clamp(0, double.infinity);
}

class ExpenseReportEntry {
  const ExpenseReportEntry({
    required this.category,
    required this.amount,
    required this.expenseDate,
    required this.notes,
  });

  final String category;
  final double amount;
  final DateTime expenseDate;
  final String notes;
}

class PaidCustomerReportSummary {
  const PaidCustomerReportSummary({
    required this.entries,
    required this.totalAmount,
    required this.totalPenalty,
    required this.uniqueCustomersCount,
  });

  final List<PaymentReportEntry> entries;
  final double totalAmount;
  final double totalPenalty;
  final int uniqueCustomersCount;

  double get grandTotal => totalAmount + totalPenalty;
}

/// Queries detailed customer payment, outstanding, and finance report records.
class ReportDataService {
  Future<Database> get _db => AppDatabase.instance.database;

  DateTime _startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);
  DateTime _endOfDay(DateTime d) =>
      DateTime(d.year, d.month, d.day, 23, 59, 59, 999);

  Future<PaidCustomerReportSummary> getPaidCollections({
    required DateTime fromDate,
    required DateTime toDate,
    String? areaId,
  }) async {
    final db = await _db;
    final startIso = _startOfDay(fromDate).toIso8601String();
    final endIso = _endOfDay(toDate).toIso8601String();

    final areaFilter = (areaId != null && areaId.isNotEmpty)
        ? 'AND COALESCE(c.area_id, cust.area_id) = ?'
        : '';
    final args = <Object>[
      startIso,
      endIso,
      if (areaId != null && areaId.isNotEmpty) areaId,
    ];

    final rows = await db.rawQuery('''
      SELECT
        c.id AS collection_id,
        c.receipt_number,
        c.collection_date,
        c.customer_id,
        COALESCE(cust.name, 'Unknown') AS customer_name,
        COALESCE(cust.phone, '') AS customer_phone,
        COALESCE(a.name, '-') AS area_name,
        COALESCE(l.loan_number, '-') AS loan_number,
        c.amount,
        COALESCE(c.penalty, 0) AS penalty,
        COALESCE(c.payment_type, 'full') AS payment_type,
        COALESCE(l.total_repayment - l.paid_amount, 0) AS remaining_balance,
        COALESCE(u.name, '-') AS collector_name,
        COALESCE(c.notes, '') AS notes
      FROM collections c
      LEFT JOIN customers cust ON c.customer_id = cust.id
      LEFT JOIN areas a ON COALESCE(c.area_id, cust.area_id) = a.id
      LEFT JOIN loans l ON c.loan_id = l.id
      LEFT JOIN users u ON c.collector_id = u.id
      WHERE c.collection_date >= ?
        AND c.collection_date <= ?
        AND (c.is_revoked = 0 OR c.is_revoked IS NULL)
        $areaFilter
      ORDER BY c.collection_date DESC
    ''',
      args,
    );

    final entries = rows.map((r) {
      return PaymentReportEntry(
        collectionId: r['collection_id'] as String? ?? '',
        receiptNumber: r['receipt_number'] as String? ?? '-',
        collectionDate: DateTime.tryParse(
              r['collection_date'] as String? ?? '',
            ) ??
            DateTime.now(),
        customerId: r['customer_id'] as String? ?? '',
        customerName: r['customer_name'] as String? ?? 'Unknown',
        customerPhone: r['customer_phone'] as String? ?? '',
        areaName: r['area_name'] as String? ?? '-',
        loanNumber: r['loan_number'] as String? ?? '-',
        amount: (r['amount'] as num?)?.toDouble() ?? 0,
        penalty: (r['penalty'] as num?)?.toDouble() ?? 0,
        paymentType: r['payment_type'] as String? ?? 'full',
        remainingBalance: (r['remaining_balance'] as num?)?.toDouble() ?? 0,
        collectorName: r['collector_name'] as String? ?? '-',
        notes: r['notes'] as String? ?? '',
      );
    }).toList();

    final totalAmount = entries.fold<double>(0, (s, e) => s + e.amount);
    final totalPenalty = entries.fold<double>(0, (s, e) => s + e.penalty);
    final uniqueCustomers = entries.map((e) => e.customerId).toSet().length;

    return PaidCustomerReportSummary(
      entries: entries,
      totalAmount: totalAmount,
      totalPenalty: totalPenalty,
      uniqueCustomersCount: uniqueCustomers,
    );
  }

  Future<List<OutstandingReportEntry>> getOutstandingLoans({
    String? areaId,
  }) async {
    final db = await _db;
    final areaFilter =
        (areaId != null && areaId.isNotEmpty) ? 'AND cust.area_id = ?' : '';
    final args = <Object>[
      LoanStatus.active.value,
      if (areaId != null && areaId.isNotEmpty) areaId,
    ];

    final rows = await db.rawQuery('''
      SELECT
        cust.id AS customer_id,
        COALESCE(cust.name, 'Unknown') AS customer_name,
        COALESCE(cust.phone, '') AS customer_phone,
        COALESCE(a.name, '-') AS area_name,
        l.loan_number,
        l.loan_date,
        l.total_repayment,
        COALESCE(l.paid_amount, 0) AS paid_amount,
        l.weekly_installment
      FROM loans l
      INNER JOIN customers cust ON l.customer_id = cust.id
      LEFT JOIN areas a ON cust.area_id = a.id
      WHERE l.status = ?
        $areaFilter
      ORDER BY (l.total_repayment - COALESCE(l.paid_amount, 0)) DESC, cust.name ASC
    ''',
      args,
    );

    return rows.map((r) {
      return OutstandingReportEntry(
        customerId: r['customer_id'] as String? ?? '',
        customerName: r['customer_name'] as String? ?? 'Unknown',
        customerPhone: r['customer_phone'] as String? ?? '',
        areaName: r['area_name'] as String? ?? '-',
        loanNumber: r['loan_number'] as String? ?? '-',
        loanDate:
            DateTime.tryParse(r['loan_date'] as String? ?? '') ?? DateTime.now(),
        totalRepayment: (r['total_repayment'] as num?)?.toDouble() ?? 0,
        paidAmount: (r['paid_amount'] as num?)?.toDouble() ?? 0,
        weeklyInstallment: (r['weekly_installment'] as num?)?.toDouble() ?? 0,
      );
    }).toList();
  }

  Future<List<ExpenseReportEntry>> getExpenses({
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    final db = await _db;
    final rows = await db.query(
      'expenses',
      where: 'expense_date >= ? AND expense_date <= ?',
      whereArgs: [
        _startOfDay(fromDate).toIso8601String(),
        _endOfDay(toDate).toIso8601String(),
      ],
      orderBy: 'expense_date DESC',
    );
    return rows.map((r) {
      return ExpenseReportEntry(
        category: r['category'] as String? ?? 'other',
        amount: (r['amount'] as num?)?.toDouble() ?? 0,
        expenseDate: DateTime.tryParse(r['expense_date'] as String? ?? '') ??
            DateTime.now(),
        notes: r['notes'] as String? ?? '',
      );
    }).toList();
  }

  Future<ExportReport> buildExportReport({
    required ReportKind kind,
    required String title,
    required DateTime fromDate,
    required DateTime toDate,
    AreaModel? selectedArea,
  }) async {
    final now = DateTime.now();
    late final DateTime effectiveFrom;
    late final DateTime effectiveTo;

    switch (kind) {
      case ReportKind.today:
        effectiveFrom = now;
        effectiveTo = now;
      case ReportKind.week:
        effectiveFrom = now.subtract(Duration(days: now.weekday - 1));
        effectiveTo = now;
      case ReportKind.month:
        effectiveFrom = DateTime(now.year, now.month, 1);
        effectiveTo = now;
      case ReportKind.collection:
      case ReportKind.outstanding:
      case ReportKind.area:
      case ReportKind.finance:
        effectiveFrom = fromDate;
        effectiveTo = toDate;
    }

    final areaLabel =
        selectedArea != null ? selectedArea.name : 'All Areas';
    final rangeLabel =
        '${DateFormatter.display(effectiveFrom)} - ${DateFormatter.display(effectiveTo)}';

    if (kind == ReportKind.outstanding) {
      final outstanding = await getOutstandingLoans(areaId: selectedArea?.id);
      final totalLoan =
          outstanding.fold<double>(0, (s, e) => s + e.totalRepayment);
      final totalPaid = outstanding.fold<double>(0, (s, e) => s + e.paidAmount);
      final totalBal =
          outstanding.fold<double>(0, (s, e) => s + e.remainingBalance);

      final rows = <List<String>>[
        for (var i = 0; i < outstanding.length; i++)
          [
            '${i + 1}',
            outstanding[i].customerName,
            outstanding[i].customerPhone,
            outstanding[i].areaName,
            outstanding[i].loanNumber,
            CurrencyFormatter.format(outstanding[i].totalRepayment),
            CurrencyFormatter.format(outstanding[i].paidAmount),
            CurrencyFormatter.format(outstanding[i].remainingBalance),
            CurrencyFormatter.format(outstanding[i].weeklyInstallment),
          ],
        [
          '',
          'TOTAL (${outstanding.length} Loans)',
          '',
          '',
          '',
          CurrencyFormatter.format(totalLoan),
          CurrencyFormatter.format(totalPaid),
          CurrencyFormatter.format(totalBal),
          '',
        ],
      ];

      return ExportReport(
        title: title,
        subtitle: 'Area: $areaLabel | As of: ${DateFormatter.display(now)}',
        summaryLines: [
          'Active Loans: ${outstanding.length}',
          'Total Paid So Far: ${CurrencyFormatter.format(totalPaid)}',
          'Total Outstanding Balance: ${CurrencyFormatter.format(totalBal)}',
        ],
        generatedAt: now,
        headers: const [
          '#',
          'Customer',
          'Phone',
          'Area',
          'Loan No',
          'Loan Total',
          'Paid So Far',
          'Balance',
          'Weekly Due',
        ],
        rows: rows,
      );
    }

    final paidSummary = await getPaidCollections(
      fromDate: effectiveFrom,
      toDate: effectiveTo,
      areaId: selectedArea?.id,
    );

    if (kind == ReportKind.finance) {
      final expenses = await getExpenses(
        fromDate: effectiveFrom,
        toDate: effectiveTo,
      );
      final totalExpenses = expenses.fold<double>(0, (s, e) => s + e.amount);
      final netCash = paidSummary.grandTotal - totalExpenses;

      final rows = <List<String>>[
        for (var i = 0; i < paidSummary.entries.length; i++)
          _paymentToRow(i + 1, paidSummary.entries[i]),
        for (var j = 0; j < expenses.length; j++)
          [
            'E${j + 1}',
            DateFormatter.displayWithTime(expenses[j].expenseDate),
            'EXPENSE',
            expenses[j].category.toUpperCase(),
            '-',
            '-',
            expenses[j].notes.isEmpty ? '-' : expenses[j].notes,
            '-${CurrencyFormatter.format(expenses[j].amount)}',
            CurrencyFormatter.format(0),
            '-${CurrencyFormatter.format(expenses[j].amount)}',
            '-',
            'Expense',
            '-',
          ],
        [
          '',
          '',
          '',
          'NET TOTAL',
          '',
          '',
          '',
          CurrencyFormatter.format(paidSummary.totalAmount),
          CurrencyFormatter.format(paidSummary.totalPenalty),
          CurrencyFormatter.format(netCash),
          '',
          '',
          '',
        ],
      ];

      return ExportReport(
        title: title,
        subtitle: 'Period: $rangeLabel | Area: $areaLabel',
        summaryLines: [
          'Paid Customers: ${paidSummary.uniqueCustomersCount} (${paidSummary.entries.length} receipts)',
          'Collections: ${CurrencyFormatter.format(paidSummary.grandTotal)}',
          'Expenses: ${CurrencyFormatter.format(totalExpenses)}',
          'Net Cashflow: ${CurrencyFormatter.format(netCash)}',
        ],
        generatedAt: now,
        headers: _paymentHeaders,
        rows: rows,
      );
    }

    final entries = List<PaymentReportEntry>.from(paidSummary.entries);
    if (kind == ReportKind.area) {
      entries.sort((a, b) {
        final cmp = a.areaName.compareTo(b.areaName);
        if (cmp != 0) return cmp;
        return b.collectionDate.compareTo(a.collectionDate);
      });
    }

    final rows = <List<String>>[
      for (var i = 0; i < entries.length; i++) _paymentToRow(i + 1, entries[i]),
      [
        '',
        '',
        '',
        'TOTAL (${paidSummary.uniqueCustomersCount} Customers)',
        '',
        '',
        '',
        CurrencyFormatter.format(paidSummary.totalAmount),
        CurrencyFormatter.format(paidSummary.totalPenalty),
        CurrencyFormatter.format(paidSummary.grandTotal),
        '',
        '',
        '',
      ],
    ];

    return ExportReport(
      title: title,
      subtitle: 'Period: $rangeLabel | Area: $areaLabel',
      summaryLines: [
        'Customers Paid: ${paidSummary.uniqueCustomersCount}',
        'Receipts: ${paidSummary.entries.length}',
        'Principal Paid: ${CurrencyFormatter.format(paidSummary.totalAmount)}',
        'Penalty: ${CurrencyFormatter.format(paidSummary.totalPenalty)}',
        'Grand Total: ${CurrencyFormatter.format(paidSummary.grandTotal)}',
      ],
      generatedAt: now,
      headers: _paymentHeaders,
      rows: rows,
    );
  }

  static const _paymentHeaders = [
    '#',
    'Date & Time',
    'Receipt',
    'Customer Name',
    'Phone',
    'Area',
    'Loan No',
    'Paid',
    'Penalty',
    'Total Paid',
    'Balance',
    'Type',
    'Collector',
  ];

  List<String> _paymentToRow(int index, PaymentReportEntry e) {
    return [
      '$index',
      DateFormatter.displayWithTime(e.collectionDate),
      e.receiptNumber,
      e.customerName,
      e.customerPhone,
      e.areaName,
      e.loanNumber,
      CurrencyFormatter.format(e.amount),
      CurrencyFormatter.format(e.penalty),
      CurrencyFormatter.format(e.totalPaid),
      CurrencyFormatter.format(e.remainingBalance),
      e.paymentType.toUpperCase(),
      e.collectorName,
    ];
  }
}

final reportDataServiceProvider = Provider<ReportDataService>((ref) {
  return ReportDataService();
});
