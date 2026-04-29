import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:unirate/core/error/exceptions.dart';
import 'package:unirate/core/error/failures.dart';
import 'package:unirate/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:unirate/features/auth/data/models/user_model.dart';
import 'package:unirate/features/auth/data/repositories/auth_repository_impl.dart';

class MockAuthRemote extends Mock implements AuthRemoteDataSource {}

void main() {
  late MockAuthRemote mockRemote;
  late AuthRepositoryImpl repo;

  const tUser = UserModel(
    uid: 'uid123',
    email: 'test@example.com',
    displayName: 'Test User',
  );

  setUp(() {
    mockRemote = MockAuthRemote();
    repo = AuthRepositoryImpl(mockRemote);
  });

  group('signInWithEmail', () {
    test('returns UserEntity on success', () async {
      when(() => mockRemote.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
          .thenAnswer((_) async => tUser);

      final result = await repo.signInWithEmail(email: 'test@example.com', password: 'password123');

      expect(result, isA<Right>());
      result.fold(
        (_) => fail('Expected Right'),
        (u) => expect(u.email, 'test@example.com'),
      );
    });

    test('returns AuthFailure on AuthException', () async {
      when(() => mockRemote.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
          .thenThrow(const AuthException('Invalid credentials'));

      final result = await repo.signInWithEmail(email: 'x@x.com', password: 'wrong');

      expect(result, isA<Left>());
      result.fold(
        (f) => expect(f, isA<AuthFailure>()),
        (_) => fail('Expected Left'),
      );
    });

    test('returns NetworkFailure when offline', () async {
      when(() => mockRemote.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
          .thenThrow(const NetworkException());

      final result = await repo.signInWithEmail(email: 'x@x.com', password: 'pass');

      result.fold(
        (f) => expect(f, isA<NetworkFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });

  group('signOut', () {
    test('returns Right on success', () async {
      when(() => mockRemote.signOut()).thenAnswer((_) async {});

      final result = await repo.signOut();

      expect(result, isA<Right>());
    });
  });
}
