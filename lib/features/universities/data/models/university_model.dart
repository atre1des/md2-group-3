import 'package:hive/hive.dart';
import 'package:unirate/features/universities/domain/entities/university_entity.dart';

part 'university_model.g.dart';

@HiveType(typeId: 0)
class UniversityModel extends UniversityEntity {
  const UniversityModel({
    @HiveField(0) required super.name,
    @HiveField(1) required super.country,
    @HiveField(2) required super.alphaTwoCode,
    @HiveField(3) super.webPages = const [],
    @HiveField(4) super.domains = const [],
    @HiveField(5) super.stateProvince,
  });

  factory UniversityModel.fromJson(Map<String, dynamic> json) => UniversityModel(
        name: json['name'] as String,
        country: json['country'] as String,
        alphaTwoCode: json['alpha_two_code'] as String,
        webPages: List<String>.from(json['web_pages'] as List? ?? []),
        domains: List<String>.from(json['domains'] as List? ?? []),
        stateProvince: json['state-province'] as String?,
      );

  factory UniversityModel.fromEntity(UniversityEntity e) => UniversityModel(
        name: e.name,
        country: e.country,
        alphaTwoCode: e.alphaTwoCode,
        webPages: e.webPages,
        domains: e.domains,
        stateProvince: e.stateProvince,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'country': country,
        'alpha_two_code': alphaTwoCode,
        'web_pages': webPages,
        'domains': domains,
        'state-province': stateProvince,
      };
}
