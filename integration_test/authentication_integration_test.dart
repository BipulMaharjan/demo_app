import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:project_demo/repository/product_repo.dart';
import 'package:project_demo/repository/product_repo_impl.dart';
import 'package:project_demo/repository/user_repo.dart';
import 'package:project_demo/repository/user_repo_impl.dart';
import 'package:project_demo/view/authentication/login_screen.dart';
import 'package:project_demo/view/dashboard/dashboard_screen.dart';
import 'package:project_demo/viewmodel/product_view_model.dart';
import 'package:project_demo/viewmodel/user_view_model.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget buildTestApp({
    required MockFirebaseAuth mockAuth,
    required FakeFirebaseFirestore fakeFirestore,
  }) {
    return MultiProvider(
      providers: [
        Provider<UserRepo>(
          create: (_) => UserRepoImpl(
            firebaseAuth: mockAuth,
            db: fakeFirestore,
          ),
        ),
        ChangeNotifierProvider<UserViewModel>(
          create: (context) => UserViewModel(
            userRepo: context.read<UserRepo>(),
          ),
        ),
        Provider<ProductRepo>(
          create: (_) => ProductRepoImpl(firestore: fakeFirestore),
        ),
        ChangeNotifierProvider<ProductViewModel>(
          create: (context) => ProductViewModel(
            productRepo: context.read<ProductRepo>(),
          ),
        ),
      ],
      child: const MaterialApp(
        home: LoginScreen(),
      ),
    );
  }

  group("login register flow test", () {
    testWidgets(
      'GIVEN login screen '
      'WHEN user enters email and password and taps Sign In '
      'THEN dashboard screen is shown',
      (WidgetTester tester) async {
        final mockAuth = MockFirebaseAuth(
          mockUser: MockUser(
            uid: 'user-123',
            email: 'test@gmail.com',
            displayName: 'Test User',
          ),
        );
        final fakeFirestore = FakeFirebaseFirestore();

        await tester.pumpWidget(
          buildTestApp(
            mockAuth: mockAuth,
            fakeFirestore: fakeFirestore,
          ),
        );
        await tester.pumpAndSettle();

        // Enter login credentials using keys
        await tester.enterText(
          find.byKey(const Key("loginEmail")),
          "test@gmail.com",
        );
        await Future.delayed(const Duration(seconds: 4));

        await tester.enterText(
          find.byKey(const Key("loginPassword")),
          "password123",
        );
        await Future.delayed(const Duration(seconds: 4));

        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();

        final loginButton = find.byKey(const Key("btnLogin"));
        await tester.ensureVisible(loginButton);
        await tester.tap(loginButton);
        await tester.pumpAndSettle();
        await Future.delayed(const Duration(seconds: 4));

        expect(find.byType(DashboardScreen), findsOneWidget);
      },
    );

    testWidgets(
      'GIVEN login screen '
      'WHEN user registers a new account and then logs in '
      'THEN dashboard screen is shown',
      (WidgetTester tester) async {
        // Fake Firebase so no real accounts are created
        final mockAuth = MockFirebaseAuth();
        final fakeFirestore = FakeFirebaseFirestore();

        await tester.pumpWidget(
          buildTestApp(
            mockAuth: mockAuth,
            fakeFirestore: fakeFirestore,
          ),
        );
        await tester.pumpAndSettle();

        // Go to register screen
        final goToRegisterBtn = find.byKey(const Key("btnGoToRegister"));
        await tester.ensureVisible(goToRegisterBtn);
        await tester.tap(goToRegisterBtn);
        await tester.pumpAndSettle();
        await Future.delayed(const Duration(seconds: 4));

        // Fill register form using keys
        await tester.enterText(find.byKey(const Key("registerName")), "Sita");
        await Future.delayed(const Duration(seconds: 4));

        await tester.enterText(
          find.byKey(const Key("registerEmail")),
          "sita@gmail.com",
        );
        await Future.delayed(const Duration(seconds: 4));

        await tester.enterText(
          find.byKey(const Key("registerPassword")),
          "sita12345",
        );
        await Future.delayed(const Duration(seconds: 4));

        await tester.enterText(
          find.byKey(const Key("registerConfirmPassword")),
          "sita12345",
        );
        await Future.delayed(const Duration(seconds: 4));

        // Close keyboard, then press register
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();

        final registerBtn = find.byKey(const Key("btnRegister"));
        await tester.ensureVisible(registerBtn);
        await tester.tap(registerBtn);
        await tester.pumpAndSettle();
        await Future.delayed(const Duration(seconds: 4));

        // Verify user was saved to fake Firestore
        final users = await fakeFirestore.collection('user').get();
        expect(users.docs.length, 1);
        expect(users.docs.first['email'], 'sita@gmail.com');

        // Back on login screen, now login using keys
        await tester.enterText(
          find.byKey(const Key("loginEmail")),
          "sita@gmail.com",
        );
        await Future.delayed(const Duration(seconds: 4));

        await tester.enterText(
          find.byKey(const Key("loginPassword")),
          "sita12345",
        );
        await Future.delayed(const Duration(seconds: 4));

        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();

        final loginBtn = find.byKey(const Key("btnLogin"));
        await tester.ensureVisible(loginBtn);
        await tester.tap(loginBtn);
        await tester.pumpAndSettle();
        await Future.delayed(const Duration(seconds: 4));

        expect(find.byType(DashboardScreen), findsOneWidget);
      },
    );
  });
}
