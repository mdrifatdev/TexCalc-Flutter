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
      // RKM = single-yarn breaking load (g) / tex:
      // (120 lb / 120 yarns x 453.592 g/lb) / (590.5 / 30) = 23.05 km
      expect(SpinningFormulas.yarnRkm(120, 30), closeTo(23.05, 0.01));
      expect(SpinningFormulas.csp(30, 120), 3600);
    });
  });

  group('Weaving', () {
    test('GSM formula', () {
      // (100/30 + 80/30) * 23.25 * 1.05 = 146.48
      expect(WeavingFormulas.gsm(100, 30, 80, 30, 1.05), closeTo(146.48, 0.01));
    });
    test('cover factor', () {
      expect(WeavingFormulas.coverFactor(100, 30, 80, 30), closeTo(32.86, 0.01));
    });
  });

  group('Knitting', () {
    test('GSM = (WPI x CPI x SL(mm) x Tex x 1550) / 1e6', () {
      // 22 x 28 x 2.8 mm x 20 tex x 1550 / 1e6 = 53.47
      expect(KnittingFormulas.gsm(22, 28, 0.28, 20), closeTo(53.47, 0.01));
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
      // Salt is dosed per litre of bath: 1000 L x 80 g/L (1.5% shade) = 80000 g
      expect(DyeingFormulas.saltDosage(1000, 1.5), 80000);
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

  group('Corrected spinning formulas', () {
    test('hank weight: 10 hanks of 30Ne = 0.151 kg', () {
      expect(SpinningFormulas.hankToKg(10, 30), closeTo(0.1512, 0.0001));
    });
    test('roving hank from weight and length', () {
      expect(SpinningFormulas.rovingHank(500, 1000), closeTo(1.08, 0.01));
    });
    test('ring frame production per spindle', () {
      final res = SpinningFormulas.ringFrameProduction(18000, 4.5, 30, 95, 8);
      expect(res.kgShift, closeTo(0.166, 0.001));
      expect(res.hanksShift, closeTo(11.01, 0.01));
    });
    test('yarn diameter from Ne and back', () {
      expect(SpinningFormulas.yarnDiameterMm(30), closeTo(0.166, 0.001));
      expect(SpinningFormulas.neFromDiameterMm(0.166), closeTo(29.85, 0.01));
    });
    test('bobbin weight', () {
      expect(SpinningFormulas.bobbinWeightG(1000, 30), closeTo(18.0, 0.01));
    });
  });

  group('Corrected weaving formulas', () {
    test('warp and weft weight in kg', () {
      expect(WeavingFormulas.warpWeightKg(100, 60, 100, 30), closeTo(10.8, 0.01));
      expect(WeavingFormulas.weftWeightKg(80, 60, 100, 30), closeTo(8.64, 0.01));
    });
    test('loom production in metres per day', () {
      // 200 ppm x 24 h x 90% / 80 PPI = 3240 inches = 82.30 m
      expect(WeavingFormulas.productionMeterDay(200, 24, 90, 80), closeTo(82.30, 0.01));
    });
    test('reed, roll length and oz/yd2', () {
      expect(WeavingFormulas.epiFromReed(50, 2), 100);
      expect(WeavingFormulas.reedWidth(60, 5), 63);
      expect(WeavingFormulas.rollLengthM(100, 180, 1.5), closeTo(370.37, 0.01));
      expect(WeavingFormulas.ozPerSqYard(180), closeTo(5.31, 0.01));
    });
  });

  group('Corrected knitting formulas', () {
    test('loop density per cm2 and tightness factor', () {
      expect(KnittingFormulas.loopDensity(22, 28), closeTo(95.48, 0.01));
      expect(KnittingFormulas.tightnessFactor(20, 0.28), closeTo(1.6, 0.01));
    });
    test('yarn per square metre', () {
      expect(KnittingFormulas.yarnPerSqM(22, 28, 0.28), closeTo(2673, 1));
    });
    test('production per shift needs the needle count', () {
      expect(KnittingFormulas.productionKgShift(25, 72, 2262, 0.28, 20, 12, 85),
          closeTo(139.54, 0.01));
    });
    test('yarn tex/Ne back-calculated from GSM', () {
      expect(KnittingFormulas.yarnTexFromGsm(180, 22, 28, 0.28), closeTo(67.33, 0.01));
      expect(KnittingFormulas.yarnNeFromGsm(180, 22, 28, 0.28), closeTo(8.77, 0.01));
    });
    test('machine production: yards/hr, lb/hr, width', () {
      expect(KnittingFormulas.yardsPerHour(25, 72, 28), closeTo(107.14, 0.01));
      expect(KnittingFormulas.poundsPerHour(25, 72, 2262, 0.11, 30), closeTo(29.62, 0.01));
      expect(KnittingFormulas.fabricWidthInch(2262, 22), closeTo(102.82, 0.01));
    });
    test('stitch length from course length and back', () {
      expect(KnittingFormulas.stitchLengthMmFromCourse(6.33, 2262), closeTo(2.8, 0.01));
      expect(KnittingFormulas.courseLengthM(2.8, 2262), closeTo(6.33, 0.01));
    });
  });

  group('Corrected dyeing formulas', () {
    test('chemical dosing from OWF%', () {
      // 2% on 100 kg = 2000 g
      expect(DyeingFormulas.chemDosing(2, 100), 2000);
    });
    test('bath volume, dilution, OWF% and fixation', () {
      expect(DyeingFormulas.winchVolume(2, 1), closeTo(1570.8, 0.1));
      expect(DyeingFormulas.dilution(10, 5, 1), 50);
      expect(DyeingFormulas.owfPercent(2000, 100), 2);
      expect(DyeingFormulas.fixationPct(95, 5), closeTo(94.74, 0.01));
    });
  });

  group('Corrected garments formulas', () {
    test('line efficiency from actual output', () {
      // (900 pcs x 12 SMV) / (30 workers x 480 min) x 100 = 75%
      expect(GarmentsFormulas.lineEfficiency(12, 30, 480, 900), closeTo(75, 0.01));
      expect(GarmentsFormulas.targetOutput(30, 480, 70, 12), 840);
    });
    test('costing: CM, total cost, profit, labour per piece', () {
      expect(GarmentsFormulas.cmCalculation(12, 0.5), 6);
      expect(GarmentsFormulas.cm(100, 30, 20, 10), closeTo(165, 0.01));
      expect(GarmentsFormulas.netProfit(200, 150), 25);
      expect(GarmentsFormulas.labourCostPerPiece(500, 100), 5);
    });
    test('line capacity, WIP and attendance', () {
      expect(GarmentsFormulas.lineCapacity(70, 30, 8, 12), 840);
      expect(GarmentsFormulas.wip(1000, 900), 100);
      expect(GarmentsFormulas.attendancePct(28, 30), closeTo(93.33, 0.01));
    });
  });

  group('Corrected TTQC formulas', () {
    test('4-point per 100 m2', () {
      expect(TtqcFormulas.fabric4pointPer100m(28, 200, 60), closeTo(10.05, 0.01));
    });
    test('defect rate, DHU and weighted DHU', () {
      // 15 defects in 1000 garments = 1.5%
      expect(TtqcFormulas.defectRate(15, 1000), closeTo(1.5, 0.001));
      expect(TtqcFormulas.dhu(15, 1000), closeTo(1.5, 0.001));
      // 2 critical (x3) + 8 major (x1.5) + 20 minor (x1) per 1000
      // garments = (6 + 12 + 20) / 1000 x 100 = 3.8% weighted DHU
      expect(TtqcFormulas.weightedDhu(2, 8, 20, 1000), closeTo(3.8, 0.01));
      expect(TtqcFormulas.passRate(985, 1000), closeTo(98.5, 0.001));
    });
    test('quality metrics: DPMO, FPY, CpK and audit score', () {
      // 25 defects in 10000 opportunities = 2500 DPMO
      final dpmo = TtqcFormulas.dpmo(25, 10000);
      expect(dpmo, 2500);
      expect(TtqcFormulas.firstPassYield(dpmo), closeTo(99.75, 0.01));
      // CpK = (USL - mean) / (3 x sigma) = 4 / 3 = 1.33
      expect(TtqcFormulas.cpk(4), closeTo(1.333, 0.01));
      // 3 NCs out of 50 checkpoints = 94%
      expect(TtqcFormulas.auditScore(3, 50), 94);
    });
  });

  group('Spinning quality: draft, blend, waste', () {
    test('draft, blend ratio, waste and yarn realisation', () {
      // delivery 8 / feed 1 = 8x draft
      expect(SpinningFormulas.draft(1, 8), 8);
      expect(SpinningFormulas.blendRatioPct(60, 100), 60);
      // 100 kg input, 92 kg output = 8% waste, 92% realisation
      expect(SpinningFormulas.wastePct(100, 92), 8);
      expect(SpinningFormulas.yarnRealisationPct(92, 100), 92);
    });
  });

  group('Dyeing recipe', () {
    test('recipe scaling and soda ash', () {
      // 500 g at a 100 kg batch, scaled to a 250 kg lot: 500 x 250/100
      expect(DyeingFormulas.recipeScaling(500, 100, 250), 1250);
      // 2% OWF soda ash on 100 kg fabric = 2000 g
      expect(DyeingFormulas.sodaAshG(2, 100), 2000);
    });
  });

  group('Unit conversions', () {
    test('length, weight and temperature', () {
      expect(UnitConverters.metersToYards(100), closeTo(109.361, 0.001));
      expect(UnitConverters.yardsToMeters(100), closeTo(91.44, 0.001));
      expect(UnitConverters.cmToInch(2.54), closeTo(1, 0.001));
      expect(UnitConverters.inchToCm(1), closeTo(2.54, 0.001));
      expect(UnitConverters.kgToLb(1), closeTo(2.20462, 0.00001));
      expect(UnitConverters.lbToKg(1), closeTo(0.4536, 0.0001));
      expect(UnitConverters.celsiusToFahrenheit(100), 212);
      expect(UnitConverters.fahrenheitToCelsius(212), closeTo(100, 0.001));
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
    test('63 calculators with unique ids', () {
      expect(allCalculators.length, 63);
      final ids = allCalculators.map((c) => c.id).toSet();
      expect(ids.length, allCalculators.length);
    });
  });
}
