import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider with ChangeNotifier {
  static const String _prefLanguageCode = 'pref_app_language_code';

  Locale _currentLocale = const Locale('om');

  Locale get currentLocale => _currentLocale;

  bool get isArabic => _currentLocale.languageCode == 'ar';
  bool get isRtl => isArabic;
  TextDirection get textDirection =>
      isArabic ? TextDirection.rtl : TextDirection.ltr;

  LanguageProvider() {
    _loadLanguagePreference();
  }

  Future<void> _loadLanguagePreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_prefLanguageCode);
      if (code != null && ['om', 'am', 'ar', 'en'].contains(code)) {
        _currentLocale = Locale(code);
        notifyListeners();
      }
    } catch (_) {
      // Default to Afaan Oromoo if SharedPreferences fails
    }
  }

  Future<void> changeLanguage(String languageCode) async {
    if (!['om', 'am', 'ar', 'en'].contains(languageCode)) return;
    _currentLocale = Locale(languageCode);
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefLanguageCode, languageCode);
    } catch (_) {}
  }

  String getLanguageName(String code) {
    switch (code) {
      case 'om':
        return 'Afaan Oromoo';
      case 'am':
        return 'አማርኛ (Amharic)';
      case 'ar':
        return 'العربية (Arabic)';
      case 'en':
        return 'English';
      default:
        return code;
    }
  }
}
