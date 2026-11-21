import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The Lucide icons used on ogbandits47.com, copied path-for-path from the
/// site so they render with the same thin 1.5px stroke.
enum LucideGlyph {
  mail(
    '<path d="m22 7-8.991 5.727a2 2 0 0 1-2.009 0L2 7"/>'
    '<rect x="2" y="4" width="20" height="16" rx="2"/>',
  ),
  lock(
    '<rect width="18" height="11" x="3" y="11" rx="2" ry="2"/>'
    '<path d="M7 11V7a5 5 0 0 1 10 0v4"/>',
  ),
  eye(
    '<path d="M2.062 12.348a1 1 0 0 1 0-.696 10.75 10.75 0 0 1 19.876 0 1 1 0 0 1 0 .696 10.75 10.75 0 0 1-19.876 0"/>'
    '<circle cx="12" cy="12" r="3"/>',
  ),
  eyeOff(
    '<path d="M10.733 5.076a10.744 10.744 0 0 1 11.205 6.575 1 1 0 0 1 0 .696 10.747 10.747 0 0 1-1.444 2.49"/>'
    '<path d="M14.084 14.158a3 3 0 0 1-4.242-4.242"/>'
    '<path d="M17.479 17.499a10.75 10.75 0 0 1-15.417-5.151 1 1 0 0 1 0-.696 10.75 10.75 0 0 1 4.446-5.143"/>'
    '<path d="m2 2 20 20"/>',
  ),
  user(
    '<path d="M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2"/>'
    '<circle cx="12" cy="7" r="4"/>',
  ),
  x('<path d="M18 6 6 18"/><path d="m6 6 12 12"/>'),
  arrowLeft('<path d="m12 19-7-7 7-7"/><path d="M19 12H5"/>'),
  circleCheck('<circle cx="12" cy="12" r="10"/><path d="m16 9-5.5 5.5L8 12"/>'),
  chevronDown('<path d="m6 9 6 6 6-6"/>'),
  check('<path d="M20 6 9 17l-5-5"/>');

  const LucideGlyph(this.body);

  final String body;

  String svg(double strokeWidth) =>
      '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" '
      'viewBox="0 0 24 24" fill="none" stroke="#000" '
      'stroke-width="$strokeWidth" stroke-linecap="round" '
      'stroke-linejoin="round">$body</svg>';
}

class LucideIcon extends StatelessWidget {
  const LucideIcon(
    this.glyph, {
    super.key,
    this.size = 16,
    this.strokeWidth = 1.5,
    required this.color,
    this.semanticLabel,
  });

  final LucideGlyph glyph;
  final double size;
  final double strokeWidth;
  final Color color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.string(
      glyph.svg(strokeWidth),
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }
}
