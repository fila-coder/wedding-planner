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

  /// Telegram support bot chat (AI assistant). Opened from Settings.
  static const String supportTelegramUrl =
      'https://t.me/erkab_wedding_support_bot';

  /// Push sender endpoint (same Vercel backend as the support bot).
  /// The app posts here when one user's action should notify another
  /// user on the phone notification bar. See api/push.js in the
  /// support-bot repo.
  static const String pushApiUrl =
      'https://erkab-wedding-support-bot.vercel.app/api/push';

  /// Android notification channel for booking/payment/RSVP updates.
  /// Must match the channel id in the push sender and AndroidManifest.
  static const String notificationChannelId = 'wedding_updates';

  /// SharedPreferences keys
  static const String languageCodeKey = 'language_code';

  /// Default locale
  static const String defaultLanguageCode = 'am';

  /// Supported language codes
  static const List<String> supportedLanguageCodes = ['am', 'en'];

  /// Splash duration
  static const Duration splashDuration = Duration(seconds: 2);
}
