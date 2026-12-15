import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/brand_header.dart';
import '../../../../core/widgets/load_more_footer.dart';
import '../../../../core/widgets/state_view.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_page.dart';
import '../bloc/product_list/product_list_bloc.dart';
import '../widgets/product_filter_bar.dart';
import '../widgets/product_grid.dart';
import '../widgets/section_header.dart';

/// Route entry for the product listing. Creates the [ProductListBloc] and
/// starts the first load.
///
/// Navigation is passed in through [onProductSelected], so the screen
/// doesn't know about the router and can be tested on its own. The app
/// places its account button in the header through [headerAction].
class ProductListPage extends StatelessWidget {
  const ProductListPage({
    required this.onProductSelected,
    this.headerAction,
    super.key,
  });

  final ValueChanged<Product> onProductSelected;
  final Widget? headerAction;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProductListBloc>()..add(const LoadProducts()),
      child: ProductListView(
        onProductSelected: onProductSelected,
        headerAction: headerAction,
      ),
    );
  }
}

/// The product listing UI. Reads [ProductListBloc] from the context.
///
/// Its only state is the search text and scroll controllers. Every decision
/// about which products to show belongs to the BLoC.
///
/// Products load page by page: the next page is requested when the user
/// scrolls within [loadMoreThreshold] of the end, and again after a page
/// arrives if it didn't fill the screen.
class ProductListView extends StatefulWidget {
  const ProductListView({
    required this.onProductSelected,
    this.headerAction,
    super.key,
  });

  final ValueChanged<Product> onProductSelected;

  /// Shown at the end of the brand header, such as an account button.
  final Widget? headerAction;

  /// Distance from the end of the list, in pixels, at which the next page
  /// starts loading: about two rows ahead, so scrolling rarely waits.
  static const double loadMoreThreshold = 800;

  @override
  State<ProductListView> createState() => _ProductListViewState();
}

class _ProductListViewState extends State<ProductListView> {
  late final TextEditingController _searchController = TextEditingController(
    text: context.read<ProductListBloc>().state.query,
  );

  final _scrollController = ScrollController();

