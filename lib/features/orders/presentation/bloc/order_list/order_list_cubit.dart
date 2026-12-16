import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/utils/result.dart';
import '../../../domain/entities/order.dart';
import '../../../domain/entities/order_page.dart';

part 'order_list_state.dart';

/// Loads a page of orders. The shopper's history binds it to their
/// account; the admin's list to every order.
typedef OrderPageLoader =
    Future<Result<OrderPage>> Function(OrderPageRequest request);

/// A paged list of orders, newest first, with an optional status filter.
///
/// Only the newest request counts: a page that arrives after the filter
/// changed or the list reloaded is dropped.
///
/// Orders published on [updates], for example after an admin changed a
/// status on the details screen, replace their stale copy in the list.
class OrderListCubit extends Cubit<OrderListState> {
  OrderListCubit(
    this._loadPage, {
    this.pageSize = OrderPageRequest.defaultPageSize,
    Stream<Order>? updates,
  }) : super(const OrderListState()) {
    _updates = updates?.listen(replace);
  }

  final OrderPageLoader _loadPage;
  final int pageSize;
  StreamSubscription<Order>? _updates;
  int _generation = 0;

  @override
  Future<void> close() async {
    await _updates?.cancel();
    return super.close();
  }

  /// Loads the first page, for [status] when given (`null` for all).
  Future<void> load({OrderStatus? status}) =>
      _loadFirst(status: status, keepOrders: false);

  /// Loads the first page again, keeping the list on screen meanwhile.
  Future<void> refresh() => _loadFirst(status: state.status, keepOrders: true);

  /// Shows only orders in [status], or all with `null`.
  Future<void> filterByStatus(OrderStatus? status) async {
    if (status == state.status && state.phase != OrderListPhase.initial) {
      return;
    }
    await _loadFirst(status: status, keepOrders: false);
  }

  Future<void> _loadFirst({
    required OrderStatus? status,
    required bool keepOrders,
  }) async {
    final generation = ++_generation;
    emit(
      OrderListState(
        phase: keepOrders && state.phase == OrderListPhase.loaded
            ? OrderListPhase.loaded
            : OrderListPhase.loading,
        status: status,
        orders: keepOrders ? state.orders : const [],
        nextCursor: keepOrders ? state.nextCursor : null,
        isRefreshing: keepOrders,
      ),
    );
    final result = await _loadPage(
      OrderPageRequest(status: status, pageSize: pageSize),
    );
    if (isClosed || generation != _generation) return;
    emit(switch (result) {
      Success(value: final page) => OrderListState(
        phase: OrderListPhase.loaded,
        status: status,
        orders: page.orders,
        nextCursor: page.nextCursor,
      ),
      FailureResult(:final failure)
          when keepOrders && state.orders.isNotEmpty =>
        state.copyWith(isRefreshing: false, loadMoreFailure: () => failure),
      FailureResult(:final failure) => OrderListState(
        phase: OrderListPhase.failure,
        status: status,
        failure: failure,
      ),
    });
  }

  /// Loads the next page, if there is one and none is loading.
  Future<void> loadMore() async {
    final cursor = state.nextCursor;
    if (state.phase != OrderListPhase.loaded ||
        cursor == null ||
        state.isLoadingMore ||
        state.isRefreshing) {
      return;
    }
    final generation = _generation;
    emit(state.copyWith(isLoadingMore: true, loadMoreFailure: () => null));
    final result = await _loadPage(
      OrderPageRequest(after: cursor, status: state.status, pageSize: pageSize),
    );
    if (isClosed || generation != _generation) return;
    emit(switch (result) {
      Success(value: final page) => state.copyWith(
        isLoadingMore: false,
        orders: List.unmodifiable([...state.orders, ...page.orders]),
        nextCursor: () => page.nextCursor,
      ),
      FailureResult(:final failure) => state.copyWith(
        isLoadingMore: false,
        loadMoreFailure: () => failure,
      ),
    });
  }

  /// Replaces an order that changed elsewhere, for example after an admin
  /// updated its status, without reloading the list.
  void replace(Order order) {
    final index = state.orders.indexWhere((other) => other.id == order.id);
    if (index < 0) return;
    final orders = [...state.orders]..[index] = order;
    final status = state.status;
    emit(
      state.copyWith(
        orders: List.unmodifiable(
          status == null ? orders : orders.where((o) => o.status == status),
        ),
      ),
    );
  }
}
