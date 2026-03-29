import 'package:sqflite/sqflite.dart';
import '../../data/datasources/local/database_helper.dart';

abstract class DataMigration {
  final int version;
  final String name;
  DataMigration({required this.version, required this.name});
  Future<void> up(DatabaseExecutor db);
  Future<void> down(DatabaseExecutor db);
}

class DataMigrationService {
  final List<DataMigration> _migrations = [];
  final DatabaseHelper _dbHelper;

  DataMigrationService({required DatabaseHelper dbHelper}) : _dbHelper = dbHelper {
    _registerMigrations();
  }

  void _registerMigrations() {
    // مثال: _migrations.add(MigrationV1());
    // يمكن إضافة الترقيات هنا
  }

  Future<void> migrate(int targetVersion) async {
    final db = await _dbHelper.database;
    final currentVersion = await _getCurrentVersion(db);
    if (currentVersion < targetVersion) {
      for (var migration in _migrations) {
        if (migration.version > currentVersion && migration.version <= targetVersion) {
          await db.transaction((txn) async {
            await migration.up(txn);
            await _setVersion(txn, migration.version);
          });
        }
      }
    } else if (currentVersion > targetVersion) {
      for (var migration in _migrations.reversed) {
        if (migration.version <= currentVersion && migration.version > targetVersion) {
          await db.transaction((txn) async {
            await migration.down(txn);
            await _setVersion(txn, migration.version - 1);
          });
        }
      }
    }
  }

  Future<int> _getCurrentVersion(DatabaseExecutor db) async {
    try {
      final result = await db.query('migrations');
      if (result.isEmpty) return 0;
      return result.first['version'] as int;
    } catch (e) {
      return 0;
    }
  }

  Future<void> _setVersion(DatabaseExecutor db, int version) async {
    await db.insert('migrations', {'version': version}, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
