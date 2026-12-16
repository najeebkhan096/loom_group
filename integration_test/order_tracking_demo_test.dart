import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:loom_group/core/l10n/l10n.dart';
import 'package:loom_group/features/orders/presentation/widgets/order_widgets.dart';
import 'package:loom_group/features/products/presentation/widgets/product_card.dart';
import 'package:loom_group/main.dart' as app;

/// Live order tracking, to watch on a simulator: opens the demo shopper's
/// latest order and waits while the store moves it to delivered (from the
/// admin web, or a script). Signs in with DEMO_EMAIL and DEMO_PASSWORD if
/// needed, like `full_app_demo_test.dart`.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  const email = String.fromEnvironment('DEMO_EMAIL');
  const password = String.fromEnvironment('DEMO_PASSWORD');
  final l10n = lookupAppLocalizations(const Locale('en'));

  testWidgets('order tracking updates live', (tester) async {
    Future<void> beat([int ms = 1200]) async {
      final end = DateTime.now().add(Duration(milliseconds: ms));
      while (DateTime.now().isBefore(end)) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    Future<void> waitFor(Finder finder, {int seconds = 20}) async {
      final end = DateTime.now().add(Duration(seconds: seconds));
      while (finder.evaluate().isEmpty) {
        if (DateTime.now().isAfter(end)) {
          throw TestFailure('Timed out waiting for $finder');
        }
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> tap(Finder finder, {int pause = 1200}) async {
      await waitFor(finder);
      await tester.ensureVisible(finder.first);
      await beat(300);
      await tester.tap(finder.first);
      await beat(pause);
    }

    await app.main();
    await waitFor(find.byType(ProductCard));
    await beat(1500);

    await tap(
      find.byTooltip(l10n.accountButtonSignedOut).evaluate().isEmpty
          ? find.byTooltip(l10n.accountButtonSignedIn('Demo Shopper'))
          : find.byTooltip(l10n.accountButtonSignedOut),
    );
    if (find.text(l10n.myOrdersTitle).evaluate().isEmpty) {
      await tester.enterText(
        find.widgetWithText(TextField, l10n.emailLabel),
        email,
      );
      await tester.enterText(
        find.widgetWithText(TextField, l10n.passwordLabel),
        password,
      );
      await tap(find.widgetWithText(FilledButton, l10n.accountSignInTab));
      await tap(find.byTooltip(l10n.accountButtonSignedIn('Demo Shopper')));
    }
    await tap(find.text(l10n.myOrdersTitle), pause: 1800);
    await tap(find.byType(OrderTile), pause: 1500);

    await waitFor(find.text(l10n.orderProgressSection));
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -140));
    await beat(1500);

    // Tells the script driving the store that the screen is ready.
    debugPrint('TRACKING_READY');
    await waitFor(find.text(l10n.orderStepDeliveredDetail), seconds: 120);
    await beat(4000);
  });
}
