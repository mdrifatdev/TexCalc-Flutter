/// Pure-Dart garments costing + SMV engine for TexCalc.
///
/// Ported from the verified standalone draft engine
/// (~/workspace/garment-costing/lib/core/costing.dart, 29/29 tests passing).
/// No Flutter imports: every function here is plain arithmetic so it can be
/// unit-tested without a widget binding.
///
/// Only the functions that are NEW to TexCalc are ported. The draft's
/// line-efficiency, target-output, pieces-per-hour and operators-required
/// functions are intentionally NOT ported: TexCalc already covers them
/// (gm-efficiency, gm-target, ie-manpower, ie-line-balance) and they must
/// not be duplicated.
///
/// Every formula is verified against a cited textile / industrial-engineering
/// source (see the `Source:` line in each doc comment and the
/// [formulaSource] map). Formula descriptions are written originally for
/// this app; no text is copied from those sources.
///
/// Conventions used throughout:
/// * Percentages are passed as percent values (65 means 65%), never as
///   decimals, unless a name says otherwise.
/// * Money is in one currency throughout a single calculation; the engine
///   never converts currency.
/// * Efficiency is capped at 100%: a line cannot earn more standard minutes
///   than the minutes it attended.
library;

/// One sewing operation, as measured in a time study.
///
/// Source: Textile School, "SMV Calculation Formula & SAM Calculator for
/// Garments" (textileschool.com/calculators/sam-calculator) and LeanSuite,
/// "SMV and SAM in Garments" (theleansuite.com/learn/smv-and-sam-in-garment-manufacturing):
/// basic time = observed time x rating / 100; SMV = basic time x
/// (1 + allowance / 100).
class SmvOperation {
  /// Average observed cycle time for one piece, in minutes.
  final double observedMin;

  /// Performance rating in percent. 100 is standard pace; above 100 means
  /// the observed operator worked faster than standard pace, below 100
  /// slower. Must be greater than 0.
  final double ratingPct;

  /// Total allowance in percent of basic time (personal needs, fatigue,
  /// bundle handling, machine delay). Must be 0 or greater.
  final double allowancePct;

  const SmvOperation({
    required this.name,
    required this.observedMin,
    required this.ratingPct,
    required this.allowancePct,
  });

  /// Operation name, e.g. "Side seam".
  final String name;

  /// Basic time: the time the cycle would take at standard pace.
  ///
  /// basicMin = observedMin * ratingPct / 100.
  /// Throws [ArgumentError] if [observedMin] <= 0 or [ratingPct] <= 0.
  double get basicMin {
    if (observedMin <= 0) {
      throw ArgumentError.value(
        observedMin,
        'observedMin',
        'must be greater than 0',
      );
    }
    if (ratingPct <= 0) {
      throw ArgumentError.value(
        ratingPct,
        'ratingPct',
        'must be greater than 0 (100 = standard pace)',
      );
    }
    return observedMin * ratingPct / 100;
  }

  /// Standard minute value for this operation: basic time plus allowances.
  ///
  /// smvMin = basicMin * (1 + allowancePct / 100).
  /// Throws [ArgumentError] if [allowancePct] < 0 (or if [basicMin] throws).
  double get smvMin {
    if (allowancePct < 0) {
      throw ArgumentError.value(
        allowancePct,
        'allowancePct',
        'must be 0 or greater',
      );
    }
    return basicMin * (1 + allowancePct / 100);
  }
}

/// Garment SMV: the sum of the SMV of every operation on the operation
/// bulletin. An empty list means no operations, so the result is 0.0.
///
/// Source: Textile School SAM calculator and LeanSuite (see [SmvOperation]):
/// "Add the SMVs of all operations to get the garment SMV."
double garmentSmv(List<SmvOperation> ops) {
  var total = 0.0;
  for (final op in ops) {
    total += op.smvMin;
  }
  return total;
}

/// The bottleneck operation: the one with the largest SMV, which sets the
/// pace of the line. Returns null when [ops] is empty.
SmvOperation? bottleneckOperation(List<SmvOperation> ops) {
  SmvOperation? slowest;
  for (final op in ops) {
    if (slowest == null || op.smvMin > slowest.smvMin) {
      slowest = op;
    }
  }
  return slowest;
}

