import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:unirate/features/profile/domain/entities/user_profile_entity.dart';

class UserProfileModel extends UserProfileEntity {
  const UserProfileModel({
    required super.uid,
    required super.email,
    super.displayName = '',
    super.photoUrl,
    super.universityName,
    super.isGraduated = false,
    super.enrollmentYear,
    super.createdAt,
  });

  factory UserProfileModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
    User firebaseUser,
  ) {
    final d = doc.data() ?? {};
    return UserProfileModel(
      uid: firebaseUser.uid,
      email: firebaseUser.email ?? '',
      displayName: (d['displayName'] as String?)?.isNotEmpty == true
          ? d['displayName'] as String
          : firebaseUser.displayName ?? '',
      photoUrl: d['photoUrl'] as String? ?? firebaseUser.photoURL,
      universityName: d['universityName'] as String?,
      isGraduated: d['isGraduated'] as bool? ?? false,
      enrollmentYear: (d['enrollmentYear'] as num?)?.toInt(),
      createdAt: _parseDate(d['createdAt']),
    );
  }

  // Handles both Firestore Timestamp (from server) and ISO-8601 String
  // (written by UserModel.toMap during email sign-up).
  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  factory UserProfileModel.fromFirebaseUser(User user) => UserProfileModel(
        uid: user.uid,
        email: user.email ?? '',
        displayName: user.displayName ?? '',
        photoUrl: user.photoURL,
        createdAt: user.metadata.creationTime,
      );

  Map<String, dynamic> toFirestore() => {
        'uid': uid,
        'email': email,
        'displayName': displayName,
        'photoUrl': photoUrl,
        'universityName': universityName,
        'isGraduated': isGraduated,
        'enrollmentYear': enrollmentYear,
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
