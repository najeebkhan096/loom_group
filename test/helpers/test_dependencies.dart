import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/config/app_config.dart';
import 'package:loom_group/core/constants/app_assets.dart';
import 'package:loom_group/core/di/injection_container.dart';

import 'fake_asset_bundle.dart';

/// Wires the real object graph into the global locator, backed by the real
/// catalogue file with no simulated latency, and no accounts. Resets it after the test.
void setUpRealDependencies({int simulatedFailures = 0}) {
  configureShopperDependencies(
    config: AppConfig(
      dataLatency: Duration.zero,
      simulatedFailures: simulatedFailures,
    ),
    assetBundle: FakeAssetBundle({
      AppAssets.productsJson: File(AppAssets.productsJson).readAsStringSync(),
    }),
  );
  addTearDown(sl.reset);
}
