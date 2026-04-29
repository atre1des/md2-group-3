import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:unirate/core/constants/api_constants.dart';
import 'package:unirate/core/error/exceptions.dart';
import 'package:unirate/features/universities/data/models/university_model.dart';

abstract interface class UniversitiesLocalDataSource {
  Future<List<UniversityModel>> getCached(String cacheKey);
  Future<void> cache(String cacheKey, List<UniversityModel> models);
}

class UniversitiesLocalDataSourceImpl implements UniversitiesLocalDataSource {
  const UniversitiesLocalDataSourceImpl(this._box);
  final Box<UniversityModel> _box;

  @override
  Future<List<UniversityModel>> getCached(String cacheKey) async {
    try {
      // Keys are stored as "<cacheKey>_<index>" so we filter by prefix
      final values = _box.keys
          .where((k) => k.toString().startsWith(cacheKey))
          .map((k) => _box.get(k))
          .whereType<UniversityModel>()
          .toList();
      if (values.isEmpty) throw CacheException('No cached data for key: $cacheKey');
      return values;
    } catch (e) {
      if (e is CacheException) rethrow;
      throw CacheException(e.toString());
    }
  }

  @override
  Future<void> cache(String cacheKey, List<UniversityModel> models) async {
    try {
      // Clear old entries for this key
      final oldKeys = _box.keys.where((k) => k.toString().startsWith(cacheKey)).toList();
      await _box.deleteAll(oldKeys);

      final entries = {
        for (var i = 0; i < models.length; i++) '${cacheKey}_$i': models[i],
      };
      await _box.putAll(entries);
    } catch (e) {
      throw CacheException(e.toString());
    }
  }
}

final universitiesLocalDataSourceProvider = Provider<UniversitiesLocalDataSource>((ref) {
  final box = Hive.box<UniversityModel>(HiveBoxes.universities);
  return UniversitiesLocalDataSourceImpl(box);
});
