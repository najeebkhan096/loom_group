part of 'order_list_cubit.dart';

enum OrderListPhase { initial, loading, loaded, failure }

class OrderListState extends Equatable {
  const OrderListState({
    this.phase = OrderListPhase.initial,
    this.status,
    this.orders = const [],
    this.nextCursor,
    this.failure,
    this.isLoadingMore = false,
    this.loadMoreFailure,
    this.isRefreshing = false,
  });

  final OrderListPhase phase;

  /// The status filter; `null` shows every order.
  final OrderStatus? status;

  final List<Order> orders;
  final OrderCursor? nextCursor;

  /// Why the first page failed. Set when [phase] is `failure`.
  final Failure? failure;

  final bool isLoadingMore;

  /// Why a further page, or a refresh, failed while orders were shown.
  final Failure? loadMoreFailure;

  final bool isRefreshing;

  bool get hasMore => nextCursor != null;

  bool get isEmpty => phase == OrderListPhase.loaded && orders.isEmpty;

  OrderListState copyWith({
    List<Order>? orders,
    OrderCursor? Function()? nextCursor,
    bool? isLoadingMore,
    Failure? Function()? loadMoreFailure,
    bool? isRefreshing,
  }) => OrderListState(
    phase: phase,
    status: status,
    orders: orders ?? this.orders,
    nextCursor: nextCursor != null ? nextCursor() : this.nextCursor,
    failure: failure,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    loadMoreFailure: loadMoreFailure != null
        ? loadMoreFailure()
        : this.loadMoreFailure,
    isRefreshing: isRefreshing ?? this.isRefreshing,
  );

  @override
  List<Object?> get props => [
    phase,
    status,
    orders,
    nextCursor,
    failure,
    isLoadingMore,
    loadMoreFailure,
    isRefreshing,
  ];
}
