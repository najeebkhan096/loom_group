import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/firebase/firebase_failures.dart';
import '../../../../core/firebase/loom_firebase.dart';
import '../../../../core/utils/json_reader.dart';
import '../../../../core/utils/result.dart';
import '../../../products/data/models/product_model.dart';
import '../../../products/data/models/product_search_index.dart';
import '../../../products/domain/entities/product.dart';
import '../../domain/entities/product_draft.dart';
import '../../domain/repositories/product_admin_repository.dart';

/// [ProductAdminRepository] writing to the `products` collection in
/// Firestore, in the shape `FirestoreProductRepository` reads.
///
/// Product ids are integers, which the store's URLs rely on. Firestore has
/// no auto-increment, so the next id is kept in `meta/catalogue` and taken
/// in the same transaction that creates the product: two admins saving at
/// once can never get the same id.
///
/// Each write also adjusts the per-category product counts in
/// `meta/storefront`, in the same transaction, so the shopper app can list
/// categories by reading one document.
///
/// Who may write is decided by the security rules (`firestore.rules`), not
/// by this class: a refused write arrives as a `PermissionDeniedFailure`.
class FirestoreProductAdminRepository implements ProductAdminRepository {
  FirestoreProductAdminRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _products =>
      _firestore.collection(FirestorePaths.products);

  DocumentReference<Map<String, dynamic>> get _counter => _firestore
      .collection(FirestorePaths.meta)
      .doc(FirestorePaths.catalogueMeta);

  DocumentReference<Map<String, dynamic>> get _storefront => _firestore
      .collection(FirestorePaths.meta)
      .doc(FirestorePaths.storefrontMeta);

  /// The category counts, read inside [transaction]. Firestore requires
  /// every read of a transaction to come before its first write.
  Future<Map<String, int>> _readCategoryCounts(Transaction transaction) async {
    final data = (await transaction.get(_storefront)).data();
    final counts = JsonReader.readObject(
      data?[FirestorePaths.categoryCountsField],
    );
    return {
      for (final MapEntry(:key, :value) in (counts ?? const {}).entries)
        key: JsonReader.readInt(value) ?? 0,
    };
  }

  /// Writes [counts] with [changes] (category to difference) applied.
  void _countCategories(
    Transaction transaction,
    Map<String, int> counts,
    Map<String, int> changes,
  ) {
    final updated = {
      for (final MapEntry(:key, :value) in changes.entries)
        if (key.isNotEmpty && value != 0)
          key: ((counts[key] ?? 0) + value).clamp(0, 1 << 31),
    };
    if (updated.isEmpty) return;
    // The whole map is written, so it is right however deeply the backend
    // merges. Empty categories stay at 0, which readers skip.
    transaction.set(_storefront, {
      FirestorePaths.categoryCountsField: {...counts, ...updated},
    }, SetOptions(merge: true));
  }

  @override
  Future<Result<Product>> createProduct(ProductDraft draft) => _guard(() async {
    // Only needed when the counter is missing, for example in a store
    // whose products were added outside the admin.
    final fallbackId = await _firstFreeIdIfNoCounter();
    return _firestore.runTransaction((transaction) async {
      final counter = await transaction.get(_counter);
      final counts = await _readCategoryCounts(transaction);
      final id = _readNextId(counter.data()) ?? fallbackId ?? _firstProductId;
      final product = _fromDraft(id, draft);
      transaction
        ..set(_products.doc('$id'), _newDocument(product))
        ..set(_counter, {
          FirestorePaths.nextProductIdField: id + 1,
        }, SetOptions(merge: true));
      _countCategories(transaction, counts, {product.category: 1});
      return product;
    });
  });

  @override
  Future<Result<Product>> updateProduct(int id, ProductDraft draft) => _guard(
    () async {
      final document = _products.doc('$id');
      // Returns null for a missing product rather than throwing: errors
      // thrown inside a transaction may come back wrapped by the platform.
      final updated = await _firestore.runTransaction<Product?>((
        transaction,
      ) async {
        final data = (await transaction.get(document)).data();
        if (data == null) return null;
        final counts = await _readCategoryCounts(transaction);
        final current = ProductModel.fromJson({...data, 'id': id});
        final product = _fromDraft(
          id,
          draft,
          rating: current.rating,
          reviewCount: current.reviewCount,
        );
        // Only the editable fields: reviews belong to customers.
        transaction.update(document, {
          'title': product.title,
          'description': product.description,
          'price': product.price,
          'category': product.category,
          'images': product.images,
          'image': product.image,
          ProductSearchIndex.field: ProductSearchIndex.termsFor(product.title),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        if (current.category != product.category) {
          _countCategories(transaction, counts, {
            current.category: -1,
            product.category: 1,
          });
        }
        return product;
      });
      return updated ?? (throw _NotFound(id));
    },
  );

  @override
  Future<Result<void>> deleteProduct(int id) => _guard(
    () => _firestore.runTransaction((transaction) async {
      final document = _products.doc('$id');
      final data = (await transaction.get(document)).data();
      if (data == null) return;
      final counts = await _readCategoryCounts(transaction);
      transaction.delete(document);
      _countCategories(transaction, counts, {
        JsonReader.readString(data['category']): -1,
      });
    }),
  );

  @override
  Future<Result<int>> importProducts(List<Product> products) =>
      _guard(() async {
        if (products.isEmpty) return 0;
        final highestId = products
            .map((product) => product.id)
            .reduce((a, b) => a > b ? a : b);
        return _firestore.runTransaction((transaction) async {
          final counter = await transaction.get(_counter);
          final counts = await _readCategoryCounts(transaction);
          final nextId = _readNextId(counter.data()) ?? _firstProductId;
          for (final product in products) {
            transaction.set(
              _products.doc('${product.id}'),
              _newDocument(product),
            );
          }
          transaction.set(_counter, {
            FirestorePaths.nextProductIdField: highestId >= nextId
                ? highestId + 1
                : nextId,
          }, SetOptions(merge: true));
          final added = <String, int>{};
          for (final product in products) {
            added[product.category] = (added[product.category] ?? 0) + 1;
          }
          _countCategories(transaction, counts, added);
          return products.length;
        });
      });

  static const int _firstProductId = 1;

  /// A new product document: the product, its search terms and timestamps.
  static Map<String, Object?> _newDocument(Product product) => {
    ...ProductModel.fromEntity(product).toJson(),
    ProductSearchIndex.field: ProductSearchIndex.termsFor(product.title),
    'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  };

  static int? _readNextId(Map<String, dynamic>? data) {
    final value = JsonReader.readInt(data?[FirestorePaths.nextProductIdField]);
    return value != null && value >= _firstProductId ? value : null;
  }

  Future<int?> _firstFreeIdIfNoCounter() async {
    final counter = await _counter.get();
    if (_readNextId(counter.data()) != null) return null;
    final products = await _products.get();
    final ids = products.docs.map((doc) => int.tryParse(doc.id) ?? 0);
    return ids.fold<int>(0, (a, b) => a > b ? a : b) + 1;
  }

  static Product _fromDraft(
    int id,
    ProductDraft draft, {
    double rating = 0,
    int reviewCount = 0,
  }) => Product(
    id: id,
    title: draft.title,
    description: draft.description,
    price: draft.price ?? 0,
    category: draft.category,
    images: List.unmodifiable(draft.imageUrls),
    rating: rating,
    reviewCount: reviewCount,
  );

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on _NotFound catch (error) {
      return FailureResult(ProductNotFoundFailure(error.id));
    } on FirebaseException catch (error) {
      return FailureResult(failureFromFirebase(error));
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
