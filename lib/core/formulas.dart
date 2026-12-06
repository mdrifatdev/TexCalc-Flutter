// TexCalc — formula library, ported from the React app
// (mdrifatdev/TexCalc src/utils/formulas.js) and corrected where the
// standard textile formulas differ — each fix is noted above the function.
// Reference constants: 590.5 (Ne->Tex), 5315 (Ne->Denier), 1.693 (Ne->Nm),
// 23.25 (woven GSM base), 840 (yards per hank), 453.592 (grams per lb),
// 39.37 (inches per metre), 1550 (in^2 per m^2), 33.906 (GSM per oz/yd^2).

import 'dart:math' as math;

// ─── Spinning ───────────────────────────────────────────────────────────────
class SpinningFormulas {
  // Count conversions (bidirectional) — all verified against the
  // definitions: Tex = 590.5/Ne, Denier = 5315/Ne, Nm = 1.693*Ne.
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
  // RKM (breaking length in km) = single-yarn breaking load (g) / tex.
  // Lea strength breaks a 120-yarn lea, so one yarn carries
  // strength*453.592/120 g, and tex = 590.5/Ne.
  // FIX: the old code used strength/count (120 lb, 30Ne -> 4.0);
  // the correct value is ~23.1 km.
  static double yarnRkm(double leaStrengthLb, double count) =>
      (leaStrengthLb * 453.592 / 120) / (590.5 / count);
  static double csp(double count, double strength) => count * strength;

  // Ring-frame production per spindle.
  // Delivery (m/min) = RPM / (TPI x 39.37); kg = delivery x 60 x hours
  // x efficiency x tex / 1e6; one hank of Ne yarn weighs 0.453592/Ne kg.
  static ({double kgShift, double hanksShift}) ringFrameProduction(
      double rpm, double tf, double ne, double effPct, double hours) {
    final tpiValue = tf * math.sqrt(ne);
    final deliveryMmin = rpm / (tpiValue * 39.37);
    final kgShift = deliveryMmin * 60 * hours * (effPct / 100) * (590.5 / ne) / 1e6;
    final hanksShift = kgShift * ne / 0.453592;
    return (kgShift: kgShift, hanksShift: hanksShift);
  }

  // Mass of N hanks: one hank = 840 yd = 1/Ne lb = 0.453592/Ne kg.
  // FIX: the old code divided by 1000 instead of converting lb to kg
  // (10 hanks of 30Ne -> 0.28 kg; correct is 0.151 kg).
  static double hankToKg(double hanks, double count) => (hanks * 453.592) / (count * 1000);
  static double bobbinWeightG(double lengthYards, double count) =>
      (lengthYards / (840 * count)) * 453.592;

  // Draft & roving
  static double draft(double feed, double delivery) => delivery / feed;
  // Roving hank = length (yd) / (840 x weight in lb).
  // FIX: the old code multiplied weight x length / 1000, which is
  // dimensionally wrong (500 g, 1000 yd -> 1.08 hank, not 500).
  static double rovingHank(double weightG, double lengthYards) =>
      (lengthYards * 453.592) / (840 * weightG);

  // Yarn diameter, cotton (Peirce): d (mm) = 0.907 / sqrt(Ne).
  static double yarnDiameterMm(double ne) => 0.907 / math.sqrt(ne);
  static double neFromDiameterMm(double diameterMm) => math.pow(0.907 / diameterMm, 2).toDouble();

  // Traveller speed (Bracker short-staple manual, Rieter):
  // v (m/s) = pi x ring diameter (mm) x spindle rpm / 60000.
  // The traveller runs slightly slower than the spindle, so this is its
  // upper figure.
  // SINGLE LIMIT (bug 10 fix): 45 m/s, used for BOTH the verdict and
  // Max RPM, so a speed the verdict calls Safe can never sit above the
  // Max RPM the page shows. Standard references quote a 35-45 m/s band:
  // ~40 m/s is the planning ceiling for steel travellers (above it,
  // friction heat burns the traveller / yarn), 45 m/s is the ceiling
  // for nylon/PU travellers. 45 m/s is the top of the band and the
  // value the verdict already used; a future step could add a
  // traveller-type choice instead of one limit.
  // (textiletuts.com ring-frame components; textileschool.com
  // traveller-limit calculator, default max 40 m/s for steel.)
  // Worked check: 42 mm ring at 18,000 rpm -> 39.58 m/s (Bracker/Rieter
  // tables quote 39.6 m/s); maxSpindleRpm(42, 40) = 18,189 rpm,
  // maxSpindleRpm(42, 45) = 20,463 rpm.
  static const double travelerSpeedLimitMs = 45;
  static double travelerSpeedMs(double spindleRpm, double ringDiaMm) =>
      math.pi * ringDiaMm * spindleRpm / 60000;
  static double travelerSpeedMMin(double spindleRpm, double ringDiaMm) =>
      math.pi * ringDiaMm * spindleRpm / 1000;
  static double maxSpindleRpm(double ringDiaMm, double limitMs) =>
      limitMs * 60000 / (math.pi * ringDiaMm);

