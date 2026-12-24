import 'package:flutter_test/flutter_test.dart';
import 'package:smartlabelar/core/models/packaging_level.dart';

void main() {
  group('PackagingLevel', () {
    test('8 ditemukan → level 5', () {
      final level = PackagingLevel.fromCounts(foundCount: 8, totalCount: 8);
      expect(level.level, 5);
      expect(level.filledStars, 5);
      expect(level.title, 'Sangat Lengkap');
    });

    test('6 ditemukan → level 4, rating 3.8 bintang', () {
      final level = PackagingLevel.fromCounts(foundCount: 6, totalCount: 8);
      expect(level.level, 4);
      expect(level.title, 'Hampir Lengkap');
      expect(level.starRating, closeTo(3.75, 0.01));
    });

    test('0 ditemukan → level 1', () {
      final level = PackagingLevel.fromCounts(foundCount: 0, totalCount: 8);
      expect(level.level, 1);
      expect(level.title, 'Perlu Perbaikan');
    });
  });
}
