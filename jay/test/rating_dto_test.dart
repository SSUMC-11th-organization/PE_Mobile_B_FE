import 'package:flutter_test/flutter_test.dart';
import 'package:jay/data/models/rating_dto.dart';

void main() {
  test('comment가 있는 평점을 파싱한다', () {
    final dto = RatingDto.fromJson({
      'ratingId': 12,
      'movieId': 550,
      'score': 5,
      'comment': '최고의 영화!',
      'createdAt': '2026-09-06T12:14:03.000Z',
    });
    expect(dto.movieId, 550);
    expect(dto.comment, '최고의 영화!');
  });

  test('comment가 null이어도 파싱된다', () {
    final dto = RatingDto.fromJson({
      'ratingId': 13,
      'movieId': 13,
      'score': 3,
      'comment': null,
      'createdAt': '2026-09-06T12:14:03.000Z',
    });
    expect(dto.comment, isNull);
  });
}
