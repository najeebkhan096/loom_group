import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/features/catalogue_admin/domain/entities/draft_image.dart';
import 'package:loom_group/features/catalogue_admin/domain/entities/product_draft.dart';

import '../../../helpers/fake_admin_backend.dart';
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

  group('photos', () {
    ProductDraftError? photoError(List<DraftImage> images) =>
        _valid.copyWith(images: images).validate()[ProductField.images];

    test('are optional', () {
      expect(photoError(const []), isNull);
    });

    test('accept stored photos and picked JPEG, PNG and WebP files', () {
      expect(
        photoError([
          const StoredImage('https://x.io/a.png'),
          pickedPhoto('a.jpg'),
          pickedPhoto('b.png', contentType: 'image/png'),
          pickedPhoto('c.webp', contentType: 'image/webp'),
        ]),
        isNull,
      );
    });

    test('are limited to ${ProductDraft.maxImages}', () {
      final images = [
        for (var i = 0; i <= ProductDraft.maxImages; i++)
          StoredImage('https://x.io/$i.png'),
      ];

      expect(photoError(images), ProductDraftError.tooManyImages);
    });

    test('reject unsupported formats and oversized files', () {
      expect(
        photoError([pickedPhoto('a.gif', contentType: 'image/gif')]),
        ProductDraftError.imageTypeUnsupported,
      );
      expect(
        photoError([pickedPhoto('a.jpg', size: PickedImage.maxBytes + 1)]),
        ProductDraftError.imageTooLarge,
      );
      expect(pickedPhoto('a.jpg', size: PickedImage.maxBytes).problem, isNull);
    });

    test('list stored URLs and pending uploads apart, in order', () {
      final picked = pickedPhoto('new.jpg');
      final draft = _valid.copyWith(
        images: [
          const StoredImage('https://x.io/1.png'),
          picked,
          const StoredImage('https://x.io/2.png'),
        ],
      );

      expect(draft.imageUrls, ['https://x.io/1.png', 'https://x.io/2.png']);
      expect(draft.pendingUploads, [picked]);
      expect(draft.hasPendingUploads, isTrue);
      expect(draft.remainingImageSlots, ProductDraft.maxImages - 3);
    });

    test('guess a MIME type from the file name', () {
      expect(PickedImage.contentTypeOf('A.JPEG'), 'image/jpeg');
      expect(PickedImage.contentTypeOf('a.webp'), 'image/webp');
      expect(PickedImage.contentTypeOf('notes'), '');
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
        images: [
          StoredImage('https://x.io/a.png'),
          StoredImage('https://x.io/a.png'),
        ],
      );

      expect(
        messy.normalized(),
        const ProductDraft(
          title: 'Steel Watch',
          category: 'Smart Watches',
          price: 20,
          description: 'Strong.',
          images: [StoredImage('https://x.io/a.png')],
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
        images: [for (final url in product.images) StoredImage(url)],
      ),
    );
  });

  test('copyWith can clear the price', () {
    expect(_valid.copyWith(price: () => null).price, isNull);
    expect(_valid.copyWith(title: 'X').price, 289);
  });

  test('every error belongs to the field it describes', () {
    for (final error in ProductDraftError.values) {
      final name = error.name.toLowerCase();
      if (error.field == ProductField.images) {
        expect(name, contains('image'));
      } else {
        expect(name, startsWith(error.field.name));
      }
    }
  });
}
