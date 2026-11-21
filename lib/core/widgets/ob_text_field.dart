import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'form_parts.dart';
import 'lucide_icon.dart';

/// Labelled input with a leading icon, matching the site's
/// `flex items-center gap-2.5 border border-ink/15 px-4 py-3 focus-within:border-ink`.
///
/// Set [obscurable] for password fields to get the show / hide eye toggle.
class ObTextField extends StatefulWidget {
  const ObTextField({
    super.key,
    required this.label,
    required this.icon,
    this.controller,
    this.focusNode,
    this.hintText,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.obscurable = false,
    this.autofocus = false,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final LucideGlyph icon;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hintText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final bool obscurable;
  final bool autofocus;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<ObTextField> createState() => _ObTextFieldState();
}

class _ObTextFieldState extends State<ObTextField> {
  FocusNode? _ownedFocusNode;
  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownedFocusNode ??= FocusNode());

  late bool _obscured = widget.obscurable;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(ObTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownedFocusNode)?.removeListener(_onFocusChange);
      _focusNode.addListener(_onFocusChange);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _ownedFocusNode?.dispose();
    super.dispose();
  }

  void _onFocusChange() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final focused = _focusNode.hasFocus;
    final isSecret = widget.obscurable;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        FieldLabel(widget.label),
        const SizedBox(height: 8),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _focusNode.requestFocus,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: EdgeInsets.only(left: 16, right: isSecret ? 8 : 16),
            decoration: BoxDecoration(
              border: Border.all(
                color: focused ? AppColors.ink : AppColors.ink15,
              ),
            ),
            child: Row(
              children: [
                LucideIcon(widget.icon, color: AppColors.ink35),
                const SizedBox(width: 10),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: TextField(
                      controller: widget.controller,
                      focusNode: _focusNode,
                      autofocus: widget.autofocus,
                      style: AppText.input,
                      cursorColor: AppColors.ink,
                      cursorWidth: 1.2,
                      cursorHeight: 18,
                      keyboardType: widget.keyboardType,
                      textInputAction: widget.textInputAction,
                      textCapitalization: widget.textCapitalization,
                      autofillHints: widget.autofillHints,
                      obscureText: _obscured,
                      obscuringCharacter: '•',
                      autocorrect:
                          !isSecret &&
                          widget.keyboardType != TextInputType.emailAddress,
                      enableSuggestions: !isSecret,
                      onChanged: widget.onChanged,
                      onSubmitted: widget.onSubmitted,
                      decoration: InputDecoration.collapsed(
                        hintText: widget.hintText,
                        hintStyle: AppText.inputHint,
                      ),
                    ),
                  ),
                ),
                if (isSecret) ...[
                  const SizedBox(width: 2),
                  _VisibilityToggle(
                    obscured: _obscured,
                    onTap: () => setState(() => _obscured = !_obscured),
                  ),
                ],
              ],
            ),
          ),
        ),
        FieldError(widget.errorText),
      ],
    );
  }
}

class _VisibilityToggle extends StatefulWidget {
  const _VisibilityToggle({required this.obscured, required this.onTap});

  final bool obscured;
  final VoidCallback onTap;

  @override
  State<_VisibilityToggle> createState() => _VisibilityToggleState();
}

class _VisibilityToggleState extends State<_VisibilityToggle> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.obscured ? 'Show password' : 'Hide password',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        // 32×44 hit area around the 16px icon (text-ink/35 hover:text-ink/70).
        child: SizedBox(
          width: 32,
          height: 44,
          child: Center(
            child: LucideIcon(
              widget.obscured ? LucideGlyph.eye : LucideGlyph.eyeOff,
              color: _pressed ? AppColors.ink70 : AppColors.ink35,
            ),
          ),
        ),
      ),
    );
  }
}
