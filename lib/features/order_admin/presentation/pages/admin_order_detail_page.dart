import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/state_view.dart';
import '../../../catalogue_admin/presentation/widgets/admin_layout.dart';
import '../../../orders/domain/entities/order.dart';
import '../../../orders/presentation/bloc/order_detail/order_detail_cubit.dart';
import '../../../orders/presentation/widgets/order_details_body.dart';
import '../../../orders/presentation/widgets/order_widgets.dart';
import '../../domain/usecases/order_admin_use_cases.dart';
import '../bloc/order_status/order_status_cubit.dart';

/// Route entry for one order in the admin: everything about it, and the
/// status changes it allows.
class AdminOrderDetailPage extends StatelessWidget {
  const AdminOrderDetailPage({
    required this.orderId,
    required this.onBack,
    this.preview,
    super.key,
  });

  final String orderId;
  final VoidCallback onBack;

  /// The order as the list showed it, displayed while the latest loads.
  final Order? preview;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              OrderDetailCubit(sl<GetOrderForAdmin>().call)
                ..load(orderId, preview: preview),
        ),
        BlocProvider(create: (_) => sl<OrderStatusCubit>()),
      ],
      child: AdminOrderDetailView(onBack: onBack),
    );
  }
}

/// Reads [OrderDetailCubit] and [OrderStatusCubit].
class AdminOrderDetailView extends StatelessWidget {
  const AdminOrderDetailView({required this.onBack, super.key});

  final VoidCallback onBack;

  void _onStatusState(BuildContext context, OrderStatusState state) {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    switch (state) {
      case OrderStatusUpdated(:final order):
        context.read<OrderDetailCubit>().show(order);
        messenger.showSnackBar(
          SnackBar(
            content: Text(l10n.orderStatusUpdated(order.status.label(l10n))),
          ),
        );
      case OrderStatusFailed(:final failure):
        messenger.showSnackBar(SnackBar(content: Text(failure.message(l10n))));
        // Someone else changed the order: show what it is now.
        if (failure is ConflictFailure) {
          context.read<OrderDetailCubit>().retry();
        }
      case OrderStatusIdle() || OrderStatusUpdating():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<OrderStatusCubit, OrderStatusState>(
      listener: _onStatusState,
      child: AdminPageBody(
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back_rounded, size: 18),
              label: Text(l10n.backToOrders),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          BlocBuilder<OrderDetailCubit, OrderDetailState>(
            builder: (context, state) => switch (state) {
              OrderDetailLoading() => Padding(
                padding: const EdgeInsets.all(AppSpacing.xxxl),
                child: Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: l10n.loadingOrders,
                  ),
                ),
              ),
              OrderDetailLoaded(:final order) => Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: OrderDetailsBody(
                    order: order,
                    showCustomer: true,
                    header: _StatusActions(order: order),
                  ),
                ),
              ),
              OrderDetailNotFound() => StateView(
                icon: Icons.receipt_long_outlined,
                title: l10n.orderNotFound,
                actionLabel: l10n.backToOrders,
                onAction: onBack,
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
          ),
        ],
      ),
    );
  }
}

/// The next statuses the order may take, as buttons. Cancelling refunds
/// the customer, so it asks first.
class _StatusActions extends StatelessWidget {
  const _StatusActions({required this.order});

  final Order order;

  Future<void> _apply(BuildContext context, OrderStatus status) async {
    final cubit = context.read<OrderStatusCubit>();
    if (status == OrderStatus.cancelled && !await _confirmCancel(context)) {
      return;
    }
    await cubit.update(order, status);
  }

  Future<bool> _confirmCancel(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.cancelOrderTitle),
        content: Text(
          l10n.cancelOrderMessage(
            formatCents(context, order.totals.totalCents),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.keepOrder),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.cancelAndRefund),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final statusState = context.watch<OrderStatusCubit>().state;
    final busy = statusState is OrderStatusUpdating;

    return OrderSection(
      title: l10n.statusSection,
      child: order.status.isFinal
          ? Text(
              l10n.orderFinalNotice,
              style: Theme.of(context).textTheme.bodySmall,
            )
          : Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final next in order.status.nextStatuses)
                  _StatusButton(
                    status: next,
                    inProgress:
                        statusState is OrderStatusUpdating &&
                        statusState.status == next,
                    onPressed: busy ? null : () => _apply(context, next),
                  ),
              ],
            ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  const _StatusButton({
    required this.status,
    required this.inProgress,
    required this.onPressed,
  });

  final OrderStatus status;
  final bool inProgress;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final icon = inProgress
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Icon(switch (status) {
            OrderStatus.processing => Icons.inventory_outlined,
            OrderStatus.shipped => Icons.local_shipping_outlined,
            OrderStatus.delivered => Icons.task_alt_rounded,
            OrderStatus.cancelled => Icons.undo_rounded,
            OrderStatus.paid => Icons.payments_outlined,
          }, size: 18);

    if (status == OrderStatus.cancelled) {
      return OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.error,
          side: const BorderSide(color: AppColors.error),
        ),
        onPressed: onPressed,
        icon: icon,
        label: Text(l10n.cancelAndRefund),
      );
    }
    return FilledButton.icon(
      onPressed: onPressed,
      icon: icon,
      label: Text(l10n.markOrderAs(status.label(l10n))),
    );
  }
}