  // Yarn costing (standard spinning-mill cost sheet): cotton cost per kg
  // of yarn = cotton price / realisation, realisation = 1 - waste%;
  // then add conversion (manufacturing) cost and overhead per kg.
  static double cottonCostInYarn(double cottonPricePerKg, double wastePct) =>
      cottonPricePerKg / (1 - wastePct / 100);
  static double yarnCostPerKg(double cottonPricePerKg, double wastePct,
          double conversionPerKg, double overheadPerKg) =>
      cottonCostInYarn(cottonPricePerKg, wastePct) + conversionPerKg + overheadPerKg;

  // Yarn sample count: weigh a measured length of yarn and read the
  // count from the definitions — Tex = weight (g) x 1000 / length (m);
  // Ne = 590.5 / Tex, Denier = 9 x Tex, Nm = 1000 / Tex.
  // Imperial variant: Ne = (length in yd / 840) / weight in lb.
  // Worked check: 100 m weighing 2 g -> Tex 20, Ne 29.53, Denier 180, Nm 50.
  static double sampleTex(double lengthM, double weightG) => weightG * 1000 / lengthM;
  static Map<String, double> sampleCount(double lengthM, double weightG) {
    final tex = sampleTex(lengthM, weightG);
    return {
      'Tex': tex,
      'Ne': texToNe(tex),
      'Denier': texToDenier(tex),
      'Nm': texToNm(tex),
    };
  }

  // Doubling / folding (Textile School; standard ply-count rules):
  // indirect systems (Ne, Nm): 1/R = 1/R1 + 1/R2;
  // direct systems (Tex, Denier): R = R1 + R2.
  // Component mass share follows linear density: share = tex_i / tex_total.
  // Worked checks: 24 Ne + 36 Ne -> 14.4 Ne; 40 + 76 denier -> 116 denier.
  static double doublingResultantNe(double ne1, double ne2) => 1 / (1 / ne1 + 1 / ne2);
  static double doublingResultantTex(double tex1, double tex2) => tex1 + tex2;
  static double doublingSharePct(double ne1, double ne2) =>
      (neToTex(ne1) / (neToTex(ne1) + neToTex(ne2))) * 100;

  // Quality
  static double blendRatioPct(double fiberA, double total) => (fiberA / total) * 100;
  static double yarnRealisationPct(double output, double input) => (output / input) * 100;
  static double wastePct(double input, double output) => ((input - output) / input) * 100;
}

// ─── Weaving ────────────────────────────────────────────────────────────────
class WeavingFormulas {
  // Woven GSM, exact form: warp+weft yarn per m^2 is
  // (EPI/Ne + PPI/Ne) x 23.25 g, times the crimp factor.
  // FIX: the old 25.6 constant already embeds ~10% crimp, so
  // multiplying by the crimp factor again overstated GSM by ~10%
  // (161.3 instead of 146.5 for the defaults).
  static double gsm(double epi, double warpNe, double ppi, double weftNe, double crimp) =>
      (epi / warpNe + ppi / weftNe) * 23.25 * crimp;
  static double reedCount(double epi, double epd) => epi / epd;
  static double coverFactor(double epi, double warpNe, double ppi, double weftNe) =>
      epi / math.sqrt(warpNe) + ppi / math.sqrt(weftNe);

  static double clothWidthInch(double totalEnds, double epi) => totalEnds / epi;
  static double warpLengthYards(double pieceLength, double allowance, double qty) =>
      (pieceLength + allowance) * qty;

