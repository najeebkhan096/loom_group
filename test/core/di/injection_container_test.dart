import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:loom_group/core/config/app_config.dart';
import 'package:loom_group/core/constants/app_assets.dart';
import 'package:loom_group/core/di/injection_container.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/products/data/datasources/product_local_data_source.dart';
import 'package:loom_group/features/products/data/repositories/local_product_repository.dart';
import 'package:loom_group/features/products/domain/repositories/product_repository.dart';
import 'package:loom_group/features/products/domain/usecases/get_product_by_id.dart';
import 'package:loom_group/features/products/domain/usecases/get_product_categories.dart';
import 'package:loom_group/features/products/domain/usecases/get_product_page.dart';
import 'package:loom_group/features/products/domain/usecases/get_products.dart';
import 'package:loom_group/features/products/presentation/bloc/product_detail/product_detail_cubit.dart';
import 'package:loom_group/features/products/presentation/bloc/product_list/product_list_bloc.dart';

import '../../helpers/fake_asset_bundle.dart';

void main() {
  late GetIt getIt;

  setUp(() {
    getIt = GetIt.asNewInstance();
    configureDependencies(
      getIt: getIt,
      config: const AppConfig(dataLatency: Duration.zero),
      assetBundle: FakeAssetBundle({
        AppAssets.productsJson: File(AppAssets.productsJson).readAsStringSync(),
      }),
    );
  });

  tearDown(() => getIt.reset());

  test('resolves every registered dependency', () {
    expect(getIt<AppConfig>(), isA<AppConfig>());
    expect(getIt<ProductLocalDataSource>(), isA<AssetProductLocalDataSource>());
    expect(getIt<ProductRepository>(), isA<LocalProductRepository>());
    expect(getIt<GetProducts>(), isA<GetProducts>());
    expect(getIt<GetProductById>(), isA<GetProductById>());
    expect(getIt<GetProductCategories>(), isA<GetProductCategories>());
    expect(getIt<GetProductPage>(), isA<GetProductPage>());
  });

  test('the repository is a singleton shared by all consumers', () {
    expect(getIt<ProductRepository>(), same(getIt<ProductRepository>()));
  });

  test('BLoCs are factories: every screen gets its own instance', () async {
    final first = getIt<ProductListBloc>();
    final second = getIt<ProductListBloc>();
    final detail = getIt<ProductDetailCubit>();

    expect(first, isNot(same(second)));
    expect(detail, isNot(same(getIt<ProductDetailCubit>())));

    await Future.wait([first.close(), second.close(), detail.close()]);
  });

  test('the wired graph loads the bundled catalogue end to end', () async {
    final products = await getIt<GetProducts>()();
    final categories = await getIt<GetProductCategories>()();

    expect(products.isSuccess, isTrue);
    expect((products as Success).value, hasLength(20));
    expect(
      categories,
      const Success(['Apparel', 'Bags', 'Eyewear', 'Footwear', 'Watches']),
    );
  });

  test('does not touch the global locator when given a container', () {
    expect(sl.isRegistered<ProductRepository>(), isFalse);
  });

  group('AppConfig', () {
    test('defaults to a visible latency and no simulated failures', () {
      final config = AppConfig.fromEnvironment();

      expect(config.dataLatency, AppConfig.defaultDataLatency);
      expect(config.simulatedFailures, 0);
    });
  });
}
