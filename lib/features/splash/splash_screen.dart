import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brand_logo.dart';
import '../../core/widgets/fade_in_up.dart';
import '../auth/data/auth_models.dart';
import '../auth/data/auth_service.dart';

/// Launch screen: shield mark, Playfair wordmark and the brand tagline
/// ("Buy Luxury. Wear Luxury.") on the site's paper background.
///
/// While it plays, a saved session is restored: signed-in customers go
/// straight to their account, everyone else to sign-in.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  /// Minimum time on screen before moving on.
  static const Duration duration = Duration(milliseconds: 2600);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: SplashScreen.duration,
  )..addStatusListener(_onStatus);

  late final Animation<double> _logo = _interval(0.0, 0.35);
  late final Animation<double> _wordmark = _interval(0.15, 0.5);
  late final Animation<double> _tagline = _interval(0.3, 0.65);
  late final Animation<double> _credit = _interval(0.45, 0.8);
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.2, 0.95, curve: Curves.easeInOut),
  );

  Animation<double> _interval(double begin, double end) => CurvedAnimation(
    parent: _controller,
    curve: Interval(begin, end, curve: kBrandEase),
  );

  bool _started = false;
  late final Future<AuthUser?> _session;

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      precacheImage(const AssetImage(BrandLogo.asset), context);
      _session = _restore(AuthScope.of(context));
    }
  }

  static Future<AuthUser?> _restore(AuthService auth) async {
    try {
      return await auth.restoreSession();
    } catch (_) {
      return null; // Never strand the customer on the splash.
    }
  }

  Future<void> _onStatus(AnimationStatus status) async {
    if (status != AnimationStatus.completed) return;
    final user = await _session;
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushReplacementNamed(user != null ? AppRoutes.account : AppRoutes.login);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final logoSize = width >= 640 ? 132.0 : 108.0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayStyle,
      child: Scaffold(
        backgroundColor: AppColors.paper,
        body: SafeArea(
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _Reveal(
                      animation: _logo,
                      scaleFrom: 0.92,
                      child: BrandLogo(size: logoSize),
                    ),
                    const SizedBox(height: 28),
                    _Reveal(
                      animation: _wordmark,
                      offset: 12,
                      child: Text(
                        'OG BANDITS 47',
                        style: AppText.brand(fontSize: 28),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _Reveal(
                      animation: _tagline,
                      offset: 8,
                      child: Text(
                        'BUY LUXURY. WEAR LUXURY.',
                        style: AppText.eyebrow,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 40,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _ProgressLine(progress: _progress),
                    const SizedBox(height: 28),
                    _Reveal(
                      animation: _credit,
                      offset: 8,
                      child: Column(
                        children: [
                          Text(
                            'PRESENTED BY',
                            style: AppText.tagline,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Harjot Pandheer',
                            style: AppText.brand(fontSize: 16),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Reveal extends StatelessWidget {
  const _Reveal({
    required this.animation,
    required this.child,
    this.offset = 0,
    this.scaleFrom = 1,
  });

  final Animation<double> animation;
  final Widget child;
  final double offset;
  final double scaleFrom;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = animation.value;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, offset * (1 - t)),
            child: Transform.scale(
              scale: scaleFrom + (1 - scaleFrom) * t,
              child: child,
            ),
          ),
        );
      },
    );
  }
}

/// Thin olive loading rule at the bottom of the splash.
class _ProgressLine extends StatelessWidget {
  const _ProgressLine({required this.progress});

  final Animation<double> progress;

  static const double _width = 64;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _width,
      height: 1,
      child: Stack(
        children: [
          const Positioned.fill(child: ColoredBox(color: AppColors.ink10)),
          AnimatedBuilder(
            animation: progress,
            builder: (context, _) => Container(
              width: _width * progress.value,
              color: AppColors.olive,
            ),
          ),
        ],
      ),
    );
  }
}
