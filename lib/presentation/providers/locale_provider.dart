import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import '../../services/local_storage_service.dart';

class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('ar'); // Fallback default

  Locale get locale => _locale;

  LocaleProvider() {
    _initLocale();
  }

  Future<void> _initLocale() async {
    // Check for saved user preference
    final savedCode = await LocalStorageService.getLanguageCode();
    if (savedCode != null) {
      _locale = Locale(savedCode);
    } else {
      // Default to system locale if supported, otherwise fallback to 'ar'
      final systemLocale = ui.PlatformDispatcher.instance.locale;
      final langCode = systemLocale.languageCode;
      
      if (['en', 'ar'].contains(langCode)) {
        _locale = Locale(langCode);
      } else {
        _locale = const Locale('ar');
      }
    }
    notifyListeners();
  }

  Future<void> setLocale(Locale newLocale) async {
    if (!['en', 'ar'].contains(newLocale.languageCode)) return;
    if (_locale == newLocale) return;
    
    _locale = newLocale;
    await LocalStorageService.saveLanguageCode(newLocale.languageCode);
    notifyListeners();
  }

  Future<void> toggleLanguage() async {
    if (_locale.languageCode == 'ar') {
      await setLocale(const Locale('en'));
    } else {
      await setLocale(const Locale('ar'));
    }
  }
}
