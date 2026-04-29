import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unirate/core/constants/api_constants.dart';
import 'package:unirate/core/error/exceptions.dart';
import 'package:unirate/core/network/dio_client.dart';
import 'package:unirate/features/universities/data/models/university_model.dart';

abstract interface class UniversitiesRemoteDataSource {
  Future<List<UniversityModel>> search(String query);
  Future<List<UniversityModel>> getByCountry(String country);
}

class UniversitiesRemoteDataSourceImpl implements UniversitiesRemoteDataSource {
  const UniversitiesRemoteDataSourceImpl(this._dio);
  final Dio _dio;

  @override
  Future<List<UniversityModel>> search(String query) async {
    try {
      final resp = await _dio.get<List<dynamic>>(
        ApiConstants.universitiesSearch,
        queryParameters: {'name': query},
      );
      return _parse(resp.data);
    } on DioException catch (e) {
      throw e.error is AppException
          ? e.error as AppException
          : ParseException(e.message ?? 'Failed to fetch universities.');
    }
  }

  @override
  Future<List<UniversityModel>> getByCountry(String country) async {
    try {
      final resp = await _dio.get<List<dynamic>>(
        ApiConstants.universitiesSearch,
        queryParameters: {'country': country},
      );
      return _parse(resp.data);
    } on DioException catch (e) {
      throw e.error is AppException
          ? e.error as AppException
          : ParseException(e.message ?? 'Failed to fetch universities.');
    }
  }

  List<UniversityModel> _parse(List<dynamic>? data) {
    if (data == null) throw const ParseException('Null response from universities API.');
    return data
        .whereType<Map<String, dynamic>>()
        .map(UniversityModel.fromJson)
        .toList();
  }
}

final universitiesRemoteDataSourceProvider = Provider<UniversitiesRemoteDataSource>((ref) {
  return UniversitiesRemoteDataSourceImpl(ref.watch(universitiesDioProvider));
});
