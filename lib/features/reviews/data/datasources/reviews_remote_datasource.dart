import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unirate/core/constants/api_constants.dart';
import 'package:unirate/core/error/exceptions.dart';
import 'package:unirate/features/reviews/data/models/review_model.dart';

abstract interface class ReviewsRemoteDataSource {
  Stream<List<ReviewModel>> watchReviews(String teacherId);
  Stream<List<ReviewModel>> watchUserReviews(String authorUid);
  Future<ReviewModel> addReview(ReviewModel model);
  Future<void> deleteReview({required String reviewId, required String teacherId, required double rating});
}

class ReviewsRemoteDataSourceImpl implements ReviewsRemoteDataSource {
  const ReviewsRemoteDataSourceImpl(this._firestore);
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _reviews =>
      _firestore.collection(FirestoreCollections.reviews);

  DocumentReference<Map<String, dynamic>> _teacherRef(String teacherId) =>
      _firestore.collection(FirestoreCollections.teachers).doc(teacherId);

  @override
  Stream<List<ReviewModel>> watchReviews(String teacherId) {
    // NOTE: No server-side orderBy — that would require a composite Firestore
    // index (teacherId + createdAt).  Sort client-side instead.
    return _reviews
        .where('teacherId', isEqualTo: teacherId)
        .snapshots()
        .map((snap) {
      final models = snap.docs
          .map((d) => ReviewModel.fromFirestore(
                d as DocumentSnapshot<Map<String, dynamic>>,
              ))
          .toList();
      models.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return models;
    });
  }

  @override
  Stream<List<ReviewModel>> watchUserReviews(String authorUid) {
    return _reviews
        .where('authorUid', isEqualTo: authorUid)
        .snapshots()
        .map((snap) {
      final models = snap.docs
          .map((d) => ReviewModel.fromFirestore(
                d as DocumentSnapshot<Map<String, dynamic>>,
              ))
          .toList();
      models.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return models;
    });
  }

  @override
  Future<ReviewModel> addReview(ReviewModel model) async {
    try {
      late ReviewModel saved;

      // Firestore transaction: add review + recalculate aggregate rating atomically
      await _firestore.runTransaction((txn) async {
        final teacherSnap = await txn.get(_teacherRef(model.teacherId));
        if (!teacherSnap.exists) throw FirebaseDataException('Teacher not found.');

        final currentCount = (teacherSnap.data()?['reviewCount'] as num?)?.toInt() ?? 0;
        final currentAvg = (teacherSnap.data()?['averageRating'] as num?)?.toDouble() ?? 0.0;

        final newCount = currentCount + 1;
        // Incremental average: newAvg = (oldAvg * oldCount + newRating) / newCount
        final newAvg = ((currentAvg * currentCount) + model.rating) / newCount;

        final reviewRef = _reviews.doc();
        txn
          ..set(reviewRef, model.toFirestore())
          ..update(_teacherRef(model.teacherId), {
            'reviewCount': newCount,
            'averageRating': double.parse(newAvg.toStringAsFixed(2)),
          });

        // We can't get() inside a transaction post-set, so reconstruct
        saved = ReviewModel(
          id: reviewRef.id,
          teacherId: model.teacherId,
          authorUid: model.authorUid,
          authorName: model.authorName,
          qualityRating: model.qualityRating,
          difficultyRating: model.difficultyRating,
          comment: model.comment,
          createdAt: model.createdAt,
          courseName: model.courseName,
          semester: model.semester,
          isAnonymous: model.isAnonymous,
        );
      });

      return saved;
    } on FirebaseException catch (e) {
      throw FirebaseDataException(e.message ?? 'Failed to add review');
    }
  }

  @override
  Future<void> deleteReview({
    required String reviewId,
    required String teacherId,
    required double rating,
  }) async {
    try {
      await _firestore.runTransaction((txn) async {
        final teacherSnap = await txn.get(_teacherRef(teacherId));
        final currentCount = (teacherSnap.data()?['reviewCount'] as num?)?.toInt() ?? 1;
        final currentAvg = (teacherSnap.data()?['averageRating'] as num?)?.toDouble() ?? 0.0;

        final newCount = (currentCount - 1).clamp(0, double.maxFinite.toInt());
        final newAvg = newCount == 0
            ? 0.0
            : ((currentAvg * currentCount) - rating) / newCount;

        txn
          ..delete(_reviews.doc(reviewId))
          ..update(_teacherRef(teacherId), {
            'reviewCount': newCount,
            'averageRating': double.parse(newAvg.toStringAsFixed(2)),
          });
      });
    } on FirebaseException catch (e) {
      throw FirebaseDataException(e.message ?? 'Failed to delete review');
    }
  }
}

final reviewsRemoteDataSourceProvider = Provider<ReviewsRemoteDataSource>((ref) {
  return ReviewsRemoteDataSourceImpl(FirebaseFirestore.instance);
});
