import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/firebase/firebase_failures.dart';
import '../../../../core/firebase/loom_firebase.dart';
import '../../../../core/utils/json_reader.dart';
import '../../../../core/utils/result.dart';
import '../../../products/data/models/product_model.dart';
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

  @override
  Future<Result<Product>> createProduct(ProductDraft draft) => _guard(() async {
    // Only needed when the counter is missing, for example in a store
    // whose products were added outside the admin.
    final fallbackId = await _firstFreeIdIfNoCounter();
    return _firestore.runTransaction((transaction) async {
      final counter = await transaction.get(_counter);
      final id = _readNextId(counter.data()) ?? fallbackId ?? _firstProductId;
      final product = _fromDraft(id, draft);
      transaction
        ..set(_products.doc('$id'), {
          ...ProductModel.fromEntity(product).toJson(),
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        })
        ..set(_counter, {
          FirestorePaths.nextProductIdField: id + 1,
        }, SetOptions(merge: true));
      return product;
    });
  });

  @override
  Future<Result<Product>> updateProduct(int id, ProductDraft draft) =>
      _guard(() async {
        final document = _products.doc('$id');
        // Returns null for a missing product rather than throwing: errors
        // thrown inside a transaction may come back wrapped by the platform.
        final updated = await _firestore.runTransaction<Product?>((
          transaction,
        ) async {
          final data = (await transaction.get(document)).data();
          if (data == null) return null;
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
            'image': product.image,
            'updatedAt': FieldValue.serverTimestamp(),
          });
          return product;
        });
        return updated ?? (throw _NotFound(id));
      });

  @override
  Future<Result<void>> deleteProduct(int id) =>
      _guard(() => _products.doc('$id').delete());

  @override
  Future<Result<int>> importProducts(List<Product> products) =>
      _guard(() async {
        if (products.isEmpty) return 0;
        final highestId = products
            .map((product) => product.id)
            .reduce((a, b) => a > b ? a : b);
        return _firestore.runTransaction((transaction) async {
          final counter = await transaction.get(_counter);
          final nextId = _readNextId(counter.data()) ?? _firstProductId;
          for (final product in products) {
            transaction.set(_products.doc('${product.id}'), {
              ...ProductModel.fromEntity(product).toJson(),
              'createdAt': FieldValue.serverTimestamp(),
              'updatedAt': FieldValue.serverTimestamp(),
            });
          }
          transaction.set(_counter, {
            FirestorePaths.nextProductIdField: highestId >= nextId
                ? highestId + 1
                : nextId,
          }, SetOptions(merge: true));
          return products.length;
        });
      });

  static const int _firstProductId = 1;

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
    image: draft.image,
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
