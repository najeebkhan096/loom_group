import 'package:get_it/get_it.dart';

import '../../core/config/app_config.dart';
import '../orders/orders_dependencies.dart';
import 'data/repositories/firestore_order_admin_repository.dart';
import 'data/repositories/unconnected_order_admin_repository.dart';
import 'domain/repositories/order_admin_repository.dart';
import 'domain/usecases/order_admin_use_cases.dart';
import 'presentation/bloc/order_status/order_status_cubit.dart';

/// Registers order management for the admin: every customer's orders,
/// status changes and refunds.
///
/// The repository follows [AppConfig.backend]: Firestore, or with the
/// bundled catalogue a stand-in with no orders.
void registerOrderAdminDependencies(GetIt getIt, {required AppConfig config}) {
  registerPaymentDependencies(getIt);
  getIt
    ..registerLazySingleton<OrderAdminRepository>(
      () => switch (config.backend) {
        DataBackend.firebase => FirestoreOrderAdminRepository(getIt()),
        DataBackend.bundled => const UnconnectedOrderAdminRepository(),
      },
    )
    ..registerLazySingleton<OrderUpdates>(
      OrderUpdates.new,
      dispose: (updates) => updates.dispose(),
    )
    ..registerLazySingleton(() => GetOrders(getIt()))
    ..registerLazySingleton(() => GetOrderForAdmin(getIt()))
    ..registerLazySingleton(() => UpdateOrderStatus(getIt(), getIt(), getIt()))
    ..registerFactory(() => OrderStatusCubit(updateOrderStatus: getIt()));
}
