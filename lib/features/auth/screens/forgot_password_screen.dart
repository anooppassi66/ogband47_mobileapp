import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/auth_layout.dart';
import '../../../core/widgets/fade_in_up.dart';
import '../../../core/widgets/form_parts.dart';
import '../../../core/widgets/lucide_icon.dart';
import '../../../core/widgets/ob_button.dart';
import '../../../core/widgets/ob_text_field.dart';
import '../../../core/widgets/underline_link.dart';
import '../data/auth_service.dart';
import '../data/validators.dart';
import '../widgets/otp_input.dart';
import '../widgets/step_indicator.dart';

enum _Step { email, verify, password, done }

/// Account recovery — the "Forgot password?" modal from
/// https://www.ogbandits47.com/login as a full screen:
/// email → 6-digit OTP → new password → done.
///
/// Resetting the password signs the customer in on this device (and out
/// everywhere else), so "Continue" goes straight to their account.
///
/// Server rules: a code lasts 15 minutes and allows 5 tries (verify and reset
/// each use one); only the newest code works; a new code can be sent once a
/// minute, which is why "Resend code" counts down from 60 seconds.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialEmail});

  /// Pre-fills the email step (e.g. with what was typed on the login form).
  final String? initialEmail;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static const _stepLabels = ['Email', 'Verify', 'New Password'];
  static const _resendCooldown = 60;
  static const _codeLength = 6;

  late final _emailInput = TextEditingController(text: widget.initialEmail);
  final _otp = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirmPassword = TextEditingController();
  final _confirmFocus = FocusNode();

  _Step _step = _Step.email;
  String _email = '';

  /// The code that passed `verify-reset-code`; sent again with the new
  /// password.
  String? _code;
  String? _notice;
  String? _error;
  Map<String, String> _fieldErrors = const {};
  bool _busy = false;
  int _resendIn = 0;
  Timer? _resendTimer;

  @override
  void dispose() {
    _resendTimer?.cancel();
    _emailInput.dispose();
    _otp.dispose();
    _newPassword.dispose();
    _confirmPassword.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  AuthService get _auth => AuthScope.of(context);

  void _clearFieldError(String field) {
    if (_fieldErrors.containsKey(field)) {
      setState(() => _fieldErrors = Map.of(_fieldErrors)..remove(field));
    }
  }

  void _startResendCountdown() {
    _resendTimer?.cancel();
    _resendIn = _resendCooldown;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      setState(() => _resendIn--);
      if (_resendIn <= 0) timer.cancel();
    });
  }

  // Step 1 (and "Resend code").
  Future<void> _sendCode(String email) async {
    final invalid = Validators.email(email);
    if (invalid != null) {
      setState(() {
        _fieldErrors = {'email': invalid};
        _error = null;
      });
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
      _fieldErrors = const {};
    });

    final result = await _auth.requestPasswordReset(email);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (result.ok) {
        _email = email;
        _notice = result.notice;
        _otp.clear();
        _startResendCountdown();
        _step = _Step.verify;
      } else {
        _error = result.error ?? 'Something went wrong.';
        _fieldErrors = result.fieldErrors;
      }
    });
  }

  // Step 2.
  Future<void> _verifyCode() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });

    final code = _otp.text;
    final result = await _auth.verifyPasswordResetCode(_email, code);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (result.ok) {
        _code = code;
        _newPassword.clear();
        _confirmPassword.clear();
        _step = _Step.password;
      } else {
        _error = result.error ?? 'Something went wrong.';
      }
    });
  }

  // Step 3.
  Future<void> _resetPassword() async {
    FocusScope.of(context).unfocus();
    final password = _newPassword.text;
    final confirm = _confirmPassword.text;
    final errors = <String, String>{
      'password': ?Validators.newPassword(password),
      'confirmPassword': ?Validators.confirmPassword(password, confirm),
    };
    setState(() {
      _fieldErrors = errors;
      _error = null;
    });
    if (errors.isNotEmpty) return;

    setState(() => _busy = true);
    final result = await _auth.resetPassword(
      email: _email,
      code: _code!,
      password: password,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (result.ok) {
        TextInput.finishAutofillContext();
        _step = _Step.done;
      } else {
        _fieldErrors = result.fieldErrors;
        _error = result.error;
      }
    });
  }

  /// After a reset the customer is signed in, so leaving goes to their
  /// account rather than back to sign-in.
  void _continueToAccount() {
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.account, (_) => false);
  }

  void _startOver() {
    setState(() {
      _error = null;
      _fieldErrors = const {};
      _step = _Step.email;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step != _Step.done,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _continueToAccount();
      },
      child: _buildLayout(),
    );
  }

  Widget _buildLayout() {
    return AuthLayout(
      centerVertically: false,
      topAction: _CloseButton(onTap: () => Navigator.of(context).maybePop()),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FadeInUp(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ACCOUNT RECOVERY', style: AppText.eyebrowTight),
                const SizedBox(height: 4),
                Text('Forgot Password', style: AppText.display()),
              ],
            ),
          ),
          const SizedBox(height: 24),
          if (_step != _Step.done) ...[
            StepIndicator(steps: _stepLabels, current: _step.index),
            const SizedBox(height: 32),
          ],
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            switchInCurve: kBrandEase,
            switchOutCurve: Curves.easeIn,
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.topCenter,
              children: [...previous, ?current],
            ),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, 0.03),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: KeyedSubtree(
              key: ValueKey(_step),
              child: switch (_step) {
                _Step.email => _buildEmailStep(),
                _Step.verify => _buildVerifyStep(),
                _Step.password => _buildPasswordStep(),
                _Step.done => _buildDoneStep(),
              },
            ),
          ),
        ],
      ),
    );
  }

  static final TextStyle _relaxed = AppText.lead().copyWith(height: 1.625);

  Widget _buildEmailStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          "Enter the email linked to your account and we'll send you a "
          '6-digit code.',
          style: _relaxed,
        ),
        const SizedBox(height: 24),
        AutofillGroup(
          child: ObTextField(
            label: 'Email',
            icon: LucideGlyph.mail,
            controller: _emailInput,
            hintText: 'you@example.com',
            autofocus: _emailInput.text.isEmpty,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.send,
            autofillHints: const [AutofillHints.email],
            errorText: _fieldErrors['email'],
            onChanged: (_) => _clearFieldError('email'),
            onSubmitted: (v) => _sendCode(v.trim()),
          ),
        ),
        const SizedBox(height: 24),
        if (_error != null) ...[
          FieldError(_error, textAlign: TextAlign.center),
          const SizedBox(height: 16),
        ],
        ObButton(
          label: 'Send OTP',
          loadingLabel: 'Sending Code…',
          loading: _busy,
          onPressed: () => _sendCode(_emailInput.text.trim()),
        ),
      ],
    );
  }

  Widget _buildVerifyStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_notice != null) ...[
          Text(_notice!, style: _relaxed),
          const SizedBox(height: 4),
        ],
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6,
          children: [
            Text(
              _email,
              style: AppText.bodySmall.copyWith(color: AppColors.ink),
            ),
            UnderlineLink(
              text: 'Change',
              style: AppText.caption,
              onTap: _busy ? null : _startOver,
            ),
          ],
        ),
        const SizedBox(height: 16),
        const FieldLabel('Enter Code'),
        const SizedBox(height: 8),
        OtpInput(controller: _otp, length: _codeLength),
        if (_error != null) ...[
          const SizedBox(height: 6),
          FieldError(_error, textAlign: TextAlign.center),
        ],
        const SizedBox(height: 24),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _otp,
          builder: (context, value, _) => ObButton(
            label: 'Verify OTP',
            loadingLabel: 'Verifying…',
            loading: _busy,
            onPressed: value.text.length == _codeLength ? _verifyCode : null,
          ),
        ),
        const SizedBox(height: 12),
        InlinePrompt(
          prompt: "Didn't get it?",
          style: AppText.caption,
          action: _resendIn > 0
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Resend in ${_resendIn}s',
                    style: AppText.caption.copyWith(color: AppColors.ink40),
                  ),
                )
              : UnderlineLink(
                  text: 'Resend code',
                  style: AppText.caption.copyWith(color: AppColors.ink),
                  onTap: _busy ? null : () => _sendCode(_email),
                ),
        ),
      ],
    );
  }

  Widget _buildPasswordStep() {
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Code verified. Choose a new password for $_email.',
            style: _relaxed,
          ),
          const SizedBox(height: 24),
          ObTextField(
            label: 'New Password',
            icon: LucideGlyph.lock,
            controller: _newPassword,
            hintText: '••••••••',
            obscurable: true,
            autofocus: true,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            errorText: _fieldErrors['password'],
            onChanged: (_) => _clearFieldError('password'),
            onSubmitted: (_) => _confirmFocus.requestFocus(),
          ),
          const SizedBox(height: 20),
          ObTextField(
            label: 'Confirm New Password',
            icon: LucideGlyph.lock,
            controller: _confirmPassword,
            focusNode: _confirmFocus,
            hintText: '••••••••',
            obscurable: true,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.newPassword],
            errorText: _fieldErrors['confirmPassword'],
            onChanged: (_) => _clearFieldError('confirmPassword'),
            onSubmitted: (_) => _resetPassword(),
          ),
          const SizedBox(height: 24),
          if (_error != null) ...[
            FieldError(_error, textAlign: TextAlign.center),
            const SizedBox(height: 16),
          ],
          ObButton(
            label: 'Reset Password',
            loadingLabel: 'Saving…',
            loading: _busy,
            onPressed: _resetPassword,
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Center(child: _StartOverButton(onTap: _busy ? null : _startOver)),
          ],
        ],
      ),
    );
  }

  Widget _buildDoneStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          const LucideIcon(
            LucideGlyph.circleCheck,
            size: 44,
            strokeWidth: 1.25,
            color: AppColors.olive,
          ),
          const SizedBox(height: 16),
          const Text(
            'Password Reset',
            style: AppText.heading,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            "Your password has been updated. You're signed in on this device "
            'and signed out everywhere else.',
            style: AppText.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          ObButton(label: 'Continue', onPressed: _continueToAccount),
        ],
      ),
    );
  }
}

/// `absolute right-4 top-4 text-ink/40 hover:text-ink` close control.
class _CloseButton extends StatefulWidget {
  const _CloseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_CloseButton> createState() => _CloseButtonState();
}

class _CloseButtonState extends State<_CloseButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Close',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: LucideIcon(
              LucideGlyph.x,
              size: 20,
              color: _pressed ? AppColors.ink : AppColors.ink40,
            ),
          ),
        ),
      ),
    );
  }
}

/// "← Start over" text button shown after a failed reset.
class _StartOverButton extends StatelessWidget {
  const _StartOverButton({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const LucideIcon(
                LucideGlyph.arrowLeft,
                size: 13,
                color: AppColors.ink55,
              ),
              const SizedBox(width: 6),
              Text('Start over', style: AppText.caption),
            ],
          ),
        ),
      ),
    );
  }
}
