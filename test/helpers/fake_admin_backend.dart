import 'dart:async';

import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/admin_auth/domain/entities/admin_credentials.dart';
import 'package:loom_group/features/admin_auth/domain/entities/admin_user.dart';
import 'package:loom_group/features/admin_auth/domain/repositories/admin_auth_repository.dart';
import 'package:loom_group/features/catalogue_admin/domain/entities/product_draft.dart';
import 'package:loom_group/features/catalogue_admin/domain/repositories/product_admin_repository.dart';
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
    image: draft.image,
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
