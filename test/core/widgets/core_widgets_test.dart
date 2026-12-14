import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/widgets/app_search_bar.dart';
import 'package:loom_group/core/widgets/circle_icon_button.dart';
import 'package:loom_group/core/widgets/state_view.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('AppSearchBar', () {
    late TextEditingController controller;
    late List<String> changes;
    late int clears;

    setUp(() {
      controller = TextEditingController();
      changes = [];
      clears = 0;
    });

    tearDown(() => controller.dispose());

    Future<void> pumpSearchBar(WidgetTester tester) => tester.pumpApp(
      AppSearchBar(
        controller: controller,
        hintText: 'Search products',
        clearTooltip: 'Clear search',
        onChanged: changes.add,
        onCleared: () => clears++,
      ),
    );

    testWidgets('shows the hint and no clear button when empty', (
      tester,
    ) async {
      await pumpSearchBar(tester);

      expect(find.text('Search products'), findsOneWidget);
      expect(find.byTooltip('Clear search'), findsNothing);
    });

    testWidgets('reports typing and reveals the clear button', (tester) async {
      await pumpSearchBar(tester);

      await tester.enterText(find.byType(TextField), 'watch');
      await tester.pump();

      expect(changes, ['watch']);
      expect(find.byTooltip('Clear search'), findsOneWidget);
    });

    testWidgets('clear empties the field and reports it', (tester) async {
      await pumpSearchBar(tester);
      await tester.enterText(find.byType(TextField), 'watch');
      await tester.pump();

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pump();

      expect(controller.text, isEmpty);
      expect(clears, 1);
      expect(find.byTooltip('Clear search'), findsNothing);
    });

    testWidgets('reflects text cleared by the parent', (tester) async {
      await pumpSearchBar(tester);
      await tester.enterText(find.byType(TextField), 'bag');
      await tester.pump();

      controller.clear();
      await tester.pump();

      expect(find.byTooltip('Clear search'), findsNothing);
    });
  });

  group('StateView', () {
    testWidgets('shows title, message and a working action', (tester) async {
      var taps = 0;
      await tester.pumpApp(
        StateView(
          icon: Icons.error_outline_rounded,
          title: 'Couldn’t load products',
          message: 'Please try again.',
          actionLabel: 'Try again',
          onAction: () => taps++,
          tone: StateViewTone.error,
        ),
      );

      expect(find.text('Couldn’t load products'), findsOneWidget);
      expect(find.text('Please try again.'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Try again'));
      expect(taps, 1);
    });

    testWidgets('neutral tone uses an outlined action', (tester) async {
      await tester.pumpApp(
        StateView(
          icon: Icons.search_off_rounded,
          title: 'No matches',
          actionLabel: 'Clear filters',
          onAction: () {},
        ),
      );

      expect(find.widgetWithText(OutlinedButton, 'Clear filters'), findsOne);
    });

    testWidgets('renders without a message or action', (tester) async {
      await tester.pumpApp(
        const StateView(icon: Icons.inbox_outlined, title: 'No products yet'),
      );

      expect(find.text('No products yet'), findsOneWidget);
      expect(find.byType(ButtonStyleButton), findsNothing);
    });
  });

  group('CircleIconButton', () {
    testWidgets('has a 44px target, a tooltip and calls back', (tester) async {
      var taps = 0;
      await tester.pumpApp(
        Center(
          child: CircleIconButton(
            icon: Icons.arrow_back_rounded,
            tooltip: 'Back',
            onPressed: () => taps++,
          ),
        ),
      );

      final size = tester.getSize(find.byType(IconButton));
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));

      await tester.tap(find.byTooltip('Back'));
      expect(taps, 1);
    });
  });
}
