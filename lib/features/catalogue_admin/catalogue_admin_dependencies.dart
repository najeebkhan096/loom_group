import 'package:get_it/get_it.dart';

import '../../core/config/app_config.dart';
import '../products/products_dependencies.dart';
import 'data/repositories/firestore_product_admin_repository.dart';
import 'data/repositories/unconnected_product_admin_repository.dart';
import 'domain/repositories/product_admin_repository.dart';
import 'domain/usecases/delete_product.dart';
import 'domain/usecases/get_catalogue_summary.dart';
import 'domain/usecases/import_starter_catalogue.dart';
import 'domain/usecases/save_product.dart';
import 'presentation/bloc/dashboard/dashboard_cubit.dart';
import 'presentation/bloc/delete_product/delete_product_cubit.dart';
import 'presentation/bloc/import_catalogue/import_catalogue_cubit.dart';
import 'presentation/bloc/product_form/product_form_cubit.dart';

/// Registers the catalogue management feature of the admin.
///
/// Reads reuse the shopper app's `ProductRepository` and use cases, which
/// the products feature registers. Writes go through
/// [ProductAdminRepository], which follows [AppConfig.backend]: Firestore,
/// or, with the bundled catalogue, a stand-in that refuses every write.
void registerCatalogueAdminDependencies(
  GetIt getIt, {
  required AppConfig config,
}) {
  getIt
    ..registerLazySingleton<ProductAdminRepository>(
      () => switch (config.backend) {
        DataBackend.firebase => FirestoreProductAdminRepository(getIt()),
        DataBackend.bundled => const UnconnectedProductAdminRepository(),
      },
    )
    ..registerLazySingleton(() => GetCatalogueSummary(getIt()))
    ..registerLazySingleton(() => SaveProduct(getIt()))
    ..registerLazySingleton(() => DeleteProduct(getIt()))
    ..registerLazySingleton(
      () => ImportStarterCatalogue(
        catalogue: getIt(),
        starterCatalogue: getIt(instanceName: bundledCatalogue),
        adminRepository: getIt(),
      ),
    )
    ..registerFactory(() => DashboardCubit(getCatalogueSummary: getIt()))
    ..registerFactory(
      () => ProductFormCubit(
        getProductById: getIt(),
        getProductCategories: getIt(),
        saveProduct: getIt(),
      ),
    )
    ..registerFactory(() => DeleteProductCubit(deleteProduct: getIt()))
    ..registerFactory(
      () => ImportCatalogueCubit(importStarterCatalogue: getIt()),
    );
}
