import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class KeyManager {
  static final KeyManager _instance = KeyManager._internal();
  factory KeyManager() => _instance;
  KeyManager._internal();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<String?> getEncryptionKey(String userId) async {
    return await _storage.read(key: 'encryption_key_$userId');
  }

  Future<void> setEncryptionKey(String userId, String key) async {
    await _storage.write(key: 'encryption_key_$userId', value: key);
  }

  Future<void> deleteEncryptionKey(String userId) async {
    await _storage.delete(key: 'encryption_key_$userId');
  }
}
