import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// `border border-ink/10 p-8 sm:p-10` — the outlined form panel.
class FormCard extends StatelessWidget {
  const FormCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 640;
    return Container(
      padding: EdgeInsets.all(wide ? 40 : 32),
      decoration: BoxDecoration(border: Border.all(color: AppColors.ink10)),
      child: child,
    );
  }
}

/// Uppercase field label, with an optional lower-case suffix such as
/// "(optional)".
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key, this.suffix});

  final String text;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: text.toUpperCase(),
        children: [
          if (suffix != null)
            TextSpan(
              text: ' $suffix',
              style: AppText.fieldLabel.copyWith(
                color: AppColors.ink35,
                letterSpacing: 11 * 0.14,
              ),
            ),
        ],
      ),
      style: AppText.fieldLabel,
    );
  }
}

/// Inline field error: `mt-1.5 text-xs text-red-600`.
class FieldError extends StatelessWidget {
  const FieldError(this.message, {super.key, this.textAlign});

  final String? message;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      alignment: Alignment.topCenter,
      child: message == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(top: 6),
              child: SizedBox(
                width: double.infinity,
                child: Text(
                  message,
                  style: AppText.error,
                  textAlign: textAlign,
                ),
              ),
            ),
    );
  }
}

/// Success notice: `border border-olive/30 bg-olive/5 px-4 py-3 text-xs text-olive`.
class NoticeBanner extends StatelessWidget {
  const NoticeBanner(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.olive05,
        border: Border.all(color: AppColors.olive30),
      ),
      child: Text(
        message,
        style: AppText.caption.copyWith(color: AppColors.olive),
      ),
    );
  }
}

/// "New here? Create an account" style footer line under a form.
class InlinePrompt extends StatelessWidget {
  const InlinePrompt({
    super.key,
    required this.prompt,
    required this.action,
    this.style = AppText.bodySmall,
  });

  final String prompt;
  final Widget action;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        Text(prompt, style: style),
        action,
      ],
    );
  }
}

void showBrandSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
