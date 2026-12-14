import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/exceptions.dart';
import 'package:loom_group/features/products/data/models/product_model.dart';
import 'package:loom_group/features/products/domain/entities/product.dart';

Map<String, Object?> validJson() => {
  'id': 1,
  'title': 'Moonphase Chronograph',
  'description': 'A 40 mm gold-tone chronograph.',
  'price': 289.0,
  'category': 'Watches',
  'image': 'https://cdn.example.com/watch.webp',
  'rating': const {'rate': 4.8, 'count': 312},
};

void main() {
  group('ProductModel.fromJson', () {
    test('parses a complete record', () {
      final model = ProductModel.fromJson(validJson());

      expect(
        model,
        const ProductModel(
          id: 1,
          title: 'Moonphase Chronograph',
          description: 'A 40 mm gold-tone chronograph.',
          price: 289,
          category: 'Watches',
          image: 'https://cdn.example.com/watch.webp',
          rating: 4.8,
          reviewCount: 312,
        ),
      );
    });

    test('coerces numeric strings and integer prices', () {
      final model = ProductModel.fromJson({
        ...validJson(),
        'id': '9',
        'price': 59,
        'rating': const {'rate': '4.5', 'count': '12'},
      });

      expect(model.id, 9);
      expect(model.price, 59.0);
      expect(model.rating, 4.5);
      expect(model.reviewCount, 12);
    });

    test('trims text fields', () {
      final model = ProductModel.fromJson({
        ...validJson(),
        'title': '  Leather Hobo Bag ',
        'category': ' Bags ',
      });

      expect(model.title, 'Leather Hobo Bag');
      expect(model.category, 'Bags');
    });

    test('falls back to safe defaults when optional fields are missing', () {
      final model = ProductModel.fromJson(const {
        'id': 3,
        'title': 'Gingham Oxford Shirt',
        'price': 59,
      });

      expect(model.description, isEmpty);
      expect(model.category, isEmpty);
      expect(model.image, isEmpty);
      expect(model.rating, 0);
      expect(model.reviewCount, 0);
    });

    test('accepts the flat rating shape', () {
      final model = ProductModel.fromJson({
        ...validJson(),
        'rating': 4.2,
        'reviewCount': 40,
      });

      expect(model.rating, 4.2);
      expect(model.reviewCount, 40);
    });

    test('clamps ratings to 0–5 and negative counts to 0', () {
      final high = ProductModel.fromJson({
        ...validJson(),
        'rating': const {'rate': 9, 'count': -4},
      });
      final low = ProductModel.fromJson({
        ...validJson(),
        'rating': const {'rate': -1, 'count': 3},
      });

      expect(high.rating, Product.maxRating);
      expect(high.reviewCount, 0);
      expect(low.rating, 0);
    });

    test('treats an unusable image value as missing', () {
      expect(
        ProductModel.fromJson({...validJson(), 'image': 'images/a.png'}).image,
        isEmpty,
      );
      expect(ProductModel.fromJson({...validJson(), 'image': 42}).image, '');
    });

    group('rejects records that cannot be sold', () {
      final cases = <String, Map<String, Object?>>{
        'missing id': {...validJson()}..remove('id'),
        'non-numeric id': {...validJson(), 'id': 'abc'},
        'zero id': {...validJson(), 'id': 0},
        'missing title': {...validJson()}..remove('title'),
        'blank title': {...validJson(), 'title': '   '},
        'missing price': {...validJson()}..remove('price'),
        'negative price': {...validJson(), 'price': -5},
        'non-numeric price': {...validJson(), 'price': 'free'},
      };

      for (final MapEntry(key: name, value: json) in cases.entries) {
        test(name, () {
          expect(
            () => ProductModel.fromJson(json),
            throwsA(isA<DataParsingException>()),
          );
        });
      }
    });
  });

  group('ProductModel.toEntity', () {
    test('maps every field onto the domain entity', () {
      final entity = ProductModel.fromJson(validJson()).toEntity();

      expect(
        entity,
        const Product(
          id: 1,
          title: 'Moonphase Chronograph',
          description: 'A 40 mm gold-tone chronograph.',
          price: 289,
          category: 'Watches',
          image: 'https://cdn.example.com/watch.webp',
          rating: 4.8,
          reviewCount: 312,
        ),
      );
    });
  });
}
