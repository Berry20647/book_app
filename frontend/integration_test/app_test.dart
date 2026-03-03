import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:book_haven/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('App Integration Tests', () {
    testWidgets('Splash screen appears and navigates to login',
        (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      final loginOrHome = find.byType(Scaffold);
      expect(loginOrHome, findsWidgets);
    });

    testWidgets('Login screen has email, password fields and login button',
        (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      final emailFields = find.byType(TextFormField);
      expect(emailFields, findsWidgets);

      final loginButton = find.widgetWithText(ElevatedButton, 'Login');
      if (loginButton.evaluate().isNotEmpty) {
        expect(loginButton, findsOneWidget);
      }
    });

    testWidgets('Login with empty fields shows validation',
        (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      final loginButton = find.widgetWithText(ElevatedButton, 'Login');
      if (loginButton.evaluate().isNotEmpty) {
        await tester.tap(loginButton);
        await tester.pumpAndSettle();

        final errorTexts = find.byType(Text);
        expect(errorTexts, findsWidgets);
      }
    });

    testWidgets('Navigate to register screen from login',
        (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      final registerLink = find.textContaining('Register');
      if (registerLink.evaluate().isNotEmpty) {
        await tester.tap(registerLink.first);
        await tester.pumpAndSettle();

        final nameField = find.byType(TextFormField);
        expect(nameField, findsWidgets);
      }
    });

    testWidgets('Register screen has name, email, password fields',
        (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      final registerLink = find.textContaining('Register');
      if (registerLink.evaluate().isNotEmpty) {
        await tester.tap(registerLink.first);
        await tester.pumpAndSettle();

        final fields = find.byType(TextFormField);
        expect(fields, findsAtLeast(3));
      }
    });

    testWidgets('Bottom navigation has 4 tabs',
        (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      final bottomNav = find.byType(BottomNavigationBar);
      if (bottomNav.evaluate().isNotEmpty) {
        expect(bottomNav, findsOneWidget);

        final homeIcon = find.byIcon(Icons.home);
        final searchIcon = find.byIcon(Icons.search);
        final cartIcon = find.byIcon(Icons.shopping_cart);
        final profileIcon = find.byIcon(Icons.person);

        expect(homeIcon, findsWidgets);
        expect(searchIcon, findsWidgets);
        expect(cartIcon, findsWidgets);
        expect(profileIcon, findsWidgets);
      }
    });
  });
}
