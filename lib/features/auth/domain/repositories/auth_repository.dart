import '../models/app_user.dart';
import '../models/user_role.dart';

/// Result of a Google or phone sign-in.
///
/// [isNewUser] is true when the app has no profile document for this
/// user yet, so the UI must ask for a role (and a name) before
/// continuing. It is false for returning users, whose stored role
/// already applies.
class ProviderSignInResult {
  const ProviderSignInResult({required this.user, required this.isNewUser});

  final AppUser user;
  final bool isNewUser;
}

/// Abstract authentication repository.
/// UI and providers depend on this contract, not on Firebase directly.
abstract class AuthRepository {
  /// Stream of the current authenticated user (null when signed out).
  Stream<AppUser?> authStateChanges();

  /// Current user snapshot (null when signed out).
  AppUser? get currentUser;

  /// Sign in with email and password.
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  });

  /// Register a new account.
  /// [role] must be [UserRole.couple] or [UserRole.vendor].
  /// Admin accounts are not self-registered.
  Future<AppUser> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
    required UserRole role,
  });

  /// Sign in with a Google account. On the web this uses the Google
  /// pop-up; on mobile it uses the system account picker.
  /// Returns [ProviderSignInResult.isNewUser] true when no profile
  /// exists yet (see [completeProfile]).
  /// Throws a cancelled marker the UI treats as "user closed the
  /// picker" when the user dismisses the Google flow.
  Future<ProviderSignInResult> signInWithGoogle();

  /// Start phone verification for [phoneNumber] (`+251...` form).
  ///
  /// [onCodeSent] fires with the verification id when the SMS code
  /// was sent (on the web the id is empty: the code step uses a
  /// stored confirmation instead). [onAutoVerified] fires when the
  /// device verifies without a code (Android auto-retrieval).
  /// [onFailed] fires with a plain message when verification cannot
  /// start (for example, the number is blocked or SMS is unavailable).
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required void Function(String verificationId) onCodeSent,
    required void Function(ProviderSignInResult result) onAutoVerified,
    required void Function(String message) onFailed,
  });

  /// Complete phone sign-in with the SMS code for [verificationId]
  /// from [verifyPhoneNumber]. On the web [verificationId] is
  /// ignored and the stored confirmation is used.
  Future<ProviderSignInResult> signInWithSmsCode({
    required String verificationId,
    required String smsCode,
  });

  /// Finish setting up a user who signed in with Google or phone and
  /// has no profile yet: stores the chosen [role] (and [displayName])
  /// and returns the completed user.
  Future<AppUser> completeProfile({
    required UserRole role,
    String? displayName,
  });

  /// Provider ids (for example 'password', 'google.com', 'phone') the
  /// current user signed in with. Empty when signed out. Used to pick
  /// the right re-authentication step before account deletion.
  List<String> currentUserProviderIds();

  /// Deletes the current account: every Firestore document owned by
  /// the user, then the Firebase Auth user itself.
  ///
  /// [password] re-authenticates a password account before deletion.
  /// [reauthenticateWithGoogle] re-authenticates a Google account.
  /// Phone accounts get no fresh re-auth here: if the sign-in is too
  /// old, Firebase rejects the delete and the caller must ask the
  /// user to sign out, sign in again, then delete.
  ///
  /// Throws [AuthenticationException] with code 'requires-recent-login'
  /// when the sign-in is too old. If Firestore deletion fails, the
  /// Auth user is NOT deleted and an [AppException] with code
  /// 'delete-data-failed' is thrown instead.
  Future<void> deleteAccount({
    String? password,
    bool reauthenticateWithGoogle = false,
  });

  /// Sign out the current user.
  Future<void> signOut();
}
