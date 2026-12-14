import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/admin/admin_dependencies.dart';
import 'package:loom_group/core/config/app_config.dart';
import 'package:loom_group/core/config/backend_capabilities.dart';
import 'package:loom_group/core/constants/app_assets.dart';
import 'package:loom_group/core/di/injection_container.dart';
import 'package:loom_group/features/admin_auth/domain/repositories/admin_auth_repository.dart';
import 'package:loom_group/features/catalogue_admin/domain/repositories/product_admin_repository.dart';

import 'fake_asset_bundle.dart';

/// Wires the real admin object graph into the global locator, backed by the
/// real catalogue file with no simulated latency. Resets it after the test.
///
/// Pass [authRepository] or [productAdminRepository] to stand in for a
/// Phase 2 backend, together with matching [capabilities].
void setUpAdminDependencies({
  BackendCapabilities capabilities = BackendCapabilities.none,
  AdminAuthRepository? authRepository,
  ProductAdminRepository? productAdminRepository,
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
  sl.allowReassignment = false;
  addTearDown(sl.reset);
}
