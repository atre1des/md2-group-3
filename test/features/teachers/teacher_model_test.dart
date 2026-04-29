import 'package:flutter_test/flutter_test.dart';
import 'package:unirate/features/teachers/data/models/teacher_model.dart';

void main() {
  final tModel = TeacherModel(
    id: 'teacher1',
    name: 'Dr. Smith',
    universityName: 'MIT',
    department: 'Computer Science',
    createdByUid: 'user1',
    averageRating: 4.7,
    reviewCount: 23,
    courses: ['CS101', 'Algorithms'],
  );

  group('TeacherModel.toFirestore', () {
    test('serializes all fields', () {
      final map = tModel.toFirestore();
      expect(map['name'], 'Dr. Smith');
      expect(map['universityName'], 'MIT');
      expect(map['department'], 'Computer Science');
      expect(map['createdByUid'], 'user1');
      expect(map['averageRating'], 4.7);
      expect(map['reviewCount'], 23);
      expect(map['courses'], ['CS101', 'Algorithms']);
    });
  });

  group('TeacherModel.fromEntity', () {
    test('copies entity fields correctly', () {
      final copy = TeacherModel.fromEntity(tModel);
      expect(copy.name, tModel.name);
      expect(copy.department, tModel.department);
      expect(copy.averageRating, tModel.averageRating);
    });
  });
}
