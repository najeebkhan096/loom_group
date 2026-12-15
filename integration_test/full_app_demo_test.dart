import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:loom_group/core/l10n/l10n.dart';
import 'package:loom_group/features/products/presentation/widgets/product_card.dart';
import 'package:loom_group/main.dart' as app;

/// A paced walkthrough of the whole shopper app against the live Firebase
/// backend, meant to be watched on a simulator:
///
/// ```sh
/// flutter test integration_test/full_app_demo_test.dart -d <simulator> \
///   --dart-define=DEMO_EMAIL=someone@example.com \
///   --dart-define=DEMO_PASSWORD=<a new password>
/// ```
///
/// It creates the demo account if it doesn't exist, and places a real
/// (test-mode) order, which then shows in the admin's Orders section.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  const email = String.fromEnvironment('DEMO_EMAIL');
  const password = String.fromEnvironment('DEMO_PASSWORD');
  final l10n = lookupAppLocalizations(const Locale('en'));

  testWidgets('full shopper journey', (tester) async {
    expect(email, isNotEmpty, reason: 'Pass --dart-define=DEMO_EMAIL');
    expect(password.length, greaterThanOrEqualTo(8));

    /// Lets the viewer see the current screen.
    Future<void> beat([int ms = 1400]) async {
      final end = DateTime.now().add(Duration(milliseconds: ms));
      while (DateTime.now().isBefore(end)) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    /// Waits for [finder] to appear: network calls finish on their own time.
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

    Future<void> type(Finder field, String text) async {
      await waitFor(field);
      await tester.ensureVisible(field.first);
      await tester.tap(field.first);
      await beat(250);
      // Types a few characters at a time, so it reads like typing.
      for (var i = 1; i <= text.length; i += 3) {
        await tester.enterText(field.first, text.substring(0, i));
        await tester.pump(const Duration(milliseconds: 60));
      }
      await tester.enterText(field.first, text);
      await beat(300);
    }

    Finder field(String label) => find.widgetWithText(TextField, label);
    Finder formField(String label) => find.widgetWithText(TextFormField, label);

    // 1. Launch: the catalogue loads from Firestore.
    await app.main();
    await waitFor(find.byType(ProductCard));
    await beat(2000);

    // 2. Lazy loading: scroll down the listing and back.
    final list = find.byType(Scrollable).first;
    for (var i = 0; i < 3; i++) {
      await tester.fling(list, const Offset(0, -700), 1500);
      await beat(900);
    }
    for (var i = 0; i < 3; i++) {
      await tester.fling(list, const Offset(0, 900), 2000);
      await beat(500);
    }
    await beat();

    // 3. Search, then filter by category.
    await type(field(l10n.searchHint), 'watch');
    await beat(2000);
    await tap(find.byTooltip(l10n.clearSearch));
    await tap(find.widgetWithText(ChoiceChip, 'Bags'), pause: 2000);
    // Tapping the selected category again shows every product.
    await tap(find.widgetWithText(ChoiceChip, 'Bags'));

    // 4. Product details: swipe the gallery, add to cart twice.
    await tap(find.byType(ProductCard), pause: 1800);
    await tap(find.text(l10n.addToCart));
    await tap(find.text(l10n.addToCart), pause: 1600);

    // 5. Back, open a second product and add it too.
    await tap(find.byTooltip(l10n.back));
    await tester.fling(list, const Offset(0, -400), 1000);
    await beat(800);
    await tap(find.byType(ProductCard).at(2), pause: 1600);
    await tap(find.text(l10n.addToCart), pause: 1600);
    await tap(find.text(l10n.viewCart).last, pause: 2000);

    // 6. Cart: change a quantity, then check out (sign in first).
    await tap(find.byIcon(Icons.add_rounded), pause: 1500);
    final signInFirst = find.text(l10n.signInToCheckout);
    if (signInFirst.evaluate().isNotEmpty) {
      await tap(signInFirst, pause: 1500);
      // Sign in, or create the demo account the first time.
      await type(field(l10n.emailLabel), email);
      await type(field(l10n.passwordLabel), password);
      await tap(find.widgetWithText(FilledButton, l10n.accountSignInTab));
      await beat(2500);
      if (find.text(l10n.signInToCheckout).evaluate().isEmpty &&
          find.text(l10n.accountRegisterTab).evaluate().isNotEmpty) {
        await tap(find.text(l10n.accountRegisterTab).first);
        await type(field(l10n.nameLabel), 'Demo Shopper');
        await type(field(l10n.emailLabel), email);
        await type(field(l10n.passwordLabel), password);
        await tap(find.widgetWithText(FilledButton, l10n.createAccountButton));
      }
      await waitFor(find.textContaining('${l10n.checkout} · '));
      await beat(1800);
    }
    await tap(find.textContaining('${l10n.checkout} · '), pause: 1800);

    // 7. Checkout: shipping address.
    await type(formField(l10n.fieldPhone), '+974 5555 1234');
    await type(formField(l10n.fieldAddressLine1), '12 Corniche Street');
    await type(formField(l10n.fieldCity), 'Doha');
    await type(formField(l10n.fieldCountry), 'Qatar');
    await beat();

    // 8. A declined test card first, then one that succeeds.
    await tap(find.byTooltip('4000 0000 0000 9995'), pause: 1800);
    await tap(find.textContaining('Pay '), pause: 400);
    await waitFor(find.text(l10n.paymentInsufficientFunds));
    await tester.ensureVisible(find.text(l10n.paymentInsufficientFunds));
    await beat(2800);

    await tap(find.byTooltip('4242 4242 4242 4242'), pause: 2000);
    await tap(find.textContaining('Pay '), pause: 200);
    await waitFor(find.text(l10n.orderPlacedTitle));
    await beat(3500);

    // 9. The order, then the history.
    await tap(find.text(l10n.viewMyOrders), pause: 3000);
    await tester.fling(
      find.byType(Scrollable).first,
      const Offset(0, -600),
      800,
    );
    await beat(2000);
    await tap(find.byTooltip(l10n.back).first, pause: 2500);
    await tap(find.byTooltip(l10n.back).first, pause: 2000);

    // 10. The account, with its link to the orders.
    await tap(find.byTooltip(l10n.accountButtonSignedIn('Demo Shopper')));
    await beat(3000);
  });
}
