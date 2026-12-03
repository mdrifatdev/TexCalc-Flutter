import 'package:flutter_test/flutter_test.dart';
import 'package:texcalc/core/calculators.dart';
import 'package:texcalc/core/formulas.dart';

void main() {
  group('Finishing', () {
    test('shrinkage length, width and area', () {
      // 100 -> 97 cm = 3%, 150 -> 147 cm = 2%
      expect(FinishingFormulas.shrinkagePct(100, 97), 3);
      expect(FinishingFormulas.shrinkagePct(150, 147), 2);
      // Area: 1 - (97 x 147) / (100 x 150) = 4.94%
      expect(FinishingFormulas.areaShrinkagePct(100, 97, 150, 147), closeTo(4.94, 0.01));
    });
    test('stenter production m/hr, kg/hr, m/shift', () {
      // 40 m/min x 60 x 80% = 1920 m/hr
      expect(FinishingFormulas.stenterMetersPerHour(40, 80), 1920);
      // 1920 x 1.6 m x 180 GSM / 1000 = 552.96 kg/hr
      expect(FinishingFormulas.stenterKgPerHour(1920, 1.6, 180), closeTo(552.96, 0.01));
      expect(1920 * 8, 15360);
    });
    test('GSM after finishing', () {
      // 150 x 1.05 / (0.97 x 0.98) = 165.68 g/m2
      final after = FinishingFormulas.gsmAfterFinishing(150, 3, 2, 5);
      expect(after, closeTo(165.68, 0.01));
      expect(FinishingFormulas.gsmChangePct(150, after), closeTo(10.46, 0.01));
    });
    test('pad pick-up and chemical', () {
      // (170 - 100) / 100 = 70% pick-up
      expect(FinishingFormulas.pickupPct(100, 170), 70);
      // 70% x 50 g/L / 100 = 35 g chemical per kg fabric
      expect(FinishingFormulas.chemicalPerKgFabric(70, 50), 35);
      // 35 g/kg x 100 kg = 3.5 kg
      expect(FinishingFormulas.totalChemicalKg(35, 100), 3.5);
    });
  });

  group('Printing', () {
    test('paste consumption', () {
      // 1000 m2 x 60% = 600 m2 printed
      expect(PrintingFormulas.printedAreaM2(1000, 60), 600);
      // 600 x 120 g/m2 / 1000 = 72 kg
      expect(PrintingFormulas.pasteTotalKg(600, 120), 72);
      // 72 kg / 2000 pcs = 36 g/pc
      expect(PrintingFormulas.pastePerPieceG(72, 2000), 36);
    });
    test('screen repeat from cylinder diameter', () {
      // 8-inch screen: pi x 203.6 mm = 639.63 mm repeat
      expect(PrintingFormulas.repeatLengthMm(203.6), closeTo(639.63, 0.05));
      expect(PrintingFormulas.repeatsPerMetre(639.63), closeTo(1.563, 0.005));
    });
    test('print production m/hr, pcs/hr, paste kg/hr', () {
      // 40 m/min x 60 x 75% = 1800 m/hr
      expect(PrintingFormulas.printMetersPerHour(40, 75), 1800);
      expect(PrintingFormulas.printPiecesPerHour(1800, 2.5), 720);
      // 1800 x 1.5 m x 120 g/m2 / 1000 = 324 kg/hr
      expect(PrintingFormulas.pastePerHourKg(1800, 1.5, 120), 324);
    });
  });

  group('Spinning Prep', () {
    test('blowroom production', () {
      // 25 m/min x 60 x 450 g/m / 1000 x 85% = 573.75 kg/hr
      expect(SpinningPrepFormulas.blowroomKgPerHour(25, 450, 85), closeTo(573.75, 0.01));
      expect(SpinningPrepFormulas.kgPerShift(573.75, 8), 4590);
    });
    test('carding production and grain/yd conversion', () {
      // 70 grains/yd = 70 x 0.0648 / 0.9144 = 4.96 g/m
      expect(SpinningPrepFormulas.grainsYdToGM(70), closeTo(4.96, 0.01));
      // 150 m/min x 60 x 4.96 g/m / 1000 x 85% = 37.95 kg/hr
      expect(SpinningPrepFormulas.cardingKgPerHour(150, 70, 85), closeTo(37.95, 0.05));
      expect(SpinningPrepFormulas.kgPerShift(37.95, 8), closeTo(303.6, 0.1));
    });
    test('draw frame draft and production', () {
      // Draft = (8 x 4.5) / 4.5 = 8
      expect(SpinningPrepFormulas.drawFrameDraft(8, 4.5, 4.5), 8);
      // 4.5 g/m = 63.5 grains/yd
      expect(SpinningPrepFormulas.gmToGrainsYd(4.5), closeTo(63.5, 0.1));
      // 300 m/min x 60 x 4.5 g/m / 1000 x 80% = 64.8 kg/hr
      expect(SpinningPrepFormulas.drawFrameKgPerHour(300, 4.5, 80), closeTo(64.8, 0.01));
    });
    test('comber noil and production', () {
      // Fed: 300 nips x 6 mm x 70 g/m x 60 / 1e6 = 7.56 kg/hr
      final fed = SpinningPrepFormulas.comberLapFedKgPerHour(300, 6, 70);
      expect(fed, closeTo(7.56, 0.01));
      // Net: 7.56 x 0.85 x 0.85 = 5.46 kg/hr
      expect(SpinningPrepFormulas.comberNetKgPerHour(fed, 15, 85), closeTo(5.46, 0.01));
      // Noil: 7.56 x 0.15 x 0.85 = 0.96 kg/hr
      expect(SpinningPrepFormulas.comberNoilKgPerHour(fed, 15, 85), closeTo(0.96, 0.01));
      expect(SpinningPrepFormulas.noilPct(15, 100), 15);
    });
  });

  group('Weaving Prep', () {
    test('warping production m/hr, kg/hr, beam time', () {
      // 600 m/min x 60 x 70% = 25,200 m/hr
      expect(WeavingPrepFormulas.warpingMetersPerHour(600, 70), 25200);
      // 25,200 x 5000 ends x 19.6833 tex / 1e6 = 2480.1 kg/hr
      expect(WeavingPrepFormulas.warpingKgPerHour(25200, 5000, SpinningFormulas.neToTex(30)),
          closeTo(2480.1, 0.1));
      // 10,000 m beam / 25,200 m/hr = 0.397 hr
      expect(WeavingPrepFormulas.warpingBeamHours(10000, 25200), closeTo(0.397, 0.005));
    });
    test('sizing pick-up, add-on and weights', () {
      // Add-on = 90% pick-up x 11% conc / 100 = 9.9%
      expect(WeavingPrepFormulas.sizeAddonPct(90, 11), closeTo(9.9, 0.01));
      // Sized = 1000 x 1.099 = 1099 kg; dry size = 99 kg; liquor = 900 kg
      expect(WeavingPrepFormulas.sizedWeightKg(1000, 9.9), closeTo(1099, 0.01));
      expect(WeavingPrepFormulas.drySizeKg(1000, 9.9), closeTo(99, 0.01));
      expect(WeavingPrepFormulas.sizeLiquorKg(1000, 90), 900);
    });
    test('winding production', () {
      // Speed = pi x 0.09 m x 1500 RPM = 424.12 m/min
      expect(WeavingPrepFormulas.windingSpeedMMin(0.09, 1500), closeTo(424.12, 0.05));
      // Per drum: 424.12 x 60 x 19.6833 / 1e6 x 80% = 0.40 kg/hr
      final perDrum = WeavingPrepFormulas.windingKgPerHourDrum(
          424.12, SpinningFormulas.neToTex(30), 80);
      expect(perDrum, closeTo(0.4, 0.01));
      // 60 drums = 24.04 kg/hr
      expect(WeavingPrepFormulas.windingTotalKgPerHour(perDrum, 60), closeTo(24.04, 0.05));
    });
  });

  group('Industrial Engineering', () {
    test('SMV from observed time, rating and allowances', () {
      // Normal = 10 x 110% = 11 min; SMV = 11 x 1.15 = 12.65 min
      expect(IeFormulas.normalTimeMin(10, 110), 11);
      expect(IeFormulas.smvMin(10, 110, 15), closeTo(12.65, 0.01));
      expect(IeFormulas.piecesPerHour(12.65), closeTo(4.74, 0.01));
    });
    test('line balancing: takt, operators, balance efficiency', () {
      // Takt = 480 / 1000 = 0.48 min/pc
      expect(IeFormulas.taktTimeMin(480, 1000), closeTo(0.48, 0.01));
      // Operators = 12 x 1000 / 480 = 25
      expect(IeFormulas.operatorsRequired(12, 1000, 480), 25);
      // Balance = 25 / 30 = 83.33%
      expect(IeFormulas.balanceEfficiencyPct(25, 30), closeTo(83.33, 0.01));
    });
    test('manpower requirement and capacity', () {
      // (800 x 12) / (480 x 0.75) = 26.67 -> 27 operators
      expect(IeFormulas.manpowerRequired(800, 12, 480, 75), closeTo(26.67, 0.01));
      // 30 operators x 480 x 0.75 / 12 = 900 pcs/day
      expect(IeFormulas.lineCapacityPcs(30, 480, 75, 12), 900);
    });
    test('OEE from availability, performance and quality', () {
      // Availability = (480 - 48) / 480 = 90%
      expect(IeFormulas.oeeAvailabilityPct(480, 48), 90);
      // Performance = (0.48 x 765) / 432 = 85%
      expect(IeFormulas.oeePerformancePct(0.48, 765, 432), closeTo(85, 0.01));
      // Quality = 750 / 765 = 98.04%
      expect(IeFormulas.oeeQualityPct(750, 765), closeTo(98.04, 0.01));
      // OEE = 90 x 85 x 98.04 / 10,000 = 75.0%
      expect(IeFormulas.oeePct(90, 85, 98.04), closeTo(75.0, 0.05));
    });
  });

  group('New sections registry', () {
    test('five new categories each have their calculators', () {
      expect(calculatorsForCategory('finishing').length, 4);
      expect(calculatorsForCategory('printing').length, 3);
      expect(calculatorsForCategory('spinning-prep').length, 4);
      expect(calculatorsForCategory('weaving-prep').length, 3);
      expect(calculatorsForCategory('ie').length, 4);
      expect(categories.length, 12);
    });
    test('51 calculators with unique ids', () {
      expect(allCalculators.length, 51);
      final ids = allCalculators.map((c) => c.id).toSet();
      expect(ids.length, allCalculators.length);
    });
  });
}
