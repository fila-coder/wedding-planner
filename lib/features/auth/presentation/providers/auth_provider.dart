import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/push_notification_service.dart';
import '../../data/repositories/firebase_auth_repository.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/user_role.dart';
import '../../domain/repositories/auth_repository.dart';

/// Provides the concrete [AuthRepository] implementation.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return FirebaseAuthRepository();
});

/// Streams the current authentication state.
/// Emits [AppUser] when signed in, null when signed out.
final authStateProvider = StreamProvider<AppUser?>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return repo.authStateChanges();
});

/// Convenience: current user snapshot (may be null).
final currentUserProvider = Provider<AppUser?>((ref) {
  return ref.watch(authStateProvider).valueOrNull;
});

/// Auth form / action state for login & register screens.
enum AuthActionStatus { idle, loading, success, error }

class AuthActionState {
  const AuthActionState({
    this.status = AuthActionStatus.idle,
    this.errorMessage,
    this.errorCode,
  });

  final AuthActionStatus status;
  final String? errorMessage;

  /// Machine-readable error code when the failure came from an
  /// [AppException] (for example 'requires-recent-login'). Lets a
  /// screen show its own message for a known failure.
  final String? errorCode;

  bool get isLoading => status == AuthActionStatus.loading;

  AuthActionState copyWith({
    AuthActionStatus? status,
    String? errorMessage,
    String? errorCode,
    bool clearError = false,
  }) {
    return AuthActionState(
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      errorCode: clearError ? null : (errorCode ?? this.errorCode),
    );
  }
}

class AuthController extends Notifier<AuthActionState> {
  @override
  AuthActionState build() => const AuthActionState();

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  Future<AppUser?> signIn({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(status: AuthActionStatus.loading, clearError: true);
    try {
      final user = await _repo.signInWithEmail(
        email: email,
        password: password,
      );
      state = state.copyWith(status: AuthActionStatus.success);
      return user;
    } catch (e) {
      state = state.copyWith(
        status: AuthActionStatus.error,
        errorMessage: e.toString(),
      );
      return null;
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String displayName,
    required UserRole role,
  }) async {
    state = state.copyWith(status: AuthActionStatus.loading, clearError: true);
    try {
      await _repo.registerWithEmail(
        email: email,
        password: password,
        displayName: displayName,
        role: role,
      );
      state = state.copyWith(status: AuthActionStatus.success);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: AuthActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  /// Google sign-in. Returns null when the user dismisses the
  /// Google flow (not an error) or when sign-in fails.
  Future<ProviderSignInResult?> signInWithGoogle() async {
    state = state.copyWith(status: AuthActionStatus.loading, clearError: true);
    try {
      final result = await _repo.signInWithGoogle();
      state = state.copyWith(status: AuthActionStatus.success);
      return result;
    } on SignInCancelledException {
      state = state.copyWith(status: AuthActionStatus.idle, clearError: true);
      return null;
    } catch (e) {
      state = state.copyWith(
        status: AuthActionStatus.error,
        errorMessage: e.toString(),
      );
      return null;
    }
  }

  /// Starts phone verification and waits until the code is sent
  /// (or sending fails). Returns the verification id, or null on
  /// failure (see [AuthActionState.errorMessage]).
  ///
  /// [onAutoVerified] fires when the device verifies without a code;
  /// the caller navigates from it, and this future then resolves
  /// with an empty id that the caller ignores once unmounted.
  Future<String?> requestPhoneCode({
    required String phoneNumber,
    required void Function(ProviderSignInResult result) onAutoVerified,
  }) async {
    state = state.copyWith(status: AuthActionStatus.loading, clearError: true);
    final completer = Completer<String?>();
    var settled = false;
    void settle(String? verificationId, {String? error}) {
      if (settled) return;
      settled = true;
      if (error != null) {
        state = state.copyWith(
          status: AuthActionStatus.error,
          errorMessage: error,
        );
        completer.complete(null);
      } else {
        state = state.copyWith(status: AuthActionStatus.idle);
        completer.complete(verificationId);
      }
    }

    unawaited(
      _repo.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        onCodeSent: (verificationId) => settle(verificationId),
        onAutoVerified: (result) {
          settle('');
          onAutoVerified(result);
        },
        onFailed: (message) => settle(null, error: message),
      ),
    );
    return completer.future;
  }

  /// Completes phone sign-in with the SMS code.
  Future<ProviderSignInResult?> verifySmsCode({
    required String verificationId,
    required String smsCode,
  }) async {
    state = state.copyWith(status: AuthActionStatus.loading, clearError: true);
    try {
      final result = await _repo.signInWithSmsCode(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      state = state.copyWith(status: AuthActionStatus.success);
      return result;
    } catch (e) {
      state = state.copyWith(
        status: AuthActionStatus.error,
        errorMessage: e.toString(),
      );
      return null;
    }
  }

  /// Stores the role (and name) for a Google/phone user with no
  /// profile yet. Returns the completed user, or null on failure.
  Future<AppUser?> completeProfile({
    required UserRole role,
    String? displayName,
  }) async {
    state = state.copyWith(status: AuthActionStatus.loading, clearError: true);
    try {
      final user = await _repo.completeProfile(
        role: role,
        displayName: displayName,
      );
      state = state.copyWith(status: AuthActionStatus.success);
      return user;
    } catch (e) {
      state = state.copyWith(
        status: AuthActionStatus.error,
        errorMessage: e.toString(),
      );
      return null;
    }
  }

  Future<void> signOut() async {
    state = state.copyWith(status: AuthActionStatus.loading, clearError: true);
    try {
      // Remove this phone's push address first, while writes are
      // still allowed, so the next user on this phone never gets
      // this user's notifications.
      await PushNotificationService.removeTokenForCurrentUser();
      await _repo.signOut();
      state = const AuthActionState();
    } catch (e) {
      state = state.copyWith(
        status: AuthActionStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Deletes the account: re-authenticates when [password] or
  /// [reauthenticateWithGoogle] is given, deletes all Firestore data,
  /// then deletes the Firebase Auth user. Returns true on success.
  /// Returns false when the user dismisses the Google re-auth flow
  /// or deletion fails; the failure message and code are in the
  /// state (see [AuthActionState.errorCode]).
  Future<bool> deleteAccount({
    String? password,
    bool reauthenticateWithGoogle = false,
  }) async {
    state = state.copyWith(status: AuthActionStatus.loading, clearError: true);
    try {
      await _repo.deleteAccount(
        password: password,
        reauthenticateWithGoogle: reauthenticateWithGoogle,
      );
      state = const AuthActionState();
      return true;
    } on SignInCancelledException {
      state = state.copyWith(status: AuthActionStatus.idle, clearError: true);
      return false;
    } catch (e) {
      state = state.copyWith(
        status: AuthActionStatus.error,
        errorMessage: e is AppException ? e.message : e.toString(),
        errorCode: e is AppException ? e.code : null,
      );
      return false;
    }
  }

  /// Provider ids the current user signed in with
  /// (for example 'password', 'google.com', 'phone').
  List<String> currentUserProviderIds() => _repo.currentUserProviderIds();

  void clearError() {
    state = state.copyWith(clearError: true, status: AuthActionStatus.idle);
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthActionState>(AuthController.new);
