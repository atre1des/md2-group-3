import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unirate/core/constants/api_constants.dart';
import 'package:unirate/core/error/exceptions.dart';
import 'package:unirate/core/network/dio_client.dart';
import 'package:unirate/core/storage/secure_storage.dart';
import 'package:unirate/features/map/domain/entities/location_entity.dart';

abstract interface class MapRemoteDataSource {
  /// Reverse-geocode (lat, lng) ��� country name via OpenCage.
  Future<String?> reverseGeocode(double lat, double lng);

  /// Fetch universities for the given country and attach a rough location
  /// from OpenCage forward-geocoding.
  Future<List<NearbyUniversityEntity>> getNearbyUniversities(String country);
}

class MapRemoteDataSourceImpl implements MapRemoteDataSource {
  const MapRemoteDataSourceImpl(this._dio, this._storage);
  final Dio _dio;
  final SecureStorageService _storage;

  @override
  Future<String?> reverseGeocode(double lat, double lng) async {
    try {
      final apiKey = await _storage.read(SecureStorageKeys.openCageApiKey);
      if (apiKey == null) return null;

      final resp = await _dio.get<Map<String, dynamic>>(
        ApiConstants.openCageGeocode,
        queryParameters: {
          'q': '$lat+$lng',
          'key': apiKey,
          'no_annotations': 1,
          'limit': 1,
        },
      );
      final results = resp.data?['results'] as List?;
      if (results == null || results.isEmpty) return null;
      return (results.first as Map<String, dynamic>)['components']?['country'] as String?;
    } on DioException catch (e) {
      throw e.error is AppException ? e.error as AppException : NetworkException();
    }
  }

  @override
  Future<List<NearbyUniversityEntity>> getNearbyUniversities(String country) async {
    try {
      final apiKey = await _storage.read(SecureStorageKeys.openCageApiKey);

      // Use Hipolabs to get universities for the resolved country
      final uniDio = buildDio(baseUrl: ApiConstants.hipilabsBaseUrl);
      final uniResp = await uniDio.get<List<dynamic>>(
        ApiConstants.universitiesSearch,
        queryParameters: {'country': country},
      );

      final unis = (uniResp.data ?? []) as List<dynamic>;
      final result = <NearbyUniversityEntity>[];

      // Geocode each university (limit to first 10 to avoid rate limits)
      for (final u in unis.take(10)) {
        final map = u as Map<String, dynamic>;
        final name = map['name'] as String;
        LocationEntity? loc;

        if (apiKey != null) {
          try {
            final geoResp = await _dio.get<Map<String, dynamic>>(
              ApiConstants.openCageGeocode,
              queryParameters: {
                'q': '$name, $country',
                'key': apiKey,
                'no_annotations': 1,
                'limit': 1,
              },
            );
            final geoResults = geoResp.data?['results'] as List?;
            if (geoResults != null && geoResults.isNotEmpty) {
              final geometry = (geoResults.first as Map<String, dynamic>)['geometry'] as Map<String, dynamic>?;
              if (geometry != null) {
                loc = LocationEntity(
                  lat: (geometry['lat'] as num).toDouble(),
                  lng: (geometry['lng'] as num).toDouble(),
                );
              }
            }
          } catch (_) {
            // Skip geocoding failure — university will be excluded from map
          }
        }

        if (loc != null) {
          result.add(NearbyUniversityEntity(
            name: name,
            location: loc,
            country: country,
            website: (map['web_pages'] as List?)?.first as String?,
          ));
        }
      }

      return result;
    } on DioException catch (e) {
      throw e.error is AppException ? e.error as AppException : NetworkException();
    }
  }
}

final mapRemoteDataSourceProvider = Provider<MapRemoteDataSource>((ref) {
  return MapRemoteDataSourceImpl(
    ref.watch(openCageDioProvider),
    ref.watch(secureStorageProvider),
  );
});
