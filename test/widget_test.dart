import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_demo/main.dart';
import 'package:project_demo/view/authentication/login_screen.dart';
import 'package:project_demo/view/splash_screen.dart';

void main() {
  testWidgets('SplashScreen renders and navigates to LoginScreen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byIcon(Icons.rocket_launch_rounded), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
