import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/features/catalogue_admin/domain/entities/product_draft.dart';

import '../../../helpers/product_fixtures.dart';

const _valid = ProductDraft(
  title: 'Moonphase Chronograph',
  category: 'Watches',
  price: 289,
);

void main() {
  test('a complete draft is valid; description and image are optional', () {
    expect(_valid.validate(), isEmpty);
    expect(_valid.isValid, isTrue);
  });

  test('an empty draft reports every required field', () {
    expect(const ProductDraft().validate(), {
      ProductField.title: ProductDraftError.titleRequired,
      ProductField.category: ProductDraftError.categoryRequired,
      ProductField.price: ProductDraftError.priceInvalid,
    });
  });

  test('whitespace does not count as a title or category', () {
    final errors = _valid.copyWith(title: '   ', category: '\t').validate();

    expect(errors[ProductField.title], ProductDraftError.titleRequired);
    expect(errors[ProductField.category], ProductDraftError.categoryRequired);
  });

  group('length limits apply to the trimmed text', () {
    test('title', () {
      final atLimit = 'a' * ProductDraft.maxTitleLength;
      expect(_valid.copyWith(title: '  $atLimit  ').isValid, isTrue);
      expect(
        _valid.copyWith(title: '${atLimit}a').validate()[ProductField.title],
        ProductDraftError.titleTooLong,
      );
    });

    test('category', () {
      final tooLong = 'c' * (ProductDraft.maxCategoryLength + 1);
      expect(
        _valid.copyWith(category: tooLong).validate()[ProductField.category],
        ProductDraftError.categoryTooLong,
      );
    });

    test('description', () {
      final tooLong = 'd' * (ProductDraft.maxDescriptionLength + 1);
      expect(
        _valid
            .copyWith(description: tooLong)
            .validate()[ProductField.description],
        ProductDraftError.descriptionTooLong,
      );
    });
  });

  group('price', () {
    ProductDraftError? priceError(double? price) =>
        _valid.copyWith(price: () => price).validate()[ProductField.price];

    test('accepts zero up to the maximum', () {
      expect(priceError(0), isNull);
      expect(priceError(ProductDraft.maxPrice), isNull);
    });

    test('rejects missing, negative and non-finite prices', () {
      for (final price in [null, -0.01, double.nan, double.infinity]) {
        expect(
          priceError(price),
          ProductDraftError.priceInvalid,
          reason: '$price',
        );
      }
    });

    test('rejects prices above the maximum', () {
      expect(
        priceError(ProductDraft.maxPrice + 1),
        ProductDraftError.priceTooHigh,
      );
    });
  });

  group('image URL', () {
    ProductDraftError? imageError(String image) =>
        _valid.copyWith(image: image).validate()[ProductField.image];

    test('accepts http(s) URLs with a host, or nothing', () {
      expect(imageError(''), isNull);
      expect(imageError('https://cdn.example.com/a.webp'), isNull);
      expect(imageError('http://example.com/a.png'), isNull);
    });

    test('rejects anything else', () {
      for (final url in [
        'example.com/a.png',
        'ftp://example.com/a.png',
        'javascript:alert(1)',
        'https://',
        'not a url',
      ]) {
        expect(imageError(url), ProductDraftError.imageUrlInvalid, reason: url);
      }
    });
  });

  test(
    'normalizing trims text, collapses category spaces, rounds to cents',
    () {
      const messy = ProductDraft(
        title: '  Steel Watch ',
        category: ' Smart   Watches ',
        price: 19.999,
        description: ' Strong. ',
        image: ' https://x.io/a.png ',
      );

      expect(
        messy.normalized(),
        const ProductDraft(
          title: 'Steel Watch',
          category: 'Smart Watches',
          price: 20,
          description: 'Strong.',
          image: 'https://x.io/a.png',
        ),
      );
    },
  );

  test('fromProduct copies the editable fields', () {
    final product = buildProduct();

    expect(
      ProductDraft.fromProduct(product),
      ProductDraft(
        title: product.title,
        category: product.category,
        price: product.price,
        description: product.description,
        image: product.image,
      ),
    );
  });

  test('copyWith can clear the price', () {
    expect(_valid.copyWith(price: () => null).price, isNull);
    expect(_valid.copyWith(title: 'X').price, 289);
  });

  test('every error belongs to the field it describes', () {
    for (final error in ProductDraftError.values) {
      expect(
        error.name.toLowerCase(),
        startsWith(
          error.field == ProductField.image ? 'imageurl' : error.field.name,
        ),
      );
    }
  });
}
