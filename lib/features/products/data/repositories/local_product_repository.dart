import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_local_data_source.dart';

/// [ProductRepository] backed by a [ProductLocalDataSource], with an
/// in-memory copy of the catalogue.
///
/// Caching policy:
/// * [getProducts] always reads the source, so pull-to-refresh returns fresh
///   data, and keeps the result in memory.
/// * [getCategories] and [getProductById] reuse the in-memory catalogue when
///   it is available and only load it when it is not, for example when the
///   app is deep-linked straight to a product.
/// * Calls made while a load is already running share that load, so
///   requesting products and categories together reads the source once.
/// * A failed load keeps the last good catalogue for lookups.
///
/// Every data-layer exception is translated into a domain [Failure] here;
/// nothing is thrown past this class.
class LocalProductRepository implements ProductRepository {
  LocalProductRepository(this._dataSource);

  final ProductLocalDataSource _dataSource;

  List<Product>? _catalogue;
  Future<List<Product>>? _pendingLoad;

  @override
  Future<Result<List<Product>>> getProducts() =>
      _guard(() => _loadCatalogue(forceRefresh: true));

  @override
  Future<Result<List<String>>> getCategories() => _guard(() async {
    final products = await _loadCatalogue();
    final categories =
        products
            .map((product) => product.category)
            .where((category) => category.isNotEmpty)
            .toSet()
            .toList()
          ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return List<String>.unmodifiable(categories);
  });

  @override
  Future<Result<Product>> getProductById(int id) async {
    if (id <= 0) return FailureResult(ProductNotFoundFailure(id));

    final result = await _guard(_loadCatalogue);
    return switch (result) {
      FailureResult(:final failure) => FailureResult(failure),
      Success(value: final products) => _findById(products, id),
    };
  }

  Result<Product> _findById(List<Product> products, int id) {
    for (final product in products) {
      if (product.id == id) return Success(product);
    }
    return FailureResult(ProductNotFoundFailure(id));
  }

  Future<List<Product>> _loadCatalogue({bool forceRefresh = false}) {
    final pending = _pendingLoad;
    if (pending != null) return pending;

    final cached = _catalogue;
    if (!forceRefresh && cached != null) return Future.value(cached);

    final load = _fetchCatalogue();
    _pendingLoad = load;
    return load.whenComplete(() => _pendingLoad = null);
  }

  Future<List<Product>> _fetchCatalogue() async {
    final models = await _dataSource.getProducts();
    final products = List<Product>.unmodifiable(
      models.map((model) => model.toEntity()),
    );
    _catalogue = products;
    return products;
  }

  /// Runs [action] and converts data-layer exceptions into domain failures.
  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on DataLoadException catch (error) {
      return FailureResult(DataLoadFailure(error.message));
    } on DataParsingException catch (error) {
      return FailureResult(DataFormatFailure(error.message));
    } on Exception catch (error) {
      return FailureResult(UnexpectedFailure(error.toString()));
    }
  }
}
