import 'package:flutter_test/flutter_test.dart';
import 'package:examen/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const FinanzApp());
    expect(find.byType(FinanzApp), findsOneWidget);
  });
}
