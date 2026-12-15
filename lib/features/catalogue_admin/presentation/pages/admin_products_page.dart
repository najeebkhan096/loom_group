import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/backend_capabilities.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_search_bar.dart';
import '../../../../core/widgets/load_more_footer.dart';
import '../../../../core/widgets/state_view.dart';
import '../../../products/domain/entities/product.dart';
import '../../../products/presentation/bloc/product_list/product_list_bloc.dart';
import '../../../products/presentation/widgets/category_pill.dart';
import '../../../products/presentation/widgets/price_text.dart';
import '../../../products/presentation/widgets/rating_view.dart';
import '../bloc/delete_product/delete_product_cubit.dart';
import '../bloc/import_catalogue/import_catalogue_cubit.dart';
import '../widgets/admin_layout.dart';

/// Route entry for the admin product list.
///
/// It reuses the shopper app's [ProductListBloc]: searching, filtering and
/// paging the catalogue follow the same rules for admins and shoppers, so
/// they are implemented, and tested, once. Admins load further pages with a
/// button under the table.
class AdminProductsPage extends StatelessWidget {
  const AdminProductsPage({
    required this.capabilities,
    required this.onAddProduct,
    required this.onEditProduct,
    super.key,
  });

  final BackendCapabilities capabilities;
  final VoidCallback onAddProduct;
  final ValueChanged<Product> onEditProduct;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<ProductListBloc>()..add(const LoadProducts()),
        ),
        BlocProvider(create: (_) => sl<DeleteProductCubit>()),
        BlocProvider(create: (_) => sl<ImportCatalogueCubit>()),
      ],
      child: AdminProductsView(
        capabilities: capabilities,
        onAddProduct: onAddProduct,
        onEditProduct: onEditProduct,
      ),
    );
  }
}

/// The product list UI. Reads [ProductListBloc], [DeleteProductCubit] and
/// [ImportCatalogueCubit] from the context.
class AdminProductsView extends StatefulWidget {
  const AdminProductsView({
    required this.capabilities,
    required this.onAddProduct,
    required this.onEditProduct,
    super.key,
  });

  /// From this content width the list is a table.
  static const double tableBreakpoint = 760;

  final BackendCapabilities capabilities;
  final VoidCallback onAddProduct;
  final ValueChanged<Product> onEditProduct;

  @override
  State<AdminProductsView> createState() => _AdminProductsViewState();
}

class _AdminProductsViewState extends State<AdminProductsView> {
  late final TextEditingController _search = TextEditingController(
    text: context.read<ProductListBloc>().state.query,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _search.clear();
    context.read<ProductListBloc>()
      ..add(const ClearSearch())
      ..add(const ResetCategory());
  }

