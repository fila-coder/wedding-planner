import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// Provides the current app locale and allows changing it with persistence.
///
/// Uses modern Riverpod 3 [Notifier] / [NotifierProvider] APIs.
final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);

class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    // Start with the default (Amharic). Load persisted preference asynchronously.
    Future.microtask(_loadSavedLocale);
    return const Locale(AppConstants.defaultLanguageCode);
  }

  Future<void> _loadSavedLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(AppConstants.languageCodeKey);
      if (code != null &&
          AppConstants.supportedLanguageCodes.contains(code)) {
        state = Locale(code);
      }
    } catch (_) {
      // Keep current state (default) on any error.
    }
  }

  Future<void> setLocale(Locale locale) async {
    if (!AppConstants.supportedLanguageCodes.contains(locale.languageCode)) {
      return;
    }
    state = locale;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.languageCodeKey, locale.languageCode);
    } catch (_) {
      // Locale still changes in memory even if persistence fails.
    }
  }

  Future<void> setLanguageCode(String code) async {
    await setLocale(Locale(code));
  }
}
