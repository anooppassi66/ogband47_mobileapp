import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'lucide_icon.dart';

/// Small square checkbox with label (`h-3.5 w-3.5 accent-ink`, text-xs ink/55).
class ObCheckbox extends StatelessWidget {
  const ObCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.alignTop = false,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;

  /// Align the box with the first line of a multi-line label.
  final bool alignTop;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: value,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: alignTop
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.only(top: alignTop ? 1 : 0),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: value ? AppColors.ink : AppColors.paper,
                    border: Border.all(
                      color: value ? AppColors.ink : AppColors.ink40,
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: value
                      ? const Center(
                          child: LucideIcon(
                            LucideGlyph.check,
                            size: 11,
                            strokeWidth: 3,
                            color: AppColors.paper,
                          ),
                        )
                      : null,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(child: Text(label, style: AppText.caption)),
            ],
          ),
        ),
      ),
    );
  }
}
