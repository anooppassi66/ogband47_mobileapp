/// Client-side checks run before calling the [AuthService].
abstract final class Validators {
  static final RegExp _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static const int minPasswordLength = 8;

  static String? email(String value) {
    final v = value.trim();
    if (v.isEmpty) return 'Please enter your email.';
    if (!_email.hasMatch(v)) return 'Please enter a valid email address.';
    return null;
  }

  static String? name(String value) {
    if (value.trim().length < 2) return 'Please enter your full name.';
    return null;
  }

  /// Password on the sign-in form: only required.
  static String? currentPassword(String value) {
    if (value.isEmpty) return 'Please enter your password.';
    return null;
  }

  /// Password when creating an account or resetting it.
  static String? newPassword(String value) {
    if (value.isEmpty) return 'Please enter a password.';
    if (value.length < minPasswordLength) {
      return 'Password must be at least $minPasswordLength characters.';
    }
    return null;
  }

  static String? confirmPassword(String password, String confirm) {
    if (confirm.isEmpty) return 'Please confirm your new password.';
    if (password != confirm) return 'Passwords do not match.';
    return null;
  }
}
