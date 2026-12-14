import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';

import '../../core/config/app_config.dart';
import 'data/datasources/product_local_data_source.dart';
import 'data/repositories/local_product_repository.dart';
import 'domain/repositories/product_repository.dart';
import 'domain/usecases/filter_products.dart';
import 'domain/usecases/get_product_by_id.dart';
import 'domain/usecases/get_product_categories.dart';
import 'domain/usecases/get_products.dart';
import 'presentation/bloc/product_detail/product_detail_cubit.dart';
import 'presentation/bloc/product_list/product_list_bloc.dart';

/// Registers everything the products feature needs.
///
/// This is the only place that decides which [ProductRepository]
/// implementation the app uses. Moving to a backend in Phase 2 means changing
/// the registrations below, for example:
///
/// ```dart
/// getIt.registerLazySingleton<ProductRepository>(
///   () => ApiProductRepository(getIt()),
/// );
/// ```
///
/// Use cases, BLoCs and widgets depend only on the abstractions, so none of
/// them change.
void registerProductsDependencies(
  GetIt getIt, {
  required AppConfig config,
  required AssetBundle assetBundle,
}) {
  getIt
    // Data sources
    ..registerLazySingleton<ProductLocalDataSource>(
      () => AssetProductLocalDataSource(
        bundle: assetBundle,
        latency: config.dataLatency,
        simulatedFailures: config.simulatedFailures,
      ),
    )
    // Repositories. A singleton so the in-memory catalogue is shared by the
    // listing and details screens.
    ..registerLazySingleton<ProductRepository>(
      () => LocalProductRepository(getIt()),
    )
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
