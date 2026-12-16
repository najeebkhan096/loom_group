import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/utils/result.dart';
import '../../../domain/entities/order.dart';

part 'order_detail_state.dart';

/// Loads one order. The shopper's screen binds it to their account; the
/// admin's to any order.
typedef OrderLoader = Future<Result<Order>> Function(String orderId);

/// One order, loaded by id. A [preview] already known to the list shows at
/// once while the latest version loads.
class OrderDetailCubit extends Cubit<OrderDetailState> {
  OrderDetailCubit(this._loadOrder) : super(const OrderDetailLoading());

  final OrderLoader _loadOrder;
  String? _orderId;

  Future<void> load(String orderId, {Order? preview}) async {
    _orderId = orderId;
    emit(
      preview != null && preview.id == orderId
          ? OrderDetailLoaded(preview)
          : const OrderDetailLoading(),
    );
    final result = await _loadOrder(orderId);
    if (isClosed) return;
    emit(switch (result) {
      Success(value: final order) => OrderDetailLoaded(order),
      FailureResult(failure: OrderNotFoundFailure()) =>
        const OrderDetailNotFound(),
      FailureResult() when state is OrderDetailLoaded => state,
      FailureResult(:final failure) => OrderDetailFailure(failure),
    });
  }

  Future<void> retry() async {
    final id = _orderId;
    if (id != null) await load(id);
  }

  /// Shows [order] after it changed, for example a new status.
  void show(Order order) => emit(OrderDetailLoaded(order));
}
