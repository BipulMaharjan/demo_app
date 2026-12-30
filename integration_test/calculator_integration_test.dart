import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:project_demo/calculator_screen.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group("calculator screen test", () {
    testWidgets(
      'GIVEN calculator screen '
      'WHEN user enters two numbers and presses Add '
      'THEN the sum is displayed in text',


      (WidgetTester tester) async {
        // GIVEN
        IntegrationTestWidgetsFlutterBinding.ensureInitialized();
        await tester.pumpWidget(
          const MaterialApp(
            home: Calculator(),
          ),
        );

        // WHEN
        await tester.enterText(find.byKey(const Key('firstNumberField')), "10");
        await Future.delayed(const Duration(seconds: 2));

        await tester.enterText(
            find.byKey(const Key('secondNumberField')), "20");
        await Future.delayed(const Duration(seconds: 2));

        await tester.tap(find.byKey(const Key('addButton')));
        await tester.pump();

        // THEN
        expect(find.text('Result: 30'), findsOneWidget);
      },
    );
  });
}