/// Labour cost per available minute for one operator.
///
/// costPerMinute = monthlySalaryPerOperator /
///     (workingDaysPerMonth * workingMinutesPerDay).
///
/// Source: TextileNotes, "CM Cost Calculation" (textilenotes.com/merchandising/cm-cost):
/// CPM = monthly manufacturing cost / (operators x minutes per day x working
/// days). Here the monthly cost is one operator's salary, so the operator
/// count is 1 and the result is the cost of one operator-minute.
///
/// Throws [ArgumentError] if [monthlySalaryPerOperator] < 0,
/// [workingDaysPerMonth] <= 0 or [workingMinutesPerDay] <= 0.
double labourCostPerMinute({
  required double monthlySalaryPerOperator,
  required int workingDaysPerMonth,
  required double workingMinutesPerDay,
}) {
  if (monthlySalaryPerOperator < 0) {
    throw ArgumentError.value(
      monthlySalaryPerOperator,
      'monthlySalaryPerOperator',
      'must be 0 or greater',
    );
  }
  if (workingDaysPerMonth <= 0) {
    throw ArgumentError.value(
      workingDaysPerMonth,
      'workingDaysPerMonth',
      'must be greater than 0',
    );
  }
  if (workingMinutesPerDay <= 0) {
    throw ArgumentError.value(
      workingMinutesPerDay,
      'workingMinutesPerDay',
      'must be greater than 0',
    );
  }
  return monthlySalaryPerOperator / (workingDaysPerMonth * workingMinutesPerDay);
}

/// Cost of making (CM) per piece.
///
/// CM per piece = smvMin * costPerMinute / (efficiencyPct / 100)
///     * (1 + overheadPct / 100).
///
/// The cost per minute is the cost of an *available* minute, so dividing by
/// efficiency converts it to the cost of an *earned* standard minute: at 65%
/// efficiency the line needs 1 / 0.65 available minutes per standard minute.
///
/// [overheadPct] is the CM-with-overhead variant, which the draft engine
/// lacked. It is an optional named parameter (default 0, i.e. plain CM)
/// rather than a separate helper, so there is one CM function and the
/// draft's call sites keep working unchanged; the overhead is applied
/// multiplicatively on the CM per piece, the same way the draft's
/// [FobInput.overheadCost] is a separate cost line and the FOB profit is
/// applied on the running total. A factory that prices overhead as a
/// percentage of the sewing cost (rent, utilities, admin spread over the
/// sewing minutes) uses this; a factory that prices overhead as a fixed
/// cost per piece adds it to [FobInput.overheadCost] instead.
///
/// Source: TextileNotes, "CM Cost Calculation": "CM per piece = SMV x cost
/// per minute / efficiency"; Online Clothing Study, "How to Calculate
/// Standard Minute Rate (SMR)?" (onlineclothingstudy.com/how-to-calculate-standard-minute-rate):
/// CM = product SMV x standard minute rate, with the rate built on
/// available minutes x efficiency.
///
/// Throws [ArgumentError] if [smvMin] <= 0, [costPerMinute] < 0,
/// [efficiencyPct] <= 0 or > 100, or [overheadPct] < 0.
double cmPerPiece({
  required double smvMin,
  required double costPerMinute,
  required double efficiencyPct,
  double overheadPct = 0,
}) {
  if (smvMin <= 0) {
    throw ArgumentError.value(smvMin, 'smvMin', 'must be greater than 0');
  }
  if (costPerMinute < 0) {
    throw ArgumentError.value(
      costPerMinute,
      'costPerMinute',
      'must be 0 or greater',
    );
  }
  if (efficiencyPct <= 0 || efficiencyPct > 100) {
    throw ArgumentError.value(
      efficiencyPct,
      'efficiencyPct',
      'must be greater than 0 and at most 100',
    );
  }
  if (overheadPct < 0) {
    throw ArgumentError.value(
      overheadPct,
      'overheadPct',
      'must be 0 or greater',
    );
  }
  return smvMin * costPerMinute / (efficiencyPct / 100) * (1 + overheadPct / 100);
}

/// CM per dozen: [cmPerPiece] x 12.
///
/// Throws [ArgumentError] if [cmPerPiece] < 0.
double cmPerDozen(double cmPerPiece) {
  if (cmPerPiece < 0) {
    throw ArgumentError.value(
      cmPerPiece,
      'cmPerPiece',
      'must be 0 or greater',
    );
  }
  return cmPerPiece * 12;
}

