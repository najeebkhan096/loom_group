import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/load_more_footer.dart';
import '../../../../core/widgets/state_view.dart';
import '../../../catalogue_admin/presentation/widgets/admin_layout.dart';
import '../../../orders/domain/entities/order.dart';
import '../../../orders/presentation/bloc/order_list/order_list_cubit.dart';
import '../../../orders/presentation/widgets/order_widgets.dart';
import '../../domain/usecases/order_admin_use_cases.dart';

/// Route entry for the admin's order list. Follows status changes made on
/// the details screen, so the list is current when the admin comes back.
class AdminOrdersPage extends StatelessWidget {
  const AdminOrdersPage({required this.onOrderSelected, super.key});

  final ValueChanged<Order> onOrderSelected;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrderListCubit(
        sl<GetOrders>().call,
        updates: sl<OrderUpdates>().stream,
      )..load(),
      child: AdminOrdersView(onOrderSelected: onOrderSelected),
    );
  }
}

/// Every customer's order, newest first, filtered by status. Reads
/// [OrderListCubit].
class AdminOrdersView extends StatelessWidget {
  const AdminOrdersView({required this.onOrderSelected, super.key});

  /// From this width orders show as a table rather than cards.
  static const double tableBreakpoint = 760;

  final ValueChanged<Order> onOrderSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<OrderListCubit, OrderListState>(
      builder: (context, state) {
        final cubit = context.read<OrderListCubit>();
        return AdminPageBody(
          children: [
            AdminPageHeader(
              title: l10n.navOrders,
              subtitle: l10n.ordersSubtitle,
              actions: [
                IconButton(
                  tooltip: l10n.refreshOrders,
                  onPressed: state.isRefreshing ? null : cubit.refresh,
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
            ),
            _StatusFilter(
              selected: state.status,
              onSelected: cubit.filterByStatus,
            ),
            const SizedBox(height: AppSpacing.md),
            if (state.isRefreshing)
              const Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.sm),
                child: LinearProgressIndicator(minHeight: 2),
              ),
            _content(context, state),
          ],
        );
      },
    );
  }

  Widget _content(BuildContext context, OrderListState state) {
    final l10n = context.l10n;
    final cubit = context.read<OrderListCubit>();
    switch (state.phase) {
      case OrderListPhase.initial || OrderListPhase.loading:
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.xxxl),
          child: Center(
            child: CircularProgressIndicator(
              semanticsLabel: l10n.loadingOrders,
            ),
          ),
        );
      case OrderListPhase.failure:
        return StateView(
          icon: Icons.cloud_off_rounded,
          title: l10n.loadErrorTitle,
          message: (state.failure ?? const UnexpectedFailure()).message(l10n),
          actionLabel: l10n.tryAgain,
          onAction: () => cubit.load(status: state.status),
          tone: StateViewTone.error,
        );
      case OrderListPhase.loaded when state.orders.isEmpty:
        return StateView(
          icon: Icons.receipt_long_outlined,
          title: l10n.ordersEmptyTitle,
          message: l10n.ordersEmptyAdmin,
        );
      case OrderListPhase.loaded:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, constraints) =>
                  constraints.maxWidth >= tableBreakpoint
                  ? _OrderTable(
                      orders: state.orders,
                      onSelected: onOrderSelected,
                    )
                  : Column(
                      children: [
                        for (final order in state.orders)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm,
                            ),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: AppRadius.lgAll,
                                border: Border.all(color: AppColors.border),
                              ),
                              child: OrderTile(
                                key: ValueKey(order.id),
                                order: order,
                                onTap: () => onOrderSelected(order),
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
            LoadMoreFooter(
              isLoading: state.isLoadingMore,
              hasMore: state.hasMore,
              failed: state.loadMoreFailure != null,
              showEndMarker: false,
              loadingLabel: l10n.loadingOrders,
              failedMessage: l10n.errorDataLoad,
              onLoadMore: cubit.loadMore,
            ),
          ],
        );
    }
  }
}

/// "All" plus one chip per status.
class _StatusFilter extends StatelessWidget {
  const _StatusFilter({required this.selected, required this.onSelected});

  final OrderStatus? selected;
  final ValueChanged<OrderStatus?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        ChoiceChip(
          label: Text(l10n.allStatuses),
          selected: selected == null,
          onSelected: (_) => onSelected(null),
        ),
        for (final status in OrderStatus.values)
          ChoiceChip(
            label: Text(status.label(l10n)),
            selected: selected == status,
            onSelected: (_) => onSelected(status),
          ),
      ],
    );
  }
}

class _OrderTable extends StatelessWidget {
  const _OrderTable({required this.orders, required this.onSelected});

  final List<Order> orders;
  final ValueChanged<Order> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return AdminCard(
      padding: EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: DataTable(
              showCheckboxColumn: false,
              headingTextStyle: textTheme.labelMedium?.copyWith(
                color: AppColors.inkSecondary,
              ),
              dataRowMinHeight: 60,
              dataRowMaxHeight: 68,
              horizontalMargin: AppSpacing.lg,
              columnSpacing: AppSpacing.xl,
              columns: [
                DataColumn(label: Text(l10n.columnOrder)),
                DataColumn(label: Text(l10n.columnCustomer)),
                DataColumn(label: Text(l10n.columnDate)),
                DataColumn(label: Text(l10n.columnTotal), numeric: true),
                DataColumn(label: Text(l10n.columnStatus)),
              ],
              rows: [
                for (final order in orders)
                  DataRow(
                    key: ValueKey(order.id),
                    onSelectChanged: (_) => onSelected(order),
                    cells: [
                      DataCell(
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(order.number, style: textTheme.labelLarge),
                            Text(
                              l10n.orderItemCount(order.itemCount),
                              style: textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                      DataCell(
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 240),
                          child: Text(
                            order.customerEmail.isEmpty
                                ? order.shippingAddress.fullName
                                : order.customerEmail,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      DataCell(Text(formatOrderDate(context, order.createdAt))),
                      DataCell(
                        Text(
                          formatCents(context, order.totals.totalCents),
                          style: textTheme.labelLarge,
                        ),
                      ),
                      DataCell(OrderStatusChip(order.status)),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
