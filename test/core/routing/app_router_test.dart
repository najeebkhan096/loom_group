import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:loom_group/app.dart';
import 'package:loom_group/core/routing/app_router.dart';
import 'package:loom_group/core/routing/app_routes.dart';
import 'package:loom_group/features/products/presentation/pages/product_detail_page.dart';
import 'package:loom_group/features/products/presentation/pages/product_list_page.dart';
import 'package:loom_group/features/products/presentation/widgets/product_card.dart';
import 'package:loom_group/features/products/presentation/widgets/product_detail_info.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/test_dependencies.dart';

/// Navigation through the real router, screens and catalogue.
void main() {
  group('AppRoutes', () {
    test('builds the details location for an id', () {
      expect(AppRoutes.product(7), '/products/7');
    });

    test('builds order locations, escaping the id', () {
      expect(AppRoutes.order('abc123'), '/orders/abc123');
      expect(AppRoutes.order('a/b'), '/orders/a%2Fb');
    });

    test('parses plain positive ids', () {
      expect(AppRoutes.parseProductId('7'), 7);
      expect(AppRoutes.parseProductId('20'), 20);
    });

    test('rejects anything that is not a plain positive id', () {
      for (final raw in [
        null,
        '',
        'abc',
        '0',
        '-3',
        '07',
        '+7',
        ' 7',
        '7 ',
        '0x7',
        '7.0',
        '1e3',
        '99999999999999999',
      ]) {
        expect(AppRoutes.parseProductId(raw), isNull, reason: '"$raw"');
      }
    });
  });

  group('router', () {
    const debounce = Duration(milliseconds: 350);

    Future<GoRouter> pumpRouter(
      WidgetTester tester, {
      String location = AppRoutes.products,
    }) async {
      setUpRealDependencies();
      final router = createAppRouter(initialLocation: location);
      addTearDown(router.dispose);
      await tester.pumpWidget(LoomApp(router: router));
      await tester.pumpAndSettle();
      return router;
    }

    Future<void> tapBack(WidgetTester tester) async {
      await tester.tap(find.byTooltip(testL10n.back));
      await tester.pumpAndSettle();
    }

    bool chipSelected(WidgetTester tester, String label) => tester
        .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label))
        .selected;

    testWidgets('tapping a card opens its details', (tester) async {
      final router = await pumpRouter(tester);

      await tester.tap(find.text('Moonphase Chronograph'));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, '/products/1');
      expect(find.byType(ProductDetailInfo), findsOneWidget);
      expect(find.text('4.8 · 312 reviews'), findsOneWidget);
    });

    testWidgets('going back keeps the search and category', (tester) async {
      await pumpRouter(tester);

      await tester.enterText(find.byType(TextField), 'chrono');
      await tester.pump(debounce);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Watches'));
      await tester.pumpAndSettle();
      expect(find.text('2 items'), findsOneWidget);

      await tester.tap(find.text('Steel Chronograph'));
      await tester.pumpAndSettle();
      expect(find.byType(ProductListPage), findsNothing);

      await tapBack(tester);

      expect(find.byType(ProductListPage), findsOneWidget);
      expect(find.text('2 items'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'chrono'), findsOneWidget);
      expect(chipSelected(tester, 'Watches'), isTrue);
    });

    testWidgets('the system back gesture also returns to the listing', (
      tester,
    ) async {
      await pumpRouter(tester);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Eyewear'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ProductCard).first);
      await tester.pumpAndSettle();
      expect(find.byType(ProductDetailPage), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(ProductDetailPage), findsNothing);
      expect(find.text('4 items'), findsOneWidget);
      expect(chipSelected(tester, 'Eyewear'), isTrue);
    });

    testWidgets('a deep link opens details with the listing beneath it', (
      tester,
    ) async {
      final router = await pumpRouter(tester, location: '/products/3');

      expect(find.byType(ProductDetailInfo), findsOneWidget);

      await tapBack(tester);

      expect(router.state.uri.path, AppRoutes.products);
      expect(find.text('20 items'), findsOneWidget);
    });

    for (final location in ['/products/abc', '/products/0', '/products/999']) {
      testWidgets('$location shows product not found', (tester) async {
        final router = await pumpRouter(tester, location: location);

        expect(find.text(testL10n.productNotFoundTitle), findsOneWidget);

        await tester.tap(find.text(testL10n.backToProducts));
        await tester.pumpAndSettle();

        expect(router.state.uri.path, AppRoutes.products);
        expect(find.text('20 items'), findsOneWidget);
      });
    }

    testWidgets('the header account button opens the account screen', (
      tester,
    ) async {
      final router = await pumpRouter(tester);

      await tester.tap(find.byTooltip(testL10n.accountButtonSignedOut));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoutes.account);
      expect(find.text(testL10n.accountSignInHeading), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoutes.products);
      expect(find.text('20 items'), findsOneWidget);
    });

    testWidgets('an unknown location shows page not found', (tester) async {
      final router = await pumpRouter(tester, location: '/wishlist');

      expect(find.text(testL10n.pageNotFoundTitle), findsOneWidget);

      await tester.tap(find.text(testL10n.backToProducts));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoutes.products);
      expect(find.text('20 items'), findsOneWidget);
    });
  });
}
