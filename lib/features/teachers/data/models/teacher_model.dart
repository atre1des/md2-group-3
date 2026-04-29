import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:unirate/features/teachers/domain/entities/teacher_entity.dart';

class TeacherModel extends TeacherEntity {
  const TeacherModel({
    required super.id,
    required super.name,
    required super.universityName,
    required super.department,
    required super.createdByUid,
    super.averageRating = 0.0,
    super.reviewCount = 0,
    super.photoUrl,
    super.courses = const [],
    super.createdAt,
  });

  factory TeacherModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return TeacherModel(
      id: doc.id,
      name: d['name'] as String,
      universityName: d['universityName'] as String,
      department: d['department'] as String,
      createdByUid: d['createdByUid'] as String,
      averageRating: (d['averageRating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (d['reviewCount'] as num?)?.toInt() ?? 0,
      photoUrl: d['photoUrl'] as String?,
      courses: List<String>.from(d['courses'] as List? ?? []),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  factory TeacherModel.fromEntity(TeacherEntity e) => TeacherModel(
        id: e.id,
        name: e.name,
        universityName: e.universityName,
        department: e.department,
        createdByUid: e.createdByUid,
        averageRating: e.averageRating,
        reviewCount: e.reviewCount,
        photoUrl: e.photoUrl,
        courses: e.courses,
        createdAt: e.createdAt,
      );

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'universityName': universityName,
        'department': department,
        'createdByUid': createdByUid,
        'averageRating': averageRating,
        'reviewCount': reviewCount,
        'photoUrl': photoUrl,
        'courses': courses,
        'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      };
}
