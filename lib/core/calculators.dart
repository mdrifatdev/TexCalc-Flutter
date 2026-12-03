// Calculator registry — mirrors TexCalc's ALL_CALCULATORS
// (src/utils/calculators.js) with the same ids, categories and
// Bangla/English names. Each entry carries its inputs, its formula
// text and a compute function that uses the ported formulas.

import 'formulas.dart';

class CalcInput {
  const CalcInput({
    required this.key,
    required this.labelBn,
    required this.labelEn,
    this.unit = '',
    this.defaultValue,
  });
  final String key;
  final String labelBn;
  final String labelEn;
  final String unit;
  final double? defaultValue;
  String label(bool isBn) => isBn ? labelBn : labelEn;
}

class CalcChoiceInput {
  const CalcChoiceInput({required this.key, required this.labelBn, required this.labelEn, required this.options});
  final String key;
  final String labelBn;
  final String labelEn;
  final List<String> options;
}

class CalcResult {
  const CalcResult({required this.labelBn, required this.labelEn, required this.value, this.unit = '', this.isText = false});
  final String labelBn;
  final String labelEn;
  final String value; // already formatted
  final String unit;
  final bool isText;
  String label(bool isBn) => isBn ? labelBn : labelEn;
}

typedef ComputeFn = List<CalcResult> Function(Map<String, double> v, Map<String, String> choices);

class CalcDef {
  const CalcDef({
    required this.id,
    required this.category,
    required this.titleBn,
    required this.titleEn,
    required this.formulaBn,
    required this.formulaEn,
    required this.inputs,
    this.choices = const [],
    required this.compute,
    this.special = '',
  });
  final String id;
  final String category; // spinning | weaving | knitting | dyeing | garments | ttqc | converter
  final String titleBn;
  final String titleEn;
  final String formulaBn;
  final String formulaEn;
  final List<CalcInput> inputs;
  final List<CalcChoiceInput> choices;
  final ComputeFn compute;
  /// 'count' | 'aql' | 'unit' for the special interactive pages, '' otherwise.
  final String special;
  String title(bool isBn) => isBn ? titleBn : titleEn;
  String formula(bool isBn) => isBn ? formulaBn : formulaEn;
}

String _f(double v, [int d = 2]) {
  if (v.isNaN || v.isInfinite) return '—';
  final s = v.toStringAsFixed(d);
  // trim trailing zeros: 12.50 -> 12.5, 12.00 -> 12
  return s.contains('.') ? s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '') : s;
}

CalcResult r(String bn, String en, double v, [String unit = '', int d = 2]) =>
    CalcResult(labelBn: bn, labelEn: en, value: _f(v, d), unit: unit);
CalcResult rt(String bn, String en, String v) =>
    CalcResult(labelBn: bn, labelEn: en, value: v, isText: true);

