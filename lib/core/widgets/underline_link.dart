import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'fade_in_up.dart';

/// Text link with the site's `.underline-hover` effect: a 1px underline that
/// sweeps in from the left and out to the right. On touch it plays on press.
class UnderlineLink extends StatefulWidget {
  const UnderlineLink({
    super.key,
    required this.text,
    required this.onTap,
    required this.style,
    this.pressedColor = AppColors.ink,
  });

  final String text;
  final VoidCallback? onTap;
  final TextStyle style;

  /// Colour while pressed (`hover:text-ink`).
  final Color pressedColor;

  @override
  State<UnderlineLink> createState() => _UnderlineLinkState();
}

class _UnderlineLinkState extends State<UnderlineLink> {
  bool _active = false;

  void _setActive(bool value) {
    if (_active != value) setState(() => _active = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final color = _active ? widget.pressedColor : widget.style.color;

    return Semantics(
      link: true,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: enabled ? (_) => _setActive(true) : null,
        onTapUp: (_) => _setActive(false),
        onTapCancel: () => _setActive(false),
        child: Opacity(
          opacity: enabled ? 1 : 0.5,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Text(widget.text, style: widget.style.copyWith(color: color)),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: -3,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: _active ? 1 : 0),
                    duration: const Duration(milliseconds: 350),
                    curve: kBrandEase,
                    builder: (context, scale, _) => Transform(
                      alignment: _active
                          ? Alignment.centerLeft
                          : Alignment.centerRight,
                      transform: Matrix4.diagonal3Values(scale, 1, 1),
                      child: Container(height: 1, color: color),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
