import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

/// "1. Email — 2. Verify — 3. New Password" progress rail from the site's
/// account-recovery modal.
class StepIndicator extends StatelessWidget {
  const StepIndicator({super.key, required this.steps, required this.current});

  final List<String> steps;

  /// Zero-based index of the active step; earlier steps also show as done.
  final int current;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Step ${current + 1} of ${steps.length}: ${steps[current]}',
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: 2,
                    color: i <= current ? AppColors.ink : AppColors.ink10,
                  ),
                  const SizedBox(height: 8),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 300),
                    style: AppText.step.copyWith(
                      color: i <= current ? AppColors.ink : AppColors.ink35,
                    ),
                    child: Text('${i + 1}. ${steps[i].toUpperCase()}'),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
