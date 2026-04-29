import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unirate/core/error/exceptions.dart';
import 'package:unirate/core/error/failures.dart';
import 'package:unirate/features/reviews/data/datasources/reviews_remote_datasource.dart';
import 'package:unirate/features/reviews/data/models/review_model.dart';
import 'package:unirate/features/reviews/domain/entities/review_entity.dart';
import 'package:unirate/features/reviews/domain/repositories/reviews_repository.dart';

class ReviewsRepositoryImpl implements ReviewsRepository {
  const ReviewsRepositoryImpl(this._remote);
  final ReviewsRemoteDataSource _remote;

  @override
  Stream<List<ReviewEntity>> watchReviews(String teacherId) =>
      _remote.watchReviews(teacherId).handleError((e) {
        throw FirebaseFailure(e is FirebaseDataException ? e.message : e.toString());
      });

  @override
  Stream<List<ReviewEntity>> watchUserReviews(String authorUid) =>
      _remote.watchUserReviews(authorUid).handleError((e) {
        throw FirebaseFailure(e is FirebaseDataException ? e.message : e.toString());
      });

  @override
  Future<Either<Failure, ReviewEntity>> addReview(ReviewEntity review) async {
    try {
      final model = ReviewModel.fromEntity(review);
      return Right(await _remote.addReview(model));
    } on FirebaseDataException catch (e) {
      return Left(FirebaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteReview({
    required String reviewId,
    required String teacherId,
    required double rating,
  }) async {
    try {
      await _remote.deleteReview(reviewId: reviewId, teacherId: teacherId, rating: rating);
      return const Right(null);
    } on FirebaseDataException catch (e) {
      return Left(FirebaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}

final reviewsRepositoryImplProvider = Provider<ReviewsRepository>((ref) {
  return ReviewsRepositoryImpl(ref.watch(reviewsRemoteDataSourceProvider));
});
