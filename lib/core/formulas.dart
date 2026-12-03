// TexCalc — formula library, ported 1:1 from the React app
// (mdrifatdev/TexCalc src/utils/formulas.js, commit 759796a).
// Every function below matches the original JS exactly, including
// constants (590.5, 5315, 1.693, 25.6, 840, 453.592, 1693517).

import 'dart:math' as math;

// ─── Spinning ───────────────────────────────────────────────────────────────
class SpinningFormulas {
  // Count conversions (bidirectional)
  static double neToTex(double ne) => 590.5 / ne;
  static double neToDenier(double ne) => 5315 / ne;
  static double neToNm(double ne) => ne * 1.693;
  static double texToNe(double tex) => 590.5 / tex;
  static double texToNm(double tex) => 1000 / tex;
  static double texToDenier(double tex) => tex * 9;
  static double denierToNe(double d) => 5315 / d;
  static double denierToTex(double d) => d / 9;
  static double denierToNm(double d) => 9000 / d;
  static double nmToNe(double nm) => nm / 1.693;
  static double nmToTex(double nm) => 1000 / nm;
  static double nmToDenier(double nm) => 9000 / nm;

  /// Convert a value in [from] unit to all four count systems.
  /// [from] is one of 'Ne', 'Tex', 'Denier', 'Nm'.
  static Map<String, double> convertCount(double value, String from) {
    switch (from) {
      case 'Ne':
        return {'Ne': value, 'Tex': neToTex(value), 'Denier': neToDenier(value), 'Nm': neToNm(value)};
      case 'Tex':
        return {'Ne': texToNe(value), 'Tex': value, 'Denier': texToDenier(value), 'Nm': texToNm(value)};
      case 'Denier':
        return {'Ne': denierToNe(value), 'Tex': denierToTex(value), 'Denier': value, 'Nm': denierToNm(value)};
      case 'Nm':
        return {'Ne': nmToNe(value), 'Tex': nmToTex(value), 'Denier': nmToDenier(value), 'Nm': value};
      default:
        return {'Ne': value, 'Tex': value, 'Denier': value, 'Nm': value};
    }
  }

  // Twist
  static double tpi(double tf, double ne) => tf * math.sqrt(ne);
  static double twistFactor(double tpi, double ne) => tpi / math.sqrt(ne);

  // Strength
  static double yarnRkm(double strength, double count) => strength / count;
  static double csp(double count, double strength) => count * strength;

  // Production
  static double productionSpindle(double hank, double speed, double efficiency) =>
      (hank * speed * (efficiency / 100)) / 840;
  static double hankToKg(double hanks, double count) => (hanks * 840) / (count * 1000);
  static double bobbinWeightG(double lengthYards, double count) =>
      (lengthYards / (840 * count)) * 453.592;

  // Draft & roving
  static double draft(double feed, double delivery) => delivery / feed;
  static double rovingHank(double weightG, double lengthYards) => (weightG * lengthYards) / 1000;

  // Quality
  static double blendRatioPct(double fiberA, double total) => (fiberA / total) * 100;
  static double yarnRealisationPct(double output, double input) => (output / input) * 100;
  static double wastePct(double input, double output) => ((input - output) / input) * 100;
}

// ─── Weaving ────────────────────────────────────────────────────────────────
class WeavingFormulas {
  static double gsm(double epi, double warpNe, double ppi, double weftNe, double crimp) =>
      (epi / warpNe + ppi / weftNe) * 25.6 * crimp;
  static double reedCount(double epi, double epd) => epi / epd;
  static double coverFactor(double epi, double warpNe, double ppi, double weftNe) =>
      epi / math.sqrt(warpNe) + ppi / math.sqrt(weftNe);

  static double clothWidthInch(double totalEnds, double epi) => totalEnds / epi;
  static double warpLengthYards(double pieceLength, double allowance, double qty) =>
      (pieceLength + allowance) * qty;

  static double warpWeightKg(double epi, double width, double length, double count) =>
      (epi * width * length) / (count * 840 * 0.9144);
  static double weftWeightKg(double ppi, double width, double length, double count) =>
      (ppi * width * length) / (count * 840 * 0.9144);
  static double epiFromReed(double reed, double endsPerDent) => reed * endsPerDent;

  static double crimpPct(double yarnLen, double fabricLen) => ((yarnLen - fabricLen) / fabricLen) * 100;
  static double fabricShrinkage(double before, double after) => ((before - after) / before) * 100;

