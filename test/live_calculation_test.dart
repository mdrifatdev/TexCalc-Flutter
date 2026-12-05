// Live auto-calculation: tryCompute parses raw input strings and runs a
// calculator's compute function, or returns null for missing/invalid
// input — the page calls it on every keystroke so results appear as the
// user types.
import 'package:flutter_test/flutter_test.dart';
import 'package:texcalc/core/calculators.dart';

void main() {
  group('tryCompute — live auto-calculation', () {
    final twist = findCalculator('sp-twist')!;

    test('valid inputs compute: TF 4.5, Ne 30 → TPI 24.65', () {
      final results =
          tryCompute(twist, {'tf': '4.5', 'ne': '30', 'tpi': '24'});
      expect(results, isNotNull);
      expect(results!.first.value, '24.65');
    });

    test('a missing input returns null, never a partial result', () {
      expect(tryCompute(twist, {'tf': '4.5', 'ne': '30'}), isNull);
    });

    test('a cleared field returns null', () {
      expect(
          tryCompute(twist, {'tf': '', 'ne': '30', 'tpi': '24'}), isNull);
    });

    test('half-typed input returns null, never crashes', () {
      expect(
          tryCompute(twist, {'tf': '.', 'ne': '30', 'tpi': '24'}), isNull);
      expect(
          tryCompute(twist, {'tf': '-', 'ne': '30', 'tpi': '24'}), isNull);
      expect(
          tryCompute(twist, {'tf': 'abc', 'ne': '30', 'tpi': '24'}), isNull);
    });

    test('a throwing compute returns null instead of crashing', () {
      final bad = CalcDef(
        id: 'test-throw',
        category: 'spinning',
        titleBn: 'x',
        titleEn: 'x',
        formulaBn: 'x',
        formulaEn: 'x',
        inputs: const [
          CalcInput(key: 'a', labelBn: 'a', labelEn: 'a'),
        ],
        compute: (v, _) => throw StateError('boom'),
      );
      expect(tryCompute(bad, {'a': '1'}), isNull);
    });

    test('every calculator survives live input: all inputs "1" never throws',
        () {
      for (final def in allCalculators) {
        if (def.special.isNotEmpty) continue;
        expect(
          () => tryCompute(def, {for (final i in def.inputs) i.key: '1'}),
          returnsNormally,
          reason: def.id,
        );
      }
    });

    test('every calculator clears on a missing input', () {
      for (final def in allCalculators) {
        if (def.special.isNotEmpty || def.inputs.isEmpty) continue;
        final raw = {for (final i in def.inputs) i.key: '1'};
        raw[def.inputs.first.key] = '';
        expect(tryCompute(def, raw), isNull, reason: def.id);
      }
    });

    test('every calculator computes valid results from its defaults', () {
      // The page opens with defaults filled in, so the first paint must
      // already show real results — never a null or a "—" value.
      for (final def in allCalculators) {
        if (def.special.isNotEmpty) continue;
        final raw = {
          for (final i in def.inputs)
            i.key: (i.defaultValue ?? 1).toString(),
        };
        final results = tryCompute(def, raw);
        expect(results, isNotNull, reason: '${def.id}: no results');
        expect(results!.any((r) => r.value == '—'), isFalse,
            reason: '${def.id}: a result is —');
      }
    });
  });
}
