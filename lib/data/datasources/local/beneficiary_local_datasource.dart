import 'database_helper.dart';
import '../../../domain/entities/beneficiary.dart';

class BeneficiaryLocalDataSource {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<void> insertBeneficiary(Beneficiary beneficiary) async {
    final db = await _dbHelper.database;
    await db.insert('beneficiaries', beneficiary.toJson());
  }

  Future<List<Beneficiary>> getBeneficiariesByUserId(String userId) async {
    final db = await _dbHelper.database;
    final maps = await db.query('beneficiaries', where: 'userId = ?', whereArgs: [userId], orderBy: 'createdAt DESC');
    return maps.map((m) => Beneficiary.fromJson(m)).toList();
  }

  Future<void> deleteBeneficiary(String beneficiaryId) async {
    final db = await _dbHelper.database;
    await db.delete('beneficiaries', where: 'id = ?', whereArgs: [beneficiaryId]);
  }

  Future<void> removeBeneficiaryByTarget(String userId, String targetUserId) async {
    final db = await _dbHelper.database;
    await db.delete('beneficiaries', where: 'userId = ? AND targetUserId = ?', whereArgs: [userId, targetUserId]);
  }

  Future<bool> isBeneficiary(String userId, String targetUserId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'beneficiaries',
      where: 'userId = ? AND targetUserId = ?',
      whereArgs: [userId, targetUserId],
      limit: 1,
    );
    return maps.isNotEmpty;
  }
}
