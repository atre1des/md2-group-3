import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unirate/core/error/failures.dart';
import 'package:unirate/features/teachers/data/repositories/teachers_repository_impl.dart';
import 'package:unirate/features/teachers/domain/entities/teacher_entity.dart';

abstract interface class TeachersRepository {
  /// Real-time stream of teachers at a given university.
  Stream<List<TeacherEntity>> watchTeachers({String? universityName});

  Future<Either<Failure, TeacherEntity>> getTeacherById(String id);

  Future<Either<Failure, TeacherEntity>> addTeacher(TeacherEntity teacher);

  Future<Either<Failure, void>> deleteTeacher(String id);
}

final teachersRepositoryProvider = Provider<TeachersRepository>((ref) {
  return ref.watch(teachersRepositoryImplProvider);
});
