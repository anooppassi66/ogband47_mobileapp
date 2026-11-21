import 'dart:async';

import '../../../core/network/api_client.dart';
import 'auth_models.dart';
import 'auth_service.dart';
import 'token_store.dart';

/// [AuthService] backed by the OG BANDITS 47 API (`/api/auth/*`).
///
/// The session token is sent as `Authorization: Bearer <token>`. It is the
/// same session store the website uses, so a password reset on either one
/// signs the customer out of both.
class ApiAuthService implements AuthService {
  ApiAuthService({ApiClient? client, TokenStore? tokenStore})
    : _api = client ?? ApiClient(),
      _tokens = tokenStore ?? const SecureTokenStore();

  final ApiClient _api;
  final TokenStore _tokens;
  AuthUser? _user;

  /// How long app launch waits for `GET /auth/me` before showing sign-in.
  static const Duration _restoreTimeout = Duration(seconds: 8);

  /// How long sign-out waits for the server before signing out locally anyway.
  static const Duration _signOutTimeout = Duration(seconds: 5);

  @override
  AuthUser? get currentUser => _user;

  @override
  Future<AuthUser?> restoreSession() async {
    final token = await _readToken();
    if (token == null) return null;

    _api.token = token;
    try {
      final json = await _api.get('/auth/me').timeout(_restoreTimeout);
      return _user = _parseUser(json);
    } on ApiException catch (e) {
      _api.token = null;
      // Expired, or revoked by a password reset: forget it. Other failures
      // (offline, server error) keep the token so the next launch retries.
      if (e.statusCode == 401 || e.statusCode == 403) await _deleteToken();
      return null;
    } on TimeoutException {
      _api.token = null;
      return null;
    }
  }

  @override
  Future<AuthResult> signIn({
    required String email,
    required String password,
    bool rememberMe = false,
  }) => _startSession(
    '/auth/login',
    {'email': email, 'password': password},
    remember: rememberMe,
    formFields: const {'email', 'password'},
  );

  @override
  Future<AuthResult> signUp({
    required String name,
    required String email,
    required String password,
    ShoppingFor shoppingFor = ShoppingFor.unspecified,
  }) => _startSession(
    '/auth/signup',
    {
      'name': name,
      'email': email,
      'password': password,
      if (shoppingFor != ShoppingFor.unspecified)
        'gender': shoppingFor.apiValue,
    },
    remember: true,
    formFields: const {'name', 'email', 'password'},
  );

  @override
  Future<void> signOut() async {
    if (_api.token != null) {
      try {
        await _api.post('/auth/logout').timeout(_signOutTimeout);
      } on ApiException {
        // Already expired, or offline. The local sign-out below still applies.
      } on TimeoutException {
        // Same as above.
      }
    }
    _api.token = null;
    _user = null;
    await _deleteToken();
  }

  @override
  Future<AuthResult> requestPasswordReset(String email) async {
    try {
      final json = await _api.post('/auth/forgot-password', {'email': email});
      final message = json['message'];
      return AuthResult.success(notice: message is String ? message : null);
    } on ApiException catch (e) {
      return _failure(e, formFields: const {'email'});
    }
  }

  @override
  Future<AuthResult> verifyPasswordResetCode(String email, String code) async {
    try {
      await _api.post('/auth/verify-reset-code', {
        'email': email,
        'code': code,
      });
      return const AuthResult.success();
    } on ApiException catch (e) {
      // Code problems ("That code is incorrect. 3 attempts left.") are shown
      // under the code boxes as the form error.
      return _failure(e, formFields: const {});
    }
  }

  @override
  Future<AuthResult> resetPassword({
    required String email,
    required String code,
    required String password,
  }) => _startSession(
    '/auth/reset-password',
    {'email': email, 'code': code, 'password': password},
    remember: true,
    formFields: const {'password'},
  );

  /// Calls an endpoint that returns `{ token, expiresAt, user }` and signs in.
  Future<AuthResult> _startSession(
    String path,
    Map<String, Object?> body, {
    required bool remember,
    required Set<String> formFields,
  }) async {
    try {
      final json = await _api.post(path, body);
      final token = json['token'];
      if (token is! String || token.isEmpty) {
        throw const ApiException(ApiException.genericMessage);
      }
      final user = _parseUser(json);

      if (remember) {
        await _writeToken(token);
      } else {
        await _deleteToken();
      }
      _api.token = token;
      _user = user;
      return const AuthResult.success();
    } on ApiException catch (e) {
      return _failure(e, formFields: formFields);
    }
  }

  static AuthUser _parseUser(Map<String, dynamic> json) {
    final user = json['user'];
    if (user is Map<String, dynamic> && user['id'] is num) {
      return AuthUser.fromJson(user);
    }
    throw const ApiException(ApiException.genericMessage);
  }

  /// Shows the API's per-field messages under the fields the form has, and
  /// everything else as the form-level error.
  static AuthResult _failure(
    ApiException e, {
    required Set<String> formFields,
  }) {
    final fieldErrors = {
      for (final MapEntry(:key, :value) in e.fields.entries)
        if (formFields.contains(key)) key: value,
    };
    return AuthResult.failure(
      error: fieldErrors.isEmpty ? e.message : null,
      fieldErrors: fieldErrors,
    );
  }

  // Keychain / keystore failures shouldn't block signing in: worst case the
  // session only lasts until the app is closed.

  Future<String?> _readToken() async {
    try {
      final token = await _tokens.read();
      return token == null || token.isEmpty ? null : token;
    } on Exception {
      return null;
    }
  }

  Future<void> _writeToken(String token) async {
    try {
      await _tokens.write(token);
    } on Exception {
      // See above.
    }
  }

  Future<void> _deleteToken() async {
    try {
      await _tokens.delete();
    } on Exception {
      // See above.
    }
  }
}
