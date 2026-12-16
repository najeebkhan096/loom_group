import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/firebase/firebase_failures.dart';
import '../../../../core/firebase/loom_firebase.dart';
import '../../../../core/utils/json_reader.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_filter.dart';
import '../../domain/entities/product_page.dart';
import '../../domain/repositories/product_repository.dart';
import '../models/product_model.dart';
import '../models/product_search_index.dart';

/// [ProductRepository] backed by the `products` collection in Firestore.
///
/// Each product is one document whose id is the product id, holding the
/// fields of [ProductModel.toJson], its [ProductSearchIndex] terms and
/// `createdAt`/`updatedAt` timestamps.
///
/// * [getProductPage] runs a cursor query ordered by id. Category and one
///   search word are matched by Firestore; further search words are checked
///   on the returned documents. Only the page shown is read.
/// * [getProductById] reads a single document, so deep links stay cheap.
/// * [getCategories] reads one document, `meta/storefront`, whose category
///   counts the admin keeps up to date. Without it, categories are derived
///   from the products.
/// * [getProducts] reads the whole collection, for admin reports.
///
/// Like the bundled repository, it skips malformed documents instead of
/// failing the whole catalogue, and never throws.
class FirestoreProductRepository implements ProductRepository {
  FirestoreProductRepository(this._firestore);

  final FirebaseFirestore _firestore;

  Future<List<Product>>? _pendingLoad;

  static const String _logName = 'FirestoreProductRepository';

  /// A page whose documents mostly fail the extra search words is topped up
  /// with further reads, up to this many in total.
  static const int _maxReadsPerPage = 3;

  CollectionReference<Map<String, dynamic>> get _products =>
      _firestore.collection(FirestorePaths.products);

  @override
  Future<Result<List<Product>>> getProducts() => _guard(_loadCatalogue);

  @override
  Future<Result<ProductPage>> getProductPage(ProductPageRequest request) =>
      _guard(() async {
        final query = _queryFor(request.filter);
        final products = <Product>[];
        var cursor = request.after;
        var exhausted = false;

        for (var read = 0; read < _maxReadsPerPage; read++) {
          final from = cursor == null ? query : query.startAfter([cursor]);
          final snapshot = await from.limit(request.pageSize).get();

          for (final document in snapshot.docs) {
            final product = _parse(document);
            if (product != null && request.filter.matches(product)) {
              products.add(product);
            }
          }
          if (snapshot.docs.isNotEmpty) {
            cursor =
                JsonReader.readInt(snapshot.docs.last.data()['id']) ?? cursor;
          }
          if (snapshot.docs.length < request.pageSize) {
            exhausted = true;
            break;
          }
          if (products.length >= request.pageSize) break;
        }

        return ProductPage(
          products: List.unmodifiable(products),
          nextCursor: exhausted ? null : cursor,
          totalCount: request.isFirstPage
              ? await _countOrNull(query, request.filter)
              : null,
        );
      });

  /// The query Firestore can answer for [filter]: its category, and its
  /// most selective search word.
  Query<Map<String, dynamic>> _queryFor(ProductFilter filter) {
    Query<Map<String, dynamic>> query = _products.orderBy('id');
    final category = filter.category;
    if (category != null) {
      query = query.where('category', isEqualTo: category);
    }
    final term = ProductSearchIndex.databaseTerm(filter.searchTerms);
    if (term != null) {
      query = query.where(ProductSearchIndex.field, arrayContains: term);
    }
    return query;
  }

  /// The number of matches, counted by Firestore without reading the
  /// documents. Unknown when some search words are checked here, or when
  /// counting fails: the count is a nicety, never worth failing the page.
  Future<int?> _countOrNull(
    Query<Map<String, dynamic>> query,
    ProductFilter filter,
  ) async {
    if (filter.searchTerms.length > 1) return null;
    final term = ProductSearchIndex.databaseTerm(filter.searchTerms);
    if (term != null &&
        term.length < (filter.searchTerms.firstOrNull ?? '').length) {
      return null;
    }
    try {
      return (await query.count().get()).count;
    } on Exception catch (error) {
      developer.log('Count failed: $error', name: _logName);
      return null;
    }
  }

  @override
  Future<Result<List<String>>> getCategories() => _guard(() async {
    final storefront = await _firestore
        .collection(FirestorePaths.meta)
        .doc(FirestorePaths.storefrontMeta)
        .get();
    final counts = JsonReader.readObject(
      storefront.data()?[FirestorePaths.categoryCountsField],
    );
    final categories = counts != null
        ? [
            for (final MapEntry(:key, :value) in counts.entries)
              if ((JsonReader.readInt(value) ?? 0) > 0 && key.isNotEmpty) key,
          ]
        : (await _loadCatalogue())
              .map((product) => product.category)
              .where((category) => category.isNotEmpty)
              .toSet()
              .toList();
    categories.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return List<String>.unmodifiable(categories);
  });

  @override
  Future<Result<Product>> getProductById(int id) async {
    if (id <= 0) return FailureResult(ProductNotFoundFailure(id));

    return _guard(() async {
      final snapshot = await _products.doc('$id').get();
      final data = snapshot.data();
      if (data == null) throw _NotFound(id);
      return ProductModel.fromJson({...data, 'id': id}).toEntity();
    });
  }

  Product? _parse(DocumentSnapshot<Map<String, dynamic>> document) {
    try {
      return ProductModel.fromJson(document.data() ?? const {}).toEntity();
    } on DataParsingException catch (error) {
      developer.log(
        'Skipped product document ${document.id}: ${error.message}',
        name: _logName,
      );
      return null;
    }
  }

  Future<List<Product>> _loadCatalogue() {
    final pending = _pendingLoad;
    if (pending != null) return pending;

    final load = _fetchCatalogue();
    _pendingLoad = load;
    return load.whenComplete(() => _pendingLoad = null);
  }

  Future<List<Product>> _fetchCatalogue() async {
    final snapshot = await _products.get();
    final products = snapshot.docs.map(_parse).whereType<Product>().toList();
    if (snapshot.docs.isNotEmpty && products.isEmpty) {
      throw const DataParsingException('No product document is valid');
    }
    products.sort((a, b) => a.id.compareTo(b.id));
    return List<Product>.unmodifiable(products);
  }

  /// Runs [action] and converts Firestore and parsing errors into domain
  /// failures.
  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on _NotFound catch (error) {
      return FailureResult(ProductNotFoundFailure(error.id));
    } on FirebaseException catch (error) {
      // The catalogue is public. A refused read means the backend is
      // misconfigured, which shoppers can only experience as "can't load".
      return FailureResult(switch (failureFromFirebase(error)) {
        PermissionDeniedFailure(:final debugMessage) => DataLoadFailure(
          debugMessage,
        ),
        final failure => failure,
      });
    } on DataParsingException catch (error) {
      return FailureResult(DataFormatFailure(error.message));
    } on Exception catch (error) {
      return FailureResult(UnexpectedFailure(error.toString()));
    }
  }
}

final class _NotFound implements Exception {
  const _NotFound(this.id);

  final int id;
}
