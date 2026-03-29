import 'package:sqflite/sqflite.dart';
import 'database_helper.dart';
import '../../../domain/entities/sync_item.dart';

/// مصدر البيانات المحلي لقائمة انتظار المزامنة (جدول sync_queue)
class SyncLocalDataSource {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  /// إضافة عنصر إلى قائمة الانتظار
  Future<void> addToQueue(SyncItem item) async {
    final db = await _dbHelper.database;
    await db.insert('sync_queue', item.toMap());
  }

  /// الحصول على جميع العناصر المعلقة (مرتبة حسب الأقدم)
  Future<List<SyncItem>> getPendingItems() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'sync_queue',
      orderBy: 'createdAt ASC',
    );
    return maps.map((m) => SyncItem.fromMap(m)).toList();
  }

  /// الحصول على العناصر التي تجاوزت عدد المحاولات المسموح
  Future<List<SyncItem>> getFailedItems({int maxRetries = 5}) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'sync_queue',
      where: 'retryCount >= ?',
      whereArgs: [maxRetries],
      orderBy: 'createdAt ASC',
    );
    return maps.map((m) => SyncItem.fromMap(m)).toList();
  }

  /// زيادة عدد محاولات إعادة المزامنة لعنصر معين
  Future<void> incrementRetry(int id) async {
    final db = await _dbHelper.database;
    await db.rawUpdate(
      'UPDATE sync_queue SET retryCount = retryCount + 1 WHERE id = ?',
      [id],
    );
  }

  /// حذف عنصر من قائمة الانتظار بعد نجاح المزامنة
  Future<void> removeFromQueue(int id) async {
    final db = await _dbHelper.database;
    await db.delete(
      'sync_queue',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// تنظيف العناصر القديمة (أكثر من olderThan)
  Future<void> clearOldItems({Duration olderThan = const Duration(days: 7)}) async {
    final cutoff = DateTime.now().subtract(olderThan).toIso8601String();
    final db = await _dbHelper.database;
    await db.delete(
      'sync_queue',
      where: 'createdAt < ?',
      whereArgs: [cutoff],
    );
  }

  /// الحصول على عدد العناصر المعلقة
  Future<int> getPendingCount() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM sync_queue');
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
