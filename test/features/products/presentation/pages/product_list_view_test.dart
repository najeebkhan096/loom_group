import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/features/products/domain/entities/product.dart';
import 'package:loom_group/features/products/domain/entities/product_filter.dart';
import 'package:loom_group/features/products/presentation/bloc/product_list/product_list_bloc.dart';
import 'package:loom_group/features/products/presentation/pages/product_list_page.dart';
import 'package:loom_group/features/products/presentation/widgets/product_card.dart';
import 'package:loom_group/features/products/presentation/widgets/product_grid.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/product_fixtures.dart';
import '../../../../helpers/pump_app.dart';

class _MockProductListBloc extends MockBloc<ProductListEvent, ProductListState>
    implements ProductListBloc {}

final _watch = buildProduct(
  id: 1,
  title: 'Moonphase Chronograph',
  category: 'Watches',
  price: 289,
);
final _bag = buildProduct(
  id: 2,
  title: 'Leather Hobo Bag',
  category: 'Bags',
  price: 179,
);

ProductListState _loaded({
  ProductFilter filter = ProductFilter.none,
  List<Product>? visible,
  int? nextCursor,
}) => ProductListState(
  status: ProductListStatus.success,
  products: visible ?? [_watch, _bag],
  categories: const ['Bags', 'Watches'],
  filter: filter,
  nextCursor: nextCursor,
);

