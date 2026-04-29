import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unirate/core/error/exceptions.dart';
import 'package:unirate/core/error/failures.dart';
import 'package:unirate/features/teachers/data/datasources/teachers_remote_datasource.dart';
import 'package:unirate/features/teachers/data/models/teacher_model.dart';
import 'package:unirate/features/teachers/domain/entities/teacher_entity.dart';
import 'package:unirate/features/teachers/domain/repositories/teachers_repository.dart';

class TeachersRepositoryImpl implements TeachersRepository {
  const TeachersRepositoryImpl(this._remote);
  final TeachersRemoteDataSource _remote;

  @override
  Stream<List<TeacherEntity>> watchTeachers({String? universityName}) {
    return _remote.watchTeachers(universityName: universityName).handleError((e) {
      throw FirebaseFailure(e is FirebaseDataException ? e.message : e.toString());
    });
  }

  @override
  Future<Either<Failure, TeacherEntity>> getTeacherById(String id) async {
    try {
      return Right(await _remote.getTeacherById(id));
    } on FirebaseDataException catch (e) {
      return Left(FirebaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, TeacherEntity>> addTeacher(TeacherEntity teacher) async {
    try {
      final model = TeacherModel.fromEntity(teacher);
      return Right(await _remote.addTeacher(model));
    } on FirebaseDataException catch (e) {
      return Left(FirebaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTeacher(String id) async {
    try {
      await _remote.deleteTeacher(id);
      return const Right(null);
    } on FirebaseDataException catch (e) {
      return Left(FirebaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}

final teachersRepositoryImplProvider = Provider<TeachersRepository>((ref) {
  return TeachersRepositoryImpl(ref.watch(teachersRemoteDataSourceProvider));
});
