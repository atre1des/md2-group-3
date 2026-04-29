import 'package:equatable/equatable.dart';

class TeacherEntity extends Equatable {
  const TeacherEntity({
    required this.id,
    required this.name,
    required this.universityName,
    required this.department,
    required this.createdByUid,
    this.averageRating = 0.0,
    this.reviewCount = 0,
    this.photoUrl,
    this.courses = const [],
    this.createdAt,
  });

  final String id;
  final String name;
  final String universityName;
  final String department;
  final String createdByUid;
  final double averageRating;
  final int reviewCount;
  final String? photoUrl;
  final List<String> courses;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id, name, universityName];
}
