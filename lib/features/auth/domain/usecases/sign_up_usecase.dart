import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unirate/core/error/failures.dart';
import 'package:unirate/features/auth/domain/entities/user_entity.dart';
import 'package:unirate/features/auth/domain/repositories/auth_repository.dart';

class SignUpParams {
  const SignUpParams({
    required this.email,
    required this.password,
    required this.displayName,
  });
  final String email;
  final String password;
  final String displayName;
}

class SignUpUseCase {
  const SignUpUseCase(this._repo);
  final AuthRepository _repo;

  Future<Either<Failure, UserEntity>> call(SignUpParams params) =>
      _repo.signUpWithEmail(
        email: params.email,
        password: params.password,
        displayName: params.displayName,
      );
}

final signUpUseCaseProvider = Provider<SignUpUseCase>((ref) {
  return SignUpUseCase(ref.watch(authRepositoryProvider));
});
