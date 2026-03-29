//import '../core/utils/logger.dart';
//
///// مدير التخزين المؤقت (محاكاة)
//class CacheManager {
//  final Map<String, dynamic> _cache = {};
//  final Map<String, DateTime> _expiry = {};
//
//  Future<void> setWithExpiry(String key, dynamic value, {required Duration expiry}) async {
//    _cache[key] = value;
//    _expiry[key] = DateTime.now().add(expiry);
//    AppLogger.i('CACHE: Set $key with expiry ${expiry.inMinutes} mins');
//  }
//
//  dynamic get(String key) {
//    if (_cache.containsKey(key)) {
//      if (_expiry[key]!.isAfter(DateTime.now())) {
//        return _cache[key];
//      } else {
//        _cache.remove(key);
//        _expiry.remove(key);
//      }
//    }
//    return null;
//  }
//
//  void clear() {
//    _cache.clear();
//    _expiry.clear();
//  }
//}


import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// مدير التخزين المؤقت (Cache) مع دعم الذاكرة والتخزين الدائم.
class CacheManager {
  static final CacheManager _instance = CacheManager._internal();
  factory CacheManager() => _instance;
  CacheManager._internal();

  final Map<String, CacheEntry> _memoryCache = {};
  final Duration _defaultExpiry = const Duration(hours: 1);

  // ===================== Memory Cache =====================

  /// تخزين قيمة في الذاكرة مع صلاحية اختيارية.
  void setInMemory(String key, dynamic value, {Duration? expiry}) {
    _memoryCache[key] = CacheEntry(
      value: value,
      expiry: DateTime.now().add(expiry ?? _defaultExpiry),
    );
  }

  /// استرجاع قيمة من الذاكرة.
  T? getFromMemory<T>(String key) {
    final entry = _memoryCache[key];
    if (entry == null) return null;

    if (entry.isExpired) {
      _memoryCache.remove(key);
      return null;
    }
    return entry.value as T?;
  }

  /// حذف قيمة من الذاكرة.
  void removeFromMemory(String key) {
    _memoryCache.remove(key);
  }

  /// مسح الذاكرة بالكامل.
  void clearMemory() {
    _memoryCache.clear();
  }

  // ===================== Persistent Cache (SharedPreferences) =====================

  /// تخزين قيمة بشكل دائم (SharedPreferences).
  Future<void> setPersistent(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();

    if (value is String) {
      await prefs.setString(key, value);
    } else if (value is int) {
      await prefs.setInt(key, value);
    } else if (value is double) {
      await prefs.setDouble(key, value);
    } else if (value is bool) {
      await prefs.setBool(key, value);
    } else {
      await prefs.setString(key, jsonEncode(value));
    }
  }

  /// استرجاع قيمة دائمة.
  Future<T?> getPersistent<T>(String key) async {
    final prefs = await SharedPreferences.getInstance();

    if (T == String) {
      return prefs.getString(key) as T?;
    } else if (T == int) {
      return prefs.getInt(key) as T?;
    } else if (T == double) {
      return prefs.getDouble(key) as T?;
    } else if (T == bool) {
      return prefs.getBool(key) as T?;
    } else {
      final value = prefs.getString(key);
      if (value == null) return null;
      return jsonDecode(value) as T?;
    }
  }

  /// حذف قيمة دائمة.
  Future<void> removePersistent(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }

  /// مسح جميع القيم الدائمة.
  Future<void> clearPersistent() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // ===================== Cache with Expiry =====================

  /// تخزين قيمة مع صلاحية محددة (في SharedPreferences).
  Future<void> setWithExpiry(String key, dynamic value,
      {Duration? expiry}) async {
    final entry = CacheEntry(
      value: value,
      expiry: DateTime.now().add(expiry ?? _defaultExpiry),
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(entry.toJson()));
  }

  /// استرجاع قيمة مع التحقق من الصلاحية.
  Future<T?> getWithExpiry<T>(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(key);
    if (value == null) return null;

    try {
      final map = jsonDecode(value);
      final entry = CacheEntry.fromJson(map);
      if (entry.isExpired) {
        await prefs.remove(key);
        return null;
      }
      return entry.value as T?;
    } catch (e) {
      return null;
    }
  }
}

/// عنصر التخزين المؤقت مع وقت الانتهاء.
class CacheEntry {
  final dynamic value;
  final DateTime expiry;

  CacheEntry({required this.value, required this.expiry});

  bool get isExpired => DateTime.now().isAfter(expiry);

  Map<String, dynamic> toJson() => {
        'value': value,
        'expiry': expiry.toIso8601String(),
      };

  factory CacheEntry.fromJson(Map<String, dynamic> json) {
    return CacheEntry(
      value: json['value'],
      expiry: DateTime.parse(json['expiry']),
    );
  }
}