  // Warp/weft weight: ends x length (yd) / (840 x Ne) lb, x 0.4536 -> kg.
  // FIX: the old code divided by 0.9144 (the yard->metre factor),
  // giving 2.41x too much (26.0 kg instead of 10.8 kg for the defaults).
  static double warpWeightKg(double epi, double width, double length, double count) =>
      (epi * width * length * 0.4536) / (count * 840);
  static double weftWeightKg(double ppi, double width, double length, double count) =>
      (ppi * width * length * 0.4536) / (count * 840);
  static double epiFromReed(double reed, double endsPerDent) => reed * endsPerDent;
  static double reedWidth(double clothWidth, double crimpPct) =>
      clothWidth * (1 + crimpPct / 100);

  static double crimpPct(double yarnLen, double fabricLen) => ((yarnLen - fabricLen) / fabricLen) * 100;
  static double fabricShrinkage(double before, double after) => ((before - after) / before) * 100;

  static double loomEfficiency(double actual, double target) => (actual / target) * 100;
  // Production: picks/day / PPI = inches of cloth; x 0.0254 -> metres.
  // FIX: the old code multiplied by 0.9144, giving 36x too much
  // (~2960 m/day instead of ~82 m/day for the defaults).
  static double productionMeterDay(double ppm, double hours, double efficiency, double ppi) =>
      (ppm * 60 * hours * (efficiency / 100) / ppi) * 0.0254;
  static double warpBeamCount(double totalEnds, double creelCapacity) =>
      (totalEnds / creelCapacity).ceilToDouble();
  // A loom cannot pick faster than its own RPM: cap picks/min at the
  // loom speed (bug 11 fix). Efficiency over 100% (actual beat target)
  // used to pass straight through, e.g. 220 rpm x 110% = 242 picks/min.
  static double picksPerMinute(double rpmSpeed, double efficiency) =>
      math.min(rpmSpeed * (efficiency / 100), rpmSpeed);

  // Fabric weight conversions and roll length.
  static double ozPerSqYard(double gsm) => gsm / 33.906;
  static double gsmFromOz(double oz) => oz * 33.906;
  static double rollLengthM(double weightKg, double gsm, double widthM) =>
      weightKg * 1000 / (gsm * widthM);

  // Jacquard design size (textileschool.com worked example & hook
  // capacity tool): total ends = ends/cm x width; ends per repeat =
  // total ends / repeats across; repeat width = ends per repeat /
  // ends per cm; hook utilisation = total ends / hooks x 100;
  // max repeat height = pattern memory (picks) / picks per cm.
  // Worked check: 6144 hooks, 40 ends/cm x 150 cm, 4 repeats,
  // 20,000 picks, 30 picks/cm -> 6000 ends, 97.7% utilisation,
  // 144 spare hooks, 1500 ends/repeat, 37.5 cm repeat, 666.7 cm max height.
  static double jacquardTotalEnds(double endsPerCm, double widthCm) => endsPerCm * widthCm;
  static double jacquardEndsPerRepeat(double totalEnds, double repeatsAcross) =>
      totalEnds / repeatsAcross;
  static double jacquardRepeatWidthCm(double endsPerRepeat, double endsPerCm) =>
      endsPerRepeat / endsPerCm;
  static double jacquardHookUtilisationPct(double totalEnds, double hooksAvailable) =>
      totalEnds / hooksAvailable * 100;
  static double jacquardSpareHooks(double hooksAvailable, double totalEnds) =>
      hooksAvailable - totalEnds;
  static double jacquardMaxRepeatHeightCm(double patternMemoryPicks, double picksPerCm) =>
      patternMemoryPicks / picksPerCm;

  // Jacquard harness factors (classic jacquard design calculation,
  // "Jacquard Shedding and Design Overview"; textileschool.com):
  // repeat width in the loom = hooks in the tie / harness sett
  // (cords per cm); finished width shrinks by the cloth contraction;
  // repeats across = fabric width / repeat width (one harness cord
  // per repeat on every neck cord); one harness cord per warp end.
  // Worked check: 400-hook tie, 40 cords/cm -> 10 cm in the loom;
  // 10% contraction -> 9 cm finished.
  static double harnessRepeatWidthLoomCm(double hooksPerRepeat, double cordsPerCm) =>
      hooksPerRepeat / cordsPerCm;
  static double harnessFinishedRepeatWidthCm(double loomWidthCm, double contractionPct) =>
      loomWidthCm * (1 - contractionPct / 100);
  static double harnessRepeatsAcross(double fabricWidthCm, double repeatWidthCm) =>
      fabricWidthCm / repeatWidthCm;
}

