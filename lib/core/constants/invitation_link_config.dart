/// Configurable base for invitation / RSVP links.
/// Replace with your production domain or Firebase Hosting / App Links URL later.
class InvitationLinkConfig {
  InvitationLinkConfig._();

  /// Public web or deep-link base (no trailing slash).
  /// Production: Firebase Hosting for erkab-wedding-planner.
  static const String baseUrl = 'https://erkab-wedding-planner.web.app';

  /// Path segment used for RSVP deep links.
  static const String rsvpPath = 'rsvp';

  /// Build a shareable invitation link for a code.
  /// Flutter web uses hash URLs, so the link must contain `/#/` —
  /// without it the app opens at the welcome screen instead of the
  /// invitation card.
  static String linkForCode(String code) {
    final normalized = code.trim().toUpperCase();
    return '$baseUrl/#/$rsvpPath/$normalized';
  }

  /// In-app route path for the same code.
  static String appRouteForCode(String code) {
    final normalized = code.trim().toUpperCase();
    return '/rsvp/$normalized';
  }
}
