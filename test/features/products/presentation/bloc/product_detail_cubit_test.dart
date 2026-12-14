import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/products/domain/entities/product.dart';
import 'package:loom_group/features/products/domain/usecases/get_product_by_id.dart';
import 'package:loom_group/features/products/presentation/bloc/product_detail/product_detail_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/product_fixtures.dart';

class _MockGetProductById extends Mock implements GetProductById {}

void main() {
  late _MockGetProductById getProductById;
  final product = buildProduct(id: 7);

  ProductDetailCubit buildCubit() =>
      ProductDetailCubit(getProductById: getProductById);

  setUp(() => getProductById = _MockGetProductById());

  test('starts in the loading state', () {
    expect(buildCubit().state, const ProductDetailLoading());
  });

  blocTest<ProductDetailCubit, ProductDetailState>(
    'emits the product when it exists',
    setUp: () =>
        when(() => getProductById(7)).thenAnswer((_) async => Success(product)),
    build: buildCubit,
    act: (cubit) => cubit.load(7),
    expect: () => [ProductDetailLoaded(product)],
  );

  blocTest<ProductDetailCubit, ProductDetailState>(
    'emits not found for an unknown id',
    setUp: () => when(() => getProductById(99)).thenAnswer(
      (_) async => const FailureResult<Product>(ProductNotFoundFailure(99)),
    ),
    build: buildCubit,
    act: (cubit) => cubit.load(99),
    expect: () => [const ProductDetailNotFound(99)],
  );

  blocTest<ProductDetailCubit, ProductDetailState>(
    'emits failure when loading fails',
    setUp: () => when(
      () => getProductById(7),
    ).thenAnswer((_) async => const FailureResult<Product>(DataLoadFailure())),
    build: buildCubit,
    act: (cubit) => cubit.load(7),
    expect: () => [const ProductDetailFailure(DataLoadFailure())],
  );

  blocTest<ProductDetailCubit, ProductDetailState>(
    'retry loads the same id again',
    setUp: () {
      var attempts = 0;
      when(() => getProductById(7)).thenAnswer(
        (_) async => attempts++ == 0
            ? const FailureResult<Product>(DataLoadFailure())
            : Success(product),
      );
    },
    build: buildCubit,
    act: (cubit) async {
      await cubit.load(7);
      await cubit.retry();
    },
    expect: () => [
      const ProductDetailFailure(DataLoadFailure()),
      const ProductDetailLoading(),
      ProductDetailLoaded(product),
    ],
    verify: (_) => verify(() => getProductById(7)).called(2),
  );

  blocTest<ProductDetailCubit, ProductDetailState>(
    'retry does nothing before any load',
    build: buildCubit,
    act: (cubit) => cubit.retry(),
    expect: () => const <ProductDetailState>[],
    verify: (_) => verifyNever(() => getProductById(any())),
  );

  test('does not emit after being closed mid-load', () async {
    final completer = Completer<Result<Product>>();
    when(() => getProductById(7)).thenAnswer((_) => completer.future);
    final cubit = buildCubit();

    final load = cubit.load(7);
    await cubit.close();
    completer.complete(Success(product));

    await expectLater(load, completes);
    expect(cubit.state, const ProductDetailLoading());
  });
}
