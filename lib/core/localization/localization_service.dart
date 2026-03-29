import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LocalizationService {
  static final LocalizationService _instance = LocalizationService._internal();
  factory LocalizationService() => _instance;
  LocalizationService._internal();

  static const List<Locale> supportedLocales = [Locale('en', 'US'), Locale('ar', 'YE')];
  static const List<String> supportedLanguages = ['en', 'ar'];

  final Map<String, Map<String, String>> _translations = {};
  Locale _currentLocale = supportedLocales.first;

  Future<void> loadTranslations() async {
    for (var lang in supportedLanguages) {
      try {
        final path = 'assets/translations/$lang.json';
        final jsonString = await rootBundle.loadString(path);
        final Map<String, dynamic> json = jsonDecode(jsonString);
        _translations[lang] = json.map((key, value) => MapEntry(key, value.toString()));
      } catch (e) {
        // Handle error if file doesn't exist yet
        _translations[lang] = {};
      }
    }
  }

  String translate(String key, {List<String>? args}) {
    final translation = _translations[_currentLocale.languageCode]?[key] ?? key;
    if (args != null && args.isNotEmpty) {
      var result = translation;
      for (int i = 0; i < args.length; i++) {
        result = result.replaceAll('{$i}', args[i]);
      }
      return result;
    }
    return translation;
  }

  void setLocale(Locale locale) {
    if (supportedLocales.contains(locale)) {
      _currentLocale = locale;
    }
  }

  Locale get currentLocale => _currentLocale;
  bool isRTL() => _currentLocale.languageCode == 'ar';
  TextDirection getTextDirection() => isRTL() ? TextDirection.rtl : TextDirection.ltr;
}

extension StringTranslation on String {
  String tr({List<String>? args}) => LocalizationService().translate(this, args: args);
}
