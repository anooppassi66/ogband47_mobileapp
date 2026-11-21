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
import '../../../core/widgets/ob_select.dart';
import '../../../core/widgets/ob_text_field.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/underline_link.dart';
import '../data/auth_models.dart';
import '../data/auth_service.dart';
import '../data/validators.dart';

/// Create account — mirrors https://www.ogbandits47.com/signup
/// (without menu/footer).
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  ShoppingFor _shoppingFor = ShoppingFor.unspecified;
  bool _acceptedTerms = false;
  bool _submitting = false;
  Map<String, String> _errors = const {};
  String? _formError;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _emailFocus.dispose();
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
    final name = _name.text.trim();
    final email = _email.text.trim();
    final password = _password.text;

    final errors = <String, String>{
      'name': ?Validators.name(name),
      'email': ?Validators.email(email),
      'password': ?Validators.newPassword(password),
      if (!_acceptedTerms)
        'terms': 'Please agree to the Terms of Service and Privacy Policy.',
    };
    setState(() {
      _errors = errors;
      _formError = null;
    });
    if (errors.isNotEmpty) return;

    setState(() => _submitting = true);
    final result = await AuthScope.of(context).signUp(
      name: name,
      email: email,
      password: password,
      shoppingFor: _shoppingFor,
    );
    if (!mounted) return;

    setState(() {
      _submitting = false;
      _errors = result.fieldErrors;
      _formError = result.ok ? null : result.error;
    });
    if (result.ok) {
      TextInput.finishAutofillContext();
      showBrandSnackBar(context, 'Account created. Welcome to OG BANDITS 47.');
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.account, (_) => false);
    }
  }

  void _goToSignIn() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacementNamed(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: BrandLogo()),
          const SizedBox(height: 32),
          const FadeInUp(
            child: SectionHeader(
              eyebrow: 'Join Us',
              title: 'Create Account',
              subtitle:
                  'Sign up for early access, faster checkout, and order tracking.',
            ),
          ),
          const SizedBox(height: 40),
          FormCard(
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ObTextField(
                    label: 'Full Name',
                    icon: LucideGlyph.user,
                    controller: _name,
                    hintText: 'Jordan Rivera',
                    keyboardType: TextInputType.name,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.name],
                    errorText: _errors['name'],
                    onChanged: (_) => _clearError('name'),
                    onSubmitted: (_) => _emailFocus.requestFocus(),
                  ),
                  const SizedBox(height: 20),
                  ObTextField(
                    label: 'Email',
                    icon: LucideGlyph.mail,
                    controller: _email,
                    focusNode: _emailFocus,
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
                    autofillHints: const [AutofillHints.newPassword],
                    errorText: _errors['password'],
                    onChanged: (_) => _clearError('password'),
                  ),
                  const SizedBox(height: 24),
                  ObSelect<ShoppingFor>(
                    label: 'Shopping For',
                    labelSuffix: '(optional)',
                    value: _shoppingFor,
                    options: {
                      for (final option in ShoppingFor.values)
                        option: option.label,
                    },
                    onChanged: (v) => setState(() => _shoppingFor = v),
                    helperText:
                        'Helps us send you relevant new-arrival emails.',
                  ),
                  const SizedBox(height: 14),
                  ObCheckbox(
                    value: _acceptedTerms,
                    alignTop: true,
                    label:
                        'I agree to the Terms of Service and Privacy Policy.',
                    onChanged: (v) {
                      setState(() => _acceptedTerms = v);
                      if (v) _clearError('terms');
                    },
                  ),
                  FieldError(_errors['terms']),
                  const SizedBox(height: 18),
                  ObButton(
                    label: 'Create Account',
                    loadingLabel: 'Creating Account…',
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
            prompt: 'Already have an account?',
            action: UnderlineLink(
              text: 'Sign in',
              style: AppText.bodySmall.copyWith(color: AppColors.ink),
              onTap: _goToSignIn,
            ),
          ),
        ],
      ),
    );
  }
}
