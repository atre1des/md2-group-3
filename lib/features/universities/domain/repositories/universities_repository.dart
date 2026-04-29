import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unirate/core/error/failures.dart';
import 'package:unirate/features/universities/data/repositories/universities_repository_impl.dart';
import 'package:unirate/features/universities/domain/entities/university_entity.dart';

abstract interface class UniversitiesRepository {
  /// Fetch universities filtered by name/country query. Cache-then-network.
  Future<Either<Failure, List<UniversityEntity>>> searchUniversities(String query);

  /// Fetch by ISO 3166-1 alpha‑2 country code.
  Future<Either<Failure, List<UniversityEntity>>> getByCountry(String countryCode);
}

final universitiesRepositoryProvider = Provider<UniversitiesRepository>((ref) {
  return ref.watch(universitiesRepositoryImplProvider);
});
