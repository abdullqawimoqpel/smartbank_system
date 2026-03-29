import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class EncryptionService {
  static final _random = Random.secure();
  static final _storage = const FlutterSecureStorage();

  static String generateSalt() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    return base64Url.encode(bytes);
  }

  static String hashPassword(String password, String salt) {
    final bytes = utf8.encode(password + salt);
    return sha256.convert(bytes).toString();
  }

  static bool verifyPassword(String password, String salt, String hash) {
    return hashPassword(password, salt) == hash;
  }

  static Future<void> storeEncryptionKey(String userId, String key) async {
    await _storage.write(key: 'enc_key_$userId', value: key);
  }

  static Future<String?> getEncryptionKey(String userId) async {
    return await _storage.read(key: 'enc_key_$userId');
  }

  // Simplified encryption for demonstration – use AES in production
  static String encryptStatic(String plainText, String key) {
    final combined = '$plainText:$key';
    return base64Url.encode(utf8.encode(combined));
  }

  static String decryptStatic(String cipherText, String key) {
    try {
      final decoded = utf8.decode(base64Url.decode(cipherText));
      final parts = decoded.split(':$key');
      return parts.first;
    } catch (e) {
      return '***ERROR***';
    }
  }

  // Instance methods for DI
  String encrypt(String plainText, String key) => EncryptionService.encryptStatic(plainText, key);
  String decrypt(String cipherText, String key) => EncryptionService.decryptStatic(cipherText, key);
}