// ─── Knitting ───────────────────────────────────────────────────────────────
class KnittingFormulas {
  // GSM from construction: loops/m^2 = WPI x CPI x 1550 (in^2 per m^2),
  // yarn per m^2 = loops x stitch length, mass = length x tex / 1000.
  // WPI/CPI are per INCH and stitch length is entered in cm here.
  // FIX: the old code divided by 100 (34.5 for the defaults);
  // the correct value is 53.5.
  static double gsm(double wpi, double cpi, double slCm, double tex) =>
      (wpi * cpi * (slCm * 10) * tex * 1550) / 1000000;
  // Yarn used per square metre, in metres.
  static double yarnPerSqM(double wpi, double cpi, double slCm) =>
      wpi * cpi * 1550 * (slCm * 10) / 1000;
  // Loop density in loops per cm^2 (old code returned loops per in^2).
  static double loopDensity(double wpi, double cpi) => (wpi * cpi) / 6.4516;
  static double yarnConsumptionKg(double fabricKg, double wastePct) => fabricKg * (1 + wastePct / 100);
  // Production per shift: loops = RPM x 60 x hours x feeders x needles;
  // mass = loops x stitch length x tex.
  // FIX: the old code omitted the needle count entirely and gave
  // 0.007 kg/shift; the correct value is ~140 kg/shift.
  static double productionKgShift(double rpm, double feeders, double needles,
          double slCm, double tex, double hours, double effPct) =>
      (rpm * 60 * hours * feeders * needles * slCm * tex * (effPct / 100)) / 1e8;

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
  // Tightness factor K = sqrt(tex) / loop length in mm.
  // FIX: the old code divided by the cm value, giving 16 instead of ~1.6.
  static double tightnessFactor(double tex, double slCm) => math.sqrt(tex) / (slCm * 10);
  // Inverse of gsm() above: Tex = GSM x 64.516 / (WPI x CPI x SL).
  static double yarnTexFromGsm(double gsm, double wpi, double cpi, double slCm) =>
      (gsm * 1000000) / (wpi * cpi * (slCm * 10) * 1550);
  static double yarnNeFromGsm(double gsm, double wpi, double cpi, double slCm) =>
      590.5 / yarnTexFromGsm(gsm, wpi, cpi, slCm);

  // Circular-knitting machine production (standard formulae):
  // yards/hour = RPM x feeders x 60 / (CPI x 36);
  // lb/hour = RPM x feeders x needles x stitch length (in) x 60
  //   / (36 x 840 x Ne); fabric width = needles / WPI.
  static double yardsPerHour(double rpm, double feeders, double cpi) =>
      rpm * feeders * 60 / (cpi * 36);
  static double poundsPerHour(double rpm, double feeders, double needles,
          double slInch, double ne) =>
      rpm * feeders * needles * slInch * 60 / (36 * 840 * ne);
  static double fabricWidthInch(double needles, double wpi) => needles / wpi;
  // Stitch length from a measured course length (and back).
  static double stitchLengthMmFromCourse(double courseLengthM, double needles) =>
      courseLengthM * 1000 / needles;
  static double courseLengthM(double stitchLengthMm, double needles) =>
      stitchLengthMm * needles / 1000;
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
  // Chemical dose from OWF%: mass (g) = fabric (kg) x 1000 x OWF% / 100.
  // FIX: the old code multiplied by the liquor ratio and divided by 100,
  // giving 20 g instead of 2000 g for 2% on 100 kg.
  static double chemDosing(double owfPct, double fabricKg) => owfPct * fabricKg * 10;
  static double saltConcentration(double saltG, double waterL) => saltG / waterL;
  // Salt is dosed in grams per litre of bath; the shade table is g/L.
  // FIX: the old code multiplied by fabric kg and ignored the bath
  // volume, so at LR 1:10 it gave 10x too little (8000 g not 80000 g).
  static double saltDosage(double waterL, double shadePct) => waterL *
      (shadePct < 0.5 ? 40 : shadePct < 1 ? 60 : shadePct < 2 ? 80 : shadePct < 3 ? 100 : 120);
  static double auxiliaryKg(double owfPct, double fabricKg) => fabricKg * owfPct / 100;

