import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Concept 2: BharatPe / Khatabook 2.0 Field Ledger Palette
  static const Color primary = Color(0xFF1E40AF); // Royal Blue
  static const Color primaryLight = Color(0xFF3B82F6);
  static const Color accent = Color(0xFF2563EB);
  static const Color secondary = Color(0xFF0F172A); // Deep Slate Navy
  static const Color success = Color(0xFF059669); // High-contrast Emerald Green
  static const Color warning = Color(0xFFD97706); // High-contrast Amber Gold
  static const Color error = Color(0xFFDC2626); // Crimson Red

  static const Color paid = success;
  static const Color partial = warning;
  static const Color overdue = error;
  static const Color pendingStatus = Color(0xFF64748B);

  static const Color surface = Colors.white;
  static const Color background = Color(0xFFF8FAFC); // Clean Slate Canvas
  static const Color cardBorder = Color(0xFFE2E8F0); // Crisp 1px hair-line border
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color headerBackground = Color(0xFF0F172A);

  static Color glassBackground(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark
        ? const Color(0xFF1E293B)
        : Colors.white;
  }

  static Color glassBorder(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark
        ? const Color(0xFF334155)
        : const Color(0xFFE2E8F0);
  }
}

class AppConstants {
  AppConstants._();

  static const String appName = 'VASOOL PRO';
  static const String dbName = 'vasool_pro.db';
  static const int dbVersion = 3; // Bumped to 3 for Day-Wise Routes & Revoke Audit
  static const double defaultInterestRate = 25.0;
  static const int defaultDurationWeeks = 10;
  static const String defaultLocale = 'ta';
  static const String hiveBoxName = 'vasool_settings';
  static const String syncQueueBox = 'sync_queue';

  static const String defaultAdminUsername = 'admin';
  static const String defaultAdminPassword = 'admin123';
}

enum UserRole { admin, collector }

extension UserRoleX on UserRole {
  String get value => name;

  static UserRole fromString(String value) {
    return UserRole.values.firstWhere(
      (e) => e.name == value,
      orElse: () => UserRole.collector,
    );
  }
}

enum InstallmentStatus { pending, paid, partial, overdue }

extension InstallmentStatusX on InstallmentStatus {
  String get value => name;

  static InstallmentStatus fromString(String val) {
    return InstallmentStatus.values.firstWhere(
      (e) => e.name == val,
      orElse: () => InstallmentStatus.pending,
    );
  }
}

enum LoanStatus { active, closed, overdue, writtenOff }

extension LoanStatusX on LoanStatus {
  String get value => name;

  static LoanStatus fromString(String val) {
    return LoanStatus.values.firstWhere(
      (e) => e.name == val,
      orElse: () => LoanStatus.active,
    );
  }
}

enum PaymentType { full, partial, advance, penalty, missed }

extension PaymentTypeX on PaymentType {
  String get value => name;

  static PaymentType fromString(String val) {
    return PaymentType.values.firstWhere(
      (e) => e.name == val,
      orElse: () => PaymentType.full,
    );
  }
}

enum ExpenseCategory { fuel, travel, salary, office, other }

extension ExpenseCategoryX on ExpenseCategory {
  String get value => name;

  static ExpenseCategory fromString(String val) {
    return ExpenseCategory.values.firstWhere(
      (e) => e.name == val,
      orElse: () => ExpenseCategory.other,
    );
  }
}

enum SyncStatus { pending, synced, conflict }

extension SyncStatusX on SyncStatus {
  String get value => name;

  static SyncStatus fromString(String val) {
    return SyncStatus.values.firstWhere(
      (e) => e.name == val,
      orElse: () => SyncStatus.synced,
    );
  }
}