final List<CalcDef> allCalculators = [
  // ── Spinning ─────────────────────────────────────────────────────────────
  const CalcDef(
    id: 'sp-count', category: 'spinning',
    titleBn: 'কাউন্ট কনভার্সন', titleEn: 'Count Conversion',
    formulaBn: 'Tex = 590.5 / Ne  •  Denier = 5315 / Ne  •  Nm = Ne × 1.693',
    formulaEn: 'Tex = 590.5 / Ne  •  Denier = 5315 / Ne  •  Nm = Ne × 1.693',
    inputs: [], special: 'count',
    compute: _noop,
  ),
  CalcDef(
    id: 'sp-twist', category: 'spinning',
    titleBn: 'টুইস্ট (TPI & TF)', titleEn: 'Twist (TPI & TF)',
    formulaBn: 'TPI = TF × √Ne  •  TF = TPI / √Ne',
    formulaEn: 'TPI = TF × √Ne  •  TF = TPI / √Ne',
    inputs: const [
      CalcInput(key: 'tf', labelBn: 'টুইস্ট ফ্যাক্টর', labelEn: 'Twist Factor', defaultValue: 4.5),
      CalcInput(key: 'ne', labelBn: 'কাউন্ট (Ne)', labelEn: 'Count (Ne)', defaultValue: 30),
      CalcInput(key: 'tpi', labelBn: 'TPI (TF বের করতে)', labelEn: 'TPI (to find TF)', defaultValue: 24),
    ],
    compute: (v, _) => [
      r('TPI মান', 'TPI', SpinningFormulas.tpi(v['tf']!, v['ne']!)),
      r('টুইস্ট ফ্যাক্টর', 'Twist Factor', SpinningFormulas.twistFactor(v['tpi']!, v['ne']!)),
    ],
  ),
  CalcDef(
    id: 'sp-strength', category: 'spinning',
    titleBn: 'স্ট্রেনথ (RKM & CSP)', titleEn: 'Strength (RKM & CSP)',
    formulaBn: 'RKM = Strength / Count  •  CSP = Count × Strength',
    formulaEn: 'RKM = Strength / Count  •  CSP = Count × Strength',
    inputs: const [
      CalcInput(key: 'strength', labelBn: 'স্ট্রেনথ (lbs)', labelEn: 'Strength (lbs)', defaultValue: 120),
      CalcInput(key: 'count', labelBn: 'কাউন্ট (Ne)', labelEn: 'Count (Ne)', defaultValue: 30),
    ],
    compute: (v, _) => [
      r('RKM মান', 'RKM', SpinningFormulas.yarnRkm(v['strength']!, v['count']!)),
      r('CSP মান', 'CSP', SpinningFormulas.csp(v['count']!, v['strength']!)),
    ],
  ),
  CalcDef(
    id: 'sp-production', category: 'spinning',
    titleBn: 'প্রডাকশন ও হাংক', titleEn: 'Production & Hank',
    formulaBn: 'Production = (Hank × Speed × Eff%) / 840  •  Kg = (Hanks × 840) / (Ne × 1000)',
    formulaEn: 'Production = (Hank × Speed × Eff%) / 840  •  Kg = (Hanks × 840) / (Ne × 1000)',
    inputs: const [
      CalcInput(key: 'hank', labelBn: 'হাংক', labelEn: 'Hank', defaultValue: 10),
      CalcInput(key: 'speed', labelBn: 'গতি (RPM)', labelEn: 'Speed (RPM)', defaultValue: 18000),
      CalcInput(key: 'eff', labelBn: 'এফিশিয়েন্সি (%)', labelEn: 'Efficiency (%)', defaultValue: 95),
      CalcInput(key: 'count', labelBn: 'কাউন্ট (Ne)', labelEn: 'Count (Ne)', defaultValue: 30),
    ],
    compute: (v, _) => [
      r('প্রডাকশন (হাংক/দিন)', 'Production (hank/day)',
          SpinningFormulas.productionSpindle(v['hank']!, v['speed']!, v['eff']!)),
      r('ওজন (কেজি)', 'Weight (kg)', SpinningFormulas.hankToKg(v['hank']!, v['count']!)),
    ],
  ),
  CalcDef(
    id: 'sp-quality', category: 'spinning',
    titleBn: 'ড্রাফট, ব্লেন্ড ও ওয়েস্ট', titleEn: 'Draft, Blend & Waste',
    formulaBn: 'Draft = Delivery / Feed  •  Waste% = (Input − Output) / Input × 100',
    formulaEn: 'Draft = Delivery / Feed  •  Waste% = (Input − Output) / Input × 100',
    inputs: const [
      CalcInput(key: 'feed', labelBn: 'ফিড কাউন্ট', labelEn: 'Feed Count', defaultValue: 1),
      CalcInput(key: 'delivery', labelBn: 'ডেলিভারি কাউন্ট', labelEn: 'Delivery Count', defaultValue: 8),
      CalcInput(key: 'fiberA', labelBn: 'ফাইবার A ওজন (কেজি)', labelEn: 'Fibre A weight (kg)', defaultValue: 60),
      CalcInput(key: 'total', labelBn: 'মোট ওজন (কেজি)', labelEn: 'Total weight (kg)', defaultValue: 100),
      CalcInput(key: 'input', labelBn: 'ইনপুট ওজন (কেজি)', labelEn: 'Input weight (kg)', defaultValue: 100),
      CalcInput(key: 'output', labelBn: 'আউটপুট ওজন (কেজি)', labelEn: 'Output weight (kg)', defaultValue: 92),
    ],
    compute: (v, _) => [
      r('ড্রাফট', 'Draft', SpinningFormulas.draft(v['feed']!, v['delivery']!)),
      r('ব্লেন্ড রেশিও (%)', 'Blend Ratio (%)', SpinningFormulas.blendRatioPct(v['fiberA']!, v['total']!), '%'),
      r('ইয়ার্ন রিয়ালাইজেশন (%)', 'Yarn Realisation (%)',
          SpinningFormulas.yarnRealisationPct(v['output']!, v['input']!), '%'),
      r('ওয়েস্ট (%)', 'Waste (%)', SpinningFormulas.wastePct(v['input']!, v['output']!), '%'),
    ],
  ),

  // ── Weaving ──────────────────────────────────────────────────────────────
  CalcDef(
    id: 'wv-gsm', category: 'weaving',
    titleBn: 'জিএসএম ও কভার ফ্যাক্টর', titleEn: 'GSM & Cover Factor',
    formulaBn: 'GSM = (EPI/WarpNe + PPI/WeftNe) × 25.6 × Crimp',
    formulaEn: 'GSM = (EPI/WarpNe + PPI/WeftNe) × 25.6 × Crimp',
    inputs: const [
      CalcInput(key: 'epi', labelBn: 'EPI', labelEn: 'EPI', defaultValue: 100),
      CalcInput(key: 'warpNe', labelBn: 'ওয়ার্প কাউন্ট (Ne)', labelEn: 'Warp Count (Ne)', defaultValue: 30),
      CalcInput(key: 'ppi', labelBn: 'PPI', labelEn: 'PPI', defaultValue: 80),
      CalcInput(key: 'weftNe', labelBn: 'ওয়েফট কাউন্ট (Ne)', labelEn: 'Weft Count (Ne)', defaultValue: 30),
      CalcInput(key: 'crimp', labelBn: 'ক্রিম্প ফ্যাক্টর', labelEn: 'Crimp Factor', defaultValue: 1.05),
      CalcInput(key: 'epd', labelBn: 'প্রতি ডেন্টে সুতা', labelEn: 'Ends per Dent', defaultValue: 2),
    ],
    compute: (v, _) => [
      r('জিএসএম', 'GSM', WeavingFormulas.gsm(v['epi']!, v['warpNe']!, v['ppi']!, v['weftNe']!, v['crimp']!), 'g/m²'),
      r('কভার ফ্যাক্টর', 'Cover Factor',
          WeavingFormulas.coverFactor(v['epi']!, v['warpNe']!, v['ppi']!, v['weftNe']!)),
      r('রিড কাউন্ট', 'Reed Count', WeavingFormulas.reedCount(v['epi']!, v['epd']!)),
    ],
  ),
  CalcDef(
    id: 'wv-dimension', category: 'weaving',
    titleBn: 'ওয়ার্প, ওয়েফট ও মাপ', titleEn: 'Warp, Weft & Dimensions',
    formulaBn: 'Width = Total Ends / EPI  •  Warp Wt = (EPI × W × L) / (Ne × 840 × 0.9144)',
    formulaEn: 'Width = Total Ends / EPI  •  Warp Wt = (EPI × W × L) / (Ne × 840 × 0.9144)',
    inputs: const [
      CalcInput(key: 'ends', labelBn: 'মোট এন্ড সংখ্যা', labelEn: 'Total Ends', defaultValue: 5000),
      CalcInput(key: 'epi', labelBn: 'EPI', labelEn: 'EPI', defaultValue: 100),
      CalcInput(key: 'width', labelBn: 'প্রস্থ (ইঞ্চি)', labelEn: 'Width (inch)', defaultValue: 60),
      CalcInput(key: 'length', labelBn: 'দৈর্ঘ্য (গজ)', labelEn: 'Length (yards)', defaultValue: 100),
      CalcInput(key: 'warpNe', labelBn: 'ওয়ার্প কাউন্ট (Ne)', labelEn: 'Warp Count (Ne)', defaultValue: 30),
      CalcInput(key: 'ppi', labelBn: 'PPI', labelEn: 'PPI', defaultValue: 80),
      CalcInput(key: 'weftNe', labelBn: 'ওয়েফট কাউন্ট (Ne)', labelEn: 'Weft Count (Ne)', defaultValue: 30),
      CalcInput(key: 'yarnLen', labelBn: 'সুতার দৈর্ঘ্য (cm)', labelEn: 'Yarn Length (cm)', defaultValue: 105),
      CalcInput(key: 'fabricLen', labelBn: 'কাপড়ের দৈর্ঘ্য (cm)', labelEn: 'Fabric Length (cm)', defaultValue: 100),
    ],
    compute: (v, _) => [
      r('কাপড়ের প্রস্থ (ইঞ্চি)', 'Cloth Width (inch)', WeavingFormulas.clothWidthInch(v['ends']!, v['epi']!), '"'),
      r('ওয়ার্প ওজন (কেজি)', 'Warp Weight (kg)',
          WeavingFormulas.warpWeightKg(v['epi']!, v['width']!, v['length']!, v['warpNe']!), 'kg'),
      r('ওয়েফট ওজন (কেজি)', 'Weft Weight (kg)',
          WeavingFormulas.weftWeightKg(v['ppi']!, v['width']!, v['length']!, v['weftNe']!), 'kg'),
      r('ক্রিম্প (%)', 'Crimp (%)', WeavingFormulas.crimpPct(v['yarnLen']!, v['fabricLen']!), '%'),
    ],
  ),
  CalcDef(
    id: 'wv-efficiency', category: 'weaving',
    titleBn: 'এফিশিয়েন্সি ও প্রডাকশন', titleEn: 'Efficiency & Production',
    formulaBn: 'Loom Eff% = Actual / Target × 100  •  Production = (PPM × 60 × Hrs × Eff%) / PPI × 0.9144',
    formulaEn: 'Loom Eff% = Actual / Target × 100  •  Production = (PPM × 60 × Hrs × Eff%) / PPI × 0.9144',
    inputs: const [
      CalcInput(key: 'actual', labelBn: 'প্রকৃত প্রডাকশন', labelEn: 'Actual Production', defaultValue: 90),
      CalcInput(key: 'target', labelBn: 'লক্ষ্য প্রডাকশন', labelEn: 'Target Production', defaultValue: 100),
      CalcInput(key: 'ppm', labelBn: 'PPM (পিকস/মিনিট)', labelEn: 'PPM (picks/min)', defaultValue: 200),
      CalcInput(key: 'hours', labelBn: 'ঘণ্টা/দিন', labelEn: 'Hours/day', defaultValue: 24),
      CalcInput(key: 'ppi', labelBn: 'PPI', labelEn: 'PPI', defaultValue: 80),
      CalcInput(key: 'rpm', labelBn: 'লুম RPM', labelEn: 'Loom RPM', defaultValue: 220),
    ],
    compute: (v, _) => [
      r('লুম এফিশিয়েন্সি (%)', 'Loom Efficiency (%)',
          WeavingFormulas.loomEfficiency(v['actual']!, v['target']!), '%'),
      r('প্রডাকশন (মিটার/দিন)', 'Production (m/day)',
          WeavingFormulas.productionMeterDay(v['ppm']!, v['hours']!, v['actual']! / v['target']! * 100, v['ppi']!), 'm'),
      r('পিকস/মিনিট', 'Picks/min',
          WeavingFormulas.picksPerMinute(v['rpm']!, v['actual']! / v['target']! * 100)),
    ],
  ),

  // ── Knitting ─────────────────────────────────────────────────────────────
  CalcDef(
    id: 'kn-gsm', category: 'knitting',
    titleBn: 'জিএসএম ও স্টিচ লেংথ', titleEn: 'GSM & Stitch Length',
    formulaBn: 'GSM = (WPI × CPI × SL × Tex) / 100  •  SL = 1 / (WPI × CPI)',
    formulaEn: 'GSM = (WPI × CPI × SL × Tex) / 100  •  SL = 1 / (WPI × CPI)',
    inputs: const [
      CalcInput(key: 'wpi', labelBn: 'WPI', labelEn: 'WPI', defaultValue: 22),
      CalcInput(key: 'cpi', labelBn: 'CPI', labelEn: 'CPI', defaultValue: 28),
      CalcInput(key: 'sl', labelBn: 'স্টিচ লেংথ (cm)', labelEn: 'Stitch Length (cm)', defaultValue: 0.28),
      CalcInput(key: 'tex', labelBn: 'সুতার Tex', labelEn: 'Yarn Tex', defaultValue: 20),
    ],
    compute: (v, _) => [
      r('জিএসএম', 'GSM', KnittingFormulas.gsm(v['wpi']!, v['cpi']!, v['sl']!, v['tex']!), 'g/m²'),
      r('স্টিচ লেংথ (cm)', 'Stitch Length (cm)', KnittingFormulas.stitchLength(v['wpi']!, v['cpi']!), 'cm', 4),
      r('লুপ ডেনসিটি', 'Loop Density', KnittingFormulas.loopDensity(v['wpi']!, v['cpi']!)),
      r('টাইটনেস ফ্যাক্টর', 'Tightness Factor', KnittingFormulas.tightnessFactor(v['tex']!, v['sl']!)),
    ],
  ),
  CalcDef(
    id: 'kn-production', category: 'knitting',
    titleBn: 'প্রডাকশন ও কনসাম্পশন', titleEn: 'Production & Consumption',
    formulaBn: 'Production = (RPM × Feeders × SL × Tex × 60 × Hrs) / 10⁹',
    formulaEn: 'Production = (RPM × Feeders × SL × Tex × 60 × Hrs) / 10⁹',
    inputs: const [
      CalcInput(key: 'rpm', labelBn: 'RPM', labelEn: 'RPM', defaultValue: 25),
      CalcInput(key: 'feeders', labelBn: 'ফিডার সংখ্যা', labelEn: 'Feeders', defaultValue: 72),
      CalcInput(key: 'sl', labelBn: 'স্টিচ লেংথ (cm)', labelEn: 'Stitch Length (cm)', defaultValue: 0.28),
      CalcInput(key: 'tex', labelBn: 'সুতার Tex', labelEn: 'Yarn Tex', defaultValue: 20),
      CalcInput(key: 'hours', labelBn: 'ঘণ্টা/শিফট', labelEn: 'Hours/shift', defaultValue: 12),
      CalcInput(key: 'fabricKg', labelBn: 'কাপড়ের ওজন (কেজি)', labelEn: 'Fabric Weight (kg)', defaultValue: 100),
      CalcInput(key: 'waste', labelBn: 'ওয়েস্ট (%)', labelEn: 'Waste (%)', defaultValue: 5),
    ],
    compute: (v, _) => [
      r('প্রডাকশন (কেজি/শিফট)', 'Production (kg/shift)',
          KnittingFormulas.productionKgShift(v['rpm']!, v['feeders']!, v['sl']!, v['tex']!, v['hours']!), 'kg'),
      r('ইয়ার্ন কনসাম্পশন (কেজি)', 'Yarn Consumption (kg)',
          KnittingFormulas.yarnConsumptionKg(v['fabricKg']!, v['waste']!), 'kg'),
    ],
  ),
  CalcDef(
    id: 'kn-single-jersey', category: 'knitting',
    titleBn: 'সিঙ্গেল জার্সি প্রডাকশন', titleEn: 'Single Jersey Production',
    formulaBn: 'Needles = Dia × Gauge × π  •  Kg/shift = (Needles × SL × RPM × Eff% × Feeders × Hrs × 60) / (1693517 × Ne)',
    formulaEn: 'Needles = Dia × Gauge × π  •  Kg/shift = (Needles × SL × RPM × Eff% × Feeders × Hrs × 60) / (1693517 × Ne)',
    inputs: const [
      CalcInput(key: 'dia', labelBn: 'ডায়া (ইঞ্চি)', labelEn: 'Diameter (inch)', defaultValue: 30),
      CalcInput(key: 'gauge', labelBn: 'গেজ', labelEn: 'Gauge', defaultValue: 24),
      CalcInput(key: 'rpm', labelBn: 'RPM', labelEn: 'RPM', defaultValue: 25),
      CalcInput(key: 'sl', labelBn: 'স্টিচ লেংথ (mm)', labelEn: 'Stitch Length (mm)', defaultValue: 2.8),
      CalcInput(key: 'ne', labelBn: 'ইয়ার্ন কাউন্ট (Ne)', labelEn: 'Yarn Count (Ne)', defaultValue: 30),
      CalcInput(key: 'eff', labelBn: 'এফিশিয়েন্সি (%)', labelEn: 'Efficiency (%)', defaultValue: 85),
      CalcInput(key: 'feeders', labelBn: 'ফিডার সংখ্যা', labelEn: 'Feeders', defaultValue: 90),
      CalcInput(key: 'hours', labelBn: 'ঘণ্টা/শিফট', labelEn: 'Hours/shift', defaultValue: 12),
    ],
    compute: (v, _) {
      final res = KnittingFormulas.singleJerseyProduction(
          v['dia']!, v['gauge']!, v['rpm']!, v['sl']!, v['ne']!, v['eff']!, v['feeders']!, v['hours']!);
      return [
        r('নিডল সংখ্যা', 'Needles', res.needles.toDouble(), '', 0),
        r('প্রডাকশন (কেজি/ঘণ্টা)', 'Production (kg/hr)', res.kgHr, 'kg'),
        r('প্রডাকশন (কেজি/শিফট)', 'Production (kg/shift)', res.kgShift, 'kg'),
      ];
    },
  ),
  CalcDef(
    id: 'kn-fabric', category: 'knitting',
    titleBn: 'ফ্যাব্রিক প্রপার্টি', titleEn: 'Fabric Properties',
    formulaBn: 'Tex = (GSM × 100) / (WPI × CPI × SL)  •  Ne = 590.5 / Tex',
    formulaEn: 'Tex = (GSM × 100) / (WPI × CPI × SL)  •  Ne = 590.5 / Tex',
    inputs: const [
      CalcInput(key: 'gsm', labelBn: 'GSM', labelEn: 'GSM', defaultValue: 180),
      CalcInput(key: 'wpi', labelBn: 'WPI', labelEn: 'WPI', defaultValue: 22),
      CalcInput(key: 'cpi', labelBn: 'CPI', labelEn: 'CPI', defaultValue: 28),
      CalcInput(key: 'sl', labelBn: 'স্টিচ লেংথ (cm)', labelEn: 'Stitch Length (cm)', defaultValue: 0.28),
      CalcInput(key: 'shrink', labelBn: 'শ্রিংকেজ (%)', labelEn: 'Shrinkage (%)', defaultValue: 5),
      CalcInput(key: 'width', labelBn: 'ফাইনাল প্রস্থ (cm)', labelEn: 'Final Width (cm)', defaultValue: 150),
    ],
    compute: (v, _) => [
      r('সুতার Tex', 'Yarn Tex',
          KnittingFormulas.yarnTexFromGsm(v['gsm']!, v['wpi']!, v['cpi']!, v['sl']!)),
      r('সুতার Ne', 'Yarn Ne',
          KnittingFormulas.yarnNeFromGsm(v['gsm']!, v['wpi']!, v['cpi']!, v['sl']!)),
      r('গ্রে প্রস্থ (cm)', 'Grey Width (cm)',
          KnittingFormulas.shrinkageAllowance(v['width']!, v['shrink']!), 'cm'),
      rt('ফ্যাব্রিক গ্রেড', 'Fabric Grade',
          TtqcFormulas.fabricGradeByGsm(v['gsm']!)),
    ],
  ),

  // ── Dyeing ───────────────────────────────────────────────────────────────
  CalcDef(
    id: 'dy-liquor', category: 'dyeing',
    titleBn: 'লিকার রেশিও ও লবণ', titleEn: 'Liquor Ratio & Salt',
    formulaBn: 'LR = Water (L) / Fabric (kg)  •  Water = Fabric × LR',
    formulaEn: 'LR = Water (L) / Fabric (kg)  •  Water = Fabric × LR',
    inputs: const [
      CalcInput(key: 'water', labelBn: 'পানি (লিটার)', labelEn: 'Water (litres)', defaultValue: 1000),
      CalcInput(key: 'fabric', labelBn: 'কাপড় (কেজি)', labelEn: 'Fabric (kg)', defaultValue: 100),
      CalcInput(key: 'shade', labelBn: 'শেড (%)', labelEn: 'Shade (%)', defaultValue: 1.5),
    ],
    compute: (v, _) => [
      r('লিকার রেশিও', 'Liquor Ratio', DyeingFormulas.liquorRatio(v['water']!, v['fabric']!), ':1'),
      r('পানি লাগবে (লিটার)', 'Water Required (L)',
          DyeingFormulas.waterLiters(v['fabric']!, DyeingFormulas.liquorRatio(v['water']!, v['fabric']!)), 'L'),
      r('লবণ ডোজ (গ্রাম)', 'Salt Dosage (g)', DyeingFormulas.saltDosage(v['fabric']!, v['shade']!), 'g'),
    ],
  ),
  CalcDef(
    id: 'dy-chemical', category: 'dyeing',
    titleBn: 'কেমিক্যাল ডোজিং', titleEn: 'Chemical Dosing',
    formulaBn: 'Dosing (g/L) = Chemical (g) / Water (L)  •  Dose = (Fabric × OWF% × 1000) / (Density × 100)',
    formulaEn: 'Dosing (g/L) = Chemical (g) / Water (L)  •  Dose = (Fabric × OWF% × 1000) / (Density × 100)',
    inputs: const [
      CalcInput(key: 'chem', labelBn: 'কেমিক্যাল (গ্রাম)', labelEn: 'Chemical (g)', defaultValue: 500),
      CalcInput(key: 'water', labelBn: 'পানি (লিটার)', labelEn: 'Water (litres)', defaultValue: 1000),
      CalcInput(key: 'fabric', labelBn: 'কাপড় (কেজি)', labelEn: 'Fabric (kg)', defaultValue: 100),
      CalcInput(key: 'owf', labelBn: 'OWF (%)', labelEn: 'OWF (%)', defaultValue: 2),
      CalcInput(key: 'density', labelBn: 'ডেনসিটি (g/ml)', labelEn: 'Density (g/ml)', defaultValue: 1.2),
      CalcInput(key: 'lr', labelBn: 'লিকার রেশিও', labelEn: 'Liquor Ratio', defaultValue: 10),
    ],
    compute: (v, _) => [
      r('কনসেন্ট্রেশন (g/L)', 'Concentration (g/L)', DyeingFormulas.chemConc(v['chem']!, v['water']!), 'g/L'),
      r('ডোজ (ml)', 'Dosage (ml)', DyeingFormulas.dosageMl(v['density']!, v['owf']!, v['fabric']!), 'ml'),
      r('কেমিক্যাল ডোজিং (গ্রাম)', 'Chemical Dosing (g)',
          DyeingFormulas.chemDosing(v['owf']!, v['fabric']!, v['lr']!), 'g'),
      r('অক্সিলিয়ারি (কেজি)', 'Auxiliary (kg)', DyeingFormulas.auxiliaryKg(v['owf']!, v['fabric']!), 'kg'),
    ],
  ),
  CalcDef(
    id: 'dy-recipe', category: 'dyeing',
    titleBn: 'রেসিপি স্কেলিং ও ব্যাচ', titleEn: 'Recipe Scaling & Batch',
    formulaBn: 'Dye (kg) = Fabric × OWF% / 100  •  New = Chemical × New Batch / Old Batch',
    formulaEn: 'Dye (kg) = Fabric × OWF% / 100  •  New = Chemical × New Batch / Old Batch',
    inputs: const [
      CalcInput(key: 'owf', labelBn: 'ডাই OWF (%)', labelEn: 'Dye OWF (%)', defaultValue: 2),
      CalcInput(key: 'fabric', labelBn: 'কাপড় (কেজি)', labelEn: 'Fabric (kg)', defaultValue: 100),
      CalcInput(key: 'chem', labelBn: 'কেমিক্যাল (গ্রাম)', labelEn: 'Chemical (g)', defaultValue: 500),
      CalcInput(key: 'oldBatch', labelBn: 'পুরনো ব্যাচ (কেজি)', labelEn: 'Old Batch (kg)', defaultValue: 100),
      CalcInput(key: 'newBatch', labelBn: 'নতুন ব্যাচ (কেজি)', labelEn: 'New Batch (kg)', defaultValue: 250),
    ],
    compute: (v, _) => [
      r('ডাই লাগবে (কেজি)', 'Dye Required (kg)', DyeingFormulas.dyeQuantityKg(v['owf']!, v['fabric']!), 'kg'),
      r('নতুন ব্যাচে কেমিক্যাল (গ্রাম)', 'Chemical for New Batch (g)',
          DyeingFormulas.recipeScaling(v['chem']!, v['oldBatch']!, v['newBatch']!), 'g'),
      r('সোডা অ্যাশ (গ্রাম)', 'Soda Ash (g)', DyeingFormulas.sodaAshG(v['owf']!, v['fabric']!), 'g'),
    ],
  ),

  // ── Garments ─────────────────────────────────────────────────────────────
  CalcDef(
    id: 'gm-efficiency', category: 'garments',
    titleBn: 'লাইন ও অপারেটর এফিশিয়েন্সি', titleEn: 'Line & Operator Efficiency',
    formulaBn: 'Line Eff% = SMV / (Workers × Minutes × Target%) × 100',
    formulaEn: 'Line Eff% = SMV / (Workers × Minutes × Target%) × 100',
    inputs: const [
      CalcInput(key: 'smv', labelBn: 'SMV (মিনিট)', labelEn: 'SMV (minutes)', defaultValue: 12),
      CalcInput(key: 'workers', labelBn: 'শ্রমিক সংখ্যা', labelEn: 'Workers', defaultValue: 30),
      CalcInput(key: 'minutes', labelBn: 'কাজের মিনিট', labelEn: 'Working Minutes', defaultValue: 480),
      CalcInput(key: 'target', labelBn: 'টার্গেট এফিশিয়েন্সি (%)', labelEn: 'Target Efficiency (%)', defaultValue: 70),
      CalcInput(key: 'actual', labelBn: 'প্রকৃত আউটপুট', labelEn: 'Actual Output', defaultValue: 900),
      CalcInput(key: 'targetOut', labelBn: 'লক্ষ্য আউটপুট', labelEn: 'Target Output', defaultValue: 1000),
    ],
    compute: (v, _) => [
      r('লাইন এফিশিয়েন্সি (%)', 'Line Efficiency (%)',
          GarmentsFormulas.lineEfficiency(v['smv']!, v['workers']!, v['minutes']!, v['target']!), '%'),
      r('অপারেটর এফিশিয়েন্সি (%)', 'Operator Efficiency (%)',
          GarmentsFormulas.operatorEfficiency(v['actual']!, v['targetOut']!), '%'),
      r('পিস/ঘণ্টা', 'Pieces/hour', GarmentsFormulas.piecesPerHour(v['smv']!)),
    ],
  ),
  CalcDef(
    id: 'gm-consumption', category: 'garments',
    titleBn: 'ফ্যাব্রিক কনসাম্পশন ও মার্কার', titleEn: 'Fabric Consumption & Marker',
    formulaBn: 'Consumption (kg) = (L+Allow) × (W+Allow) × GSM / 10,000,000',
    formulaEn: 'Consumption (kg) = (L+Allow) × (W+Allow) × GSM / 10,000,000',
    inputs: const [
      CalcInput(key: 'length', labelBn: 'দৈর্ঘ্য (cm)', labelEn: 'Length (cm)', defaultValue: 70),
      CalcInput(key: 'width', labelBn: 'প্রস্থ (cm)', labelEn: 'Width (cm)', defaultValue: 55),
      CalcInput(key: 'allowL', labelBn: 'দৈর্ঘ্য অ্যালাউন্স (cm)', labelEn: 'Length Allowance (cm)', defaultValue: 5),
      CalcInput(key: 'allowW', labelBn: 'প্রস্থ অ্যালাউন্স (cm)', labelEn: 'Width Allowance (cm)', defaultValue: 5),
      CalcInput(key: 'gsm', labelBn: 'GSM', labelEn: 'GSM', defaultValue: 180),
      CalcInput(key: 'pattern', labelBn: 'প্যাটার্ন এরিয়া', labelEn: 'Pattern Area', defaultValue: 85),
      CalcInput(key: 'marker', labelBn: 'মার্কার এরিয়া', labelEn: 'Marker Area', defaultValue: 100),
    ],
    compute: (v, _) => [
      r('ফ্যাব্রিক কনসাম্পশন (কেজি/পিস)', 'Fabric Consumption (kg/pc)',
          GarmentsFormulas.fabricConsumption(v['length']!, v['width']!, v['allowL']!, v['allowW']!, v['gsm']!), 'kg', 4),
      r('মার্কার এফিশিয়েন্সি (%)', 'Marker Efficiency (%)',
          GarmentsFormulas.markerEfficiency(v['pattern']!, v['marker']!), '%'),
    ],
  ),
  CalcDef(
    id: 'gm-target', category: 'garments',
    titleBn: 'টার্গেট, কস্ট ও WIP', titleEn: 'Targets, Cost & WIP',
    formulaBn: 'Daily Target = (Workers × Hrs × 60 × Eff%) / SMV  •  CMT = Cutting + Sewing + Finishing',
    formulaEn: 'Daily Target = (Workers × Hrs × 60 × Eff%) / SMV  •  CMT = Cutting + Sewing + Finishing',
    inputs: const [
      CalcInput(key: 'workers', labelBn: 'শ্রমিক সংখ্যা', labelEn: 'Workers', defaultValue: 30),
      CalcInput(key: 'hours', labelBn: 'ঘণ্টা/দিন', labelEn: 'Hours/day', defaultValue: 8),
      CalcInput(key: 'smv', labelBn: 'SMV (মিনিট)', labelEn: 'SMV (minutes)', defaultValue: 12),
      CalcInput(key: 'eff', labelBn: 'এফিশিয়েন্সি (%)', labelEn: 'Efficiency (%)', defaultValue: 70),
      CalcInput(key: 'cutting', labelBn: 'কাটিং কস্ট', labelEn: 'Cutting Cost', defaultValue: 5),
      CalcInput(key: 'sewing', labelBn: 'সেলাই কস্ট', labelEn: 'Sewing Cost', defaultValue: 15),
      CalcInput(key: 'finishing', labelBn: 'ফিনিশিং কস্ট', labelEn: 'Finishing Cost', defaultValue: 5),
      CalcInput(key: 'rejected', labelBn: 'রিজেক্ট পিস', labelEn: 'Rejected Pieces', defaultValue: 12),
      CalcInput(key: 'total', labelBn: 'মোট পিস', labelEn: 'Total Pieces', defaultValue: 1000),
    ],
    compute: (v, _) => [
      r('ডেইলি টার্গেট (পিস)', 'Daily Target (pcs)',
          GarmentsFormulas.dailyTarget(v['workers']!, v['hours']!, v['smv']!, v['eff']!), 'pcs', 0),
      r('CMT কস্ট', 'CMT Cost', GarmentsFormulas.cmt(v['cutting']!, v['sewing']!, v['finishing']!)),
      r('রিজেকশন (%)', 'Rejection (%)', GarmentsFormulas.rejectionPct(v['rejected']!, v['total']!), '%'),
    ],
  ),

  // ── TTQC ─────────────────────────────────────────────────────────────────
  const CalcDef(
    id: 'tt-aql', category: 'ttqc',
    titleBn: 'AQL স্যাম্পলিং', titleEn: 'AQL Sampling',
    formulaBn: 'ISO 2859-1 — Lot size, AQL level ও Inspection level অনুযায়ী sample size, Accept ও Reject সংখ্যা',
    formulaEn: 'ISO 2859-1 — Sample size, Accept and Reject numbers from lot size, AQL level and inspection level',
    inputs: [], special: 'aql',
    compute: _noop,
  ),
  CalcDef(
    id: 'tt-defect', category: 'ttqc',
    titleBn: 'ডিফেক্ট মেট্রিক্স', titleEn: 'Defect Metrics',
    formulaBn: 'Defect% = Defective / Total × 100  •  DHU = Defects / Inspected × 100',
    formulaEn: 'Defect% = Defective / Total × 100  •  DHU = Defects / Inspected × 100',
    inputs: const [
      CalcInput(key: 'defective', labelBn: 'ডিফেক্টিভ পিস', labelEn: 'Defective Pieces', defaultValue: 15),
      CalcInput(key: 'total', labelBn: 'মোট পিস', labelEn: 'Total Pieces', defaultValue: 1000),
      CalcInput(key: 'critical', labelBn: 'Critical ডিফেক্ট', labelEn: 'Critical Defects', defaultValue: 2),
      CalcInput(key: 'major', labelBn: 'Major ডিফেক্ট', labelEn: 'Major Defects', defaultValue: 8),
      CalcInput(key: 'minor', labelBn: 'Minor ডিফেক্ট', labelEn: 'Minor Defects', defaultValue: 20),
    ],
    compute: (v, _) => [
      r('ডিফেক্ট রেট (%)', 'Defect Rate (%)', TtqcFormulas.defectRate(v['defective']!, v['total']!), '%'),
      r('DHU (%)', 'DHU (%)', TtqcFormulas.dhu(v['defective']!, v['total']!), '%'),
      r('Weighted DHU (%)', 'Weighted DHU (%)',
          TtqcFormulas.weightedDhu(v['critical']!, v['major']!, v['minor']!, v['total']!), '%'),
      r('পাস রেট (%)', 'Pass Rate (%)',
          TtqcFormulas.passRate(v['total']! - v['defective']!, v['total']!), '%'),
    ],
  ),
  CalcDef(
    id: 'tt-quality', category: 'ttqc',
    titleBn: 'কোয়ালিটি মেট্রিক্স', titleEn: 'Quality Metrics',
    formulaBn: 'DPMO = (Defects / Sample) × 1,000,000  •  FPY = (1 − DPMO/10⁶) × 100',
    formulaEn: 'DPMO = (Defects / Sample) × 1,000,000  •  FPY = (1 − DPMO/10⁶) × 100',
    inputs: const [
      CalcInput(key: 'defects', labelBn: 'ডিফেক্ট সংখ্যা', labelEn: 'Defects', defaultValue: 25),
      CalcInput(key: 'sample', labelBn: 'স্যাম্পল সংখ্যা', labelEn: 'Sample Size', defaultValue: 10000),
      CalcInput(key: 'sigma', labelBn: 'সিগমা লেভেল', labelEn: 'Sigma Level', defaultValue: 4),
      CalcInput(key: 'found', labelBn: 'পাওয়া ত্রুটি', labelEn: 'Findings', defaultValue: 3),
      CalcInput(key: 'possible', labelBn: 'সম্ভাব্য ত্রুটি', labelEn: 'Possible Findings', defaultValue: 50),
    ],
    compute: (v, _) {
      final dpmo = TtqcFormulas.dpmo(v['defects']!, v['sample']!);
      return [
        r('DPMO', 'DPMO', dpmo, '', 0),
        r('First Pass Yield (%)', 'First Pass Yield (%)', TtqcFormulas.firstPassYield(dpmo), '%'),
        r('CpK', 'CpK', TtqcFormulas.cpk(v['sigma']!)),
        r('অডিট স্কোর (%)', 'Audit Score (%)', TtqcFormulas.auditScore(v['found']!, v['possible']!), '%'),
      ];
    },
  ),
  CalcDef(
    id: 'tt-fabric', category: 'ttqc',
    titleBn: 'ফ্যাব্রিক টেস্ট', titleEn: 'Fabric Tests',
    formulaBn: '4-Point = (Penalty Points / Total Yards) × 100  •  ≤20 = A, ≤40 = B, নাহলে C',
    formulaEn: '4-Point = (Penalty Points / Total Yards) × 100  •  ≤20 = A, ≤40 = B, else C',
    inputs: const [
      CalcInput(key: 'points', labelBn: 'পেনাল্টি পয়েন্ট', labelEn: 'Penalty Points', defaultValue: 28),
      CalcInput(key: 'yards', labelBn: 'মোট গজ', labelEn: 'Total Yards', defaultValue: 200),
      CalcInput(key: 'before', labelBn: 'আগের দৈর্ঘ্য', labelEn: 'Length Before', defaultValue: 100),
      CalcInput(key: 'after', labelBn: 'পরের দৈর্ঘ্য', labelEn: 'Length After', defaultValue: 97),
      CalcInput(key: 'actualGsm', labelBn: 'প্রকৃত GSM', labelEn: 'Actual GSM', defaultValue: 185),
      CalcInput(key: 'nominalGsm', labelBn: 'নমিনাল GSM', labelEn: 'Nominal GSM', defaultValue: 180),
    ],
    compute: (v, _) {
      final pts = TtqcFormulas.fabric4point(v['points']!, v['yards']!);
      return [
        r('4-Point স্কোর', '4-Point Score', pts),
        rt('গ্রেড', 'Grade', TtqcFormulas.gradeFromPoints(pts)),
        r('শ্রিংকেজ (%)', 'Shrinkage (%)', TtqcFormulas.shrinkagePct(v['before']!, v['after']!), '%'),
        r('GSM টলারেন্স (%)', 'GSM Tolerance (%)',
            TtqcFormulas.gsmTolerancePct(v['actualGsm']!, v['nominalGsm']!), '%'),
      ];
    },
  ),

  // ── Converter ────────────────────────────────────────────────────────────
  const CalcDef(
    id: 'co-unit', category: 'converter',
    titleBn: 'ইউনিট কনভার্টার', titleEn: 'Unit Converter',
    formulaBn: 'দৈর্ঘ্য, ওজন ও তাপমাত্রা রূপান্তর',
    formulaEn: 'Length, weight and temperature conversion',
    inputs: [], special: 'unit',
    compute: _noop,
  ),
];

