import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:loom_group/app.dart';
import 'package:loom_group/core/di/injection_container.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/l10n/failure_messages.dart';
import 'package:loom_group/core/routing/app_router.dart';
import 'package:loom_group/core/routing/app_routes.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/account/domain/entities/account_details.dart';
import 'package:loom_group/features/account/domain/entities/customer.dart';
import 'package:loom_group/features/account/domain/repositories/customer_auth_repository.dart';
import 'package:loom_group/features/orders/data/repositories/test_payment_gateway.dart';
import 'package:loom_group/features/orders/domain/repositories/order_repository.dart';
import 'package:loom_group/features/orders/domain/repositories/payment_gateway.dart';

import '../../helpers/order_fixtures.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/test_dependencies.dart';

/// Accounts that are already signed in, or not.
class _FakeAccounts implements CustomerAuthRepository {
  _FakeAccounts(this.customer);

  final Customer? customer;

  @override
  Stream<Customer?> watchCustomer() => Stream.value(customer);

  @override
  Future<Result<Customer>> signInWithEmail(AccountDetails details) async =>
      const FailureResult(InvalidCredentialsFailure());

  @override
  Future<Result<Customer>> register(AccountDetails details) async =>
      const FailureResult(BackendUnavailableFailure());

  @override
  Future<Result<Customer?>> signInWithGoogle() async =>
      const FailureResult(BackendUnavailableFailure());

  @override
  Future<Result<void>> sendPasswordReset(String email) async =>
      const Success<void>(null);

  @override
  Future<Result<void>> signOut() async => const Success<void>(null);
}

void main() {
  late FakeOrderRepository orders;

  Future<GoRouter> pumpShop(WidgetTester tester, {Customer? customer}) async {
    tester.setScreenSize(const Size(480, 1600));
    setUpRealDependencies();
    orders = FakeOrderRepository();
    sl
      ..allowReassignment = true
      ..registerSingleton<CustomerAuthRepository>(_FakeAccounts(customer))
      ..registerSingleton<OrderRepository>(orders)
      ..registerSingleton<PaymentGateway>(
        TestPaymentGateway(latency: const Duration(milliseconds: 50)),
      )
      ..allowReassignment = false;
    final router = createAppRouter(initialLocation: AppRoutes.product(1));
    addTearDown(router.dispose);
    await tester.pumpWidget(LoomApp(router: router));
    await tester.pumpAndSettle();
    return router;
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> enter(WidgetTester tester, String label, String text) async {
    final field = find.widgetWithText(TextFormField, label);
    await tester.ensureVisible(field);
    await tester.enterText(field, text);
    await tester.pump();
  }

  testWidgets('signed out, the cart asks to sign in before checkout', (
    tester,
  ) async {
    final router = await pumpShop(tester);

    await tapVisible(tester, find.text(testL10n.addToCart));
    expect(find.text(testL10n.addedToCart), findsOneWidget);
    expect(find.text(testL10n.inCartCount(1)), findsOneWidget);

    await tapVisible(tester, find.text(testL10n.inCartCount(1)));
    expect(router.state.uri.path, AppRoutes.cart);
    expect(find.text(testL10n.signInToCheckout), findsOneWidget);

    // The "Added to cart" confirmation times out instead of following the
    // shopper from screen to screen.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text(testL10n.addedToCart), findsNothing);

    await tapVisible(tester, find.text(testL10n.signInToCheckout));
    expect(router.state.uri.path, AppRoutes.account);
    expect(find.text(testL10n.accountSignInHeading), findsOneWidget);
  });

  testWidgets('checkout with test cards: a decline, then a paid order', (
    tester,
  ) async {
    final router = await pumpShop(tester, customer: testCustomer);

    await tapVisible(tester, find.text(testL10n.addToCart));
    await tapVisible(tester, find.text(testL10n.addToCart));
    await tapVisible(tester, find.text(testL10n.inCartCount(2)));
    await tapVisible(tester, find.textContaining(testL10n.checkout));
    expect(router.state.uri.path, AppRoutes.checkout);

    // Paying with nothing filled in shows what is missing.
    await tapVisible(tester, find.textContaining('Pay '));
    expect(find.text(testL10n.fieldRequired), findsWidgets);
    expect(orders.orders, isEmpty);

    await enter(tester, testL10n.fieldPhone, '+974 5555 1234');
    await enter(tester, testL10n.fieldAddressLine1, '12 Corniche Street');
    await enter(tester, testL10n.fieldCity, 'Doha');
    await enter(tester, testL10n.fieldCountry, 'Qatar');

    // A card that the bank declines.
    await tapVisible(tester, find.byTooltip('4000 0000 0000 9995'));
    await tapVisible(tester, find.textContaining('Pay '));
    expect(
      find.text(
        const PaymentDeclinedFailure(
          PaymentDeclineReason.insufficientFunds,
        ).message(testL10n),
      ),
      findsOneWidget,
    );
    expect(orders.orders, isEmpty);

    // A card that succeeds.
    await tapVisible(tester, find.byTooltip('4242 4242 4242 4242'));
    await tester.ensureVisible(find.textContaining('Pay '));
    await tester.tap(find.textContaining('Pay '));
    await tester.pump();
    // While the card is charged, the form is locked and the button busy.
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is CircularProgressIndicator &&
            widget.semanticsLabel == testL10n.processingPayment,
      ),
      findsOneWidget,
    );
    await tester.pumpAndSettle();

    final order = orders.orders.single;
    expect(order.itemCount, 2);
    expect(order.shippingAddress.city, 'Doha');
    expect(find.text(testL10n.orderPlacedTitle), findsOneWidget);
    expect(
      find.text(testL10n.orderPlacedMessage(order.number)),
      findsOneWidget,
    );

    await tapVisible(tester, find.text(testL10n.viewMyOrders));
    expect(router.state.uri.path, AppRoutes.order(order.id));
    expect(find.text(testL10n.orderNumberLabel(order.number)), findsOneWidget);
    expect(find.text(testL10n.orderStatusPlaced), findsWidgets);

    // The cart was emptied.
    await tapVisible(tester, find.byTooltip(testL10n.back).first);
    expect(router.state.uri.path, AppRoutes.orders);
    expect(find.text(testL10n.orderNumberLabel(order.number)), findsOneWidget);
  });
}