  static double dyeQuantityKg(double dyeOwf, double fabricKg) => fabricKg * dyeOwf / 100;
  // Dye & chemical cost: dye qty = fabric x OWF% / 100 (kg); chemical
  // qty = dose (g/L) x bath volume (L) / 1000 (kg), bath = fabric kg x LR.
  static double dyeCostTotal(double fabricKg, double owfPct, double dyePricePerKg) =>
      dyeQuantityKg(owfPct, fabricKg) * dyePricePerKg;
  static double chemQtyKg(double doseGL, double lr, double fabricKg) =>
      doseGL * lr * fabricKg / 1000;
  static double chemCostTotal(double doseGL, double lr, double fabricKg, double chemPricePerKg) =>
      chemQtyKg(doseGL, lr, fabricKg) * chemPricePerKg;
  static double scouringBath(double fabricKg, double scourConc, double lr) => fabricKg * lr * scourConc;
  static ({double dye1, double dye2}) stripedRecalc(double dye1Pct, double dye2Pct, double totalFabric) =>
      (dye1: totalFabric * dye1Pct / 100, dye2: totalFabric * dye2Pct / 100);
  static double washingEfficiency(double initialConc, double finalConc) =>
      ((initialConc - finalConc) / initialConc) * 100;

  // Soda ash is dosed by BATH CONCENTRATION (g/L), not as % owf of the
  // dye (bug 4 fix). Standard reactive-dyeing tables quote 5-20 g/L
  // rising with shade depth (Clariant Drimaren HF/CL 5 -> 20 g/L;
  // Ankit Reactive ME 10-20 g/L; typical starting points 8 g/L pale
  // to 20 g/L deep). Soda (g) = dose (g/L) x bath volume (L),
  // bath volume = fabric (kg) x liquor ratio. No human textile
  // teacher / dyeing worker was available to consult; published
  // references above are the verification route.
  static double sodaAshFromBath(double sodaGL, double fabricKg, double lr) =>
      sodaGL * fabricKg * lr;
  // Retained as a generic %owf -> grams conversion (formulas_test pins
  // sodaAshG(2, 100) = 2000 g). The recipe page no longer doses soda
  // ash from the dye OWF% — see sodaAshFromBath above.
  static double sodaAshG(double pct, double fabricKg) => (pct * fabricKg * 1000) / 100;
  static double owfPercent(double dyeWeightG, double fabricKg) => (dyeWeightG / (fabricKg * 1000)) * 100;
  static double recipeScaling(double chemical, double oldBatch, double newBatch) =>
      (chemical * newBatch) / oldBatch;
  static double fixationPct(double dyed, double washedOut) => ((dyed - washedOut) / dyed) * 100;
}

// ─── Garments ───────────────────────────────────────────────────────────────
class GarmentsFormulas {
  // Line efficiency = (pieces produced x SMV) / (workers x minutes) x 100.
  // FIX: the old code divided SMV by workers x minutes x target%,
  // giving 0.12% instead of 75% for the defaults.
  static double lineEfficiency(double smv, double workers, double minutes, double actualOutput) =>
      (actualOutput * smv) / (workers * minutes) * 100;
  // Pieces needed to hit a target efficiency.
  static double targetOutput(double workers, double minutes, double targetPct, double smv) =>
      workers * minutes * (targetPct / 100) / smv;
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

  static double attendancePct(double present, double total) => (present / total) * 100;
  static double minutesProduced(double pieces, double smv) => pieces * smv;
  static double markerEfficiency(double patternArea, double markerArea) => (patternArea / markerArea) * 100;
  static double rejectionPct(double rejected, double total) => (rejected / total) * 100;
  static double wip(double input, double output) => input - output;
  static double cmCalculation(double sam, double minuteRate) => sam * minuteRate;

