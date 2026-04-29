import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unirate/core/constants/api_constants.dart';
import 'package:unirate/core/error/exceptions.dart';
import 'package:unirate/features/profile/data/models/user_profile_model.dart';

abstract interface class ProfileRemoteDataSource {
  Stream<UserProfileModel?> watchProfile(String uid);
  Future<void> updateProfile(String uid, Map<String, dynamic> fields);
  Future<String> uploadProfilePhoto(String uid, List<int> imageBytes, String extension);
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  const ProfileRemoteDataSourceImpl(this._firestore, this._auth, this._storage);

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final FirebaseStorage _storage;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection(FirestoreCollections.users).doc(uid);

  @override
  Stream<UserProfileModel?> watchProfile(String uid) {
    return _userDoc(uid).snapshots().map((snap) {
      final user = _auth.currentUser;
      if (user == null || !snap.exists) return null;
      return UserProfileModel.fromFirestore(snap, user);
    });
  }

  @override
  Future<void> updateProfile(String uid, Map<String, dynamic> fields) async {
    try {
      await _userDoc(uid).set(fields, SetOptions(merge: true));

      // Sync displayName to FirebaseAuth if provided
      if (fields.containsKey('displayName')) {
        await _auth.currentUser?.updateDisplayName(fields['displayName'] as String);
      }
      if (fields.containsKey('photoUrl')) {
        await _auth.currentUser?.updatePhotoURL(fields['photoUrl'] as String);
      }
    } on FirebaseException catch (e) {
      throw FirebaseDataException(e.message ?? 'Profile update failed.');
    }
  }

  @override
  Future<String> uploadProfilePhoto(
      String uid, List<int> imageBytes, String extension) async {
    try {
      final ref = _storage.ref('profile_photos/$uid/avatar.$extension');
      await ref.putData(
        Uint8List.fromList(imageBytes),
        SettableMetadata(contentType: 'image/$extension'),
      );
      return await ref.getDownloadURL();
    } on FirebaseException catch (e) {
      throw FirebaseDataException(e.message ?? 'Photo upload failed.');
    }
  }
}

final profileRemoteDataSourceProvider = Provider<ProfileRemoteDataSource>((ref) {
  return ProfileRemoteDataSourceImpl(
    FirebaseFirestore.instance,
    FirebaseAuth.instance,
    FirebaseStorage.instance,
  );
});
