import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Font families bundled in `assets/fonts` (same as ogbandits47.com).
abstract final class AppFonts {
  /// Body / UI copy — `font-sans` → Inter.
  static const String sans = 'Inter';

  /// Headings & wordmark — `font-serif` → Playfair Display.
  static const String serif = 'PlayfairDisplay';
}

/// Text styles mirroring the Tailwind classes used on the site.
///
/// Letter spacing on the site is expressed in `em`, so it is multiplied by the
/// font size here (Flutter uses logical pixels).
abstract final class AppText {
  static double _em(double fontSize, double em) => fontSize * em;

  /// Wordmark: `font-serif tracking-[0.04em] lining-nums`.
  static TextStyle brand({double fontSize = 20, Color color = AppColors.ink}) =>
      TextStyle(
        fontFamily: AppFonts.serif,
        fontSize: fontSize,
        fontWeight: FontWeight.w400,
        letterSpacing: _em(fontSize, 0.04),
        color: color,
        height: 1.2,
        fontFeatures: const [FontFeature.liningFigures()],
      );

  /// Section eyebrow: `text-[11px] font-medium uppercase tracking-[0.28em] text-olive`.
  static final TextStyle eyebrow = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: _em(11, 0.28),
    height: 16 / 11,
    color: AppColors.olive,
  );

  /// Modal eyebrow (forgot password): same as [eyebrow] but `tracking-[0.14em]`.
  static final TextStyle eyebrowTight = eyebrow.copyWith(
    letterSpacing: _em(11, 0.14),
  );

  /// Page title: `font-serif text-3xl font-medium leading-[1.1]`
  /// (`sm:text-4xl md:text-5xl` on wider screens).
  static TextStyle display({double fontSize = 30}) => TextStyle(
    fontFamily: AppFonts.serif,
    fontSize: fontSize,
    fontWeight: FontWeight.w500,
    height: 1.1,
    color: AppColors.ink,
    fontFeatures: const [FontFeature.liningFigures()],
  );

  /// Smaller serif heading: `font-serif text-2xl`.
  static const TextStyle heading = TextStyle(
    fontFamily: AppFonts.serif,
    fontSize: 24,
    fontWeight: FontWeight.w400,
    height: 32 / 24,
    color: AppColors.ink,
  );

  /// Lead paragraph: `text-sm text-ink/60` (`sm:text-base`).
  static TextStyle lead({double fontSize = 14}) => TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: fontSize,
    height: fontSize == 14 ? 20 / 14 : 24 / 16,
    color: AppColors.ink60,
  );

  /// Field label: `text-[11px] font-medium uppercase tracking-[0.14em] text-ink/50`.
  static final TextStyle fieldLabel = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: _em(11, 0.14),
    height: 16 / 11,
    color: AppColors.ink50,
  );

  /// Input text: `text-sm text-ink`.
  static const TextStyle input = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 14,
    height: 20 / 14,
    color: AppColors.ink,
  );

  /// Input placeholder: `placeholder:text-ink/30`.
  static final TextStyle inputHint = input.copyWith(color: AppColors.ink30);

  /// Button label: `text-xs font-medium uppercase tracking-[0.14em]`.
  static final TextStyle button = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: _em(12, 0.14),
    height: 16 / 12,
  );

  /// Step label: `text-[10px] font-medium uppercase tracking-[0.14em]`.
  static final TextStyle step = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 10,
    fontWeight: FontWeight.w500,
    letterSpacing: _em(10, 0.14),
    height: 14 / 10,
  );

  /// Tagline: `text-[10px] font-medium uppercase tracking-[0.2em]`.
  static final TextStyle tagline = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 10,
    fontWeight: FontWeight.w500,
    letterSpacing: _em(10, 0.2),
    height: 14 / 10,
    color: AppColors.ink55,
  );

  /// Small copy: `text-xs text-ink/55`.
  static const TextStyle caption = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 12,
    height: 16 / 12,
    color: AppColors.ink55,
  );

  /// Body small: `text-sm text-ink/55`.
  static const TextStyle bodySmall = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 14,
    height: 20 / 14,
    color: AppColors.ink55,
  );

  /// Error copy: `text-xs text-red-600`.
  static const TextStyle error = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 12,
    height: 16 / 12,
    color: AppColors.error,
  );
}
