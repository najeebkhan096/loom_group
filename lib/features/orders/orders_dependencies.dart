import 'package:get_it/get_it.dart';

import '../../core/config/app_config.dart';
import 'data/repositories/firestore_order_repository.dart';
import 'data/repositories/in_memory_cart_repository.dart';
import 'data/repositories/test_payment_gateway.dart';
import 'data/repositories/unconnected_order_repository.dart';
import 'domain/repositories/cart_repository.dart';
import 'domain/repositories/order_repository.dart';
import 'domain/repositories/payment_gateway.dart';
import 'domain/usecases/customer_order_use_cases.dart';
import 'domain/usecases/place_order.dart';
import 'presentation/bloc/cart/cart_cubit.dart';

/// Registers the [PaymentGateway], shared by the shopper's checkout and the
/// admin's refunds.
///
/// Both apps use the test-mode gateway: test card numbers decide the
/// outcome and no real card is ever charged. Going live means registering a
/// gateway backed by a payment provider here, and nothing else changes.
void registerPaymentDependencies(GetIt getIt) {
  getIt.registerLazySingleton<PaymentGateway>(TestPaymentGateway.new);
}

/// Registers the shopper's cart, checkout and order history.
///
/// The order store follows [AppConfig.backend]: Firestore, or with the
/// bundled catalogue a stand-in that has nowhere to keep orders.
void registerOrdersDependencies(GetIt getIt, {required AppConfig config}) {
  registerPaymentDependencies(getIt);
  getIt
    // The cart lives for the app session, shared by every screen.
    ..registerLazySingleton<CartRepository>(InMemoryCartRepository.new)
    ..registerLazySingleton<OrderRepository>(
      () => switch (config.backend) {
        DataBackend.firebase => FirestoreOrderRepository(getIt()),
        DataBackend.bundled => const UnconnectedOrderRepository(),
      },
    )
    ..registerLazySingleton(() => PlaceOrder(getIt(), getIt()))
    ..registerLazySingleton(() => GetMyOrders(getIt()))
    ..registerLazySingleton(() => GetMyOrder(getIt()))
    ..registerLazySingleton(() => WatchMyOrder(getIt()))
    // One cart cubit for the app's lifetime, owned and closed by LoomApp.
    ..registerFactory(() => CartCubit(repository: getIt()));
}
