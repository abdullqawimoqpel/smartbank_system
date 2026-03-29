import 'package:sqflite/sqflite.dart';
import 'database_helper.dart';
import '../../../domain/entities/account_entity.dart';
import '../../../domain/entities/bank_account.dart';
import '../../../domain/entities/savings_account.dart';
import '../../../domain/entities/currency.dart';

/// مصدر البيانات المحلي للحسابات (جدول accounts)
class AccountLocalDataSource {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  /// الحصول على حساب بواسطة المعرف
  Future<AccountEntity?> getAccountById(String accountId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'accounts',
      where: 'id = ?',
      whereArgs: [accountId],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return _mapToAccount(maps.first);
  }

  /// الحصول على جميع حسابات مستخدم معين
  Future<List<AccountEntity>> getAccountsByUserId(String userId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'accounts',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'createdAt ASC',
    );
    return maps.map(_mapToAccount).toList();
  }

  /// إدراج حساب جديد
  Future<void> insertAccount(AccountEntity account, String userId) async {
    final db = await _dbHelper.database;
    await db.insert(
      'accounts',
      _accountToMap(account, userId),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// تحديث حساب موجود
  Future<void> updateAccount(AccountEntity account, String userId) async {
    final db = await _dbHelper.database;
    await db.update(
      'accounts',
      _accountToMap(account, userId),
      where: 'id = ?',
      whereArgs: [account.id],
    );
  }

  /// تحديث رصيد الحساب فقط (أسرع)
  Future<void> updateBalance(String accountId, int newBalance) async {
    final db = await _dbHelper.database;
    await db.update(
      'accounts',
      {'balance': newBalance},
      where: 'id = ?',
      whereArgs: [accountId],
    );
  }

  /// حذف حساب
  Future<void> deleteAccount(String accountId) async {
    final db = await _dbHelper.database;
    await db.delete(
      'accounts',
      where: 'id = ?',
      whereArgs: [accountId],
    );
  }

  /// تحويل AccountEntity إلى Map (مع تمرير userId)
  Map<String, dynamic> _accountToMap(AccountEntity account, String userId) {
    return {
      'id': account.id,
      'userId': userId,
      'ownerName': account.ownerName,
      'currency': account.currency.name,
      'createdAt': account.createdAt.toIso8601String(),
      'balance': account.balance,
      'accountType': account is SavingsAccount ? 'savings' : 'checking',
      'interestRate': account is SavingsAccount ? account.interestRate : 0.0,
    };
  }

  /// تحويل Map إلى AccountEntity
  AccountEntity _mapToAccount(Map<String, dynamic> map) {
    final currency = Currency.values.firstWhere(
      (c) => c.name == map['currency'],
      orElse: () => Currency.USD,
    );

    if (map['accountType'] == 'savings') {
      return SavingsAccount(
        id: map['id'],
        ownerName: map['ownerName'],
        currency: currency,
        createdAt: DateTime.parse(map['createdAt']),
        balance: map['balance'],
        interestRate: (map['interestRate'] as num?)?.toDouble() ?? 0.0,
      );
    } else {
      return BankAccount(
        id: map['id'],
        ownerName: map['ownerName'],
        currency: currency,
        createdAt: DateTime.parse(map['createdAt']),
        balance: map['balance'],
      );
    }
  }
}
