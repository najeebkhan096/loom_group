import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/load_more_footer.dart';
import '../../../../core/widgets/state_view.dart';
import '../../../account/domain/entities/customer.dart';
import '../../domain/entities/order.dart';
import '../../domain/usecases/customer_order_use_cases.dart';
import '../bloc/order_detail/order_detail_cubit.dart';
import '../bloc/order_list/order_list_cubit.dart';
import '../widgets/order_details_body.dart';
import '../widgets/order_widgets.dart';

/// Route entry for the shopper's order history. Signed out, it offers to
/// sign in instead.
class MyOrdersPage extends StatelessWidget {
  const MyOrdersPage({
    required this.customer,
    required this.onBack,
    required this.onOrderSelected,
    required this.onSignIn,
    super.key,
  });

  final Customer? customer;
  final VoidCallback onBack;
  final ValueChanged<Order> onOrderSelected;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final customer = this.customer;
    if (customer == null) {
      return ShopperPageScaffold(
        title: l10n.myOrdersTitle,
        onBack: onBack,
        body: StateView(
          icon: Icons.receipt_long_outlined,
          title: l10n.myOrdersTitle,
          message: l10n.signInToSeeOrders,
          actionLabel: l10n.signIn,
          onAction: onSignIn,
        ),
      );
    }
    return BlocProvider(
      create: (_) {
        final getMyOrders = sl<GetMyOrders>();
        return OrderListCubit((request) => getMyOrders(customer.id, request))
          ..load();
      },
      child: MyOrdersView(onBack: onBack, onOrderSelected: onOrderSelected),
    );
  }
}

/// The order history UI. Reads [OrderListCubit]. Orders load page by page
/// as the list scrolls.
class MyOrdersView extends StatelessWidget {
  const MyOrdersView({
    required this.onBack,
    required this.onOrderSelected,
    super.key,
  });

  final VoidCallback onBack;
  final ValueChanged<Order> onOrderSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<OrderListCubit>();
    return ShopperPageScaffold(
      title: l10n.myOrdersTitle,
      onBack: onBack,
      body: BlocBuilder<OrderListCubit, OrderListState>(
        builder: (context, state) => switch (state.phase) {
          OrderListPhase.initial || OrderListPhase.loading => Center(
            child: CircularProgressIndicator(
              semanticsLabel: l10n.loadingOrders,
            ),
          ),
          OrderListPhase.failure => StateView(
            icon: Icons.cloud_off_rounded,
            title: l10n.loadErrorTitle,
            message: state.failure?.message(l10n),
            actionLabel: l10n.tryAgain,
            onAction: cubit.load,
            tone: StateViewTone.error,
          ),
          OrderListPhase.loaded when state.orders.isEmpty => StateView(
            icon: Icons.receipt_long_outlined,
            title: l10n.ordersEmptyTitle,
            message: l10n.ordersEmptyMessage,
            actionLabel: l10n.continueShopping,
            onAction: onBack,
          ),
          OrderListPhase.loaded => RefreshIndicator(
            onRefresh: cubit.refresh,
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification.metrics.extentAfter < 600 &&
                    cubit.state.loadMoreFailure == null) {
                  cubit.loadMore();
                }
                return false;
              },
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: state.orders.length + 1,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  if (index == state.orders.length) {
                    return LoadMoreFooter(
                      isLoading: state.isLoadingMore,
                      hasMore: state.hasMore,
                      failed: state.loadMoreFailure != null,
                      showEndMarker: false,
                      loadingLabel: l10n.loadingOrders,
                      failedMessage: l10n.errorDataLoad,
                      onLoadMore: cubit.loadMore,
                    );
                  }
                  final order = state.orders[index];
                  return OrderTile(
                    key: ValueKey(order.id),
                    order: order,
                    onTap: () => onOrderSelected(order),
                  );
                },
              ),
            ),
          ),
        },
      ),
    );
  }
}

/// Route entry for one of the shopper's orders.
class MyOrderDetailPage extends StatelessWidget {
  const MyOrderDetailPage({
    required this.customer,
    required this.orderId,
    required this.onBack,
    this.preview,
    super.key,
  });

  final Customer? customer;
  final String orderId;
  final VoidCallback onBack;
  final Order? preview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final customer = this.customer;
    return ShopperPageScaffold(
      title: l10n.myOrdersTitle,
      onBack: onBack,
      body: customer == null
          ? StateView(
              icon: Icons.receipt_long_outlined,
              title: l10n.myOrdersTitle,
              message: l10n.signInToSeeOrders,
            )
          : BlocProvider(
              create: (_) {
                final watchMyOrder = sl<WatchMyOrder>();
                return OrderDetailCubit.live(
                  (id) => watchMyOrder(customer.id, id),
                )..load(orderId, preview: preview);
              },
              child: const _OrderDetailView(),
            ),
    );
  }
}

class _OrderDetailView extends StatelessWidget {
  const _OrderDetailView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<OrderDetailCubit, OrderDetailState>(
      builder: (context, state) => switch (state) {
        OrderDetailLoading() => Center(
          child: CircularProgressIndicator(semanticsLabel: l10n.loadingOrders),
        ),
        OrderDetailLoaded(:final order) => SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: OrderDetailsBody(order: order),
        ),
        OrderDetailNotFound() => StateView(
          icon: Icons.receipt_long_outlined,
          title: l10n.orderNotFound,
        ),
        OrderDetailFailure(:final failure) => StateView(
          icon: Icons.cloud_off_rounded,
          title: l10n.loadErrorTitle,
          message: failure.message(l10n),
          actionLabel: l10n.tryAgain,
          onAction: context.read<OrderDetailCubit>().retry,
          tone: StateViewTone.error,
        ),
      },
    );
  }
}
