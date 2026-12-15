import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../firebase_options.dart';

/// Connection details of the Loons Group Firebase project.
abstract final class LoomFirebase {
  /// The project's Firestore database is a named one ("default"), not the
  /// implicit "(default)" database, so it must be addressed explicitly.
  static const String databaseId = 'default';

  /// Initializes Firebase for the current platform. Call once in `main`,
  /// before dependencies are configured.
  static Future<FirebaseApp> initialize() =>
      Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  static FirebaseFirestore firestore() => FirebaseFirestore.instanceFor(
    app: Firebase.app(),
    databaseId: databaseId,
  );
}

/// Firestore collection and document names, in one place.
abstract final class FirestorePaths {
  /// One document per product, with the product id as document id.
  static const String products = 'products';

  /// One document per admin, with the Firebase Auth uid as document id.
  /// Created by the store owner in the Firebase console; never by clients.
  static const String admins = 'admins';

  /// One document per order, with a generated id.
  static const String orders = 'orders';

  /// Catalogue bookkeeping, such as the next product id.
  static const String meta = 'meta';
  static const String catalogueMeta = 'catalogue';
  static const String nextProductIdField = 'nextProductId';

  /// Public storefront facts: how many products each category has, so the
  /// category filter loads without reading every product.
  static const String storefrontMeta = 'storefront';
  static const String categoryCountsField = 'categoryCounts';
}
