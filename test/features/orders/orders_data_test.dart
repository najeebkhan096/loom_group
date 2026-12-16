import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/order_admin/data/repositories/firestore_order_admin_repository.dart';
import 'package:loom_group/features/orders/data/models/order_codecs.dart';
import 'package:loom_group/features/orders/data/models/order_model.dart';
import 'package:loom_group/features/orders/data/repositories/firestore_order_repository.dart';
import 'package:loom_group/features/orders/data/repositories/test_payment_gateway.dart';
import 'package:loom_group/features/orders/domain/entities/order.dart';
import 'package:loom_group/features/orders/domain/entities/order_page.dart';
import 'package:loom_group/features/orders/domain/entities/order_totals.dart';
import 'package:loom_group/features/orders/domain/entities/payment_card.dart';
import 'package:loom_group/features/orders/domain/repositories/payment_gateway.dart';

import '../../helpers/order_fixtures.dart';

NewOrder _newOrder({String customerId = 'customer-1'}) => NewOrder(
  customerId: customerId,
  customerEmail: 'sara@loom.test',
  lines: const [
    OrderLine(
      productId: 1,
      title: 'Bag',
      imageUrl: 'https://example.com/bag.png',
      unitPriceCents: 4950,
      quantity: 2,
    ),
  ],
  totals: OrderTotals.forSubtotal(9900),
  shippingAddress: validAddress,
  payment: const PaymentSummary(
    brand: CardBrand.visa,
    last4: '4242',
    transactionId: 'test_ch_abc',
  ),
);

/// Stores [count] orders for [customerId], one minute apart, the newest
/// last, with ids that sort in the same order.
Future<void> _seed(
  FakeFirebaseFirestore firestore, {
  required int count,
  String customerId = 'customer-1',
  String prefix = 'o',
  OrderStatus Function(int index)? status,
}) async {
  for (var i = 0; i < count; i++) {
    final json = OrderModel.toJson(_newOrder(customerId: customerId))
      ..['createdAt'] = Timestamp.fromDate(DateTime(2026, 12, 1, 9, i))
      ..['updatedAt'] = Timestamp.fromDate(DateTime(2026, 12, 1, 9, i))
      ..['status'] = OrderStatusCodec.encode(
        status?.call(i) ?? OrderStatus.placed,
      )
      ..['statusTimes'] = {
        'placed': Timestamp.fromDate(DateTime(2026, 12, 1, 9, i)),
      };
    await firestore
        .collection('orders')
        .doc('$prefix${i.toString().padLeft(2, '0')}')
        .set(json);
  }
}

