import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unirate/shared/widgets/app_empty.dart';

void main() {
  group('AppEmpty', () {
    testWidgets('shows title and subtitle', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppEmpty(
              title: 'No data',
              subtitle: 'Try again later.',
            ),
          ),
        ),
      );
      expect(find.text('No data'), findsOneWidget);
      expect(find.text('Try again later.'), findsOneWidget);
    });

    testWidgets('shows action button when action provided', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppEmpty(
              title: 'Empty',
              action: () => tapped = true,
              actionLabel: 'Refresh',
            ),
          ),
        ),
      );
      expect(find.text('Refresh'), findsOneWidget);
      await tester.tap(find.text('Refresh'));
      expect(tapped, isTrue);
    });

    testWidgets('hides action button when action is null', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: AppEmpty(title: 'Nothing here')),
        ),
      );
      expect(find.byType(ElevatedButton), findsNothing);
    });
  });
}
