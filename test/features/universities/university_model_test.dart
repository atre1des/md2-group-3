import 'package:flutter_test/flutter_test.dart';
import 'package:unirate/features/universities/data/models/university_model.dart';

void main() {
  const sampleJson = {
    'name': 'MIT',
    'country': 'United States',
    'alpha_two_code': 'US',
    'web_pages': ['https://web.mit.edu'],
    'domains': ['mit.edu'],
    'state-province': 'Massachusetts',
  };

  group('UniversityModel.fromJson', () {
    test('parses all fields correctly', () {
      final model = UniversityModel.fromJson(sampleJson);
      expect(model.name, 'MIT');
      expect(model.country, 'United States');
      expect(model.alphaTwoCode, 'US');
      expect(model.webPages, ['https://web.mit.edu']);
      expect(model.domains, ['mit.edu']);
      expect(model.stateProvince, 'Massachusetts');
    });

    test('handles null state-province', () {
      final json = Map<String, dynamic>.from(sampleJson);
      json['state-province'] = null;
      final model = UniversityModel.fromJson(json);
      expect(model.stateProvince, isNull);
    });

    test('handles missing web_pages', () {
      final json = Map<String, dynamic>.from(sampleJson);
      json.remove('web_pages');
      final model = UniversityModel.fromJson({...json, 'web_pages': null});
      expect(model.webPages, isEmpty);
    });
  });

  group('UniversityModel.toJson', () {
    test('round-trips through fromJson/toJson', () {
      final model = UniversityModel.fromJson(sampleJson);
      final json = model.toJson();
      final model2 = UniversityModel.fromJson(json);
      expect(model2.name, model.name);
      expect(model2.country, model.country);
    });
  });
}