  static double loomEfficiency(double actual, double target) => (actual / target) * 100;
  static double productionMeterDay(double ppm, double hours, double efficiency, double ppi) =>
      (ppm * 60 * hours * (efficiency / 100) / ppi) * 0.9144;
  static double warpBeamCount(double totalEnds, double creelCapacity) =>
      (totalEnds / creelCapacity).ceilToDouble();
  static double picksPerMinute(double rpmSpeed, double efficiency) => rpmSpeed * (efficiency / 100);
}

// ─── Knitting ───────────────────────────────────────────────────────────────
class KnittingFormulas {
  static double gsm(double wpi, double cpi, double sl, double tex) => (wpi * cpi * sl * tex) / 100;
  static double stitchLength(double wpi, double cpi) => 1 / (wpi * cpi);
  static double loopDensity(double wpi, double cpi) => wpi * cpi;
  static double yarnConsumptionKg(double fabricKg, double wastePct) => fabricKg * (1 + wastePct / 100);
  static double productionKgShift(double rpm, double feeders, double sl, double tex, double hours) =>
      (rpm * feeders * sl * tex * 60 * hours) / 1e9;

  static ({int needles, double kgHr, double kgShift}) singleJerseyProduction(
    double diameter, double gauge, double rpm, double stitchLengthMm,
    double yarnCountNe, double efficiencyPct, double feeders, double shiftHours,
  ) {
    final needles = (diameter * gauge * 3.1416).round();
    final kgShift = (needles * stitchLengthMm * rpm * (efficiencyPct / 100) * feeders * shiftHours * 60) /
        (1693517 * yarnCountNe);
    return (needles: needles, kgHr: kgShift / shiftHours, kgShift: kgShift);
  }

  static double shrinkageAllowance(double finalWidth, double shrinkagePct) =>
      finalWidth / (1 - shrinkagePct / 100);
  static double fabricWidthCylinder(double diameter, double gaugeAdj) => math.pi * diameter * gaugeAdj;
  static double tightnessFactor(double tex, double sl) => math.sqrt(tex) / sl;
  static double yarnTexFromGsm(double gsm, double wpi, double cpi, double sl) =>
      (gsm * 100) / (wpi * cpi * sl);
  static double yarnNeFromGsm(double gsm, double wpi, double cpi, double sl) =>
      590.5 / ((gsm * 100) / (wpi * cpi * sl));
}

// ─── Dyeing ─────────────────────────────────────────────────────────────────
class DyeingFormulas {
  static double liquorRatio(double waterL, double fabricKg) => waterL / fabricKg;
  static double waterLiters(double fabricKg, double lr) => fabricKg * lr;
  static double dilution(double v1, double c1, double c2) => (v1 * c1) / c2;
  static double winchVolume(double length, double diameter) =>
      math.pi * math.pow(diameter / 2, 2) * length * 1000;

  static double chemConc(double chemG, double waterL) => chemG / waterL;
  static double dosageMl(double density, double owfPct, double fabricKg) =>
      (fabricKg * owfPct * 1000) / (density * 100);
  static double chemDosing(double pct, double fabricKg, double lr) => (pct * fabricKg * lr) / 100;
  static double saltConcentration(double saltG, double waterL) => saltG / waterL;
  static double saltDosage(double fabricKg, double shadePct) => fabricKg *
      (shadePct < 0.5 ? 40 : shadePct < 1 ? 60 : shadePct < 2 ? 80 : shadePct < 3 ? 100 : 120);
  static double auxiliaryKg(double owfPct, double fabricKg) => fabricKg * owfPct / 100;

  static double dyeQuantityKg(double dyeOwf, double fabricKg) => fabricKg * dyeOwf / 100;
  static double scouringBath(double fabricKg, double scourConc, double lr) => fabricKg * lr * scourConc;
  static ({double dye1, double dye2}) stripedRecalc(double dye1Pct, double dye2Pct, double totalFabric) =>
      (dye1: totalFabric * dye1Pct / 100, dye2: totalFabric * dye2Pct / 100);
  static double washingEfficiency(double initialConc, double finalConc) =>
      ((initialConc - finalConc) / initialConc) * 100;

  static double sodaAshG(double pct, double fabricKg) => (pct * fabricKg * 1000) / 100;
  static double owfPercent(double dyeWeightG, double fabricKg) => (dyeWeightG / (fabricKg * 1000)) * 100;
  static double recipeScaling(double chemical, double oldBatch, double newBatch) =>
      (chemical * newBatch) / oldBatch;
  static double fixationPct(double dyed, double washedOut) => ((dyed - washedOut) / dyed) * 100;
}