  ProductListBloc get _bloc => context.read<ProductListBloc>();

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification notification) {
    final state = _bloc.state;
    if (state.hasMore &&
        !state.isLoadingMore &&
        state.loadMoreFailure == null &&
        notification.depth == 0 &&
        notification.metrics.axis == Axis.vertical &&
        notification.metrics.extentAfter < ProductListView.loadMoreThreshold) {
      _bloc.add(const LoadMoreProducts());
    }
    return false;
  }

  /// After a page arrives, asks for the next one if the list still ends
  /// within reach, for example on a tall screen.
  void _loadMoreIfShort() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final position = _scrollController.position;
      if (position.extentAfter < ProductListView.loadMoreThreshold) {
        _bloc.add(const LoadMoreProducts());
      }
    });
  }

  Future<void> _refresh() {
    final completer = Completer<void>();
    _bloc.add(RefreshProducts(completer: completer));
    return completer.future;
  }

  void _selectCategory(String? category) => _bloc.add(
    category == null
        ? const ResetCategory()
        : FilterProductsByCategory(category),
  );

  void _clearFilters() {
    _searchController.clear();
    _bloc
      ..add(const ClearSearch())
      ..add(const ResetCategory());
  }

  void _showRefreshFailure(BuildContext context) {
    final l10n = context.l10n;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.refreshFailed),
          action: SnackBarAction(
            label: l10n.tryAgain,
            onPressed: () => unawaited(_refresh()),
          ),
          // Pull to refresh still works once it times out.
          persist: false,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: MultiBlocListener(
          listeners: [
            BlocListener<ProductListBloc, ProductListState>(
              listenWhen: (previous, current) =>
                  current.refreshFailure != null &&
                  previous.refreshFailure != current.refreshFailure,
              listener: (context, _) => _showRefreshFailure(context),
            ),
            BlocListener<ProductListBloc, ProductListState>(
              listenWhen: (previous, current) =>
                  current.hasMore &&
                  !current.isLoadingMore &&
                  current.status == ProductListStatus.success &&
                  (previous.products != current.products ||
                      previous.status != current.status),
              listener: (context, _) => _loadMoreIfShort(),
            ),
          ],
          child: BlocBuilder<ProductListBloc, ProductListState>(
            builder: _buildList,
          ),
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, ProductListState state) {
    final l10n = context.l10n;
    final gutter = AppSpacing.pageGutter(MediaQuery.sizeOf(context).width);
    return RefreshIndicator(
      onRefresh: _refresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                gutter,
                AppSpacing.sm,
                gutter,
                AppSpacing.xxs,
              ),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Expanded(
                      child: BrandHeader(
                        title: l10n.appTitle,
                        tagline: l10n.appTagline,
                      ),
                    ),
                    ?widget.headerAction,
                  ],
                ),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: ProductFilterBarDelegate(
                ProductFilterBar(
                  searchController: _searchController,
                  categories: state.categories,
                  selectedCategory: state.selectedCategory,
                  onSearchChanged: (query) => _bloc.add(SearchProducts(query)),
                  onSearchCleared: () => _bloc.add(const ClearSearch()),
                  onCategorySelected: _selectCategory,
                  gutter: gutter,
                  isLoading: switch (state.status) {
                    ProductListStatus.initial ||
                    ProductListStatus.loading => true,
                    _ => false,
                  },
                ),
              ),
            ),
            ..._content(context, state, gutter),
          ],
        ),
      ),
    );
  }

  /// The slivers under the filter bar for the current state.
  List<Widget> _content(
    BuildContext context,
    ProductListState state,
    double gutter,
  ) {
    final l10n = context.l10n;
    final gridPadding = EdgeInsets.fromLTRB(
      gutter,
      AppSpacing.xs,
      gutter,
      AppSpacing.xxl + MediaQuery.paddingOf(context).bottom,
    );

    switch (state.status) {
      case ProductListStatus.initial || ProductListStatus.loading:
        return [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(gutter, AppSpacing.sm, gutter, 0),
            sliver: const SliverToBoxAdapter(child: SectionHeaderSkeleton()),
          ),
          SliverPadding(
            padding: gridPadding,
            sliver: const ProductGridSkeleton(),
          ),
        ];

      case ProductListStatus.failure:
        return [
          SliverFillRemaining(
            hasScrollBody: false,
            child: StateView(
              icon: Icons.cloud_off_rounded,
              title: l10n.loadErrorTitle,
              message: state.failure?.message(l10n),
              actionLabel: l10n.tryAgain,
              onAction: () => _bloc.add(const LoadProducts()),
              tone: StateViewTone.error,
            ),
          ),
        ];

      case ProductListStatus.success when state.isCatalogueEmpty:
        return [
          SliverFillRemaining(
            hasScrollBody: false,
            child: StateView(
              icon: Icons.inventory_2_outlined,
              title: l10n.emptyCatalogueTitle,
              message: l10n.emptyCatalogueMessage,
            ),
          ),
        ];

      case ProductListStatus.success:
        return [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(gutter, AppSpacing.sm, gutter, 0),
            sliver: SliverToBoxAdapter(
              child: SectionHeader(
                title: state.selectedCategory ?? l10n.allProducts,
                count: state.displayCount,
              ),
            ),
          ),
          if (state.hasNoMatches)
            SliverFillRemaining(
              hasScrollBody: false,
              child: StateView(
                icon: Icons.search_off_rounded,
                title: l10n.noMatchesTitle,
                message: _noMatchesMessage(l10n, state),
                actionLabel: l10n.clearFilters,
                onAction: _clearFilters,
              ),
            )
          else ...[
            SliverPadding(
              padding: gridPadding.copyWith(bottom: 0),
              sliver: ProductGrid(
                products: state.products,
                onProductTap: widget.onProductSelected,
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.only(bottom: gridPadding.bottom),
              sliver: SliverToBoxAdapter(
                child: LoadMoreFooter(
                  isLoading: state.isLoadingMore,
                  hasMore: state.hasMore,
                  failed: state.loadMoreFailure != null,
                  showEndMarker:
                      state.products.length >
                      ProductPageRequest.defaultPageSize,
                  onLoadMore: () => _bloc.add(const LoadMoreProducts()),
                ),
              ),
            ),
          ],
        ];
    }
  }

  String _noMatchesMessage(AppLocalizations l10n, ProductListState state) {
    final query = state.query.trim();
    final category = state.selectedCategory;
    if (query.isEmpty) return l10n.noMatchesGeneric;
    return category == null
        ? l10n.noMatchesForQuery(query)
        : l10n.noMatchesForQueryInCategory(category, query);
  }
}
