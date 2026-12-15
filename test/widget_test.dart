import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/app.dart';

import 'helpers/test_dependencies.dart';

void main() {
  testWidgets('LoomApp boots into the product listing', (tester) async {
    setUpRealDependencies();

    await tester.pumpWidget(const LoomApp());
    await tester.pumpAndSettle();

    expect(find.text('Loons Group'), findsOneWidget);
    expect(find.text('20 items'), findsOneWidget);
  });
}
