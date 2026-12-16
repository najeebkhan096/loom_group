import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:loom_group/admin/admin_dependencies.dart';
import 'package:loom_group/core/config/app_config.dart';
import 'package:loom_group/core/config/backend_capabilities.dart';
import 'package:loom_group/features/admin_auth/data/repositories/firebase_admin_auth_repository.dart';
import 'package:loom_group/features/admin_auth/data/repositories/unconnected_admin_auth_repository.dart';
import 'package:loom_group/features/admin_auth/domain/repositories/admin_auth_repository.dart';
import 'package:loom_group/features/catalogue_admin/data/repositories/firestore_product_admin_repository.dart';
import 'package:loom_group/features/catalogue_admin/data/repositories/unconnected_product_admin_repository.dart';
import 'package:loom_group/features/catalogue_admin/domain/repositories/product_admin_repository.dart';
import 'package:loom_group/features/catalogue_admin/domain/usecases/import_starter_catalogue.dart';
import 'package:loom_group/features/order_admin/data/repositories/firestore_order_admin_repository.dart';
import 'package:loom_group/features/order_admin/data/repositories/unconnected_order_admin_repository.dart';
import 'package:loom_group/features/order_admin/domain/repositories/order_admin_repository.dart';
import 'package:loom_group/features/order_admin/domain/usecases/order_admin_use_cases.dart';
import 'package:loom_group/features/orders/data/repositories/test_payment_gateway.dart';
import 'package:loom_group/features/orders/domain/repositories/payment_gateway.dart';
import 'package:loom_group/features/products/data/repositories/firestore_product_repository.dart';
import 'package:loom_group/features/products/data/repositories/local_product_repository.dart';
import 'package:loom_group/features/products/domain/repositories/product_repository.dart';
import 'package:loom_group/features/products/products_dependencies.dart';

import '../helpers/fake_asset_bundle.dart';

void main() {
  late GetIt getIt;

  setUp(() => getIt = GetIt.asNewInstance());
  tearDown(() => getIt.reset());

  test('with Firebase, every repository talks to Firebase', () {
    configureAdminDependencies(
      getIt: getIt,
      config: const AppConfig(backend: DataBackend.firebase),
      assetBundle: FakeAssetBundle(const {}),
      firestore: FakeFirebaseFirestore(),
      auth: MockFirebaseAuth(),
    );

    expect(getIt<ProductRepository>(), isA<FirestoreProductRepository>());
    expect(
      getIt<ProductAdminRepository>(),
      isA<FirestoreProductAdminRepository>(),
    );
    expect(getIt<AdminAuthRepository>(), isA<FirebaseAdminAuthRepository>());
    expect(getIt<BackendCapabilities>(), BackendCapabilities.full);
    // The bundled catalogue stays available as starter data.
    expect(
      getIt<ProductRepository>(instanceName: bundledCatalogue),
      isA<LocalProductRepository>(),
    );
    expect(getIt<ImportStarterCatalogue>(), isA<ImportStarterCatalogue>());
    expect(getIt<OrderAdminRepository>(), isA<FirestoreOrderAdminRepository>());
    // Test mode: no real card is ever charged or refunded.
    expect(getIt<PaymentGateway>(), isA<TestPaymentGateway>());
    expect(getIt<UpdateOrderStatus>(), isA<UpdateOrderStatus>());
  });

  test('with the bundled catalogue, nothing touches Firebase', () {
    configureAdminDependencies(
      getIt: getIt,
      config: const AppConfig(dataLatency: Duration.zero),
      assetBundle: FakeAssetBundle(const {}),
    );

    expect(getIt<ProductRepository>(), isA<LocalProductRepository>());
    expect(
      getIt<ProductAdminRepository>(),
      isA<UnconnectedProductAdminRepository>(),
    );
    expect(getIt<AdminAuthRepository>(), isA<UnconnectedAdminAuthRepository>());
    expect(getIt<BackendCapabilities>(), BackendCapabilities.none);
    expect(
      getIt<OrderAdminRepository>(),
      isA<UnconnectedOrderAdminRepository>(),
    );
  });

  test('LOOM_BACKEND values', () {
    expect(DataBackend.parse('bundled'), DataBackend.bundled);
    expect(DataBackend.parse(' local '), DataBackend.bundled);
    expect(DataBackend.parse('firebase'), DataBackend.firebase);
    expect(DataBackend.parse('typo'), DataBackend.firebase);
  });
}
