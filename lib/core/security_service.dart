import 'dart:math';
import 'dart:convert';
import 'package:bcrypt/bcrypt.dart';

class SecurityService {
  static final Random _random = Random.secure();

  /// توليد salt عشوائي بقوة عالية (16 بايت)
  static String generateSalt() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    return base64Url.encode(bytes);
  }

  /// تشفير كلمة المرور باستخدام bcrypt (مع salt مدمج)
  static String hashPassword(String password) {
    // bcrypt يولد salt داخلياً ويضمنه في الناتج
    return BCrypt.hashpw(password, BCrypt.gensalt());
  }

  /// التحقق من كلمة المرور مع bcrypt
  static bool verifyPassword(String password, String hash) {
    return BCrypt.checkpw(password, hash);
  }

  /// تشفير بيانات حساسة باستخدام AES (مثال لرقم البطاقة)
  static String encryptSensitiveData(String data, String key) {
    // هنا يمكن استخدام AES من مكتبة `encrypt`
    // سنتركها كمثال، يمكن تطبيقها لاحقاً
    return data; // placeholder
  }

  /// فك تشفير البيانات الحساسة
  static String decryptSensitiveData(String encryptedData, String key) {
    return encryptedData; // placeholder
  }
}
