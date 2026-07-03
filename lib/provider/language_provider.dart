// lib/providers/language_provider.dart
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

class LanguageProvider extends ChangeNotifier {
  Locale _currentLocale = const Locale('en');

  Locale get currentLocale => _currentLocale;

  void changeLanguage(BuildContext context, Locale newLocale) async {
    await context.setLocale(newLocale);
    _currentLocale = newLocale;
    notifyListeners(); // This will rebuild all listeners
  }

  bool isEnglish() {
    return _currentLocale.languageCode == 'en';
  }

  bool isUrdu() {
    return _currentLocale.languageCode == 'ur';
  }
}
