import 'package:sqflite/sqflite.dart';
import 'package:vasool_pro/core/database/app_database.dart';
import 'package:vasool_pro/core/utils/hash_utils.dart';
import 'package:vasool_pro/core/utils/formatters.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/data/models/user_model.dart';
import 'package:vasool_pro/data/models/area_model.dart';
import 'package:vasool_pro/data/models/customer_model.dart';
import 'package:vasool_pro/data/models/loan_model.dart';
import 'package:vasool_pro/data/models/collection_model.dart';

class SampleDataSeeder {
  SampleDataSeeder._();

  static Future<void> seedIfEmpty(Database db) async {
    final areas = await db.query('areas', limit: 1);
    if (areas.isNotEmpty) return;

    final now = DateTime.now();
    final nowStr = now.toIso8601String();

    final areaNames = [
      ('area-karur', 'கரூர்', 'கரூர் மாவட்டம்'),
      ('area-namakkal', 'நாமக்கல்', 'நாமக்கல் மாவட்டம்'),
      ('area-salem', 'சேலம்', 'சேலம் மாவட்டம்'),
      ('area-velur', 'வேலூர்', 'வேலூர் மாவட்டம்'),
      ('area-cbe', 'கோயம்புத்தூர்', 'கோவை மாவட்டம்'),
      ('area-trichy', 'திருச்சி', 'திருச்சி மாவட்டம்'),
      ('area-madurai', 'மதுரை', 'மதுரை மாவட்டம்'),
    ];

    for (final (id, name, desc) in areaNames) {
      await db.insert('areas', {
        'id': id,
        'name': name,
        'description': desc,
        'created_at': nowStr,
        'updated_at': nowStr,
      });
    }

    await db.insert('users', {
      'id': 'collector-001',
      'username': 'collector1',
      'password_hash': HashUtils.hashPassword('collector123'),
      'name': 'ராஜேந்திரன்',
      'phone': '9876501234',
      'role': 'collector',
      'is_active': 1,
      'created_at': nowStr,
      'updated_at': nowStr,
    });

    final customers = [
      ('cust-001', 'முருகன்', 'சுப்பிரமணியன்', '9876543211', 'area-karur', 'collector-001'),
      ('cust-002', 'லட்சுமி', 'கணesan', '9876543212', 'area-salem', 'collector-001'),
      ('cust-003', 'குமார்', 'ராமசாமி', '9876543213', 'area-cbe', 'collector-001'),
      ('cust-004', 'பriya', 'வேலு', '9876543214', 'area-trichy', 'collector-001'),
      ('cust-005', 'செல்வம்', 'பாண்டியன்', '9876543215', 'area-madurai', 'collector-001'),
    ];

    for (final (id, name, father, phone, areaId, collectorId) in customers) {
      await db.insert('customers', {
        'id': id,
        'name': name,
        'father_name': father,
        'phone': phone,
        'address': '$name Street, Tamil Nadu',
        'area_id': areaId,
        'collector_id': collectorId,
        'created_at': nowStr,
        'updated_at': nowStr,
      });
    }

    final loanConfigs = [
      ('loan-001', 'cust-001', 1000, 1),
      ('loan-002', 'cust-002', 2000, 2),
      ('loan-003', 'cust-003', 5000, 3),
      ('loan-004', 'cust-004', 10000, 4),
      ('loan-005', 'cust-005', 1000, 5),
    ];

    for (final (loanId, customerId, principal, seq) in loanConfigs) {
      final rate = AppConstants.defaultInterestRate;
      final weeks = AppConstants.defaultDurationWeeks;
      final total = LoanCalculator.totalRepayment(principal.toDouble(), rate);
      final weekly = LoanCalculator.weeklyInstallment(principal.toDouble(), rate, weeks);
      final loanDate = now.subtract(const Duration(days: 14));

      await db.insert('loans', {
        'id': loanId,
        'customer_id': customerId,
        'loan_number': IdGenerator.loanNumber(seq),
        'principal': principal,
        'interest_rate': rate,
        'duration_weeks': weeks,
        'processing_fee': 0,
        'loan_date': loanDate.toIso8601String(),
        'total_repayment': total,
        'weekly_installment': weekly,
        'paid_amount': weekly,
        'status': 'active',
        'created_at': nowStr,
        'updated_at': nowStr,
      });

      final schedule = LoanCalculator.generateSchedule(
        principal: principal.toDouble(),
        interestRate: rate,
        weeks: weeks,
        startDate: loanDate,
      );

      for (final item in schedule) {
        final isFirstPaid = item.weekNumber == 1;
        await db.insert('installments', {
          'id': '$loanId-w${item.weekNumber}',
          'loan_id': loanId,
          'week_number': item.weekNumber,
          'due_date': item.dueDate.toIso8601String(),
          'amount': item.amount,
          'paid_amount': isFirstPaid ? item.amount : 0,
          'status': isFirstPaid ? 'paid' : (item.dueDate.isBefore(now) ? 'overdue' : 'pending'),
          'created_at': nowStr,
          'updated_at': nowStr,
        });
      }

      await db.insert('collections', {
        'id': 'coll-$loanId-1',
        'customer_id': customerId,
        'loan_id': loanId,
        'installment_id': '$loanId-w1',
        'amount': weekly,
        'collection_date': now.subtract(const Duration(days: 7)).toIso8601String(),
        'collector_id': 'collector-001',
        'area_id': (await db.query('customers', where: 'id = ?', whereArgs: [customerId])).first['area_id'],
        'receipt_number': IdGenerator.receiptNumber(),
        'payment_type': 'full',
        'created_at': nowStr,
        'updated_at': nowStr,
      });
    }

    await db.insert('expenses', {
      'id': 'exp-001',
      'category': 'fuel',
      'amount': 500,
      'expense_date': now.toIso8601String(),
      'notes': 'பெட்ரோல்',
      'created_by': 'admin-001',
      'created_at': nowStr,
      'updated_at': nowStr,
    });
  }
}