void main() {
  // Server timestamps are built by the Firestore instance that exists, so
  // make the fake one exist before any is built.
  setUpAll(FakeFirebaseFirestore.new);

  group('OrderModel', () {
    test('writes whole cents, the totals and server timestamps', () {
      final json = OrderModel.toJson(_newOrder());

      expect(json['subtotalCents'], 9900);
      expect(json['shippingCents'], OrderTotals.flatShippingCents);
      expect(json['totalCents'], 9900 + OrderTotals.flatShippingCents);
      expect(json['itemCount'], 2);
      expect(json['status'], 'placed');
      expect((json['statusTimes']! as Map)['placed'], isA<FieldValue>());
      expect(json['createdAt'], isA<FieldValue>());
      expect(json['payment'], {
        'brand': 'visa',
        'last4': '4242',
        'transactionId': 'test_ch_abc',
      });
    });

    test('reads back what it wrote', () {
      final json = OrderModel.toJson(_newOrder())
        ..['createdAt'] = Timestamp.fromDate(DateTime(2026, 12, 1))
        ..['updatedAt'] = Timestamp.fromDate(DateTime(2026, 12, 2));

      final order = OrderModel.fromJson('id-1', json);

      expect(order.id, 'id-1');
      expect(order.lines.single.quantity, 2);
      expect(order.totals, OrderTotals.forSubtotal(9900));
      expect(order.shippingAddress, validAddress);
      expect(order.payment.brand, CardBrand.visa);
      expect(order.createdAt, DateTime(2026, 12, 1));
      expect(order.updatedAt, DateTime(2026, 12, 2));
    });

    test('refuses a document that is not an order', () {
      expect(
        () => OrderModel.fromJson('x', {'status': 'lost', 'customerId': 'c'}),
        throwsA(anything),
      );
    });
  });

  group('FirestoreOrderRepository', () {
    late FakeFirebaseFirestore firestore;
    late FirestoreOrderRepository repository;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      repository = FirestoreOrderRepository(firestore);
    });

    test('places a paid order with a generated id', () async {
      final result = await repository.placeOrder(_newOrder());

      final order = (result as Success<Order>).value;
      final stored = await firestore.collection('orders').doc(order.id).get();
      expect(stored.exists, isTrue);
      expect(stored.data()!['customerId'], 'customer-1');
      expect(order.status, OrderStatus.placed);
    });

    test('pages through only the customer\'s orders, newest first', () async {
      await _seed(firestore, count: 5);
      await _seed(firestore, count: 3, customerId: 'someone-else', prefix: 'x');

      final first = await repository.getCustomerOrders(
        'customer-1',
        const OrderPageRequest(pageSize: 2),
      );
      final page1 = (first as Success<OrderPage>).value;
      expect(page1.orders.map((o) => o.id), ['o04', 'o03']);
      expect(page1.hasMore, isTrue);

      final second = await repository.getCustomerOrders(
        'customer-1',
        OrderPageRequest(after: page1.nextCursor, pageSize: 2),
      );
      final page2 = (second as Success<OrderPage>).value;
      expect(page2.orders.map((o) => o.id), ['o02', 'o01']);

      final third = await repository.getCustomerOrders(
        'customer-1',
        OrderPageRequest(after: page2.nextCursor, pageSize: 2),
      );
      final page3 = (third as Success<OrderPage>).value;
      expect(page3.orders.map((o) => o.id), ['o00']);
      expect(page3.hasMore, isFalse);
    });

    test('filters by status', () async {
      await _seed(
        firestore,
        count: 4,
        status: (i) => i.isEven ? OrderStatus.dispatched : OrderStatus.placed,
      );

      final result = await repository.getCustomerOrders(
        'customer-1',
        const OrderPageRequest(status: OrderStatus.dispatched),
      );

      expect((result as Success<OrderPage>).value.orders.map((o) => o.id), [
        'o02',
        'o00',
      ]);
    });

    test('someone else\'s order reads as not found', () async {
      await _seed(firestore, count: 1, customerId: 'someone-else');

      expect(
        await repository.getCustomerOrder('customer-1', 'o00'),
        isA<FailureResult<Order>>().having(
          (r) => r.failure,
          'failure',
          isA<OrderNotFoundFailure>(),
        ),
      );
      expect(
        await repository.getCustomerOrder('someone-else', 'o00'),
        isA<Success<Order>>(),
      );
      expect(
        await repository.getCustomerOrder('customer-1', 'missing'),
        isA<FailureResult<Order>>().having(
          (r) => r.failure,
          'failure',
          isA<OrderNotFoundFailure>(),
        ),
      );
    });
  });

  group('FirestoreOrderAdminRepository', () {
    late FakeFirebaseFirestore firestore;
    late FirestoreOrderAdminRepository repository;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      repository = FirestoreOrderAdminRepository(
        firestore,
        clock: () => testNow,
      );
    });

    test('lists every customer\'s orders', () async {
      await _seed(firestore, count: 2);
      await _seed(firestore, count: 2, customerId: 'someone-else', prefix: 'x');

      final result = await repository.getOrders(const OrderPageRequest());

      expect((result as Success<OrderPage>).value.orders, hasLength(4));
    });

    test('moves an order on when its status is unchanged', () async {
      await _seed(firestore, count: 1);
      final order =
          ((await repository.getOrder('o00')) as Success<Order>).value;

      final result = await repository.updateStatus(
        order,
        OrderStatus.processing,
      );

      expect((result as Success<Order>).value.status, OrderStatus.processing);
      expect(result.value.updatedAt, testNow);
      final stored = await firestore.collection('orders').doc('o00').get();
      expect(stored.data()!['status'], 'processing');
    });

    test('refuses to overwrite a status someone else changed', () async {
      await _seed(firestore, count: 1);
      final order =
          ((await repository.getOrder('o00')) as Success<Order>).value;
      await firestore.collection('orders').doc('o00').update({
        'status': 'cancelled',
      });

      final result = await repository.updateStatus(
        order,
        OrderStatus.processing,
      );

      expect((result as FailureResult<Order>).failure, isA<ConflictFailure>());
      final stored = await firestore.collection('orders').doc('o00').get();
      expect(stored.data()!['status'], 'cancelled');
    });

    test('a missing order is not found', () async {
      expect(
        await repository.getOrder('nope'),
        isA<FailureResult<Order>>().having(
          (r) => r.failure,
          'failure',
          isA<OrderNotFoundFailure>(),
        ),
      );
      expect(
        await repository.updateStatus(
          buildOrder(id: 'nope'),
          OrderStatus.processing,
        ),
        isA<FailureResult<Order>>().having(
          (r) => r.failure,
          'failure',
          isA<OrderNotFoundFailure>(),
        ),
      );
    });
  });

  group('TestPaymentGateway', () {
    final gateway = TestPaymentGateway(latency: Duration.zero);

    PaymentRequest request(String number, {int amount = 1000}) =>
        PaymentRequest(
          amountCents: amount,
          card: validCard.copyWith(number: number),
          description: 'Test',
        );

    test('charges success cards with a unique test transaction id', () async {
      final a = await gateway.charge(request('4242 4242 4242 4242'));
      final b = await gateway.charge(request('5555 5555 5555 4444'));

      final first = (a as Success<PaymentSummary>).value;
      final second = (b as Success<PaymentSummary>).value;
      expect(first.transactionId, startsWith('test_ch_'));
      expect(first.transactionId, isNot(second.transactionId));
      expect(second.brand, CardBrand.mastercard);
      expect(second.last4, '4444');
    });

    test('declines with the reason the test card stands for', () async {
      final result = await gateway.charge(request('4000 0000 0000 9995'));
      expect(
        (result as FailureResult<PaymentSummary>).failure,
        isA<PaymentDeclinedFailure>().having(
          (f) => f.reason,
          'reason',
          PaymentDeclineReason.insufficientFunds,
        ),
      );
    });

    test('refuses to charge nothing', () async {
      final result = await gateway.charge(
        request('4242 4242 4242 4242', amount: 0),
      );
      expect(
        (result as FailureResult<PaymentSummary>).failure,
        isA<InvalidInputFailure>(),
      );
    });

    test('records refunds', () async {
      await gateway.refund('test_ch_x', amountCents: 1000);
      expect(gateway.refunded, contains('test_ch_x'));
    });
  });
}
