import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/order_admin/domain/usecases/order_admin_use_cases.dart';
import 'package:loom_group/features/order_admin/presentation/bloc/order_status/order_status_cubit.dart';
import 'package:loom_group/features/orders/domain/entities/order.dart';
import 'package:loom_group/features/orders/domain/repositories/payment_gateway.dart';

import '../../helpers/order_fixtures.dart';

class _RecordingGateway implements PaymentGateway {
  final List<(String, int)> refunds = [];
  Failure? refundFailure;

  @override
  Future<Result<PaymentSummary>> charge(PaymentRequest request) =>
      throw UnimplementedError();

  @override
  Future<Result<void>> refund(
    String transactionId, {
    required int amountCents,
  }) async {
    final failure = refundFailure;
    if (failure != null) return FailureResult(failure);
    refunds.add((transactionId, amountCents));
    return const Success<void>(null);
  }
}

void main() {
  late FakeOrderAdminRepository repository;
  late _RecordingGateway payments;
  late OrderUpdates updates;
  late UpdateOrderStatus updateOrderStatus;
  late List<Order> published;
  final paid = buildOrder();

  setUp(() {
    repository = FakeOrderAdminRepository([paid]);
    payments = _RecordingGateway();
    updates = OrderUpdates();
    published = [];
    updates.stream.listen(published.add);
    updateOrderStatus = UpdateOrderStatus(repository, payments, updates);
  });
  tearDown(() => updates.dispose());

  group('UpdateOrderStatus', () {
    test('moves an order along and publishes the change', () async {
      final result = await updateOrderStatus(paid, OrderStatus.processing);
      await Future<void>.delayed(Duration.zero);

      final updated = (result as Success<Order>).value;
      expect(updated.status, OrderStatus.processing);
      expect(published, [updated]);
      expect(payments.refunds, isEmpty);
    });

    test('refuses transitions the flow does not allow', () async {
      final result = await updateOrderStatus(paid, OrderStatus.delivered);

      expect(
        (result as FailureResult<Order>).failure,
        isA<InvalidInputFailure>(),
      );
      expect(repository.stored[paid.id], paid);
    });

    test('cancelling refunds the full total first', () async {
      final result = await updateOrderStatus(paid, OrderStatus.cancelled);

      expect((result as Success<Order>).value.status, OrderStatus.cancelled);
      expect(payments.refunds, [
        (paid.payment.transactionId, paid.totals.totalCents),
      ]);
    });

    test('a failed refund leaves the order as it was', () async {
      payments.refundFailure = const DataLoadFailure();

      final result = await updateOrderStatus(paid, OrderStatus.cancelled);

      expect(result, const FailureResult<Order>(DataLoadFailure()));
      expect(repository.stored[paid.id]!.status, OrderStatus.placed);
    });

    test('never refunds an order that changed meanwhile', () async {
      repository.stored[paid.id] = paid.withStatus(
        OrderStatus.dispatched,
        testNow,
      );

      final result = await updateOrderStatus(paid, OrderStatus.cancelled);

      expect((result as FailureResult<Order>).failure, isA<ConflictFailure>());
      expect(payments.refunds, isEmpty);
    });
  });

  group('OrderStatusCubit', () {
    test('reports progress, then the updated order', () async {
      final cubit = OrderStatusCubit(updateOrderStatus: updateOrderStatus);
      addTearDown(cubit.close);
      final states = <OrderStatusState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.update(paid, OrderStatus.processing);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(states, [
        const OrderStatusUpdating(OrderStatus.processing),
        OrderStatusUpdated(paid.withStatus(OrderStatus.processing, testNow)),
      ]);
    });

    test('reports a conflict', () async {
      repository.updateFailure = const ConflictFailure();
      final cubit = OrderStatusCubit(updateOrderStatus: updateOrderStatus);
      addTearDown(cubit.close);

      await cubit.update(paid, OrderStatus.processing);

      expect(cubit.state, const OrderStatusFailed(ConflictFailure()));
    });

    test('ignores a second change while one is in flight', () async {
      final cubit = OrderStatusCubit(updateOrderStatus: updateOrderStatus);
      addTearDown(cubit.close);

      final first = cubit.update(paid, OrderStatus.processing);
      await cubit.update(paid, OrderStatus.cancelled);
      await first;

      expect(repository.stored[paid.id]!.status, OrderStatus.processing);
      expect(payments.refunds, isEmpty);
    });
  });
}