/// All cost inputs of one FOB cost sheet, per piece, in one currency.
///
/// Source: Textile Merchandising, "Garment Costing Explained: How to Prepare
/// a Complete FOB Cost Sheet" (textilemerchandising.com): a cost sheet adds
/// fabric, trims, CM, washing, testing and overheads, then applies profit on
/// the running total. Zenivic, "FOB Costing Calculator"
/// (zenivic.com/tools/costing/fob-calculator) states the same sequential
/// form: FOB = direct costs x (1 + commercial %) x (1 + profit %).
class FobInput {
  /// Fabric cost per piece.
  final double fabricCost;

  /// Trims and accessories cost per piece.
  final double trimsCost;

  /// Cost of making (CM) per piece.
  final double cmCost;

  /// Washing cost per piece.
  final double washingCost;

  /// Testing cost per piece.
  final double testingCost;

  /// Commercial cost and overhead per piece.
  final double overheadCost;

  /// Profit margin in percent, applied on [totalCost].
  final double profitPct;

  /// Buying-house / agent commission in percent, applied on the
  /// profit-included total (see [fobPerPiece]).
  final double commissionPct;

  const FobInput({
    this.fabricCost = 0,
    this.trimsCost = 0,
    this.cmCost = 0,
    this.washingCost = 0,
    this.testingCost = 0,
    this.overheadCost = 0,
    this.profitPct = 0,
    this.commissionPct = 0,
  });

  /// Total direct cost per piece: the sum of the six cost lines.
  ///
  /// Throws [ArgumentError] if any cost is negative.
  double get totalCost {
    final costs = <String, double>{
      'fabricCost': fabricCost,
      'trimsCost': trimsCost,
      'cmCost': cmCost,
      'washingCost': washingCost,
      'testingCost': testingCost,
      'overheadCost': overheadCost,
    };
    for (final entry in costs.entries) {
      if (entry.value < 0) {
        throw ArgumentError.value(
          entry.value,
          entry.key,
          'must be 0 or greater',
        );
      }
    }
    return fabricCost +
        trimsCost +
        cmCost +
        washingCost +
        testingCost +
        overheadCost;
  }

  /// FOB price per piece.
  ///
  /// fobPerPiece = totalCost * (1 + profitPct / 100) *
  ///     (1 + commissionPct / 100).
  ///
  /// Convention (documented, and used identically in the formula strings):
  /// profit is applied on the total cost first, then commission is applied
  /// on the profit-included total. This is the sequential "profit on the
  /// running total" convention of the Textile Merchandising FOB cost sheet
  /// (profit 10% on the running total in its worked example) and the Zenivic
  /// FOB calculator (direct costs x (1 + commercial %) x (1 + profit %)).
  ///
  /// Note: a different convention exists in which profit and commission are
  /// percentages *of the final FOB price*, giving
  /// FOB = totalCost / (1 - profit% - commission%). This app does NOT use
  /// that convention; the sequential form above is the one applied here.
  ///
  /// Throws [ArgumentError] if [profitPct] < 0, [commissionPct] < 0
  /// (or if [totalCost] throws).
  double get fobPerPiece {
    if (profitPct < 0) {
      throw ArgumentError.value(profitPct, 'profitPct', 'must be 0 or greater');
    }
    if (commissionPct < 0) {
      throw ArgumentError.value(
        commissionPct,
        'commissionPct',
        'must be 0 or greater',
      );
    }
    return totalCost * (1 + profitPct / 100) * (1 + commissionPct / 100);
  }
}

/// FOB price per dozen: [fobPerPiece] x 12.
///
/// Throws [ArgumentError] if [fobPerPiece] < 0.
double fobPerDozen(double fobPerPiece) {
  if (fobPerPiece < 0) {
    throw ArgumentError.value(
      fobPerPiece,
      'fobPerPiece',
      'must be 0 or greater',
    );
  }
  return fobPerPiece * 12;
}

/// Result of a fabric-consumption calculation for one garment.
class FabricConsumption {
  /// Length of fabric needed per piece, in metres (wastage included).
  final double consumptionM;

  /// Weight of fabric needed per piece, in kilograms (wastage included).
  final double weightKg;

  /// Fabric cost per piece, in the same currency as [pricePerKg].
  final double cost;

