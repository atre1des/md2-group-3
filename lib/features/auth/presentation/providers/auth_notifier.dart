import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unirate/features/auth/domain/entities/user_entity.dart';
import 'package:unirate/features/auth/domain/repositories/auth_repository.dart';
import 'package:unirate/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:unirate/features/auth/domain/usecases/sign_up_usecase.dart';

/// Holds transient form state (loading / error) for auth screens.
/// The actual auth state lives in [authStateChangesProvider].
class AuthNotifier extends StateNotifier<AsyncValue<void>> {
  AuthNotifier(this._signIn, this._signUp, this._repo) : super(const AsyncData(null));

  final SignInUseCase _signIn;
  final SignUpUseCase _signUp;
  final AuthRepository _repo;

  Future<void> signIn(String email, String password) async {
    state = const AsyncLoading();
    final result = await _signIn(SignInParams(email: email, password: password));
    state = result.fold(
      (failure) => AsyncError(failure.message, StackTrace.current),
      (_) => const AsyncData(null),
    );
  }

  Future<void> signUp(String email, String password, String name) async {
    state = const AsyncLoading();
    final result = await _signUp(SignUpParams(email: email, password: password, displayName: name));
    state = result.fold(
      (failure) => AsyncError(failure.message, StackTrace.current),
      (_) => const AsyncData(null),
    );
  }

  Future<void> signInWithGoogle() async {
    state = const AsyncLoading();
    final result = await _repo.signInWithGoogle();
    state = result.fold(
      (failure) => AsyncError(failure.message, StackTrace.current),
      (_) => const AsyncData(null),
    );
  }

  Future<void> signOut() async {
    await _repo.signOut();
    state = const AsyncData(null);
  }

  Future<void> resetPassword(String email) async {
    state = const AsyncLoading();
    final result = await _repo.resetPassword(email);
    state = result.fold(
      (failure) => AsyncError(failure.message, StackTrace.current),
      (_) => const AsyncData(null),
    );
  }

  void clearError() {
    if (state is AsyncError) state = const AsyncData(null);
  }
}

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AsyncValue<void>>((ref) {
  return AuthNotifier(
    ref.watch(signInUseCaseProvider),
    ref.watch(signUpUseCaseProvider),
    ref.watch(authRepositoryProvider),
  );
});

/// Derives the currently signed-in user entity from Firestore auth state.
final currentUserProvider = Provider<UserEntity?>((ref) {
  final firebaseUser = ref.watch(authStateChangesProvider).valueOrNull;
  if (firebaseUser == null) return null;
  return UserEntity(
    uid: firebaseUser.uid,
    email: firebaseUser.email ?? '',
    displayName: firebaseUser.displayName,
    photoUrl: firebaseUser.photoURL,
  );
});