void main() {
  late _MockProductListBloc bloc;
  late List<Product> selected;

  setUpAll(() => registerFallbackValue(const LoadProducts()));

  setUp(() {
    bloc = _MockProductListBloc();
    selected = [];
  });

  Future<void> pumpView(WidgetTester tester, ProductListState state) {
    when(() => bloc.state).thenReturn(state);
    return tester.pumpApp(
      BlocProvider<ProductListBloc>.value(
        value: bloc,
        child: ProductListView(onProductSelected: selected.add),
      ),
    );
  }

  List<ProductListEvent> addedEvents() =>
      verify(() => bloc.add(captureAny())).captured.cast<ProductListEvent>();

  group('states', () {
    testWidgets('shows the brand, search and skeleton while loading', (
      tester,
    ) async {
      await pumpView(
        tester,
        const ProductListState(status: ProductListStatus.loading),
      );

      expect(find.text('Loons Group'), findsOneWidget);
      expect(find.text('Search products'), findsOneWidget);
      expect(find.byType(ProductGridSkeleton), findsOneWidget);
      expect(find.byType(ProductCard), findsNothing);
    });

    testWidgets('shows a friendly error with a working retry', (tester) async {
      await pumpView(
        tester,
        const ProductListState(
          status: ProductListStatus.failure,
          failure: DataFormatFailure('Unexpected token at 42'),
        ),
      );

      expect(find.text('Couldn’t load products'), findsOneWidget);
      expect(find.textContaining('temporarily unavailable'), findsOneWidget);
      expect(find.textContaining('Unexpected token'), findsNothing);

      await tester.tap(find.text('Try again'));
      expect(addedEvents(), [const LoadProducts()]);
    });

    testWidgets('shows an empty-catalogue message', (tester) async {
      await pumpView(
        tester,
        const ProductListState(status: ProductListStatus.success),
      );

      expect(find.text('No products yet'), findsOneWidget);
      expect(find.byType(ProductCard), findsNothing);
    });

    testWidgets('renders the section heading, count and products', (
      tester,
    ) async {
      await pumpView(tester, _loaded());

      expect(find.text('All products'), findsOneWidget);
      expect(find.text('2 items'), findsOneWidget);
      expect(find.byType(ProductCard), findsNWidgets(2));
      expect(find.text('Moonphase Chronograph'), findsOneWidget);
      expect(find.text(r'$289.00'), findsOneWidget);
    });

    testWidgets('titles the section with the selected category', (
      tester,
    ) async {
      await pumpView(
        tester,
        _loaded(
          filter: const ProductFilter(category: 'Watches'),
          visible: [_watch],
        ),
      );

      expect(find.text('1 item'), findsOneWidget);
      // The active chip, the section heading and the card's category label.
      expect(find.text('Watches'), findsNWidgets(3));
    });
  });

  group('interaction', () {
    testWidgets('typing dispatches SearchProducts', (tester) async {
      await pumpView(tester, _loaded());

      await tester.enterText(find.byType(TextField), 'chrono');

      expect(addedEvents(), [const SearchProducts('chrono')]);
    });

    testWidgets('the clear button dispatches ClearSearch', (tester) async {
      await pumpView(tester, _loaded());
      await tester.enterText(find.byType(TextField), 'chrono');
      await tester.pump();

      await tester.tap(find.byTooltip('Clear search'));

      expect(addedEvents(), [
        const SearchProducts('chrono'),
        const ClearSearch(),
      ]);
    });

    testWidgets('selecting a category dispatches the filter', (tester) async {
      await pumpView(tester, _loaded());

      await tester.tap(find.widgetWithText(ChoiceChip, 'Bags'));

      expect(addedEvents(), [const FilterProductsByCategory('Bags')]);
    });

    testWidgets('tapping the active category resets it', (tester) async {
      await pumpView(
        tester,
        _loaded(
          filter: const ProductFilter(category: 'Bags'),
          visible: [_bag],
        ),
      );

      await tester.tap(find.widgetWithText(ChoiceChip, 'Bags'));

      expect(addedEvents(), [const ResetCategory()]);
    });

    testWidgets('tapping a card reports the product', (tester) async {
      await pumpView(tester, _loaded());

      await tester.tap(find.text('Leather Hobo Bag'));

      expect(selected, [_bag]);
    });

    testWidgets('pull-to-refresh dispatches RefreshProducts and settles', (
      tester,
    ) async {
      when(() => bloc.add(any())).thenAnswer((invocation) {
        final event = invocation.positionalArguments.first;
        if (event is RefreshProducts) event.completer?.complete();
      });
      await pumpView(tester, _loaded());

      await tester.fling(
        find.text('Moonphase Chronograph'),
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();

      expect(addedEvents().single, isA<RefreshProducts>());
      expect(find.byType(RefreshProgressIndicator), findsNothing);
    });
  });

  group('no matches', () {
    final noMatches = _loaded(
      filter: const ProductFilter(query: 'velvet', category: 'Bags'),
      visible: const [],
    );

    testWidgets('explains which search and category found nothing', (
      tester,
    ) async {
      await pumpView(tester, noMatches);

      expect(find.text('No matches'), findsOneWidget);
      expect(find.text('Nothing in Bags matches “velvet”.'), findsOneWidget);
      expect(find.text('0 items'), findsNothing);
      expect(find.text('No items'), findsOneWidget);
    });

    testWidgets('clear filters resets search text and category', (
      tester,
    ) async {
      when(() => bloc.state).thenReturn(noMatches);
      await tester.pumpApp(
        BlocProvider<ProductListBloc>.value(
          value: bloc,
          child: ProductListView(onProductSelected: selected.add),
        ),
      );
      expect(find.text('velvet'), findsOneWidget, reason: 'text restored');

      await tester.tap(find.text('Clear filters'));
      await tester.pump();

      expect(addedEvents(), [const ClearSearch(), const ResetCategory()]);
      expect(find.text('velvet'), findsNothing);
    });
  });

  testWidgets('a failed refresh shows a snackbar with retry', (tester) async {
    final states = StreamController<ProductListState>();
    addTearDown(states.close);
    whenListen(bloc, states.stream, initialState: _loaded());
    await tester.pumpApp(
      BlocProvider<ProductListBloc>.value(
        value: bloc,
        child: ProductListView(onProductSelected: selected.add),
      ),
    );

    states.add(
      _loaded().copyWith(refreshFailure: () => const DataLoadFailure()),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Couldn’t refresh. Showing the last loaded products.'),
      findsOneWidget,
    );
    expect(find.widgetWithText(SnackBarAction, 'Try again'), findsOneWidget);
    expect(find.byType(ProductCard), findsNWidgets(2));
  });

  group('paging', () {
    testWidgets('a page that does not fill the screen asks for the next', (
      tester,
    ) async {
      whenListen(
        bloc,
        Stream.value(_loaded(nextCursor: 2)),
        initialState: const ProductListState(status: ProductListStatus.loading),
      );
      await tester.pumpApp(
        BlocProvider<ProductListBloc>.value(
          value: bloc,
          child: ProductListView(onProductSelected: selected.add),
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(addedEvents(), contains(const LoadMoreProducts()));
    });

    testWidgets('shows a spinner while the next page loads', (tester) async {
      await pumpView(
        tester,
        _loaded(nextCursor: 2).copyWith(isLoadingMore: true),
      );

      expect(find.bySemanticsLabel('Loading more products'), findsOneWidget);
    });

    testWidgets('a failed page offers a retry', (tester) async {
      await pumpView(
        tester,
        _loaded(
          nextCursor: 2,
        ).copyWith(loadMoreFailure: () => const DataLoadFailure()),
      );
      await tester.ensureVisible(find.text('Try again'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Try again'));

      expect(addedEvents(), contains(const LoadMoreProducts()));
    });
  });
}
