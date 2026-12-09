import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/firebase_initializer.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/user_role.dart';
import '../../domain/repositories/auth_repository.dart';

/// Firebase Authentication implementation of [AuthRepository].
///
/// Requires Firebase Core to be initialized and Email/Password Auth enabled.
/// Google and Phone providers must also be enabled in the Firebase
/// Console before [signInWithGoogle] or the phone methods are used.
///
/// Role persistence:
/// The Firestore `users/{uid}` document is the source of truth for the role
/// (that is also where an admin promotion is set). Firebase Auth `photoURL`
/// is only a fallback carrier (`couple` / `vendor`) for a session before the
/// Firestore document is read, so it must never be used for profile photos.
/// A Google user's real profile photo is never overwritten with the
/// carrier value: the carrier sync is skipped for Google accounts.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    fb.FirebaseAuth? auth,
  }) : _auth = auth;

  final fb.FirebaseAuth? _auth;

  /// In-memory role cache for the current session.
  final Map<String, UserRole> _roleCache = {};

  /// Whether the Google sign-in plugin was initialized this session.
  bool _googleInitialized = false;

  /// Web-only: the pending phone confirmation from `signInWithPhoneNumber`.
  fb.ConfirmationResult? _webPhoneConfirmation;

  fb.FirebaseAuth get _requireAuth {
    if (!FirebaseInitializer.isInitialized) {
      throw const ConfigurationException(
        message:
            'Firebase is not initialized. Run flutterfire configure and enable Authentication.',
      );
    }
    return _auth ?? fb.FirebaseAuth.instance;
  }

  AppUser _mapUser(fb.User user, {UserRole? role}) {
    final resolvedRole = role ??
        _roleCache[user.uid] ??
        UserRole.fromString(user.photoURL);
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      phoneNumber: user.phoneNumber,
      role: resolvedRole,
      createdAt: user.metadata.creationTime,
    );
  }

  @override
  Stream<AppUser?> authStateChanges() {
    if (!FirebaseInitializer.isInitialized) {
      return Stream<AppUser?>.value(null);
    }
    final auth = _auth ?? fb.FirebaseAuth.instance;
    return auth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;
      // Resolve from Firestore so a vendor does not fall back to
      // `couple` after an app restart (the in-memory cache is empty then).
      final role = await _resolveRole(user);
      return _mapUser(user, role: role);
    });
  }

  @override
  AppUser? get currentUser {
    if (!FirebaseInitializer.isInitialized) return null;
    final auth = _auth ?? fb.FirebaseAuth.instance;
    final user = auth.currentUser;
    if (user == null) return null;
    return _mapUser(user);
  }

  @override
  List<String> currentUserProviderIds() {
    if (!FirebaseInitializer.isInitialized) return const [];
    final auth = _auth ?? fb.FirebaseAuth.instance;
    final user = auth.currentUser;
    if (user == null) return const [];
    return user.providerData.map((info) => info.providerId).toList();
  }

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final auth = _requireAuth;
    try {
      final credential = await auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthenticationException(
          message: 'Sign in failed. No user returned.',
        );
      }
      final role = await _resolveRole(user);
      final appUser = _mapUser(user, role: role);
      await _persistUserProfile(appUser);
      // Keep photoURL in sync as a session fallback
      if (user.photoURL != role.firestoreValue) {
        try {
          await user.updatePhotoURL(role.firestoreValue);
        } catch (_) {}
      }
      return appUser;
    } on fb.FirebaseAuthException catch (e) {
      throw AuthenticationException(
        message: e.message ?? 'Authentication failed',
        code: e.code,
        originalError: e,
      );
    } on AppException {
      rethrow;
    } catch (e, stack) {
      debugPrint('signInWithEmail unexpected error: $e\n$stack');
      throw UnknownException(
        message: 'An unexpected error occurred during sign in.',
        originalError: e,
      );
    }
  }

  @override
  Future<AppUser> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
    required UserRole role,
  }) async {
    final auth = _requireAuth;

    if (role == UserRole.admin) {
      throw const ValidationException(
        message: 'Admin accounts cannot be self-registered.',
      );
    }

    try {
      final credential = await auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthenticationException(
          message: 'Registration failed. No user returned.',
        );
      }

      // Role fallback carrier only; Firestore `users/{uid}` is the
      // source of truth (see _resolveRole).
      await user.updateDisplayName(displayName.trim());
      await user.updatePhotoURL(role.firestoreValue);
      await user.reload();

      final refreshed = auth.currentUser ?? user;
      _roleCache[refreshed.uid] = role;

      final appUser = _mapUser(refreshed, role: role);
      await _persistUserProfile(appUser);
      return appUser;
    } on fb.FirebaseAuthException catch (e) {
      throw AuthenticationException(
        message: e.message ?? 'Registration failed',
        code: e.code,
        originalError: e,
      );
    } on AppException {
      rethrow;
    } catch (e, stack) {
      debugPrint('registerWithEmail unexpected error: $e\n$stack');
      throw UnknownException(
        message: 'An unexpected error occurred during registration.',
        originalError: e,
      );
    }
  }

  @override
  Future<ProviderSignInResult> signInWithGoogle() async {
    final auth = _requireAuth;
    try {
      fb.User? signedInUser;
      if (kIsWeb) {
        final userCredential = await auth.signInWithPopup(
          fb.GoogleAuthProvider(),
        );
        signedInUser = userCredential.user;
      } else {
        if (!_googleInitialized) {
          await GoogleSignIn.instance.initialize();
          _googleInitialized = true;
        }
        final account = await GoogleSignIn.instance.authenticate();
        final idToken = account.authentication.idToken;
        if (idToken == null) {
          throw const AuthenticationException(
            message:
                'Google sign-in did not return an account. Please try again.',
          );
        }
        final credential =
            fb.GoogleAuthProvider.credential(idToken: idToken);
        final userCredential =
            await auth.signInWithCredential(credential);
        signedInUser = userCredential.user;
      }
      if (signedInUser == null) {
        throw const AuthenticationException(
          message: 'Google sign-in failed. No user returned.',
        );
      }
      return _finishProviderSignIn(signedInUser);
    } on SignInCancelledException {
      rethrow;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const SignInCancelledException();
      }
      throw AuthenticationException(
        message: e.description ?? 'Google sign-in failed.',
        originalError: e,
      );
    } on fb.FirebaseAuthException catch (e) {
      if (e.code == 'account-exists-with-different-credential') {
        throw const AuthenticationException(
          message:
              'This email already has an account with email and password. '
              'Sign in with your password first.',
          code: 'account-exists-with-different-credential',
        );
      }
      if (e.code == 'popup-closed-by-user') {
        throw const SignInCancelledException();
      }
      throw AuthenticationException(
        message: e.message ?? 'Google sign-in failed.',
        code: e.code,
        originalError: e,
      );
    } on AppException {
      rethrow;
    } catch (e, stack) {
      debugPrint('signInWithGoogle unexpected error: $e\n$stack');
      throw UnknownException(
        message: 'An unexpected error occurred during Google sign-in.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required void Function(String verificationId) onCodeSent,
    required void Function(ProviderSignInResult result) onAutoVerified,
    required void Function(String message) onFailed,
  }) async {
    final auth = _requireAuth;
    try {
      if (kIsWeb) {
        _webPhoneConfirmation =
            await auth.signInWithPhoneNumber(phoneNumber);
        onCodeSent('');
        return;
      }
      await auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (credential) async {
          try {
            final result = await _signInWithPhoneCredential(credential);
            onAutoVerified(result);
          } catch (e) {
            onFailed(_phoneErrorMessage(e));
          }
        },
        verificationFailed: (e) {
          onFailed(e.message ?? 'Phone verification failed.');
        },
        codeSent: (verificationId, _) {
          onCodeSent(verificationId);
        },
        codeAutoRetrievalTimeout: (verificationId) {
          // Same id as codeSent: the UI treats a repeat call as the
          // same code step, so manual entry still works.
          onCodeSent(verificationId);
        },
      );
    } on fb.FirebaseAuthException catch (e) {
      onFailed(e.message ?? 'Phone verification failed.');
    } catch (e, stack) {
      debugPrint('verifyPhoneNumber unexpected error: $e\n$stack');
      onFailed('Phone verification could not start. Please try again.');
    }
  }

  @override
  Future<ProviderSignInResult> signInWithSmsCode({
    required String verificationId,
    required String smsCode,
  }) async {
    try {
      if (kIsWeb) {
        final confirmation = _webPhoneConfirmation;
        if (confirmation == null) {
          throw const AuthenticationException(
            message: 'The code expired. Please request a new code.',
          );
        }
        final userCredential =
            await confirmation.confirm(smsCode.trim());
        final user = userCredential.user;
        if (user == null) {
          throw const AuthenticationException(
            message: 'Sign in failed. No user returned.',
          );
        }
        return _finishProviderSignIn(user);
      }
      final credential = fb.PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode.trim(),
      );
      return _signInWithPhoneCredential(credential);
    } on fb.FirebaseAuthException catch (e) {
      throw AuthenticationException(
        message: _phoneErrorMessage(e),
        code: e.code,
        originalError: e,
      );
    } on AppException {
      rethrow;
    } catch (e, stack) {
      debugPrint('signInWithSmsCode unexpected error: $e\n$stack');
      throw UnknownException(
        message: 'An unexpected error occurred during sign in.',
        originalError: e,
      );
    }
  }

  @override
  Future<AppUser> completeProfile({
    required UserRole role,
    String? displayName,
  }) async {
    final auth = _requireAuth;
    final user = auth.currentUser;
    if (user == null) {
      throw const AuthenticationException(
        message: 'No signed-in user. Please sign in again.',
      );
    }
    if (role == UserRole.admin) {
      throw const ValidationException(
        message: 'Admin accounts cannot be self-registered.',
      );
    }
    final name = displayName?.trim();
    try {
      if (name != null && name.isNotEmpty) {
        await user.updateDisplayName(name);
      }
      // Keep a Google user's real profile photo: only use the
      // photoURL role carrier for non-Google accounts.
      if (!_hasGoogleProvider(user)) {
        await user.updatePhotoURL(role.firestoreValue);
      }
      await user.reload();
    } catch (_) {
      // Profile decoration must not block the role save below.
    }
    final refreshed = auth.currentUser ?? user;
    _roleCache[refreshed.uid] = role;
    final appUser = _mapUser(refreshed, role: role);
    await _persistUserProfile(appUser);
    return appUser;
  }

  /// Shared tail of a Google or phone sign-in: works out whether
  /// this user already has a profile, and persists one only for
  /// returning users. New users get no document yet, so the UI can
  /// still ask for a role in [completeProfile].
  Future<ProviderSignInResult> _finishProviderSignIn(fb.User user) async {
    final isNew = !(await _hasProfile(user.uid));
    final role = isNew ? UserRole.couple : await _resolveRole(user);
    final appUser = _mapUser(user, role: role);
    if (!isNew) {
      await _persistUserProfile(appUser);
      if (!_hasGoogleProvider(user) &&
          user.photoURL != role.firestoreValue) {
        try {
          await user.updatePhotoURL(role.firestoreValue);
        } catch (_) {}
      }
    }
    return ProviderSignInResult(user: appUser, isNewUser: isNew);
  }

  Future<ProviderSignInResult> _signInWithPhoneCredential(
    fb.AuthCredential credential,
  ) async {
    final auth = _requireAuth;
    final userCredential = await auth.signInWithCredential(credential);
    final user = userCredential.user;
    if (user == null) {
      throw const AuthenticationException(
        message: 'Sign in failed. No user returned.',
      );
    }
    return _finishProviderSignIn(user);
  }

  Future<bool> _hasProfile(String uid) async {
    if (!FirebaseInitializer.isInitialized) return false;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      return doc.exists;
    } catch (_) {
      return false;
    }
  }

  bool _hasGoogleProvider(fb.User user) {
    return user.providerData.any(
      (info) => info.providerId == 'google.com',
    );
  }

  String _phoneErrorMessage(Object e) {
    if (e is fb.FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-verification-code':
          return 'The code is wrong. Check the SMS and try again.';
        case 'session-expired':
          return 'The code expired. Please request a new code.';
        case 'too-many-requests':
          return 'Too many tries. Wait a little, then request a new code.';
      }
      return e.message ?? 'Phone sign-in failed.';
    }
    return 'Phone sign-in failed. Please try again.';
  }

  @override
  Future<void> signOut() async {
    if (!FirebaseInitializer.isInitialized) return;
    try {
      final auth = _auth ?? fb.FirebaseAuth.instance;
      await auth.signOut();
      // Show the Google account picker again next time.
      if (!kIsWeb) {
        try {
          await GoogleSignIn.instance.signOut();
        } catch (_) {}
      }
    } on fb.FirebaseAuthException catch (e) {
      throw AuthenticationException(
        message: e.message ?? 'Sign out failed',
        code: e.code,
        originalError: e,
      );
    } catch (e) {
      throw UnknownException(
        message: 'An unexpected error occurred during sign out.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> deleteAccount({
    String? password,
    bool reauthenticateWithGoogle = false,
  }) async {
    final auth = _requireAuth;
    final user = auth.currentUser;
    if (user == null) {
      throw const AuthenticationException(
        message: 'No signed-in user. Please sign in again.',
        code: 'not-signed-in',
      );
    }
    try {
      await _reauthenticateForDeletion(
        user,
        password: password,
        google: reauthenticateWithGoogle,
      );
    } on SignInCancelledException {
      rethrow;
    } on fb.FirebaseAuthException catch (e) {
      if (e.code == 'popup-closed-by-user') {
        throw const SignInCancelledException();
      }
      throw _deletionAuthError(e);
    } on AppException {
      rethrow;
    } catch (e, stack) {
      debugPrint('deleteAccount re-auth unexpected error: $e\n$stack');
      throw UnknownException(
        message: 'Account deletion could not start. Please try again.',
        originalError: e,
      );
    }
    // Firestore data first: if this fails, the Auth user stays and
    // the account keeps working.
    try {
      await _deleteAllUserData(user.uid);
    } catch (e, stack) {
      debugPrint('deleteAccount data deletion failed: $e\n$stack');
      throw AppException(
        message:
            'Your data could not be fully deleted. Your account is still there.',
        code: 'delete-data-failed',
        originalError: e,
      );
    }
    try {
      await user.delete();
    } on fb.FirebaseAuthException catch (e) {
      throw _deletionAuthError(e);
    } catch (e, stack) {
      debugPrint('deleteAccount auth deletion failed: $e\n$stack');
      throw UnknownException(
        message:
            'Your data was deleted, but the sign-in could not be removed. '
            'Sign out, sign in again, then delete your account.',
        originalError: e,
      );
    }
    _roleCache.remove(user.uid);
    // Keep the Google account picker fresh next time (mobile only,
    // best effort: the Firebase user is already deleted).
    if (!kIsWeb) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
    }
  }

  /// Re-authenticates [user] so Firebase allows deleting the account.
  /// Password accounts use [password]; Google accounts use the Google
  /// flow. When neither is given (phone accounts), nothing is done
  /// here: Firebase decides whether the session is fresh enough.
  Future<void> _reauthenticateForDeletion(
    fb.User user, {
    String? password,
    required bool google,
  }) async {
    if (password != null && password.isNotEmpty) {
      final email = user.email;
      if (email == null || email.isEmpty) {
        throw const ValidationException(
          message: 'This account has no email address for password sign-in.',
        );
      }
      final credential = fb.EmailAuthProvider.credential(
        email: email,
        password: password,
      );
      await user.reauthenticateWithCredential(credential);
      return;
    }
    if (google) {
      if (kIsWeb) {
        await user.reauthenticateWithPopup(fb.GoogleAuthProvider());
      } else {
        try {
          if (!_googleInitialized) {
            await GoogleSignIn.instance.initialize();
            _googleInitialized = true;
          }
          final account = await GoogleSignIn.instance.authenticate();
          final idToken = account.authentication.idToken;
          if (idToken == null) {
            throw const AuthenticationException(
              message:
                  'Google sign-in did not return an account. Please try again.',
            );
          }
          await user.reauthenticateWithCredential(
            fb.GoogleAuthProvider.credential(idToken: idToken),
          );
        } on GoogleSignInException catch (e) {
          if (e.code == GoogleSignInExceptionCode.canceled) {
            throw const SignInCancelledException();
          }
          throw AuthenticationException(
            message: e.description ?? 'Google sign-in failed.',
            originalError: e,
          );
        }
      }
      return;
    }
  }

  /// Maps a Firebase error from deletion re-authentication or user
  /// deletion to a plain message the UI can show.
  AuthenticationException _deletionAuthError(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'requires-recent-login':
        return AuthenticationException(
          message:
              'Your sign-in is too old. Sign out, sign in again, then delete your account.',
          code: 'requires-recent-login',
          originalError: e,
        );
      case 'wrong-password':
      case 'invalid-credential':
        return const AuthenticationException(
          message: 'That password is wrong. Try again.',
          code: 'wrong-password',
        );
      default:
        return AuthenticationException(
          message: e.message ?? 'Account deletion failed. Please try again.',
          code: e.code,
          originalError: e,
        );
    }
  }

  /// Deletes every Firestore document owned by [uid]: vendor listings,
  /// weddings, invitations, bookings, payments, subscriptions, print
  /// orders and notifications. Groups commit in dependency order:
  /// records that point to vendor documents go before the vendor
  /// documents themselves (rules read the vendor document), and the
  /// `users/{uid}` profile goes last so a failure leaves the account
  /// usable. Photo files on Cloudinary are NOT deleted here: only
  /// their links in Firestore are removed (see the privacy policy).
  Future<void> _deleteAllUserData(String uid) async {
    final db = FirebaseFirestore.instance;

    // Vendor ids owned by this user, read first: later groups query
    // bookings and payments by them.
    final vendorDocs =
        await db.collection('vendors').where('ownerId', isEqualTo: uid).get();
    final vendorIds = vendorDocs.docs.map((doc) => doc.id).toList();

    // 1. Records that point to the user or their vendors.
    final shared = <DocumentReference<Map<String, dynamic>>>[];
    shared.addAll(
      await _refsFor(db.collection('bookings').where('coupleId', isEqualTo: uid)),
    );
    shared.addAll(
      await _refsFor(db.collection('payments').where('coupleId', isEqualTo: uid)),
    );
    shared.addAll(
      await _refsFor(
        db.collection('print_orders').where('coupleId', isEqualTo: uid),
      ),
    );
    for (final vendorId in vendorIds) {
      shared.addAll(
        await _refsFor(
          db.collection('bookings').where('vendorId', isEqualTo: vendorId),
        ),
      );
      shared.addAll(
        await _refsFor(
          db.collection('payments').where('vendorId', isEqualTo: vendorId),
        ),
      );
    }
    shared.addAll(
      await _refsFor(
        db.collection('vendor_subscriptions').where('ownerId', isEqualTo: uid),
      ),
    );
    shared.addAll(
      await _refsFor(
        db.collection('notifications').where('userId', isEqualTo: uid),
      ),
    );
    await _deleteInBatches(_dedupe(shared));

    // 2. Vendor listings and their services/packages subcollections.
    final vendorRefs = <DocumentReference<Map<String, dynamic>>>[];
    for (final vendor in vendorDocs.docs) {
      final vendorRef = vendor.reference;
      vendorRefs.addAll(await _refsFor(vendorRef.collection('services')));
      vendorRefs.addAll(await _refsFor(vendorRef.collection('packages')));
      vendorRefs.add(vendorRef);
    }
    await _deleteInBatches(_dedupe(vendorRefs));

    // 3. Weddings and everything stored under them (allocations,
    // expenses, tasks, guests).
    final weddingDocs =
        await db.collection('weddings').where('ownerId', isEqualTo: uid).get();
    final weddingRefs = <DocumentReference<Map<String, dynamic>>>[];
    for (final wedding in weddingDocs.docs) {
      final weddingRef = wedding.reference;
      for (final sub in const ['allocations', 'expenses', 'tasks', 'guests']) {
        weddingRefs.addAll(await _refsFor(weddingRef.collection(sub)));
      }
      weddingRefs.add(weddingRef);
    }
    await _deleteInBatches(_dedupe(weddingRefs));

    // 4. Invitations and their RSVP answers.
    final invitationDocs = await db
        .collection('invitations')
        .where('ownerId', isEqualTo: uid)
        .get();
    final invitationRefs = <DocumentReference<Map<String, dynamic>>>[];
    for (final invitation in invitationDocs.docs) {
      invitationRefs
          .addAll(await _refsFor(invitation.reference.collection('responses')));
      invitationRefs.add(invitation.reference);
    }
    await _deleteInBatches(_dedupe(invitationRefs));

    // 5. The profile document itself, last.
    await db.collection('users').doc(uid).delete();
  }

  /// Document references returned by [query].
  Future<List<DocumentReference<Map<String, dynamic>>>> _refsFor(
    Query<Map<String, dynamic>> query,
  ) async {
    final snap = await query.get();
    return snap.docs.map((doc) => doc.reference).toList();
  }

  /// Removes duplicate references (same document found by two queries).
  List<DocumentReference<Map<String, dynamic>>> _dedupe(
    List<DocumentReference<Map<String, dynamic>>> refs,
  ) {
    final seen = <String>{};
    final unique = <DocumentReference<Map<String, dynamic>>>[];
    for (final ref in refs) {
      if (seen.add(ref.path)) unique.add(ref);
    }
    return unique;
  }

  /// Deletes [refs] in batches of 400 (Firestore allows 500 writes
  /// per batch; 400 leaves margin). Each batch commits before the
  /// next starts, so group order is kept.
  Future<void> _deleteInBatches(
    List<DocumentReference<Map<String, dynamic>>> refs,
  ) async {
    const batchSize = 400;
    final db = FirebaseFirestore.instance;
    for (var i = 0; i < refs.length; i += batchSize) {
      final end =
          (i + batchSize < refs.length) ? i + batchSize : refs.length;
      final batch = db.batch();
      for (final ref in refs.sublist(i, end)) {
        batch.delete(ref);
      }
      await batch.commit();
    }
  }

  /// Resolve the role, preferring the Firestore `users` document.
  /// Falls back to the in-memory cache, then to the Auth `photoURL`
  /// carrier, so sign-in still works if Firestore is briefly unavailable.
  /// Never throws: a failed Firestore read falls through to the fallback.
  Future<UserRole> _resolveRole(fb.User user) async {
    if (FirebaseInitializer.isInitialized) {
      try {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        final stored = doc.data()?['role'] as String?;
        if (stored != null) {
          final role = UserRole.fromString(stored);
          _roleCache[user.uid] = role;
          return role;
        }
      } catch (e) {
        debugPrint('_resolveRole Firestore read failed: $e');
      }
    }
    final fallback =
        _roleCache[user.uid] ?? UserRole.fromString(user.photoURL);
    _roleCache[user.uid] = fallback;
    return fallback;
  }

  Future<void> _persistUserProfile(AppUser appUser) async {
    if (!FirebaseInitializer.isInitialized) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(appUser.uid).set(
        {
          ...appUser.toMap(),
          'updatedAt': DateTime.now().toUtc().toIso8601String(),
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      debugPrint('persistUserProfile skipped: $e');
    }
  }
}
