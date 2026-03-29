import 'package:sqflite/sqflite.dart';
import 'database_helper.dart';
import '../../../domain/entities/virtual_card.dart';

/// مصدر البيانات المحلي للبطاقات الافتراضية (جدول virtual_cards)
class CardLocalDataSource {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  /// إدراج بطاقة جديدة
  Future<void> insertCard(VirtualCard card) async {
    final db = await _dbHelper.database;
    await db.insert(
      'virtual_cards',
      _cardToMap(card),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// الحصول على بطاقة بواسطة المعرف
  Future<VirtualCard?> getCardById(String cardId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'virtual_cards',
      where: 'id = ?',
      whereArgs: [cardId],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return _mapToCard(maps.first);
  }

  /// الحصول على جميع بطاقات حساب معين
  Future<List<VirtualCard>> getCardsByAccountId(String accountId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'virtual_cards',
      where: 'accountId = ?',
      whereArgs: [accountId],
      orderBy: 'createdAt DESC',
    );
    return maps.map(_mapToCard).toList();
  }

  /// تحديث حالة البطاقة (تجميد/تفعيل)
  Future<void> updateCardStatus(String cardId, String status) async {
    final db = await _dbHelper.database;
    await db.update(
      'virtual_cards',
      {'status': status},
      where: 'id = ?',
      whereArgs: [cardId],
    );
  }

  /// تحديث PIN البطاقة (يتم استقباله مشفراً)
  Future<void> updateCardPin(String cardId, String encryptedPin) async {
    final db = await _dbHelper.database;
    await db.update(
      'virtual_cards',
      {'pin': encryptedPin},
      where: 'id = ?',
      whereArgs: [cardId],
    );
  }

  /// حذف بطاقة
  Future<void> deleteCard(String cardId) async {
    final db = await _dbHelper.database;
    await db.delete(
      'virtual_cards',
      where: 'id = ?',
      whereArgs: [cardId],
    );
  }

  /// تحويل VirtualCard إلى Map
  Map<String, dynamic> _cardToMap(VirtualCard card) {
    return {
      'id': card.id,
      'accountId': card.accountId,
      'cardNumber': card.cardNumber,
      'cvv': card.cvv,
      'expiryDate': card.expiryDate,
      'cardHolderName': card.cardHolderName,
      'status': card.status,
      'colorIndex': card.colorIndex,
      'pin': card.pin,
      'createdAt': card.createdAt.toIso8601String(),
    };
  }

  /// تحويل Map إلى VirtualCard
  VirtualCard _mapToCard(Map<String, dynamic> map) {
    return VirtualCard(
      id: map['id'],
      accountId: map['accountId'],
      cardNumber: map['cardNumber'],
      cvv: map['cvv'],
      expiryDate: map['expiryDate'],
      cardHolderName: map['cardHolderName'],
      status: map['status'],
      colorIndex: map['colorIndex'] ?? 0,
      pin: map['pin'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
