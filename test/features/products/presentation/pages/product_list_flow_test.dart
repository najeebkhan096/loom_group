import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/features/products/presentation/pages/product_list_page.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/test_dependencies.dart';

/// End-to-end listing flows through the real BLoC, use cases, repository and
/// catalogue file. Only the asset bundle and latency are replaced.
void main() {
  const debounce = Duration(milliseconds: 350);

  Future<void> pumpListing(WidgetTester tester) async {
    await tester.pumpApp(ProductListPage(onProductSelected: (_) {}));
    await tester.pumpAndSettle();
  }

  Future<void> search(WidgetTester tester, String query) async {
    await tester.enterText(find.byType(TextField), query);
    await tester.pump(debounce);
    await tester.pumpAndSettle();
  }

  Future<void> tapChip(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(ChoiceChip, label));
    await tester.pumpAndSettle();
  }

  testWidgets('loads the full catalogue with its categories', (tester) async {
    setUpRealDependencies();
    await pumpListing(tester);

    expect(find.text('All products'), findsOneWidget);
    expect(find.text('20 items'), findsOneWidget);
    for (final category in ['All', 'Apparel', 'Bags', 'Eyewear', 'Footwear']) {
      expect(find.widgetWithText(ChoiceChip, category), findsOneWidget);
    }
  });

  testWidgets('search narrows results, ignoring case', (tester) async {
    setUpRealDependencies();
    await pumpListing(tester);

    await search(tester, 'CHRONO');

    expect(find.text('2 items'), findsOneWidget);
    expect(find.text('Moonphase Chronograph'), findsOneWidget);
    expect(find.text('Steel Chronograph'), findsOneWidget);
  });

  testWidgets('category filtering narrows results', (tester) async {
    setUpRealDependencies();
    await pumpListing(tester);

    await tapChip(tester, 'Eyewear');

    expect(find.text('4 items'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Eyewear'), findsOneWidget);
  });

  testWidgets('search and category combine, and clear filters resets both', (
    tester,
  ) async {
    setUpRealDependencies();
    await pumpListing(tester);

    await search(tester, 'chrono');
    await tapChip(tester, 'Watches');
    expect(find.text('2 items'), findsOneWidget);

    await tapChip(tester, 'Bags');
    expect(find.text('Nothing in Bags matches “chrono”.'), findsOneWidget);

    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();

    expect(find.text('All products'), findsOneWidget);
    expect(find.text('20 items'), findsOneWidget);
    expect(find.text('chrono'), findsNothing);
  });

  testWidgets('clearing the search keeps the selected category', (
    tester,
  ) async {
    setUpRealDependencies();
    await pumpListing(tester);

    await tapChip(tester, 'Watches');
    await search(tester, 'gold');
    expect(find.text('1 item'), findsOneWidget);
    expect(find.text('Gold Bracelet Watch'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();

    expect(find.text('4 items'), findsOneWidget);
  });

  testWidgets('recovers from a failed first load with Try again', (
    tester,
  ) async {
    setUpRealDependencies(simulatedFailures: 1);
    await pumpListing(tester);

    expect(find.text('Couldn’t load products'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('20 items'), findsOneWidget);
  });
}
