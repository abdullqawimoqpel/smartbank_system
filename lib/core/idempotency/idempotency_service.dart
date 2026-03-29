import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class IdempotencyService {
  final FlutterSecureStorage _storage;
  final Duration _ttl;

  IdempotencyService({required FlutterSecureStorage storage, Duration ttl = const Duration(hours: 24)})
      : _storage = storage,
        _ttl = ttl;

  Future<bool> isProcessed(String idempotencyKey) async {
    final processed = await _storage.read(key: 'idempotency_keys');
    if (processed == null) return false;
    final keys = jsonDecode(processed) as Map<String, dynamic>;
    return keys.containsKey(idempotencyKey);
  }

  Future<void> markProcessed(String idempotencyKey) async {
    final processed = await _storage.read(key: 'idempotency_keys');
    final Map<String, dynamic> keys = processed != null ? jsonDecode(processed) : {};
    keys[idempotencyKey] = DateTime.now().toIso8601String();

    final now = DateTime.now();
    keys.removeWhere((_, value) {
      final date = DateTime.parse(value);
      return now.difference(date) > _ttl;
    });

    await _storage.write(key: 'idempotency_keys', value: jsonEncode(keys));
  }

  Future<T> execute<T>(String idempotencyKey, Future<T> Function() operation) async {
    if (await isProcessed(idempotencyKey)) {
      throw IdempotencyException('Operation already processed');
    }
    final result = await operation();
    await markProcessed(idempotencyKey);
    return result;
  }
}

class IdempotencyException implements Exception {
  final String message;
  IdempotencyException(this.message);
}
