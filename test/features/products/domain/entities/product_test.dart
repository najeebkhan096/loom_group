import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/product_fixtures.dart';

void main() {
  group('Product', () {
    test('supports value equality', () {
      expect(buildProduct(), equals(buildProduct()));
      expect(buildProduct().hashCode, buildProduct().hashCode);
    });

    test('products differing in any field are not equal', () {
      expect(buildProduct(), isNot(equals(buildProduct(id: 2))));
      expect(buildProduct(), isNot(equals(buildProduct(price: 1))));
      expect(buildProduct(), isNot(equals(buildProduct(reviewCount: 1))));
    });

    group('hasDescription', () {
      test('is true when description has content', () {
        expect(buildProduct(description: 'Soft merino').hasDescription, isTrue);
      });

      test('is false when description is empty', () {
        expect(buildProduct(description: '').hasDescription, isFalse);
      });
    });

    group('hasImage', () {
      test('is true when an image URL is present', () {
        expect(buildProduct().hasImage, isTrue);
      });

      test('is false when the image URL is empty', () {
        expect(buildProduct(image: '').hasImage, isFalse);
      });
    });

    group('hasReviews', () {
      test('is true when at least one review exists', () {
        expect(buildProduct(reviewCount: 1).hasReviews, isTrue);
      });

      test('is false with zero reviews, even if a rating is set', () {
        expect(buildProduct(rating: 4, reviewCount: 0).hasReviews, isFalse);
      });
    });
  });
}