  const FabricConsumption({
    required this.consumptionM,
    required this.weightKg,
    required this.cost,
  });
}

/// Fabric consumption, weight and cost for one basic knit garment
/// (e.g. a T-shirt), by the body-block (marker-length) method.
///
/// markerLength = bodyLengthCm + sleeveLengthCm
/// consumptionM = markerLength * chestWidthCm / (fabricWidthCm * 100)
///     * (1 + wastagePct / 100)
/// weightKg = consumptionM * (fabricWidthCm / 100) * gsm / 1000
/// cost = weightKg * pricePerKg
///
/// **Chest width convention — read this before entering a value:**
/// [chestWidthCm] is the FULL chest width (front + back), i.e. half chest x 2.
/// Spec sheets usually give half chest, so double it before entering.
/// Entering half chest by mistake halves the answer.
/// The TexCalc calculator UI takes HALF chest from the user and doubles it
/// internally before calling this function; the engine itself takes full
/// chest, exactly as the draft engine did.
///
/// Why this matches the standard formula: the weight above simplifies to
/// (bodyLengthCm + sleeveLengthCm) * chestWidthCm * gsm / 10,000,000 kg,
/// which is exactly the area method used by the sources — a rectangle of
/// (body + sleeve) length by full chest width, converted with GSM. The
/// consumption in metres is that same area divided by the usable fabric
/// width, which is how woven fabric (bought by length) is quoted; the weight
/// is identical either way.
///
/// Seam and hem allowances are NOT added line by line here; following the
/// sources, they are absorbed into [wastagePct].
///
/// Source: Textile Merchandising, "Knit T-Shirt Fabric Consumption
/// Calculation Guide" (textilemerchandising.com/knit-t-shirt-fabric-consumption-calculation):
/// "Consumption (grams per piece) = [(Body Length + Sleeve Length) x
/// (Half Chest x 2) x GSM] / 10,000", with wastage applied after; TextileNotes,
/// "T-Shirt Fabric Consumption Calculator"
/// (textilenotes.com/calculators/t-shirt-fabric-consumption): "kg/dozen =
/// (body length + sleeve length + allowance) x (1/2 chest + allowance) x 2
/// x GSM x 12 / 10,000,000", with the explicit warning that half chest must
/// be doubled for front and back.
///
/// Throws [ArgumentError] if [bodyLengthCm] <= 0, [sleeveLengthCm] < 0
/// (0 = sleeveless), [chestWidthCm] <= 0, [fabricWidthCm] <= 0, [gsm] <= 0,
/// [pricePerKg] < 0 or [wastagePct] < 0.
FabricConsumption fabricConsumption({
  required double bodyLengthCm,
  required double sleeveLengthCm,
  required double chestWidthCm,
  required double fabricWidthCm,
  required double gsm,
  required double pricePerKg,
  required double wastagePct,
}) {
  if (bodyLengthCm <= 0) {
    throw ArgumentError.value(
      bodyLengthCm,
      'bodyLengthCm',
      'must be greater than 0',
    );
  }
  if (sleeveLengthCm < 0) {
    throw ArgumentError.value(
      sleeveLengthCm,
      'sleeveLengthCm',
      'must be 0 or greater (0 = sleeveless)',
    );
  }
  if (chestWidthCm <= 0) {
    throw ArgumentError.value(
      chestWidthCm,
      'chestWidthCm',
      'must be greater than 0 (full chest width = half chest x 2)',
    );
  }
  if (fabricWidthCm <= 0) {
    throw ArgumentError.value(
      fabricWidthCm,
      'fabricWidthCm',
      'must be greater than 0',
    );
  }
  if (gsm <= 0) {
    throw ArgumentError.value(gsm, 'gsm', 'must be greater than 0');
  }
  if (pricePerKg < 0) {
    throw ArgumentError.value(pricePerKg, 'pricePerKg', 'must be 0 or greater');
  }
  if (wastagePct < 0) {
    throw ArgumentError.value(wastagePct, 'wastagePct', 'must be 0 or greater');
  }
  final markerLengthCm = bodyLengthCm + sleeveLengthCm;
  final consumptionM =
      markerLengthCm * chestWidthCm / (fabricWidthCm * 100) * (1 + wastagePct / 100);
  final weightKg = consumptionM * (fabricWidthCm / 100) * gsm / 1000;
  return FabricConsumption(
    consumptionM: consumptionM,
    weightKg: weightKg,
    cost: weightKg * pricePerKg,
  );
}

