import 'package:sqflite/sqflite.dart' as sqf;
import 'database_helper.dart';
import '../../../domain/entities/transaction.dart';

/// مصدر البيانات المحلي للمعاملات (جدول transactions)
class TransactionLocalDataSource {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  /// إدراج معاملة جديدة
  Future<void> insertTransaction(Transaction transaction) async {
    final db = await _dbHelper.database;
    await (db as sqf.Database).insert('transactions', _transactionToMap(transaction));
  }

  /// الحصول على معاملات حساب معين (مع دعم الترقيم)
  Future<List<Transaction>> getTransactionsByAccountId(
    String accountId, {
    int limit = 50,
    int offset = 0,
  }) async {
    final db = await _dbHelper.database;
    final maps = await (db as sqf.Database).query(
      'transactions',
      where: 'accountId = ?',
      whereArgs: [accountId],
      orderBy: 'timestamp DESC',
      limit: limit,
      offset: offset,
    );
    return maps.map(_mapToTransaction).toList();
  }

  /// الحصول على معاملات لعدة حسابات دفعة واحدة (لتجنب N+1)
  Future<Map<String, List<Transaction>>> getTransactionsForAccounts(
    List<String> accountIds,
  ) async {
    if (accountIds.isEmpty) return {};
    final db = await _dbHelper.database;
    final placeholders = List.filled(accountIds.length, '?').join(',');
    final maps = await db.rawQuery('''
      SELECT * FROM transactions 
      WHERE accountId IN ($placeholders) 
      ORDER BY timestamp DESC
    ''', accountIds);

    final Map<String, List<Transaction>> result = {};
    for (var map in maps) {
      final accountId = map['accountId'] as String;
      result.putIfAbsent(accountId, () => []).add(_mapToTransaction(map));
    }
    return result;
  }

  /// تنفيذ عملية تحويل مالي (مع معاملة قاعدة بيانات)
  Future<void> performTransfer({
    required String fromAccountId,
    required String toAccountId,
    required int amount,
    required String description,
    double? latitude,
    double? longitude,
    String? locationAddress,
  }) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      // 1. التحقق من كفاية الرصيد في الحساب المصدر
      final fromAccount = await txn.query(
        'accounts',
        where: 'id = ?',
        whereArgs: [fromAccountId],
      );
      if (fromAccount.isEmpty) throw Exception('Source account not found');
      final balance = fromAccount.first['balance'] as int? ?? 0;
      if (balance < amount) {
        throw Exception('Insufficient balance');
      }

      // 2. خصم من المصدر
      await txn.rawUpdate(
        'UPDATE accounts SET balance = balance - ? WHERE id = ?',
        [amount, fromAccountId],
      );

      // 3. إضافة للوجهة
      await txn.rawUpdate(
        'UPDATE accounts SET balance = balance + ? WHERE id = ?',
        [amount, toAccountId],
      );

      // 4. تسجيل معاملات المصدر والوجهة
      final now = DateTime.now().toIso8601String();

      // معاملة المصدر (سحب)
      await txn.insert('transactions', {
        'accountId': fromAccountId,
        'amount': -amount,
        'type': 'transfer',
        'description': 'Transfer to $toAccountId: $description',
        'latitude': latitude,
        'longitude': longitude,
        'locationAddress': locationAddress,
        'timestamp': now,
        'synced': 0,
      });

      // معاملة الوجهة (إيداع)
      await txn.insert('transactions', {
        'accountId': toAccountId,
        'amount': amount,
        'type': 'transfer',
        'description': 'Transfer from $fromAccountId: $description',
        'latitude': latitude,
        'longitude': longitude,
        'locationAddress': locationAddress,
        'timestamp': now,
        'synced': 0,
      });
    });
  }

  /// تعليم معاملة بأنها تمت مزامنتها مع السحابة
  Future<void> markAsSynced(int transactionId) async {
    final db = await _dbHelper.database;
    await db.update(
      'transactions',
      {'synced': 1},
      where: 'id = ?',
      whereArgs: [transactionId],
    );
  }

  /// الحصول على إجمالي عدد المعاملات في النظام
  Future<int> getAllTransactionsCount() async {
    final db = await _dbHelper.database;
    final result = await (db as sqf.Database).rawQuery('SELECT COUNT(*) FROM transactions');
    return sqf.Sqflite.firstIntValue(result) ?? 0;
  }

  /// الحصول على جميع معاملات النظام (للمدققين أو المشرفين)
  Future<List<Transaction>> getAllSystemTransactions({int limit = 50}) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'transactions',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return maps.map(_mapToTransaction).toList();
  }

  /// الحصول على جميع المعاملات غير المتزامنة
  Future<List<Transaction>> getUnsyncedTransactions() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'transactions',
      where: 'synced = 0',
      orderBy: 'timestamp ASC',
    );
    return maps.map(_mapToTransaction).toList();
  }

  /// تحويل Transaction إلى Map للتخزين
  Map<String, dynamic> _transactionToMap(Transaction t) {
    return {
      'accountId': t.accountId,
      'amount': t.amount,
      'type': t.type,
      'categoryId': t.categoryId,
      'description': t.description,
      'latitude': t.latitude,
      'longitude': t.longitude,
      'locationAddress': t.locationAddress,
      'timestamp': t.timestamp.toIso8601String(),
      'synced': t.synced ? 1 : 0,
    };
  }

  /// تحويل Map إلى Transaction
  Transaction _mapToTransaction(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'],
      accountId: map['accountId'],
      amount: map['amount'],
      type: map['type'],
      categoryId: map['categoryId'],
      description: map['description'],
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      locationAddress: map['locationAddress'],
      timestamp: DateTime.parse(map['timestamp']),
      synced: map['synced'] == 1,
    );
  }
}