List<CalcResult> _noop(Map<String, double> _, Map<String, String> __) => const [];

// ─── Categories ─────────────────────────────────────────────────────────────
class CategoryDef {
  const CategoryDef({required this.id, required this.titleBn, required this.titleEn, required this.descBn, required this.descEn, required this.icon});
  final String id;
  final String titleBn;
  final String titleEn;
  final String descBn;
  final String descEn;
  final String icon; // material icon name key, resolved in UI
  String title(bool isBn) => isBn ? titleBn : titleEn;
  String desc(bool isBn) => isBn ? descBn : descEn;
}

const List<CategoryDef> categories = [
  CategoryDef(id: 'spinning', titleBn: 'স্পিনিং', titleEn: 'Spinning',
      descBn: 'কাউন্ট, টুইস্ট, স্ট্রেনথ ও প্রডাকশন ক্যালকুলেটর',
      descEn: 'Count, twist, strength and production calculators', icon: 'spinning'),
  CategoryDef(id: 'weaving', titleBn: 'উইভিং', titleEn: 'Weaving',
      descBn: 'জিএসএম, রিড, ওজন, এফিশিয়েন্সি ও প্রডাকশন',
      descEn: 'GSM, reed, weight, efficiency and production', icon: 'weaving'),
  CategoryDef(id: 'knitting', titleBn: 'নিটিং', titleEn: 'Knitting',
      descBn: 'জিএসএম, স্টিচ, প্রডাকশন ও টাইটনেস ফ্যাক্টর',
      descEn: 'GSM, stitch, production and tightness factor', icon: 'knitting'),
  CategoryDef(id: 'dyeing', titleBn: 'ডাইং', titleEn: 'Dyeing',
      descBn: 'লিকার রেশিও, কেমিক্যাল ডোজিং ও রেসিপি স্কেলিং',
      descEn: 'Liquor ratio, chemical dosing and recipe scaling', icon: 'dyeing'),
  CategoryDef(id: 'garments', titleBn: 'গার্মেন্টস', titleEn: 'Garments',
      descBn: 'এফিশিয়েন্সি, কনসাম্পশন, টার্গেট ও কস্টিং',
      descEn: 'Efficiency, consumption, target and costing', icon: 'garments'),
  CategoryDef(id: 'ttqc', titleBn: 'টি.টি.কিউ.সি', titleEn: 'TTQC',
      descBn: 'AQL, ডিফেক্ট রেট, DHU ও কোয়ালিটি মেট্রিক্স',
      descEn: 'AQL, defect rate, DHU and quality metrics', icon: 'ttqc'),
  CategoryDef(id: 'converter', titleBn: 'কনভার্টার', titleEn: 'Converter',
      descBn: 'দৈর্ঘ্য, ওজন, সুতার কাউন্ট ও তাপমাত্রা রূপান্তরকারী',
      descEn: 'Length, weight, yarn count and temperature converters', icon: 'converter'),
];

CalcDef? findCalculator(String id) {
  for (final c in allCalculators) {
    if (c.id == id) return c;
  }
  return null;
}

List<CalcDef> calculatorsForCategory(String categoryId) =>
    allCalculators.where((c) => c.category == categoryId).toList();
