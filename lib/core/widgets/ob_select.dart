import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'form_parts.dart';
import 'lucide_icon.dart';

/// A labelled dropdown styled like the site's native `<select>`
/// (`border border-ink/15 px-4 py-3 text-sm`).
class ObSelect<T> extends StatelessWidget {
  const ObSelect({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.labelSuffix,
    this.helperText,
  });

  final String label;
  final String? labelSuffix;
  final T value;

  /// Option values with their display labels, in order.
  final Map<T, String> options;
  final ValueChanged<T> onChanged;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        FieldLabel(label, suffix: labelSuffix),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(border: Border.all(color: AppColors.ink15)),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isDense: true,
              isExpanded: true,
              style: AppText.input,
              dropdownColor: AppColors.paper,
              borderRadius: BorderRadius.zero,
              elevation: 4,
              icon: const LucideIcon(
                LucideGlyph.chevronDown,
                color: AppColors.ink50,
              ),
              items: [
                for (final entry in options.entries)
                  DropdownMenuItem<T>(
                    value: entry.key,
                    child: Text(entry.value, style: AppText.input),
                  ),
              ],
              onChanged: (selected) {
                if (selected != null) onChanged(selected);
              },
            ),
          ),
        ),
        if (helperText != null) ...[
          const SizedBox(height: 6),
          Text(
            helperText!,
            style: AppText.caption.copyWith(color: AppColors.ink40),
          ),
        ],
      ],
    );
  }
}
