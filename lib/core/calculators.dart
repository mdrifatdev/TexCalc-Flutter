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
    formulaBn: 'RKM = Strength × Ne × 0.0064  •  CSP = Count × Strength',
    formulaEn: 'RKM = Strength × Ne × 0.0064  •  CSP = Count × Strength',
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
    titleBn: 'রিং ফ্রেম প্রডাকশন', titleEn: 'Ring Frame Production',
    formulaBn: 'Kg/shift = (RPM × 60 × Hrs × Eff% × Tex) / (TPI × 39.37 × 10⁶)  •  TPI = TF × √Ne',
    formulaEn: 'Kg/shift = (RPM × 60 × Hrs × Eff% × Tex) / (TPI × 39.37 × 10⁶)  •  TPI = TF × √Ne',
    inputs: const [
      CalcInput(key: 'speed', labelBn: 'স্পিন্ডল গতি (RPM)', labelEn: 'Spindle Speed (RPM)', defaultValue: 18000),
      CalcInput(key: 'tf', labelBn: 'টুইস্ট ফ্যাক্টর', labelEn: 'Twist Factor', defaultValue: 4.5),
      CalcInput(key: 'count', labelBn: 'কাউন্ট (Ne)', labelEn: 'Count (Ne)', defaultValue: 30),
      CalcInput(key: 'eff', labelBn: 'এফিশিয়েন্সি (%)', labelEn: 'Efficiency (%)', defaultValue: 95),
      CalcInput(key: 'hours', labelBn: 'ঘণ্টা/শিফট', labelEn: 'Hours/shift', defaultValue: 8),
      CalcInput(key: 'hank', labelBn: 'হাংক (ওজন বের করতে)', labelEn: 'Hanks (to weigh)', defaultValue: 10),
    ],
    compute: (v, _) {
      final res = SpinningFormulas.ringFrameProduction(
          v['speed']!, v['tf']!, v['count']!, v['eff']!, v['hours']!);
      return [
        r('প্রডাকশন (কেজি/শিফট)', 'Production (kg/shift)', res.kgShift, 'kg'),
        r('প্রডাকশন (হাংক/শিফট)', 'Production (hanks/shift)', res.hanksShift),
        r('হাংকের ওজন (কেজি)', 'Weight of Hanks (kg)',
            SpinningFormulas.hankToKg(v['hank']!, v['count']!), 'kg'),
      ];
    },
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

  CalcDef(
    id: 'sp-roving', category: 'spinning',
    titleBn: 'রোভিং হাংক ও ববিন', titleEn: 'Roving Hank & Bobbin',
    formulaBn: 'Roving Hank = (Length × 453.6) / (840 × Weight)  •  Bobbin Wt (g) = Length / (840 × Ne) × 453.6',
    formulaEn: 'Roving Hank = (Length × 453.6) / (840 × Weight)  •  Bobbin Wt (g) = Length / (840 × Ne) × 453.6',
    inputs: const [
      CalcInput(key: 'weight', labelBn: 'রোভিং ওজন (গ্রাম)', labelEn: 'Roving Weight (g)', defaultValue: 500),
      CalcInput(key: 'length', labelBn: 'রোভিং দৈর্ঘ্য (গজ)', labelEn: 'Roving Length (yards)', defaultValue: 1000),
      CalcInput(key: 'yarnLen', labelBn: 'সুতার দৈর্ঘ্য (গজ)', labelEn: 'Yarn Length (yards)', defaultValue: 1000),
      CalcInput(key: 'count', labelBn: 'কাউন্ট (Ne)', labelEn: 'Count (Ne)', defaultValue: 30),
    ],
    compute: (v, _) => [
      r('রোভিং হাংক', 'Roving Hank', SpinningFormulas.rovingHank(v['weight']!, v['length']!)),
      r('ববিন ওজন (গ্রাম)', 'Bobbin Weight (g)',
          SpinningFormulas.bobbinWeightG(v['yarnLen']!, v['count']!), 'g'),
    ],
  ),
  CalcDef(
    id: 'sp-yarn-dia', category: 'spinning',
    titleBn: 'সুতার ডায়ামিটার', titleEn: 'Yarn Diameter',
    formulaBn: 'Dia (mm) = 0.907 / √Ne  •  Ne = (0.907 / Dia)²',
    formulaEn: 'Dia (mm) = 0.907 / √Ne  •  Ne = (0.907 / Dia)²',
    inputs: const [
      CalcInput(key: 'ne', labelBn: 'কাউন্ট (Ne)', labelEn: 'Count (Ne)', defaultValue: 30),
      CalcInput(key: 'dia', labelBn: 'ডায়ামিটার (mm)', labelEn: 'Diameter (mm)', defaultValue: 0.166),
    ],
    compute: (v, _) => [
      r('সুতার ডায়ামিটার (mm)', 'Yarn Diameter (mm)',
          SpinningFormulas.yarnDiameterMm(v['ne']!), 'mm', 3),
      r('কাউন্ট (Ne)', 'Count (Ne)', SpinningFormulas.neFromDiameterMm(v['dia']!)),
    ],
  ),

  // ── Weaving ──────────────────────────────────────────────────────────────
  CalcDef(
    id: 'wv-gsm', category: 'weaving',
    titleBn: 'জিএসএম ও কভার ফ্যাক্টর', titleEn: 'GSM & Cover Factor',
    formulaBn: 'GSM = (EPI/WarpNe + PPI/WeftNe) × 23.25 × Crimp',
    formulaEn: 'GSM = (EPI/WarpNe + PPI/WeftNe) × 23.25 × Crimp',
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
    formulaBn: 'Width = Total Ends / EPI  •  Warp Wt (kg) = (EPI × W × L × 0.454) / (Ne × 840)',
    formulaEn: 'Width = Total Ends / EPI  •  Warp Wt (kg) = (EPI × W × L × 0.454) / (Ne × 840)',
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
    formulaBn: 'Loom Eff% = Actual / Target × 100  •  Production (m/day) = (PPM × 60 × Hrs × Eff%) / PPI × 0.0254',
    formulaEn: 'Loom Eff% = Actual / Target × 100  •  Production (m/day) = (PPM × 60 × Hrs × Eff%) / PPI × 0.0254',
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

  CalcDef(
    id: 'wv-reed', category: 'weaving',
    titleBn: 'রিড ও EPI', titleEn: 'Reed & EPI',
    formulaBn: 'EPI = Reed × Ends/Dent  •  Reed Width = Cloth Width × (1 + Crimp%)',
    formulaEn: 'EPI = Reed × Ends/Dent  •  Reed Width = Cloth Width × (1 + Crimp%)',
    inputs: const [
      CalcInput(key: 'reed', labelBn: 'রিড কাউন্ট', labelEn: 'Reed Count', defaultValue: 50),
      CalcInput(key: 'epd', labelBn: 'প্রতি ডেন্টে সুতা', labelEn: 'Ends per Dent', defaultValue: 2),
      CalcInput(key: 'width', labelBn: 'কাপড়ের প্রস্থ (ইঞ্চি)', labelEn: 'Cloth Width (inch)', defaultValue: 60),
      CalcInput(key: 'crimp', labelBn: 'ক্রিম্প (%)', labelEn: 'Crimp (%)', defaultValue: 5),
    ],
    compute: (v, _) => [
      r('EPI', 'EPI', WeavingFormulas.epiFromReed(v['reed']!, v['epd']!)),
      r('রিড প্রস্থ (ইঞ্চি)', 'Reed Width (inch)',
          WeavingFormulas.reedWidth(v['width']!, v['crimp']!), '"'),
    ],
  ),
  CalcDef(
    id: 'wv-roll', category: 'weaving',
    titleBn: 'রোল লেংথ ও ওজন', titleEn: 'Roll Length & Weight',
    formulaBn: 'Length (m) = Weight (kg) × 1000 / (GSM × Width)  •  oz/yd² = GSM / 33.906',
    formulaEn: 'Length (m) = Weight (kg) × 1000 / (GSM × Width)  •  oz/yd² = GSM / 33.906',
    inputs: const [
      CalcInput(key: 'weight', labelBn: 'রোল ওজন (কেজি)', labelEn: 'Roll Weight (kg)', defaultValue: 100),
      CalcInput(key: 'gsm', labelBn: 'GSM', labelEn: 'GSM', defaultValue: 180),
      CalcInput(key: 'width', labelBn: 'প্রস্থ (মিটার)', labelEn: 'Width (m)', defaultValue: 1.5),
    ],
    compute: (v, _) => [
      r('রোল লেংথ (মিটার)', 'Roll Length (m)',
          WeavingFormulas.rollLengthM(v['weight']!, v['gsm']!, v['width']!), 'm'),
      r('রোল লেংথ (গজ)', 'Roll Length (yards)',
          UnitConverters.metersToYards(
              WeavingFormulas.rollLengthM(v['weight']!, v['gsm']!, v['width']!)), 'yd'),
      r('ওজন (oz/yd²)', 'Weight (oz/yd²)', WeavingFormulas.ozPerSqYard(v['gsm']!), 'oz/yd²'),
    ],
  ),

  // ── Knitting ─────────────────────────────────────────────────────────────
  CalcDef(
    id: 'kn-gsm', category: 'knitting',
    titleBn: 'জিএসএম ও লুপ ডেনসিটি', titleEn: 'GSM & Loop Density',
    formulaBn: 'GSM = (WPI × CPI × SL(mm) × Tex × 1550) / 10⁶  •  WPI/CPI প্রতি ইঞ্চিতে',
    formulaEn: 'GSM = (WPI × CPI × SL(mm) × Tex × 1550) / 10⁶  •  WPI/CPI per inch',
    inputs: const [
      CalcInput(key: 'wpi', labelBn: 'WPI (প্রতি ইঞ্চি)', labelEn: 'WPI (per inch)', defaultValue: 22),
      CalcInput(key: 'cpi', labelBn: 'CPI (প্রতি ইঞ্চি)', labelEn: 'CPI (per inch)', defaultValue: 28),
      CalcInput(key: 'sl', labelBn: 'স্টিচ লেংথ (cm)', labelEn: 'Stitch Length (cm)', defaultValue: 0.28),
      CalcInput(key: 'tex', labelBn: 'সুতার Tex', labelEn: 'Yarn Tex', defaultValue: 20),
    ],
    compute: (v, _) => [
      r('জিএসএম', 'GSM', KnittingFormulas.gsm(v['wpi']!, v['cpi']!, v['sl']!, v['tex']!), 'g/m²'),
      r('সুতা/বর্গমিটার (মিটার)', 'Yarn per m² (m)',
          KnittingFormulas.yarnPerSqM(v['wpi']!, v['cpi']!, v['sl']!), 'm', 0),
      r('লুপ ডেনসিটি (/cm²)', 'Loop Density (/cm²)', KnittingFormulas.loopDensity(v['wpi']!, v['cpi']!)),
      r('টাইটনেস ফ্যাক্টর', 'Tightness Factor', KnittingFormulas.tightnessFactor(v['tex']!, v['sl']!)),
    ],
  ),
  CalcDef(
    id: 'kn-production', category: 'knitting',
    titleBn: 'প্রডাকশন ও কনসাম্পশন', titleEn: 'Production & Consumption',
    formulaBn: 'Kg/shift = (RPM × 60 × Hrs × Feeders × Needles × SL × Tex × Eff%) / 10⁸  •  Needles = Dia × Gauge × π',
    formulaEn: 'Kg/shift = (RPM × 60 × Hrs × Feeders × Needles × SL × Tex × Eff%) / 10⁸  •  Needles = Dia × Gauge × π',
    inputs: const [
      CalcInput(key: 'rpm', labelBn: 'RPM', labelEn: 'RPM', defaultValue: 25),
      CalcInput(key: 'feeders', labelBn: 'ফিডার সংখ্যা', labelEn: 'Feeders', defaultValue: 72),
      CalcInput(key: 'dia', labelBn: 'মেশিন ডায়া (ইঞ্চি)', labelEn: 'Machine Diameter (inch)', defaultValue: 30),
      CalcInput(key: 'gauge', labelBn: 'গেজ', labelEn: 'Gauge', defaultValue: 24),
      CalcInput(key: 'sl', labelBn: 'স্টিচ লেংথ (cm)', labelEn: 'Stitch Length (cm)', defaultValue: 0.28),
      CalcInput(key: 'tex', labelBn: 'সুতার Tex', labelEn: 'Yarn Tex', defaultValue: 20),
      CalcInput(key: 'eff', labelBn: 'এফিশিয়েন্সি (%)', labelEn: 'Efficiency (%)', defaultValue: 85),
      CalcInput(key: 'hours', labelBn: 'ঘণ্টা/শিফট', labelEn: 'Hours/shift', defaultValue: 12),
      CalcInput(key: 'fabricKg', labelBn: 'কাপড়ের ওজন (কেজি)', labelEn: 'Fabric Weight (kg)', defaultValue: 100),
      CalcInput(key: 'waste', labelBn: 'ওয়েস্ট (%)', labelEn: 'Waste (%)', defaultValue: 5),
    ],
    compute: (v, _) => [
      r('প্রডাকশন (কেজি/শিফট)', 'Production (kg/shift)',
          KnittingFormulas.productionKgShift(v['rpm']!, v['feeders']!,
              (v['dia']! * v['gauge']! * 3.1416).round().toDouble(),
              v['sl']!, v['tex']!, v['hours']!, v['eff']!), 'kg'),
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
    formulaBn: 'Tex = (GSM × 64.52) / (WPI × CPI × SL)  •  Ne = 590.5 / Tex',
    formulaEn: 'Tex = (GSM × 64.52) / (WPI × CPI × SL)  •  Ne = 590.5 / Tex',
    inputs: const [
      CalcInput(key: 'gsm', labelBn: 'GSM', labelEn: 'GSM', defaultValue: 180),
      CalcInput(key: 'wpi', labelBn: 'WPI (প্রতি ইঞ্চি)', labelEn: 'WPI (per inch)', defaultValue: 22),
      CalcInput(key: 'cpi', labelBn: 'CPI (প্রতি ইঞ্চি)', labelEn: 'CPI (per inch)', defaultValue: 28),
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

  CalcDef(
    id: 'kn-machine', category: 'knitting',
    titleBn: 'নিটিং মেশিন প্রডাকশন', titleEn: 'Knitting Machine Production',
    formulaBn: 'Yards/hr = (RPM × Feeders × 60) / (CPI × 36)  •  lb/hr = (RPM × Feeders × Needles × SL × 60) / (36 × 840 × Ne)',
    formulaEn: 'Yards/hr = (RPM × Feeders × 60) / (CPI × 36)  •  lb/hr = (RPM × Feeders × Needles × SL × 60) / (36 × 840 × Ne)',
    inputs: const [
      CalcInput(key: 'rpm', labelBn: 'RPM', labelEn: 'RPM', defaultValue: 25),
      CalcInput(key: 'feeders', labelBn: 'ফিডার সংখ্যা', labelEn: 'Feeders', defaultValue: 72),
      CalcInput(key: 'cpi', labelBn: 'CPI (প্রতি ইঞ্চি)', labelEn: 'CPI (per inch)', defaultValue: 28),
      CalcInput(key: 'needles', labelBn: 'নিডল সংখ্যা', labelEn: 'Needles', defaultValue: 2262),
      CalcInput(key: 'sl', labelBn: 'স্টিচ লেংথ (ইঞ্চি)', labelEn: 'Stitch Length (inch)', defaultValue: 0.11),
      CalcInput(key: 'ne', labelBn: 'ইয়ার্ন কাউন্ট (Ne)', labelEn: 'Yarn Count (Ne)', defaultValue: 30),
      CalcInput(key: 'wpi', labelBn: 'WPI (প্রতি ইঞ্চি)', labelEn: 'WPI (per inch)', defaultValue: 22),
    ],
    compute: (v, _) => [
      r('প্রডাকশন (গজ/ঘণ্টা)', 'Production (yards/hour)',
          KnittingFormulas.yardsPerHour(v['rpm']!, v['feeders']!, v['cpi']!), 'yd/hr'),
      r('প্রডাকশন (পাউন্ড/ঘণ্টা)', 'Production (lb/hour)',
          KnittingFormulas.poundsPerHour(
              v['rpm']!, v['feeders']!, v['needles']!, v['sl']!, v['ne']!), 'lb/hr'),
      r('কাপড়ের প্রস্থ (ইঞ্চি)', 'Fabric Width (inch)',
          KnittingFormulas.fabricWidthInch(v['needles']!, v['wpi']!), '"'),
    ],
  ),
  CalcDef(
    id: 'kn-course', category: 'knitting',
    titleBn: 'স্টিচ লেংথ (কোর্স লেংথ থেকে)', titleEn: 'Stitch Length from Course Length',
    formulaBn: 'SL (mm) = Course Length (m) × 1000 / Needles',
    formulaEn: 'SL (mm) = Course Length (m) × 1000 / Needles',
    inputs: const [
      CalcInput(key: 'course', labelBn: 'কোর্স লেংথ (মিটার)', labelEn: 'Course Length (m)', defaultValue: 6.33),
      CalcInput(key: 'needles', labelBn: 'নিডল সংখ্যা', labelEn: 'Needles', defaultValue: 2262),
      CalcInput(key: 'sl', labelBn: 'স্টিচ লেংথ (mm)', labelEn: 'Stitch Length (mm)', defaultValue: 2.8),
    ],
    compute: (v, _) => [
      r('স্টিচ লেংথ (mm)', 'Stitch Length (mm)',
          KnittingFormulas.stitchLengthMmFromCourse(v['course']!, v['needles']!), 'mm', 3),
      r('কোর্স লেংথ (মিটার)', 'Course Length (m)',
          KnittingFormulas.courseLengthM(v['sl']!, v['needles']!), 'm'),
    ],
  ),

  // ── Dyeing ───────────────────────────────────────────────────────────────
  CalcDef(
    id: 'dy-liquor', category: 'dyeing',
    titleBn: 'লিকার রেশিও ও লবণ', titleEn: 'Liquor Ratio & Salt',
    formulaBn: 'LR = Water (L) / Fabric (kg)  •  Water = Fabric × LR  •  Salt (g) = Water (L) × 40–120 (শেড অনুযায়ী)',
    formulaEn: 'LR = Water (L) / Fabric (kg)  •  Water = Fabric × LR  •  Salt (g) = Water (L) × 40–120 (by shade)',
    inputs: const [
      CalcInput(key: 'water', labelBn: 'পানি (লিটার)', labelEn: 'Water (litres)', defaultValue: 1000),
      CalcInput(key: 'fabric', labelBn: 'কাপড় (কেজি)', labelEn: 'Fabric (kg)', defaultValue: 100),
      CalcInput(key: 'shade', labelBn: 'শেড (%)', labelEn: 'Shade (%)', defaultValue: 1.5),
    ],
    compute: (v, _) => [
      r('লিকার রেশিও', 'Liquor Ratio', DyeingFormulas.liquorRatio(v['water']!, v['fabric']!), ':1'),
      r('পানি লাগবে (লিটার)', 'Water Required (L)',
          DyeingFormulas.waterLiters(v['fabric']!, DyeingFormulas.liquorRatio(v['water']!, v['fabric']!)), 'L'),
      r('লবণ ডোজ (গ্রাম)', 'Salt Dosage (g)', DyeingFormulas.saltDosage(v['water']!, v['shade']!), 'g'),
    ],
  ),
  CalcDef(
    id: 'dy-chemical', category: 'dyeing',
    titleBn: 'কেমিক্যাল ডোজিং', titleEn: 'Chemical Dosing',
    formulaBn: 'Dosing (g/L) = Chemical (g) / Water (L)  •  Dose (g) = OWF% × Fabric (kg) × 10',
    formulaEn: 'Dosing (g/L) = Chemical (g) / Water (L)  •  Dose (g) = OWF% × Fabric (kg) × 10',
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
          DyeingFormulas.chemDosing(v['owf']!, v['fabric']!), 'g'),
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

  CalcDef(
    id: 'dy-bath', category: 'dyeing',
    titleBn: 'ডাই বাথ ভলিউম ও ডাইলিউশন', titleEn: 'Dye Bath Volume & Dilution',
    formulaBn: 'Volume (L) = π × (D/2)² × L × 1000  •  V2 = V1 × C1 / C2',
    formulaEn: 'Volume (L) = π × (D/2)² × L × 1000  •  V2 = V1 × C1 / C2',
    inputs: const [
      CalcInput(key: 'length', labelBn: 'বাথ দৈর্ঘ্য (মিটার)', labelEn: 'Bath Length (m)', defaultValue: 2),
      CalcInput(key: 'dia', labelBn: 'বাথ ডায়ামিটার (মিটার)', labelEn: 'Bath Diameter (m)', defaultValue: 1),
      CalcInput(key: 'v1', labelBn: 'V1 (লিটার)', labelEn: 'V1 (litres)', defaultValue: 10),
      CalcInput(key: 'c1', labelBn: 'C1 (g/L)', labelEn: 'C1 (g/L)', defaultValue: 5),
      CalcInput(key: 'c2', labelBn: 'C2 (g/L)', labelEn: 'C2 (g/L)', defaultValue: 1),
    ],
    compute: (v, _) => [
      r('বাথ ভলিউম (লিটার)', 'Bath Volume (L)',
          DyeingFormulas.winchVolume(v['length']!, v['dia']!), 'L'),
      r('ডাইলিউটেড ভলিউম V2 (লিটার)', 'Diluted Volume V2 (L)',
          DyeingFormulas.dilution(v['v1']!, v['c1']!, v['c2']!), 'L'),
    ],
  ),
  CalcDef(
    id: 'dy-shade', category: 'dyeing',
    titleBn: 'OWF% ও ফিক্সেশন', titleEn: 'OWF% & Fixation',
    formulaBn: 'OWF% = Dye (g) / (Fabric (kg) × 1000) × 100  •  Fixation% = (Dyed − Washed out) / Dyed × 100',
    formulaEn: 'OWF% = Dye (g) / (Fabric (kg) × 1000) × 100  •  Fixation% = (Dyed − Washed out) / Dyed × 100',
    inputs: const [
      CalcInput(key: 'dye', labelBn: 'ডাই ওজন (গ্রাম)', labelEn: 'Dye Weight (g)', defaultValue: 2000),
      CalcInput(key: 'fabric', labelBn: 'কাপড় (কেজি)', labelEn: 'Fabric (kg)', defaultValue: 100),
      CalcInput(key: 'dyed', labelBn: 'ডাইড (একক)', labelEn: 'Dyed (units)', defaultValue: 95),
      CalcInput(key: 'washed', labelBn: 'ধোয়ার পর বেরিয়েছে', labelEn: 'Washed Out', defaultValue: 5),
    ],
    compute: (v, _) => [
      r('OWF (%)', 'OWF (%)', DyeingFormulas.owfPercent(v['dye']!, v['fabric']!), '%'),
      r('ফিক্সেশন (%)', 'Fixation (%)',
          DyeingFormulas.fixationPct(v['dyed']!, v['washed']!), '%'),
    ],
  ),

  // ── Garments ─────────────────────────────────────────────────────────────
  CalcDef(
    id: 'gm-efficiency', category: 'garments',
    titleBn: 'লাইন ও অপারেটর এফিশিয়েন্সি', titleEn: 'Line & Operator Efficiency',
    formulaBn: 'Line Eff% = (Output × SMV) / (Workers × Minutes) × 100',
    formulaEn: 'Line Eff% = (Output × SMV) / (Workers × Minutes) × 100',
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
          GarmentsFormulas.lineEfficiency(v['smv']!, v['workers']!, v['minutes']!, v['actual']!), '%'),
      r('টার্গেট আউটপুট (পিস)', 'Target Output (pcs)',
          GarmentsFormulas.targetOutput(v['workers']!, v['minutes']!, v['target']!, v['smv']!), 'pcs', 0),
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

  CalcDef(
    id: 'gm-costing', category: 'garments',
    titleBn: 'কস্টিং ও CM', titleEn: 'Costing & CM',
    formulaBn: 'CM = SAM × Rate  •  Cost = (Fabric + Labour + Overhead) × (1 + Profit%)  •  Profit% = (Sale − Cost) / Sale × 100',
    formulaEn: 'CM = SAM × Rate  •  Cost = (Fabric + Labour + Overhead) × (1 + Profit%)  •  Profit% = (Sale − Cost) / Sale × 100',
    inputs: const [
      CalcInput(key: 'sam', labelBn: 'SAM (মিনিট)', labelEn: 'SAM (minutes)', defaultValue: 12),
      CalcInput(key: 'rate', labelBn: 'মিনিট রেট', labelEn: 'Cost per Minute', defaultValue: 0.5),
      CalcInput(key: 'fabric', labelBn: 'ফ্যাব্রিক কস্ট', labelEn: 'Fabric Cost', defaultValue: 100),
      CalcInput(key: 'labour', labelBn: 'লেবার কস্ট', labelEn: 'Labour Cost', defaultValue: 30),
      CalcInput(key: 'overhead', labelBn: 'ওভারহেড', labelEn: 'Overhead', defaultValue: 20),
      CalcInput(key: 'profit', labelBn: 'প্রফিট (%)', labelEn: 'Profit (%)', defaultValue: 10),
      CalcInput(key: 'sale', labelBn: 'বিক্রয় মূল্য', labelEn: 'Sale Price', defaultValue: 200),
      CalcInput(key: 'cost', labelBn: 'কস্ট প্রাইস', labelEn: 'Cost Price', defaultValue: 150),
      CalcInput(key: 'wage', labelBn: 'দৈনিক মজুরি', labelEn: 'Daily Wage', defaultValue: 500),
      CalcInput(key: 'target', labelBn: 'ডেইলি টার্গেট (পিস)', labelEn: 'Daily Target (pcs)', defaultValue: 100),
    ],
    compute: (v, _) => [
      r('CM কস্ট/পিস', 'CM Cost/pc', GarmentsFormulas.cmCalculation(v['sam']!, v['rate']!)),
      r('মোট কস্ট', 'Total Cost',
          GarmentsFormulas.cm(v['fabric']!, v['labour']!, v['overhead']!, v['profit']!)),
      r('নিট প্রফিট (%)', 'Net Profit (%)',
          GarmentsFormulas.netProfit(v['sale']!, v['cost']!), '%'),
      r('লেবার কস্ট/পিস', 'Labour Cost/pc',
          GarmentsFormulas.labourCostPerPiece(v['wage']!, v['target']!)),
    ],
  ),
  CalcDef(
    id: 'gm-line', category: 'garments',
    titleBn: 'লাইন ক্যাপাসিটি ও WIP', titleEn: 'Line Capacity & WIP',
    formulaBn: 'Capacity = (Eff% × Workers × Hrs × 60) / SMV  •  WIP = Input − Output  •  Attendance% = Present / Total × 100',
    formulaEn: 'Capacity = (Eff% × Workers × Hrs × 60) / SMV  •  WIP = Input − Output  •  Attendance% = Present / Total × 100',
    inputs: const [
      CalcInput(key: 'eff', labelBn: 'এফিশিয়েন্সি (%)', labelEn: 'Efficiency (%)', defaultValue: 70),
      CalcInput(key: 'workers', labelBn: 'শ্রমিক সংখ্যা', labelEn: 'Workers', defaultValue: 30),
      CalcInput(key: 'hours', labelBn: 'ঘণ্টা/দিন', labelEn: 'Hours/day', defaultValue: 8),
      CalcInput(key: 'smv', labelBn: 'SMV (মিনিট)', labelEn: 'SMV (minutes)', defaultValue: 12),
      CalcInput(key: 'input', labelBn: 'ইনপুট পিস', labelEn: 'Input Pieces', defaultValue: 1000),
      CalcInput(key: 'output', labelBn: 'আউটপুট পিস', labelEn: 'Output Pieces', defaultValue: 900),
      CalcInput(key: 'present', labelBn: 'উপস্থিত শ্রমিক', labelEn: 'Present Workers', defaultValue: 28),
      CalcInput(key: 'total', labelBn: 'মোট শ্রমিক', labelEn: 'Total Workers', defaultValue: 30),
    ],
    compute: (v, _) => [
      r('লাইন ক্যাপাসিটি (পিস/দিন)', 'Line Capacity (pcs/day)',
          GarmentsFormulas.lineCapacity(v['eff']!, v['workers']!, v['hours']!, v['smv']!), 'pcs', 0),
      r('WIP (পিস)', 'WIP (pcs)', GarmentsFormulas.wip(v['input']!, v['output']!), 'pcs', 0),
      r('উপস্থিতি (%)', 'Attendance (%)',
          GarmentsFormulas.attendancePct(v['present']!, v['total']!), '%'),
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
    formulaBn: '4-Point = (Penalty Points / Total Yards) × 100  •  /100 m² = Points × 100 / (Yards × 0.9144 × Width × 0.0254)  •  ≤20 = A, ≤40 = B, নাহলে C',
    formulaEn: '4-Point = (Penalty Points / Total Yards) × 100  •  /100 m² = Points × 100 / (Yards × 0.9144 × Width × 0.0254)  •  ≤20 = A, ≤40 = B, else C',
    inputs: const [
      CalcInput(key: 'points', labelBn: 'পেনাল্টি পয়েন্ট', labelEn: 'Penalty Points', defaultValue: 28),
      CalcInput(key: 'yards', labelBn: 'মোট গজ', labelEn: 'Total Yards', defaultValue: 200),
      CalcInput(key: 'before', labelBn: 'আগের দৈর্ঘ্য', labelEn: 'Length Before', defaultValue: 100),
      CalcInput(key: 'after', labelBn: 'পরের দৈর্ঘ্য', labelEn: 'Length After', defaultValue: 97),
      CalcInput(key: 'actualGsm', labelBn: 'প্রকৃত GSM', labelEn: 'Actual GSM', defaultValue: 185),
      CalcInput(key: 'nominalGsm', labelBn: 'নমিনাল GSM', labelEn: 'Nominal GSM', defaultValue: 180),
      CalcInput(key: 'width', labelBn: 'কাপড়ের প্রস্থ (ইঞ্চি)', labelEn: 'Fabric Width (inch)', defaultValue: 60),
    ],
    compute: (v, _) {
      final pts = TtqcFormulas.fabric4point(v['points']!, v['yards']!);
      return [
        r('4-Point স্কোর', '4-Point Score', pts),
        rt('গ্রেড', 'Grade', TtqcFormulas.gradeFromPoints(pts)),
        r('4-Point /100 m²', '4-Point /100 m²',
            TtqcFormulas.fabric4pointPer100m(v['points']!, v['yards']!, v['width']!)),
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
