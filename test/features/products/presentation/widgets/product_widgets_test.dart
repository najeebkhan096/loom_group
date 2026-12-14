import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/widgets/skeleton_box.dart';
import 'package:loom_group/features/products/domain/entities/product.dart';
import 'package:loom_group/features/products/presentation/widgets/category_filter.dart';
import 'package:loom_group/features/products/presentation/widgets/product_card.dart';
import 'package:loom_group/features/products/presentation/widgets/product_grid.dart';
import 'package:loom_group/features/products/presentation/widgets/product_image.dart';
import 'package:loom_group/features/products/presentation/widgets/rating_view.dart';
import 'package:loom_group/features/products/presentation/widgets/section_header.dart';

import '../../../../helpers/product_fixtures.dart';
import '../../../../helpers/pump_app.dart';

Widget _sizedCard(Product product, {VoidCallback? onTap}) => Center(
  child: SizedBox(
    width: 180,
    height: 320,
    child: ProductCard(product: product, onTap: onTap ?? () {}),
  ),
);

void main() {
  group('starFills', () {
    test('rounds to the nearest half star', () {
      expect(starFills(4.8), List.filled(5, StarFill.full));
      expect(starFills(4.5), [...List.filled(4, StarFill.full), StarFill.half]);
      expect(starFills(4.2), [
        ...List.filled(4, StarFill.full),
        StarFill.empty,
      ]);
      expect(starFills(0), List.filled(5, StarFill.empty));
    });

    test('clamps out-of-range values', () {
      expect(starFills(9), List.filled(5, StarFill.full));
      expect(starFills(-1), List.filled(5, StarFill.empty));
    });
  });

  group('RatingView', () {
    testWidgets('compact shows the score', (tester) async {
      await tester.pumpApp(
        const RatingView.compact(rating: 4.75, reviewCount: 12),
      );
      expect(find.text('4.8'), findsOneWidget);
    });

    testWidgets('full shows score and review count', (tester) async {
      await tester.pumpApp(
        const RatingView.full(rating: 4.8, reviewCount: 312),
      );
      expect(find.text('4.8 · 312 reviews'), findsOneWidget);
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(5));
    });

    testWidgets('never shows a score without reviews', (tester) async {
      await tester.pumpApp(
        const Column(
          children: [
            RatingView.compact(rating: 4, reviewCount: 0),
            RatingView.full(rating: 4, reviewCount: 0),
          ],
        ),
      );

      expect(find.text('New'), findsOneWidget);
      expect(find.text('No reviews yet'), findsOneWidget);
      expect(find.text('4.0'), findsNothing);
    });

    testWidgets('announces the rating to screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(
        const RatingView.full(rating: 4.8, reviewCount: 312),
      );

      expect(
        find.bySemanticsLabel('Rated 4.8 out of 5, 312 reviews'),
        findsOneWidget,
      );
      handle.dispose();
    });
  });

  group('ProductCard', () {
    final product = buildProduct(
      title: 'Moonphase Chronograph',
      category: 'Watches',
      price: 289,
      rating: 4.8,
      reviewCount: 312,
    );

    testWidgets('shows category, title, price and rating', (tester) async {
      await tester.pumpApp(_sizedCard(product));

      expect(find.text('Watches'), findsOneWidget);
      expect(find.text('Moonphase Chronograph'), findsOneWidget);
      expect(find.text(r'$289.00'), findsOneWidget);
      expect(find.text('4.8'), findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var taps = 0;
      await tester.pumpApp(_sizedCard(product, onTap: () => taps++));

      await tester.tap(find.byType(ProductCard));
      expect(taps, 1);
    });

    testWidgets('marks products without reviews as new', (tester) async {
      await tester.pumpApp(_sizedCard(buildProduct(reviewCount: 0)));
      expect(find.text('New'), findsOneWidget);
    });

    testWidgets('exposes one concise label to screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(_sizedCard(product));

      expect(
        find.bySemanticsLabel(r'Moonphase Chronograph, Watches, $289.00'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('uses a Hero tag shared with the details screen', (
      tester,
    ) async {
      await tester.pumpApp(_sizedCard(product));

      final hero = tester.widget<Hero>(find.byType(Hero));
      expect(hero.tag, productImageHeroTag(product.id));
    });
  });

  group('ProductImage', () {
    testWidgets('shows a placeholder when there is no image URL', (
      tester,
    ) async {
      await tester.pumpApp(
        const SizedBox.square(
          dimension: 200,
          child: ProductImage(imageUrl: ''),
        ),
      );

      expect(find.byIcon(Icons.image_outlined), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('falls back gracefully when the image fails to load', (
      tester,
    ) async {
      // flutter_test answers every HTTP request with an error status.
      await tester.pumpApp(
        const SizedBox.square(
          dimension: 200,
          child: ProductImage(imageUrl: 'https://example.com/missing.webp'),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();

      expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
    });
  });

  group('ProductGrid', () {
    final products = [
      for (var i = 1; i <= 6; i++)
        buildProduct(
          id: i,
          title: 'An unusually long product title number $i that wraps',
          reviewCount: i.isEven ? 0 : 10,
        ),
    ];

    Future<int> columnsAt(WidgetTester tester, double width) async {
      tester.setScreenSize(Size(width, 900));
      await tester.pumpSlivers([
        ProductGrid(products: products, onProductTap: (_) {}),
      ]);
      final firstRowTop = tester.getTopLeft(find.byType(ProductCard).first).dy;
      return find
          .byType(ProductCard)
          .evaluate()
          .where(
            (e) => tester.getTopLeft(find.byWidget(e.widget)).dy == firstRowTop,
          )
          .length;
    }

    testWidgets('uses 2 columns on phones', (tester) async {
      expect(await columnsAt(tester, 390), 2);
    });

    testWidgets('uses 3 columns on large screens', (tester) async {
      expect(await columnsAt(tester, 700), 3);
    });

    testWidgets('uses 4 columns on tablets', (tester) async {
      expect(await columnsAt(tester, 1000), 4);
    });

    testWidgets('passes the tapped product', (tester) async {
      Product? tapped;
      await tester.pumpSlivers([
        ProductGrid(products: products, onProductTap: (p) => tapped = p),
      ]);

      await tester.tap(find.byType(ProductCard).at(1));
      expect(tapped, products[1]);
    });

    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('cards do not overflow at text scale $scale', (tester) async {
        tester.setScreenSize(const Size(320, 900));
        await tester.pumpSlivers([
          ProductGrid(products: products, onProductTap: (_) {}),
        ], textScale: scale);

        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('skeleton renders placeholder tiles', (tester) async {
      await tester.pumpSlivers([const ProductGridSkeleton(itemCount: 4)]);
      expect(tester.takeException(), isNull);
      expect(find.byType(ProductCard), findsNothing);
    });
  });

  group('CategoryFilter', () {
    const categories = ['Bags', 'Watches'];

    Future<List<String?>> pumpFilter(
      WidgetTester tester, {
      String? selected,
    }) async {
      final selections = <String?>[];
      await tester.pumpApp(
        CategoryFilter(
          categories: categories,
          selectedCategory: selected,
          onCategorySelected: selections.add,
        ),
      );
      return selections;
    }

    bool isSelected(WidgetTester tester, String label) => tester
        .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label))
        .selected;

    testWidgets('shows All first, then each category', (tester) async {
      await pumpFilter(tester);

      final labels = tester
          .widgetList<ChoiceChip>(find.byType(ChoiceChip))
          .map((chip) => (chip.label as Text).data)
          .toList();
      expect(labels, ['All', 'Bags', 'Watches']);
    });

    testWidgets('highlights the active category', (tester) async {
      await pumpFilter(tester, selected: 'Bags');

      expect(isSelected(tester, 'Bags'), isTrue);
      expect(isSelected(tester, 'All'), isFalse);
    });

    testWidgets('highlights All when no category is selected', (tester) async {
      await pumpFilter(tester);
      expect(isSelected(tester, 'All'), isTrue);
    });

    testWidgets('reports the tapped category', (tester) async {
      final selections = await pumpFilter(tester);

      await tester.tap(find.text('Watches'));
      expect(selections, ['Watches']);
    });

    testWidgets('tapping the active category or All selects all', (
      tester,
    ) async {
      final selections = await pumpFilter(tester, selected: 'Bags');

      await tester.tap(find.text('Bags'));
      await tester.tap(find.text('All'));
      expect(selections, [null, null]);
    });
  });

  group('CategoryFilter without categories', () {
    Future<void> pumpEmpty(WidgetTester tester, {required bool isLoading}) =>
        tester.pumpApp(
          CategoryFilter(
            categories: const [],
            selectedCategory: null,
            onCategorySelected: (_) {},
            isLoading: isLoading,
          ),
        );

    testWidgets('shows placeholder pills while loading', (tester) async {
      await pumpEmpty(tester, isLoading: true);

      expect(find.byType(ChoiceChip), findsNothing);
      expect(find.byType(SkeletonBox), findsWidgets);
    });

    testWidgets('shows nothing when not loading', (tester) async {
      await pumpEmpty(tester, isLoading: false);

      expect(find.byType(ChoiceChip), findsNothing);
      expect(find.byType(SkeletonBox), findsNothing);
      expect(
        tester.getSize(find.byType(CategoryFilter)).height,
        CategoryFilter.height,
      );
    });
  });

  group('SectionHeader', () {
    testWidgets('shows the title and a pluralised count', (tester) async {
      await tester.pumpApp(const SectionHeader(title: 'Watches', count: 4));

      expect(find.text('Watches'), findsOneWidget);
      expect(find.text('4 items'), findsOneWidget);
    });

    testWidgets('its skeleton has the same height, so nothing shifts', (
      tester,
    ) async {
      await tester.pumpApp(
        const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeader(title: 'All products', count: 20),
            SectionHeaderSkeleton(),
          ],
        ),
      );

      expect(
        tester.getSize(find.byType(SectionHeaderSkeleton)).height,
        moreOrLessEquals(
          tester.getSize(find.byType(SectionHeader)).height,
          epsilon: 1,
        ),
      );
    });
  });
}
