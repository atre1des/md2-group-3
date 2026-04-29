import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unirate/core/constants/api_constants.dart';
import 'package:unirate/core/error/exceptions.dart';
import 'package:unirate/features/teachers/data/models/teacher_model.dart';

abstract interface class TeachersRemoteDataSource {
  Stream<List<TeacherModel>> watchTeachers({String? universityName});
  Future<TeacherModel> getTeacherById(String id);
  Future<TeacherModel> addTeacher(TeacherModel model);
  Future<void> deleteTeacher(String id);
}

class TeachersRemoteDataSourceImpl implements TeachersRemoteDataSource {
  const TeachersRemoteDataSourceImpl(this._firestore);
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection(FirestoreCollections.teachers);

  @override
  Stream<List<TeacherModel>> watchTeachers({String? universityName}) {
    // NOTE: Sorting is done client-side in filteredTeachersProvider to avoid
    // requiring a Firestore composite index (universityName + averageRating).
    Query<Map<String, dynamic>> query = _col;
    if (universityName != null && universityName.isNotEmpty) {
      query = query.where('universityName', isEqualTo: universityName);
    }
    return query.snapshots().map((snap) => snap.docs
        .map((d) => TeacherModel.fromFirestore(
              d as DocumentSnapshot<Map<String, dynamic>>,
            ))
        .toList());
  }

  @override
  Future<TeacherModel> getTeacherById(String id) async {
    try {
      final doc = await _col.doc(id).get();
      if (!doc.exists) throw FirebaseDataException('Teacher not found: $id');
      return TeacherModel.fromFirestore(doc as DocumentSnapshot<Map<String, dynamic>>);
    } on FirebaseException catch (e) {
      throw FirebaseDataException(e.message ?? 'Firestore error');
    }
  }

  @override
  Future<TeacherModel> addTeacher(TeacherModel model) async {
    try {
      final ref = await _col.add(model.toFirestore());
      final doc = await ref.get();
      return TeacherModel.fromFirestore(doc as DocumentSnapshot<Map<String, dynamic>>);
    } on FirebaseException catch (e) {
      throw FirebaseDataException(e.message ?? 'Failed to add teacher');
    }
  }

  @override
  Future<void> deleteTeacher(String id) async {
    try {
      await _col.doc(id).delete();
    } on FirebaseException catch (e) {
      throw FirebaseDataException(e.message ?? 'Failed to delete teacher');
    }
  }
}

final teachersRemoteDataSourceProvider = Provider<TeachersRemoteDataSource>((ref) {
  return TeachersRemoteDataSourceImpl(FirebaseFirestore.instance);
});
