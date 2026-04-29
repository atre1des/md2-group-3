import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:unirate/features/reviews/domain/entities/review_entity.dart';

class ReviewModel extends ReviewEntity {
  const ReviewModel({
    required super.id,
    required super.teacherId,
    required super.authorUid,
    required super.authorName,
    required super.qualityRating,
    required super.difficultyRating,
    required super.comment,
    required super.createdAt,
    super.courseName,
    super.semester,
    super.isAnonymous = false,
  });

  factory ReviewModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    // Support legacy docs that only had a single 'rating' field
    final quality = (d['qualityRating'] ?? d['rating'] ?? 0).toDouble();
    final difficulty = (d['difficultyRating'] ?? 0).toDouble();
    return ReviewModel(
      id: doc.id,
      teacherId: d['teacherId'] as String,
      authorUid: d['authorUid'] as String,
      authorName: d['authorName'] as String,
      qualityRating: quality,
      difficultyRating: difficulty,
      comment: d['comment'] as String,
      createdAt: (d['createdAt'] as Timestamp).toDate(),
      courseName: d['courseName'] as String?,
      semester: d['semester'] as String?,
      isAnonymous: d['isAnonymous'] as bool? ?? false,
    );
  }

  factory ReviewModel.fromEntity(ReviewEntity e) => ReviewModel(
        id: e.id,
        teacherId: e.teacherId,
        authorUid: e.authorUid,
        authorName: e.authorName,
        qualityRating: e.qualityRating,
        difficultyRating: e.difficultyRating,
        comment: e.comment,
        createdAt: e.createdAt,
        courseName: e.courseName,
        semester: e.semester,
        isAnonymous: e.isAnonymous,
      );

  Map<String, dynamic> toFirestore() => {
        'teacherId': teacherId,
        'authorUid': authorUid,
        'authorName': isAnonymous ? 'Anonymous' : authorName,
        'qualityRating': qualityRating,
        'difficultyRating': difficultyRating,
        'rating': qualityRating, // legacy compat
        'comment': comment,
        'createdAt': Timestamp.fromDate(createdAt),
        'courseName': courseName,
        'semester': semester,
        'isAnonymous': isAnonymous,
      };
}
