import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unirate/core/error/exceptions.dart';
import 'package:unirate/core/error/failures.dart';
import 'package:unirate/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:unirate/features/auth/domain/entities/user_entity.dart';
import 'package:unirate/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote);
  final AuthRemoteDataSource _remote;

  @override
  Stream<User?> get authStateChanges => _remote.authStateChanges;

  @override
  Future<Either<Failure, UserEntity>> signInWithEmail({
    required String email,
    required String password,
  }) => _guard(() => _remote.signInWithEmail(email: email, password: password));

  @override
  Future<Either<Failure, UserEntity>> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) => _guard(() => _remote.signUpWithEmail(email: email, password: password, displayName: displayName));

  @override
  Future<Either<Failure, UserEntity>> signInWithGoogle() =>
      _guard(() => _remote.signInWithGoogle());

  @override
  Future<Either<Failure, void>> signOut() => _guard(_remote.signOut);

  @override
  Future<Either<Failure, void>> resetPassword(String email) =>
      _guard(() => _remote.resetPassword(email));

  @override
  Future<Either<Failure, void>> deleteAccount() => _guard(_remote.deleteAccount);

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on NetworkException {
      return const Left(NetworkFailure());
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}

final authRepositoryImplProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(authRemoteDataSourceProvider));
});
