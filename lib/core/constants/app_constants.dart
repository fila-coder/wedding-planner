/// Application-wide constants for Module 1 foundation.
class AppConstants {
  AppConstants._();

  static const String appName = 'Wedding Planner Ethiopia';
  static const String appNameAm = 'የሰርግ አቅጣጫ ኢትዮጵያ';

  /// Keep in sync with `version:` in pubspec.yaml.
  static const String appVersion = '1.0.0+20';

  /// Developer / publisher branding shown in the app.
  static const String developedBy = 'Developed & Powered by Erkab Designs';
  static const String developerEmail = 'erkabdesigns@gmail.com';

  /// SharedPreferences keys
  static const String languageCodeKey = 'language_code';

  /// Default locale
  static const String defaultLanguageCode = 'am';

  /// Supported language codes
  static const List<String> supportedLanguageCodes = ['am', 'en'];

  /// Splash duration
  static const Duration splashDuration = Duration(seconds: 2);
}
