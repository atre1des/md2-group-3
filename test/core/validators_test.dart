import 'package:flutter_test/flutter_test.dart';
import 'package:unirate/core/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('returns null for valid email', () {
      expect(Validators.email('user@example.com'), isNull);
    });

    test('returns error for empty input', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email(null), isNotNull);
    });

    test('returns error for malformed email', () {
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email('missing@domain'), isNotNull);
    });
  });

  group('Validators.password', () {
    test('returns null for valid password', () {
      expect(Validators.password('securePass1'), isNull);
    });

    test('returns error for short password', () {
      expect(Validators.password('short'), isNotNull);
    });

    test('returns error for empty password', () {
      expect(Validators.password(''), isNotNull);
      expect(Validators.password(null), isNotNull);
    });
  });

  group('Validators.rating', () {
    test('returns null for valid ratings', () {
      expect(Validators.rating(1), isNull);
      expect(Validators.rating(3.5), isNull);
      expect(Validators.rating(5), isNull);
    });

    test('returns error for out-of-range rating', () {
      expect(Validators.rating(0), isNotNull);
      expect(Validators.rating(6), isNotNull);
      expect(Validators.rating(null), isNotNull);
    });
  });

  group('Validators.required', () {
    test('returns null for non-empty string', () {
      expect(Validators.required('hello'), isNull);
    });

    test('returns error for blank string', () {
      expect(Validators.required('   '), isNotNull);
      expect(Validators.required(null), isNotNull);
    });
  });
}
