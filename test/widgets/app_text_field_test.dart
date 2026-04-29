import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unirate/shared/widgets/app_text_field.dart';

void main() {
  group('AppTextField', () {
    testWidgets('shows label', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: AppTextField(label: 'Email')),
        ),
      );
      expect(find.text('Email'), findsOneWidget);
    });

    testWidgets('shows toggle icon for obscure field', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: AppTextField(label: 'Password', obscureText: true)),
        ),
      );
      expect(find.byIcon(Icons.visibility_off), findsOneWidget);
    });

    testWidgets('toggles password visibility on tap', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: AppTextField(label: 'Password', obscureText: true)),
        ),
      );

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.obscureText, isTrue);

      await tester.tap(find.byType(IconButton));
      await tester.pump();

      final updated = tester.widget<TextField>(find.byType(TextField));
      expect(updated.obscureText, isFalse);
    });

    testWidgets('calls validator on form submit', (tester) async {
      final formKey = GlobalKey<FormState>();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              key: formKey,
              child: AppTextField(
                label: 'Required',
                validator: (v) => v == null || v.isEmpty ? 'Required field' : null,
              ),
            ),
          ),
        ),
      );

      formKey.currentState!.validate();
      await tester.pump();
      expect(find.text('Required field'), findsOneWidget);
    });
  });
}
