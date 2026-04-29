import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unirate/shared/widgets/app_error.dart';

void main() {
  group('AppError', () {
    testWidgets('displays error message', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppError(message: 'Something went wrong.'),
          ),
        ),
      );
      expect(find.text('Something went wrong.'), findsOneWidget);
    });

    testWidgets('shows Retry button when onRetry is provided', (tester) async {
      var retried = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppError(
              message: 'Failed',
              onRetry: () => retried = true,
            ),
          ),
        ),
      );
      expect(find.text('Retry'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      expect(retried, isTrue);
    });

    testWidgets('hides Retry button when onRetry is null', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: AppError(message: 'Error')),
        ),
      );
      expect(find.text('Retry'), findsNothing);
    });
  });
}
