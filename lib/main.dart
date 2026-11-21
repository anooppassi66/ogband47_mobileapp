import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/app.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/auth_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(AppTheme.overlayStyle);

  // Swap MockAuthService for a real API-backed AuthService implementation.
  runApp(OgBanditsApp(authService: MockAuthService()));
}
