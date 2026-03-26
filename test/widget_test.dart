import 'package:flutter_test/flutter_test.dart';
import 'package:expense_manager/main.dart';

void main() {
  testWidgets('App starts correctly', (WidgetTester tester) async {
    // Pass false to skip onboarding in tests
    await tester.pumpWidget(const ExpenseApp(showOnboarding: false));
    expect(find.text('Mes Finances'), findsOneWidget);
  });
}