// ─── Garments ───────────────────────────────────────────────────────────────
class GarmentsFormulas {
  static double lineEfficiency(double smv, double workers, double minutes, double target) =>
      (smv / (workers * minutes * (target / 100))) * 100;
  static double fabricConsumption(double length, double width, double allowL, double allowW, double gsm) =>
      ((length + allowL) * (width + allowW) * gsm) / 10000000;
  static double piecesPerHour(double smv) => 60 / smv;
  static double operatorEfficiency(double actual, double target) => (actual / target) * 100;
  static double lineCapacity(double efficiency, double workers, double hours, double smv) =>
      (efficiency / 100 * workers * hours * 60) / smv;
  static double dailyTarget(double workers, double hours, double smv, double efficiency) =>
      (workers * hours * 60 * (efficiency / 100)) / smv;

  static double cmt(double cutting, double sewing, double finishing) => cutting + sewing + finishing;
  static double cm(double fabric, double labour, double overhead, double profitPct) =>
      (fabric + labour + overhead) * (1 + profitPct / 100);
  static double netProfit(double salePrice, double costPrice) => ((salePrice - costPrice) / salePrice) * 100;
  static double labourCostPerPiece(double dailyWage, double dailyTargetVal) => dailyWage / dailyTargetVal;
  static double fabricReqYards(double qty, double gsm, double widthIn) =>
      (qty * gsm * (widthIn * 0.0254)) / 1000;

  static double attendancePct(double present, double total) => (present / total) * 100;
  static double minutesProduced(double pieces, double smv) => pieces * smv;
  static double markerEfficiency(double patternArea, double markerArea) => (patternArea / markerArea) * 100;
  static double rejectionPct(double rejected, double total) => (rejected / total) * 100;
  static double wip(double input, double output) => input - output;
  static double cmCalculation(double sam, double minuteRate) => sam * minuteRate;
}

// ─── TTQC ───────────────────────────────────────────────────────────────────
class TtqcFormulas {
  static double defectRate(double defective, double total) => (defective / total) * 100;
  static double dhu(double totalDefects, double totalInspected) => (totalDefects / totalInspected) * 100;
  static double passRate(double pass, double total) => (pass / total) * 100;
  static double weightedDhu(double critical, double major, double minor, double total) =>
      ((critical * 3 + major * 1.5 + minor * 1) / total) * 100;
  static double auditScore(double found, double possible) => (1 - found / possible) * 100;
  static double dpmo(double defects, double sample) => (defects / sample) * 1e6;
  static double firstPassYield(double dpmoVal) => (1 - dpmoVal / 1e6) * 100;
  static double cpk(double sigmaLevel) => sigmaLevel / 3;
  static double fabric4point(double penaltyPoints, double totalYards) => (penaltyPoints / totalYards) * 100;
  static double fabric4pointPer100m(double pts, double linearYards, double widthIn) =>
      (pts * 1000) / (linearYards * widthIn * 0.00254);
  static String gradeFromPoints(double points) =>
      points <= 20 ? 'A (Pass)' : points <= 40 ? 'B (Accept)' : 'C (Reject)';
  static String fabricGradeByGsm(double gsm) => gsm < 150 ? 'Light' : gsm < 250 ? 'Medium' : 'Heavy';
  static double shrinkagePct(double before, double after) => ((before - after) / before) * 100;
  static double gsmTolerancePct(double actual, double nominal) => ((actual - nominal) / nominal) * 100;
  static bool isPass(double defects, double rejectNum) => defects < rejectNum;
}

// ─── Unit converters (Converter page in the React app) ──────────────────────
class UnitConverters {
  static double metersToYards(double m) => m * 1.09361;
  static double yardsToMeters(double y) => y * 0.9144;
  static double cmToInch(double cm) => cm / 2.54;
  static double inchToCm(double inch) => inch * 2.54;
  static double kgToLb(double kg) => kg * 2.20462;
  static double lbToKg(double lb) => lb / 2.20462;
  static double gramToOunce(double g) => g / 28.3495;
  static double celsiusToFahrenheit(double c) => c * 9 / 5 + 32;
  static double fahrenheitToCelsius(double f) => (f - 32) * 5 / 9;
}
