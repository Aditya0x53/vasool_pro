import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import 'package:vasool_pro/core/database/app_database.dart';
import 'package:vasool_pro/core/services/settings_service.dart';
import 'package:vasool_pro/core/services/sync_service.dart';
import 'package:vasool_pro/data/repositories/area_repository.dart';
import 'package:vasool_pro/data/repositories/audit_repository.dart';
import 'package:vasool_pro/data/repositories/auth_repository.dart';
import 'package:vasool_pro/data/repositories/collection_repository.dart';
import 'package:vasool_pro/data/repositories/customer_repository.dart';
import 'package:vasool_pro/data/repositories/dashboard_repository.dart';
import 'package:vasool_pro/data/repositories/expense_repository.dart';
import 'package:vasool_pro/data/repositories/loan_repository.dart';

final connectivityProvider = Provider<Connectivity>((ref) {
  return Connectivity();
});

final databaseProvider = FutureProvider<Database>((ref) {
  return AppDatabase.instance.database;
});

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(ref.watch(connectivityProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    syncService: ref.watch(syncServiceProvider),
    sharedPreferences: ref.watch(sharedPreferencesProvider),
    pinBox: ref.watch(settingsBoxProvider),
  );
});

final areaRepositoryProvider = Provider<AreaRepository>((ref) {
  return AreaRepository(syncService: ref.watch(syncServiceProvider));
});

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  return CustomerRepository(syncService: ref.watch(syncServiceProvider));
});

final loanRepositoryProvider = Provider<LoanRepository>((ref) {
  return LoanRepository(syncService: ref.watch(syncServiceProvider));
});

final collectionRepositoryProvider = Provider<CollectionRepository>((ref) {
  return CollectionRepository(syncService: ref.watch(syncServiceProvider));
});

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  return ExpenseRepository(syncService: ref.watch(syncServiceProvider));
});

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository();
});

final auditRepositoryProvider = Provider<AuditRepository>((ref) {
  return AuditRepository(syncService: ref.watch(syncServiceProvider));
});
