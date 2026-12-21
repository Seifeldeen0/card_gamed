import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// An error with a message that is safe to show to the user directly.
class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

class _Credential {
  final String salt;
  final String hash;
  const _Credential({required this.salt, required this.hash});

  Map<String, String> toJson() => {'salt': salt, 'hash': hash};
}

/// Email + password authentication backed by on-device storage.
///
/// Accounts are saved on the device (passwords as salted SHA-256 hashes, never
/// as plain text). The signed-in user is kept in memory only, so every app
/// launch starts logged out and has to go through the Welcome screen.
///
/// This is a local stand-in for a real backend. To move to Firebase Auth or
/// your own API, keep [signIn], [signUp] and [signOut] and replace their bodies.
class AuthProvider extends ChangeNotifier {
  AuthProvider._(this._prefs, this._accounts);

  static const int minPasswordLength = 6;
  static const String _storageKey = 'auth.accounts.v1';
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final SharedPreferences _prefs;
  final Map<String, _Credential> _accounts;
  String? _currentEmail;

  /// Loads the saved accounts. Call once at startup, before `runApp`.
  static Future<AuthProvider> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AuthProvider._(prefs, _readAccounts(prefs));
  }

  String? get currentEmail => _currentEmail;
  bool get isAuthenticated => _currentEmail != null;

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

    final key = _normalize(email);
    if (_accounts.containsKey(key)) {
      throw const AuthException(
        'An account with this email already exists. Try logging in instead.',
      );
    }

    final salt = _newSalt();
    _accounts[key] = _Credential(salt: salt, hash: _hash(password, salt));
    if (!await _persist()) {
      _accounts.remove(key);
      throw const AuthException(
        "We couldn't save your account. Please try again.",
      );
    }

    _currentEmail = key;
    notifyListeners();
  }

  /// Signs in with an existing account.
  Future<void> signIn({required String email, required String password}) async {
    final key = _normalize(email);
    final account = _accounts[key];
    // One message for "no such account" and "wrong password" so the form never
    // reveals which emails are registered.
    if (account == null || account.hash != _hash(password, account.salt)) {
      throw const AuthException('Incorrect email or password.');
    }

    _currentEmail = key;
    notifyListeners();
  }

  void signOut() {
    if (_currentEmail == null) return;
    _currentEmail = null;
    notifyListeners();
  }

  // ---- Storage helpers ----------------------------------------------------

  static String _normalize(String email) => email.trim().toLowerCase();

  static String _newSalt() {
    final random = Random.secure();
    return base64UrlEncode(List<int>.generate(16, (_) => random.nextInt(256)));
  }

  static String _hash(String password, String salt) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();

  Future<bool> _persist() {
    final encoded = jsonEncode(
      _accounts.map((email, credential) => MapEntry(email, credential.toJson())),
    );
    return _prefs.setString(_storageKey, encoded);
  }

  static Map<String, _Credential> _readAccounts(SharedPreferences prefs) {
    final accounts = <String, _Credential>{};
    final raw = prefs.getString(_storageKey);
    if (raw == null) return accounts;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        decoded.forEach((email, value) {
          if (value is Map && value['salt'] is String && value['hash'] is String) {
            accounts[email] = _Credential(
              salt: value['salt'] as String,
              hash: value['hash'] as String,
            );
          }
        });
      }
    } on FormatException {
      // Unreadable data: start with no accounts instead of crashing on launch.
    }
    return accounts;
  }
}
