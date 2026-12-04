// Unit tests for the Home dashboard's Popular section and the category
// filter on search: history-first ordering with a curated fallback that
// is never empty, and searchCalculators with an optional category filter.
import 'package:flutter_test/flutter_test.dart';
import 'package:texcalc/core/calculators.dart';

void main() {
  group('popularCalculators', () {
    test('fresh install returns the 4 curated picks in order', () {
      final popular = popularCalculators([]);
      expect(popular.map((c) => c.id).toList(), [
        'sp-count',
        'wv-gsm',
        'gm-consumption',
        'co-unit',
      ]);
    });

    test('recently used calculators come first', () {
      final popular = popularCalculators(['ie-smv', 'tt-aql']);
      expect(popular.map((c) => c.id).toList(), [
        'ie-smv',
        'tt-aql',
        'sp-count',
        'wv-gsm',
      ]);
    });

    test('duplicates and unknown ids are skipped', () {
      final popular = popularCalculators(['ie-smv', 'ie-smv', 'nope']);
      expect(popular.map((c) => c.id).toList(), [
        'ie-smv',
        'sp-count',
        'wv-gsm',
        'gm-consumption',
      ]);
    });

    test('never returns more than 4', () {
      final popular = popularCalculators(
          ['ie-smv', 'tt-aql', 'sp-twist', 'wv-gsm', 'kn-gsm']);
      expect(popular.length, 4);
    });
  });

  group('searchCalculators with category filter', () {
    test('filter alone lists the whole category', () {
      expect(searchCalculators('', categoryId: 'weaving').length, 8);
      expect(searchCalculators('', categoryId: 'spinning').length, 11);
    });

    test('query + filter narrows to that category only', () {
      // 'gsm' matches weaving/knitting/finishing/ttqc, not spinning.
      expect(searchCalculators('gsm', categoryId: 'spinning'), isEmpty);
      final weaving =
          searchCalculators('gsm', categoryId: 'weaving');
      expect(weaving.map((c) => c.id), contains('wv-gsm'));
      expect(
          weaving.every((c) => c.category == 'weaving'), isTrue);
    });

    test('no filter keeps the old behaviour', () {
      expect(searchCalculators(''), isEmpty);
      expect(searchCalculators('gsm').length,
          greaterThan(searchCalculators('gsm', categoryId: 'weaving').length));
    });
  });
}
