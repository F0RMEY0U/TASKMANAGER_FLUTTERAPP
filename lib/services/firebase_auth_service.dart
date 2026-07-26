import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class FirebaseAuthService {
  FirebaseAuthService._();

  static final FirebaseAuthService instance = FirebaseAuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  User? get currentUser => _auth.currentUser;

  bool get isSignedIn => currentUser != null;

  bool get currentUserHasPasswordProvider =>
      currentUser?.providerData.any((info) => info.providerId == 'password') ??
      false;

  bool get currentUserCanSetPassword {
    final user = currentUser;
    final email = user?.email?.trim() ?? '';
    return user != null && email.isNotEmpty && !currentUserHasPasswordProvider;
  }

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<User> createAccountWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'missing-user',
        message: 'Firebase did not return the created user.',
      );
    }

    if (name.trim().isNotEmpty) {
      await user.updateDisplayName(name.trim());
      await user.reload();
    }

    return _auth.currentUser ?? user;
  }

  Future<User> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'missing-user',
        message: 'Firebase did not return the signed-in user.',
      );
    }
    return user;
  }

  Future<User> signInWithGoogle() async {
    if (kIsWeb) {
      final googleProvider = GoogleAuthProvider();
      final credential = await _auth.signInWithPopup(googleProvider);
      final user = credential.user;
      if (user == null) {
        throw FirebaseAuthException(
          code: 'missing-user',
          message: 'Google sign-in did not return a user.',
        );
      }
      return user;
    }

    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) {
      throw FirebaseAuthException(
        code: 'aborted-by-user',
        message: 'Google sign-in was cancelled.',
      );
    }

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    final authCredential = await _auth.signInWithCredential(credential);
    final user = authCredential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'missing-user',
        message: 'Google sign-in did not return a user.',
      );
    }
    return user;
  }

  Future<String> getFreshIdToken() async {
    final user = currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'no-current-user',
        message: 'No Firebase user is currently signed in.',
      );
    }

    final token = await user.getIdToken(true);
    if (token == null || token.trim().isEmpty) {
      throw FirebaseAuthException(
        code: 'missing-id-token',
        message: 'Firebase did not return an ID token.',
      );
    }
    return token;
  }

  Future<void> setPasswordForCurrentUser({required String password}) async {
    final user = currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'no-current-user',
        message: 'No Firebase user is currently signed in.',
      );
    }

    final email = user.email?.trim();
    if (email == null || email.isEmpty) {
      throw FirebaseAuthException(
        code: 'missing-email',
        message: 'The current user does not have an email address.',
      );
    }

    final credential = EmailAuthProvider.credential(
      email: email,
      password: password,
    );

    // This operation only adds the email/password provider. Changing an
    // existing password is a separate sensitive flow that requires
    // re-authentication, so never fall back to updatePassword here.
    await user.linkWithCredential(credential);
  }

  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {
      // Ignore provider-specific sign-out errors and always clear Firebase auth.
    }
    await _auth.signOut();
  }
}