  // Sewing thread consumption (Coats Thread Consumption Guide):
  // thread per garment = seam length x stitch factor x (SPI / 12)
  // x (1 + waste%). Factors are metres of thread per metre of seam
  // (planning figures, quoted near 12-18 SPI): 301 lockstitch 2.5,
  // 401 chainstitch 4.0-5.5, 504 3-thread overlock 14,
  // 514 4-thread overlock 18, 406 coverstitch 20.
  // The SPI term pro-rates the factor for stitch density (12 SPI baseline).
  static double threadNetPerGarmentM(double seamM, double factor, double spi) =>
      seamM * factor * (spi / 12);
  static double threadPerGarmentM(double seamM, double factor, double spi, double wastePct) =>
      threadNetPerGarmentM(seamM, factor, spi) * (1 + wastePct / 100);
  // Thread weight: tex = grams per 1000 m, so grams = metres x tex / 1000.
  static double threadWeightG(double totalM, double tex) => totalM * tex / 1000;
  // Cones to buy: round up to whole cones.
  static double conesRequired(double totalM, double coneLengthM) =>
      (totalM / coneLengthM).ceilToDouble();

  // Fabric cost build-up: yarn + process costs, then overhead and profit.
  // Cost per metre converts via the fabric weight: 1 m at GSM g/m^2 and
  // width W m weighs GSM x W grams = GSM x W / 1000 kg.
  static double fabricCostBasePerKg(
          double yarnCost, double processCost, double dyeingCost, double finishingCost) =>
      yarnCost + processCost + dyeingCost + finishingCost;
  static double fabricCostPerKg(double yarnCost, double processCost, double dyeingCost,
          double finishingCost, double overheadPct, double profitPct) =>
      fabricCostBasePerKg(yarnCost, processCost, dyeingCost, finishingCost) *
          (1 + overheadPct / 100) *
          (1 + profitPct / 100);
  static double fabricCostPerMeter(double costPerKg, double gsm, double widthM) =>
      costPerKg * gsm * widthM / 1000;
}

// ─── TTQC ───────────────────────────────────────────────────────────────────
class TtqcFormulas {
  static double defectRate(double defective, double total) => (defective / total) * 100;
  static double dhu(double totalDefects, double totalInspected) => (totalDefects / totalInspected) * 100;
  static double passRate(double pass, double total) => (pass / total) * 100;
  // Weighted DHU uses the common 3 / 1.5 / 1 weights for critical /
  // major / minor defects.
  static double weightedDhu(double critical, double major, double minor, double total) =>
      ((critical * 3 + major * 1.5 + minor * 1) / total) * 100;
  static double auditScore(double found, double possible) => (1 - found / possible) * 100;
  static double dpmo(double defects, double sample) => (defects / sample) * 1e6;
  // Simplified first-pass yield (one defect opportunity per unit).
  static double firstPassYield(double dpmoVal) => (1 - dpmoVal / 1e6) * 100;
  // Cpk = sigma level / 3 for a centred process.
  static double cpk(double sigmaLevel) => sigmaLevel / 3;
  static double fabric4point(double penaltyPoints, double totalYards) => (penaltyPoints / totalYards) * 100;
  // Points per 100 m^2: area = length (yd -> m) x width (in -> m).
  // FIX: the old code used 1000/0.00254, about 91x too much.
  static double fabric4pointPer100m(double pts, double linearYards, double widthIn) =>
      (pts * 100) / (linearYards * 0.9144 * widthIn * 0.0254);
  static String gradeFromPoints(double points) =>
      points <= 20 ? 'A (Pass)' : points <= 40 ? 'B (Accept)' : 'C (Reject)';
  static String fabricGradeByGsm(double gsm) => gsm < 150 ? 'Light' : gsm < 250 ? 'Medium' : 'Heavy';
  static double shrinkagePct(double before, double after) => ((before - after) / before) * 100;
  static double gsmTolerancePct(double actual, double nominal) => ((actual - nominal) / nominal) * 100;
  static bool isPass(double defects, double rejectNum) => defects < rejectNum;

  // Fabric sample GSM (ISO 3801:1977 / ASTM D3776 Option A):
  // GSM = weight (g) x 10,000 / area (cm^2). The standard 100 cm^2
  // circular cutter makes it weight x 100: 1.80 g -> 180 GSM.
  static double sampleGsm(double weightG, double areaCm2) => weightG * 10000 / areaCm2;
}

