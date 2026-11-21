import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

/// Host-side driver for `flutter drive`: saves screenshots taken with
/// `binding.takeScreenshot(name)` to build/screenshots/ (or $SHOT_DIR).
Future<void> main() {
  final dir = Platform.environment['SHOT_DIR'] ?? 'build/screenshots';
  return integrationDriver(
    onScreenshot: (name, bytes, [args]) async {
      final file = File('$dir/$name.png');
      await file.create(recursive: true);
      await file.writeAsBytes(bytes);
      return true;
    },
  );
}
