import 'package:flutter/material.dart';

/// The OG BANDITS 47 shield mark (`/logo.PNG` on ogbandits47.com).
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 40});

  static const String asset = 'assets/images/logo.png';

  final double size;

  @override
  Widget build(BuildContext context) {
    // The source PNG is 1024px; decode it at display size to save memory.
    final cacheSize = (size * MediaQuery.devicePixelRatioOf(context)).round();
    return Image.asset(
      asset,
      width: size,
      height: size,
      cacheWidth: cacheSize,
      cacheHeight: cacheSize,
      filterQuality: FilterQuality.high,
      semanticLabel: 'OG BANDITS 47',
    );
  }
}
