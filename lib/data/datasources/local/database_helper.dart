import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../../core/security_service.dart';

/// مدير قاعدة البيانات المحلية (SQLite) - النسخة الموحدة (v10)
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;
  static Future<Database>? _dbFuture;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _dbFuture ??= _initDb();
    _database = await _dbFuture!;
    return _database!;
  }

  Future<Database> _initDb() async {
    String dbPath;
    try {
      dbPath = await getDatabasesPath();
    } catch (_) {
      dbPath = Directory.current.path;
    }
    final path = join(dbPath, 'smart_bank_pro.db');

    final db = await openDatabase(
      path,
      version: 10,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _onCreate(db, version);
      },
      onUpgrade: _onUpgrade,
    );

    await _ensureAdminExists(db);
    return db;
  }

  Future<void> _ensureAdminExists(Database db) async {
    final List<Map<String, dynamic>> admins = await db.query(
      'users',
      where: 'role = ?',
      whereArgs: [0],
      limit: 1,
    );
    if (admins.isEmpty) {
      await db.transaction((txn) async {
        const defaultPassword = 'Admin@123';
        final passwordHash = SecurityService.hashPassword(defaultPassword);

        final adminId = 'admin_${DateTime.now().millisecondsSinceEpoch}';
        await txn.insert('users', {
          'id': adminId,
          'username': 'admin',
          'passwordHash': passwordHash,
          'passwordSalt': '',
          'email': 'admin@smartbank.local',
          'role': 0,
          'isBlocked': 0,
          'failedLoginCount': 0,
          'createdAt': DateTime.now().toIso8601String(),
        });

        await txn.insert('accounts', {
          'id': 'admin_acc_${DateTime.now().millisecondsSinceEpoch}',
          'userId': adminId,
          'ownerName': 'System Administrator',
          'currency': 'USD',
          'createdAt': DateTime.now().toIso8601String(),
          'balance': 0,
          'accountType': 'checking',
        });
      });
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        username TEXT UNIQUE NOT NULL,
        passwordHash TEXT NOT NULL,
        passwordSalt TEXT DEFAULT '',
        email TEXT NOT NULL,
        twoFactorSecret TEXT,
        avatarUrl TEXT,
        role INTEGER NOT NULL DEFAULT 2,
        isBlocked INTEGER NOT NULL DEFAULT 0,
        failedLoginCount INTEGER NOT NULL DEFAULT 0,
        lastLoginAt TEXT,
        createdAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    await db.execute('''
      CREATE TABLE accounts (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        ownerName TEXT NOT NULL,
        currency TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        balance INTEGER NOT NULL DEFAULT 0,
        interestRate REAL,
        accountType TEXT NOT NULL CHECK(accountType IN ('checking', 'savings')),
        FOREIGN KEY (userId) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        accountId TEXT NOT NULL,
        amount INTEGER NOT NULL,
        type TEXT NOT NULL CHECK(type IN ('deposit', 'withdraw', 'transfer')),
        categoryId TEXT,
        description TEXT,
        latitude REAL,
        longitude REAL,
        locationAddress TEXT,
        timestamp TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
        synced INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (accountId) REFERENCES accounts(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE virtual_cards (
        id TEXT PRIMARY KEY,
        accountId TEXT NOT NULL,
        cardNumber TEXT NOT NULL,
        cvv TEXT NOT NULL,
        expiryDate TEXT NOT NULL,
        cardHolderName TEXT NOT NULL,
        status TEXT NOT NULL CHECK(status IN ('active', 'frozen', 'expired')),
        colorIndex INTEGER,
        pin TEXT NOT NULL,
        encryptionKeyId TEXT,
        createdAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (accountId) REFERENCES accounts(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE beneficiaries (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        targetUserId TEXT NOT NULL,
        nickname TEXT,
        createdAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (userId) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (targetUserId) REFERENCES users(id) ON DELETE CASCADE,
        UNIQUE(userId, targetUserId)
      )
    ''');

    await db.execute('''
       CREATE TABLE audit_logs (
         id TEXT PRIMARY KEY,
         timestamp TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
         userId TEXT NOT NULL,
         adminId TEXT,
         action INTEGER NOT NULL,
         details TEXT,
         ipAddress TEXT NOT NULL DEFAULT '127.0.0.1',
         deviceInfo TEXT,
         FOREIGN KEY (userId) REFERENCES users(id) ON DELETE CASCADE
       )
    ''');

    await db.execute('''
      CREATE TABLE fraud_alerts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        accountId TEXT NOT NULL,
        reason TEXT NOT NULL,
        amount REAL,
        latitude REAL,
        longitude REAL,
        timestamp TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
        isResolved INTEGER NOT NULL DEFAULT 0,
        resolvedAt TEXT,
        FOREIGN KEY (accountId) REFERENCES accounts(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE sync_queue (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        entityType TEXT NOT NULL,
        entityId TEXT NOT NULL,
        operation TEXT NOT NULL CHECK(operation IN ('insert', 'update', 'delete')),
        data TEXT NOT NULL,
        createdAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
        retryCount INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('CREATE INDEX idx_transactions_accountId ON transactions(accountId)');
    await db.execute('CREATE INDEX idx_transactions_timestamp ON transactions(timestamp)');
    await db.execute('CREATE INDEX idx_virtual_cards_accountId ON virtual_cards(accountId)');
    await db.execute('CREATE INDEX idx_beneficiaries_userId ON beneficiaries(userId)');
    await db.execute('CREATE INDEX idx_audit_logs_userId ON audit_logs(userId)');
    await db.execute('CREATE INDEX idx_fraud_alerts_accountId ON fraud_alerts(accountId)');
    await db.execute('CREATE INDEX idx_sync_queue_createdAt ON sync_queue(createdAt)');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 10) {
      // Logic for version 10 upgrade (restructuring audit_logs, updating schema)
      await db.execute('DROP TABLE IF EXISTS audit_logs');
      await db.execute('''
        CREATE TABLE audit_logs (
          id TEXT PRIMARY KEY,
          timestamp TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
          userId TEXT NOT NULL,
          adminId TEXT,
          action INTEGER NOT NULL,
          details TEXT,
          ipAddress TEXT NOT NULL DEFAULT '127.0.0.1',
          deviceInfo TEXT
        )
      ''');
      await db.execute('CREATE INDEX IF NOT EXISTS idx_audit_logs_userId ON audit_logs(userId)');

      try {
        await db.execute('ALTER TABLE users ADD COLUMN passwordSalt TEXT DEFAULT ""');
      } catch (_) {}

      try {
        await db.execute('ALTER TABLE fraud_alerts ADD COLUMN latitude REAL');
        await db.execute('ALTER TABLE fraud_alerts ADD COLUMN longitude REAL');
        await db.execute('ALTER TABLE fraud_alerts ADD COLUMN resolvedAt TEXT');
      } catch (_) {}

      try {
        await db.execute('ALTER TABLE beneficiaries ADD COLUMN nickname TEXT');
      } catch (_) {}
    }
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
      _dbFuture = null;
    }
  }
}
