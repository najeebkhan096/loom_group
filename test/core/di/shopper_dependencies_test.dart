import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:loom_group/core/config/app_config.dart';
import 'package:loom_group/core/di/injection_container.dart';
import 'package:loom_group/features/account/data/repositories/firebase_customer_auth_repository.dart';
import 'package:loom_group/features/account/data/repositories/unconnected_customer_auth_repository.dart';
import 'package:loom_group/features/account/domain/repositories/customer_auth_repository.dart';
import 'package:loom_group/features/account/presentation/bloc/account_session/account_session_cubit.dart';
import 'package:loom_group/features/orders/data/repositories/firestore_order_repository.dart';
import 'package:loom_group/features/orders/data/repositories/test_payment_gateway.dart';
import 'package:loom_group/features/orders/data/repositories/unconnected_order_repository.dart';
import 'package:loom_group/features/orders/domain/repositories/order_repository.dart';
import 'package:loom_group/features/orders/domain/repositories/payment_gateway.dart';
import 'package:loom_group/features/orders/presentation/bloc/cart/cart_cubit.dart';
import 'package:loom_group/features/products/data/repositories/firestore_product_repository.dart';
import 'package:loom_group/features/products/domain/repositories/product_repository.dart';

import '../../helpers/fake_asset_bundle.dart';

void main() {
  late GetIt getIt;

  setUp(() => getIt = GetIt.asNewInstance());
  tearDown(() => getIt.reset());

  test(
    'with Firebase, shoppers get Firestore products and Firebase accounts',
    () async {
      configureShopperDependencies(
        getIt: getIt,
        config: const AppConfig(backend: DataBackend.firebase),
        assetBundle: FakeAssetBundle(const {}),
        firestore: FakeFirebaseFirestore(),
        auth: MockFirebaseAuth(),
      );

      expect(getIt<ProductRepository>(), isA<FirestoreProductRepository>());
      expect(
        getIt<CustomerAuthRepository>(),
        isA<FirebaseCustomerAuthRepository>(),
      );
      expect(getIt<OrderRepository>(), isA<FirestoreOrderRepository>());
      expect(getIt<PaymentGateway>(), isA<TestPaymentGateway>());
      final cart = getIt<CartCubit>();
      expect(cart, isNot(same(getIt<CartCubit>())));
      await cart.close();
      final session = getIt<AccountSessionCubit>();
      expect(session, isNot(same(getIt<AccountSessionCubit>())));
      await session.close();
    },
  );

  test('with the bundled catalogue, there are no accounts', () {
    configureShopperDependencies(
      getIt: getIt,
      config: const AppConfig(dataLatency: Duration.zero),
      assetBundle: FakeAssetBundle(const {}),
    );

    expect(
      getIt<CustomerAuthRepository>(),
      isA<UnconnectedCustomerAuthRepository>(),
    );
    expect(getIt<OrderRepository>(), isA<UnconnectedOrderRepository>());
  });
}
