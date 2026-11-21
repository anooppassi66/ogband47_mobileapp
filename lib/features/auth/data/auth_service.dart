import 'package:flutter/widgets.dart';

import 'auth_models.dart';

/// Customer account operations used by the auth and profile screens.
///
/// [ApiAuthService] is the real implementation (`/api/auth/*`);
/// [MockAuthService] is an offline stand-in for tests and UI work.
abstract interface class AuthService {
  /// The signed-in customer, or null when signed out.
  AuthUser? get currentUser;

  /// Loads a saved session and checks it is still valid (`GET /auth/me`).
  /// Returns the customer, or null if there is no usable session.
  Future<AuthUser?> restoreSession();

  /// `POST /auth/login`. With [rememberMe] the session survives app restarts.
  Future<AuthResult> signIn({
    required String email,
    required String password,
    bool rememberMe = false,
  });

  /// `POST /auth/signup`. Signs the new customer in.
  Future<AuthResult> signUp({
    required String name,
    required String email,
    required String password,
    ShoppingFor shoppingFor = ShoppingFor.unspecified,
  });

  /// `POST /auth/logout`. Always clears the local session, even offline.
  Future<void> signOut();

  /// `POST /auth/forgot-password`: emails a 6-digit code.
  Future<AuthResult> requestPasswordReset(String email);

  /// `POST /auth/verify-reset-code`: checks the code before asking for a new
  /// password. Uses up one of the code's 5 tries.
  Future<AuthResult> verifyPasswordResetCode(String email, String code);

  /// `POST /auth/reset-password`: sets the new password and signs the
  /// customer in on this device (and out everywhere else). Also uses a try.
  Future<AuthResult> resetPassword({
    required String email,
    required String code,
    required String password,
  });
}

/// Offline stand-in that simulates network latency and always succeeds
/// (any 6-digit code is accepted).
class MockAuthService implements AuthService {
  MockAuthService({
    this.latency = const Duration(milliseconds: 900),
    AuthUser? signedInAs,
  }) : _user = signedInAs;

  final Duration latency;
  AuthUser? _user;

  Future<void> _wait() => Future<void>.delayed(latency);

  AuthUser _mockUser(String email, {String? name, String? gender}) => AuthUser(
    id: 1,
    name: name ?? 'Jordan Rivera',
    email: email,
    gender: gender,
    createdAt: DateTime(2026, 1, 15),
  );

  @override
  AuthUser? get currentUser => _user;

  @override
  Future<AuthUser?> restoreSession() async => _user;

  @override
  Future<AuthResult> signIn({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    await _wait();
    _user = _mockUser(email);
    return const AuthResult.success();
  }

  @override
  Future<AuthResult> signUp({
    required String name,
    required String email,
    required String password,
    ShoppingFor shoppingFor = ShoppingFor.unspecified,
  }) async {
    await _wait();
    _user = _mockUser(
      email,
      name: name,
      gender: shoppingFor == ShoppingFor.unspecified
          ? null
          : shoppingFor.apiValue,
    );
    return const AuthResult.success();
  }

  @override
  Future<void> signOut() async {
    await _wait();
    _user = null;
  }

  @override
  Future<AuthResult> requestPasswordReset(String email) async {
    await _wait();
    return const AuthResult.success(
      notice:
          "If an account exists for that email, we've sent it a 6-digit "
          'code.',
    );
  }

  @override
  Future<AuthResult> verifyPasswordResetCode(String email, String code) async {
    await _wait();
    return const AuthResult.success();
  }

  @override
  Future<AuthResult> resetPassword({
    required String email,
    required String code,
    required String password,
  }) async {
    await _wait();
    _user = _mockUser(email);
    return const AuthResult.success();
  }
}

/// Makes an [AuthService] available to the widget tree.
class AuthScope extends InheritedWidget {
  const AuthScope({super.key, required this.service, required super.child});

  final AuthService service;

  static AuthService of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AuthScope>();
    assert(scope != null, 'No AuthScope found in context');
    return scope!.service;
  }

  @override
  bool updateShouldNotify(AuthScope oldWidget) => service != oldWidget.service;
}
