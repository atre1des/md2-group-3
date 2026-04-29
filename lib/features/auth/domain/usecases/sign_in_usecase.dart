import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unirate/core/error/failures.dart';
import 'package:unirate/features/auth/domain/entities/user_entity.dart';
import 'package:unirate/features/auth/domain/repositories/auth_repository.dart';

class SignInParams {
  const SignInParams({required this.email, required this.password});
  final String email;
  final String password;
}

class SignInUseCase {
  const SignInUseCase(this._repo);
  final AuthRepository _repo;

  Future<Either<Failure, UserEntity>> call(SignInParams params) =>
      _repo.signInWithEmail(email: params.email, password: params.password);
}

final signInUseCaseProvider = Provider<SignInUseCase>((ref) {
  return SignInUseCase(ref.watch(authRepositoryProvider));
});
