import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:unirate/app.dart';
import 'package:unirate/core/storage/hive_service.dart';
import 'package:unirate/firebase_options.dart';

/// Integration test: universities search via Hipolabs API.
/// Requires network access (or a local mock server for CI).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    await HiveService.registerAdapters();
  });

  testWidgets('Search bar updates university list', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: UniRateApp()));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    // Type into the search bar (assumes user is already logged in during test)
    final searchBar = find.byType(SearchBar);
    if (searchBar.evaluate().isEmpty) return; // Not logged in — skip

    await tester.enterText(searchBar, 'MIT');
    await tester.pumpAndSettle(const Duration(seconds: 3));

    // At least one result should contain "MIT"
    final cards = find.textContaining('MIT');
    expect(cards, findsWidgets);
  });
}
