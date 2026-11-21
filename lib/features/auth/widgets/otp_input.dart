import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

/// Six-box code entry (`h-12 border border-ink/15 font-serif text-xl`).
///
/// A single invisible [TextField] drives the boxes, so typing, backspace,
/// SMS one-time-code autofill and pasting a whole code all work natively.
/// Long-press the boxes to paste from the clipboard.
class OtpInput extends StatefulWidget {
  const OtpInput({
    super.key,
    required this.controller,
    this.length = 6,
    this.autofocus = true,
  });

  final TextEditingController controller;
  final int length;
  final bool autofocus;

  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput>
    with SingleTickerProviderStateMixin {
  final _focusNode = FocusNode();
  late final AnimationController _caret = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(OtpInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onChanged);
      widget.controller.addListener(_onChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    _focusNode.dispose();
    _caret.dispose();
    super.dispose();
  }

  void _onChanged() {
    // Keep the caret at the end so edits always happen on the last digit.
    final value = widget.controller.value;
    final end = value.text.length;
    if (value.selection.baseOffset != end ||
        value.selection.extentOffset != end) {
      widget.controller.selection = TextSelection.collapsed(offset: end);
    }
    setState(() {});
  }

  void _onFocusChanged() {
    if (_focusNode.hasFocus && !MediaQuery.disableAnimationsOf(context)) {
      _caret.repeat();
    } else {
      // Solid caret when unfocused or when reduced motion is requested.
      _caret.value = 0;
    }
    setState(() {});
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final digits = (data?.text ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty || !mounted) return;
    final code = digits.substring(0, math.min(digits.length, widget.length));
    widget.controller.value = TextEditingValue(
      text: code,
      selection: TextSelection.collapsed(offset: code.length),
    );
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final code = widget.controller.text;
    final focused = _focusNode.hasFocus;
    final activeIndex = math.min(code.length, widget.length - 1);

    return Semantics(
      label: 'Enter the ${widget.length}-digit code',
      value: code,
      textField: true,
      child: Stack(
        children: [
          // Off-screen-ish input that owns the keyboard + autofill.
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: widget.controller,
                focusNode: _focusNode,
                autofocus: widget.autofocus,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                showCursor: false,
                enableInteractiveSelection: false,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(widget.length),
                ],
                decoration: const InputDecoration.collapsed(hintText: null),
              ),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _focusNode.requestFocus,
            onLongPress: _pasteFromClipboard,
            child: ExcludeSemantics(
              child: Row(
                children: [
                  for (var i = 0; i < widget.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: _DigitBox(
                        digit: i < code.length ? code[i] : '',
                        active: focused && i == activeIndex,
                        caret: _caret,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DigitBox extends StatelessWidget {
  const _DigitBox({
    required this.digit,
    required this.active,
    required this.caret,
  });

  final String digit;
  final bool active;
  final Animation<double> caret;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 640;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      height: wide ? 56 : 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: active ? AppColors.ink : AppColors.ink15),
      ),
      child: digit.isNotEmpty
          ? Text(
              digit,
              style: AppText.display(
                fontSize: 20,
              ).copyWith(fontWeight: FontWeight.w400, height: 1.4),
            )
          : active
          ? FadeTransition(
              opacity: TweenSequence<double>([
                TweenSequenceItem(tween: ConstantTween(1), weight: 1),
                TweenSequenceItem(tween: ConstantTween(0), weight: 1),
              ]).animate(caret),
              child: Container(width: 1.2, height: 20, color: AppColors.ink),
            )
          : null,
    );
  }
}
