import 'database_helper.dart';
import '../../../domain/entities/audit_log.dart';

class AuditLocalDataSource {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<void> insertAuditLog(AuditLog log) async {
    final db = await _dbHelper.database;
    await db.insert('audit_logs', log.toJson());
  }

  Future<List<AuditLog>> getAllAuditLogs() async {
    final db = await _dbHelper.database;
    final maps = await db.query('audit_logs', orderBy: 'timestamp DESC');
    return maps.map((m) => AuditLog.fromJson(m)).toList();
  }

  Future<List<AuditLog>> getAuditLogsByUserId(String userId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'audit_logs',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'timestamp DESC',
    );
    return maps.map((m) => AuditLog.fromJson(m)).toList();
  }
}
