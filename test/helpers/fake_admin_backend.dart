import 'dart:async';
import 'dart:typed_data';

import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/admin_auth/domain/entities/admin_credentials.dart';
import 'package:loom_group/features/admin_auth/domain/entities/admin_user.dart';
import 'package:loom_group/features/admin_auth/domain/repositories/admin_auth_repository.dart';
import 'package:loom_group/features/catalogue_admin/domain/entities/draft_image.dart';
import 'package:loom_group/features/catalogue_admin/domain/entities/product_draft.dart';
import 'package:loom_group/features/catalogue_admin/domain/repositories/photo_library.dart';
import 'package:loom_group/features/catalogue_admin/domain/repositories/product_admin_repository.dart';
import 'package:loom_group/features/catalogue_admin/domain/repositories/product_image_store.dart';
import 'package:loom_group/features/products/domain/entities/product.dart';

/// Stands in for a Phase 2 authentication backend in tests.
class FakeAdminAuthRepository implements AdminAuthRepository {
  FakeAdminAuthRepository({this.password = 'correct-horse'});

  static const AdminUser admin = AdminUser(
    id: 'admin-1',
    email: 'ops@loom.test',
    name: 'Store Ops',
  );

  final String password;
  AdminUser? _current;
  final _changes = StreamController<AdminUser?>.broadcast();

  @override
  Stream<AdminUser?> watchCurrentUser() async* {
    yield _current;
    yield* _changes.stream;
  }

  @override
  Future<Result<AdminUser>> signIn(AdminCredentials credentials) async {
    if (credentials.email != admin.email || credentials.password != password) {
      return const FailureResult(InvalidCredentialsFailure());
    }
    _changes.add(_current = admin);
    return const Success(admin);
  }

  @override
  Future<Result<void>> signOut() async {
    _changes.add(_current = null);
    return const Success<void>(null);
  }
}

/// Stands in for a Phase 2 catalogue backend in tests, recording writes.
class FakeProductAdminRepository implements ProductAdminRepository {
  final List<ProductDraft> created = [];
  final List<(int, ProductDraft)> updated = [];
  final List<int> deleted = [];

  Product _toProduct(int id, ProductDraft draft) => Product(
    id: id,
    title: draft.title,
    description: draft.description,
    price: draft.price ?? 0,
    category: draft.category,
    images: draft.imageUrls,
    rating: 0,
    reviewCount: 0,
  );

  @override
  Future<Result<Product>> createProduct(ProductDraft draft) async {
    created.add(draft);
    return Success(_toProduct(100 + created.length, draft));
  }

  @override
  Future<Result<Product>> updateProduct(int id, ProductDraft draft) async {
    updated.add((id, draft));
    return Success(_toProduct(id, draft));
  }

  @override
  Future<Result<void>> deleteProduct(int id) async {
    deleted.add(id);
    return const Success<void>(null);
  }

  final List<Product> imported = [];

  @override
  Future<Result<int>> importProducts(List<Product> products) async {
    imported.addAll(products);
    return Success(products.length);
  }
}

/// Stands in for photo storage, recording uploads and deletes. Uploads of
/// photos whose file name is in [failingFiles] fail.
class FakeProductImageStore implements ProductImageStore {
  FakeProductImageStore({this.failingFiles = const {}});

  final Set<String> failingFiles;
  final List<PickedImage> uploaded = [];
  final List<String> deleted = [];

  static String urlOf(PickedImage image) =>
      'https://cdn.loom.test/${image.fileName}';

  @override
  Future<Result<String>> upload(PickedImage image) async {
    if (failingFiles.contains(image.fileName)) {
      return const FailureResult(DataLoadFailure());
    }
    uploaded.add(image);
    return Success(urlOf(image));
  }

  @override
  Future<Result<void>> delete(String url) async {
    deleted.add(url);
    return const Success<void>(null);
  }
}

/// Stands in for the device's photo picker: gives [next] on the next pick.
class FakePhotoLibrary implements PhotoLibrary {
  Result<List<PickedImage>> next = const Success([]);
  final List<int> requestedLimits = [];

  @override
  Future<Result<List<PickedImage>>> pickPhotos({required int limit}) async {
    requestedLimits.add(limit);
    return next;
  }
}

/// A picked photo for tests, [size] bytes long.
PickedImage pickedPhoto(
  String name, {
  int size = 1024,
  String contentType = 'image/jpeg',
}) => PickedImage(
  id: 'id-$name',
  bytes: Uint8List(size),
  fileName: name,
  contentType: contentType,
);
