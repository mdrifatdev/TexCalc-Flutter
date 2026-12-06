import 'package:flutter_test/flutter_test.dart';
import 'package:texcalc/core/calculators.dart';
import 'package:texcalc/core/formulas.dart';

void main() {
  group('Traveler Speed', () {
    test('42 mm ring at 18,000 rpm = 39.58 m/s (Bracker/Rieter tables)', () {
      // pi x 42 x 18000 / 60000 = 39.5840 m/s
      expect(SpinningFormulas.travelerSpeedMs(18000, 42), closeTo(39.58, 0.01));
      // m/min: pi x 42 x 18000 / 1000 = 2375.04 m/min
      expect(SpinningFormulas.travelerSpeedMMin(18000, 42), closeTo(2375.04, 0.01));
    });
    test('40 m/s planning limit allows at most 18,189 rpm on a 42 mm ring', () {
      // 40 x 60000 / (pi x 42) = 18189.1 rpm
      expect(SpinningFormulas.maxSpindleRpm(42, 40), closeTo(18189, 1));
    });
    test('smaller ring is slower at the same spindle speed', () {
      // 34 mm ring at 18,000 rpm: pi x 34 x 18000 / 60000 = 32.04 m/s
      expect(SpinningFormulas.travelerSpeedMs(18000, 34), closeTo(32.04, 0.01));
    });
  });

  group('Yarn Costing', () {
    test('cotton 200/kg, 8% waste, conversion 40, overhead 10 = 267.39/kg', () {
      // Cotton cost in yarn: 200 / (1 - 0.08) = 217.39
      expect(SpinningFormulas.cottonCostInYarn(200, 8), closeTo(217.39, 0.01));
      // Total: 217.39 + 40 + 10 = 267.39
      expect(SpinningFormulas.yarnCostPerKg(200, 8, 40, 10), closeTo(267.39, 0.01));
    });
    test('zero waste returns cotton price + conversion + overhead', () {
      expect(SpinningFormulas.yarnCostPerKg(200, 0, 40, 10), 250);
    });
  });

  group('Sewing Thread Consumption', () {
    test('lockstitch 301: 5 m seam, factor 2.5, 12 SPI, 15% waste, 1000 pcs', () {
      // Net per garment: 5 x 2.5 x (12/12) = 12.5 m
      expect(GarmentsFormulas.threadNetPerGarmentM(5, 2.5, 12), 12.5);
      // With waste: 12.5 x 1.15 = 14.375 m
      expect(GarmentsFormulas.threadPerGarmentM(5, 2.5, 12, 15), closeTo(14.375, 0.001));
      // Total: 14.375 x 1000 = 14375 m; weight at 30 tex: 14375 x 30 / 1000 = 431.25 g
      expect(GarmentsFormulas.threadWeightG(14375, 30), closeTo(431.25, 0.01));
      // Cones: ceil(14375 / 5000) = 3
      expect(GarmentsFormulas.conesRequired(14375, 5000), 3);
    });
    test('textileschool worked example: 250 cm seam, 301, 15% waste, 1000 pcs', () {
      // 2.5 m x 2.5 = 6.25 m net; x 1.15 = 7.1875 m per garment
      expect(GarmentsFormulas.threadNetPerGarmentM(2.5, 2.5, 12), 6.25);
      expect(GarmentsFormulas.threadPerGarmentM(2.5, 2.5, 12, 15), closeTo(7.1875, 0.0001));
      // Total 7187.5 m; weight at 30 tex = 215.625 g; cones = ceil(7187.5/5000) = 2
      expect(GarmentsFormulas.threadWeightG(7187.5, 30), closeTo(215.63, 0.01));
      expect(GarmentsFormulas.conesRequired(7187.5, 5000), 2);
    });
    test('overlock 504 factor 14 needs far more thread than lockstitch', () {
      // 5 m x 14 x 1.15 = 80.5 m per garment vs 14.375 m for lockstitch
      expect(GarmentsFormulas.threadPerGarmentM(5, 14, 12, 15), closeTo(80.5, 0.01));
    });
  });

  group('Fabric Costing', () {
    test('build-up: 250+40+60+20, 10% OH, 10% profit, 180 GSM, 1.5 m width', () {
      // Base: 250 + 40 + 60 + 20 = 370
      expect(GarmentsFormulas.fabricCostBasePerKg(250, 40, 60, 20), 370);
      // With overhead and profit: 370 x 1.1 x 1.1 = 447.7 per kg
      expect(GarmentsFormulas.fabricCostPerKg(250, 40, 60, 20, 10, 10), closeTo(447.7, 0.01));
      // Per metre: 447.7 x 180 x 1.5 / 1000 = 120.88
      expect(GarmentsFormulas.fabricCostPerMeter(447.7, 180, 1.5), closeTo(120.88, 0.01));
    });
  });

  group('Dye & Chemical Cost', () {
    test('100 kg, 2% OWF dye at 800/kg, 60 g/L chem at LR 10, 50/kg', () {
      // Dye: 100 x 2/100 = 2 kg -> 2 x 800 = 1600
      expect(DyeingFormulas.dyeQuantityKg(2, 100), 2);
      expect(DyeingFormulas.dyeCostTotal(100, 2, 800), 1600);
      // Chemical: 60 x 10 x 100 / 1000 = 60 kg -> 60 x 50 = 3000
      expect(DyeingFormulas.chemQtyKg(60, 10, 100), 60);
      expect(DyeingFormulas.chemCostTotal(60, 10, 100, 50), 3000);
      // Total 4600 -> 46 per kg fabric
      expect((1600 + 3000) / 100, 46);
    });
    test('per-kg cost scales with OWF% and dose, not with batch size', () {
      // Dye cost per kg fabric: 2/100 x 800 = 16; chem per kg: 60 x 10 / 1000 x 50 = 30
      expect(DyeingFormulas.dyeCostTotal(1, 2, 800), 16);
      expect(DyeingFormulas.chemCostTotal(60, 10, 1, 50), 30);
    });
  });

  group('Registry', () {
    test('67 calculators with unique ids', () {
      expect(allCalculators.length, 67);
      final ids = allCalculators.map((c) => c.id).toSet();
      expect(ids.length, allCalculators.length);
    });
    test('new calculators resolve and carry Bn/En titles', () {
      for (final id in ['sp-traveler', 'sp-yarn-cost', 'gm-thread', 'gm-fabric-cost', 'dy-cost']) {
        final c = findCalculator(id);
        expect(c, isNotNull, reason: id);
        expect(c!.titleBn, isNotEmpty);
        expect(c.titleEn, isNotEmpty);
        expect(c.formulaEn, isNotEmpty);
        expect(c.inputs, isNotEmpty);
      }
    });
    test('category counts after adding the 5 calculators', () {
      expect(calculatorsForCategory('spinning').length, 11);
      expect(calculatorsForCategory('garments').length, 11);
      expect(calculatorsForCategory('dyeing').length, 6);
    });
  });
}
