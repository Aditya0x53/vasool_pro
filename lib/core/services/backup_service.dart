import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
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
      // Flush WAL journal so all committed data is inside the .db file.
      try {
        final db = await _database.database;
        await db.rawQuery('PRAGMA wal_checkpoint(TRUNCATE)');
      } catch (_) {}

      final sourcePath = await _databasePath();
      final sourceFile = File(sourcePath);

      if (!await sourceFile.exists()) {
        return BackupResult.failure('Database file not found.');
      }

      final now = DateTime.now();
      final stamp =
          '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}';
      final backupName =
          fileName ?? '${AppConstants.dbName.replaceAll('.db', '')}_$stamp.db';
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

  /// Creates a backup and opens the system share sheet so the user can send it
  /// via WhatsApp, Google Drive, Email, or save to another device.
  Future<BackupResult> exportAndShareDatabase() async {
    final result = await exportDatabase();
    if (!result.success || result.filePath == null) {
      return result;
    }

    try {
      await Share.shareXFiles(
        [XFile(result.filePath!)],
        subject: 'VASOOL PRO Backup',
        text: 'VASOOL PRO Database Backup (.db)',
      );
      return result;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[BackupService] Share failed: $e');
      }
      return BackupResult.failure('Backup created, but sharing failed: $e');
    }
  }

  /// Opens the system file picker so the user can choose a .db backup file
  /// from Downloads, WhatsApp, or Google Drive.
  Future<String?> pickBackupFile() async {
    final picked = await FilePicker.pickFiles(
      type: FileType.any,
      allowMultiple: false,
    );
    return picked?.files.single.path;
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

      // Remove stale WAL/SHM journals before overwriting the live database.
      for (final suffix in ['-wal', '-shm']) {
        final journal = File('$destinationPath$suffix');
        if (await journal.exists()) {
          await journal.delete();
        }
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
