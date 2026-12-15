import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/order_admin/data/repositories/firestore_order_admin_repository.dart';
import 'package:loom_group/features/orders/data/models/order_codecs.dart';
import 'package:loom_group/features/orders/data/models/order_model.dart';
import 'package:loom_group/features/orders/data/repositories/firestore_order_repository.dart';
import 'package:loom_group/features/orders/domain/entities/order.dart';
import 'package:loom_group/features/orders/domain/entities/payment_card.dart';
import 'package:loom_group/features/orders/presentation/bloc/order_detail/order_detail_cubit.dart';
import 'package:loom_group/features/orders/presentation/widgets/order_widgets.dart';

import '../../helpers/order_fixtures.dart';
import '../../helpers/pump_app.dart';

Map<String, Object?> _storedOrder({
  String customerId = 'customer-1',
  Object status = 'placed',
  Map<String, Object?>? statusTimes,
}) => {
  'customerId': customerId,
  'customerEmail': 'sara@loom.test',
  'lines': [
    {
      'productId': 1,
      'title': 'Bag',
      'imageUrl': '',
      'unitPriceCents': 4950,
      'quantity': 2,
    },
  ],
  'itemCount': 2,
  'subtotalCents': 9900,
  'shippingCents': 1200,
  'totalCents': 11100,
  'currency': 'USD',
  'shippingAddress': {'fullName': 'Sara', 'city': 'Doha'},
  'payment': {'brand': 'visa', 'last4': '4242', 'transactionId': 't'},
  'status': status,
  'statusTimes': ?statusTimes,
  'createdAt': Timestamp.fromDate(DateTime(2026, 12, 1, 9)),
  'updatedAt': Timestamp.fromDate(DateTime(2026, 12, 1, 9)),
};

