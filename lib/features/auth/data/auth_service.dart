import 'package:flutter/widgets.dart';

import 'auth_models.dart';

/// Auth operations used by the login, signup and forgot-password screens.
///
/// The method set matches the website's server actions (`login`, signup,
/// `requestPasswordReset`, `verifyPasswordResetOtp`, `completePasswordReset`).
/// Replace [MockAuthService] with a real implementation that calls your API.
abstract interface class AuthService {
  Future<AuthResult> signIn({
    required String email,
    required String password,
    bool rememberMe = false,
  });

  Future<AuthResult> signUp({
    required String name,
    required String email,
    required String password,
    ShoppingFor shoppingFor = ShoppingFor.unspecified,
  });

  Future<AuthResult> requestPasswordReset(String email);

  Future<AuthResult> verifyPasswordResetOtp(String email, String code);

  Future<AuthResult> completePasswordReset({
    required String email,
    required String resetToken,
    required String password,
    required String confirmPassword,
  });
}

/// Offline stand-in that simulates network latency and always succeeds
/// (any 6-digit code is accepted).
class MockAuthService implements AuthService {
  MockAuthService({this.latency = const Duration(milliseconds: 900)});

  final Duration latency;

  Future<void> _wait() => Future<void>.delayed(latency);

  @override
  Future<AuthResult> signIn({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    await _wait();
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
    return const AuthResult.success();
  }

  @override
  Future<AuthResult> requestPasswordReset(String email) async {
    await _wait();
    return const AuthResult.success(
      notice: 'If an account exists, we\'ve sent a 6-digit code to',
    );
  }

  @override
  Future<AuthResult> verifyPasswordResetOtp(String email, String code) async {
    await _wait();
    return const AuthResult.success(resetToken: 'mock-reset-token');
  }

  @override
  Future<AuthResult> completePasswordReset({
    required String email,
    required String resetToken,
    required String password,
    required String confirmPassword,
  }) async {
    await _wait();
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
