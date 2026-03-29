import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _keyLoggedInUser = 'logged_in_user';
  static const String _keyThemeMode = 'theme_mode';
  static const String _keyLanguageCode = 'language_code';

  // حفظ آخر مستخدم سجل دخول (اسم المستخدم)
  static Future<void> saveLoggedInUser(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLoggedInUser, username);
  }

  static Future<String?> getLoggedInUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLoggedInUser);
  }

  static Future<void> clearLoggedInUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyLoggedInUser);
  }

  // حفظ وضع السمة (فاتح/داكن)
  static Future<void> saveThemeMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyThemeMode, isDark);
  }

  static Future<bool?> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyThemeMode);
  }

  // حفظ كود اللغة (ar/en)
  static Future<void> saveLanguageCode(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLanguageCode, code);
  }

  static Future<String?> getLanguageCode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLanguageCode);
  }
}