  Future<void> _confirmDelete(Product product) async {
    final l10n = context.l10n;
    final cubit = context.read<DeleteProductCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteProductTitle(product.title)),
        content: Text(l10n.deleteProductMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.deleteAction),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await cubit.delete(product);
  }

  void _onDeleteState(BuildContext context, DeleteProductState state) {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    switch (state) {
      case DeleteProductSucceeded(:final product):
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.productDeleted(product.title))),
        );
        context.read<ProductListBloc>().add(const RefreshProducts());
      case DeleteProductFailed(:final failure):
        messenger.showSnackBar(SnackBar(content: Text(failure.message(l10n))));
      case DeleteProductIdle() || DeleteProductInProgress():
        break;
    }
  }

  void _onImportState(BuildContext context, ImportCatalogueState state) {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    switch (state) {
      case ImportCatalogueSucceeded(:final count):
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.catalogueImported(count))),
        );
        context.read<ProductListBloc>().add(const RefreshProducts());
      case ImportCatalogueFailed(:final failure):
        messenger.showSnackBar(SnackBar(content: Text(failure.message(l10n))));
      case ImportCatalogueIdle() || ImportCatalogueInProgress():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return MultiBlocListener(
      listeners: [
        BlocListener<DeleteProductCubit, DeleteProductState>(
          listener: _onDeleteState,
        ),
        BlocListener<ImportCatalogueCubit, ImportCatalogueState>(
          listener: _onImportState,
        ),
      ],
      child: BlocBuilder<ProductListBloc, ProductListState>(
        builder: (context, state) => AdminPageBody(
          children: [
            AdminPageHeader(
              title: l10n.navProducts,
              subtitle: l10n.productsSubtitle,
              actions: [
                FilledButton.icon(
                  onPressed: widget.onAddProduct,
                  icon: const Icon(Icons.add_rounded, size: 20),
                  label: Text(l10n.addProduct),
                ),
              ],
            ),
            _Toolbar(
              searchController: _search,
              state: state,
              onClearSearch: () =>
                  context.read<ProductListBloc>().add(const ClearSearch()),
            ),
            const SizedBox(height: AppSpacing.md),
            _content(context, state),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, ProductListState state) {
    final l10n = context.l10n;
    switch (state.status) {
      case ProductListStatus.initial || ProductListStatus.loading:
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.xxxl),
          child: Center(
            child: CircularProgressIndicator(
              semanticsLabel: l10n.loadingProducts,
            ),
          ),
        );
      case ProductListStatus.failure:
        return StateView(
          icon: Icons.cloud_off_rounded,
          title: l10n.loadErrorTitle,
          message: (state.failure ?? const UnexpectedFailure()).message(l10n),
          actionLabel: l10n.tryAgain,
          onAction: () =>
              context.read<ProductListBloc>().add(const LoadProducts()),
          tone: StateViewTone.error,
        );
      case ProductListStatus.success
          when state.isCatalogueEmpty && widget.capabilities.supportsWrites:
        // A new store: offer the sample products as a starting point.
        return BlocBuilder<ImportCatalogueCubit, ImportCatalogueState>(
          builder: (context, importState) => StateView(
            icon: Icons.inventory_2_outlined,
            title: l10n.emptyCatalogueTitle,
            message: l10n.importStarterCatalogueMessage,
            actionLabel: l10n.importStarterCatalogue,
            onAction:
                importState is ImportCatalogueInProgress ||
                    importState is ImportCatalogueSucceeded
                ? null
                : () => context.read<ImportCatalogueCubit>().import(),
          ),
        );
      case ProductListStatus.success when state.isCatalogueEmpty:
        return StateView(
          icon: Icons.inventory_2_outlined,
          title: l10n.emptyCatalogueTitle,
          actionLabel: l10n.addProduct,
          onAction: widget.onAddProduct,
        );
      case ProductListStatus.success when state.hasNoMatches:
        return StateView(
          icon: Icons.search_off_rounded,
          title: l10n.noMatchesTitle,
          message: l10n.noMatchesGeneric,
          actionLabel: l10n.clearFilters,
          onAction: _clearFilters,
        );
      case ProductListStatus.success:
        return BlocBuilder<DeleteProductCubit, DeleteProductState>(
          builder: (context, deleteState) {
            final actions = _RowActions(
              canDelete:
                  widget.capabilities.supportsWrites &&
                  deleteState is! DeleteProductInProgress,
              writesSupported: widget.capabilities.supportsWrites,
              onEdit: widget.onEditProduct,
              onDelete: _confirmDelete,
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) =>
                      constraints.maxWidth >= AdminProductsView.tableBreakpoint
                      ? _ProductTable(
                          products: state.products,
                          actions: actions,
                        )
                      : _ProductList(
                          products: state.products,
                          actions: actions,
                        ),
                ),
                LoadMoreFooter(
                  isLoading: state.isLoadingMore,
                  hasMore: state.hasMore,
                  failed: state.loadMoreFailure != null,
                  showEndMarker: false,
                  onLoadMore: () => context.read<ProductListBloc>().add(
                    const LoadMoreProducts(),
                  ),
                ),
              ],
            );
          },
        );
    }
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.searchController,
    required this.state,
    required this.onClearSearch,
  });

  final TextEditingController searchController;
  final ProductListState state;
  final VoidCallback onClearSearch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<ProductListBloc>();

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: AppSearchBar(
            controller: searchController,
            hintText: l10n.searchHint,
            clearTooltip: l10n.clearSearch,
            onChanged: (query) => bloc.add(SearchProducts(query)),
            onCleared: onClearSearch,
          ),
        ),
        _CategoryDropdown(
          categories: state.categories,
          selected: state.selectedCategory,
          onChanged: (category) => bloc.add(FilterProductsByCategory(category)),
        ),
        if (state.status == ProductListStatus.success)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Text(switch ((state.hasMore, state.totalCount)) {
              (true, final int total) => l10n.shownOfTotal(
                state.products.length,
                total,
              ),
              _ => l10n.productCount(
                state.displayCount ?? state.products.length,
              ),
            }, style: Theme.of(context).textTheme.bodySmall),
          ),
      ],
    );
  }
}

class _CategoryDropdown extends StatelessWidget {
  const _CategoryDropdown({
    required this.categories,
    required this.selected,
    required this.onChanged,
  });

