import 'database_helper.dart';
import '../../../domain/entities/fraud_alert.dart';

class FraudLocalDataSource {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<void> insertFraudAlert(FraudAlert alert) async {
    final db = await _dbHelper.database;
    final map = alert.toJson();
    map.remove('id'); // id is auto-increment
    await db.insert('fraud_alerts', map);
  }

  Future<List<FraudAlert>> getAllFraudAlerts() async {
    final db = await _dbHelper.database;
    final maps = await db.query('fraud_alerts', orderBy: 'timestamp DESC');
    return maps.map((m) => FraudAlert.fromJson(m)).toList();
  }

  Future<List<FraudAlert>> getUnresolvedAlerts() async {
    final db = await _dbHelper.database;
    final maps = await db.query('fraud_alerts', where: 'isResolved = 0', orderBy: 'timestamp DESC');
    return maps.map((m) => FraudAlert.fromJson(m)).toList();
  }

  Future<void> resolveFraudAlert(int alertId) async {
    final db = await _dbHelper.database;
    await db.update(
      'fraud_alerts',
      {'isResolved': 1, 'resolvedAt': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [alertId],
    );
  }
}
