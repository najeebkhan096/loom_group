import 'package:flutter/widgets.dart';

import 'admin/admin_app.dart';
import 'admin/admin_dependencies.dart';
import 'core/config/app_config.dart';
import 'core/firebase/loom_firebase.dart';

/// Entry point of the Loons Admin web app:
///
/// ```sh
/// flutter run -d chrome -t lib/main_admin.dart
/// flutter build web -t lib/main_admin.dart
/// ```
///
/// It signs admins in with Firebase Auth and edits the Firestore catalogue.
/// With `--dart-define=LOOM_BACKEND=bundled` it opens as a read-only
/// preview of the bundled catalogue instead, with no account needed.
///
/// The shopper app (`lib/main.dart`) and the admin share the domain, data
/// and design system, but are separate apps: neither ships the other's
/// screens.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.fromEnvironment();
  if (config.backend == DataBackend.firebase) {
    await LoomFirebase.initialize();
  }
  configureAdminDependencies(config: config);
  runApp(const AdminApp());
}