  final List<String> categories;
  final String? selected;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      height: AppSizes.searchBarHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String?>(
          value: categories.contains(selected) ? selected : null,
          borderRadius: AppRadius.mdAll,
          style: Theme.of(context).textTheme.bodyMedium,
          icon: const Icon(Icons.expand_more_rounded),
          onChanged: onChanged,
          items: [
            DropdownMenuItem(child: Text(l10n.allCategories)),
            for (final category in categories)
              DropdownMenuItem(value: category, child: Text(category)),
          ],
        ),
      ),
    );
  }
}

/// Edit and delete, shared by the table and the narrow list.
class _RowActions {
  const _RowActions({
    required this.canDelete,
    required this.writesSupported,
    required this.onEdit,
    required this.onDelete,
  });

  final bool canDelete;
  final bool writesSupported;
  final ValueChanged<Product> onEdit;
  final Future<void> Function(Product) onDelete;
}

class _ProductTable extends StatelessWidget {
  const _ProductTable({required this.products, required this.actions});

  final List<Product> products;
  final _RowActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final headingStyle = textTheme.labelMedium?.copyWith(
      color: AppColors.inkSecondary,
    );

    return AdminCard(
      padding: EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: DataTable(
              showCheckboxColumn: false,
              headingTextStyle: headingStyle,
              dataRowMinHeight: 64,
              dataRowMaxHeight: 72,
              horizontalMargin: AppSpacing.lg,
              columnSpacing: AppSpacing.xl,
              dividerThickness: 1,
              columns: [
                DataColumn(label: Text(l10n.columnProduct)),
                DataColumn(label: Text(l10n.columnCategory)),
                DataColumn(label: Text(l10n.columnPrice), numeric: true),
                DataColumn(label: Text(l10n.columnRating)),
                DataColumn(label: Text(l10n.columnActions)),
              ],
              rows: [
                for (final product in products)
                  DataRow(
                    onSelectChanged: (_) => actions.onEdit(product),
                    cells: [
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ProductThumbnail(imageUrl: product.image),
                            const SizedBox(width: AppSpacing.sm),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 280),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.labelLarge,
                                  ),
                                  Text(
                                    l10n.productIdLabel(product.id),
                                    style: textTheme.labelSmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      DataCell(
                        product.category.isEmpty
                            ? Text(l10n.statNoValue)
                            : CategoryPill(product.category),
                      ),
                      DataCell(PriceText(product.price)),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            RatingView.compact(
                              rating: product.rating,
                              reviewCount: product.reviewCount,
                            ),
                            if (product.hasReviews) ...[
                              const SizedBox(width: AppSpacing.xs),
                              ExcludeSemantics(
                                child: Text(
                                  l10n.reviewCount(product.reviewCount),
                                  style: textTheme.labelSmall,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: l10n.editAction,
                              icon: const Icon(Icons.edit_outlined, size: 20),
                              onPressed: () => actions.onEdit(product),
                            ),
                            _DeleteButton(product: product, actions: actions),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DeleteButton extends StatelessWidget {
  const _DeleteButton({required this.product, required this.actions});

  final Product product;
  final _RowActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return IconButton(
      tooltip: actions.writesSupported
          ? l10n.deleteAction
          : l10n.writeUnavailableTooltip,
      icon: const Icon(Icons.delete_outline_rounded, size: 20),
      color: AppColors.error,
      onPressed: actions.canDelete ? () => actions.onDelete(product) : null,
    );
  }
}

class _ProductList extends StatelessWidget {
  const _ProductList({required this.products, required this.actions});

  final List<Product> products;
  final _RowActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return AdminCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (index, product) in products.indexed) ...[
            if (index > 0) const Divider(),
            InkWell(
              onTap: () => actions.onEdit(product),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.xxs,
                  AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    ProductThumbnail(imageUrl: product.image, size: 52),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelLarge,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            [
                              if (product.category.isNotEmpty) product.category,
                              PriceText.format(context, product.price),
                            ].join(' · '),
                            style: textTheme.bodySmall,
                          ),
                          const SizedBox(height: 2),
                          RatingView.compact(
                            rating: product.rating,
                            reviewCount: product.reviewCount,
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<_RowAction>(
                      tooltip: l10n.moreActions,
                      icon: const Icon(Icons.more_vert_rounded),
                      onSelected: (action) {
                        switch (action) {
                          case _RowAction.edit:
                            actions.onEdit(product);
                          case _RowAction.delete:
                            unawaited(actions.onDelete(product));
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: _RowAction.edit,
                          child: Text(l10n.editAction),
                        ),
                        PopupMenuItem(
                          value: _RowAction.delete,
                          enabled: actions.canDelete,
                          child: Text(
                            actions.writesSupported
                                ? l10n.deleteAction
                                : '${l10n.deleteAction} · '
                                      '${l10n.writeUnavailableTooltip}',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

enum _RowAction { edit, delete }
