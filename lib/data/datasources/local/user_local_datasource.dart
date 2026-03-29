import 'package:sqflite/sqflite.dart';
import 'database_helper.dart';
import '../../../domain/entities/user.dart';

/// مصدر البيانات المحلي للمستخدمين (جدول users)
class UserLocalDataSource {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  /// الحصول على مستخدم بواسطة اسم المستخدم
  Future<User?> getUserByUsername(String username) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return _mapToUser(maps.first);
  }

  /// الحصول على مستخدم بواسطة المعرف
  Future<User?> getUserById(String userId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return _mapToUser(maps.first);
  }

  /// إدراج مستخدم جديد
  Future<void> insertUser(User user) async {
    final db = await _dbHelper.database;
    await db.insert(
      'users',
      _userToMap(user),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// تحديث بيانات مستخدم
  Future<void> updateUser(User user) async {
    final db = await _dbHelper.database;
    await db.update(
      'users',
      _userToMap(user),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  /// حذف مستخدم
  Future<void> deleteUser(String userId) async {
    final db = await _dbHelper.database;
    await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  /// الحصول على جميع المستخدمين
  Future<List<User>> getAllUsers() async {
    final db = await _dbHelper.database;
    final maps = await db.query('users', orderBy: 'username ASC');
    return maps.map(_mapToUser).toList();
  }

  /// تحديث وقت آخر تسجيل دخول
  Future<void> updateLastLogin(String userId) async {
    final db = await _dbHelper.database;
    await db.update(
      'users',
      {'lastLoginAt': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  /// تحديث حالة الحظر
  Future<void> updateBlockStatus(String userId, bool isBlocked) async {
    final db = await _dbHelper.database;
    await db.update(
      'users',
      {'isBlocked': isBlocked ? 1 : 0},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  /// تحديث عدد محاولات الدخول الفاشلة
  Future<void> updateFailedLoginCount(String userId, int count) async {
    final db = await _dbHelper.database;
    await db.update(
      'users',
      {'failedLoginCount': count},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  /// تحديث الصورة الرمزية
  Future<void> updateAvatar(String userId, String avatarUrl) async {
    final db = await _dbHelper.database;
    await db.update(
      'users',
      {'avatarUrl': avatarUrl},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  /// تحديث سر المصادقة الثنائية
  Future<void> updateTwoFactorSecret(String userId, String secret) async {
    final db = await _dbHelper.database;
    await db.update(
      'users',
      {'twoFactorSecret': secret},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  /// تحديث مستوى KYC للمستخدم
  Future<void> updateKYCLevel(String userId, int level) async {
    final db = await _dbHelper.database;
    await db.update(
      'users',
      {'kycLevel': level},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  /// تحديث دور المستخدم
  Future<void> updateRole(String userId, UserRole role) async {
    final db = await _dbHelper.database;
    await db.update(
      'users',
      {'role': role.index},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  /// تحويل كائن User إلى Map للتخزين
  Map<String, dynamic> _userToMap(User user) {
    return {
      'id': user.id,
      'username': user.username,
      'passwordHash': user.passwordHash,
      'passwordSalt': user.passwordSalt,
      'email': user.email,
      'twoFactorSecret': user.twoFactorSecret,
      'avatarUrl': user.avatarUrl,
      'role': user.role.index,
      'isBlocked': user.isBlocked ? 1 : 0,
      'failedLoginCount': user.failedLoginCount,
      'lastLoginAt': user.lastLoginAt?.toIso8601String(),
      'createdAt': user.createdAt.toIso8601String(),
    };
  }

  /// تحويل Map إلى كائن User
  User _mapToUser(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      username: map['username'],
      passwordHash: map['passwordHash'],
      passwordSalt: map['passwordSalt'] ?? '',
      email: map['email'],
      twoFactorSecret: map['twoFactorSecret'],
      avatarUrl: map['avatarUrl'],
      accounts: [], // سيتم تعبئتها لاحقاً بواسطة AccountLocalDataSource
      role: UserRole.values[map['role'] ?? 2],
      isBlocked: map['isBlocked'] == 1,
      failedLoginCount: map['failedLoginCount'] ?? 0,
      lastLoginAt: map['lastLoginAt'] != null ? DateTime.parse(map['lastLoginAt']) : null,
      createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt']) : DateTime.now(),
    );
  }
}
