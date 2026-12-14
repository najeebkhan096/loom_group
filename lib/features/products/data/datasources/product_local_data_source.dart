import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/json_reader.dart';
import '../models/product_model.dart';

/// Reads the product catalogue from a local source.
///
/// Implementations throw [DataLoadException] when the source cannot be read
/// and [DataParsingException] when its content is unusable. They never return
/// domain types; mapping to entities is the repository's job.
abstract interface class ProductLocalDataSource {
  Future<List<ProductModel>> getProducts();
}

/// [ProductLocalDataSource] backed by a JSON file bundled with the app.
///
/// It behaves like a remote source on purpose. Every call is asynchronous and
/// waits for [latency], so loading states are visible. [simulatedFailures]
/// makes the first N calls fail, so error and retry flows can be demonstrated
/// without editing data.
class AssetProductLocalDataSource implements ProductLocalDataSource {
  AssetProductLocalDataSource({
    required AssetBundle bundle,
    String assetPath = AppAssets.productsJson,
    Duration latency = const Duration(milliseconds: 700),
    int simulatedFailures = 0,
  }) : _bundle = bundle,
       _assetPath = assetPath,
       _latency = latency,
       _remainingSimulatedFailures = simulatedFailures;

  final AssetBundle _bundle;
  final String _assetPath;
  final Duration _latency;
  int _remainingSimulatedFailures;

  static const String _logName = 'ProductLocalDataSource';

  @override
  Future<List<ProductModel>> getProducts() async {
    await Future<void>.delayed(_latency);

    if (_remainingSimulatedFailures > 0) {
      _remainingSimulatedFailures--;
      throw const DataLoadException('Simulated data source failure');
    }

    // The catalogue is small, so decoding on the UI isolate is cheaper than
    // spawning one. A large remote payload would be decoded with `compute`.
    return _parseCatalogue(await _readAsset());
  }

  Future<String> _readAsset() async {
    try {
      return await _bundle.loadString(_assetPath);
    } on FlutterError catch (error) {
      throw DataLoadException('Unable to load asset "$_assetPath"', error);
    } on Exception catch (error) {
      throw DataLoadException('Unable to read asset "$_assetPath"', error);
    }
  }

  /// Decodes the catalogue envelope and parses each record independently.
  ///
  /// A single bad record must not take the whole catalogue down: invalid or
  /// duplicate products are logged and skipped. The payload as a whole is
  /// rejected only when it is not valid JSON, has the wrong shape, or none of
  /// its records can be used.
  List<ProductModel> _parseCatalogue(String source) {
    final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException catch (error) {
      throw DataParsingException('Catalogue is not valid JSON', error);
    }

    final records = switch (decoded) {
      {'products': final List<Object?> list} => list,
      _ => throw const DataParsingException(
        'Catalogue must be an object with a "products" list',
      ),
    };

    final products = <ProductModel>[];
    final seenIds = <int>{};

    for (final (index, record) in records.indexed) {
      final json = JsonReader.readObject(record);
      if (json == null) {
        _logSkipped(index, 'record is not a JSON object');
        continue;
      }
      try {
        final product = ProductModel.fromJson(json);
        if (seenIds.add(product.id)) {
          products.add(product);
        } else {
          _logSkipped(index, 'duplicate id ${product.id}');
        }
      } on DataParsingException catch (error) {
        _logSkipped(index, error.message);
      }
    }

    if (records.isNotEmpty && products.isEmpty) {
      throw const DataParsingException('Catalogue contains no valid products');
    }

    return List.unmodifiable(products);
  }

  void _logSkipped(int index, String reason) =>
      developer.log('Skipped product at index $index: $reason', name: _logName);
}