// ─── Finishing ────────────────────────────────────────────────────────────
class FinishingFormulas {
  static double shrinkagePct(double before, double after) => ((before - after) / before) * 100;
  // Area shrinkage from both dimensions (not the sum of the two %).
  static double areaShrinkagePct(double lBefore, double lAfter, double wBefore, double wAfter) =>
      (1 - (lAfter * wAfter) / (lBefore * wBefore)) * 100;
  static double stenterMetersPerHour(double speedMMin, double effPct) => speedMMin * 60 * (effPct / 100);
  static double stenterKgPerHour(double mPerHr, double widthM, double gsm) => mPerHr * widthM * gsm / 1000;
  // GSM after finishing: weight change raises GSM, area loss raises it too.
  static double gsmAfterFinishing(
          double gsmBefore, double lengthShrinkPct, double widthShrinkPct, double weightChangePct) =>
      gsmBefore * (1 + weightChangePct / 100) / ((1 - lengthShrinkPct / 100) * (1 - widthShrinkPct / 100));
  static double gsmChangePct(double before, double after) => ((after - before) / before) * 100;
  // Padder pick-up: wet weight over dry weight.
  static double pickupPct(double dryKg, double wetKg) => ((wetKg - dryKg) / dryKg) * 100;
  // Chemical on fabric (g per kg fabric): pick-up% of liquor at conc g/L,
  // liquor density ~1 kg/L, so g/kg = pick-up% x conc / 100.
  static double chemicalPerKgFabric(double pickupPctVal, double concGL) => pickupPctVal * concGL / 100;
  static double totalChemicalKg(double chemPerKg, double fabricKg) => chemPerKg * fabricKg / 1000;
}

// ─── Printing ─────────────────────────────────────────────────────────────
class PrintingFormulas {
  static double printedAreaM2(double totalAreaM2, double coveragePct) => totalAreaM2 * (coveragePct / 100);
  static double pasteTotalKg(double printedAreaM2Val, double pastePerM2) => printedAreaM2Val * pastePerM2 / 1000;
  static double pastePerPieceG(double totalKg, double pieces) => totalKg * 1000 / pieces;
  // Rotary screen repeat = circumference of the screen cylinder.
  static double repeatLengthMm(double diameterMm) => math.pi * diameterMm;
  static double repeatsPerMetre(double repeatMm) => 1000 / repeatMm;
  static double printMetersPerHour(double speedMMin, double effPct) => speedMMin * 60 * (effPct / 100);
  static double printPiecesPerHour(double mPerHr, double pieceLengthM) => mPerHr / pieceLengthM;
  static double pastePerHourKg(double mPerHr, double widthM, double pastePerM2) =>
      mPerHr * widthM * pastePerM2 / 1000;
}

// ─── Spinning Prep ────────────────────────────────────────────────────────
class SpinningPrepFormulas {
  // Blowroom / scutcher: delivery speed x lap weight, with efficiency.
  static double blowroomKgPerHour(double deliverySpeedMMin, double lapWeightGM, double effPct) =>
      deliverySpeedMMin * 60 * lapWeightGM / 1000 * (effPct / 100);
  static double kgPerShift(double kgPerHr, double hours) => kgPerHr * hours;
  // 1 grain = 0.0648 g, 1 yard = 0.9144 m -> 1 grain/yd = 0.07087 g/m.
  static double grainsYdToGM(double grainsYd) => grainsYd * 0.0648 / 0.9144;
  static double gmToGrainsYd(double gm) => gm * 0.9144 / 0.0648;
  static double cardingKgPerHour(double deliverySpeedMMin, double sliverGrainsYd, double effPct) =>
      deliverySpeedMMin * 60 * grainsYdToGM(sliverGrainsYd) / 1000 * (effPct / 100);
  // Draft = total feed weight per unit length / delivery weight per unit length.
  static double drawFrameDraft(double feedSlivers, double feedSliverGM, double deliverySliverGM) =>
      (feedSlivers * feedSliverGM) / deliverySliverGM;
  static double drawFrameKgPerHour(double deliverySpeedMMin, double deliverySliverGM, double effPct) =>
      deliverySpeedMMin * 60 * deliverySliverGM / 1000 * (effPct / 100);
  static double comberLapFedKgPerHour(double nipsPerMin, double feedPerNipMm, double lapWeightGM) =>
      nipsPerMin * (feedPerNipMm / 1000) * lapWeightGM * 60 / 1000;
  static double comberNetKgPerHour(double fedKgHr, double noilPct, double effPct) =>
      fedKgHr * (1 - noilPct / 100) * (effPct / 100);
  static double comberNoilKgPerHour(double fedKgHr, double noilPct, double effPct) =>
      fedKgHr * (noilPct / 100) * (effPct / 100);
  static double noilPct(double noilWeight, double lapWeight) => (noilWeight / lapWeight) * 100;
}

