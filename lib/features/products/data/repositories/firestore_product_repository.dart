import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/firebase/firebase_failures.dart';
import '../../../../core/firebase/loom_firebase.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../models/product_model.dart';

/// [ProductRepository] backed by the `products` collection in Firestore.
///
/// Each product is one document whose id is the product id, holding the
/// fields of [ProductModel.toJson] plus `createdAt`/`updatedAt` timestamps.
///
/// * [getProducts] reads the collection and orders it by id, the order the
///   catalogue was created in. The catalogue is small, so sorting here avoids
///   needing an index.
/// * [getProductById] reads a single document, so deep links stay cheap.
/// * [getCategories] is derived from the products. Calls made while a read
///   is running share it, so loading the listing reads the collection once.
///
/// Like the bundled repository, it skips malformed documents instead of
/// failing the whole catalogue, and never throws.
class FirestoreProductRepository implements ProductRepository {
  FirestoreProductRepository(this._firestore);

  final FirebaseFirestore _firestore;

  Future<List<Product>>? _pendingLoad;

  static const String _logName = 'FirestoreProductRepository';

  CollectionReference<Map<String, dynamic>> get _products =>
      _firestore.collection(FirestorePaths.products);

  @override
  Future<Result<List<Product>>> getProducts() => _guard(_loadCatalogue);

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

    return _guard(() async {
      final snapshot = await _products.doc('$id').get();
      final data = snapshot.data();
      if (data == null) throw _NotFound(id);
      return ProductModel.fromJson({...data, 'id': id}).toEntity();
    });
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
    final products = <Product>[];
    for (final document in snapshot.docs) {
      try {
        products.add(ProductModel.fromJson(document.data()).toEntity());
      } on DataParsingException catch (error) {
        developer.log(
          'Skipped product document ${document.id}: ${error.message}',
          name: _logName,
        );
      }
    }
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
