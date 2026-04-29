import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:unirate/core/error/exceptions.dart';
import 'package:unirate/core/error/failures.dart';
import 'package:unirate/features/universities/data/datasources/universities_local_datasource.dart';
import 'package:unirate/features/universities/data/datasources/universities_remote_datasource.dart';
import 'package:unirate/features/universities/data/models/university_model.dart';
import 'package:unirate/features/universities/data/repositories/universities_repository_impl.dart';

class MockRemote extends Mock implements UniversitiesRemoteDataSource {}
class MockLocal extends Mock implements UniversitiesLocalDataSource {}

void main() {
  late MockRemote remote;
  late MockLocal local;
  late UniversitiesRepositoryImpl repo;

  final tModels = [
    const UniversityModel(
      name: 'Harvard University',
      country: 'United States',
      alphaTwoCode: 'US',
    ),
  ];

  setUp(() {
    remote = MockRemote();
    local = MockLocal();
    repo = UniversitiesRepositoryImpl(remote, local);
  });

  group('searchUniversities', () {
    test('returns remote data on success and caches it', () async {
      when(() => remote.search(any())).thenAnswer((_) async => tModels);
      when(() => local.cache(any(), any())).thenAnswer((_) async {});

      final result = await repo.searchUniversities('harvard');

      expect(result, isA<Right>());
      result.fold(
        (_) => fail('Expected Right'),
        (list) => expect(list.first.name, 'Harvard University'),
      );
      verify(() => remote.search('harvard')).called(1);
    });

    test('returns cached data when NetworkException is thrown', () async {
      when(() => remote.search(any())).thenThrow(const NetworkException());
      when(() => local.getCached(any())).thenAnswer((_) async => tModels);

      final result = await repo.searchUniversities('harvard');

      expect(result, isA<Right>());
    });

    test('returns NetworkFailure when offline and no cache', () async {
      when(() => remote.search(any())).thenThrow(const NetworkException());
      when(() => local.getCached(any())).thenThrow(const CacheException('empty'));

      final result = await repo.searchUniversities('harvard');

      expect(result, isA<Left>());
      result.fold(
        (f) => expect(f, isA<NetworkFailure>()),
        (_) => fail('Expected Left'),
      );
    });

    test('returns ParseFailure on parse error', () async {
      when(() => remote.search(any()))
          .thenThrow(const ParseException('bad json'));

      final result = await repo.searchUniversities('any');

      expect(result, isA<Left>());
      result.fold(
        (f) => expect(f, isA<ParseFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });
}