// ─── Weaving Prep ─────────────────────────────────────────────────────────
class WeavingPrepFormulas {
  static double warpingMetersPerHour(double speedMMin, double effPct) => speedMMin * 60 * (effPct / 100);
  // Yarn length per hour = m/hr x ends; weight = length (km) x tex (g/km).
  static double warpingKgPerHour(double mPerHr, double totalEnds, double tex) => mPerHr * totalEnds * tex / 1e6;
  static double warpingBeamHours(double beamLengthM, double mPerHr) => beamLengthM / mPerHr;
  // Size add-on on the yarn = wet pick-up x bath concentration.
  static double sizeAddonPct(double pickupPct, double concPct) => pickupPct * concPct / 100;
  static double sizedWeightKg(double unsizedKg, double addonPct) => unsizedKg * (1 + addonPct / 100);
  static double drySizeKg(double unsizedKg, double addonPct) => unsizedKg * addonPct / 100;
  static double sizeLiquorKg(double unsizedKg, double pickupPct) => unsizedKg * pickupPct / 100;
  static double windingSpeedMMin(double drumDiaM, double drumRpm) => math.pi * drumDiaM * drumRpm;
  static double windingKgPerHourDrum(double speedMMin, double tex, double effPct) =>
      speedMMin * 60 * tex / 1e6 * (effPct / 100);
  static double windingTotalKgPerHour(double perDrumKgHr, double drums) => perDrumKgHr * drums;
}

// ─── Industrial Engineering ───────────────────────────────────────────────
class IeFormulas {
  static double normalTimeMin(double observedMin, double ratingPct) => observedMin * (ratingPct / 100);
  // SMV (SAM) = observed x rating x (1 + allowances).
  static double smvMin(double observedMin, double ratingPct, double allowancePct) =>
      observedMin * (ratingPct / 100) * (1 + allowancePct / 100);
  static double piecesPerHour(double smv) => 60 / smv;
  static double taktTimeMin(double availableMin, double dailyTarget) => availableMin / dailyTarget;
  static double operatorsRequired(double smv, double dailyTarget, double availableMin) =>
      smv * dailyTarget / availableMin;
  static double balanceEfficiencyPct(double required, double actual) => (required / actual) * 100;
  static double manpowerRequired(double dailyTarget, double smv, double workingMin, double effPct) =>
      dailyTarget * smv / (workingMin * (effPct / 100));
  static double lineCapacityPcs(double operators, double workingMin, double effPct, double smv) =>
      operators * workingMin * (effPct / 100) / smv;
  // OEE (Nakajima): availability x performance x quality.
  static double oeeAvailabilityPct(double plannedMin, double downtimeMin) =>
      ((plannedMin - downtimeMin) / plannedMin) * 100;
  static double oeePerformancePct(double idealCycleMin, double totalPieces, double operatingMin) =>
      (idealCycleMin * totalPieces) / operatingMin * 100;
  static double oeeQualityPct(double goodPieces, double totalPieces) => (goodPieces / totalPieces) * 100;
  static double oeePct(double availPct, double perfPct, double qualPct) => availPct * perfPct * qualPct / 10000;

  // Fuel & emissions (UK DEFRA/DESNZ GHG conversion factors, 2024,
  // combustion): CO2e = fuel used x emission factor.
  // Diesel 2.68 kg CO2e/litre; natural gas 2.04 kg CO2e/m^3 (IPCC 2.02).
  // The factor is an input so any fuel can be used; the formula text
  // documents the two standard values.
  static double fuelTotalUsed(double usePerHour, double hours) => usePerHour * hours;
  static double fuelTotalCost(double totalUsed, double pricePerUnit) => totalUsed * pricePerUnit;
  static double fuelCo2Kg(double totalUsed, double emissionFactorKgPerUnit) =>
      totalUsed * emissionFactorKgPerUnit;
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
  static double ounceToGram(double oz) => oz * 28.3495;
  static double celsiusToFahrenheit(double c) => c * 9 / 5 + 32;
  static double fahrenheitToCelsius(double f) => (f - 32) * 5 / 9;
}
