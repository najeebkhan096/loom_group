import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/admin/admin_app.dart';
import 'package:loom_group/admin/routing/admin_routes.dart';
import 'package:loom_group/core/config/backend_capabilities.dart';
import 'package:loom_group/features/orders/data/repositories/test_payment_gateway.dart';
import 'package:loom_group/features/orders/domain/entities/order.dart';

import '../helpers/admin_test_dependencies.dart';
import '../helpers/fake_admin_backend.dart';
import '../helpers/order_fixtures.dart';
import '../helpers/pump_app.dart';

/// Order management in the admin, against in-memory orders and the test
/// payment gateway.
void main() {
  late FakeOrderAdminRepository orders;
  late TestPaymentGateway payments;

  final paid = buildOrder(id: 'paid0001', createdAt: DateTime(2026, 12, 3));
  final shipped = buildOrder(
    id: 'ship0002',
    status: OrderStatus.shipped,
    createdAt: DateTime(2026, 12, 2),
    transactionId: 'test_ch_2',
  );

  setUp(() {
    orders = FakeOrderAdminRepository([paid, shipped]);
    payments = TestPaymentGateway(latency: Duration.zero);
    setUpAdminDependencies(
      capabilities: BackendCapabilities.full,
      authRepository: FakeAdminAuthRepository(),
      orderAdminRepository: orders,
      paymentGateway: payments,
    );
  });

  Future<void> tapText(WidgetTester tester, String text) async {
    final target = find.text(text).last;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> signInAt(WidgetTester tester, String location) async {
    tester.setScreenSize(const Size(1280, 900));
    await tester.pumpWidget(AdminApp(initialLocation: location));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, testL10n.emailLabel),
      'ops@loom.test',
    );
    await tester.enterText(
      find.widgetWithText(TextField, testL10n.passwordLabel),
      'correct-horse',
    );
    await tapText(tester, testL10n.signInButton);
  }

  testWidgets('the sidebar leads to every order, filterable by status', (
    tester,
  ) async {
    await signInAt(tester, AdminRoutes.dashboard);

    await tapText(tester, testL10n.navOrders);

    expect(find.text(testL10n.ordersSubtitle), findsOneWidget);
    expect(find.text(paid.number), findsOneWidget);
    expect(find.text(shipped.number), findsOneWidget);

    // The fake ignores the filter, so check the chip instead of the rows.
    final shippedChip = find.widgetWithText(
      ChoiceChip,
      testL10n.orderStatusShipped,
    );
    await tester.tap(shippedChip);
    await tester.pumpAndSettle();
    final chip = tester.widget<ChoiceChip>(shippedChip);
    expect(chip.selected, isTrue);
  });

  testWidgets('an admin fulfils an order, and the list follows', (
    tester,
  ) async {
    await signInAt(tester, AdminRoutes.orders);

    await tapText(tester, paid.number);
    expect(find.text(testL10n.orderNumberLabel(paid.number)), findsOneWidget);
    expect(find.text(paid.customerEmail), findsWidgets);

    await tapText(tester, testL10n.markOrderAs(testL10n.orderStatusProcessing));
    expect(orders.stored[paid.id]!.status, OrderStatus.processing);
    expect(
      find.text(testL10n.orderStatusUpdated(testL10n.orderStatusProcessing)),
      findsOneWidget,
    );
    // Now it can ship, or still be cancelled.
    expect(
      find.text(testL10n.markOrderAs(testL10n.orderStatusShipped)),
      findsOneWidget,
    );

    await tapText(tester, testL10n.backToOrders);
    expect(find.text(testL10n.orderStatusProcessing), findsWidgets);
  });

  testWidgets('cancelling asks first, then refunds the customer', (
    tester,
  ) async {
    await signInAt(tester, AdminRoutes.order(paid.id));

    await tapText(tester, testL10n.cancelAndRefund);
    expect(find.text(testL10n.cancelOrderTitle), findsOneWidget);

    // Keeping the order changes nothing.
    await tapText(tester, testL10n.keepOrder);
    expect(orders.stored[paid.id]!.status, OrderStatus.paid);
    expect(payments.refunded, isEmpty);

    await tapText(tester, testL10n.cancelAndRefund);
    await tapText(tester, testL10n.cancelAndRefund);

    expect(orders.stored[paid.id]!.status, OrderStatus.cancelled);
    expect(payments.refunded, {paid.payment.transactionId});
    expect(find.text(testL10n.orderFinalNotice), findsOneWidget);
  });

  testWidgets('an unknown order says so', (tester) async {
    await signInAt(tester, AdminRoutes.order('nope'));

    expect(find.text(testL10n.orderNotFound), findsOneWidget);
  });
}