/// Formula cards for the UI, in English. Keys: `smv`, `cm`, `fob`,
/// `fabric`. Each value is 1-4 short lines. The formulas here match the
/// code exactly. Trimmed from the draft engine: the `lineEfficiency`,
/// `target` and `manpower` keys are not ported, because TexCalc already
/// covers those calculators (gm-efficiency, gm-target, ie-manpower,
/// ie-line-balance).
const Map<String, String> formulaEn = {
  'smv':
      'Basic time = Observed time x Rating / 100\n'
      'SMV = Basic time x (1 + Allowance / 100)\n'
      'Garment SMV = sum of all operation SMVs',
  'cm':
      'Cost per minute = Monthly salary / (Working days x Minutes per day)\n'
      'CM per piece = SMV x Cost per minute / Efficiency\n'
      'With overhead: CM per piece x (1 + Overhead / 100)\n'
      'CM per dozen = CM per piece x 12',
  'fob':
      'Total cost = Fabric + Trims + CM + Washing + Testing + Overhead\n'
      'FOB per piece = Total cost x (1 + Profit / 100) x (1 + Commission / 100)\n'
      'FOB per dozen = FOB per piece x 12',
  'fabric':
      'Marker length = Body length + Sleeve length\n'
      'Consumption (m) = Marker length x Full chest width / Fabric width x (1 + Wastage / 100)\n'
      'Weight (kg) = Consumption x Fabric width x GSM / 1000\n'
      'Cost = Weight x Price per kg',
};

/// Formula cards for the UI, in Bangla. Same keys and order as [formulaEn].
const Map<String, String> formulaBn = {
  'smv':
      'মৌলিক সময় = পর্যবেক্ষিত সময় × রেটিং ÷ ১০০\n'
      'SMV = মৌলিক সময় × (১ + ভাতা ÷ ১০০)\n'
      'পোশাকের SMV = সব অপারেশনের SMV-এর যোগফল',
  'cm':
      'প্রতি মিনিট খরচ = মাসিক বেতন ÷ (কর্মদিবস × দৈনিক মিনিট)\n'
      'প্রতি পিস CM = SMV × প্রতি মিনিট খরচ ÷ দক্ষতা\n'
      'ওভারহেডসহ: প্রতি পিস CM × (১ + ওভারহেড ÷ ১০০)\n'
      'প্রতি ডজন CM = প্রতি পিস CM × ১২',
  'fob':
      'মোট খরচ = ফেব্রিক + ট্রিমস + CM + ওয়াশিং + টেস্টিং + ওভারহেড\n'
      'প্রতি পিস FOB = মোট খরচ × (১ + লাভ ÷ ১০০) × (১ + কমিশন ÷ ১০০)\n'
      'প্রতি ডজন FOB = প্রতি পিস FOB × ১২',
  'fabric':
      'মার্কার দৈর্ঘ্য = বডি দৈর্ঘ্য + হাতার দৈর্ঘ্য\n'
      'খরচ (মিটার) = মার্কার দৈর্ঘ্য × পুরো বুকের প্রস্থ ÷ ফেব্রিক প্রস্থ × (১ + অপচয় ÷ ১০০)\n'
      'ওজন (কেজি) = খরচ × ফেব্রিক প্রস্থ × GSM ÷ ১০০০\n'
      'মূল্য = ওজন × প্রতি কেজি দাম',
};

/// Cited source for each formula card. Same keys as [formulaEn].
const Map<String, String> formulaSource = {
  'smv':
      'Textile School — SMV/SAM Calculator (textileschool.com/calculators/sam-calculator); '
      'LeanSuite — SMV and SAM in Garments (theleansuite.com)',
  'cm':
      'TextileNotes — CM Cost Calculation (textilenotes.com/merchandising/cm-cost); '
      'Online Clothing Study — Standard Minute Rate (onlineclothingstudy.com)',
  'fob':
      'Textile Merchandising — FOB Cost Sheet (textilemerchandising.com); '
      'Zenivic — FOB Costing Calculator (zenivic.com)',
  'fabric':
      'Textile Merchandising — Knit T-Shirt Fabric Consumption (textilemerchandising.com); '
      'TextileNotes — T-Shirt Fabric Consumption Calculator (textilenotes.com)',
};
