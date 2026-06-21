import 'package:flutter_test/flutter_test.dart';
import 'package:keto_tracker/main.dart';

void main() {
  testWidgets('MyApp muestra Keto Tracker', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Keto Tracker'), findsOneWidget);
  });
}
