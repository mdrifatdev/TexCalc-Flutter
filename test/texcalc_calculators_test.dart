import 'package:flutter_test/flutter_test.dart';
import 'package:texcalc/core/calculators.dart';
import 'package:texcalc/core/formulas.dart';

void main() {
  group('Yarn Sample Count', () {
    test('100 m sample weighing 2 g = Tex 20, Ne 29.53, Denier 180, Nm 50', () {
      // Tex = 2 x 1000 / 100 = 20; Ne = 590.5 / 20 = 29.525
      expect(SpinningFormulas.sampleTex(100, 2), 20);
      final c = SpinningFormulas.sampleCount(100, 2);
      expect(c['Tex'], 20);
      expect(c['Ne'], closeTo(29.53, 0.01));
      expect(c['Denier'], 180);
      expect(c['Nm'], 50);
    });
    test('heavier sample gives coarser count', () {
      // 50 m weighing 5 g -> Tex = 5 x 1000 / 50 = 100; Ne = 590.5 / 100 = 5.905
      expect(SpinningFormulas.sampleTex(50, 5), 100);
      expect(SpinningFormulas.sampleCount(50, 5)['Ne'], closeTo(5.91, 0.01));
    });
  });

  group('Fabric Sample GSM', () {
    test('1.80 g from a 100 cm² cutter = 180 GSM (ISO 3801 / ASTM D3776)', () {
      // GSM = 1.8 x 10,000 / 100 = 180; oz/yd² = 180 / 33.906 = 5.31
      expect(TtqcFormulas.sampleGsm(1.8, 100), 180);
      expect(WeavingFormulas.ozPerSqYard(180), closeTo(5.31, 0.01));
    });
    test('larger specimen area uses the same formula, not the x100 shortcut', () {
      // 9 g from 500 cm² -> 9 x 10,000 / 500 = 180 (x100 would wrongly give 900)
      expect(TtqcFormulas.sampleGsm(9, 500), 180);
    });
  });

  group('Yarn Doubling', () {
    test('two 30 Ne singles double to 15 Ne, 50/50 share', () {
      // 1/R = 1/30 + 1/30 -> R = 15; Tex = 590.5 / 15 = 39.37
      expect(SpinningFormulas.doublingResultantNe(30, 30), 15);
      expect(SpinningFormulas.neToTex(15), closeTo(39.37, 0.01));
      expect(SpinningFormulas.doublingSharePct(30, 30), 50);
    });
    test('unequal ply 24 Ne + 36 Ne = 14.4 Ne (standard worked example)', () {
      // 1/R = 1/24 + 1/36 = 0.069444 -> R = 14.4
      expect(SpinningFormulas.doublingResultantNe(24, 36), closeTo(14.4, 0.01));
      // Shares follow linear density: 24 Ne = 24.60 tex, 36 Ne = 16.40 tex
      expect(SpinningFormulas.doublingSharePct(24, 36), closeTo(60, 0.01));
    });
    test('direct system adds: 40 + 76 denier = 116 denier', () {
      expect(SpinningFormulas.doublingResultantTex(40, 76), 116);
    });
  });

  group('Jacquard Design Size', () {
    test('textileschool worked example: 6144 hooks, 40 ends/cm x 150 cm, 4 repeats', () {
      // Total ends = 40 x 150 = 6000; ends/repeat = 6000 / 4 = 1500
      expect(WeavingFormulas.jacquardTotalEnds(40, 150), 6000);
      expect(WeavingFormulas.jacquardEndsPerRepeat(6000, 4), 1500);
      // Repeat width = 1500 / 40 = 37.5 cm
      expect(WeavingFormulas.jacquardRepeatWidthCm(1500, 40), 37.5);
      // Utilisation = 6000 / 6144 x 100 = 97.66%; spare = 144
      expect(WeavingFormulas.jacquardHookUtilisationPct(6000, 6144), closeTo(97.66, 0.01));
      expect(WeavingFormulas.jacquardSpareHooks(6144, 6000), 144);
      // Max repeat height = 20,000 picks / 30 picks/cm = 666.67 cm
      expect(WeavingFormulas.jacquardMaxRepeatHeightCm(20000, 30), closeTo(666.67, 0.01));
    });
    test('2400 hooks at 40 ends/cm repeat every 60 cm', () {
      // textileschool.com: 2,400 hooks at 40 ends per cm repeat every 60 cm
      expect(WeavingFormulas.jacquardRepeatWidthCm(2400, 40), 60);
    });
  });

  group('Jacquard Harness Factors', () {
    test('400-hook tie at 40 cords/cm, 10% contraction = 10 cm loom, 9 cm finished', () {
      // Classic jacquard design calculation: 400 / 40 = 10 cm; 10 x 0.9 = 9 cm
      expect(WeavingFormulas.harnessRepeatWidthLoomCm(400, 40), 10);
      expect(WeavingFormulas.harnessFinishedRepeatWidthCm(10, 10), 9);
    });
    test('150 cm cloth at 10 cm repeat = 15 repeats, 6000 ends, 6000 harness cords', () {
      expect(WeavingFormulas.harnessRepeatsAcross(150, 10), 15);
      expect(WeavingFormulas.jacquardTotalEnds(40, 150), 6000);
    });
  });

  group('Fabric Specification Comparison', () {
    test('A vs B: cover factors 32.86 vs 33.20, GSM +11.11%, CF +1.03%', () {
      // A: 100/√30 + 80/√30 = 180/5.477 = 32.86
      final cfA = WeavingFormulas.coverFactor(100, 30, 80, 30);
      expect(cfA, closeTo(32.86, 0.01));
      // B: 120/√40 + 90/√40 = 210/6.325 = 33.20
      final cfB = WeavingFormulas.coverFactor(120, 40, 90, 40);
      expect(cfB, closeTo(33.20, 0.01));
      // GSM diff: (200 - 180) / 180 x 100 = 11.11%; CF diff: 1.03%
      expect((200 - 180) / 180 * 100, closeTo(11.11, 0.01));
      expect((cfB - cfA) / cfA * 100, closeTo(1.03, 0.01));
    });
  });

  group('Fuel & Emissions', () {
    test('10 L/hr diesel for 8 hr at 100/unit, DEFRA 2.68 kg CO2/L', () {
      // Total = 10 x 8 = 80 L; cost = 80 x 100 = 8000; CO2 = 80 x 2.68 = 214.4 kg
      expect(IeFormulas.fuelTotalUsed(10, 8), 80);
      expect(IeFormulas.fuelTotalCost(80, 100), 8000);
      expect(IeFormulas.fuelCo2Kg(80, 2.68), closeTo(214.4, 0.01));
      expect(IeFormulas.fuelCo2Kg(10, 2.68), closeTo(26.8, 0.01));
    });
    test('natural gas at DEFRA 2.04 kg CO2/m³', () {
      // 80 m³ x 2.04 = 163.2 kg CO2
      expect(IeFormulas.fuelCo2Kg(80, 2.04), closeTo(163.2, 0.01));
    });
  });

  group('Registry', () {
    test('67 calculators with unique ids', () {
      expect(allCalculators.length, 67);
      final ids = allCalculators.map((c) => c.id).toSet();
      expect(ids.length, allCalculators.length);
    });
    test('new calculators resolve and carry Bn/En titles', () {
      for (final id in [
        'sp-sample-count',
        'sp-doubling',
        'wv-jacquard-size',
        'wv-jacquard-harness',
        'wv-fabric-compare',
        'tt-sample-gsm',
        'ie-fuel',
      ]) {
        final c = findCalculator(id);
        expect(c, isNotNull, reason: id);
        expect(c!.titleBn, isNotEmpty);
        expect(c.titleEn, isNotEmpty);
        expect(c.formulaEn, isNotEmpty);
        expect(c.inputs, isNotEmpty);
      }
    });
    test('category counts after adding the 7 calculators', () {
      expect(calculatorsForCategory('spinning').length, 11);
      expect(calculatorsForCategory('weaving').length, 8);
      expect(calculatorsForCategory('ttqc').length, 5);
      expect(calculatorsForCategory('ie').length, 5);
    });
  });
}
