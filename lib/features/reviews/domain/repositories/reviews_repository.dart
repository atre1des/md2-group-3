import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unirate/core/error/failures.dart';
import 'package:unirate/features/reviews/data/repositories/reviews_repository_impl.dart';
import 'package:unirate/features/reviews/domain/entities/review_entity.dart';

abstract interface class ReviewsRepository {
  /// Real-time stream of reviews for a teacher.
  Stream<List<ReviewEntity>> watchReviews(String teacherId);

  /// Real-time stream of all reviews written by a specific user.
  Stream<List<ReviewEntity>> watchUserReviews(String authorUid);

  /// Adds a review AND atomically updates teacher's aggregate rating via transaction.
  Future<Either<Failure, ReviewEntity>> addReview(ReviewEntity review);

  Future<Either<Failure, void>> deleteReview({
    required String reviewId,
    required String teacherId,
    required double rating,
  });
}

final reviewsRepositoryProvider = Provider<ReviewsRepository>((ref) {
  return ref.watch(reviewsRepositoryImplProvider);
});
