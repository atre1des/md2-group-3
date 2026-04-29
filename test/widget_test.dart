// Smoke test — verifies shared widgets render without Firebase/Hive.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unirate/shared/widgets/app_button.dart';

void main() {
  testWidgets('AppButton smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppButton(label: 'Hello', onPressed: () {}),
        ),
      ),
    );
    expect(find.text('Hello'), findsOneWidget);
  });
}
