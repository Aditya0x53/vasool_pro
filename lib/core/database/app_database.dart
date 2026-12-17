import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/utils/hash_utils.dart';
import 'package:vasool_pro/data/datasources/local/sample_data_seeder.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _init();
    return _db!;
  }

  Future<Database> _init() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.dbName);

    final db = await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );

    await _ensureColumnsExist(db);
    await SampleDataSeeder.seedIfEmpty(db);
    return db;
  }

  Future<void> _ensureColumnsExist(Database db) async {
    final migrations = [
      ('users', 'area_id', 'TEXT'),
      ('users', 'served_areas', 'TEXT'),
      ('audit_logs', 'updated_at', 'TEXT'),
      ('areas', 'collection_day', 'INTEGER DEFAULT 1'),
      ('areas', 'route_order', 'INTEGER DEFAULT 0'),
      ('customers', 'collection_day', 'INTEGER DEFAULT 1'),
      ('customers', 'stop_order', 'INTEGER DEFAULT 0'),
      ('collections', 'is_revoked', 'INTEGER DEFAULT 0'),
      ('collections', 'revoked_at', 'TEXT'),
      ('collections', 'revoked_by', 'TEXT'),
      ('collections', 'revoke_reason', 'TEXT'),
    ];

    for (final (table, column, definition) in migrations) {
      try {
        final tableInfo = await db.rawQuery('PRAGMA table_info($table)');
        final hasColumn = tableInfo.any((col) => col['name'] == column);
        if (!hasColumn) {
          await db.execute('ALTER TABLE $table ADD COLUMN $column $definition');
        }
      } catch (_) {
        // Ignored if table doesn't exist yet
      }
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        username TEXT UNIQUE NOT NULL,
        password_hash TEXT NOT NULL,
        name TEXT NOT NULL,
        phone TEXT,
        role TEXT NOT NULL,
        is_active INTEGER DEFAULT 1,
        area_id TEXT,
        served_areas TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        sync_status TEXT DEFAULT 'synced'
      )
    ''');

    await db.execute('''
      CREATE TABLE areas (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        collection_day INTEGER DEFAULT 1,
        route_order INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        sync_status TEXT DEFAULT 'synced'
      )
    ''');

    await db.execute('''
      CREATE TABLE collectors (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        assigned_area_ids TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        sync_status TEXT DEFAULT 'synced',
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE customers (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        father_name TEXT,
        phone TEXT NOT NULL,
        alt_phone TEXT,
        address TEXT,
        aadhar TEXT,
        area_id TEXT,
        collector_id TEXT,
        photo_path TEXT,
        notes TEXT,
        latitude REAL,
        longitude REAL,
        collection_day INTEGER DEFAULT 1,
        stop_order INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        sync_status TEXT DEFAULT 'synced',
        FOREIGN KEY (area_id) REFERENCES areas(id),
        FOREIGN KEY (collector_id) REFERENCES users(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE loans (
        id TEXT PRIMARY KEY,
        customer_id TEXT NOT NULL,
        loan_number TEXT UNIQUE NOT NULL,
        principal REAL NOT NULL,
        interest_rate REAL NOT NULL,
        duration_weeks INTEGER NOT NULL,
        processing_fee REAL DEFAULT 0,
        loan_date TEXT NOT NULL,
        total_repayment REAL NOT NULL,
        weekly_installment REAL NOT NULL,
        paid_amount REAL DEFAULT 0,
        status TEXT DEFAULT 'active',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        sync_status TEXT DEFAULT 'synced',
        FOREIGN KEY (customer_id) REFERENCES customers(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE installments (
        id TEXT PRIMARY KEY,
        loan_id TEXT NOT NULL,
        week_number INTEGER NOT NULL,
        due_date TEXT NOT NULL,
        amount REAL NOT NULL,
        paid_amount REAL DEFAULT 0,
        status TEXT DEFAULT 'pending',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        sync_status TEXT DEFAULT 'synced',
        FOREIGN KEY (loan_id) REFERENCES loans(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE collections (
        id TEXT PRIMARY KEY,
        customer_id TEXT NOT NULL,
        loan_id TEXT,
        installment_id TEXT,
        amount REAL NOT NULL,
        collection_date TEXT NOT NULL,
        collector_id TEXT,
        area_id TEXT,
        notes TEXT,
        receipt_number TEXT UNIQUE NOT NULL,
        penalty REAL DEFAULT 0,
        payment_type TEXT DEFAULT 'full',
        latitude REAL,
        longitude REAL,
        is_revoked INTEGER DEFAULT 0,
        revoked_at TEXT,
        revoked_by TEXT,
        revoke_reason TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        sync_status TEXT DEFAULT 'synced',
        FOREIGN KEY (customer_id) REFERENCES customers(id),
        FOREIGN KEY (loan_id) REFERENCES loans(id),
        FOREIGN KEY (installment_id) REFERENCES installments(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE expenses (
        id TEXT PRIMARY KEY,
        category TEXT NOT NULL,
        amount REAL NOT NULL,
        expense_date TEXT NOT NULL,
        notes TEXT,
        created_by TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        sync_status TEXT DEFAULT 'synced'
      )
    ''');

    await db.execute('''
      CREATE TABLE notifications (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        type TEXT NOT NULL,
        is_read INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        sync_status TEXT DEFAULT 'synced'
      )
    ''');

    await db.execute('''
      CREATE TABLE audit_logs (
        id TEXT PRIMARY KEY,
        action TEXT NOT NULL,
        entity_type TEXT NOT NULL,
        entity_id TEXT,
        user_id TEXT,
        details TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        sync_status TEXT DEFAULT 'synced'
      )
    ''');

    await db.execute('''
      CREATE TABLE documents (
        id TEXT PRIMARY KEY,
        customer_id TEXT NOT NULL,
        doc_type TEXT NOT NULL,
        file_path TEXT NOT NULL,
        created_at TEXT NOT NULL,
        sync_status TEXT DEFAULT 'synced',
        FOREIGN KEY (customer_id) REFERENCES customers(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE sync_queue (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        table_name TEXT NOT NULL,
        record_id TEXT NOT NULL,
        operation TEXT NOT NULL,
        payload TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await _createDefaultAdmin(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE users ADD COLUMN area_id TEXT');
      await db.execute('ALTER TABLE users ADD COLUMN served_areas TEXT');
    }
    if (oldVersion < 3) {
      await _ensureColumnsExist(db);
    }
  }

  Future<void> _createDefaultAdmin(Database db) async {
    final now = DateTime.now().toIso8601String();
    await db.insert('users', {
      'id': 'admin-001',
      'username': AppConstants.defaultAdminUsername,
      'password_hash': HashUtils.hashPassword(AppConstants.defaultAdminPassword),
      'name': 'நிர்வாகி',
      'phone': '9876543210',
      'role': 'admin',
      'is_active': 1,
      'created_at': now,
      'updated_at': now,
    });
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
