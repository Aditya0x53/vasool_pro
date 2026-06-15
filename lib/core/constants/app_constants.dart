import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFFFF5A36);
  static const Color secondary = Color(0xFF0F172A);
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFDC2626);

  static const Color paid = success;
  static const Color partial = warning;
  static const Color overdue = error;
  static const Color pendingStatus = Color(0xFF94A3B8);

  static Color glassBackground(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.white.withValues(alpha: 0.72);
  }

  static Color glassBorder(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.white.withValues(alpha: 0.9);
  }
}

class AppConstants {
  AppConstants._();

  static const String appName = 'VASOOL PRO';
  static const String dbName = 'vasool_pro.db';
  static const int dbVersion = 1;
  static const double defaultInterestRate = 25.0;
  static const int defaultDurationWeeks = 10;
  static const String defaultLocale = 'ta';
  static const String hiveBoxName = 'vasool_settings';
  static const String syncQueueBox = 'sync_queue';

  static const String defaultAdminUsername = 'admin';
  static const String defaultAdminPassword = 'admin123';
}

enum UserRole { admin, collector }

enum InstallmentStatus { pending, paid, partial, overdue }

enum LoanStatus { active, closed }

enum PaymentType { full, partial, advance, penalty, missed }

enum ExpenseCategory { fuel, travel, salary, office, other }

enum SyncStatus { synced, pending, conflict }

extension UserRoleX on UserRole {
  String get value => name;

  static UserRole fromString(String value) {
    return UserRole.values.firstWhere(
      (e) => e.name == value,
      orElse: () => UserRole.collector,
    );
  }
}

extension InstallmentStatusX on InstallmentStatus {
  String get value => name;

  static InstallmentStatus fromString(String value) {
    return InstallmentStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => InstallmentStatus.pending,
    );
  }
}

extension LoanStatusX on LoanStatus {
  String get value => name;

  static LoanStatus fromString(String value) {
    return LoanStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => LoanStatus.active,
    );
  }
}

extension PaymentTypeX on PaymentType {
  String get value => name;

  static PaymentType fromString(String value) {
    return PaymentType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => PaymentType.full,
    );
  }
}

extension ExpenseCategoryX on ExpenseCategory {
  String get value => name;

  static ExpenseCategory fromString(String value) {
    return ExpenseCategory.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ExpenseCategory.other,
    );
  }
}
