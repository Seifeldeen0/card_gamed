import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

/// An error with a message that is safe to show to the user directly.
class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

/// Email + password authentication backed by Firebase Authentication.
class AuthProvider extends ChangeNotifier {
  AuthProvider._(this._auth) {
    // Keep local UI in sync if Firebase auth state changes (e.g., sign out).
    _auth.authStateChanges().listen((_) {
      notifyListeners();
    });
  }

  static const int minPasswordLength = 6;
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final FirebaseAuth _auth;

  /// Call once at startup, after `Firebase.initializeApp(...)` and before `runApp`.
  static Future<AuthProvider> load() async {
    return AuthProvider._(FirebaseAuth.instance);
  }

  User? get currentUser => _auth.currentUser;
  String? get currentEmail => _auth.currentUser?.email;
  bool get isAuthenticated => _auth.currentUser != null;

  // ---- Validation (shared with the form fields) ---------------------------

  static String? validateEmail(String? value) {
    final email = (value ?? '').trim();
    if (email.isEmpty) return 'Enter your email.';
    if (!_emailPattern.hasMatch(email)) return 'Enter a valid email address.';
    return null;
  }

  static String? validateNewPassword(String? value) {
    if (value == null || value.isEmpty) return 'Enter a password.';
    if (value.length < minPasswordLength) {
      return 'Use at least $minPasswordLength characters.';
    }
    return null;
  }

  // ---- Actions ------------------------------------------------------------

  /// Creates a new account and signs the user in.
  Future<void> signUp({required String email, required String password}) async {
    final emailError = validateEmail(email);
    if (emailError != null) throw AuthException(emailError);
    final passwordError = validateNewPassword(password);
    if (passwordError != null) throw AuthException(passwordError);

    try {
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      notifyListeners();
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseError(e));
    } catch (_) {
      throw const AuthException(
        "We couldn't create your account. Please try again.",
      );
    }
  }

  /// Signs in with an existing account.
  Future<void> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      notifyListeners();
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseError(e));
    } catch (_) {
      throw const AuthException('Incorrect email or password.');
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    notifyListeners();
  }

  // ---- Error mapping ------------------------------------------------------

  String _mapFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'An account with this email already exists. Try logging in instead.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'weak-password':
        return 'Use at least $minPasswordLength characters.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'Network error. Check your connection and try again.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }
}