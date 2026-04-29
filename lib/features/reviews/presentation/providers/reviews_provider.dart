import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unirate/features/reviews/domain/entities/review_entity.dart';
import 'package:unirate/features/reviews/domain/repositories/reviews_repository.dart';

/// Real-time stream of reviews for a specific teacher.
final reviewsStreamProvider = StreamProvider.autoDispose
    .family<List<ReviewEntity>, String>((ref, teacherId) {
  return ref.watch(reviewsRepositoryProvider).watchReviews(teacherId);
});

/// Real-time stream of all reviews written by the given user.
final userReviewsStreamProvider = StreamProvider.autoDispose
    .family<List<ReviewEntity>, String>((ref, authorUid) {
  return ref.watch(reviewsRepositoryProvider).watchUserReviews(authorUid);
});

/// Form state for submitting a new review.
class AddReviewNotifier extends StateNotifier<AsyncValue<void>> {
  AddReviewNotifier(this._repo) : super(const AsyncData(null));

  final ReviewsRepository _repo;

  Future<bool> submitReview({
    required String teacherId,
    required String authorUid,
    required String authorName,
    required double qualityRating,
    required double difficultyRating,
    required String comment,
    String? courseName,
    String? semester,
    bool isAnonymous = false,
  }) async {
    state = const AsyncLoading();

    final review = ReviewEntity(
      id: '',
      teacherId: teacherId,
      authorUid: authorUid,
      authorName: authorName,
      qualityRating: qualityRating,
      difficultyRating: difficultyRating,
      comment: comment,
      createdAt: DateTime.now(),
      courseName: courseName,
      semester: semester,
      isAnonymous: isAnonymous,
    );

    final result = await _repo.addReview(review);
    return result.fold(
      (f) {
        state = AsyncError(f.message, StackTrace.current);
        return false;
      },
      (_) {
        state = const AsyncData(null);
        return true;
      },
    );
  }
}

final addReviewNotifierProvider =
    StateNotifierProvider.autoDispose<AddReviewNotifier, AsyncValue<void>>((ref) {
  return AddReviewNotifier(ref.watch(reviewsRepositoryProvider));
});
