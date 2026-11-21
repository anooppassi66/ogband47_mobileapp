import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

enum ObButtonVariant {
  /// `bg-ink text-paper hover:bg-olive`
  solid,

  /// `border border-ink text-ink hover:bg-ink hover:text-paper`
  outline,
}

/// The site's primary button: uppercase, 0.14em tracking, square corners.
/// Hover states from the web are mapped to the pressed state on touch.
class ObButton extends StatefulWidget {
  const ObButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.loadingLabel,
    this.variant = ObButtonVariant.solid,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;

  /// While true the button is disabled and shows [loadingLabel].
  final bool loading;
  final String? loadingLabel;
  final ObButtonVariant variant;
  final bool expand;

  @override
  State<ObButton> createState() => _ObButtonState();
}

class _ObButtonState extends State<ObButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.loading;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final solid = widget.variant == ObButtonVariant.solid;
    final active = _pressed && _enabled;

    final background = solid
        ? (active ? AppColors.olive : AppColors.ink)
        : (active ? AppColors.ink : Colors.transparent);
    final foreground = solid || active ? AppColors.paper : AppColors.ink;

    final text = widget.loading
        ? (widget.loadingLabel ?? widget.label)
        : widget.label;

    return Semantics(
      button: true,
      enabled: _enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _enabled ? widget.onPressed : null,
        onTapDown: _enabled ? (_) => _setPressed(true) : null,
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 300),
          opacity: _enabled ? 1 : 0.6,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            width: widget.expand ? double.infinity : null,
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
            decoration: BoxDecoration(
              color: background,
              border: solid ? null : Border.all(color: AppColors.ink),
            ),
            child: Text(
              text.toUpperCase(),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.button.copyWith(color: foreground),
            ),
          ),
        ),
      ),
    );
  }
}
