import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/app.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/api_auth_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(AppTheme.overlayStyle);

  // API base URL: ApiConfig.baseUrl (override with --dart-define=API_BASE_URL=…).
  // For offline UI work, pass MockAuthService() instead.
  runApp(OgBanditsApp(authService: ApiAuthService()));
}
