import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/admin/admin_dependencies.dart';
import 'package:loom_group/core/config/app_config.dart';
import 'package:loom_group/core/config/backend_capabilities.dart';
import 'package:loom_group/core/constants/app_assets.dart';
import 'package:loom_group/core/di/injection_container.dart';
import 'package:loom_group/features/admin_auth/domain/repositories/admin_auth_repository.dart';
import 'package:loom_group/features/catalogue_admin/domain/repositories/photo_library.dart';
import 'package:loom_group/features/catalogue_admin/domain/repositories/product_admin_repository.dart';
import 'package:loom_group/features/catalogue_admin/domain/repositories/product_image_store.dart';

import 'fake_admin_backend.dart';
import 'fake_asset_bundle.dart';

/// Wires the real admin object graph into the global locator, backed by the
/// real catalogue file with no simulated latency. Resets it after the test.
///
/// Pass [authRepository], [productAdminRepository] or [imageStore] to stand
/// in for a Phase 2 backend, together with matching [capabilities]. The
/// device's photo picker is always replaced, by [photoLibrary] if given.
void setUpAdminDependencies({
  BackendCapabilities capabilities = BackendCapabilities.none,
  AdminAuthRepository? authRepository,
  ProductAdminRepository? productAdminRepository,
  ProductImageStore? imageStore,
  PhotoLibrary? photoLibrary,
  int simulatedFailures = 0,
}) {
  configureAdminDependencies(
    capabilities: capabilities,
    config: AppConfig(
      dataLatency: Duration.zero,
      simulatedFailures: simulatedFailures,
    ),
    assetBundle: FakeAssetBundle({
      AppAssets.productsJson: File(AppAssets.productsJson).readAsStringSync(),
    }),
  );
  sl.allowReassignment = true;
  if (authRepository != null) {
    sl.registerSingleton<AdminAuthRepository>(authRepository);
  }
  if (productAdminRepository != null) {
    sl.registerSingleton<ProductAdminRepository>(productAdminRepository);
  }
  if (imageStore != null) sl.registerSingleton<ProductImageStore>(imageStore);
  sl.registerSingleton<PhotoLibrary>(photoLibrary ?? FakePhotoLibrary());
  sl.allowReassignment = false;
  addTearDown(sl.reset);
}
