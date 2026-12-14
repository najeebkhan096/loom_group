import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/features/products/presentation/bloc/product_detail/product_detail_cubit.dart';
import 'package:loom_group/features/products/presentation/pages/product_detail_page.dart';
import 'package:loom_group/features/products/presentation/widgets/product_card.dart';
import 'package:loom_group/features/products/presentation/widgets/product_detail_info.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/product_fixtures.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/test_dependencies.dart';

class _MockProductDetailCubit extends MockCubit<ProductDetailState>
    implements ProductDetailCubit {}

final _watch = buildProduct(
  id: 1,
  title: 'Moonphase Chronograph',
  description: 'A sapphire-crystal chronograph with a moonphase dial.',
  category: 'Watches',
  price: 289,
  rating: 4.8,
  reviewCount: 312,
);

void main() {
  late _MockProductDetailCubit cubit;
  late int backTaps;

  setUp(() {
    cubit = _MockProductDetailCubit();
    backTaps = 0;
    when(() => cubit.retry()).thenAnswer((_) async {});
  });

  Future<void> pumpView(WidgetTester tester, ProductDetailState state) {
    when(() => cubit.state).thenReturn(state);
    return tester.pumpApp(
      BlocProvider<ProductDetailCubit>.value(
        value: cubit,
        child: ProductDetailView(onBack: () => backTaps++),
      ),
    );
  }

  group('loaded', () {
    testWidgets('shows category, title, rating, price and description', (
      tester,
    ) async {
      await pumpView(tester, ProductDetailLoaded(_watch));

      expect(find.text('Watches'), findsOneWidget);
      expect(find.text('Moonphase Chronograph'), findsOneWidget);
      expect(find.text('4.8 · 312 reviews'), findsOneWidget);
      expect(find.text(r'$289.00'), findsOneWidget);
      expect(find.text(testL10n.descriptionHeading), findsOneWidget);
      expect(
        find.text('A sapphire-crystal chronograph with a moonphase dial.'),
        findsOneWidget,
      );
    });

    testWidgets('marks title and description heading as headers', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpView(tester, ProductDetailLoaded(_watch));

      expect(
        tester.getSemantics(find.text('Moonphase Chronograph')),
        isSemantics(label: 'Moonphase Chronograph', isHeader: true),
      );
      expect(
        tester.getSemantics(find.text(testL10n.descriptionHeading)),
        isSemantics(label: testL10n.descriptionHeading, isHeader: true),
      );
      semantics.dispose();
    });

    testWidgets('uses the same Hero tag as the listing card', (tester) async {
      await pumpView(tester, ProductDetailLoaded(_watch));

      final hero = tester.widget<Hero>(find.byType(Hero));
      expect(hero.tag, productImageHeroTag(1));
    });

    testWidgets('falls back when description and reviews are missing', (
      tester,
    ) async {
      final bare = buildProduct(description: '', rating: 0, reviewCount: 0);
      await pumpView(tester, ProductDetailLoaded(bare));

      expect(find.text(testL10n.noDescription), findsOneWidget);
      expect(find.text(testL10n.noReviews), findsOneWidget);
    });

    testWidgets('hides the category pill when there is no category', (
      tester,
    ) async {
      await pumpView(tester, ProductDetailLoaded(buildProduct(category: '')));

      expect(find.text('Bags'), findsNothing);
      expect(find.text('Leather Weekender Bag'), findsOneWidget);
    });

    testWidgets('back button calls onBack', (tester) async {
      await pumpView(tester, ProductDetailLoaded(_watch));

      await tester.tap(find.byTooltip(testL10n.back));
      expect(backTaps, 1);
    });

    testWidgets('has no overflow on a small phone at large text', (
      tester,
    ) async {
      tester.setScreenSize(const Size(320, 568));
      when(() => cubit.state).thenReturn(ProductDetailLoaded(_watch));
      await tester.pumpApp(
        BlocProvider<ProductDetailCubit>.value(
          value: cubit,
          child: ProductDetailView(onBack: () {}),
        ),
        textScale: 2,
      );

      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('loading shows the skeleton and a working back button', (
    tester,
  ) async {
    await pumpView(tester, const ProductDetailLoading());

    expect(find.byType(ProductDetailInfoSkeleton), findsOneWidget);
    expect(find.byType(ProductDetailInfo), findsNothing);
    expect(find.bySemanticsLabel(testL10n.loadingProduct), findsOneWidget);

    await tester.tap(find.byTooltip(testL10n.back));
    expect(backTaps, 1);
  });

  testWidgets('not found offers a way back to the products', (tester) async {
    await pumpView(tester, const ProductDetailNotFound(99));

    expect(find.text(testL10n.productNotFoundTitle), findsOneWidget);
    expect(find.text(testL10n.productNotFoundMessage), findsOneWidget);

    await tester.tap(find.text(testL10n.backToProducts));
    expect(backTaps, 1);
  });

  testWidgets('failure explains the error and retries', (tester) async {
    await pumpView(tester, const ProductDetailFailure(DataLoadFailure()));

    expect(find.text(testL10n.loadErrorTitle), findsOneWidget);
    expect(find.text(testL10n.errorDataLoad), findsOneWidget);

    await tester.tap(find.text(testL10n.tryAgain));
    verify(() => cubit.retry()).called(1);

    await tester.tap(find.byTooltip(testL10n.back));
    expect(backTaps, 1);
  });

  group('ProductDetailPage', () {
    testWidgets('treats a missing id as not found without loading', (
      tester,
    ) async {
      await tester.pumpApp(
        ProductDetailPage(productId: null, onBack: () => backTaps++),
      );

      expect(find.text(testL10n.productNotFoundTitle), findsOneWidget);
      await tester.tap(find.text(testL10n.backToProducts));
      expect(backTaps, 1);
    });

    testWidgets('loads a product from the real catalogue', (tester) async {
      setUpRealDependencies();
      await tester.pumpApp(ProductDetailPage(productId: 1, onBack: () {}));
      await tester.pumpAndSettle();

      expect(find.text('Moonphase Chronograph'), findsOneWidget);
      expect(find.text('4.8 · 312 reviews'), findsOneWidget);
    });

    testWidgets('shows not found for an id missing from the catalogue', (
      tester,
    ) async {
      setUpRealDependencies();
      await tester.pumpApp(ProductDetailPage(productId: 999, onBack: () {}));
      await tester.pumpAndSettle();

      expect(find.text(testL10n.productNotFoundTitle), findsOneWidget);
    });

    testWidgets('shows the listing preview on the first frame', (tester) async {
      setUpRealDependencies();
      await tester.pumpApp(
        ProductDetailPage(productId: 1, preview: _watch, onBack: () {}),
      );

      expect(find.byType(ProductDetailInfoSkeleton), findsNothing);
      expect(find.text('Moonphase Chronograph'), findsOneWidget);
      await tester.pumpAndSettle();
    });
  });
}
