import 'package:flutter_test/flutter_test.dart';
import 'package:texcalc/core/aql.dart';
import 'package:texcalc/core/calculators.dart';
import 'package:texcalc/core/formulas.dart';

void main() {
  group('Count conversion (ported from formulas.js)', () {
    test('Ne 30 -> Tex 19.68, Denier 177.17, Nm 50.79', () {
      expect(SpinningFormulas.neToTex(30), closeTo(19.6833, 0.001));
      expect(SpinningFormulas.neToDenier(30), closeTo(177.1667, 0.001));
      expect(SpinningFormulas.neToNm(30), closeTo(50.79, 0.001));
    });
    test('round-trip Tex -> Ne', () {
      final tex = SpinningFormulas.neToTex(30);
      expect(SpinningFormulas.texToNe(tex), closeTo(30, 0.001));
    });
    test('convertCount returns all four systems', () {
      final all = SpinningFormulas.convertCount(30, 'Ne');
      expect(all.keys.toSet(), {'Ne', 'Tex', 'Denier', 'Nm'});
    });
  });

  group('Spinning', () {
    test('TPI = TF x sqrt(Ne)', () {
      expect(SpinningFormulas.tpi(4.5, 30), closeTo(24.65, 0.01));
      expect(SpinningFormulas.twistFactor(24.65, 30), closeTo(4.5, 0.01));
    });
    test('RKM and CSP', () {
      expect(SpinningFormulas.yarnRkm(120, 30), 4.0);
      expect(SpinningFormulas.csp(30, 120), 3600);
    });
  });

  group('Weaving', () {
    test('GSM formula', () {
      // (100/30 + 80/30) * 25.6 * 1.05 = 161.28
      expect(WeavingFormulas.gsm(100, 30, 80, 30, 1.05), closeTo(161.28, 0.01));
    });
    test('cover factor', () {
      expect(WeavingFormulas.coverFactor(100, 30, 80, 30), closeTo(32.86, 0.01));
    });
  });

  group('Knitting', () {
    test('GSM = (WPI x CPI x SL x Tex) / 100', () {
      expect(KnittingFormulas.gsm(22, 28, 0.28, 20), closeTo(34.50, 0.01));
    });
    test('single jersey returns needles and kg/shift', () {
      final res = KnittingFormulas.singleJerseyProduction(30, 24, 25, 2.8, 30, 85, 90, 12);
      expect(res.needles, 2262);
      expect(res.kgShift, greaterThan(0));
      expect(res.kgHr, closeTo(res.kgShift / 12, 0.001));
    });
  });

  group('Dyeing', () {
    test('liquor ratio and salt dosage', () {
      expect(DyeingFormulas.liquorRatio(1000, 100), 10);
      expect(DyeingFormulas.saltDosage(100, 1.5), 8000);
      expect(DyeingFormulas.dyeQuantityKg(2, 100), 2);
    });
  });

  group('Garments', () {
    test('fabric consumption', () {
      // (70+5) x (55+5) x 180 / 10,000,000 = 0.081 kg/pc
      expect(GarmentsFormulas.fabricConsumption(70, 55, 5, 5, 180), closeTo(0.081, 0.0001));
    });
    test('daily target', () {
      expect(GarmentsFormulas.dailyTarget(30, 8, 12, 70), closeTo(840, 0.01));
    });
  });

  group('TTQC / AQL (ISO 2859-1)', () {
    test('lot 1000, AQL 2.5, G2 -> sample 80, Ac 5, Re 6', () {
      final res = getAqlResult(1000, '2.5', 'G2')!;
      expect(res.sample, 80);
      expect(res.accept, 5);
      expect(res.reject, 6);
      expect(res.range, '501 – 1200');
    });
    test('lot below 2 returns null', () {
      expect(getAqlResult(1, '2.5', 'G2'), isNull);
    });
    test('4-point grade', () {
      expect(TtqcFormulas.gradeFromPoints(14), 'A (Pass)');
      expect(TtqcFormulas.gradeFromPoints(30), 'B (Accept)');
      expect(TtqcFormulas.gradeFromPoints(50), 'C (Reject)');
    });
  });

  group('Registry', () {
    test('every category has at least one calculator', () {
      for (final cat in categories) {
        expect(calculatorsForCategory(cat.id), isNotEmpty, reason: cat.id);
      }
    });
    test('all calculators have a title and formula', () {
      for (final c in allCalculators) {
        expect(c.titleEn, isNotEmpty);
        expect(c.formulaEn, isNotEmpty);
      }
    });
  });
}
