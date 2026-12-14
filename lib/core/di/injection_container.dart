import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';

import '../../features/products/products_dependencies.dart';
import '../config/app_config.dart';

/// The application's service locator.
///
/// Use it only at composition points: `main`, route builders and
/// `BlocProvider.create`. Classes receive their dependencies through their
/// constructors and never look them up themselves, so each stays testable
/// in isolation.
final GetIt sl = GetIt.instance;

/// Builds the object graph. Call once, before `runApp`.
///
/// Every parameter has a production default. Tests pass a fresh [getIt]
/// container, a fake [assetBundle] and a zero-latency [config].
void configureDependencies({
  GetIt? getIt,
  AppConfig? config,
  AssetBundle? assetBundle,
}) {
  final container = getIt ?? sl;
  final appConfig = config ?? AppConfig.fromEnvironment();

  container.registerSingleton<AppConfig>(appConfig);

  registerProductsDependencies(
    container,
    config: appConfig,
    assetBundle: assetBundle ?? rootBundle,
  );
}
