import 'package:flutter_test/flutter_test.dart';
import 'package:pinesphere_erp/main.dart';

void main() {
  testWidgets(
    'Pinesphere ERP app loads login screen',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const PinesphereErpApp(),
      );

      expect(
        find.text('ScholarHub'),
        findsOneWidget,
      );

      expect(
        find.text('AI Powered Learning Platform'),
        findsOneWidget,
      );

      expect(
        find.text('Login'),
        findsOneWidget,
      );
    },
  );
}