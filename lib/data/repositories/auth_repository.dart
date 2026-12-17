import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/database/app_database.dart';
import 'package:vasool_pro/core/services/sync_service.dart';
import 'package:vasool_pro/core/utils/hash_utils.dart';
import 'package:vasool_pro/data/models/user_model.dart';

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

class AuthRepository {
  AuthRepository({
    required SyncService syncService,
    required SharedPreferences sharedPreferences,
    Box<dynamic>? pinBox,
  })  : _syncService = syncService,
        _prefs = sharedPreferences,
        _pinBox = pinBox;

  static const _currentUserIdKey = 'current_user_id';
  static const _pinHashKey = 'pin_hash';

  final SyncService _syncService;
  final SharedPreferences _prefs;
  final Box<dynamic>? _pinBox;

  Future<Database> get _db => AppDatabase.instance.database;

  Future<UserModel?> login(String username, String password) async {
    if (username.trim().isEmpty || password.isEmpty) {
      throw const AuthException('Username and password are required');
    }

    final db = await _db;
    final rows = await db.query(
      'users',
      where: 'username = ? AND is_active = 1',
      whereArgs: [username.trim()],
      limit: 1,
    );

    if (rows.isEmpty) return null;

    final user = UserModel.fromMap(rows.first);
    final hash = HashUtils.hashPassword(password);
    if (user.passwordHash != hash) return null;

    await setCurrentUser(user.id);
    return user;
  }

  Future<UserModel?> getCurrentUser() async {
    final userId = _prefs.getString(_currentUserIdKey);
    if (userId == null || userId.isEmpty) return null;

    final db = await _db;
    final rows = await db.query(
      'users',
      where: 'id = ? AND is_active = 1',
      whereArgs: [userId],
      limit: 1,
    );

    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  Future<void> setCurrentUser(String? userId) async {
    if (userId == null || userId.isEmpty) {
      await _prefs.remove(_currentUserIdKey);
      return;
    }
    await _prefs.setString(_currentUserIdKey, userId);
  }

  Future<void> logout() => setCurrentUser(null);

  Future<bool> verifyCurrentUserPassword(String password) async {
    final user = await getCurrentUser();
    if (user == null) return false;
    final hash = HashUtils.hashPassword(password);
    return user.passwordHash == hash;
  }

  Future<UserModel> createUser({
    required String username,
    required String password,
    required String name,
    String? phone,
    required UserRole role,
    String? areaId,
    List<String> servedAreas = const [],
  }) async {
    if (username.trim().isEmpty) {
      throw const AuthException('Username is required');
    }
    if (password.length < 6) {
      throw const AuthException('Password must be at least 6 characters');
    }
    if (name.trim().isEmpty) {
      throw const AuthException('Name is required');
    }

    final db = await _db;
    final existing = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username.trim()],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      throw AuthException('Username "$username" already exists');
    }

    final now = DateTime.now();
    final user = UserModel(
      id: IdGenerator.uuid(),
      username: username.trim(),
      passwordHash: HashUtils.hashPassword(password),
      name: name.trim(),
      phone: phone?.trim(),
      role: role,
      createdAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
      areaId: areaId,
      servedAreas: servedAreas,
    );

    await db.insert('users', user.toMap());
    await _syncService.markPending(db, 'users', user.id);
    await _syncService.enqueue(
      tableName: 'users',
      recordId: user.id,
      operation: 'insert',
      payload: user.toMap(),
    );

    return user;
  }

  Future<UserModel?> getUserById(String id) async {
    final db = await _db;
    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  Future<List<UserModel>> getAllUsers({UserRole? role}) async {
    final db = await _db;
    final rows = role == null
        ? await db.query('users', orderBy: 'name ASC')
        : await db.query(
            'users',
            where: 'role = ?',
            whereArgs: [role.value],
            orderBy: 'name ASC',
          );
    return rows.map(UserModel.fromMap).toList();
  }

  Future<bool> verifyPin(String pin) async {
    if (pin.isEmpty) return false;

    final storedHash = _readPinHash();
    if (storedHash == null || storedHash.isEmpty) return false;

    return storedHash == HashUtils.hashPassword(pin);
  }

  Future<void> setPin(String pin) async {
    if (pin.length < 4 || pin.length > 6) {
      throw const AuthException('PIN must be 4 to 6 digits');
    }
    if (!RegExp(r'^\d+$').hasMatch(pin)) {
      throw const AuthException('PIN must contain only digits');
    }

    final hash = HashUtils.hashPassword(pin);
    await _writePinHash(hash);
  }

  Future<void> clearPin() async {
    await _writePinHash(null);
  }

  bool get isPinSet {
    final hash = _readPinHash();
    return hash != null && hash.isNotEmpty;
  }

  String? _readPinHash() {
    if (_pinBox != null) {
      return _pinBox.get(_pinHashKey) as String?;
    }
    return _prefs.getString(_pinHashKey);
  }

  Future<void> _writePinHash(String? hash) async {
    if (_pinBox != null) {
      if (hash == null) {
        await _pinBox.delete(_pinHashKey);
      } else {
        await _pinBox.put(_pinHashKey, hash);
      }
      return;
    }

    if (hash == null) {
      await _prefs.remove(_pinHashKey);
    } else {
      await _prefs.setString(_pinHashKey, hash);
    }
  }
}