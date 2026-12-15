import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/orders/data/repositories/test_payment_gateway.dart';
import 'package:loom_group/features/orders/domain/entities/cart.dart';
import 'package:loom_group/features/orders/domain/entities/money.dart';
import 'package:loom_group/features/orders/domain/entities/order.dart';
import 'package:loom_group/features/orders/domain/entities/order_totals.dart';
import 'package:loom_group/features/orders/domain/entities/payment_card.dart';
import 'package:loom_group/features/orders/domain/entities/shipping_address.dart';
import 'package:loom_group/features/orders/domain/entities/test_cards.dart';
import 'package:loom_group/features/orders/domain/usecases/place_order.dart';

import '../../helpers/order_fixtures.dart';
import '../../helpers/product_fixtures.dart';

void main() {
  group('Cents', () {
    test('converts prices without floating point drift', () {
      expect(Cents.fromPrice(19.99), 1999);
      expect(Cents.fromPrice(0.1 + 0.2), 30);
      expect(Cents.toPrice(1999), 19.99);
    });
  });

  group('Cart', () {
    final bag = buildProduct(price: 219.5);
    final watch = buildProduct(id: 2, title: 'Watch', price: 99);

    test('adds products, merging repeats into one line', () {
      final cart = Cart.empty.add(bag).add(watch).add(bag, quantity: 2);

      expect(cart.lines, hasLength(2));
      expect(cart.quantityOf(bag.id), 3);
      expect(cart.itemCount, 4);
      expect(cart.subtotalCents, 21950 * 3 + 9900);
    });

    test('keeps the price the product had when it was added', () {
      final cart = Cart.empty.add(bag);
      expect(cart.lineFor(bag.id)!.unitPriceCents, 21950);
    });

    test('caps each line and the number of lines', () {
      final full = Cart.empty.add(bag, quantity: 50);
      expect(full.quantityOf(bag.id), Cart.maxQuantityPerLine);
      expect(full.add(bag), full);

      var many = Cart.empty;
      for (var id = 1; id <= Cart.maxLines + 5; id++) {
        many = many.add(buildProduct(id: id));
      }
      expect(many.lines, hasLength(Cart.maxLines));
    });

    test('a quantity of zero removes the line', () {
      final cart = Cart.empty.add(bag).add(watch).setQuantity(bag.id, 0);
      expect(cart.lines.single.productId, watch.id);
      expect(cart.remove(watch.id).isEmpty, isTrue);
    });

    test('ignores non-positive quantities for new lines', () {
      expect(Cart.empty.add(bag, quantity: 0), Cart.empty);
    });
  });

  group('OrderTotals', () {
    test('charges flat shipping below the free shipping threshold', () {
      final totals = OrderTotals.forSubtotal(9900);
      expect(totals.shippingCents, OrderTotals.flatShippingCents);
      expect(totals.totalCents, 9900 + OrderTotals.flatShippingCents);
      expect(totals.centsToFreeShipping, 15000 - 9900);
    });

    test('ships free from the threshold, and nothing for an empty cart', () {
      expect(OrderTotals.forSubtotal(15000).hasFreeShipping, isTrue);
      expect(OrderTotals.forSubtotal(0).totalCents, 0);
    });
  });

  group('OrderStatus', () {
    test('a successful order goes placed to delivered, in order', () {
      expect(OrderStatus.journey, [
        OrderStatus.placed,
        OrderStatus.processing,
        OrderStatus.dispatched,
        OrderStatus.outForDelivery,
        OrderStatus.delivered,
      ]);
      for (var i = 0; i < OrderStatus.journey.length - 1; i++) {
        final status = OrderStatus.journey[i];
        expect(status.canMoveTo(OrderStatus.journey[i + 1]), isTrue);
        expect(status.step, i);
      }
    });

    test('never moves backwards or skips the warehouse', () {
      expect(OrderStatus.processing.canMoveTo(OrderStatus.placed), isFalse);
      expect(OrderStatus.placed.canMoveTo(OrderStatus.dispatched), isFalse);
      expect(OrderStatus.placed.canMoveTo(OrderStatus.delivered), isFalse);
    });

    test('a dispatched parcel may be delivered without a delivery scan', () {
      expect(OrderStatus.dispatched.canMoveTo(OrderStatus.delivered), isTrue);
    });

    test('can be cancelled only before it is dispatched', () {
      expect(OrderStatus.placed.isCancellable, isTrue);
      expect(OrderStatus.processing.isCancellable, isTrue);
      expect(OrderStatus.dispatched.isCancellable, isFalse);
      expect(OrderStatus.outForDelivery.isCancellable, isFalse);
      expect(OrderStatus.cancelled.step, -1);
    });

    test('delivered and cancelled are final', () {
      expect(OrderStatus.delivered.isFinal, isTrue);
      expect(OrderStatus.cancelled.isFinal, isTrue);
      expect(
        OrderStatus.values.where((status) => status.isFinal),
        hasLength(2),
      );
    });

    test('an order records when it reached each status', () {
      final placed = buildOrder();
      final at = DateTime(2026, 12, 2, 10);

      final dispatched = placed
          .withStatus(OrderStatus.processing, at)
          .withStatus(OrderStatus.dispatched, at.add(const Duration(hours: 3)));

      expect(placed.reachedAt(OrderStatus.placed), placed.createdAt);
      expect(dispatched.reachedAt(OrderStatus.processing), at);
      expect(
        dispatched.reachedAt(OrderStatus.dispatched),
        at.add(const Duration(hours: 3)),
      );
      expect(dispatched.reachedAt(OrderStatus.delivered), isNull);
      expect(dispatched.status, OrderStatus.dispatched);
    });

    test('order numbers are short and upper case', () {
      expect(buildOrder(id: 'abcdefghijk').number, 'LG-ABCDEFGH');
    });
  });

  group('PaymentCard', () {
    test('detects the brand and its lengths', () {
      expect(const PaymentCard(number: '4242').brand, CardBrand.visa);
      expect(const PaymentCard(number: '5555').brand, CardBrand.mastercard);
      expect(const PaymentCard(number: '2223').brand, CardBrand.mastercard);
      expect(const PaymentCard(number: '3782').brand, CardBrand.amex);
      expect(const PaymentCard(number: '6011').brand, CardBrand.discover);
      expect(CardBrand.amex.numberLength, 15);
      expect(CardBrand.amex.cvcLength, 4);
    });

    test('a complete, valid card has no errors', () {
      expect(validCard.validate(testNow), isEmpty);
    });

    test('rejects numbers failing the Luhn check', () {
      final card = validCard.copyWith(number: '4242 4242 4242 4241');
      expect(card.validate(testNow)[CardField.number], CardError.invalidNumber);
    });

    test('every test card number is a valid card number', () {
      for (final testCard in TestCard.all) {
        expect(
          PaymentCard.passesLuhn(testCard.digits),
          isTrue,
          reason: testCard.number,
        );
        expect(
          testCard.digits.length,
          CardBrand.of(testCard.digits).numberLength,
        );
      }
    });

    test('a card is valid through the end of its expiry month', () {
      final card = validCard.copyWith(expiry: '12/26');
      expect(card.validate(DateTime(2026, 12, 31, 23)), isEmpty);
      expect(
        card.validate(DateTime(2027, 1, 1))[CardField.expiry],
        CardError.expired,
      );
    });

    test('reports each missing or malformed field', () {
      final errors = const PaymentCard(
        expiry: '13/30',
        cvc: '12',
      ).validate(testNow);
      expect(errors, {
        CardField.number: CardError.required,
        CardField.expiry: CardError.invalidExpiry,
        CardField.cvc: CardError.invalidCvc,
        CardField.holderName: CardError.required,
      });
    });

    test('never prints the full number', () {
      expect(validCard.toString(), isNot(contains('4242 4242')));
      expect(validCard.toString(), contains('4242'));
    });
  });

  group('ShippingAddress', () {
    test(
      'a complete address is valid; postal code and line 2 are optional',
      () {
        expect(validAddress.validate(), isEmpty);
      },
    );

    test('normalizes spacing and postal code case', () {
      final address = validAddress
          .copyWith(fullName: '  Sara   Ali ', postalCode: 'ab1 2cd')
          .normalized();
      expect(address.fullName, 'Sara Ali');
      expect(address.postalCode, 'AB1 2CD');
    });

    test('requires the essentials and a plausible phone', () {
      final errors = const ShippingAddress(phone: '12ab').validate();
      expect(errors[AddressField.fullName], AddressError.required);
      expect(errors[AddressField.line1], AddressError.required);
      expect(errors[AddressField.city], AddressError.required);
      expect(errors[AddressField.country], AddressError.required);
      expect(errors[AddressField.phone], AddressError.invalidPhone);
      expect(errors.containsKey(AddressField.line2), isFalse);
    });

    test('rejects overlong fields', () {
      final address = validAddress.copyWith(line1: 'x' * 81);
      expect(address.validate()[AddressField.line1], AddressError.tooLong);
    });
  });

  group('PlaceOrder', () {
    late FakeOrderRepository orders;
    late TestPaymentGateway payments;
    late PlaceOrder placeOrder;
    final cart = Cart.empty.add(buildProduct(price: 49.5), quantity: 2);

    setUp(() {
      orders = FakeOrderRepository();
      payments = TestPaymentGateway(latency: Duration.zero);
      placeOrder = PlaceOrder(orders, payments, clock: () => testNow);
    });

    Future<Result<Order>> place({
      Cart? withCart,
      PaymentCard card = validCard,
      ShippingAddress address = validAddress,
    }) => placeOrder(
      customer: testCustomer,
      cart: withCart ?? cart,
      address: address,
      card: card,
    );

    test('charges the computed total and stores a paid order', () async {
      final result = await place();

      final order = (result as Success<Order>).value;
      expect(order.status, OrderStatus.placed);
      expect(order.customerId, testCustomer.id);
      expect(order.totals.subtotalCents, 9900);
      expect(order.totals.shippingCents, OrderTotals.flatShippingCents);
      expect(order.payment.last4, '4242');
      expect(order.payment.transactionId, startsWith('test_ch_'));
      expect(orders.orders, [order]);
    });

    test('stores the normalized address', () async {
      final result = await place(
        address: validAddress.copyWith(city: '  Doha  '),
      );
      expect((result as Success<Order>).value.shippingAddress.city, 'Doha');
    });

    test('a declined card places nothing and says why', () async {
      for (final testCard in TestCard.all.where((card) => !card.succeeds)) {
        final result = await place(
          card: validCard.copyWith(number: testCard.number, cvc: '123'),
        );
        expect(
          result,
          FailureResult<Order>(
            PaymentDeclinedFailure(
              testCard.outcome!,
              'Test card ${testCard.digits.substring(12)}',
            ),
          ),
          reason: testCard.number,
        );
      }
      expect(orders.orders, isEmpty);
    });

    test('an unknown real card number is declined, never charged', () async {
      final result = await place(
        card: validCard.copyWith(number: '4111 1111 1111 1111'),
      );
      expect(
        (result as FailureResult<Order>).failure,
        isA<PaymentDeclinedFailure>(),
      );
    });

    test('refunds the charge when the order cannot be stored', () async {
      orders.placeFailure = const PermissionDeniedFailure();

      final result = await place();

      expect(result, const FailureResult<Order>(PermissionDeniedFailure()));
      expect(payments.refunded, hasLength(1));
      expect(payments.refunded.single, startsWith('test_ch_'));
    });

    test('refuses an empty cart, an invalid address or card', () async {
      expect(await place(withCart: Cart.empty), isA<FailureResult<Order>>());
      expect(
        await place(address: const ShippingAddress()),
        isA<FailureResult<Order>>(),
      );
      expect(
        await place(card: validCard.copyWith(expiry: '01/20')),
        isA<FailureResult<Order>>(),
      );
      expect(orders.orders, isEmpty);
      expect(payments.refunded, isEmpty);
    });
  });
}
