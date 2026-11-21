import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../features/auth/data/auth_service.dart';
import 'routes.dart';

class OgBanditsApp extends StatelessWidget {
  const OgBanditsApp({super.key, required this.authService});

  final AuthService authService;

  @override
  Widget build(BuildContext context) {
    return AuthScope(
      service: authService,
      child: MaterialApp(
        title: 'OG BANDITS 47',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        initialRoute: AppRoutes.splash,
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    );
  }
}
