import 'dart:convert';
import 'dart:math';
import 'package:otp/otp.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../core/utils/logger.dart';

/// خدمة المصادقة الثنائية (2FA) باستخدام TOTP.
class TwoFactorAuthService {
  static const int _codeLength = 6;
  static const int _codeInterval = 30;

  final FlutterSecureStorage _storage;

  TwoFactorAuthService({FlutterSecureStorage? storage})
      : _storage = storage ?? FlutterSecureStorage();

  static String generateSecret() {
    final random = Random.secure();
    const base32Chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
    String secret = '';
    for (int i = 0; i < 16; i++) {
      secret += base32Chars[random.nextInt(32)];
    }
    return secret;
  }

  /// توليد رمز QR للمسح (لـ Google Authenticator).
  static String generateQRCodeUrl({
    required String secret,
    required String accountName,
    required String issuer,
  }) {
    return 'otpauth://totp/$issuer:$accountName?secret=$secret&issuer=$issuer&digits=$_codeLength&period=$_codeInterval';
  }

  /// التحقق من الرمز المدخل.
  static bool verifyCode(String secret, String code) {
    return OTP.constantTimeVerification(
      OTP.generateTOTPCodeString(
        secret,
        DateTime.now().millisecondsSinceEpoch,
        interval: _codeInterval,
        length: _codeLength,
      ),
      code,
    );
  }

  /// تخزين سر 2FA للمستخدم.
  Future<void> storeSecret(String userId, String secret) async {
    await _storage.write(key: '2fa_$userId', value: secret);
  }

  /// استرجاع سر 2FA للمستخدم.
  Future<String?> getSecret(String userId) async {
    return await _storage.read(key: '2fa_$userId');
  }

  /// التحقق من رمز المستخدم باستخدام السر المخزن.
  Future<bool> verifyCodeForUser(String userId, String code) async {
    final secret = await getSecret(userId);
    if (secret == null) return false;
    return verifyCode(secret, code);
  }

  /// إلغاء تفعيل 2FA للمستخدم.
  Future<void> disable2FA(String userId) async {
    await _storage.delete(key: '2fa_$userId');
  }

  /// توليد رموز احتياطية (8 أرقام).
  static List<String> generateBackupCodes({int count = 8}) {
    final codes = <String>[];
    final random = Random.secure();
    for (int i = 0; i < count; i++) {
      final code = List.generate(8, (_) => random.nextInt(10)).join();
      codes.add(code);
    }
    return codes;
  }

  /// تخزين الرموز الاحتياطية (مشفرة).
  Future<void> storeBackupCodes(String userId, List<String> codes) async {
    final hashed = codes.map((c) => _hashBackupCode(c)).toList();
    await _storage.write(key: '2fa_backup_$userId', value: jsonEncode(hashed));
  }

  /// التحقق من رمز احتياطي.
  Future<bool> verifyBackupCode(String userId, String code) async {
    final stored = await _storage.read(key: '2fa_backup_$userId');
    if (stored == null) return false;

    final hashedCodes = jsonDecode(stored) as List;
    final hashed = _hashBackupCode(code);

    if (hashedCodes.contains(hashed)) {
      // إزالة الرمز المستخدم
      hashedCodes.remove(hashed);
      await _storage.write(
          key: '2fa_backup_$userId', value: jsonEncode(hashedCodes));
      return true;
    }
    return false;
  }

  static String _hashBackupCode(String code) {
    return sha256.convert(utf8.encode(code)).toString();
  }
}
