import 'dart:convert';
import 'dart:io';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import '../core/utils/encryption.dart';
import '../core/utils/logger.dart';

/// خدمة النسخ الاحتياطي المشفر للبيانات المحلية
class SecureBackupService {
  final FlutterSecureStorage _storage;
  final EncryptionService _encryptionService;

  SecureBackupService({
    required FlutterSecureStorage storage,
    required EncryptionService encryptionService,
  })  : _storage = storage,
        _encryptionService = encryptionService;

  /// إنشاء نسخة احتياطية مشفرة
  Future<String?> createBackup(String userId, Map<String, dynamic> data) async {
    try {
      final key = await _storage.read(key: 'enc_key_$userId');
      if (key == null) throw Exception('Encryption key not found for user $userId');

      final jsonStr = jsonEncode(data);
      // تشفير البيانات باستخدام المفتاح
      final encrypted = _encryptionService.encrypt(jsonStr, key);
      
      final directory = await getApplicationDocumentsDirectory();
      final backupDir = Directory('${directory.path}/backups/$userId');
      if (!await backupDir.exists()) await backupDir.create(recursive: true);

      final fileName = 'backup_${DateTime.now().millisecondsSinceEpoch}.bak';
      final file = File('${backupDir.path}/$fileName');
      await file.writeAsString(encrypted);
      
      await _storage.write(key: 'last_backup_$userId', value: DateTime.now().toIso8601String());
      return file.path;
    } catch (e) {
      AppLogger.e('Backup creation failed', error: e);
      return null;
    }
  }

  /// استعادة نسخة احتياطية
  Future<Map<String, dynamic>?> restoreBackup(String userId, String filePath) async {
    try {
      final key = await _storage.read(key: 'enc_key_$userId');
      if (key == null) throw Exception('Encryption key not found for user $userId');

      final file = File(filePath);
      if (!await file.exists()) return null;

      final encrypted = await file.readAsString();
      // فك التشفير باستخدام المفتاح
      final decrypted = _encryptionService.decrypt(encrypted, key);
      if (decrypted == '***ERROR***') return null;
      
      return jsonDecode(decrypted) as Map<String, dynamic>;
    } catch (e) {
      AppLogger.e('Backup restoration failed', error: e);
      return null;
    }
  }
}
