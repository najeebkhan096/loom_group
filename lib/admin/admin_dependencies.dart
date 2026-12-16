import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';

import '../core/config/app_config.dart';
import '../core/config/backend_capabilities.dart';
import '../core/di/injection_container.dart';
import '../features/admin_auth/admin_auth_dependencies.dart';
import '../features/catalogue_admin/catalogue_admin_dependencies.dart';
import '../features/order_admin/order_admin_dependencies.dart';

/// Builds the admin's object graph. Call once, before `runApp`, and after
/// `LoomFirebase.initialize()` when [AppConfig.backend] is Firebase.
///
/// The admin reads the same catalogue as the shopper app, so it starts from
/// the shared registrations and adds its own features on top.
///
/// [capabilities] must describe the registered repositories, so by default
/// it follows the backend: Firebase supports accounts and writes, the
/// bundled catalogue supports neither. Tests pass in-memory [firestore] and
/// [auth] instances to exercise the Firebase wiring.
void configureAdminDependencies({
  GetIt? getIt,
  AppConfig? config,
  AssetBundle? assetBundle,
  BackendCapabilities? capabilities,
  FirebaseFirestore? firestore,
  FirebaseAuth? auth,
}) {
  final container = getIt ?? sl;
  final appConfig = config ?? AppConfig.fromEnvironment();
  final usesFirebase = appConfig.backend == DataBackend.firebase;

  configureDependencies(
    getIt: container,
    config: appConfig,
    assetBundle: assetBundle,
    firestore: firestore,
    auth: auth,
  );
  container.registerSingleton<BackendCapabilities>(
    capabilities ??
        (usesFirebase ? BackendCapabilities.full : BackendCapabilities.none),
  );
  registerAdminAuthDependencies(container, config: appConfig);
  registerCatalogueAdminDependencies(container, config: appConfig);
  registerOrderAdminDependencies(container, config: appConfig);
}
