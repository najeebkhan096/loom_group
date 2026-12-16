import 'dart:async';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../orders/domain/entities/order.dart';
import '../../../orders/domain/entities/order_page.dart';
import '../../../orders/domain/repositories/payment_gateway.dart';
import '../repositories/order_admin_repository.dart';

/// A page of every customer's orders, newest first.
class GetOrders {
  const GetOrders(this._repository);

  final OrderAdminRepository _repository;

  Future<Result<OrderPage>> call(OrderPageRequest request) =>
      _repository.getOrders(request);
}

/// Any customer's order, by id.
class GetOrderForAdmin {
  const GetOrderForAdmin(this._repository);

  final OrderAdminRepository _repository;

  Future<Result<Order>> call(String orderId) => _repository.getOrder(orderId);
}

/// Orders whose status an admin changed, so screens showing them, such as
/// the order list under the details, stay current without reloading.
class OrderUpdates {
  final StreamController<Order> _changes = StreamController.broadcast();

  Stream<Order> get stream => _changes.stream;

  void publish(Order order) => _changes.add(order);

  Future<void> dispose() => _changes.close();
}

/// Moves an order along its life: processing, shipped, delivered, or
/// cancelled with a full refund.
///
/// Only the transitions [OrderStatus.nextStatuses] allows are accepted.
/// Before refunding, the order is re-read, so a stale screen can't refund
/// an order that already shipped. The refund comes before the status
/// change: a cancelled order is never left unrefunded, and refunds are
/// idempotent per charge, so retrying after a failed update is safe.
///
/// In production this runs on a server (a Cloud Function with the payment
/// provider's secret key), in a single transaction with the same steps.
class UpdateOrderStatus {
  const UpdateOrderStatus(this._orders, this._payments, this._updates);

  final OrderAdminRepository _orders;
  final PaymentGateway _payments;
  final OrderUpdates _updates;

  Future<Result<Order>> call(Order order, OrderStatus status) async {
    if (!order.status.canMoveTo(status)) {
      return FailureResult(
        InvalidInputFailure('${order.status.name} → ${status.name}'),
      );
    }

    if (status == OrderStatus.cancelled) {
      final current = await _orders.getOrder(order.id);
      switch (current) {
        case FailureResult(:final failure):
          return FailureResult(failure);
        case Success(value: final stored) when stored.status != order.status:
          return const FailureResult(ConflictFailure('Status changed'));
        case Success():
          break;
      }
      final refund = await _payments.refund(
        order.payment.transactionId,
        amountCents: order.totals.totalCents,
      );
      if (refund case FailureResult(:final failure)) {
        return FailureResult(failure);
      }
    }

    final updated = await _orders.updateStatus(order, status);
    if (updated case Success(value: final order)) _updates.publish(order);
    return updated;
  }
}
