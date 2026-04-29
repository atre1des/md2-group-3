import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unirate/shared/widgets/rating_bar_display.dart';

void main() {
  group('RatingBarDisplay', () {
    testWidgets('shows correct rating text', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: RatingBarDisplay(rating: 4.5, reviewCount: 12),
          ),
        ),
      );
      expect(find.text('4.5'), findsOneWidget);
      expect(find.text('(12)'), findsOneWidget);
    });

    testWidgets('hides label when showLabel=false', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: RatingBarDisplay(rating: 3.0, showLabel: false),
          ),
        ),
      );
      expect(find.text('3.0'), findsNothing);
    });
  });

  group('RatingBarInput', () {
    testWidgets('shows rating bar input', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RatingBarInput(onRatingUpdate: (_) {}),
          ),
        ),
      );
      expect(find.byType(RatingBar), findsOneWidget);
    });
  });
}
