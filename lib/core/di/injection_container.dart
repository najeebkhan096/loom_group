import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';

import '../../features/products/products_dependencies.dart';
import '../config/app_config.dart';
import '../firebase/loom_firebase.dart';

/// The application's service locator.
///
/// Use it only at composition points: `main`, route builders and
/// `BlocProvider.create`. Classes receive their dependencies through their
/// constructors and never look them up themselves, so each stays testable
/// in isolation.
final GetIt sl = GetIt.instance;

/// Builds the object graph. Call once, before `runApp`, and after
/// `LoomFirebase.initialize()` when [AppConfig.backend] is Firebase.
///
/// Every parameter has a production default. Tests pass a fresh [getIt]
/// container, a fake [assetBundle], a zero-latency [config] and, to test
/// the Firebase wiring, an in-memory [firestore].
void configureDependencies({
  GetIt? getIt,
  AppConfig? config,
  AssetBundle? assetBundle,
  FirebaseFirestore? firestore,
}) {
  final container = getIt ?? sl;
  final appConfig = config ?? AppConfig.fromEnvironment();

  container.registerSingleton<AppConfig>(appConfig);

  if (appConfig.backend == DataBackend.firebase) {
    container.registerLazySingleton<FirebaseFirestore>(
      () => firestore ?? LoomFirebase.firestore(),
    );
  }

  registerProductsDependencies(
    container,
    config: appConfig,
    assetBundle: assetBundle ?? rootBundle,
  );
}
