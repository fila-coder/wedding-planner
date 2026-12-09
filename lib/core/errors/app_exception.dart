/// Base exception for the application.
/// Specific feature exceptions will extend this in future modules.
class AppException implements Exception {
  final String message;
  final String? code;
  final Object? originalError;

  const AppException({
    required this.message,
    this.code,
    this.originalError,
  });

  @override
  String toString() => 'AppException(code: $code, message: $message)';
}

/// Thrown when a required configuration or dependency is missing.
class ConfigurationException extends AppException {
  const ConfigurationException({
    required super.message,
    super.code = 'configuration_error',
    super.originalError,
  });
}

/// Thrown for network-related failures.
class NetworkException extends AppException {
  const NetworkException({
    required super.message,
    super.code = 'network_error',
    super.originalError,
  });
}

/// Thrown for Firebase-related failures (Auth, Firestore, Storage, etc.).
class AppFirebaseException extends AppException {
  const AppFirebaseException({
    required super.message,
    super.code = 'firebase_error',
    super.originalError,
  });
}

/// Thrown for authentication / authorization failures.
class AuthenticationException extends AppException {
  const AuthenticationException({
    required super.message,
    super.code = 'auth_error',
    super.originalError,
  });
}

/// Thrown when a required permission is denied or missing.
class PermissionException extends AppException {
  const PermissionException({
    required super.message,
    super.code = 'permission_error',
    super.originalError,
  });
}

/// Thrown for input / form validation failures.
class ValidationException extends AppException {
  const ValidationException({
    required super.message,
    super.code = 'validation_error',
    super.originalError,
  });
}

/// Thrown when the user dismisses a sign-in flow (Google picker,
/// browser pop-up). The UI treats this as "no sign-in attempted",
/// not as an error.
class SignInCancelledException extends AppException {
  const SignInCancelledException()
      : super(message: 'Sign in was cancelled.', code: 'sign_in_cancelled');
}

/// Thrown when the error type cannot be determined.
class UnknownException extends AppException {
  const UnknownException({
    required super.message,
    super.code = 'unknown_error',
    super.originalError,
  });
}
