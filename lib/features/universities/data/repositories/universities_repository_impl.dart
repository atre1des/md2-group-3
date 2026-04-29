import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unirate/core/constants/kazakhstan_universities.dart';
import 'package:unirate/core/error/exceptions.dart';
import 'package:unirate/core/error/failures.dart';
import 'package:unirate/features/universities/data/datasources/universities_local_datasource.dart';
import 'package:unirate/features/universities/data/datasources/universities_remote_datasource.dart';
import 'package:unirate/features/universities/domain/entities/university_entity.dart';
import 'package:unirate/features/universities/domain/repositories/universities_repository.dart';

class UniversitiesRepositoryImpl implements UniversitiesRepository {
  const UniversitiesRepositoryImpl(this._remote, this._local);

  final UniversitiesRemoteDataSource _remote;
  final UniversitiesLocalDataSource _local;

  @override
  Future<Either<Failure, List<UniversityEntity>>> searchUniversities(String query) =>
      _fetchWithCache('search_$query', () => _remote.search(query));

  @override
  Future<Either<Failure, List<UniversityEntity>>> getByCountry(String country) async {
    final result = await _fetchWithCache(
      'country_$country',
      () => _remote.getByCountry(country),
    );

    // Supplement Kazakhstan results with our local curated list
    if (country.toLowerCase() == 'kazakhstan') {
      return result.map((apiList) => _mergeKazakhstan(apiList));
    }

    return result;
  }

  /// Merges API results with local Kazakhstan universities,
  /// deduplicating by normalized name (case-insensitive, trimmed).
  List<UniversityEntity> _mergeKazakhstan(List<UniversityEntity> fromApi) {
    final seen = <String>{};
    final merged = <UniversityEntity>[];

    for (final u in [...fromApi, ...kKazakhstanUniversities]) {
      final key = u.name.toLowerCase().trim();
      if (seen.add(key)) merged.add(u);
    }

    merged.sort((a, b) => a.name.compareTo(b.name));
    return merged;
  }

  Future<Either<Failure, List<UniversityEntity>>> _fetchWithCache(
    String cacheKey,
    Future<List<dynamic>> Function() fetchRemote,
  ) async {
    try {
      final remote = await fetchRemote();
      _local.cache(cacheKey, remote.cast()).ignore();
      return Right(remote.cast<UniversityEntity>());
    } on NetworkException {
      try {
        final cached = await _local.getCached(cacheKey);
        return Right(cached.cast<UniversityEntity>());
      } on CacheException {
        // If offline and no cache, still return local KZ list for Kazakhstan queries
        if (cacheKey.startsWith('country_') &&
            cacheKey.toLowerCase().contains('kazakhstan')) {
          return Right(List.of(kKazakhstanUniversities));
        }
        return const Left(NetworkFailure());
      }
    } on TimeoutException {
      return const Left(TimeoutFailure());
    } on ParseException catch (e) {
      return Left(ParseFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}

final universitiesRepositoryImplProvider = Provider<UniversitiesRepository>((ref) {
  return UniversitiesRepositoryImpl(
    ref.watch(universitiesRemoteDataSourceProvider),
    ref.watch(universitiesLocalDataSourceProvider),
  );
});
