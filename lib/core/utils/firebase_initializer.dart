/// Tracks whether Firebase Core has been initialized (from [main]).
class FirebaseInitializer {
  FirebaseInitializer._();

  static bool _initialized = false;

  static bool get isInitialized => _initialized;

  static void markInitialized() {
    _initialized = true;
  }
}
