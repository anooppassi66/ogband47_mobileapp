/// "Shopping For" preference on the signup form (`name="gender"` on the site).
enum ShoppingFor {
  unspecified('', 'Prefer not to say'),
  male('male', "Men's Fashion"),
  female('female', "Women's Fashion");

  const ShoppingFor(this.apiValue, this.label);

  /// Value the API stores for this option (`gender`).
  final String apiValue;
  final String label;

  /// The option for an API `gender` value (`null` → [unspecified]).
  static ShoppingFor fromApi(String? value) => values.firstWhere(
    (option) => option != unspecified && option.apiValue == value,
    orElse: () => unspecified,
  );
}

/// A signed-in customer, as returned by the API (`user`).
class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    this.role = 'customer',
    this.gender,
    this.createdAt,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: (json['id'] as num).toInt(),
    name: json['name'] as String? ?? '',
    email: json['email'] as String? ?? '',
    role: json['role'] as String? ?? 'customer',
    gender: json['gender'] as String?,
    createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '')?.toLocal(),
  );

  final int id;
  final String name;
  final String email;
  final String role;

  /// `"male"`, `"female"` or null.
  final String? gender;
  final DateTime? createdAt;

  ShoppingFor get shoppingFor => ShoppingFor.fromApi(gender);
}

/// Result of an auth call: `{ ok, error, fieldErrors, notice }`.
class AuthResult {
  const AuthResult._({
    required this.ok,
    this.error,
    this.fieldErrors = const {},
    this.notice,
  });

  const AuthResult.success({String? notice}) : this._(ok: true, notice: notice);

  const AuthResult.failure({
    String? error,
    Map<String, String> fieldErrors = const {},
  }) : this._(ok: false, error: error, fieldErrors: fieldErrors);

  final bool ok;

  /// Form-level error message.
  final String? error;

  /// Per-field errors keyed by field name (`email`, `password`, `code`, …).
  final Map<String, String> fieldErrors;

  /// Informational message (e.g. "If an account exists … we've sent a code").
  final String? notice;
}
