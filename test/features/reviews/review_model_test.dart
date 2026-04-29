import 'package:flutter_test/flutter_test.dart';
import 'package:unirate/features/reviews/data/models/review_model.dart';

void main() {
  final now = DateTime(2024, 6, 1, 12, 0, 0);

  final tModel = ReviewModel(
    id: 'rev1',
    teacherId: 'teacher1',
    authorUid: 'user1',
    authorName: 'Alice',
    rating: 4.5,
    comment: 'Great professor, explains well.',
    createdAt: now,
    courseName: 'CS101',
    isAnonymous: false,
  );

  group('ReviewModel.toFirestore', () {
    test('serializes all required fields', () {
      final map = tModel.toFirestore();
      expect(map['teacherId'], 'teacher1');
      expect(map['authorUid'], 'user1');
      expect(map['rating'], 4.5);
      expect(map['comment'], 'Great professor, explains well.');
      expect(map['courseName'], 'CS101');
      expect(map['isAnonymous'], false);
    });

    test('replaces author name with Anonymous when isAnonymous=true', () {
      final anonModel = ReviewModel(
        id: 'rev2',
        teacherId: 'teacher1',
        authorUid: 'user2',
        authorName: 'Bob',
        rating: 3,
        comment: 'Average class overall.',
        createdAt: now,
        isAnonymous: true,
      );
      final map = anonModel.toFirestore();
      expect(map['authorName'], 'Anonymous');
    });
  });

  group('ReviewModel equality', () {
    test('two models with same id/teacherId/uid/createdAt are equal', () {
      final copy = ReviewModel(
        id: tModel.id,
        teacherId: tModel.teacherId,
        authorUid: tModel.authorUid,
        authorName: tModel.authorName,
        rating: tModel.rating,
        comment: tModel.comment,
        createdAt: tModel.createdAt,
      );
      expect(copy, equals(tModel));
    });
  });
}
