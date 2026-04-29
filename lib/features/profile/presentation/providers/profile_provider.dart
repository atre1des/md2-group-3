import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unirate/features/auth/domain/repositories/auth_repository.dart';
import 'package:unirate/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:unirate/features/profile/domain/entities/user_profile_entity.dart';

/// Real-time stream of the signed-in user's profile from Firestore.
final userProfileProvider = StreamProvider<UserProfileEntity?>((ref) {
  final authState = ref.watch(authStateChangesProvider);
  final uid = authState.valueOrNull?.uid;
  if (uid == null) return Stream.value(null);
  return ref.watch(profileRemoteDataSourceProvider).watchProfile(uid);
});

/// Notifier that handles profile edits + photo upload.
class ProfileNotifier extends StateNotifier<AsyncValue<void>> {
  ProfileNotifier(this._remote) : super(const AsyncData(null));

  final ProfileRemoteDataSource _remote;

  Future<void> updateDisplayName(String uid, String name) =>
      _run(() => _remote.updateProfile(uid, {'displayName': name.trim()}));

  Future<void> updateUniversity(
    String uid, {
    String? universityName,
    bool isGraduated = false,
    int? enrollmentYear,
  }) =>
      _run(() => _remote.updateProfile(uid, {
            'universityName': universityName,
            'isGraduated': isGraduated,
            'enrollmentYear': enrollmentYear,
          }));

  Future<void> uploadPhoto(String uid, List<int> bytes, String ext) async {
    await _run(() async {
      final url = await _remote.uploadProfilePhoto(uid, bytes, ext);
      await _remote.updateProfile(uid, {'photoUrl': url});
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    state = const AsyncLoading();
    try {
      await action();
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}

final profileNotifierProvider =
    StateNotifierProvider<ProfileNotifier, AsyncValue<void>>((ref) {
  return ProfileNotifier(ref.watch(profileRemoteDataSourceProvider));
});
