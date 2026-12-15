import 'package:flutter/material.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/di/injection_container.dart';
import 'core/firebase/loom_firebase.dart';

/// Entry point of the Loons Group shopper app.
///
/// The catalogue comes from Firebase by default; run with
/// `--dart-define=LOOM_BACKEND=bundled` to use the catalogue bundled with
/// the app instead (offline, no Firebase calls).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.fromEnvironment();
  if (config.backend == DataBackend.firebase) {
    await LoomFirebase.initialize();
  }
  configureShopperDependencies(config: config);
  runApp(const LoomApp());
}
