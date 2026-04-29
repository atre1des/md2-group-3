import 'package:flutter_test/flutter_test.dart';
import 'package:unirate/core/utils/extensions.dart';

void main() {
  group('StringX.capitalize', () {
    test('capitalizes first letter', () {
      expect('hello'.capitalize, 'Hello');
    });

    test('handles empty string', () {
      expect(''.capitalize, '');
    });

    test('lowercases the rest', () {
      expect('HELLO'.capitalize, 'Hello');
    });
  });

  group('StringX.titleCase', () {
    test('capitalizes each word', () {
      expect('hello world'.titleCase, 'Hello World');
    });
  });

  group('DoubleX.ratingString', () {
    test('rounds to 1 decimal place', () {
      expect(4.16667.ratingString, '4.2');
      expect(3.0.ratingString, '3.0');
    });
  });

  group('DateTimeX.timeAgo', () {
    test('just now for recent times', () {
      final now = DateTime.now();
      expect(now.timeAgo, 'just now');
    });

    test('minutes ago', () {
      final past = DateTime.now().subtract(const Duration(minutes: 5));
      expect(past.timeAgo, '5m ago');
    });
  });
}
