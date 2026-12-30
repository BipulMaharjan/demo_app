import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_demo/calculator_screen.dart';

void main() {
  group("CalculatorScreen Widget Tests", () {
    testWidgets(
      "GIVEN initial Calculator screen, THEN displays two input fields, add button, and default Result: 0 output",
      (WidgetTester tester) async {
        // GIVEN
        await tester.pumpWidget(
          const MaterialApp(
            home: Calculator(),
          ),
        );

        // THEN
        expect(find.text("Calculator"), findsOneWidget);
        expect(find.text("First Number"), findsOneWidget);
        expect(find.text("Second Number"), findsOneWidget);
        expect(find.text("Add"), findsOneWidget);
        expect(find.text("Result: 0"), findsOneWidget);
      },
    );

    testWidgets(
      "GIVEN two numbers in inputs, WHEN 'Add' button is pressed, THEN updates output with sum",
      (WidgetTester tester) async {
        // GIVEN
        await tester.pumpWidget(
          const MaterialApp(
            home: Calculator(),
          ),
        );

        final firstField = find.byKey(const Key('firstNumberField'));
        final secondField = find.byKey(const Key('secondNumberField'));
        final addButton = find.byKey(const Key('addButton'));

        // WHEN
        await tester.enterText(firstField, "10");
        await tester.enterText(secondField, "5");
        await tester.tap(addButton);
        await tester.pump();

        // THEN
        expect(find.text("Result: 15"), findsOneWidget);
      },
    );

    testWidgets(
      "GIVEN negative numbers in inputs, WHEN 'Add' button is pressed, THEN updates output with correct sum",
      (WidgetTester tester) async {
        // GIVEN
        await tester.pumpWidget(
          const MaterialApp(
            home: Calculator(),
          ),
        );

        final firstField = find.byKey(const Key('firstNumberField'));
        final secondField = find.byKey(const Key('secondNumberField'));
        final addButton = find.byKey(const Key('addButton'));

        // WHEN
        await tester.enterText(firstField, "25");
        await tester.enterText(secondField, "-10");
        await tester.tap(addButton);
        await tester.pump();

        // THEN
        expect(find.text("Result: 15"), findsOneWidget);
      },
    );
  });
}
