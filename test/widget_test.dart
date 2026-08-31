import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:plantpulse_app/src/app.dart';

void main() {
  testWidgets('PlantPulse app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: PlantPulseApp()));

    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
  });
}
