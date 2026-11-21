import 'package:flutter/material.dart';

import '../theme/app_typography.dart';

/// Centred page header used on the login / signup pages:
/// olive eyebrow → Playfair title → muted lead paragraph.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  final String eyebrow;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    // text-3xl → sm:text-4xl → md:text-5xl
    final titleSize = width >= 768 ? 48.0 : (width >= 640 ? 36.0 : 30.0);
    // text-sm → sm:text-base
    final leadSize = width >= 640 ? 16.0 : 14.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          eyebrow.toUpperCase(),
          style: AppText.eyebrow,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          title,
          style: AppText.display(fontSize: titleSize),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Text(
          subtitle,
          style: AppText.lead(fontSize: leadSize),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
