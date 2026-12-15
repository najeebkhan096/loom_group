import 'package:equatable/equatable.dart';

import 'order.dart';

/// Where a page of orders, newest first, continues: after the order placed
/// at [createdAt] with id [orderId].
class OrderCursor extends Equatable {
  const OrderCursor(this.createdAt, this.orderId);

  final DateTime createdAt;
  final String orderId;

  @override
  List<Object?> get props => [createdAt, orderId];
}

/// Which orders to load: newest first, optionally only those in [status].
class OrderPageRequest extends Equatable {
  const OrderPageRequest({
    this.after,
    this.status,
    this.pageSize = defaultPageSize,
  });

  static const int defaultPageSize = 20;

  final OrderCursor? after;
  final OrderStatus? status;
  final int pageSize;

  @override
  List<Object?> get props => [after, status, pageSize];
}

class OrderPage extends Equatable {
  const OrderPage({required this.orders, this.nextCursor});

  final List<Order> orders;
  final OrderCursor? nextCursor;

  bool get hasMore => nextCursor != null;

  @override
  List<Object?> get props => [orders, nextCursor];
}
