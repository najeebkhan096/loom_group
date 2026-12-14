import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';

import '../../core/config/app_config.dart';
import 'data/datasources/product_local_data_source.dart';
import 'data/repositories/firestore_product_repository.dart';
import 'data/repositories/local_product_repository.dart';
import 'domain/repositories/product_repository.dart';
import 'domain/usecases/filter_products.dart';
import 'domain/usecases/get_product_by_id.dart';
import 'domain/usecases/get_product_categories.dart';
import 'domain/usecases/get_products.dart';
import 'presentation/bloc/product_detail/product_detail_cubit.dart';
import 'presentation/bloc/product_list/product_list_bloc.dart';

/// The name of the bundled catalogue's [ProductRepository] when it is not
/// the app's catalogue, for example to seed an empty Firebase store.
const String bundledCatalogue = 'bundledCatalogue';

/// Registers everything the products feature needs.
///
/// This is the only place that decides which [ProductRepository]
/// implementation the app uses, from [AppConfig.backend]:
///
/// * Firebase: `FirestoreProductRepository`. The bundled catalogue is still
///   registered, under [bundledCatalogue], as the admin's starter data.
/// * Bundled: `LocalProductRepository`, reading the JSON file in the app.
///
/// Use cases, BLoCs and widgets depend only on the abstraction, so none of
/// them know which one they get.
void registerProductsDependencies(
  GetIt getIt, {
  required AppConfig config,
  required AssetBundle assetBundle,
}) {
  final usesFirebase = config.backend == DataBackend.firebase;

  // Repositories are singletons, so a catalogue held in memory is shared by
  // the listing and details screens.
  getIt
    ..registerLazySingleton<ProductLocalDataSource>(
      () => AssetProductLocalDataSource(
        bundle: assetBundle,
        latency: usesFirebase ? Duration.zero : config.dataLatency,
        simulatedFailures: usesFirebase ? 0 : config.simulatedFailures,
      ),
    )
    ..registerLazySingleton<ProductRepository>(
      () => LocalProductRepository(getIt()),
      instanceName: bundledCatalogue,
    )
    ..registerLazySingleton<ProductRepository>(
      () => usesFirebase
          ? FirestoreProductRepository(getIt())
          : getIt<ProductRepository>(instanceName: bundledCatalogue),
    );

  getIt
    // Use cases (stateless)
    ..registerLazySingleton(() => GetProducts(getIt()))
    ..registerLazySingleton(() => GetProductById(getIt()))
    ..registerLazySingleton(() => GetProductCategories(getIt()))
    ..registerLazySingleton(() => const FilterProducts())
    // Presentation: factories, so every screen gets a fresh instance that
    // its BlocProvider owns and closes.
    ..registerFactory(
      () => ProductListBloc(
        getProducts: getIt(),
        getProductCategories: getIt(),
        filterProducts: getIt(),
      ),
    )
    ..registerFactory(() => ProductDetailCubit(getProductById: getIt()));
}
