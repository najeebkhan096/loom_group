import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';

import '../../features/account/account_dependencies.dart';
import '../../features/orders/orders_dependencies.dart';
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

/// Builds the shopper app's object graph: the shared registrations plus
/// shopper accounts, the cart and orders. Call once, before `runApp`, and after
/// `LoomFirebase.initialize()` when [AppConfig.backend] is Firebase.
void configureShopperDependencies({
  GetIt? getIt,
  AppConfig? config,
  AssetBundle? assetBundle,
  FirebaseFirestore? firestore,
  FirebaseAuth? auth,
}) {
  final container = getIt ?? sl;
  final appConfig = config ?? AppConfig.fromEnvironment();
  configureDependencies(
    getIt: container,
    config: appConfig,
    assetBundle: assetBundle,
    firestore: firestore,
    auth: auth,
  );
  registerAccountDependencies(container, config: appConfig);
  registerOrdersDependencies(container, config: appConfig);
}

/// Builds the registrations both apps share: configuration, Firebase and
/// the product catalogue. Each app's own setup calls this first.
///
/// Every parameter has a production default. Tests pass a fresh [getIt]
/// container, a fake [assetBundle], a zero-latency [config] and, to test
/// the Firebase wiring, in-memory [firestore] and [auth] instances.
void configureDependencies({
  GetIt? getIt,
  AppConfig? config,
  AssetBundle? assetBundle,
  FirebaseFirestore? firestore,
  FirebaseAuth? auth,
}) {
  final container = getIt ?? sl;
  final appConfig = config ?? AppConfig.fromEnvironment();

  container.registerSingleton<AppConfig>(appConfig);

  if (appConfig.backend == DataBackend.firebase) {
    container
      ..registerLazySingleton<FirebaseFirestore>(
        () => firestore ?? LoomFirebase.firestore(),
      )
      ..registerLazySingleton<FirebaseAuth>(
        () => auth ?? FirebaseAuth.instance,
      );
  }

  registerProductsDependencies(
    container,
    config: appConfig,
    assetBundle: assetBundle ?? rootBundle,
  );
}
