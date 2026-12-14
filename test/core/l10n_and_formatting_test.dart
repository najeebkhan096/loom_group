import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/l10n/failure_messages.dart';
import 'package:loom_group/core/theme/app_spacing.dart';
import 'package:loom_group/core/utils/price_formatter.dart';

import '../helpers/pump_app.dart';

void main() {
  group('PriceFormatter', () {
    test('formats US dollars with two decimals and grouping', () {
      expect(PriceFormatter.format(289), r'$289.00');
      expect(PriceFormatter.format(1289.5), r'$1,289.50');
      expect(PriceFormatter.format(0), r'$0.00');
    });
  });

  group('FailureMessage', () {
    const failures = <Failure>[
      DataLoadFailure('socket closed at 0x1f'),
      DataFormatFailure('Unexpected token } at 42'),
      ProductNotFoundFailure(9),
      UnexpectedFailure('NullPointer in Foo.bar'),
    ];

    test('gives every failure type its own friendly message', () {
      final messages = failures.map((f) => f.message(testL10n)).toList();

      expect(messages.every((m) => m.isNotEmpty), isTrue);
      expect(messages.toSet(), hasLength(failures.length));
    });

    test('never exposes technical details', () {
      for (final failure in failures) {
        expect(
          failure.message(testL10n),
          isNot(contains(failure.debugMessage ?? '\u0000')),
        );
      }
    });
  });

  group('AppBreakpoints.gridColumns', () {
    test('uses 2 columns on phones, 3 on large phones, 4 on tablets', () {
      expect(AppBreakpoints.gridColumns(320), 2);
      expect(AppBreakpoints.gridColumns(430), 2);
      expect(AppBreakpoints.gridColumns(600), 3);
      expect(AppBreakpoints.gridColumns(899), 3);
      expect(AppBreakpoints.gridColumns(1024), 4);
    });
  });

  group('plural strings', () {
    test('product and review counts read naturally', () {
      expect(testL10n.productCount(0), 'No items');
      expect(testL10n.productCount(1), '1 item');
      expect(testL10n.productCount(20), '20 items');
      expect(testL10n.reviewCount(1), '1 review');
      expect(testL10n.reviewCount(312), '312 reviews');
    });
  });
}
