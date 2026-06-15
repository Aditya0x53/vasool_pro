import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/database/app_database.dart';

/// Result of a backup or restore operation.
class BackupResult {
  const BackupResult({
    required this.success,
    this.filePath,
    this.errorMessage,
  });

  final bool success;
  final String? filePath;
  final String? errorMessage;

  factory BackupResult.ok(String filePath) =>
      BackupResult(success: true, filePath: filePath);

  factory BackupResult.failure(String message) =>
      BackupResult(success: false, errorMessage: message);
}

/// Exports and imports SQLite database backups for VASOOL PRO.
class BackupService {
  BackupService(this._database);

  final AppDatabase _database;

  Future<String> _databasePath() async {
    final dbPath = await getDatabasesPath();
    return p.join(dbPath, AppConstants.dbName);
  }

  Future<String> _backupsDirectory() async {
    final dir = await getApplicationDocumentsDirectory();
    final backupDir = Directory(p.join(dir.path, 'backups'));
    if (!await backupDir.exists()) {
      await backupDir.create(recursive: true);
    }
    return backupDir.path;
  }

  /// Creates a timestamped copy of the SQLite database file.
  Future<BackupResult> exportDatabase({String? fileName}) async {
    try {
      final sourcePath = await _databasePath();
      final sourceFile = File(sourcePath);

      if (!await sourceFile.exists()) {
        return BackupResult.failure('Database file not found.');
      }

      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
      final backupName =
          fileName ?? '${AppConstants.dbName.replaceAll('.db', '')}_$timestamp.db';
      final destinationPath = p.join(await _backupsDirectory(), backupName);

      await sourceFile.copy(destinationPath);

      if (kDebugMode) {
        debugPrint('[BackupService] Exported to $destinationPath');
      }
      return BackupResult.ok(destinationPath);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[BackupService] Export failed: $e');
      }
      return BackupResult.failure('Backup export failed: $e');
    }
  }

  /// Restores database from a backup file path.
  Future<BackupResult> importDatabase(String backupFilePath) async {
    try {
      final backupFile = File(backupFilePath);
      if (!await backupFile.exists()) {
        return BackupResult.failure('Backup file not found.');
      }

      // Validate SQLite header before replacing live database.
      final header = await backupFile.openRead(0, 16).first;
      final headerString = String.fromCharCodes(header);
      if (!headerString.startsWith('SQLite format 3')) {
        return BackupResult.failure('Invalid SQLite backup file.');
      }

      await _database.close();

      final destinationPath = await _databasePath();
      final safetyCopy = '$destinationPath.pre_restore';
      final liveFile = File(destinationPath);

      if (await liveFile.exists()) {
        await liveFile.copy(safetyCopy);
      }

      try {
        await backupFile.copy(destinationPath);
      } catch (e) {
        final safetyFile = File(safetyCopy);
        if (await safetyFile.exists()) {
          await safetyFile.copy(destinationPath);
        }
        rethrow;
      } finally {
        final safetyFile = File(safetyCopy);
        if (await safetyFile.exists()) {
          await safetyFile.delete();
        }
      }

      // Re-open database connection after restore.
      await _database.database;

      if (kDebugMode) {
        debugPrint('[BackupService] Restored from $backupFilePath');
      }
      return BackupResult.ok(destinationPath);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[BackupService] Import failed: $e');
      }
      return BackupResult.failure('Backup import failed: $e');
    }
  }

  /// Lists available backup files sorted by modified time (newest first).
  Future<List<FileSystemEntity>> listBackups() async {
    final dir = Directory(await _backupsDirectory());
    if (!await dir.exists()) return [];

    final files = dir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.db'))
        .toList();

    files.sort(
      (a, b) => b.statSync().modified.compareTo(a.statSync().modified),
    );
    return files;
  }

  Future<bool> deleteBackup(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[BackupService] Delete failed: $e');
      }
      return false;
    }
  }
}

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(AppDatabase.instance);
});
