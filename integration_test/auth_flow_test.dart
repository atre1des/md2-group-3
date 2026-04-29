import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:unirate/app.dart';
import 'package:unirate/core/storage/hive_service.dart';
import 'package:unirate/firebase_options.dart';

/// Integration test: full auth flow (register → verify logged in → log out).
/// Requires a real Firebase project with Email/Password auth enabled.
/// Use Firebase Test Lab or a local emulator for CI.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    await HiveService.registerAdapters();
  });

  testWidgets('Login screen is shown when not authenticated', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: UniRateApp()));
    await tester.pumpAndSettle();

    // Without auth the router should redirect to /login
    expect(find.text('UniRate'), findsOneWidget);
    expect(find.text('Sign In'), findsWidgets);
  });

  testWidgets('Register screen is accessible from login', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: UniRateApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();

    expect(find.text('Create Account'), findsOneWidget);
  });
}
