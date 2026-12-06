import 'package:flutter_test/flutter_test.dart';
import 'package:texcalc/core/costing.dart';

// Ported from the verified standalone draft engine
// (~/workspace/garment-costing/test/costing_test.dart, 29/29 passing).
// Only the functions ported to TexCalc are tested here: the draft's
// lineEfficiencyPct, targetOutput, piecesPerHourPerOperator,
// linePiecesPerHour and operatorsRequired tests are NOT ported, because
// those functions are not ported (TexCalc already covers them).

void main() {
  group('SmvOperation', () {
    test('basic time and SMV — worked example', () {
      // Observed 0.50 min, rating 80%, allowance 15%:
      // basic = 0.50 x 80 / 100 = 0.40 min
      // SMV   = 0.40 x (1 + 15 / 100) = 0.40 x 1.15 = 0.46 min
      const op = SmvOperation(
        name: 'Side seam',
        observedMin: 0.50,
        ratingPct: 80,
        allowancePct: 15,
      );
      expect(op.basicMin, closeTo(0.40, 1e-9));
      expect(op.smvMin, closeTo(0.46, 1e-9));
    });

    test('rating above 100 lengthens basic time', () {
      // Observed 0.214 min at rating 110: basic = 0.214 x 1.10 = 0.2354.
      const op = SmvOperation(
        name: 'Fast operator',
        observedMin: 0.214,
        ratingPct: 110,
        allowancePct: 0,
      );
      expect(op.basicMin, closeTo(0.2354, 1e-9));
      expect(op.smvMin, closeTo(0.2354, 1e-9));
    });

    test('throws on non-positive observed time or rating, negative allowance', () {
      expect(
        () => const SmvOperation(
          name: 'x',
          observedMin: 0,
          ratingPct: 100,
          allowancePct: 10,
        ).smvMin,
        throwsArgumentError,
      );
      expect(
        () => const SmvOperation(
          name: 'x',
          observedMin: -0.5,
          ratingPct: 100,
          allowancePct: 10,
        ).basicMin,
        throwsArgumentError,
      );
      expect(
        () => const SmvOperation(
          name: 'x',
          observedMin: 0.5,
          ratingPct: 0,
          allowancePct: 10,
        ).basicMin,
        throwsArgumentError,
      );
      expect(
        () => const SmvOperation(
          name: 'x',
          observedMin: 0.5,
          ratingPct: 100,
          allowancePct: -5,
        ).smvMin,
        throwsArgumentError,
      );
    });
  });

  group('garmentSmv and bottleneckOperation', () {
    test('garment SMV is the sum of operation SMVs', () {
      // Op 1: 0.50 obs, 80 rating, 15% allowance -> 0.46
      // Op 2: 0.60 obs, 90 rating, 10% allowance -> basic 0.54, SMV 0.594
      // Total = 0.46 + 0.594 = 1.054
      const ops = [
        SmvOperation(
          name: 'Side seam',
          observedMin: 0.50,
          ratingPct: 80,
          allowancePct: 15,
        ),
        SmvOperation(
          name: 'Hem',
          observedMin: 0.60,
          ratingPct: 90,
          allowancePct: 10,
        ),
      ];
      expect(garmentSmv(ops), closeTo(1.054, 1e-9));
    });

    test('empty list gives 0.0 and null bottleneck', () {
      expect(garmentSmv(const []), 0.0);
      expect(bottleneckOperation(const []), isNull);
    });

    test('bottleneck is the operation with the largest SMV', () {
      const ops = [
        SmvOperation(
          name: 'Side seam',
          observedMin: 0.50,
          ratingPct: 80,
          allowancePct: 15,
        ), // 0.46
        SmvOperation(
          name: 'Hem',
          observedMin: 0.60,
          ratingPct: 90,
          allowancePct: 10,
        ), // 0.594
        SmvOperation(
          name: 'Label',
          observedMin: 0.10,
          ratingPct: 100,
          allowancePct: 10,
        ), // 0.11
      ];
      expect(bottleneckOperation(ops)?.name, 'Hem');
      expect(bottleneckOperation(ops)?.smvMin, closeTo(0.594, 1e-9));
    });
  });

  group('labourCostPerMinute', () {
    test('worked example', () {
      // Salary \$150/mo, 26 days, 480 min/day:
      // cost/min = 150 / (26 x 480) = 150 / 12480 = 0.012019...
      expect(
        labourCostPerMinute(
          monthlySalaryPerOperator: 150,
          workingDaysPerMonth: 26,
          workingMinutesPerDay: 480,
        ),
        closeTo(0.0120192308, 1e-9),
      );
    });

    test('throws on negative salary, zero days or zero minutes', () {
      expect(
        () => labourCostPerMinute(
          monthlySalaryPerOperator: -1,
          workingDaysPerMonth: 26,
          workingMinutesPerDay: 480,
        ),
        throwsArgumentError,
      );
      expect(
        () => labourCostPerMinute(
          monthlySalaryPerOperator: 150,
          workingDaysPerMonth: 0,
          workingMinutesPerDay: 480,
        ),
        throwsArgumentError,
      );
      expect(
        () => labourCostPerMinute(
          monthlySalaryPerOperator: 150,
          workingDaysPerMonth: 26,
          workingMinutesPerDay: 0,
        ),
        throwsArgumentError,
      );
    });
  });

  group('cmPerPiece and cmPerDozen', () {
    test('worked example', () {
      // SMV 12 min, cost/min 150/(26x480) = 0.0120192308, efficiency 65%:
      // CM = 12 x 0.0120192308 / 0.65 = 0.1442307692 / 0.65 = 0.221893...
      // CM per dozen = 0.221893... x 12 = 2.662721...
      final cpm = labourCostPerMinute(
        monthlySalaryPerOperator: 150,
        workingDaysPerMonth: 26,
        workingMinutesPerDay: 480,
      );
      final cm = cmPerPiece(smvMin: 12, costPerMinute: cpm, efficiencyPct: 65);
      expect(cm, closeTo(0.2218934911, 1e-9));
      expect(cmPerDozen(cm), closeTo(2.662721893, 1e-9));
    });

    test('overheadPct defaults to 0 and multiplies CM when set', () {
      // Same worked example: plain CM 0.2218934911.
      // With 10% overhead: 0.2218934911 x 1.10 = 0.2440828402 per piece,
      // x 12 = 2.9289940828 per dozen.
      final cpm = labourCostPerMinute(
        monthlySalaryPerOperator: 150,
        workingDaysPerMonth: 26,
        workingMinutesPerDay: 480,
      );
      final plain = cmPerPiece(
        smvMin: 12,
        costPerMinute: cpm,
        efficiencyPct: 65,
      );
      final withOverhead = cmPerPiece(
        smvMin: 12,
        costPerMinute: cpm,
        efficiencyPct: 65,
        overheadPct: 10,
      );
      expect(plain, closeTo(0.2218934911, 1e-9));
      expect(withOverhead, closeTo(0.2440828402, 1e-9));
      expect(cmPerDozen(withOverhead), closeTo(2.9289940828, 1e-9));
    });

    test('throws on zero SMV, negative CPM, efficiency outside (0, 100], or negative overhead', () {
      expect(
        () => cmPerPiece(smvMin: 0, costPerMinute: 0.01, efficiencyPct: 65),
        throwsArgumentError,
      );
      expect(
        () => cmPerPiece(smvMin: 12, costPerMinute: -0.01, efficiencyPct: 65),
        throwsArgumentError,
      );
      expect(
        () => cmPerPiece(smvMin: 12, costPerMinute: 0.01, efficiencyPct: 0),
        throwsArgumentError,
      );
      expect(
        () => cmPerPiece(smvMin: 12, costPerMinute: 0.01, efficiencyPct: 101),
        throwsArgumentError,
      );
      expect(
        () => cmPerPiece(
          smvMin: 12,
          costPerMinute: 0.01,
          efficiencyPct: 65,
          overheadPct: -5,
        ),
        throwsArgumentError,
      );
      expect(() => cmPerDozen(-1), throwsArgumentError);
    });
  });

  group('FobInput', () {
    test('worked example — profit then commission, sequential', () {
      // Fabric 2.00 + trims 0.50 + CM 0.55 + washing 0.10 + testing 0.05
      //   + overhead 0.15 = 3.35 total cost.
      // Profit 10%: 3.35 x 1.10 = 3.685.
      // Commission 5% on the profit-included total: 3.685 x 1.05 = 3.86925.
      // FOB per dozen = 3.86925 x 12 = 46.431.
      const input = FobInput(
        fabricCost: 2.00,
        trimsCost: 0.50,
        cmCost: 0.55,
        washingCost: 0.10,
        testingCost: 0.05,
        overheadCost: 0.15,
        profitPct: 10,
        commissionPct: 5,
      );
      expect(input.totalCost, closeTo(3.35, 1e-9));
      expect(input.fobPerPiece, closeTo(3.86925, 1e-9));
      expect(fobPerDozen(input.fobPerPiece), closeTo(46.431, 1e-9));
    });

    test('zero profit and commission returns total cost', () {
      const input = FobInput(fabricCost: 1.50, trimsCost: 0.25);
      expect(input.totalCost, closeTo(1.75, 1e-9));
      expect(input.fobPerPiece, closeTo(1.75, 1e-9));
    });

    test('throws on negative costs or percentages', () {
      expect(
        () => const FobInput(fabricCost: -1).totalCost,
        throwsArgumentError,
      );
      expect(
        () => const FobInput(profitPct: -5).fobPerPiece,
        throwsArgumentError,
      );
      expect(
        () => const FobInput(commissionPct: -2).fobPerPiece,
        throwsArgumentError,
      );
      expect(() => fobPerDozen(-1), throwsArgumentError);
    });
  });

  group('fabricConsumption', () {
    test('worked example — T-shirt, cross-checked against the area method', () {
      // Body 70 cm, sleeve 20 cm, half chest 52 cm (full chest 104 cm),
      // fabric width 150 cm, 180 GSM, \$5.20/kg, wastage 10%.
      // Marker length = 70 + 20 = 90 cm.
      // Consumption = 90 x 104 / (150 x 100) x 1.10 = 0.624 x 1.10 = 0.6864 m.
      // Weight = 0.6864 x 1.5 x 180 / 1000 = 0.185328 kg.
      // Cost = 0.185328 x 5.20 = 0.9637056.
      // Cross-check (area method): 90 x 104 x 180 / 10,000,000 = 0.16848 kg
      // net, x 1.10 = 0.185328 kg. Identical.
      final result = fabricConsumption(
        bodyLengthCm: 70,
        sleeveLengthCm: 20,
        chestWidthCm: 104,
        fabricWidthCm: 150,
        gsm: 180,
        pricePerKg: 5.20,
        wastagePct: 10,
      );
      expect(result.consumptionM, closeTo(0.6864, 1e-9));
      expect(result.weightKg, closeTo(0.185328, 1e-9));
      expect(result.cost, closeTo(0.9637056, 1e-9));
    });

    test('zero wastage gives the net figures', () {
      final result = fabricConsumption(
        bodyLengthCm: 70,
        sleeveLengthCm: 20,
        chestWidthCm: 104,
        fabricWidthCm: 150,
        gsm: 180,
        pricePerKg: 5.20,
        wastagePct: 0,
      );
      expect(result.consumptionM, closeTo(0.624, 1e-9));
      expect(result.weightKg, closeTo(0.16848, 1e-9));
    });

    test('throws on invalid inputs', () {
      expect(
        () => fabricConsumption(
          bodyLengthCm: 0,
          sleeveLengthCm: 20,
          chestWidthCm: 104,
          fabricWidthCm: 150,
          gsm: 180,
          pricePerKg: 5.20,
          wastagePct: 10,
        ),
        throwsArgumentError,
      );
      expect(
        () => fabricConsumption(
          bodyLengthCm: 70,
          sleeveLengthCm: -1,
          chestWidthCm: 104,
          fabricWidthCm: 150,
          gsm: 180,
          pricePerKg: 5.20,
          wastagePct: 10,
        ),
        throwsArgumentError,
      );
      expect(
        () => fabricConsumption(
          bodyLengthCm: 70,
          sleeveLengthCm: 20,
          chestWidthCm: 104,
          fabricWidthCm: 0,
          gsm: 180,
          pricePerKg: 5.20,
          wastagePct: 10,
        ),
        throwsArgumentError,
      );
      expect(
        () => fabricConsumption(
          bodyLengthCm: 70,
          sleeveLengthCm: 20,
          chestWidthCm: 104,
          fabricWidthCm: 150,
          gsm: 0,
          pricePerKg: 5.20,
          wastagePct: 10,
        ),
        throwsArgumentError,
      );
      expect(
        () => fabricConsumption(
          bodyLengthCm: 70,
          sleeveLengthCm: 20,
          chestWidthCm: 104,
          fabricWidthCm: 150,
          gsm: 180,
          pricePerKg: -1,
          wastagePct: 10,
        ),
        throwsArgumentError,
      );
      expect(
        () => fabricConsumption(
          bodyLengthCm: 70,
          sleeveLengthCm: 20,
          chestWidthCm: 104,
          fabricWidthCm: 150,
          gsm: 180,
          pricePerKg: 5.20,
          wastagePct: -1,
        ),
        throwsArgumentError,
      );
    });
  });

  group('formula strings', () {
    test('all four ported calculators have En, Bn and source strings', () {
      const keys = ['smv', 'cm', 'fob', 'fabric'];
      for (final key in keys) {
        expect(formulaEn[key], isNotNull, reason: 'missing En for $key');
        expect(formulaEn[key]!.trim(), isNotEmpty);
        expect(formulaBn[key], isNotNull, reason: 'missing Bn for $key');
        expect(formulaBn[key]!.trim(), isNotEmpty);
        expect(formulaSource[key], isNotNull, reason: 'missing source for $key');
        expect(formulaSource[key]!.trim(), isNotEmpty);
      }
      expect(formulaEn.keys.toSet(), keys.toSet());
      expect(formulaBn.keys.toSet(), keys.toSet());
      expect(formulaSource.keys.toSet(), keys.toSet());
    });

    test('FOB strings state the profit-then-commission convention', () {
      expect(formulaEn['fob']!, contains('Profit'));
      expect(formulaEn['fob']!, contains('Commission'));
      expect(formulaBn['fob']!, contains('লাভ'));
      expect(formulaBn['fob']!, contains('কমিশন'));
    });

    test('CM strings state the overhead variant', () {
      expect(formulaEn['cm']!, contains('Overhead'));
      expect(formulaBn['cm']!, contains('ওভারহেড'));
    });
  });
}
