import 'package:equatable/equatable.dart';

class UserProfileEntity extends Equatable {
  const UserProfileEntity({
    required this.uid,
    required this.email,
    this.displayName = '',
    this.photoUrl,
    this.universityName,
    this.isGraduated = false,
    this.enrollmentYear,
    this.createdAt,
  });

  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
  final String? universityName;
  final bool isGraduated;

  /// Year the user enrolled at their university (e.g. 2021).
  final int? enrollmentYear;

  final DateTime? createdAt;

  bool get hasUniversity => universityName != null && universityName!.isNotEmpty;

  UserProfileEntity copyWith({
    String? displayName,
    String? photoUrl,
    Object? universityName = _sentinel,
    bool? isGraduated,
    Object? enrollmentYear = _sentinel,
  }) =>
      UserProfileEntity(
        uid: uid,
        email: email,
        displayName: displayName ?? this.displayName,
        photoUrl: photoUrl ?? this.photoUrl,
        universityName:
            universityName == _sentinel ? this.universityName : universityName as String?,
        isGraduated: isGraduated ?? this.isGraduated,
        enrollmentYear:
            enrollmentYear == _sentinel ? this.enrollmentYear : enrollmentYear as int?,
        createdAt: createdAt,
      );

  @override
  List<Object?> get props =>
      [uid, email, displayName, photoUrl, universityName, isGraduated, enrollmentYear];
}

const _sentinel = Object();
