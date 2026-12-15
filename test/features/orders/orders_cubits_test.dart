import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/orders/data/repositories/in_memory_cart_repository.dart';
import 'package:loom_group/features/orders/data/repositories/test_payment_gateway.dart';
import 'package:loom_group/features/orders/domain/entities/cart.dart';
import 'package:loom_group/features/orders/domain/entities/order.dart';
import 'package:loom_group/features/orders/domain/entities/order_page.dart';
import 'package:loom_group/features/orders/domain/entities/payment_card.dart';
import 'package:loom_group/features/orders/domain/entities/shipping_address.dart';
import 'package:loom_group/features/orders/domain/entities/test_cards.dart';
import 'package:loom_group/features/orders/domain/usecases/place_order.dart';
import 'package:loom_group/features/orders/presentation/bloc/cart/cart_cubit.dart';
import 'package:loom_group/features/orders/presentation/bloc/checkout/checkout_cubit.dart';
import 'package:loom_group/features/orders/presentation/bloc/order_detail/order_detail_cubit.dart';
import 'package:loom_group/features/orders/presentation/bloc/order_list/order_list_cubit.dart';

import '../../helpers/order_fixtures.dart';
import '../../helpers/product_fixtures.dart';

void main() {
  group('CartCubit', () {
    late InMemoryCartRepository repository;
    late CartCubit cubit;
    final bag = buildProduct();

    setUp(() {
      repository = InMemoryCartRepository();
      cubit = CartCubit(repository: repository);
    });
    tearDown(() => cubit.close());

    test('restores the stored cart', () async {
      final stored = Cart.empty.add(bag, quantity: 2);
      await repository.write(stored);

      await cubit.load();

      expect(cubit.state, stored);
    });

    test('adds, changes and removes, keeping the store in step', () async {
      expect(cubit.add(bag), isTrue);
      expect(cubit.setQuantity(bag.id, 3), isTrue);
      expect(cubit.state.quantityOf(bag.id), 3);
      expect(await repository.read(), cubit.state);

      cubit.remove(bag.id);
      expect(cubit.state.isEmpty, isTrue);
      expect((await repository.read()).isEmpty, isTrue);
    });

    test('says when a limit stopped an add', () {
      cubit.add(bag, quantity: Cart.maxQuantityPerLine);
      expect(cubit.add(bag), isFalse);
    });

    test('clear empties the cart', () {
      cubit
        ..add(bag)
        ..clear();
      expect(cubit.state, Cart.empty);
    });
  });

  group('CheckoutCubit', () {
    late FakeOrderRepository orders;
    late CheckoutCubit cubit;
    final cart = Cart.empty.add(buildProduct(price: 49.5));

    setUp(() {
      orders = FakeOrderRepository();
      cubit = CheckoutCubit(
        placeOrder: PlaceOrder(
          orders,
          TestPaymentGateway(latency: Duration.zero),
          clock: () => testNow,
        ),
        customer: testCustomer,
        clock: () => testNow,
      );
    });
    tearDown(() => cubit.close());

    test('starts with the customer\'s name and hides errors', () {
      expect(cubit.state.address.fullName, testCustomer.name);
      expect(cubit.state.hasErrors, isTrue);
      expect(cubit.state.visibleCardErrors, isEmpty);
    });

    test('paying with errors shows them and charges nothing', () async {
      await cubit.pay(cart);

      expect(cubit.state.showErrors, isTrue);
      expect(cubit.state.visibleCardErrors, isNotEmpty);
      expect(cubit.state.status, CheckoutStatus.editing);
      expect(orders.orders, isEmpty);
    });

    test('a test card fills a valid card', () {
      cubit.useTestCard(TestCard.all.first);

      expect(cubit.state.card.digits, TestCard.all.first.digits);
      expect(cubit.state.cardErrors, isEmpty);
      expect(cubit.state.card.holderName, testCustomer.name);
    });

    test('an American Express test card gets a four digit code', () {
      cubit.useTestCard(
        TestCard.all.firstWhere(
          (card) => CardBrand.of(card.digits) == CardBrand.amex,
        ),
      );
      expect(cubit.state.card.cvc, hasLength(4));
      expect(cubit.state.cardErrors, isEmpty);
    });

    test('pays, places the order and forgets the card', () async {
      cubit
        ..addressChanged(validAddress)
        ..useTestCard(TestCard.all.first);

      final states = <CheckoutStatus>[];
      final sub = cubit.stream.listen((s) => states.add(s.status));
      await cubit.pay(cart);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(states, [CheckoutStatus.paying, CheckoutStatus.placed]);
      expect(cubit.state.order, orders.orders.single);
      expect(cubit.state.card, const PaymentCard());
    });

    test('a decline returns to editing with the reason', () async {
      cubit
        ..addressChanged(validAddress)
        ..useTestCard(
          TestCard.all.firstWhere(
            (card) => card.outcome == PaymentDeclineReason.insufficientFunds,
          ),
        );

      await cubit.pay(cart);

      expect(cubit.state.status, CheckoutStatus.editing);
      expect(
        cubit.state.failure,
        isA<PaymentDeclinedFailure>().having(
          (f) => f.reason,
          'reason',
          PaymentDeclineReason.insufficientFunds,
        ),
      );

      cubit.useTestCard(TestCard.all.first);
      expect(cubit.state.failure, isNull, reason: 'editing clears it');
    });

    test('edits are ignored once placed', () async {
      cubit
        ..addressChanged(validAddress)
        ..useTestCard(TestCard.all.first);
      await cubit.pay(cart);

      cubit.addressChanged(const ShippingAddress());

      expect(cubit.state.address, validAddress);
    });
  });

  group('OrderListCubit', () {
    late List<OrderPageRequest> requests;
    late Map<OrderCursor?, Completer<Result<OrderPage>>> pending;

    final first = [
      buildOrder(id: 'a', createdAt: DateTime(2026, 12, 3)),
      buildOrder(id: 'b', createdAt: DateTime(2026, 12, 2)),
    ];
    final second = [buildOrder(id: 'c', createdAt: DateTime(2026, 12, 1))];
    final cursor = OrderCursor(DateTime(2026, 12, 2), 'b');

    Future<Result<OrderPage>> loader(OrderPageRequest request) async {
      requests.add(request);
      if (request.status == OrderStatus.cancelled) {
        return const FailureResult(DataLoadFailure());
      }
      return request.after == null
          ? Success(OrderPage(orders: first, nextCursor: cursor))
          : Success(OrderPage(orders: second));
    }

    setUp(() {
      requests = [];
      pending = {};
    });

    test('loads the first page, then the next', () async {
      final cubit = OrderListCubit(loader, pageSize: 2);
      addTearDown(cubit.close);

      await cubit.load();
      expect(cubit.state.phase, OrderListPhase.loaded);
      expect(cubit.state.orders, first);
      expect(cubit.state.hasMore, isTrue);

      await cubit.loadMore();
      expect(cubit.state.orders, [...first, ...second]);
      expect(cubit.state.hasMore, isFalse);
      expect(requests.last.after, cursor);
      expect(requests.last.pageSize, 2);

      await cubit.loadMore();
      expect(requests, hasLength(2), reason: 'nothing more to load');
    });

    test('filtering reloads with the status, and failures show', () async {
      final cubit = OrderListCubit(loader);
      addTearDown(cubit.close);
      await cubit.load();

      await cubit.filterByStatus(OrderStatus.cancelled);

      expect(requests.last.status, OrderStatus.cancelled);
      expect(cubit.state.phase, OrderListPhase.failure);
      expect(cubit.state.failure, const DataLoadFailure());
    });

    test('a page that arrives after the filter changed is dropped', () async {
      final slow = Completer<Result<OrderPage>>();
      var calls = 0;
      final cubit = OrderListCubit((request) {
        calls++;
        return calls == 1
            ? slow.future
            : Future.value(Success(OrderPage(orders: second)));
      });
      addTearDown(cubit.close);

      final firstLoad = cubit.load();
      await cubit.filterByStatus(OrderStatus.dispatched);
      slow.complete(Success(OrderPage(orders: first)));
      await firstLoad;

      expect(cubit.state.orders, second);
      expect(cubit.state.status, OrderStatus.dispatched);
      expect(pending, isEmpty);
    });

    test('follows published updates', () async {
      final updates = StreamController<Order>();
      final cubit = OrderListCubit(loader, updates: updates.stream);
      addTearDown(cubit.close);
      addTearDown(updates.close);
      await cubit.load();

      updates.add(first.first.withStatus(OrderStatus.dispatched, testNow));
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.orders.first.status, OrderStatus.dispatched);
    });

    test('an update leaves a filtered list it no longer matches', () async {
      final cubit = OrderListCubit(
        (request) async => Success(OrderPage(orders: first)),
      );
      addTearDown(cubit.close);
      await cubit.filterByStatus(OrderStatus.placed);

      cubit.replace(first.first.withStatus(OrderStatus.processing, testNow));

      expect(cubit.state.orders.map((o) => o.id), ['b']);
    });
  });

  group('OrderDetailCubit', () {
    test('shows the preview at once, then the latest', () async {
      final latest = buildOrder(status: OrderStatus.dispatched);
      final cubit = OrderDetailCubit((id) async => Success(latest));
      addTearDown(cubit.close);

      final states = <OrderDetailState>[];
      final sub = cubit.stream.listen(states.add);
      await cubit.load('order-1', preview: buildOrder());
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(states, [
        OrderDetailLoaded(buildOrder()),
        OrderDetailLoaded(latest),
      ]);
    });

    test('a missing order is not found; other failures can retry', () async {
      var failure = const FailureResult<Order>(OrderNotFoundFailure());
      final cubit = OrderDetailCubit((id) async => failure);
      addTearDown(cubit.close);

      await cubit.load('x');
      expect(cubit.state, const OrderDetailNotFound());

      failure = const FailureResult<Order>(DataLoadFailure());
      await cubit.retry();
      expect(cubit.state, const OrderDetailFailure(DataLoadFailure()));
    });

    test('keeps showing the preview if the refresh fails', () async {
      final cubit = OrderDetailCubit(
        (id) async => const FailureResult(DataLoadFailure()),
      );
      addTearDown(cubit.close);

      await cubit.load('order-1', preview: buildOrder());

      expect(cubit.state, OrderDetailLoaded(buildOrder()));
    });
  });
}
