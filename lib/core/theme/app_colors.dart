import 'package:flutter/material.dart';

/// Brand palette taken from ogbandits47.com (`--color-*` tokens).
///
/// The site leans heavily on Tailwind opacity modifiers such as `text-ink/55`,
/// so the commonly used ink tints are exposed as constants too.
abstract final class AppColors {
  static const Color ink = Color(0xFF0A0A0A);
  static const Color paper = Color(0xFFFAFAF7);
  static const Color olive = Color(0xFF39402A);
  static const Color oliveMuted = Color(0xFF5A6245);
  static const Color sand = Color(0xFFEDEDE8);

  /// Tailwind `red-600` (hex fallback used by the site).
  static const Color error = Color(0xFFE40014);

  // ink/xx tints
  static const Color ink10 = Color(0x1A0A0A0A);
  static const Color ink15 = Color(0x260A0A0A);
  static const Color ink30 = Color(0x4D0A0A0A);
  static const Color ink35 = Color(0x590A0A0A);
  static const Color ink40 = Color(0x660A0A0A);
  static const Color ink50 = Color(0x800A0A0A);
  static const Color ink55 = Color(0x8C0A0A0A);
  static const Color ink60 = Color(0x990A0A0A);
  static const Color ink70 = Color(0xB30A0A0A);

  // olive/xx tints
  static const Color olive05 = Color(0x0D39402A);
  static const Color olive30 = Color(0x4D39402A);
}
