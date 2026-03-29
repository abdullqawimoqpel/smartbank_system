import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/notification_preference_service.dart';
import '../../generated/l10n.dart';

/// مزود حالة الإعدادات العامة
class SettingsProvider extends ChangeNotifier {
  Locale _locale = const Locale('en');
  bool _isDarkMode = false;
  bool _biometricEnabled = false;
  String? _lastBackupTime;

  SettingsProvider() {
    loadSettings();
  }

  Locale get locale => _locale;
  bool get isDarkMode => _isDarkMode;
  bool get biometricEnabled => _biometricEnabled;
  String? get lastBackupTime => _lastBackupTime;

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString('language') ?? 'en';
    final isDark = prefs.getBool('isDarkMode') ?? false;
    final biometric = prefs.getBool('biometricEnabled') ?? false;

    _locale = Locale(languageCode);
    _isDarkMode = isDark;
    _biometricEnabled = biometric;
    _lastBackupTime = prefs.getString('lastBackupTime');
    notifyListeners();
  }

  Future<void> setLanguage(String languageCode) async {
    _locale = Locale(languageCode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', languageCode);
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', _isDarkMode);
    notifyListeners();
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    _biometricEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('biometricEnabled', enabled);
    notifyListeners();
  }

  Future<void> updateLastBackupTime() async {
    final now = DateTime.now().toIso8601String();
    _lastBackupTime = now;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lastBackupTime', now);
    notifyListeners();
  }

  bool isRTL() => _locale.languageCode == 'ar';
}
