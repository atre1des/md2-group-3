import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unirate/core/constants/country_list.dart';
import 'package:unirate/core/error/failures.dart';
import 'package:unirate/features/universities/domain/entities/university_entity.dart';
import 'package:unirate/features/universities/domain/repositories/universities_repository.dart';

class SearchUniversitiesUseCase {
  const SearchUniversitiesUseCase(this._repo);
  final UniversitiesRepository _repo;

  /// If [query] exactly matches a known country name → use the faster
  /// country endpoint. Otherwise do a name search.
  Future<Either<Failure, List<UniversityEntity>>> call(String query) {
    final trimmed = query.trim();
    final isCountry = kCountries.any(
      (c) => c.toLowerCase() == trimmed.toLowerCase(),
    );
    return isCountry
        ? _repo.getByCountry(trimmed)
        : _repo.searchUniversities(trimmed);
  }
}

final searchUniversitiesUseCaseProvider = Provider<SearchUniversitiesUseCase>((ref) {
  return SearchUniversitiesUseCase(ref.watch(universitiesRepositoryProvider));
});
