part of 'product_list_bloc.dart';

sealed class ProductListEvent extends Equatable {
  const ProductListEvent();

  @override
  List<Object?> get props => const [];
}

/// Loads the first page and the categories, showing the full loading state. Used on start-up and
/// when retrying after an error.
final class LoadProducts extends ProductListEvent {
  const LoadProducts();
}

/// Reloads the catalogue while keeping the current results on screen
/// (pull-to-refresh). Search and category are preserved.
///
/// [completer], if given, completes when the refresh has finished (or was
/// ignored). `RefreshIndicator` uses it to hide its spinner at exactly the
/// right moment. It is not part of event equality.
final class RefreshProducts extends ProductListEvent {
  const RefreshProducts({this.completer});

  final Completer<void>? completer;
}

/// Loads the next page, when there is one. Sent as the user nears the end
/// of the list, or taps "Try again" after a page failed.
final class LoadMoreProducts extends ProductListEvent {
  const LoadMoreProducts();
}

/// Events that change the search query. They share a single debounced queue,
/// so a clear always wins over a search that is still waiting.
sealed class ProductSearchEvent extends ProductListEvent {
  const ProductSearchEvent();
}

/// The search text changed. Debounced in the BLoC.
final class SearchProducts extends ProductSearchEvent {
  const SearchProducts(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// The search text was cleared. Applied immediately.
final class ClearSearch extends ProductSearchEvent {
  const ClearSearch();
}

/// Selects a category. `null` selects "All".
final class FilterProductsByCategory extends ProductListEvent {
  const FilterProductsByCategory(this.category);

  final String? category;

  @override
  List<Object?> get props => [category];
}

/// Returns to "All" categories.
final class ResetCategory extends ProductListEvent {
  const ResetCategory();
}
