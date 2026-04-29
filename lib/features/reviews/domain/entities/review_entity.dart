import 'package:equatable/equatable.dart';

class ReviewEntity extends Equatable {
  const ReviewEntity({
    required this.id,
    required this.teacherId,
    required this.authorUid,
    required this.authorName,
    required this.qualityRating,
    required this.difficultyRating,
    required this.comment,
    required this.createdAt,
    this.courseName,
    this.semester,
    this.isAnonymous = false,
  });

  final String id;
  final String teacherId;
  final String authorUid;
  final String authorName;

  /// 1–5 scale: how well the professor teaches.
  final double qualityRating;

  /// 1–5 scale: how difficult the course content is.
  final double difficultyRating;

  final String comment;
  final DateTime createdAt;
  final String? courseName;

  /// When the course was taken, e.g. "Spring 2026".
  final String? semester;

  final bool isAnonymous;

  /// Overall rating used for sorting / aggregation = quality only.
  double get rating => qualityRating;

  @override
  List<Object?> get props => [id, teacherId, authorUid, createdAt, semester];
}
