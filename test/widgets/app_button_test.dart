import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unirate/shared/widgets/app_button.dart';

void main() {
  group('AppButton', () {
    testWidgets('displays label text', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppButton(label: 'Click me', onPressed: () {}),
          ),
        ),
      );
      expect(find.text('Click me'), findsOneWidget);
    });

    testWidgets('shows loading indicator when isLoading=true', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppButton(label: 'Loading', onPressed: () {}, isLoading: true),
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading'), findsNothing);
    });

    testWidgets('fires onPressed when tapped', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppButton(label: 'Tap', onPressed: () => tapped = true),
          ),
        ),
      );
      await tester.tap(find.text('Tap'));
      expect(tapped, isTrue);
    });

    testWidgets('is disabled when onPressed is null', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppButton(label: 'Disabled', onPressed: null),
          ),
        ),
      );
      final elevatedBtn = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
      expect(elevatedBtn.onPressed, isNull);
    });
  });
}