void main() {
  setUpAll(FakeFirebaseFirestore.new);

  group('OrderStatusCodec', () {
    test('stores every status under the key the security rules use', () {
      expect(
        {
          for (final status in OrderStatus.values)
            status: OrderStatusCodec.encode(status),
        },
        {
          OrderStatus.placed: 'placed',
          OrderStatus.processing: 'processing',
          OrderStatus.dispatched: 'dispatched',
          OrderStatus.outForDelivery: 'out_for_delivery',
          OrderStatus.delivered: 'delivered',
          OrderStatus.cancelled: 'cancelled',
        },
      );
    });

    test('reads back every key, and the first schema\'s keys', () {
      for (final status in OrderStatus.values) {
        expect(
          OrderStatusCodec.decode(OrderStatusCodec.encode(status)),
          status,
        );
      }
      expect(OrderStatusCodec.decode('paid'), OrderStatus.placed);
      expect(OrderStatusCodec.decode('shipped'), OrderStatus.dispatched);
      expect(OrderStatusCodec.decode('outForDelivery'), isNull);
      expect(OrderStatusCodec.decode(null), isNull);
    });

    test('card brands round-trip, unknown ones read as unknown', () {
      for (final brand in CardBrand.values) {
        expect(CardBrandCodec.decode(CardBrandCodec.encode(brand)), brand);
      }
      expect(CardBrandCodec.decode('diners'), CardBrand.unknown);
    });
  });

  group('OrderModel tracking history', () {
    test('reads when the order reached each status', () {
      final order = OrderModel.fromJson(
        'o1',
        _storedOrder(
          status: 'out_for_delivery',
          statusTimes: {
            'placed': Timestamp.fromDate(DateTime(2026, 12, 1, 9)),
            'processing': Timestamp.fromDate(DateTime(2026, 12, 1, 11)),
            'dispatched': Timestamp.fromDate(DateTime(2026, 12, 2, 8)),
            'out_for_delivery': Timestamp.fromDate(DateTime(2026, 12, 3, 7)),
            'lost_in_space': Timestamp.fromDate(DateTime(2026, 12, 4)),
          },
        ),
      );

      expect(order.status, OrderStatus.outForDelivery);
      expect(order.statusTimes, {
        OrderStatus.placed: DateTime(2026, 12, 1, 9),
        OrderStatus.processing: DateTime(2026, 12, 1, 11),
        OrderStatus.dispatched: DateTime(2026, 12, 2, 8),
        OrderStatus.outForDelivery: DateTime(2026, 12, 3, 7),
      });
    });

    test('an order from the first schema knows when it was placed', () {
      final order = OrderModel.fromJson('o1', _storedOrder(status: 'paid'));

      expect(order.status, OrderStatus.placed);
      expect(order.statusTimes, {OrderStatus.placed: DateTime(2026, 12, 1, 9)});
    });

    test('a status change stamps the new status in the history', () {
      final update = OrderModel.statusUpdate(OrderStatus.outForDelivery);

      expect(update['status'], 'out_for_delivery');
      expect(update['statusTimes.out_for_delivery'], isA<FieldValue>());
      expect(update['updatedAt'], isA<FieldValue>());
      expect(update, hasLength(3));
    });
  });

  group('Firestore lifecycle', () {
    late FakeFirebaseFirestore firestore;

    setUp(() async {
      firestore = FakeFirebaseFirestore();
      await firestore
          .collection('orders')
          .doc('o1')
          .set(
            _storedOrder(
              statusTimes: {
                'placed': Timestamp.fromDate(DateTime(2026, 12, 1, 9)),
              },
            ),
          );
    });

    test('an admin walks an order from placed to delivered', () async {
      final admin = FirestoreOrderAdminRepository(firestore);
      var order = ((await admin.getOrder('o1')) as Success<Order>).value;

      for (final next in [
        OrderStatus.processing,
        OrderStatus.dispatched,
        OrderStatus.outForDelivery,
        OrderStatus.delivered,
      ]) {
        final result = await admin.updateStatus(order, next);
        order = (result as Success<Order>).value;
      }

      final stored = ((await admin.getOrder('o1')) as Success<Order>).value;
      expect(stored.status, OrderStatus.delivered);
      expect(stored.statusTimes.keys, OrderStatus.journey);
      final raw = (await firestore.collection('orders').doc('o1').get())
          .data()!;
      expect(raw['status'], 'delivered');
      expect(
        (raw['statusTimes']! as Map).keys,
        containsAll(['placed', 'out_for_delivery']),
      );
    });

    test('the shopper follows their order live', () async {
      final shopper = FirestoreOrderRepository(firestore);
      final admin = FirestoreOrderAdminRepository(firestore);
      final seen = <OrderStatus>[];
      final subscription = shopper
          .watchCustomerOrder('customer-1', 'o1')
          .listen(
            (result) => seen.add((result as Success<Order>).value.status),
          );
      addTearDown(subscription.cancel);
      await pumpEventQueue();

      final order = ((await admin.getOrder('o1')) as Success<Order>).value;
      await admin.updateStatus(order, OrderStatus.processing);
      await pumpEventQueue();

      expect(seen, [OrderStatus.placed, OrderStatus.processing]);
    });

    test('someone else\'s order is not found, even live', () async {
      final shopper = FirestoreOrderRepository(firestore);

      final first = await shopper.watchCustomerOrder('intruder', 'o1').first;

      expect(
        (first as FailureResult<Order>).failure,
        isA<OrderNotFoundFailure>(),
      );
    });
  });

  group('OrderDetailCubit.live', () {
    test('shows each new version of the order', () async {
      final updates = StreamController<Result<Order>>();
      final cubit = OrderDetailCubit.live((id) => updates.stream);
      addTearDown(cubit.close);
      addTearDown(updates.close);

      final loaded = cubit.load('order-1');
      updates.add(Success(buildOrder()));
      await loaded;
      expect(cubit.state, OrderDetailLoaded(buildOrder()));

      final dispatched = buildOrder().withStatus(
        OrderStatus.dispatched,
        testNow,
      );
      updates.add(Success(dispatched));
      await pumpEventQueue();
      expect(cubit.state, OrderDetailLoaded(dispatched));

      // A dropped connection keeps the last known order on screen.
      updates.add(const FailureResult(DataLoadFailure()));
      await pumpEventQueue();
      expect(cubit.state, OrderDetailLoaded(dispatched));
    });
  });

  group('OrderTimeline', () {
    testWidgets('shows reached steps with times and the rest as pending', (
      tester,
    ) async {
      final order = buildOrder()
          .withStatus(OrderStatus.processing, DateTime(2026, 12, 1, 11))
          .withStatus(OrderStatus.dispatched, DateTime(2026, 12, 2, 8));

      await tester.pumpApp(
        SingleChildScrollView(child: OrderTimeline(order: order)),
      );

      for (final status in OrderStatus.journey) {
        expect(find.text(status.label(testL10n)), findsOneWidget);
      }
      expect(find.text(testL10n.orderStepPending), findsNWidgets(2));
      // Only the current step explains itself.
      expect(find.text(testL10n.orderStepDispatchedDetail), findsOneWidget);
      expect(find.text(testL10n.orderStepPlacedDetail), findsNothing);
      expect(find.text(testL10n.orderStatusCancelled), findsNothing);
    });

    testWidgets('a cancelled order shows how far it got and the refund', (
      tester,
    ) async {
      final order = buildOrder()
          .withStatus(OrderStatus.processing, DateTime(2026, 12, 1, 11))
          .withStatus(OrderStatus.cancelled, DateTime(2026, 12, 1, 12));

      await tester.pumpApp(
        SingleChildScrollView(child: OrderTimeline(order: order)),
      );

      expect(find.text(testL10n.orderStatusPlaced), findsOneWidget);
      expect(find.text(testL10n.orderStatusProcessing), findsOneWidget);
      expect(find.text(testL10n.orderStatusDispatched), findsNothing);
      expect(find.text(testL10n.orderStatusCancelled), findsOneWidget);
      expect(find.textContaining('was refunded to your card'), findsOneWidget);
      expect(find.text(testL10n.orderStepPending), findsNothing);
    });
  });
}
