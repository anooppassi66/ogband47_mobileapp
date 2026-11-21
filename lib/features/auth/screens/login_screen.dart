import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/auth_layout.dart';
import '../../../core/widgets/brand_logo.dart';
import '../../../core/widgets/fade_in_up.dart';
import '../../../core/widgets/form_parts.dart';
import '../../../core/widgets/lucide_icon.dart';
import '../../../core/widgets/ob_button.dart';
import '../../../core/widgets/ob_checkbox.dart';
import '../../../core/widgets/ob_text_field.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/underline_link.dart';
import '../data/auth_service.dart';
import '../data/validators.dart';

/// Sign in — mirrors https://www.ogbandits47.com/login (without menu/footer).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();

  bool _rememberMe = false;
  bool _submitting = false;
  bool _attempted = false;
  Map<String, String> _errors = const {};
  String? _formError;
  String? _notice;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _clearError(String field) {
    if (_errors.containsKey(field)) {
      setState(() => _errors = Map.of(_errors)..remove(field));
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final email = _email.text.trim();
    final password = _password.text;

    final errors = <String, String>{
      'email': ?Validators.email(email),
      'password': ?Validators.currentPassword(password),
    };
    setState(() {
      _attempted = true;
      _errors = errors;
      _formError = null;
    });
    if (errors.isNotEmpty) return;

    setState(() => _submitting = true);
    final result = await AuthScope.of(
      context,
    ).signIn(email: email, password: password, rememberMe: _rememberMe);
    if (!mounted) return;

    setState(() {
      _submitting = false;
      _errors = result.fieldErrors;
      _formError = result.ok ? null : result.error;
    });
    if (result.ok) {
      TextInput.finishAutofillContext();
      showBrandSnackBar(context, 'Welcome back — you are signed in.');
    }
  }

  Future<void> _openForgotPassword() async {
    final reset = await Navigator.of(
      context,
    ).pushNamed<bool>(AppRoutes.forgotPassword, arguments: _email.text.trim());
    if (reset == true && mounted) {
      setState(() {
        _attempted = false;
        _notice =
            'Your password has been reset. Sign in with your new password.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final notice = _attempted ? null : _notice;

    return AuthLayout(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: BrandLogo()),
          const SizedBox(height: 32),
          const FadeInUp(
            child: SectionHeader(
              eyebrow: 'Welcome Back',
              title: 'Sign In',
              subtitle: 'Access your orders, wishlist, and saved details.',
            ),
          ),
          const SizedBox(height: 40),
          FormCard(
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (notice != null) ...[
                    NoticeBanner(notice),
                    const SizedBox(height: 24),
                  ],
                  ObTextField(
                    label: 'Email',
                    icon: LucideGlyph.mail,
                    controller: _email,
                    hintText: 'you@example.com',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    errorText: _errors['email'],
                    onChanged: (_) => _clearError('email'),
                    onSubmitted: (_) => _passwordFocus.requestFocus(),
                  ),
                  const SizedBox(height: 20),
                  ObTextField(
                    label: 'Password',
                    icon: LucideGlyph.lock,
                    controller: _password,
                    focusNode: _passwordFocus,
                    hintText: '••••••••',
                    obscurable: true,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    errorText: _errors['password'],
                    onChanged: (_) => _clearError('password'),
                    onSubmitted: (_) => _submit(),
                  ),
                  // The row's links carry 8px touch padding, so these gaps
                  // land on the site's mb-3 / mb-6 visually.
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: ObCheckbox(
                            value: _rememberMe,
                            label: 'Remember me',
                            onChanged: (v) => setState(() => _rememberMe = v),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      UnderlineLink(
                        text: 'Forgot password?',
                        style: AppText.caption,
                        onTap: _submitting ? null : _openForgotPassword,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ObButton(
                    label: 'Sign In',
                    loadingLabel: 'Signing In…',
                    loading: _submitting,
                    onPressed: _submit,
                  ),
                  if (_formError != null) ...[
                    const SizedBox(height: 10),
                    FieldError(_formError, textAlign: TextAlign.center),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          InlinePrompt(
            prompt: 'New here?',
            action: UnderlineLink(
              text: 'Create an account',
              style: AppText.bodySmall.copyWith(color: AppColors.ink),
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.register),
            ),
          ),
        ],
      ),
    );
  }
}
