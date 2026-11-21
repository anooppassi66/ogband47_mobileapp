/// "Shopping For" preference on the signup form (`name="gender"` on the site).
enum ShoppingFor {
  unspecified('', 'Prefer not to say'),
  male('male', "Men's Fashion"),
  female('female', "Women's Fashion");

  const ShoppingFor(this.apiValue, this.label);

  /// Value the website submits for this option.
  final String apiValue;
  final String label;
}

/// Result of an auth call. Mirrors the shape of the site's server actions:
/// `{ ok, error, fieldErrors, notice, resetToken }`.
class AuthResult {
  const AuthResult._({
    required this.ok,
    this.error,
    this.fieldErrors = const {},
    this.notice,
    this.resetToken,
  });

  const AuthResult.success({String? notice, String? resetToken})
    : this._(ok: true, notice: notice, resetToken: resetToken);

  const AuthResult.failure({
    String? error,
    Map<String, String> fieldErrors = const {},
  }) : this._(ok: false, error: error, fieldErrors: fieldErrors);

  final bool ok;

  /// Form-level error message.
  final String? error;

  /// Per-field errors keyed by field name (`email`, `password`, …).
  final Map<String, String> fieldErrors;

  /// Informational message (e.g. "We sent a code to").
  final String? notice;

  /// Token returned after OTP verification, used to set the new password.
  final String? resetToken;
}
