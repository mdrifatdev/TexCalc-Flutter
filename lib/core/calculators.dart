// Calculator registry — mirrors TexCalc's ALL_CALCULATORS
// (src/utils/calculators.js) with the same ids, categories and
// Bangla/English names. Each entry carries its inputs, its formula
// text and a compute function that uses the ported formulas.

import 'costing.dart';
import 'formulas.dart';
import 'validation.dart';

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
  const CalcResult({required this.labelBn, required this.labelEn, required this.value, this.valueBn, this.unit = '', this.isText = false});
  final String labelBn;
  final String labelEn;
  final String value; // already formatted (English / language-neutral)
  /// Bangla rendering of a text value; null means [value] is used in
  /// both languages (numbers and language-neutral text).
  final String? valueBn;
  final String unit;
  final bool isText;
  String label(bool isBn) => isBn ? labelBn : labelEn;
  /// The value as shown on screen: the Bangla text in Bangla mode,
  /// otherwise [value].
  String displayValue(bool isBn) => isBn ? (valueBn ?? value) : value;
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
    this.formulaNotesBn = const [],
    this.formulaNotesEn = const [],
    this.formulaNoteBn = '',
    this.formulaNoteEn = '',
    this.hasMainResult = true,
  });
  final String id;
  final String category; // spinning | weaving | knitting | dyeing | garments | ttqc | converter | finishing | printing | spinning-prep | weaving-prep | ie
  final String titleBn;
  final String titleEn;
  final String formulaBn;
  final String formulaEn;
  final List<CalcInput> inputs;
  final List<CalcChoiceInput> choices;
  final ComputeFn compute;
  /// 'count' | 'aql' | 'unit' | 'smv-ops' for the special interactive
  /// pages, '' otherwise.
  final String special;
  /// Plain-language explanation of the formula, shown under the formula
  /// lines in the collapsible FormulaBox. [formulaNotesBn]/[formulaNotesEn]
  /// are per-line (same order as the ' • '-split formula lines; an empty
  /// entry means no note for that line); [formulaNoteBn]/[formulaNoteEn]
  /// is one general paragraph shown under all the lines. Either may be
  /// empty — the card still shows one formula per line.
  final List<String> formulaNotesBn;
  final List<String> formulaNotesEn;
  final String formulaNoteBn;
  final String formulaNoteEn;
  /// Does this calculator have ONE headline result? The sticky result
  /// strip (calculator page) shows the first result only for these.
  /// False for peer-result calculators (twist TPI/TF, RKM/CSP, A/B
  /// comparisons, multi-metric dashboards) where no single result is
  /// the headline — those show no strip, only the detailed result card.
  final bool hasMainResult;
  /// The strip also needs a page LONG enough for the result to scroll
  /// away: only calculators with 3+ inputs get it (round 5 — the Unit
  /// Converter and other 1–2-input pages show the result card right
  /// below the inputs, so the strip only duplicated the same number).
  /// Roll Length (3 inputs) keeps it; 2-input pages (Traveler Speed,
  /// Yarn Doubling, Sample GSM, Repeat) and 1-input pages lose it.
  bool get showStickyStrip => hasMainResult && inputs.length >= 3;
  String title(bool isBn) => isBn ? titleBn : titleEn;
  String formula(bool isBn) => isBn ? formulaBn : formulaEn;
  List<String> formulaNotes(bool isBn) =>
      isBn ? formulaNotesBn : formulaNotesEn;
  String formulaNote(bool isBn) => isBn ? formulaNoteBn : formulaNoteEn;
  List<String> formulaLines(bool isBn) => splitFormulaLines(formula(isBn));
}

/// Splits a registry formula string ('A  •  B  •  C') into one line per
/// formula so the FormulaBox never breaks a formula mid-line.
List<String> splitFormulaLines(String formula) => formula
    .split('•')
    .map((s) => s.trim())
    .where((s) => s.isNotEmpty)
    .toList();

/// The user's decimal-places setting (2 / 3 / 4, default 2) — set by the
/// calculator pages from [decimalsProvider] before computing, because
/// the registry's `r()` helper formats values without a BuildContext.
/// An explicit `d` argument to `r()` always wins over this setting
/// (integer counts and 3-decimal diameters keep their own precision).
int _resultDecimals = 2;
void setResultDecimals(int d) {
  _resultDecimals = d.clamp(2, 4);
}

int get resultDecimals => _resultDecimals;

/// Formats a number with the user's decimal setting, trimming trailing
/// zeros: 19.680 → 19.68, 19.683 stays 19.683, 146.475 → 146.48.
String formatDecimal(double v, [int? d]) {
  if (v.isNaN || v.isInfinite) return '—';
  final s = v.toStringAsFixed(d ?? _resultDecimals);
  return s.contains('.')
      ? s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '')
      : s;
}

String _f(double v, [int? d]) => formatDecimal(v, d);

/// The default `d` is null, so the user's decimal setting (2 / 3 / 4)
/// applies; an explicit `d` (integer counts pass 0) always wins.
CalcResult r(String bn, String en, double v, [String unit = '', int? d]) =>
    CalcResult(labelBn: bn, labelEn: en, value: _f(v, d), unit: unit);
CalcResult rt(String bn, String en, String v) =>
    CalcResult(labelBn: bn, labelEn: en, value: v, isText: true);

/// Text result with a separate Bangla value (bug 14): verdicts and
/// grades must not stay English in Bangla mode. Numeric results use
/// [r]; language-neutral text keeps [rt].
CalcResult rtb(String bn, String en, String valueBn, String valueEn) =>
    CalcResult(labelBn: bn, labelEn: en, value: valueEn, valueBn: valueBn, isText: true);

/// Bangla renderings of the English strings TtqcFormulas returns
/// (formulas.dart stays English — formulas_test.dart pins it).
String _gradeBn(String en) => switch (en) {
      'A (Pass)' => 'A (পাস)',
      'B (Accept)' => 'B (গ্রহণযোগ্য)',
      'C (Reject)' => 'C (বাতিল)',
      _ => en,
    };
String _fabricGradeBn(String en) => switch (en) {
      'Light' => 'হালকা',
      'Medium' => 'মাঝারি',
      'Heavy' => 'ভারী',
      _ => en,
    };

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
    formulaNotesBn: ['TPI: প্রতি ইঞ্চিতে পাকের সংখ্যা — যত বেশি পাক, সুতা তত শক্ত', 'TF (টুইস্ট ফ্যাক্টর): পাকের মাত্রা — সাধারণত ৪–৫'],
    formulaNotesEn: ['TPI: twists per inch — more twist means a harder yarn', 'TF (twist factor): the twist level — usually 4–5'],
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'tf', labelBn: 'টুইস্ট ফ্যাক্টর', labelEn: 'Twist Factor', defaultValue: 4.5),
      CalcInput(key: 'ne', labelBn: 'কাউন্ট', labelEn: 'Count', unit: 'Ne', defaultValue: 30),
      CalcInput(key: 'tpi', labelBn: 'TPI (TF বের করতে)', labelEn: 'TPI (to find TF)', unit: '/inch', defaultValue: 24),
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
    formulaNoteBn: 'RKM: সুতার শক্তি — এক কিলোমিটার সুতার ভাঙন-দৈর্ঘ্য; CSP: কাউন্ট × স্ট্রেনথ — লি-শক্তির মোট',
    formulaNoteEn: 'RKM: yarn strength as breaking length in km; CSP: count × strength — the lea strength total',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'strength', labelBn: 'স্ট্রেনথ', labelEn: 'Strength', unit: 'lbs', defaultValue: 120),
      CalcInput(key: 'count', labelBn: 'কাউন্ট', labelEn: 'Count', unit: 'Ne', defaultValue: 30),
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
    formulaNoteBn: 'এক শিফটে একটি স্পিন্ডল কত কেজি সুতা দেবে — গতি, টুইস্ট, কাউন্ট ও এফিশিয়েন্সি থেকে',
    formulaNoteEn: 'Kilograms one spindle produces in a shift — from speed, twist, count and efficiency',
    inputs: const [
      CalcInput(key: 'speed', labelBn: 'স্পিন্ডল গতি', labelEn: 'Spindle Speed', unit: 'RPM', defaultValue: 18000),
      CalcInput(key: 'tf', labelBn: 'টুইস্ট ফ্যাক্টর', labelEn: 'Twist Factor', defaultValue: 4.5),
      CalcInput(key: 'count', labelBn: 'কাউন্ট', labelEn: 'Count', unit: 'Ne', defaultValue: 30),
      CalcInput(key: 'eff', labelBn: 'এফিশিয়েন্সি', labelEn: 'Efficiency', unit: '%', defaultValue: 95),
      CalcInput(key: 'hours', labelBn: 'ঘণ্টা/শিফট', labelEn: 'Hours/shift', defaultValue: 8),
      CalcInput(key: 'hank', labelBn: 'হাংক (ওজন বের করতে)', labelEn: 'Hanks (to weigh)', defaultValue: 10),
    ],
    compute: (v, _) {
      final res = SpinningFormulas.ringFrameProduction(
          v['speed']!, v['tf']!, v['count']!, v['eff']!, v['hours']!);
      return [
        r('প্রডাকশন (কেজি/শিফট)', 'Production (kg/shift)', res.kgShift, 'kg'),
        r('প্রডাকশন (হাংক/শিফট)', 'Production (hanks/shift)', res.hanksShift),
        r('হাংকের ওজন', 'Weight of Hanks',
            SpinningFormulas.hankToKg(v['hank']!, v['count']!), 'kg'),
      ];
    },
  ),
  CalcDef(
    id: 'sp-quality', category: 'spinning',
    titleBn: 'ড্রাফট, ব্লেন্ড ও ওয়েস্ট', titleEn: 'Draft, Blend & Waste',
    formulaBn: 'Draft = Delivery / Feed  •  Waste% = (Input − Output) / Input × 100',
    formulaEn: 'Draft = Delivery / Feed  •  Waste% = (Input − Output) / Input × 100',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'feed', labelBn: 'ফিড কাউন্ট', labelEn: 'Feed Count', defaultValue: 1),
      CalcInput(key: 'delivery', labelBn: 'ডেলিভারি কাউন্ট', labelEn: 'Delivery Count', defaultValue: 8),
      CalcInput(key: 'fiberA', labelBn: 'ফাইবার A ওজন', labelEn: 'Fibre A weight', unit: 'kg', defaultValue: 60),
      CalcInput(key: 'total', labelBn: 'মোট ওজন', labelEn: 'Total weight', unit: 'kg', defaultValue: 100),
      CalcInput(key: 'input', labelBn: 'ইনপুট ওজন', labelEn: 'Input weight', unit: 'kg', defaultValue: 100),
      CalcInput(key: 'output', labelBn: 'আউটপুট ওজন', labelEn: 'Output weight', unit: 'kg', defaultValue: 92),
    ],
    compute: (v, _) => [
      r('ড্রাফট', 'Draft', SpinningFormulas.draft(v['feed']!, v['delivery']!)),
      r('ব্লেন্ড রেশিও', 'Blend Ratio', SpinningFormulas.blendRatioPct(v['fiberA']!, v['total']!), '%'),
      r('ইয়ার্ন রিয়ালাইজেশন', 'Yarn Realisation',
          SpinningFormulas.yarnRealisationPct(v['output']!, v['input']!), '%'),
      r('ওয়েস্ট', 'Waste', SpinningFormulas.wastePct(v['input']!, v['output']!), '%'),
    ],
  ),

  CalcDef(
    id: 'sp-roving', category: 'spinning',
    titleBn: 'রোভিং হাংক ও ববিন', titleEn: 'Roving Hank & Bobbin',
    formulaBn: 'Roving Hank = (Length × 453.6) / (840 × Weight)  •  Bobbin Wt (g) = Length / (840 × Ne) × 453.6',
    formulaEn: 'Roving Hank = (Length × 453.6) / (840 × Weight)  •  Bobbin Wt (g) = Length / (840 × Ne) × 453.6',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'weight', labelBn: 'রোভিং ওজন', labelEn: 'Roving Weight', unit: 'g', defaultValue: 500),
      CalcInput(key: 'length', labelBn: 'রোভিং দৈর্ঘ্য', labelEn: 'Roving Length', unit: 'yd', defaultValue: 1000),
      CalcInput(key: 'yarnLen', labelBn: 'সুতার দৈর্ঘ্য', labelEn: 'Yarn Length', unit: 'yd', defaultValue: 1000),
      CalcInput(key: 'count', labelBn: 'কাউন্ট', labelEn: 'Count', unit: 'Ne', defaultValue: 30),
    ],
    compute: (v, _) => [
      r('রোভিং হাংক', 'Roving Hank', SpinningFormulas.rovingHank(v['weight']!, v['length']!)),
      r('ববিন ওজন', 'Bobbin Weight',
          SpinningFormulas.bobbinWeightG(v['yarnLen']!, v['count']!), 'g'),
    ],
  ),
  CalcDef(
    id: 'sp-yarn-dia', category: 'spinning',
    titleBn: 'সুতার ডায়ামিটার', titleEn: 'Yarn Diameter',
    formulaBn: 'Dia (mm) = 0.907 / √Ne  •  Ne = (0.907 / Dia)²',
    formulaEn: 'Dia (mm) = 0.907 / √Ne  •  Ne = (0.907 / Dia)²',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'ne', labelBn: 'কাউন্ট', labelEn: 'Count', unit: 'Ne', defaultValue: 30),
      CalcInput(key: 'dia', labelBn: 'ডায়ামিটার', labelEn: 'Diameter', unit: 'mm', defaultValue: 0.166),
    ],
    compute: (v, _) => [
      r('সুতার ডায়ামিটার', 'Yarn Diameter',
          SpinningFormulas.yarnDiameterMm(v['ne']!), 'mm', 3),
      r('কাউন্ট (Ne)', 'Count (Ne)', SpinningFormulas.neFromDiameterMm(v['dia']!)),
    ],
  ),
  CalcDef(
    id: 'sp-traveler', category: 'spinning',
    titleBn: 'ট্র্যাভেলার স্পিড', titleEn: 'Traveler Speed',
    formulaBn: 'Speed (m/s) = π × Ring Dia (mm) × RPM / 60,000  •  m/min = π × Dia × RPM / 1000',
    formulaEn: 'Speed (m/s) = π × Ring Dia (mm) × RPM / 60,000  •  m/min = π × Dia × RPM / 1000',
    inputs: const [
      CalcInput(key: 'rpm', labelBn: 'স্পিন্ডল গতি', labelEn: 'Spindle Speed', unit: 'RPM', defaultValue: 18000),
      CalcInput(key: 'ringDia', labelBn: 'রিং ডায়ামিটার', labelEn: 'Ring Diameter', unit: 'mm', defaultValue: 42),
    ],
    compute: (v, _) {
      final ms = SpinningFormulas.travelerSpeedMs(v['rpm']!, v['ringDia']!);
      // Bug 10 fix: ONE limit (45 m/s, SpinningFormulas
      // .travelerSpeedLimitMs) for the verdict AND Max RPM — the old
      // page judged "Safe" at 45 but capped RPM at 40.
      const limit = SpinningFormulas.travelerSpeedLimitMs;
      final limitStr = limit.toStringAsFixed(0);
      return [
        r('ট্র্যাভেলার স্পিড', 'Traveler Speed',
            SpinningFormulas.travelerSpeedMMin(v['rpm']!, v['ringDia']!), 'm/min', 0),
        r('ট্র্যাভেলার স্পিড', 'Traveler Speed', ms, 'm/s'),
        r('সর্বোচ্চ RPM ($limitStr m/s সীমায়)', 'Max RPM (at $limitStr m/s limit)',
            SpinningFormulas.maxSpindleRpm(v['ringDia']!, limit), 'rpm', 0),
        rtb('সতর্কতা', 'Verdict',
            ms <= limit ? 'নিরাপদ (≤ $limitStr m/s)' : 'সীমার বেশি — RPM বা রিং সাইজ কমান',
            ms <= limit ? 'Safe (≤ $limitStr m/s)' : 'Over limit — reduce RPM or ring size'),
      ];
    },
  ),
  CalcDef(
    id: 'sp-yarn-cost', category: 'spinning',
    titleBn: 'সুতার কস্টিং', titleEn: 'Yarn Costing',
    formulaBn: 'Yarn Cost/kg = Cotton Price / (1 − Waste%) + Conversion + Overhead',
    formulaEn: 'Yarn Cost/kg = Cotton Price / (1 − Waste%) + Conversion + Overhead',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'cotton', labelBn: 'কটন দাম', labelEn: 'Cotton Price', unit: 'per kg', defaultValue: 200),
      CalcInput(key: 'waste', labelBn: 'ওয়েস্ট', labelEn: 'Waste', unit: '%', defaultValue: 8),
      CalcInput(key: 'conversion', labelBn: 'কনভার্সন কস্ট', labelEn: 'Conversion Cost', unit: 'per kg', defaultValue: 40),
      CalcInput(key: 'overhead', labelBn: 'ওভারহেড', labelEn: 'Overhead', unit: 'per kg', defaultValue: 10),
    ],
    compute: (v, _) => [
      r('সুতায় কটন কস্ট (প্রতি কেজি)', 'Cotton Cost in Yarn (per kg)',
          SpinningFormulas.cottonCostInYarn(v['cotton']!, v['waste']!)),
      r('সুতার কস্ট (প্রতি কেজি)', 'Yarn Cost (per kg)',
          SpinningFormulas.yarnCostPerKg(v['cotton']!, v['waste']!, v['conversion']!, v['overhead']!)),
    ],
  ),
  CalcDef(
    id: 'sp-sample-count', category: 'spinning',
    titleBn: 'স্যাম্পল কাউন্ট', titleEn: 'Yarn Sample Count',
    formulaBn: 'Tex = ওজন (g) × 1000 / দৈর্ঘ্য (m)  •  Ne = 590.5 / Tex  •  Denier = 9 × Tex  •  Nm = 1000 / Tex',
    formulaEn: 'Tex = Weight (g) × 1000 / Length (m)  •  Ne = 590.5 / Tex  •  Denier = 9 × Tex  •  Nm = 1000 / Tex',
    formulaNotesBn: ['Tex: ১০০০ মিটার সুতার ওজন (গ্রামে)', 'Ne (ইংরেজি কাউন্ট): ১ পাউন্ডে ৮৪০ গজের হাংক কয়টি', 'Denier: ৯০০০ মিটার সুতার ওজন (গ্রামে)', 'Nm: ১ গ্রাম সুতায় কত মিটার'],
    formulaNotesEn: ['Tex: weight in grams of 1000 m of yarn', 'Ne (English count): 840-yard hanks per pound', 'Denier: weight in grams of 9000 m of yarn', 'Nm: metres of yarn per gram'],
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'length', labelBn: 'স্যাম্পল দৈর্ঘ্য', labelEn: 'Sample Length', unit: 'm', defaultValue: 100),
      CalcInput(key: 'weight', labelBn: 'স্যাম্পল ওজন', labelEn: 'Sample Weight', unit: 'g', defaultValue: 2),
    ],
    compute: (v, _) {
      final c = SpinningFormulas.sampleCount(v['length']!, v['weight']!);
      return [
        r('কাউন্ট (Ne)', 'Count (Ne)', c['Ne']!),
        r('কাউন্ট (Tex)', 'Count (Tex)', c['Tex']!),
        r('কাউন্ট (Denier)', 'Count (Denier)', c['Denier']!, 'D', 0),
        r('কাউন্ট (Nm)', 'Count (Nm)', c['Nm']!),
      ];
    },
  ),
  CalcDef(
    id: 'sp-doubling', category: 'spinning',
    titleBn: 'ডাবলিং কাউন্ট', titleEn: 'Yarn Doubling',
    formulaBn: 'Ne: 1/R = 1/R1 + 1/R2  •  Tex/Denier: R = R1 + R2  •  শেয়ার = Tex অনুযায়ী',
    formulaEn: 'Ne: 1/R = 1/R1 + 1/R2  •  Tex/Denier: R = R1 + R2  •  Share by Tex',
    formulaNotesBn: ['পরোক্ষ পদ্ধতিতে (Ne, Nm) ডাবলিংয়ে কাউন্ট এভাবে মেলে', 'সরাসরি পদ্ধতিতে (Tex, Denier) কাউন্ট যোগ হয়', 'প্রতিটি সুতার ভর-অংশ তার Tex অনুযায়ী'],
    formulaNotesEn: ['Indirect systems (Ne, Nm) combine this way when doubled', 'Direct systems (Tex, Denier) simply add up', 'Each component\'s mass share follows its Tex'],
    inputs: const [
      CalcInput(key: 'ne1', labelBn: 'প্রথম সুতার কাউন্ট', labelEn: 'First Yarn Count', unit: 'Ne', defaultValue: 30),
      CalcInput(key: 'ne2', labelBn: 'দ্বিতীয় সুতার কাউন্ট', labelEn: 'Second Yarn Count', unit: 'Ne', defaultValue: 30),
    ],
    compute: (v, _) {
      final res = SpinningFormulas.doublingResultantNe(v['ne1']!, v['ne2']!);
      final share1 = SpinningFormulas.doublingSharePct(v['ne1']!, v['ne2']!);
      return [
        r('রেজালট্যান্ট কাউন্ট (Ne)', 'Resultant Count (Ne)', res),
        r('রেজালট্যান্ট কাউন্ট (Tex)', 'Resultant Count (Tex)', SpinningFormulas.neToTex(res)),
        r('প্রথম সুতার শেয়ার', 'First Yarn Share', share1, '%'),
        r('দ্বিতীয় সুতার শেয়ার', 'Second Yarn Share', 100 - share1, '%'),
      ];
    },
  ),

  // ── Weaving ──────────────────────────────────────────────────────────────
  CalcDef(
    id: 'wv-gsm', category: 'weaving',
    titleBn: 'জিএসএম ও কভার ফ্যাক্টর', titleEn: 'GSM & Cover Factor',
    formulaBn: 'GSM = (EPI/WarpNe + PPI/WeftNe) × 23.25 × Crimp',
    formulaEn: 'GSM = (EPI/WarpNe + PPI/WeftNe) × 23.25 × Crimp',
    formulaNoteBn: 'GSM: প্রতি বর্গমিটার কাপড়ের ওজন (গ্রাম) — ক্রিম্প ফ্যাক্টর সুতার ঢেউয়ের জন্য',
    formulaNoteEn: 'GSM: fabric weight in grams per square metre — the crimp factor accounts for yarn waviness',
    inputs: const [
      CalcInput(key: 'epi', labelBn: 'EPI', labelEn: 'EPI', unit: '/inch', defaultValue: 100),
      CalcInput(key: 'warpNe', labelBn: 'ওয়ার্প কাউন্ট', labelEn: 'Warp Count', unit: 'Ne', defaultValue: 30),
      CalcInput(key: 'ppi', labelBn: 'PPI', labelEn: 'PPI', unit: '/inch', defaultValue: 80),
      CalcInput(key: 'weftNe', labelBn: 'ওয়েফট কাউন্ট', labelEn: 'Weft Count', unit: 'Ne', defaultValue: 30),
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
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'ends', labelBn: 'মোট এন্ড সংখ্যা', labelEn: 'Total Ends', defaultValue: 5000),
      CalcInput(key: 'epi', labelBn: 'EPI', labelEn: 'EPI', unit: '/inch', defaultValue: 100),
      CalcInput(key: 'width', labelBn: 'প্রস্থ', labelEn: 'Width', unit: 'in', defaultValue: 60),
      CalcInput(key: 'length', labelBn: 'দৈর্ঘ্য', labelEn: 'Length', unit: 'yd', defaultValue: 100),
      CalcInput(key: 'warpNe', labelBn: 'ওয়ার্প কাউন্ট', labelEn: 'Warp Count', unit: 'Ne', defaultValue: 30),
      CalcInput(key: 'ppi', labelBn: 'PPI', labelEn: 'PPI', unit: '/inch', defaultValue: 80),
      CalcInput(key: 'weftNe', labelBn: 'ওয়েফট কাউন্ট', labelEn: 'Weft Count', unit: 'Ne', defaultValue: 30),
      CalcInput(key: 'yarnLen', labelBn: 'সুতার দৈর্ঘ্য', labelEn: 'Yarn Length', unit: 'cm', defaultValue: 105),
      CalcInput(key: 'fabricLen', labelBn: 'কাপড়ের দৈর্ঘ্য', labelEn: 'Fabric Length', unit: 'cm', defaultValue: 100),
    ],
    compute: (v, _) => [
      r('কাপড়ের প্রস্থ (ইঞ্চি)', 'Cloth Width (inch)', WeavingFormulas.clothWidthInch(v['ends']!, v['epi']!), '"'),
      r('ওয়ার্প ওজন', 'Warp Weight',
          WeavingFormulas.warpWeightKg(v['epi']!, v['width']!, v['length']!, v['warpNe']!), 'kg'),
      r('ওয়েফট ওজন', 'Weft Weight',
          WeavingFormulas.weftWeightKg(v['ppi']!, v['width']!, v['length']!, v['weftNe']!), 'kg'),
      r('ক্রিম্প', 'Crimp', WeavingFormulas.crimpPct(v['yarnLen']!, v['fabricLen']!), '%'),
    ],
  ),
  CalcDef(
    id: 'wv-efficiency', category: 'weaving',
    titleBn: 'এফিশিয়েন্সি ও প্রডাকশন', titleEn: 'Efficiency & Production',
    // v1.0.30 (screenshot feedback, item 6): the old card omitted ÷100
    // and never showed the Picks/min derivation — plugging Eff% = 90
    // literally into "(PPM × 60 × Hrs × Eff%) / PPI × 0.0254" gives
    // 8,229.6 instead of 82.3. The MATH was already right (see
    // WeavingFormulas.productionMeterDay / picksPerMinute); only the
    // card text was wrong. Both derivations are now shown, with ÷100.
    formulaBn: 'Loom Eff% = Actual / Target × 100  •  Picks/min = Loom RPM × Eff% ÷ 100 (≤ Loom RPM)  •  Production (m/day) = (PPM × 60 × Hrs × Eff% ÷ 100) / PPI × 0.0254',
    formulaEn: 'Loom Eff% = Actual / Target × 100  •  Picks/min = Loom RPM × Eff% ÷ 100 (≤ Loom RPM)  •  Production (m/day) = (PPM × 60 × Hrs × Eff% ÷ 100) / PPI × 0.0254',
    formulaNoteBn: 'Eff% ÷ 100 দিয়ে ভগ্নাংশে নিন — Eff% = 90 সরাসরি বসালে Production ১০০ গুণ বেশি আসে (৮,২২৯.৬)।',
    formulaNoteEn: 'Divide Eff% by 100 first — plugging Eff% = 90 directly gives a production 100× too big (8,229.6).',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'actual', labelBn: 'প্রকৃত প্রডাকশন', labelEn: 'Actual Production', unit: 'm/day', defaultValue: 90),
      CalcInput(key: 'target', labelBn: 'লক্ষ্য প্রডাকশন', labelEn: 'Target Production', unit: 'm/day', defaultValue: 100),
      CalcInput(key: 'ppm', labelBn: 'PPM', labelEn: 'PPM', unit: 'picks/min', defaultValue: 200),
      CalcInput(key: 'hours', labelBn: 'ঘণ্টা/দিন', labelEn: 'Hours/day', unit: 'h', defaultValue: 24),
      CalcInput(key: 'ppi', labelBn: 'PPI', labelEn: 'PPI', unit: '/inch', defaultValue: 80),
      CalcInput(key: 'rpm', labelBn: 'লুম RPM', labelEn: 'Loom RPM', defaultValue: 220),
    ],
    compute: (v, _) {
      final eff = WeavingFormulas.loomEfficiency(v['actual']!, v['target']!);
      final results = [
        r('লুম এফিশিয়েন্সি', 'Loom Efficiency', eff, '%'),
        r('প্রডাকশন (মিটার/দিন)', 'Production (m/day)',
            WeavingFormulas.productionMeterDay(v['ppm']!, v['hours']!, eff, v['ppi']!), 'm'),
        r('পিকস/মিনিট', 'Picks/min',
            WeavingFormulas.picksPerMinute(v['rpm']!, eff)),
      ];
      // Bug 11 fix: efficiency over 100% (actual beat target) must not
      // pass silently — picks/min is capped at the loom RPM (see
      // picksPerMinute), so say so on the page. Production is left
      // as computed: it is the PPM x efficiency derivation, not a
      // second picks/min claim.
      if (eff > 100) {
        results.add(rtb('সতর্কতা', 'Warning',
            'এফিশিয়েন্সি ১০০%-এর বেশি — পিকস/মিনিট লুম RPM-এ সীমাবদ্ধ',
            'Efficiency over 100% — picks/min capped at loom RPM'));
      }
      return results;
    },
  ),

  CalcDef(
    id: 'wv-reed', category: 'weaving',
    titleBn: 'রিড ও EPI', titleEn: 'Reed & EPI',
    formulaBn: 'EPI = Reed × Ends/Dent  •  Reed Width = Cloth Width × (1 + Crimp%)',
    formulaEn: 'EPI = Reed × Ends/Dent  •  Reed Width = Cloth Width × (1 + Crimp%)',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'reed', labelBn: 'রিড কাউন্ট', labelEn: 'Reed Count', defaultValue: 50),
      CalcInput(key: 'epd', labelBn: 'প্রতি ডেন্টে সুতা', labelEn: 'Ends per Dent', defaultValue: 2),
      CalcInput(key: 'width', labelBn: 'কাপড়ের প্রস্থ', labelEn: 'Cloth Width', unit: 'in', defaultValue: 60),
      CalcInput(key: 'crimp', labelBn: 'ক্রিম্প', labelEn: 'Crimp', unit: '%', defaultValue: 5),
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
    formulaNoteBn: 'রোলের ওজন ও GSM জানলে তার দৈর্ঘ্য বের হয়; oz/yd² হলো GSM-এর ইম্পেরিয়াল রূপ',
    formulaNoteEn: 'Roll weight and GSM give its length; oz/yd² is the imperial form of GSM',
    inputs: const [
      CalcInput(key: 'weight', labelBn: 'রোল ওজন', labelEn: 'Roll Weight', unit: 'kg', defaultValue: 100),
      CalcInput(key: 'gsm', labelBn: 'GSM', labelEn: 'GSM', unit: 'g/m²', defaultValue: 180),
      CalcInput(key: 'width', labelBn: 'প্রস্থ', labelEn: 'Width', unit: 'm', defaultValue: 1.5),
    ],
    compute: (v, _) => [
      r('রোল লেংথ', 'Roll Length',
          WeavingFormulas.rollLengthM(v['weight']!, v['gsm']!, v['width']!), 'm'),
      r('রোল লেংথ (গজ)', 'Roll Length (yards)',
          UnitConverters.metersToYards(
              WeavingFormulas.rollLengthM(v['weight']!, v['gsm']!, v['width']!)), 'yd'),
      r('ওজন', 'Weight', WeavingFormulas.ozPerSqYard(v['gsm']!), 'oz/yd²'),
    ],
  ),
  CalcDef(
    id: 'wv-jacquard-size', category: 'weaving',
    titleBn: 'জ্যাকার্ড ডিজাইন সাইজ', titleEn: 'Jacquard Design Size',
    formulaBn: 'মোট এন্ড = Ends/cm × প্রস্থ  •  রিপিট প্রস্থ = Ends/Repeat ÷ Ends/cm  •  ব্যবহার% = মোট এন্ড / হুক × 100',
    formulaEn: 'Total Ends = Ends/cm × Width  •  Repeat Width = Ends/Repeat ÷ Ends/cm  •  Utilisation% = Total Ends / Hooks × 100',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'hooks', labelBn: 'হুক সংখ্যা', labelEn: 'Hooks Available', defaultValue: 6144),
      CalcInput(key: 'epc', labelBn: 'Ends/cm', labelEn: 'Ends per cm', defaultValue: 40),
      CalcInput(key: 'width', labelBn: 'কাপড়ের প্রস্থ', labelEn: 'Fabric Width', unit: 'cm', defaultValue: 150),
      CalcInput(key: 'repeats', labelBn: 'প্রস্থে রিপিট সংখ্যা', labelEn: 'Repeats Across Width', defaultValue: 4),
      CalcInput(key: 'memory', labelBn: 'প্যাটার্ন মেমরি', labelEn: 'Pattern Memory', unit: 'picks', defaultValue: 20000),
      CalcInput(key: 'ppc', labelBn: 'Picks/cm', labelEn: 'Picks per cm', defaultValue: 30),
    ],
    compute: (v, _) {
      final ends = WeavingFormulas.jacquardTotalEnds(v['epc']!, v['width']!);
      final perRepeat = WeavingFormulas.jacquardEndsPerRepeat(ends, v['repeats']!);
      return [
        r('মোট এন্ড', 'Total Ends', ends, '', 0),
        r('প্রতি রিপিটে এন্ড', 'Ends per Repeat', perRepeat, '', 0),
        r('রিপিট প্রস্থ', 'Repeat Width',
            WeavingFormulas.jacquardRepeatWidthCm(perRepeat, v['epc']!), 'cm'),
        r('হুক ব্যবহার', 'Hook Utilisation',
            WeavingFormulas.jacquardHookUtilisationPct(ends, v['hooks']!), '%'),
        r('অতিরিক্ত হুক', 'Spare Hooks',
            WeavingFormulas.jacquardSpareHooks(v['hooks']!, ends), '', 0),
        r('সর্বোচ্চ রিপিট উচ্চতা', 'Max Repeat Height',
            WeavingFormulas.jacquardMaxRepeatHeightCm(v['memory']!, v['ppc']!), 'cm'),
      ];
    },
  ),
  CalcDef(
    id: 'wv-jacquard-harness', category: 'weaving',
    titleBn: 'জ্যাকার্ড হারনেস ফ্যাক্টর', titleEn: 'Jacquard Harness Factors',
    formulaBn: 'লুমে রিপিট প্রস্থ = হুক / হারনেস সেট  •  ফিনিশড প্রস্থ = লুম প্রস্থ × (1 − সংকোচন%)  •  রিপিট = প্রস্থ / রিপিট প্রস্থ',
    formulaEn: 'Repeat Width in Loom = Hooks in Tie / Harness Sett  •  Finished Width = Loom Width × (1 − Contraction%)  •  Repeats = Width / Repeat Width',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'hooks', labelBn: 'টাই-তে হুক সংখ্যা', labelEn: 'Hooks in Tie', defaultValue: 400),
      CalcInput(key: 'sett', labelBn: 'হারনেস সেট', labelEn: 'Harness Sett', unit: 'cords/cm', defaultValue: 40),
      CalcInput(key: 'contraction', labelBn: 'সংকোচন', labelEn: 'Contraction', unit: '%', defaultValue: 10),
      CalcInput(key: 'width', labelBn: 'কাপড়ের প্রস্থ', labelEn: 'Fabric Width', unit: 'cm', defaultValue: 150),
      CalcInput(key: 'epc', labelBn: 'Ends/cm', labelEn: 'Ends per cm', defaultValue: 40),
    ],
    compute: (v, _) {
      final loom = WeavingFormulas.harnessRepeatWidthLoomCm(v['hooks']!, v['sett']!);
      final ends = WeavingFormulas.jacquardTotalEnds(v['epc']!, v['width']!);
      return [
        r('লুমে রিপিট প্রস্থ', 'Repeat Width in Loom', loom, 'cm'),
        r('ফিনিশড রিপিট প্রস্থ', 'Finished Repeat Width',
            WeavingFormulas.harnessFinishedRepeatWidthCm(loom, v['contraction']!), 'cm'),
        r('প্রস্থে রিপিট (হারনেস কর্ড/নেক কর্ড)', 'Repeats Across (harness cords per neck cord)',
            WeavingFormulas.harnessRepeatsAcross(v['width']!, loom), '', 0),
        r('মোট এন্ড', 'Total Ends', ends, '', 0),
        r('মোট হারনেস কর্ড', 'Total Harness Cords', ends, '', 0),
      ];
    },
  ),
  CalcDef(
    id: 'wv-fabric-compare', category: 'weaving',
    titleBn: 'ফ্যাব্রিক স্পেসিফিকেশন তুলনা', titleEn: 'Fabric Specification Comparison',
    formulaBn: 'Cover Factor = EPI/√WarpNe + PPI/√WeftNe  •  পার্থক্য% = (B − A) / A × 100',
    formulaEn: 'Cover Factor = EPI/√WarpNe + PPI/√WeftNe  •  Difference% = (B − A) / A × 100',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'gsmA', labelBn: 'A — GSM', labelEn: 'A — GSM', unit: 'g/m²', defaultValue: 180),
      CalcInput(key: 'epiA', labelBn: 'A — EPI', labelEn: 'A — EPI', unit: '/inch', defaultValue: 100),
      CalcInput(key: 'ppiA', labelBn: 'A — PPI', labelEn: 'A — PPI', unit: '/inch', defaultValue: 80),
      CalcInput(key: 'warpA', labelBn: 'A — ওয়ার্প কাউন্ট', labelEn: 'A — Warp Count', unit: 'Ne', defaultValue: 30),
      CalcInput(key: 'weftA', labelBn: 'A — ওয়েফট কাউন্ট', labelEn: 'A — Weft Count', unit: 'Ne', defaultValue: 30),
      CalcInput(key: 'gsmB', labelBn: 'B — GSM', labelEn: 'B — GSM', unit: 'g/m²', defaultValue: 200),
      CalcInput(key: 'epiB', labelBn: 'B — EPI', labelEn: 'B — EPI', unit: '/inch', defaultValue: 120),
      CalcInput(key: 'ppiB', labelBn: 'B — PPI', labelEn: 'B — PPI', unit: '/inch', defaultValue: 90),
      CalcInput(key: 'warpB', labelBn: 'B — ওয়ার্প কাউন্ট', labelEn: 'B — Warp Count', unit: 'Ne', defaultValue: 40),
      CalcInput(key: 'weftB', labelBn: 'B — ওয়েফট কাউন্ট', labelEn: 'B — Weft Count', unit: 'Ne', defaultValue: 40),
    ],
    compute: (v, _) {
      final cfA = WeavingFormulas.coverFactor(v['epiA']!, v['warpA']!, v['ppiA']!, v['weftA']!);
      final cfB = WeavingFormulas.coverFactor(v['epiB']!, v['warpB']!, v['ppiB']!, v['weftB']!);
      final gsmDiff = (v['gsmB']! - v['gsmA']!) / v['gsmA']! * 100;
      final cfDiff = (cfB - cfA) / cfA * 100;
      return [
        r('A — কভার ফ্যাক্টর', 'A — Cover Factor', cfA),
        r('B — কভার ফ্যাক্টর', 'B — Cover Factor', cfB),
        r('GSM পার্থক্য', 'GSM Difference', gsmDiff, '%'),
        r('কভার ফ্যাক্টর পার্থক্য', 'Cover Factor Difference', cfDiff, '%'),
        rtb('ভারী কাপড়', 'Heavier Fabric',
            v['gsmB']! >= v['gsmA']! ? 'B (ভারী)' : 'A (ভারী)',
            v['gsmB']! >= v['gsmA']! ? 'B (heavier)' : 'A (heavier)'),
        rtb('ঘন কাপড়', 'Denser Fabric', cfB >= cfA ? 'B (ঘন)' : 'A (ঘন)',
            cfB >= cfA ? 'B (denser)' : 'A (denser)'),
      ];
    },
  ),

  // ── Knitting ─────────────────────────────────────────────────────────────
  CalcDef(
    id: 'kn-gsm', category: 'knitting',
    titleBn: 'জিএসএম ও লুপ ডেনসিটি', titleEn: 'GSM & Loop Density',
    formulaBn: 'GSM = (WPI × CPI × SL(mm) × Tex × 1550) / 10⁶  •  WPI/CPI প্রতি ইঞ্চিতে',
    formulaEn: 'GSM = (WPI × CPI × SL(mm) × Tex × 1550) / 10⁶  •  WPI/CPI per inch',
    formulaNoteBn: 'GSM: লুপের ঘনত্ব, স্টিচ লেংথ ও সুতার Tex থেকে কাপড়ের ওজন',
    formulaNoteEn: 'GSM: fabric weight from loop density, stitch length and yarn Tex',
    inputs: const [
      CalcInput(key: 'wpi', labelBn: 'WPI', labelEn: 'WPI', unit: '/inch', defaultValue: 22),
      CalcInput(key: 'cpi', labelBn: 'CPI', labelEn: 'CPI', unit: '/inch', defaultValue: 28),
      CalcInput(key: 'sl', labelBn: 'স্টিচ লেংথ', labelEn: 'Stitch Length', unit: 'cm', defaultValue: 0.28),
      CalcInput(key: 'tex', labelBn: 'সুতার Tex', labelEn: 'Yarn Tex', defaultValue: 20),
    ],
    compute: (v, _) => [
      r('জিএসএম', 'GSM', KnittingFormulas.gsm(v['wpi']!, v['cpi']!, v['sl']!, v['tex']!), 'g/m²'),
      r('সুতা/বর্গমিটার', 'Yarn per m²',
          KnittingFormulas.yarnPerSqM(v['wpi']!, v['cpi']!, v['sl']!), 'm', 0),
      r('লুপ ডেনসিটি', 'Loop Density', KnittingFormulas.loopDensity(v['wpi']!, v['cpi']!), '/cm²'),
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
      CalcInput(key: 'dia', labelBn: 'মেশিন ডায়া', labelEn: 'Machine Diameter', unit: 'in', defaultValue: 30),
      CalcInput(key: 'gauge', labelBn: 'গেজ', labelEn: 'Gauge', defaultValue: 24),
      CalcInput(key: 'sl', labelBn: 'স্টিচ লেংথ', labelEn: 'Stitch Length', unit: 'cm', defaultValue: 0.28),
      CalcInput(key: 'tex', labelBn: 'সুতার Tex', labelEn: 'Yarn Tex', defaultValue: 20),
      CalcInput(key: 'eff', labelBn: 'এফিশিয়েন্সি', labelEn: 'Efficiency', unit: '%', defaultValue: 85),
      CalcInput(key: 'hours', labelBn: 'ঘণ্টা/শিফট', labelEn: 'Hours/shift', defaultValue: 12),
      CalcInput(key: 'fabricKg', labelBn: 'কাপড়ের ওজন', labelEn: 'Fabric Weight', unit: 'kg', defaultValue: 100),
      CalcInput(key: 'waste', labelBn: 'ওয়েস্ট', labelEn: 'Waste', unit: '%', defaultValue: 5),
    ],
    compute: (v, _) => [
      r('প্রডাকশন (কেজি/শিফট)', 'Production (kg/shift)',
          KnittingFormulas.productionKgShift(v['rpm']!, v['feeders']!,
              (v['dia']! * v['gauge']! * 3.1416).round().toDouble(),
              v['sl']!, v['tex']!, v['hours']!, v['eff']!), 'kg'),
      r('ইয়ার্ন কনসাম্পশন', 'Yarn Consumption',
          KnittingFormulas.yarnConsumptionKg(v['fabricKg']!, v['waste']!), 'kg'),
    ],
  ),
  CalcDef(
    id: 'kn-single-jersey', category: 'knitting',
    titleBn: 'সিঙ্গেল জার্সি প্রডাকশন', titleEn: 'Single Jersey Production',
    formulaBn: 'Needles = Dia × Gauge × π  •  Kg/shift = (Needles × SL × RPM × Eff% × Feeders × Hrs × 60) / (1693517 × Ne)',
    formulaEn: 'Needles = Dia × Gauge × π  •  Kg/shift = (Needles × SL × RPM × Eff% × Feeders × Hrs × 60) / (1693517 × Ne)',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'dia', labelBn: 'ডায়া', labelEn: 'Diameter', unit: 'in', defaultValue: 30),
      CalcInput(key: 'gauge', labelBn: 'গেজ', labelEn: 'Gauge', defaultValue: 24),
      CalcInput(key: 'rpm', labelBn: 'RPM', labelEn: 'RPM', defaultValue: 25),
      CalcInput(key: 'sl', labelBn: 'স্টিচ লেংথ', labelEn: 'Stitch Length', unit: 'mm', defaultValue: 2.8),
      CalcInput(key: 'ne', labelBn: 'ইয়ার্ন কাউন্ট', labelEn: 'Yarn Count', unit: 'Ne', defaultValue: 30),
      CalcInput(key: 'eff', labelBn: 'এফিশিয়েন্সি', labelEn: 'Efficiency', unit: '%', defaultValue: 85),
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
      CalcInput(key: 'gsm', labelBn: 'GSM', labelEn: 'GSM', unit: 'g/m²', defaultValue: 180),
      CalcInput(key: 'wpi', labelBn: 'WPI', labelEn: 'WPI', unit: '/inch', defaultValue: 22),
      CalcInput(key: 'cpi', labelBn: 'CPI', labelEn: 'CPI', unit: '/inch', defaultValue: 28),
      CalcInput(key: 'sl', labelBn: 'স্টিচ লেংথ', labelEn: 'Stitch Length', unit: 'cm', defaultValue: 0.28),
      CalcInput(key: 'shrink', labelBn: 'শ্রিংকেজ', labelEn: 'Shrinkage', unit: '%', defaultValue: 5),
      CalcInput(key: 'width', labelBn: 'ফাইনাল প্রস্থ', labelEn: 'Final Width', unit: 'cm', defaultValue: 150),
    ],
    compute: (v, _) {
      final grade = TtqcFormulas.fabricGradeByGsm(v['gsm']!);
      return [
        r('সুতার Tex', 'Yarn Tex',
            KnittingFormulas.yarnTexFromGsm(v['gsm']!, v['wpi']!, v['cpi']!, v['sl']!)),
        r('সুতার Ne', 'Yarn Ne',
            KnittingFormulas.yarnNeFromGsm(v['gsm']!, v['wpi']!, v['cpi']!, v['sl']!)),
        r('গ্রে প্রস্থ', 'Grey Width',
            KnittingFormulas.shrinkageAllowance(v['width']!, v['shrink']!), 'cm'),
        rtb('ফ্যাব্রিক গ্রেড', 'Fabric Grade', _fabricGradeBn(grade), grade),
      ];
    },
  ),

  CalcDef(
    id: 'kn-machine', category: 'knitting',
    titleBn: 'নিটিং মেশিন প্রডাকশন', titleEn: 'Knitting Machine Production',
    formulaBn: 'Yards/hr = (RPM × Feeders × 60) / (CPI × 36)  •  lb/hr = (RPM × Feeders × Needles × SL × 60) / (36 × 840 × Ne)',
    formulaEn: 'Yards/hr = (RPM × Feeders × 60) / (CPI × 36)  •  lb/hr = (RPM × Feeders × Needles × SL × 60) / (36 × 840 × Ne)',
    inputs: const [
      CalcInput(key: 'rpm', labelBn: 'RPM', labelEn: 'RPM', defaultValue: 25),
      CalcInput(key: 'feeders', labelBn: 'ফিডার সংখ্যা', labelEn: 'Feeders', defaultValue: 72),
      CalcInput(key: 'cpi', labelBn: 'CPI', labelEn: 'CPI', unit: '/inch', defaultValue: 28),
      CalcInput(key: 'needles', labelBn: 'নিডল সংখ্যা', labelEn: 'Needles', defaultValue: 2262),
      CalcInput(key: 'sl', labelBn: 'স্টিচ লেংথ', labelEn: 'Stitch Length', unit: 'in', defaultValue: 0.11),
      CalcInput(key: 'ne', labelBn: 'ইয়ার্ন কাউন্ট', labelEn: 'Yarn Count', unit: 'Ne', defaultValue: 30),
      CalcInput(key: 'wpi', labelBn: 'WPI', labelEn: 'WPI', unit: '/inch', defaultValue: 22),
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
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'course', labelBn: 'কোর্স লেংথ', labelEn: 'Course Length', unit: 'm', defaultValue: 6.33),
      CalcInput(key: 'needles', labelBn: 'নিডল সংখ্যা', labelEn: 'Needles', defaultValue: 2262),
      CalcInput(key: 'sl', labelBn: 'স্টিচ লেংথ', labelEn: 'Stitch Length', unit: 'mm', defaultValue: 2.8),
    ],
    compute: (v, _) => [
      r('স্টিচ লেংথ', 'Stitch Length',
          KnittingFormulas.stitchLengthMmFromCourse(v['course']!, v['needles']!), 'mm', 3),
      r('কোর্স লেংথ', 'Course Length',
          KnittingFormulas.courseLengthM(v['sl']!, v['needles']!), 'm'),
    ],
  ),

  // ── Dyeing ───────────────────────────────────────────────────────────────
  CalcDef(
    id: 'dy-liquor', category: 'dyeing',
    titleBn: 'লিকার রেশিও ও লবণ', titleEn: 'Liquor Ratio & Salt',
    formulaBn: 'LR = Water (L) / Fabric (kg)  •  Water Required = Fabric × Target LR  •  Salt (g) = Water (L) × 40–120 (শেড অনুযায়ী)',
    formulaEn: 'LR = Water (L) / Fabric (kg)  •  Water Required = Fabric × Target LR  •  Salt (g) = Water (L) × 40–120 (by shade)',
    formulaNoteBn: 'লিকার রেশিও: প্রতি কেজি কাপড়ে কত লিটার পানি; লবণ শেড অনুযায়ী প্রতি লিটারে ৪০–১২০ গ্রাম; টার্গেট LR দিলে ওই ব্যাচে কত পানি লাগবে তা বের হয়',
    formulaNoteEn: 'Liquor ratio: litres of water per kg of fabric; salt is 40–120 g per litre by shade; set a target LR to see how much water a batch needs',
    inputs: const [
      CalcInput(key: 'water', labelBn: 'পানি', labelEn: 'Water', unit: 'L', defaultValue: 1000),
      CalcInput(key: 'fabric', labelBn: 'কাপড়', labelEn: 'Fabric', unit: 'kg', defaultValue: 100),
      // Bug 3 fix: a TARGET liquor ratio, so Water Required is a real
      // computed value (fabric x target LR) instead of echoing the
      // Water input (fabric x water/fabric = water). Default 1:8, a
      // standard jet-dyeing ratio.
      CalcInput(key: 'targetLr', labelBn: 'টার্গেট লিকার রেশিও', labelEn: 'Target Liquor Ratio', defaultValue: 8),
      CalcInput(key: 'shade', labelBn: 'শেড', labelEn: 'Shade', unit: '%', defaultValue: 1.5),
    ],
    compute: (v, _) => [
      r('লিকার রেশিও', 'Liquor Ratio', DyeingFormulas.liquorRatio(v['water']!, v['fabric']!), ':1'),
      r('পানি লাগবে', 'Water Required',
          DyeingFormulas.waterLiters(v['fabric']!, v['targetLr'] ?? 8.0), 'L'),
      r('লবণ ডোজ', 'Salt Dosage', DyeingFormulas.saltDosage(v['water']!, v['shade']!), 'g'),
    ],
  ),
  CalcDef(
    id: 'dy-chemical', category: 'dyeing',
    titleBn: 'কেমিক্যাল ডোজিং', titleEn: 'Chemical Dosing',
    formulaBn: 'Dosing (g/L) = Chemical (g) / Water (L)  •  Dose (g) = OWF% × Fabric (kg) × 10',
    formulaEn: 'Dosing (g/L) = Chemical (g) / Water (L)  •  Dose (g) = OWF% × Fabric (kg) × 10',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'chem', labelBn: 'কেমিক্যাল', labelEn: 'Chemical', unit: 'g', defaultValue: 500),
      CalcInput(key: 'water', labelBn: 'পানি', labelEn: 'Water', unit: 'L', defaultValue: 1000),
      CalcInput(key: 'fabric', labelBn: 'কাপড়', labelEn: 'Fabric', unit: 'kg', defaultValue: 100),
      CalcInput(key: 'owf', labelBn: 'OWF', labelEn: 'OWF', unit: '%', defaultValue: 2),
      CalcInput(key: 'density', labelBn: 'ডেনসিটি', labelEn: 'Density', unit: 'g/ml', defaultValue: 1.2),
      CalcInput(key: 'lr', labelBn: 'লিকার রেশিও', labelEn: 'Liquor Ratio', defaultValue: 10),
    ],
    compute: (v, _) => [
      r('কনসেন্ট্রেশন', 'Concentration', DyeingFormulas.chemConc(v['chem']!, v['water']!), 'g/L'),
      r('ডোজ', 'Dosage', DyeingFormulas.dosageMl(v['density']!, v['owf']!, v['fabric']!), 'ml'),
      r('কেমিক্যাল ডোজিং', 'Chemical Dosing',
          DyeingFormulas.chemDosing(v['owf']!, v['fabric']!), 'g'),
      r('অক্সিলিয়ারি', 'Auxiliary', DyeingFormulas.auxiliaryKg(v['owf']!, v['fabric']!), 'kg'),
    ],
  ),
  CalcDef(
    id: 'dy-recipe', category: 'dyeing',
    titleBn: 'রেসিপি স্কেলিং ও ব্যাচ', titleEn: 'Recipe Scaling & Batch',
    formulaBn: 'Dye (kg) = Fabric × OWF% / 100  •  New = Chemical × New Batch / Old Batch  •  Soda Ash (g) = Soda (g/L) × Fabric (kg) × LR',
    formulaEn: 'Dye (kg) = Fabric × OWF% / 100  •  New = Chemical × New Batch / Old Batch  •  Soda Ash (g) = Soda (g/L) × Fabric (kg) × LR',
    inputs: const [
      CalcInput(key: 'owf', labelBn: 'ডাই OWF', labelEn: 'Dye OWF', unit: '%', defaultValue: 2),
      CalcInput(key: 'fabric', labelBn: 'কাপড়', labelEn: 'Fabric', unit: 'kg', defaultValue: 100),
      CalcInput(key: 'chem', labelBn: 'কেমিক্যাল', labelEn: 'Chemical', unit: 'g', defaultValue: 500),
      CalcInput(key: 'oldBatch', labelBn: 'পুরনো ব্যাচ', labelEn: 'Old Batch', unit: 'kg', defaultValue: 100),
      CalcInput(key: 'newBatch', labelBn: 'নতুন ব্যাচ', labelEn: 'New Batch', unit: 'kg', defaultValue: 250),
      // Bug 4 fix: soda ash gets its OWN dose — bath concentration in
      // g/L (standard reactive-dyeing convention, 5-20 g/L by shade)
      // plus the liquor ratio for the bath volume. The dye OWF% no
      // longer drives soda ash. Defaults: LR 1:10, soda 15 g/L
      // (medium shade).
      CalcInput(key: 'lr', labelBn: 'লিকার রেশিও', labelEn: 'Liquor Ratio', defaultValue: 10),
      CalcInput(key: 'sodaGL', labelBn: 'সোডা অ্যাশ ডোজ', labelEn: 'Soda Ash Dose', unit: 'g/L', defaultValue: 15),
    ],
    compute: (v, _) => [
      r('ডাই লাগবে', 'Dye Required', DyeingFormulas.dyeQuantityKg(v['owf']!, v['fabric']!), 'kg'),
      r('নতুন ব্যাচে কেমিক্যাল', 'Chemical for New Batch',
          DyeingFormulas.recipeScaling(v['chem']!, v['oldBatch']!, v['newBatch']!), 'g'),
      r('সোডা অ্যাশ', 'Soda Ash',
          DyeingFormulas.sodaAshFromBath(v['sodaGL'] ?? 15.0, v['fabric']!, v['lr'] ?? 10.0), 'g'),
    ],
  ),

  CalcDef(
    id: 'dy-bath', category: 'dyeing',
    titleBn: 'ডাই বাথ ভলিউম ও ডাইলিউশন', titleEn: 'Dye Bath Volume & Dilution',
    formulaBn: 'Volume (L) = π × (D/2)² × L × 1000  •  V2 = V1 × C1 / C2',
    formulaEn: 'Volume (L) = π × (D/2)² × L × 1000  •  V2 = V1 × C1 / C2',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'length', labelBn: 'বাথ দৈর্ঘ্য', labelEn: 'Bath Length', unit: 'm', defaultValue: 2),
      CalcInput(key: 'dia', labelBn: 'বাথ ডায়ামিটার', labelEn: 'Bath Diameter', unit: 'm', defaultValue: 1),
      CalcInput(key: 'v1', labelBn: 'V1', labelEn: 'V1', unit: 'L', defaultValue: 10),
      CalcInput(key: 'c1', labelBn: 'C1', labelEn: 'C1', unit: 'g/L', defaultValue: 5),
      CalcInput(key: 'c2', labelBn: 'C2', labelEn: 'C2', unit: 'g/L', defaultValue: 1),
    ],
    compute: (v, _) => [
      r('বাথ ভলিউম', 'Bath Volume',
          DyeingFormulas.winchVolume(v['length']!, v['dia']!), 'L'),
      r('ডাইলিউটেড ভলিউম V2', 'Diluted Volume V2',
          DyeingFormulas.dilution(v['v1']!, v['c1']!, v['c2']!), 'L'),
    ],
  ),
  CalcDef(
    id: 'dy-shade', category: 'dyeing',
    titleBn: 'OWF% ও ফিক্সেশন', titleEn: 'OWF% & Fixation',
    formulaBn: 'OWF% = Dye (g) / (Fabric (kg) × 1000) × 100  •  Fixation% = (Dyed − Washed out) / Dyed × 100',
    formulaEn: 'OWF% = Dye (g) / (Fabric (kg) × 1000) × 100  •  Fixation% = (Dyed − Washed out) / Dyed × 100',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'dye', labelBn: 'ডাই ওজন', labelEn: 'Dye Weight', unit: 'g', defaultValue: 2000),
      CalcInput(key: 'fabric', labelBn: 'কাপড়', labelEn: 'Fabric', unit: 'kg', defaultValue: 100),
      CalcInput(key: 'dyed', labelBn: 'ডাইড (একক)', labelEn: 'Dyed (units)', defaultValue: 95),
      CalcInput(key: 'washed', labelBn: 'ধোয়ার পর বেরিয়েছে', labelEn: 'Washed Out', defaultValue: 5),
    ],
    compute: (v, _) => [
      r('OWF', 'OWF', DyeingFormulas.owfPercent(v['dye']!, v['fabric']!), '%'),
      r('ফিক্সেশন', 'Fixation',
          DyeingFormulas.fixationPct(v['dyed']!, v['washed']!), '%'),
    ],
  ),
  CalcDef(
    id: 'dy-cost', category: 'dyeing',
    titleBn: 'ডাই ও কেমিক্যাল কস্ট', titleEn: 'Dye & Chemical Cost',
    formulaBn: 'Dye (kg) = Fabric × OWF% / 100  •  Chem (kg) = Dose (g/L) × LR × Fabric / 1000',
    formulaEn: 'Dye (kg) = Fabric × OWF% / 100  •  Chem (kg) = Dose (g/L) × LR × Fabric / 1000',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'fabric', labelBn: 'কাপড়', labelEn: 'Fabric', unit: 'kg', defaultValue: 100),
      CalcInput(key: 'owf', labelBn: 'ডাই OWF', labelEn: 'Dye OWF', unit: '%', defaultValue: 2),
      CalcInput(key: 'dyePrice', labelBn: 'ডাই দাম', labelEn: 'Dye Price', unit: 'per kg', defaultValue: 800),
      CalcInput(key: 'dose', labelBn: 'কেমিক্যাল ডোজ', labelEn: 'Chemical Dose', unit: 'g/L', defaultValue: 60),
      CalcInput(key: 'lr', labelBn: 'লিকার রেশিও', labelEn: 'Liquor Ratio', defaultValue: 10),
      CalcInput(key: 'chemPrice', labelBn: 'কেমিক্যাল দাম', labelEn: 'Chemical Price', unit: 'per kg', defaultValue: 50),
    ],
    compute: (v, _) {
      final dyeKg = DyeingFormulas.dyeQuantityKg(v['owf']!, v['fabric']!);
      final dyeCost = DyeingFormulas.dyeCostTotal(v['fabric']!, v['owf']!, v['dyePrice']!);
      final chemKg = DyeingFormulas.chemQtyKg(v['dose']!, v['lr']!, v['fabric']!);
      final chemCost = DyeingFormulas.chemCostTotal(v['dose']!, v['lr']!, v['fabric']!, v['chemPrice']!);
      return [
        r('ডাই লাগবে', 'Dye Required', dyeKg, 'kg'),
        r('ডাই কস্ট', 'Dye Cost', dyeCost),
        r('কেমিক্যাল লাগবে', 'Chemical Required', chemKg, 'kg'),
        r('কেমিক্যাল কস্ট', 'Chemical Cost', chemCost),
        r('মোট কস্ট', 'Total Cost', dyeCost + chemCost),
        r('কস্ট (প্রতি কেজি কাপড়)', 'Cost (per kg fabric)', (dyeCost + chemCost) / v['fabric']!),
      ];
    },
  ),

  // ── Garments ─────────────────────────────────────────────────────────────
  CalcDef(
    id: 'gm-efficiency', category: 'garments',
    titleBn: 'লাইন ও অপারেটর এফিশিয়েন্সি', titleEn: 'Line & Operator Efficiency',
    formulaBn: 'Line Eff% = (Output × SMV) / (Workers × Minutes) × 100',
    formulaEn: 'Line Eff% = (Output × SMV) / (Workers × Minutes) × 100',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'smv', labelBn: 'SMV', labelEn: 'SMV', unit: 'min', defaultValue: 12),
      CalcInput(key: 'workers', labelBn: 'শ্রমিক সংখ্যা', labelEn: 'Workers', defaultValue: 30),
      CalcInput(key: 'minutes', labelBn: 'কাজের মিনিট', labelEn: 'Working Minutes', defaultValue: 480),
      CalcInput(key: 'target', labelBn: 'টার্গেট এফিশিয়েন্সি', labelEn: 'Target Efficiency', unit: '%', defaultValue: 70),
      CalcInput(key: 'actual', labelBn: 'প্রকৃত আউটপুট', labelEn: 'Actual Output', defaultValue: 900),
      CalcInput(key: 'targetOut', labelBn: 'লক্ষ্য আউটপুট', labelEn: 'Target Output', defaultValue: 1000),
    ],
    compute: (v, _) => [
      r('লাইন এফিশিয়েন্সি', 'Line Efficiency',
          GarmentsFormulas.lineEfficiency(v['smv']!, v['workers']!, v['minutes']!, v['actual']!), '%'),
      r('টার্গেট আউটপুট', 'Target Output',
          GarmentsFormulas.targetOutput(v['workers']!, v['minutes']!, v['target']!, v['smv']!), 'pcs', 0),
      r('অপারেটর এফিশিয়েন্সি', 'Operator Efficiency',
          GarmentsFormulas.operatorEfficiency(v['actual']!, v['targetOut']!), '%'),
      r('পিস/ঘণ্টা', 'Pieces/hour', GarmentsFormulas.piecesPerHour(v['smv']!)),
    ],
  ),
  CalcDef(
    id: 'gm-consumption', category: 'garments',
    titleBn: 'ফ্যাব্রিক কনসাম্পশন ও মার্কার', titleEn: 'Fabric Consumption & Marker',
    formulaBn: 'Consumption (kg) = (L+Allow) × (W+Allow) × GSM / 10,000,000',
    formulaEn: 'Consumption (kg) = (L+Allow) × (W+Allow) × GSM / 10,000,000',
    formulaNoteBn: 'এক পিস পোশাকে কত কাপড় লাগবে (অ্যালাউন্সসহ); মার্কার এফিশিয়েন্সি: প্যাটার্ন কতটা জায়গা ব্যবহার করেছে',
    formulaNoteEn: 'Fabric needed for one piece (with allowances); marker efficiency is how much of the marker the pattern uses',
    inputs: const [
      CalcInput(key: 'length', labelBn: 'দৈর্ঘ্য', labelEn: 'Length', unit: 'cm', defaultValue: 70),
      CalcInput(key: 'width', labelBn: 'প্রস্থ', labelEn: 'Width', unit: 'cm', defaultValue: 55),
      CalcInput(key: 'allowL', labelBn: 'দৈর্ঘ্য অ্যালাউন্স', labelEn: 'Length Allowance', unit: 'cm', defaultValue: 5),
      CalcInput(key: 'allowW', labelBn: 'প্রস্থ অ্যালাউন্স', labelEn: 'Width Allowance', unit: 'cm', defaultValue: 5),
      CalcInput(key: 'gsm', labelBn: 'GSM', labelEn: 'GSM', unit: 'g/m²', defaultValue: 180),
      CalcInput(key: 'pattern', labelBn: 'প্যাটার্ন এরিয়া', labelEn: 'Pattern Area', defaultValue: 85),
      CalcInput(key: 'marker', labelBn: 'মার্কার এরিয়া', labelEn: 'Marker Area', defaultValue: 100),
    ],
    compute: (v, _) => [
      r('ফ্যাব্রিক কনসাম্পশন (কেজি/পিস)', 'Fabric Consumption (kg/pc)',
          GarmentsFormulas.fabricConsumption(v['length']!, v['width']!, v['allowL']!, v['allowW']!, v['gsm']!), 'kg', 4),
      r('মার্কার এফিশিয়েন্সি', 'Marker Efficiency',
          GarmentsFormulas.markerEfficiency(v['pattern']!, v['marker']!), '%'),
    ],
  ),
  CalcDef(
    id: 'gm-target', category: 'garments',
    titleBn: 'টার্গেট, কস্ট ও WIP', titleEn: 'Targets, Cost & WIP',
    formulaBn: 'Daily Target = (Workers × Hrs × 60 × Eff%) / SMV  •  CMT = Cutting + Sewing + Finishing',
    formulaEn: 'Daily Target = (Workers × Hrs × 60 × Eff%) / SMV  •  CMT = Cutting + Sewing + Finishing',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'workers', labelBn: 'শ্রমিক সংখ্যা', labelEn: 'Workers', defaultValue: 30),
      CalcInput(key: 'hours', labelBn: 'ঘণ্টা/দিন', labelEn: 'Hours/day', defaultValue: 8),
      CalcInput(key: 'smv', labelBn: 'SMV', labelEn: 'SMV', unit: 'min', defaultValue: 12),
      CalcInput(key: 'eff', labelBn: 'এফিশিয়েন্সি', labelEn: 'Efficiency', unit: '%', defaultValue: 70),
      CalcInput(key: 'cutting', labelBn: 'কাটিং কস্ট', labelEn: 'Cutting Cost', defaultValue: 5),
      CalcInput(key: 'sewing', labelBn: 'সেলাই কস্ট', labelEn: 'Sewing Cost', defaultValue: 15),
      CalcInput(key: 'finishing', labelBn: 'ফিনিশিং কস্ট', labelEn: 'Finishing Cost', defaultValue: 5),
      CalcInput(key: 'rejected', labelBn: 'রিজেক্ট পিস', labelEn: 'Rejected Pieces', defaultValue: 12),
      CalcInput(key: 'total', labelBn: 'মোট পিস', labelEn: 'Total Pieces', defaultValue: 1000),
    ],
    compute: (v, _) => [
      r('ডেইলি টার্গেট', 'Daily Target',
          GarmentsFormulas.dailyTarget(v['workers']!, v['hours']!, v['smv']!, v['eff']!), 'pcs', 0),
      r('CMT কস্ট', 'CMT Cost', GarmentsFormulas.cmt(v['cutting']!, v['sewing']!, v['finishing']!)),
      r('রিজেকশন', 'Rejection', GarmentsFormulas.rejectionPct(v['rejected']!, v['total']!), '%'),
    ],
  ),

  CalcDef(
    id: 'gm-costing', category: 'garments',
    titleBn: 'কস্টিং ও CM', titleEn: 'Costing & CM',
    formulaBn: 'CM = SAM × Rate  •  Cost = (Fabric + Labour + Overhead) × (1 + Profit%)  •  Profit% = (Sale − Cost) / Sale × 100',
    formulaEn: 'CM = SAM × Rate  •  Cost = (Fabric + Labour + Overhead) × (1 + Profit%)  •  Profit% = (Sale − Cost) / Sale × 100',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'sam', labelBn: 'SAM', labelEn: 'SAM', unit: 'min', defaultValue: 12),
      CalcInput(key: 'rate', labelBn: 'মিনিট রেট', labelEn: 'Cost per Minute', defaultValue: 0.5),
      CalcInput(key: 'fabric', labelBn: 'ফ্যাব্রিক কস্ট', labelEn: 'Fabric Cost', defaultValue: 100),
      CalcInput(key: 'labour', labelBn: 'লেবার কস্ট', labelEn: 'Labour Cost', defaultValue: 30),
      CalcInput(key: 'overhead', labelBn: 'ওভারহেড', labelEn: 'Overhead', defaultValue: 20),
      CalcInput(key: 'profit', labelBn: 'প্রফিট', labelEn: 'Profit', unit: '%', defaultValue: 10),
      CalcInput(key: 'sale', labelBn: 'বিক্রয় মূল্য', labelEn: 'Sale Price', defaultValue: 200),
      CalcInput(key: 'cost', labelBn: 'কস্ট প্রাইস', labelEn: 'Cost Price', defaultValue: 150),
      CalcInput(key: 'wage', labelBn: 'দৈনিক মজুরি', labelEn: 'Daily Wage', defaultValue: 500),
      CalcInput(key: 'target', labelBn: 'ডেইলি টার্গেট', labelEn: 'Daily Target', unit: 'pcs', defaultValue: 100),
    ],
    compute: (v, _) => [
      r('CM কস্ট/পিস', 'CM Cost/pc', GarmentsFormulas.cmCalculation(v['sam']!, v['rate']!)),
      r('মোট কস্ট', 'Total Cost',
          GarmentsFormulas.cm(v['fabric']!, v['labour']!, v['overhead']!, v['profit']!)),
      r('নিট প্রফিট', 'Net Profit',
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
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'eff', labelBn: 'এফিশিয়েন্সি', labelEn: 'Efficiency', unit: '%', defaultValue: 70),
      CalcInput(key: 'workers', labelBn: 'শ্রমিক সংখ্যা', labelEn: 'Workers', defaultValue: 30),
      CalcInput(key: 'hours', labelBn: 'ঘণ্টা/দিন', labelEn: 'Hours/day', defaultValue: 8),
      CalcInput(key: 'smv', labelBn: 'SMV', labelEn: 'SMV', unit: 'min', defaultValue: 12),
      CalcInput(key: 'input', labelBn: 'ইনপুট পিস', labelEn: 'Input Pieces', defaultValue: 1000),
      CalcInput(key: 'output', labelBn: 'আউটপুট পিস', labelEn: 'Output Pieces', defaultValue: 900),
      CalcInput(key: 'present', labelBn: 'উপস্থিত শ্রমিক', labelEn: 'Present Workers', defaultValue: 28),
      CalcInput(key: 'total', labelBn: 'মোট শ্রমিক', labelEn: 'Total Workers', defaultValue: 30),
    ],
    compute: (v, _) => [
      r('লাইন ক্যাপাসিটি (পিস/দিন)', 'Line Capacity (pcs/day)',
          GarmentsFormulas.lineCapacity(v['eff']!, v['workers']!, v['hours']!, v['smv']!), 'pcs', 0),
      r('WIP', 'WIP', GarmentsFormulas.wip(v['input']!, v['output']!), 'pcs', 0),
      r('উপস্থিতি', 'Attendance',
          GarmentsFormulas.attendancePct(v['present']!, v['total']!), '%'),
    ],
  ),
  CalcDef(
    id: 'gm-thread', category: 'garments',
    titleBn: 'সেলাই সুতার খরচ', titleEn: 'Sewing Thread Consumption',
    formulaBn: 'Thread (m) = Seam (m) × Factor × (SPI/12) × (1 + Waste%)  •  301: 2.5, 401: 4–5.5, 504: 14, 514: 18',
    formulaEn: 'Thread (m) = Seam (m) × Factor × (SPI/12) × (1 + Waste%)  •  301: 2.5, 401: 4–5.5, 504: 14, 514: 18',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'seam', labelBn: 'সিম লেংথ', labelEn: 'Seam Length', unit: 'm', defaultValue: 5),
      CalcInput(key: 'factor', labelBn: 'স্টিচ ফ্যাক্টর (× সিম)', labelEn: 'Stitch Factor (× seam)', defaultValue: 2.5),
      CalcInput(key: 'spi', labelBn: 'SPI', labelEn: 'SPI', unit: '/inch', defaultValue: 12),
      CalcInput(key: 'waste', labelBn: 'ওয়েস্ট', labelEn: 'Wastage', unit: '%', defaultValue: 15),
      CalcInput(key: 'qty', labelBn: 'অর্ডার পরিমাণ', labelEn: 'Order Quantity', unit: 'pcs', defaultValue: 1000),
      CalcInput(key: 'tex', labelBn: 'সুতার Tex', labelEn: 'Thread Tex', defaultValue: 30),
      CalcInput(key: 'cone', labelBn: 'কোন লেংথ', labelEn: 'Cone Length', unit: 'm', defaultValue: 5000),
    ],
    compute: (v, _) {
      final net = GarmentsFormulas.threadNetPerGarmentM(v['seam']!, v['factor']!, v['spi']!);
      final perPc = GarmentsFormulas.threadPerGarmentM(v['seam']!, v['factor']!, v['spi']!, v['waste']!);
      final total = perPc * v['qty']!;
      return [
        r('নিট সুতা/পিস', 'Net Thread per Piece', net, 'm'),
        r('সুতা/পিস (ওয়েস্টসহ, মিটার)', 'Thread per Piece with Waste (m)', perPc, 'm'),
        r('মোট সুতা', 'Total Thread', total, 'm', 0),
        r('সুতার ওজন', 'Thread Weight',
            GarmentsFormulas.threadWeightG(total, v['tex']!), 'g'),
        r('কোন লাগবে', 'Cones Required',
            GarmentsFormulas.conesRequired(total, v['cone']!), '', 0),
      ];
    },
  ),
  CalcDef(
    id: 'gm-fabric-cost', category: 'garments',
    titleBn: 'ফ্যাব্রিক কস্টিং', titleEn: 'Fabric Costing',
    formulaBn: 'Cost/kg = (Yarn + Process + Dyeing + Finishing) × (1 + OH%) × (1 + Profit%)  •  Cost/m = Cost/kg × GSM × Width / 1000',
    formulaEn: 'Cost/kg = (Yarn + Process + Dyeing + Finishing) × (1 + OH%) × (1 + Profit%)  •  Cost/m = Cost/kg × GSM × Width / 1000',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'yarnCost', labelBn: 'সুতার কস্ট', labelEn: 'Yarn Cost', unit: 'per kg', defaultValue: 250),
      CalcInput(key: 'process', labelBn: 'নিটিং/উইভিং কস্ট', labelEn: 'Knitting/Weaving Cost', unit: 'per kg', defaultValue: 40),
      CalcInput(key: 'dyeing', labelBn: 'ডাইং কস্ট', labelEn: 'Dyeing Cost', unit: 'per kg', defaultValue: 60),
      CalcInput(key: 'finishing', labelBn: 'ফিনিশিং কস্ট', labelEn: 'Finishing Cost', unit: 'per kg', defaultValue: 20),
      CalcInput(key: 'overhead', labelBn: 'ওভারহেড', labelEn: 'Overhead', unit: '%', defaultValue: 10),
      CalcInput(key: 'profit', labelBn: 'প্রফিট', labelEn: 'Profit', unit: '%', defaultValue: 10),
      CalcInput(key: 'gsm', labelBn: 'GSM', labelEn: 'GSM', unit: 'g/m²', defaultValue: 180),
      CalcInput(key: 'width', labelBn: 'প্রস্থ', labelEn: 'Width', unit: 'm', defaultValue: 1.5),
    ],
    compute: (v, _) {
      final base = GarmentsFormulas.fabricCostBasePerKg(
          v['yarnCost']!, v['process']!, v['dyeing']!, v['finishing']!);
      final perKg = GarmentsFormulas.fabricCostPerKg(v['yarnCost']!, v['process']!,
          v['dyeing']!, v['finishing']!, v['overhead']!, v['profit']!);
      return [
        r('বেস কস্ট (প্রতি কেজি)', 'Base Cost (per kg)', base),
        r('ফ্যাব্রিক কস্ট (প্রতি কেজি)', 'Fabric Cost (per kg)', perKg),
        r('ফ্যাব্রিক কস্ট (প্রতি মিটার)', 'Fabric Cost (per meter)',
            GarmentsFormulas.fabricCostPerMeter(perKg, v['gsm']!, v['width']!)),
      ];
    },
  ),

  // ── Garments costing + SMV (v1.0.32) ─────────────────────────────────────
  // Pure-Dart engine: lib/core/costing.dart. These four are the NEW
  // calculators — line efficiency / target / pieces-per-hour / manpower
  // and single-operation SMV are NOT duplicated here; they already
  // exist (gm-efficiency, gm-target, ie-manpower, ie-line-balance,
  // ie-smv) and are linked from relatedCrossLinks below instead.
  const CalcDef(
    id: 'gm-smv-ops', category: 'garments',
    titleBn: 'SMV অপারেশন ব্রেকডাউন', titleEn: 'SMV Operation Breakdown',
    formulaBn: 'মৌলিক সময় = পর্যবেক্ষিত সময় × রেটিং ÷ ১০০  •  SMV = মৌলিক সময় × (১ + ভাতা ÷ ১০০)  •  পোশাকের SMV = সব অপারেশনের SMV-এর যোগফল',
    formulaEn: 'Basic time = Observed time × Rating / 100  •  SMV = Basic time × (1 + Allowance / 100)  •  Garment SMV = sum of all operation SMVs',
    formulaNoteBn: 'একটি পোশাকের প্রতিটি অপারেশনের SMV আলাদা করে বের করে যোগ করা হয় — বোতলনেক অপারেশন (সবচেয়ে বড় SMV) লাইনের গতি ঠিক করে। এই ক্যালকুলেটরটি অপারেশন তালিকার পাতা খোলে, যেখানে অপারেশন যোগ/বাদ দেওয়া যায়। একটিমাত্র অপারেশনের SMV-এর জন্য IE বিভাগের SMV ও SAM দেখুন। উৎস: Textile School — SMV/SAM Calculator; LeanSuite — SMV and SAM in Garments।',
    formulaNoteEn: 'Each operation of a garment gets its own SMV and they are added up — the bottleneck operation (largest SMV) sets the pace of the line. This calculator opens the operation-list page, where operations can be added or removed. For a single operation’s SMV, see SMV & SAM in the IE section. Source: Textile School — SMV/SAM Calculator; LeanSuite — SMV and SAM in Garments.',
    inputs: [], special: 'smv-ops',
    compute: _noop,
  ),
  CalcDef(
    id: 'gm-cm-salary', category: 'garments',
    titleBn: 'সিএম কস্টিং — বেতন থেকে CM খরচ', titleEn: 'CM Costing from Salary — Salary-Derived CM',
    formulaBn: 'প্রতি মিনিট খরচ = মাসিক বেতন ÷ (কর্মদিবস × দৈনিক মিনিট)  •  প্রতি পিস CM = SMV × প্রতি মিনিট খরচ ÷ দক্ষতা  •  ওভারহেডসহ: প্রতি পিস CM × (১ + ওভারহেড ÷ ১০০)  •  প্রতি ডজন CM = প্রতি পিস CM × ১২',
    formulaEn: 'Cost per minute = Monthly salary / (Working days × Minutes per day)  •  CM per piece = SMV × Cost per minute / Efficiency  •  With overhead: CM per piece × (1 + Overhead / 100)  •  CM per dozen = CM per piece × 12',
    formulaNoteBn: 'বেতন থেকে বের করা, দক্ষতা দিয়ে সমন্বয় করা CM — gm-costing-এর সরল SAM × মিনিট রেট পদ্ধতি থেকে আলাদা: এখানে CM আসে অপারেটরের মাসিক বেতন ও লাইনের এফিশিয়েন্সি থেকে, আর ওভারহেড আলাদা শতাংশ হিসেবে যোগ করা যায়। দক্ষতা ১০০%-এর বেশি হতে পারে না। উৎস: TextileNotes — CM Cost Calculation; Online Clothing Study — Standard Minute Rate।',
    formulaNoteEn: 'Salary-derived, efficiency-adjusted CM — distinct from gm-costing’s simple SAM × minute-rate method: here the CM comes from the operator’s monthly salary and the line efficiency, with overhead as a separate percentage. Efficiency cannot exceed 100%. Source: TextileNotes — CM Cost Calculation; Online Clothing Study — Standard Minute Rate.',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'smv', labelBn: 'SMV', labelEn: 'SMV', unit: 'min', defaultValue: 12),
      CalcInput(key: 'salary', labelBn: 'মাসিক বেতন', labelEn: 'Monthly Salary', defaultValue: 15000),
      CalcInput(key: 'days', labelBn: 'কর্মদিবস', labelEn: 'Working Days', defaultValue: 26),
      CalcInput(key: 'minutes', labelBn: 'কাজের মিনিট', labelEn: 'Working Minutes', defaultValue: 480),
      CalcInput(key: 'eff', labelBn: 'এফিশিয়েন্সি', labelEn: 'Efficiency', unit: '%', defaultValue: 65),
      CalcInput(key: 'overhead', labelBn: 'ওভারহেড', labelEn: 'Overhead', unit: '%', defaultValue: 0),
    ],
    compute: (v, _) {
      final cpm = labourCostPerMinute(
          monthlySalaryPerOperator: v['salary']!,
          workingDaysPerMonth: v['days']!.toInt(),
          workingMinutesPerDay: v['minutes']!);
      final cm = cmPerPiece(
          smvMin: v['smv']!,
          costPerMinute: cpm,
          efficiencyPct: v['eff']!,
          overheadPct: v['overhead']!);
      return [
        r('প্রতি মিনিট খরচ', 'Cost per Minute', cpm),
        r('CM প্রতি পিস', 'CM per Piece', cm),
        r('CM প্রতি ডজন', 'CM per Dozen', cmPerDozen(cm)),
      ];
    },
  ),
  CalcDef(
    id: 'gm-fob', category: 'garments',
    titleBn: 'এফওবি কস্টিং — FOB খরচ', titleEn: 'FOB Costing — FOB Price',
    formulaBn: 'মোট খরচ = ফেব্রিক + ট্রিমস + CM + ওয়াশিং + টেস্টিং + ওভারহেড  •  প্রতি পিস FOB = মোট খরচ × (১ + লাভ ÷ ১০০) × (১ + কমিশন ÷ ১০০)  •  প্রতি ডজন FOB = প্রতি পিস FOB × ১২',
    formulaEn: 'Total cost = Fabric + Trims + CM + Washing + Testing + Overhead  •  FOB per piece = Total cost × (1 + Profit / 100) × (1 + Commission / 100)  •  FOB per dozen = FOB per piece × 12',
    formulaNoteBn: 'ক্রমিক নিয়ম: প্রথমে মোট খরচের ওপর লাভ ধরা হয়, তারপর লাভসহ মোটের ওপর কমিশন ধরা হয় — লাভ ও কমিশন একসঙ্গে চূড়ান্ত দামের শতাংশ হিসেবে ধরা হয় না। খরচের লাইন ধরে ধরে সম্পাদনা করতে চাইলে কস্ট শিট পাতা ব্যবহার করুন (SMV ব্রেকডাউন পাতার লিংক থেকে খোলে)। উৎস: Textile Merchandising — FOB Cost Sheet; Zenivic — FOB Costing Calculator।',
    formulaNoteEn: 'Sequential convention: profit is applied on the total cost first, then commission is applied on the profit-included total — profit and commission are NOT taken together as percentages of the final FOB price. To edit the cost lines one by one, use the Cost Sheet page (linked from the SMV breakdown page). Source: Textile Merchandising — FOB Cost Sheet; Zenivic — FOB Costing Calculator.',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'fabric', labelBn: 'ফ্যাব্রিক খরচ', labelEn: 'Fabric Cost', defaultValue: 200),
      CalcInput(key: 'trims', labelBn: 'ট্রিমস খরচ', labelEn: 'Trims Cost', defaultValue: 30),
      CalcInput(key: 'cm', labelBn: 'CM খরচ', labelEn: 'CM Cost', defaultValue: 22),
      CalcInput(key: 'washing', labelBn: 'ওয়াশিং খরচ', labelEn: 'Washing Cost', defaultValue: 15),
      CalcInput(key: 'testing', labelBn: 'টেস্টিং খরচ', labelEn: 'Testing Cost', defaultValue: 5),
      CalcInput(key: 'overhead', labelBn: 'ওভারহেড খরচ', labelEn: 'Overhead Cost', defaultValue: 10),
      CalcInput(key: 'profit', labelBn: 'লাভ', labelEn: 'Profit', unit: '%', defaultValue: 10),
      CalcInput(key: 'commission', labelBn: 'কমিশন', labelEn: 'Commission', unit: '%', defaultValue: 5),
    ],
    compute: (v, _) {
      final fob = FobInput(
        fabricCost: v['fabric']!,
        trimsCost: v['trims']!,
        cmCost: v['cm']!,
        washingCost: v['washing']!,
        testingCost: v['testing']!,
        overheadCost: v['overhead']!,
        profitPct: v['profit']!,
        commissionPct: v['commission']!,
      );
      final perPiece = fob.fobPerPiece;
      return [
        r('মোট খরচ', 'Total Cost', fob.totalCost),
        r('FOB প্রতি পিস', 'FOB per Piece', perPiece),
        r('FOB প্রতি ডজন', 'FOB per Dozen', fobPerDozen(perPiece)),
      ];
    },
  ),
  CalcDef(
    id: 'gm-fabric-tshirt', category: 'garments',
    titleBn: 'টি-শার্ট ফ্যাব্রিক খরচ — কনসাম্পশন ও কস্টিং', titleEn: 'T-Shirt Fabric Consumption & Cost',
    formulaBn: 'মার্কার দৈর্ঘ্য = বডি দৈর্ঘ্য + হাতার দৈর্ঘ্য  •  খরচ (মিটার) = মার্কার দৈর্ঘ্য × পুরো বুকের প্রস্থ ÷ ফেব্রিক প্রস্থ × (১ + অপচয় ÷ ১০০)  •  ওজন (কেজি) = খরচ × ফেব্রিক প্রস্থ × GSM ÷ ১০০০  •  মূল্য = ওজন × প্রতি কেজি দাম',
    formulaEn: 'Marker length = Body length + Sleeve length  •  Consumption (m) = Marker length × Full chest width / Fabric width × (1 + Wastage / 100)  •  Weight (kg) = Consumption × Fabric width × GSM / 1000  •  Cost = Weight × Price per kg',
    formulaNoteBn: '⚠️ অর্ধেক বুকের প্রস্থ দিতে হয় — স্পেসিফিকেশন শিটে সাধারণত অর্ধেক বুক (হাফ চেস্ট) লেখা থাকে। এই ক্যালকুলেটর আপনার দেওয়া অর্ধেক বুককে নিজে থেকে ২ দিয়ে গুণ করে পুরো বুকের প্রস্থ বানায় (সামনে + পেছনে), তারপর হিসাব করে। অর্ধেক বুক না গুণলে উত্তর অর্ধেক হয়ে যেত। gm-consumption-এর আয়তক্ষেত্র + মার্কার-এফিশিয়েন্সি পদ্ধতি থেকে আলাদা — এটি বডি-ব্লক (মার্কার দৈর্ঘ্য) পদ্ধতি। সেলাই ও হেম অ্যালাউন্স আলাদা ধরা হয় না — সেগুলো অপচয় শতাংশের ভেতরে ধরা আছে। উৎস: Textile Merchandising — Knit T-Shirt Fabric Consumption; TextileNotes — T-Shirt Fabric Consumption Calculator।',
    formulaNoteEn: '⚠️ Enter HALF chest width — spec sheets usually give half chest. This calculator doubles your half chest itself (front + back) to get the full chest width before calculating. Forgetting to double would halve the answer. This is the body-block (marker-length) method, distinct from gm-consumption’s rectangle + marker-efficiency method. Seam and hem allowances are not added separately — they are absorbed into the wastage percentage. Source: Textile Merchandising — Knit T-Shirt Fabric Consumption; TextileNotes — T-Shirt Fabric Consumption Calculator.',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'body', labelBn: 'বডি দৈর্ঘ্য', labelEn: 'Body Length', unit: 'cm', defaultValue: 70),
      CalcInput(key: 'sleeve', labelBn: 'হাতার দৈর্ঘ্য', labelEn: 'Sleeve Length', unit: 'cm', defaultValue: 20),
      CalcInput(key: 'halfChest', labelBn: 'অর্ধেক বুকের প্রস্থ', labelEn: 'Half Chest Width', unit: 'cm', defaultValue: 55),
      CalcInput(key: 'width', labelBn: 'ফ্যাব্রিক প্রস্থ', labelEn: 'Fabric Width', unit: 'cm', defaultValue: 150),
      CalcInput(key: 'gsm', labelBn: 'GSM', labelEn: 'GSM', unit: 'g/m²', defaultValue: 180),
      CalcInput(key: 'price', labelBn: 'প্রতি কেজি দাম', labelEn: 'Price per Kg', unit: 'per kg', defaultValue: 350),
      CalcInput(key: 'wastage', labelBn: 'অপচয়', labelEn: 'Wastage', unit: '%', defaultValue: 10),
    ],
    compute: (v, _) {
      // HALF chest in, FULL chest to the engine: the engine takes the
      // full chest width (front + back), so the UI doubles it here.
      // Entering half chest straight into the engine would halve the
      // answer — this doubling is the error trap the formula note warns
      // about.
      final fc = fabricConsumption(
        bodyLengthCm: v['body']!,
        sleeveLengthCm: v['sleeve']!,
        chestWidthCm: v['halfChest']! * 2,
        fabricWidthCm: v['width']!,
        gsm: v['gsm']!,
        pricePerKg: v['price']!,
        wastagePct: v['wastage']!,
      );
      return [
        r('কনসাম্পশন', 'Consumption', fc.consumptionM, 'm'),
        r('ওজন', 'Weight', fc.weightKg, 'kg'),
        r('ফ্যাব্রিক খরচ', 'Fabric Cost', fc.cost),
      ];
    },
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
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'defective', labelBn: 'ডিফেক্টিভ পিস', labelEn: 'Defective Pieces', defaultValue: 15),
      CalcInput(key: 'total', labelBn: 'মোট পিস', labelEn: 'Total Pieces', defaultValue: 1000),
      CalcInput(key: 'critical', labelBn: 'Critical ডিফেক্ট', labelEn: 'Critical Defects', defaultValue: 2),
      CalcInput(key: 'major', labelBn: 'Major ডিফেক্ট', labelEn: 'Major Defects', defaultValue: 8),
      CalcInput(key: 'minor', labelBn: 'Minor ডিফেক্ট', labelEn: 'Minor Defects', defaultValue: 20),
    ],
    compute: (v, _) => [
      r('ডিফেক্ট রেট', 'Defect Rate', TtqcFormulas.defectRate(v['defective']!, v['total']!), '%'),
      r('DHU', 'DHU',
          TtqcFormulas.dhu(
              v['critical']! + v['major']! + v['minor']!, v['total']!),
          '%'),
      r('Weighted DHU', 'Weighted DHU',
          TtqcFormulas.weightedDhu(v['critical']!, v['major']!, v['minor']!, v['total']!), '%'),
      r('পাস রেট', 'Pass Rate',
          TtqcFormulas.passRate(v['total']! - v['defective']!, v['total']!), '%'),
    ],
  ),
  CalcDef(
    id: 'tt-quality', category: 'ttqc',
    titleBn: 'কোয়ালিটি মেট্রিক্স', titleEn: 'Quality Metrics',
    formulaBn: 'DPMO = (Defects / Sample) × 1,000,000  •  FPY = (1 − DPMO/10⁶) × 100',
    formulaEn: 'DPMO = (Defects / Sample) × 1,000,000  •  FPY = (1 − DPMO/10⁶) × 100',
    hasMainResult: false,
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
        r('First Pass Yield', 'First Pass Yield', TtqcFormulas.firstPassYield(dpmo), '%'),
        r('CpK', 'CpK', TtqcFormulas.cpk(v['sigma']!)),
        r('অডিট স্কোর', 'Audit Score', TtqcFormulas.auditScore(v['found']!, v['possible']!), '%'),
      ];
    },
  ),
  CalcDef(
    id: 'tt-fabric', category: 'ttqc',
    titleBn: 'ফ্যাব্রিক টেস্ট', titleEn: 'Fabric Tests',
    formulaBn: '4-Point = (Penalty Points / Total Yards) × 100  •  /100 m² = Points × 100 / (Yards × 0.9144 × Width × 0.0254)  •  ≤20 = A, ≤40 = B, নাহলে C',
    formulaEn: '4-Point = (Penalty Points / Total Yards) × 100  •  /100 m² = Points × 100 / (Yards × 0.9144 × Width × 0.0254)  •  ≤20 = A, ≤40 = B, else C',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'points', labelBn: 'পেনাল্টি পয়েন্ট', labelEn: 'Penalty Points', defaultValue: 28),
      CalcInput(key: 'yards', labelBn: 'মোট গজ', labelEn: 'Total Yards', defaultValue: 200),
      CalcInput(key: 'before', labelBn: 'আগের দৈর্ঘ্য', labelEn: 'Length Before', defaultValue: 100),
      CalcInput(key: 'after', labelBn: 'পরের দৈর্ঘ্য', labelEn: 'Length After', defaultValue: 97),
      CalcInput(key: 'actualGsm', labelBn: 'প্রকৃত GSM', labelEn: 'Actual GSM', unit: 'g/m²', defaultValue: 185),
      CalcInput(key: 'nominalGsm', labelBn: 'নমিনাল GSM', labelEn: 'Nominal GSM', unit: 'g/m²', defaultValue: 180),
      CalcInput(key: 'width', labelBn: 'কাপড়ের প্রস্থ', labelEn: 'Fabric Width', unit: 'in', defaultValue: 60),
    ],
    compute: (v, _) {
      final pts = TtqcFormulas.fabric4point(v['points']!, v['yards']!);
      final grade = TtqcFormulas.gradeFromPoints(pts);
      return [
        r('4-Point স্কোর', '4-Point Score', pts),
        rtb('গ্রেড', 'Grade', _gradeBn(grade), grade),
        r('4-Point /100 m²', '4-Point /100 m²',
            TtqcFormulas.fabric4pointPer100m(v['points']!, v['yards']!, v['width']!)),
        r('শ্রিংকেজ', 'Shrinkage', TtqcFormulas.shrinkagePct(v['before']!, v['after']!), '%'),
        r('GSM টলারেন্স', 'GSM Tolerance',
            TtqcFormulas.gsmTolerancePct(v['actualGsm']!, v['nominalGsm']!), '%'),
      ];
    },
  ),
  CalcDef(
    id: 'tt-sample-gsm', category: 'ttqc',
    titleBn: 'স্যাম্পল GSM', titleEn: 'Fabric Sample GSM',
    formulaBn: 'GSM = ওজন (g) × 10,000 / এরিয়া (cm²)  •  100 cm² কাটারে GSM = ওজন × 100 (ISO 3801 / ASTM D3776)',
    formulaEn: 'GSM = Weight (g) × 10,000 / Area (cm²)  •  100 cm² cutter: GSM = Weight × 100 (ISO 3801 / ASTM D3776)',
    formulaNoteBn: '১০০ cm² কাটারে GSM = ওজন × ১০০ — ISO 3801 / ASTM D3776 অনুযায়ী',
    formulaNoteEn: 'With the 100 cm² cutter GSM = weight × 100 — per ISO 3801 / ASTM D3776',
    inputs: const [
      CalcInput(key: 'weight', labelBn: 'স্যাম্পল ওজন', labelEn: 'Sample Weight', unit: 'g', defaultValue: 1.8),
      CalcInput(key: 'area', labelBn: 'স্যাম্পল এরিয়া', labelEn: 'Sample Area', unit: 'cm²', defaultValue: 100),
    ],
    compute: (v, _) {
      final gsm = TtqcFormulas.sampleGsm(v['weight']!, v['area']!);
      return [
        r('GSM', 'GSM', gsm, 'g/m²'),
        r('ওজন', 'Weight', WeavingFormulas.ozPerSqYard(gsm), 'oz/yd²'),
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

  // ── Finishing ────────────────────────────────────────────────────────────
  CalcDef(
    id: 'fi-shrinkage', category: 'finishing',
    titleBn: 'শ্রিংকেজ (%)', titleEn: 'Shrinkage %',
    formulaBn: 'শ্রিংকেজ% = (আগের মাপ − পরের মাপ) / আগের মাপ × 100  •  এরিয়া% = (1 − পরের এরিয়া / আগের এরিয়া) × 100',
    formulaEn: 'Shrinkage% = (Before − After) / Before × 100  •  Area% = (1 − After Area / Before Area) × 100',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'lenBefore', labelBn: 'আগের দৈর্ঘ্য', labelEn: 'Length Before', unit: 'cm', defaultValue: 100),
      CalcInput(key: 'lenAfter', labelBn: 'পরের দৈর্ঘ্য', labelEn: 'Length After', unit: 'cm', defaultValue: 97),
      CalcInput(key: 'widBefore', labelBn: 'আগের প্রস্থ', labelEn: 'Width Before', unit: 'cm', defaultValue: 150),
      CalcInput(key: 'widAfter', labelBn: 'পরের প্রস্থ', labelEn: 'Width After', unit: 'cm', defaultValue: 147),
    ],
    compute: (v, _) => [
      r('দৈর্ঘ্য শ্রিংকেজ', 'Length Shrinkage',
          FinishingFormulas.shrinkagePct(v['lenBefore']!, v['lenAfter']!), '%'),
      r('প্রস্থ শ্রিংকেজ', 'Width Shrinkage',
          FinishingFormulas.shrinkagePct(v['widBefore']!, v['widAfter']!), '%'),
      r('এরিয়া শ্রিংকেজ', 'Area Shrinkage',
          FinishingFormulas.areaShrinkagePct(v['lenBefore']!, v['lenAfter']!, v['widBefore']!, v['widAfter']!), '%'),
    ],
  ),
  CalcDef(
    id: 'fi-stenter', category: 'finishing',
    titleBn: 'স্টেনটার প্রডাকশন', titleEn: 'Stenter Production',
    formulaBn: 'm/hr = Speed (m/min) × 60 × Eff%  •  kg/hr = m/hr × Width (m) × GSM / 1000',
    formulaEn: 'm/hr = Speed (m/min) × 60 × Eff%  •  kg/hr = m/hr × Width (m) × GSM / 1000',
    inputs: const [
      CalcInput(key: 'speed', labelBn: 'মেশিন স্পিড', labelEn: 'Machine Speed', unit: 'm/min', defaultValue: 40),
      CalcInput(key: 'eff', labelBn: 'এফিশিয়েন্সি', labelEn: 'Efficiency', unit: '%', defaultValue: 80),
      CalcInput(key: 'width', labelBn: 'কাপড়ের প্রস্থ', labelEn: 'Fabric Width', unit: 'm', defaultValue: 1.6),
      CalcInput(key: 'gsm', labelBn: 'GSM', labelEn: 'GSM', unit: 'g/m²', defaultValue: 180),
      CalcInput(key: 'hours', labelBn: 'ঘণ্টা/শিফট', labelEn: 'Hours/shift', defaultValue: 8),
    ],
    compute: (v, _) {
      final mHr = FinishingFormulas.stenterMetersPerHour(v['speed']!, v['eff']!);
      return [
        r('প্রডাকশন (মিটার/ঘণ্টা)', 'Production (m/hr)', mHr, 'm'),
        r('প্রডাকশন (কেজি/ঘণ্টা)', 'Production (kg/hr)',
            FinishingFormulas.stenterKgPerHour(mHr, v['width']!, v['gsm']!), 'kg'),
        r('প্রডাকশন (মিটার/শিফট)', 'Production (m/shift)', mHr * v['hours']!, 'm', 0),
      ];
    },
  ),
  CalcDef(
    id: 'fi-gsm-after', category: 'finishing',
    titleBn: 'ফিনিশিংয়ের পর GSM', titleEn: 'GSM After Finishing',
    formulaBn: 'GSM After = GSM Before × (1 + Wt%) / ((1 − L%) × (1 − W%))',
    formulaEn: 'GSM After = GSM Before × (1 + Wt%) / ((1 − L%) × (1 − W%))',
    inputs: const [
      CalcInput(key: 'gsmBefore', labelBn: 'আগের GSM', labelEn: 'GSM Before', unit: 'g/m²', defaultValue: 150),
      CalcInput(key: 'lenShrink', labelBn: 'দৈর্ঘ্য শ্রিংকেজ', labelEn: 'Length Shrinkage', unit: '%', defaultValue: 3),
      CalcInput(key: 'widShrink', labelBn: 'প্রস্থ শ্রিংকেজ', labelEn: 'Width Shrinkage', unit: '%', defaultValue: 2),
      CalcInput(key: 'weightChange', labelBn: 'ওজন পরিবর্তন', labelEn: 'Weight Change', unit: '%', defaultValue: 5),
    ],
    compute: (v, _) {
      final after = FinishingFormulas.gsmAfterFinishing(
          v['gsmBefore']!, v['lenShrink']!, v['widShrink']!, v['weightChange']!);
      return [
        r('ফিনিশিংয়ের পর GSM', 'GSM After Finishing', after, 'g/m²'),
        r('GSM পরিবর্তন', 'GSM Change',
            FinishingFormulas.gsmChangePct(v['gsmBefore']!, after), '%'),
      ];
    },
  ),
  CalcDef(
    id: 'fi-pickup', category: 'finishing',
    titleBn: 'প্যাড পিক-আপ ও কেমিক্যাল', titleEn: 'Pad Pick-up & Chemical',
    formulaBn: 'Pick-up% = (Wet − Dry) / Dry × 100  •  Chemical (g/kg) = Pick-up% × Conc (g/L) / 100',
    formulaEn: 'Pick-up% = (Wet − Dry) / Dry × 100  •  Chemical (g/kg) = Pick-up% × Conc (g/L) / 100',
    inputs: const [
      CalcInput(key: 'dryKg', labelBn: 'শুকনো ওজন', labelEn: 'Dry Weight', unit: 'kg', defaultValue: 100),
      CalcInput(key: 'wetKg', labelBn: 'ভেজা ওজন', labelEn: 'Wet Weight', unit: 'kg', defaultValue: 170),
      CalcInput(key: 'conc', labelBn: 'কনসেন্ট্রেশন', labelEn: 'Concentration', unit: 'g/L', defaultValue: 50),
      CalcInput(key: 'fabricKg', labelBn: 'কাপড়', labelEn: 'Fabric', unit: 'kg', defaultValue: 100),
    ],
    compute: (v, _) {
      final pickup = FinishingFormulas.pickupPct(v['dryKg']!, v['wetKg']!);
      final perKg = FinishingFormulas.chemicalPerKgFabric(pickup, v['conc']!);
      return [
        r('পিক-আপ', 'Pick-up', pickup, '%'),
        r('কেমিক্যাল (গ্রাম/কেজি কাপড়)', 'Chemical (g/kg fabric)', perKg, 'g/kg'),
        r('মোট কেমিক্যাল', 'Total Chemical',
            FinishingFormulas.totalChemicalKg(perKg, v['fabricKg']!), 'kg'),
      ];
    },
  ),

  // ── Printing ─────────────────────────────────────────────────────────────
  CalcDef(
    id: 'pr-paste', category: 'printing',
    titleBn: 'পেস্ট কনসাম্পশন', titleEn: 'Paste Consumption',
    formulaBn: 'Printed Area = Area × Coverage%  •  Paste (kg) = Area (m²) × Paste (g/m²) / 1000',
    formulaEn: 'Printed Area = Area × Coverage%  •  Paste (kg) = Area (m²) × Paste (g/m²) / 1000',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'area', labelBn: 'মোট এরিয়া', labelEn: 'Total Area', unit: 'm²', defaultValue: 1000),
      CalcInput(key: 'coverage', labelBn: 'প্রিন্ট কভারেজ', labelEn: 'Print Coverage', unit: '%', defaultValue: 60),
      CalcInput(key: 'paste', labelBn: 'পেস্ট', labelEn: 'Paste', unit: 'g/m²', defaultValue: 120),
      CalcInput(key: 'pieces', labelBn: 'পিস সংখ্যা', labelEn: 'Pieces', defaultValue: 2000),
    ],
    compute: (v, _) {
      final printed = PrintingFormulas.printedAreaM2(v['area']!, v['coverage']!);
      final total = PrintingFormulas.pasteTotalKg(printed, v['paste']!);
      return [
        r('প্রিন্টেড এরিয়া', 'Printed Area', printed, 'm²'),
        r('মোট পেস্ট', 'Total Paste', total, 'kg'),
        r('পেস্ট/পিস', 'Paste per Piece',
            PrintingFormulas.pastePerPieceG(total, v['pieces']!), 'g'),
      ];
    },
  ),
  CalcDef(
    id: 'pr-repeat', category: 'printing',
    titleBn: 'স্ক্রিন রিপিট', titleEn: 'Screen Repeat',
    formulaBn: 'Repeat (mm) = π × Diameter (mm)  •  Repeats/m = 1000 / Repeat (mm)',
    formulaEn: 'Repeat (mm) = π × Diameter (mm)  •  Repeats/m = 1000 / Repeat (mm)',
    inputs: const [
      CalcInput(key: 'dia', labelBn: 'স্ক্রিন ডায়ামিটার', labelEn: 'Screen Diameter', unit: 'mm', defaultValue: 203.6),
    ],
    compute: (v, _) {
      final repeat = PrintingFormulas.repeatLengthMm(v['dia']!);
      return [
        r('রিপিট লেংথ', 'Repeat Length', repeat, 'mm'),
        r('রিপিট লেংথ', 'Repeat Length', repeat / 10, 'cm'),
        r('রিপিট/মিটার', 'Repeats per Metre', PrintingFormulas.repeatsPerMetre(repeat)),
      ];
    },
  ),
  CalcDef(
    id: 'pr-production', category: 'printing',
    titleBn: 'প্রিন্ট প্রডাকশন', titleEn: 'Print Production',
    formulaBn: 'm/hr = Speed (m/min) × 60 × Eff%  •  Pcs/hr = m/hr / Piece Length',
    formulaEn: 'm/hr = Speed (m/min) × 60 × Eff%  •  Pcs/hr = m/hr / Piece Length',
    inputs: const [
      CalcInput(key: 'speed', labelBn: 'মেশিন স্পিড', labelEn: 'Machine Speed', unit: 'm/min', defaultValue: 40),
      CalcInput(key: 'eff', labelBn: 'এফিশিয়েন্সি', labelEn: 'Efficiency', unit: '%', defaultValue: 75),
      CalcInput(key: 'width', labelBn: 'প্রস্থ', labelEn: 'Width', unit: 'm', defaultValue: 1.5),
      CalcInput(key: 'paste', labelBn: 'পেস্ট', labelEn: 'Paste', unit: 'g/m²', defaultValue: 120),
      CalcInput(key: 'pieceLen', labelBn: 'পিস লেংথ', labelEn: 'Piece Length', unit: 'm', defaultValue: 2.5),
    ],
    compute: (v, _) {
      final mHr = PrintingFormulas.printMetersPerHour(v['speed']!, v['eff']!);
      return [
        r('প্রডাকশন (মিটার/ঘণ্টা)', 'Production (m/hr)', mHr, 'm'),
        r('প্রডাকশন (পিস/ঘণ্টা)', 'Production (pcs/hr)',
            PrintingFormulas.printPiecesPerHour(mHr, v['pieceLen']!), 'pcs', 0),
        r('পেস্ট (কেজি/ঘণ্টা)', 'Paste (kg/hr)',
            PrintingFormulas.pastePerHourKg(mHr, v['width']!, v['paste']!), 'kg'),
      ];
    },
  ),

  // ── Spinning Prep ────────────────────────────────────────────────────────
  CalcDef(
    id: 'spp-blowroom', category: 'spinning-prep',
    titleBn: 'ব্লোরুম প্রডাকশন', titleEn: 'Blowroom Production',
    formulaBn: 'kg/hr = Speed (m/min) × 60 × Lap (g/m) / 1000 × Eff%',
    formulaEn: 'kg/hr = Speed (m/min) × 60 × Lap (g/m) / 1000 × Eff%',
    inputs: const [
      CalcInput(key: 'speed', labelBn: 'ডেলিভারি স্পিড', labelEn: 'Delivery Speed', unit: 'm/min', defaultValue: 25),
      CalcInput(key: 'lap', labelBn: 'ল্যাপ ওজন', labelEn: 'Lap Weight', unit: 'g/m', defaultValue: 450),
      CalcInput(key: 'eff', labelBn: 'এফিশিয়েন্সি', labelEn: 'Efficiency', unit: '%', defaultValue: 85),
      CalcInput(key: 'hours', labelBn: 'ঘণ্টা/শিফট', labelEn: 'Hours/shift', defaultValue: 8),
    ],
    compute: (v, _) {
      final kgHr = SpinningPrepFormulas.blowroomKgPerHour(v['speed']!, v['lap']!, v['eff']!);
      return [
        r('প্রডাকশন (কেজি/ঘণ্টা)', 'Production (kg/hr)', kgHr, 'kg'),
        r('প্রডাকশন (কেজি/শিফট)', 'Production (kg/shift)',
            SpinningPrepFormulas.kgPerShift(kgHr, v['hours']!), 'kg'),
      ];
    },
  ),
  CalcDef(
    id: 'spp-carding', category: 'spinning-prep',
    titleBn: 'কার্ডিং প্রডাকশন', titleEn: 'Carding Production',
    formulaBn: 'kg/hr = Speed (m/min) × 60 × Sliver (g/m) / 1000 × Eff%  •  g/m = grains/yd × 0.0709',
    formulaEn: 'kg/hr = Speed (m/min) × 60 × Sliver (g/m) / 1000 × Eff%  •  g/m = grains/yd × 0.0709',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'speed', labelBn: 'ডেলিভারি স্পিড', labelEn: 'Delivery Speed', unit: 'm/min', defaultValue: 150),
      CalcInput(key: 'sliver', labelBn: 'স্লাইভার ওজন', labelEn: 'Sliver Weight', unit: 'grains/yd', defaultValue: 70),
      CalcInput(key: 'eff', labelBn: 'এফিশিয়েন্সি', labelEn: 'Efficiency', unit: '%', defaultValue: 85),
      CalcInput(key: 'hours', labelBn: 'ঘণ্টা/শিফট', labelEn: 'Hours/shift', defaultValue: 8),
    ],
    compute: (v, _) {
      final kgHr = SpinningPrepFormulas.cardingKgPerHour(v['speed']!, v['sliver']!, v['eff']!);
      return [
        r('স্লাইভার ওজন', 'Sliver Weight',
            SpinningPrepFormulas.grainsYdToGM(v['sliver']!), 'g/m'),
        r('প্রডাকশন (কেজি/ঘণ্টা)', 'Production (kg/hr)', kgHr, 'kg'),
        r('প্রডাকশন (কেজি/শিফট)', 'Production (kg/shift)',
            SpinningPrepFormulas.kgPerShift(kgHr, v['hours']!), 'kg'),
      ];
    },
  ),
  CalcDef(
    id: 'spp-drawframe', category: 'spinning-prep',
    titleBn: 'ড্র ফ্রেম ড্রাফট ও প্রডাকশন', titleEn: 'Draw Frame Draft & Production',
    formulaBn: 'Draft = (Feed Slivers × Feed Sliver wt) / Delivery Sliver wt  •  kg/hr = Speed × 60 × Sliver (g/m) / 1000 × Eff%',
    formulaEn: 'Draft = (Feed Slivers × Feed Sliver wt) / Delivery Sliver wt  •  kg/hr = Speed × 60 × Sliver (g/m) / 1000 × Eff%',
    inputs: const [
      CalcInput(key: 'feedSlivers', labelBn: 'ফিড স্লাইভার সংখ্যা', labelEn: 'Feed Slivers', defaultValue: 8),
      CalcInput(key: 'feedSliver', labelBn: 'ফিড স্লাইভার', labelEn: 'Feed Sliver', unit: 'g/m', defaultValue: 4.5),
      CalcInput(key: 'deliverySliver', labelBn: 'ডেলিভারি স্লাইভার', labelEn: 'Delivery Sliver', unit: 'g/m', defaultValue: 4.5),
      CalcInput(key: 'speed', labelBn: 'ডেলিভারি স্পিড', labelEn: 'Delivery Speed', unit: 'm/min', defaultValue: 300),
      CalcInput(key: 'eff', labelBn: 'এফিশিয়েন্সি', labelEn: 'Efficiency', unit: '%', defaultValue: 80),
    ],
    compute: (v, _) => [
      r('ড্রাফট', 'Draft',
          SpinningPrepFormulas.drawFrameDraft(v['feedSlivers']!, v['feedSliver']!, v['deliverySliver']!)),
      r('ডেলিভারি স্লাইভার (grains/yd)', 'Delivery Sliver (grains/yd)',
          SpinningPrepFormulas.gmToGrainsYd(v['deliverySliver']!)),
      r('প্রডাকশন (কেজি/ঘণ্টা)', 'Production (kg/hr)',
          SpinningPrepFormulas.drawFrameKgPerHour(v['speed']!, v['deliverySliver']!, v['eff']!), 'kg'),
    ],
  ),
  CalcDef(
    id: 'spp-comber', category: 'spinning-prep',
    titleBn: 'কম্বার নয়েল ও প্রডাকশন', titleEn: 'Comber Noil & Production',
    formulaBn: 'Fed (kg/hr) = Nips/min × Feed (mm) × Lap (g/m) × 60 / 10⁶  •  Net = Fed × (1 − Noil%) × Eff%',
    formulaEn: 'Fed (kg/hr) = Nips/min × Feed (mm) × Lap (g/m) × 60 / 10⁶  •  Net = Fed × (1 − Noil%) × Eff%',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'nips', labelBn: 'নিপস/মিনিট', labelEn: 'Nips/min', defaultValue: 300),
      CalcInput(key: 'feed', labelBn: 'ফিড/নিপ', labelEn: 'Feed per Nip', unit: 'mm', defaultValue: 6),
      CalcInput(key: 'lap', labelBn: 'ল্যাপ ওজন', labelEn: 'Lap Weight', unit: 'g/m', defaultValue: 70),
      CalcInput(key: 'noil', labelBn: 'নয়েল', labelEn: 'Noil', unit: '%', defaultValue: 15),
      CalcInput(key: 'eff', labelBn: 'এফিশিয়েন্সি', labelEn: 'Efficiency', unit: '%', defaultValue: 85),
    ],
    compute: (v, _) {
      final fed = SpinningPrepFormulas.comberLapFedKgPerHour(v['nips']!, v['feed']!, v['lap']!);
      return [
        r('ল্যাপ ফিড (কেজি/ঘণ্টা)', 'Lap Fed (kg/hr)', fed, 'kg'),
        r('নিট প্রডাকশন (কেজি/ঘণ্টা)', 'Net Production (kg/hr)',
            SpinningPrepFormulas.comberNetKgPerHour(fed, v['noil']!, v['eff']!), 'kg'),
        r('নয়েল (কেজি/ঘণ্টা)', 'Noil (kg/hr)',
            SpinningPrepFormulas.comberNoilKgPerHour(fed, v['noil']!, v['eff']!), 'kg'),
      ];
    },
  ),

  // ── Weaving Prep ─────────────────────────────────────────────────────────
  CalcDef(
    id: 'wvp-warping', category: 'weaving-prep',
    titleBn: 'ওয়ার্পিং প্রডাকশন', titleEn: 'Warping Production',
    formulaBn: 'm/hr = Speed (m/min) × 60 × Eff%  •  kg/hr = m/hr × Ends × Tex / 10⁶',
    formulaEn: 'm/hr = Speed (m/min) × 60 × Eff%  •  kg/hr = m/hr × Ends × Tex / 10⁶',
    inputs: const [
      CalcInput(key: 'speed', labelBn: 'ওয়ার্পিং স্পিড', labelEn: 'Warping Speed', unit: 'm/min', defaultValue: 600),
      CalcInput(key: 'eff', labelBn: 'এফিশিয়েন্সি', labelEn: 'Efficiency', unit: '%', defaultValue: 70),
      CalcInput(key: 'ends', labelBn: 'মোট এন্ড', labelEn: 'Total Ends', defaultValue: 5000),
      CalcInput(key: 'ne', labelBn: 'ওয়ার্প কাউন্ট', labelEn: 'Warp Count', unit: 'Ne', defaultValue: 30),
      CalcInput(key: 'beamLen', labelBn: 'বিম লেংথ', labelEn: 'Beam Length', unit: 'm', defaultValue: 10000),
    ],
    compute: (v, _) {
      final mHr = WeavingPrepFormulas.warpingMetersPerHour(v['speed']!, v['eff']!);
      return [
        r('প্রডাকশন (মিটার/ঘণ্টা)', 'Production (m/hr)', mHr, 'm', 0),
        r('প্রডাকশন (কেজি/ঘণ্টা)', 'Production (kg/hr)',
            WeavingPrepFormulas.warpingKgPerHour(mHr, v['ends']!, SpinningFormulas.neToTex(v['ne']!)), 'kg'),
        r('বিম সময় (ঘণ্টা)', 'Beam Time (hours)',
            WeavingPrepFormulas.warpingBeamHours(v['beamLen']!, mHr), 'hr'),
      ];
    },
  ),
  CalcDef(
    id: 'wvp-sizing', category: 'weaving-prep',
    titleBn: 'সাইজিং পিক-আপ ও ওজন', titleEn: 'Sizing Pick-up & Weight',
    formulaBn: 'Add-on% = Pick-up% × Conc% / 100  •  Sized Wt = Unsized × (1 + Add-on%)',
    formulaEn: 'Add-on% = Pick-up% × Conc% / 100  •  Sized Wt = Unsized × (1 + Add-on%)',
    inputs: const [
      CalcInput(key: 'unsized', labelBn: 'আনসাইজড ওয়ার্প', labelEn: 'Unsized Warp', unit: 'kg', defaultValue: 1000),
      CalcInput(key: 'pickup', labelBn: 'ওয়েট পিক-আপ', labelEn: 'Wet Pick-up', unit: '%', defaultValue: 90),
      CalcInput(key: 'conc', labelBn: 'বাথ কনসেন্ট্রেশন', labelEn: 'Bath Concentration', unit: '%', defaultValue: 11),
    ],
    compute: (v, _) {
      final addon = WeavingPrepFormulas.sizeAddonPct(v['pickup']!, v['conc']!);
      return [
        r('সাইজ অ্যাড-অন', 'Size Add-on', addon, '%'),
        r('সাইজড ওজন', 'Sized Weight',
            WeavingPrepFormulas.sizedWeightKg(v['unsized']!, addon), 'kg'),
        r('শুকনো সাইজ', 'Dry Size',
            WeavingPrepFormulas.drySizeKg(v['unsized']!, addon), 'kg'),
        r('সাইজ লিকার', 'Size Liquor',
            WeavingPrepFormulas.sizeLiquorKg(v['unsized']!, v['pickup']!), 'kg'),
      ];
    },
  ),
  CalcDef(
    id: 'wvp-winding', category: 'weaving-prep',
    titleBn: 'ওয়াইন্ডিং প্রডাকশন', titleEn: 'Winding Production',
    formulaBn: 'Speed (m/min) = π × Drum Dia (m) × RPM  •  kg/hr = Speed × 60 × Tex / 10⁶ × Eff%',
    formulaEn: 'Speed (m/min) = π × Drum Dia (m) × RPM  •  kg/hr = Speed × 60 × Tex / 10⁶ × Eff%',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'drumDia', labelBn: 'ড্রাম ডায়ামিটার', labelEn: 'Drum Diameter', unit: 'm', defaultValue: 0.09),
      CalcInput(key: 'rpm', labelBn: 'ড্রাম RPM', labelEn: 'Drum RPM', defaultValue: 1500),
      CalcInput(key: 'ne', labelBn: 'কাউন্ট', labelEn: 'Count', unit: 'Ne', defaultValue: 30),
      CalcInput(key: 'eff', labelBn: 'এফিশিয়েন্সি', labelEn: 'Efficiency', unit: '%', defaultValue: 80),
      CalcInput(key: 'drums', labelBn: 'ড্রাম সংখ্যা', labelEn: 'Drums', defaultValue: 60),
    ],
    compute: (v, _) {
      final speed = WeavingPrepFormulas.windingSpeedMMin(v['drumDia']!, v['rpm']!);
      final perDrum = WeavingPrepFormulas.windingKgPerHourDrum(
          speed, SpinningFormulas.neToTex(v['ne']!), v['eff']!);
      return [
        r('ওয়াইন্ডিং স্পিড', 'Winding Speed', speed, 'm/min'),
        r('প্রতি ড্রাম (কেজি/ঘণ্টা)', 'Per Drum (kg/hr)', perDrum, 'kg'),
        r('মোট প্রডাকশন (কেজি/ঘণ্টা)', 'Total Production (kg/hr)',
            WeavingPrepFormulas.windingTotalKgPerHour(perDrum, v['drums']!), 'kg'),
      ];
    },
  ),

  // ── Industrial Engineering ───────────────────────────────────────────────
  CalcDef(
    id: 'ie-smv', category: 'ie',
    titleBn: 'SMV ও SAM', titleEn: 'SMV & SAM',
    formulaBn: 'Normal Time = Observed × Rating%  •  SMV = Normal Time × (1 + Allowances%)',
    formulaEn: 'Normal Time = Observed × Rating%  •  SMV = Normal Time × (1 + Allowances%)',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'observed', labelBn: 'অবজার্ভড টাইম', labelEn: 'Observed Time', unit: 'min', defaultValue: 10),
      CalcInput(key: 'rating', labelBn: 'পারফরম্যান্স রেটিং', labelEn: 'Performance Rating', unit: '%', defaultValue: 110),
      CalcInput(key: 'allowance', labelBn: 'অ্যালাউন্স', labelEn: 'Allowances', unit: '%', defaultValue: 15),
    ],
    compute: (v, _) {
      final smv = IeFormulas.smvMin(v['observed']!, v['rating']!, v['allowance']!);
      return [
        r('নরমাল টাইম', 'Normal Time',
            IeFormulas.normalTimeMin(v['observed']!, v['rating']!), 'min'),
        r('SMV', 'SMV', smv, 'min'),
        r('পিস/ঘণ্টা (প্রতি অপারেটর)', 'Pieces/hour (per operator)', IeFormulas.piecesPerHour(smv)),
      ];
    },
  ),
  CalcDef(
    id: 'ie-line-balance', category: 'ie',
    titleBn: 'লাইন ব্যালেন্সিং', titleEn: 'Line Balancing',
    formulaBn: 'Takt (min) = Available Min / Target  •  Operators = SMV × Target / Available Min',
    formulaEn: 'Takt (min) = Available Min / Target  •  Operators = SMV × Target / Available Min',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'target', labelBn: 'ডেইলি টার্গেট', labelEn: 'Daily Target', unit: 'pcs', defaultValue: 1000),
      CalcInput(key: 'availMin', labelBn: 'কাজের মিনিট/দিন', labelEn: 'Available Minutes/day', defaultValue: 480),
      CalcInput(key: 'smv', labelBn: 'SMV', labelEn: 'SMV', unit: 'min', defaultValue: 12),
      CalcInput(key: 'actualOps', labelBn: 'বর্তমান অপারেটর', labelEn: 'Current Operators', defaultValue: 30),
    ],
    compute: (v, _) {
      final req = IeFormulas.operatorsRequired(v['smv']!, v['target']!, v['availMin']!);
      return [
        r('ট্যাক্ট টাইম', 'Takt Time',
            IeFormulas.taktTimeMin(v['availMin']!, v['target']!), 'min'),
        r('অপারেটর লাগবে', 'Operators Required', req, '', 0),
        r('ব্যালেন্স এফিশিয়েন্সি', 'Balance Efficiency',
            IeFormulas.balanceEfficiencyPct(req, v['actualOps']!), '%'),
      ];
    },
  ),
  CalcDef(
    id: 'ie-manpower', category: 'ie',
    titleBn: 'ম্যানপাওয়ার', titleEn: 'Manpower Requirement',
    formulaBn: 'Operators = (Target × SMV) / (Minutes × Eff%)  •  Capacity = Operators × Minutes × Eff% / SMV',
    formulaEn: 'Operators = (Target × SMV) / (Minutes × Eff%)  •  Capacity = Operators × Minutes × Eff% / SMV',
    inputs: const [
      CalcInput(key: 'target', labelBn: 'ডেইলি টার্গেট', labelEn: 'Daily Target', unit: 'pcs', defaultValue: 800),
      CalcInput(key: 'smv', labelBn: 'SMV', labelEn: 'SMV', unit: 'min', defaultValue: 12),
      CalcInput(key: 'minutes', labelBn: 'কাজের মিনিট/দিন', labelEn: 'Working Minutes/day', defaultValue: 480),
      CalcInput(key: 'eff', labelBn: 'এফিশিয়েন্সি', labelEn: 'Efficiency', unit: '%', defaultValue: 75),
      CalcInput(key: 'availOps', labelBn: 'উপলব্ধ অপারেটর', labelEn: 'Available Operators', defaultValue: 30),
    ],
    compute: (v, _) {
      final req = IeFormulas.manpowerRequired(v['target']!, v['smv']!, v['minutes']!, v['eff']!);
      return [
        r('অপারেটর লাগবে', 'Operators Required', req),
        r('অপারেটর লাগবে (রাউন্ড আপ)', 'Operators Required (rounded up)', req.ceil().toDouble(), '', 0),
        r('ক্যাপাসিটি (পিস/দিন)', 'Capacity (pcs/day)',
            IeFormulas.lineCapacityPcs(v['availOps']!, v['minutes']!, v['eff']!, v['smv']!), 'pcs', 0),
      ];
    },
  ),
  CalcDef(
    id: 'ie-oee', category: 'ie',
    titleBn: 'OEE (%)', titleEn: 'OEE (%)',
    formulaBn: 'Availability% = (Planned − Downtime) / Planned × 100  •  OEE = Avail × Perf × Quality / 10,000',
    formulaEn: 'Availability% = (Planned − Downtime) / Planned × 100  •  OEE = Avail × Perf × Quality / 10,000',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'planned', labelBn: 'পরিকল্পিত সময়', labelEn: 'Planned Time', unit: 'min', defaultValue: 480),
      CalcInput(key: 'downtime', labelBn: 'ডাউনটাইম', labelEn: 'Downtime', unit: 'min', defaultValue: 48),
      CalcInput(key: 'idealCycle', labelBn: 'আইডিয়াল সাইকেল', labelEn: 'Ideal Cycle Time', unit: 'min/pc', defaultValue: 0.48),
      CalcInput(key: 'total', labelBn: 'মোট পিস', labelEn: 'Total Pieces', defaultValue: 765),
      CalcInput(key: 'good', labelBn: 'ভালো পিস', labelEn: 'Good Pieces', defaultValue: 750),
    ],
    compute: (v, _) {
      final avail = IeFormulas.oeeAvailabilityPct(v['planned']!, v['downtime']!);
      final operating = v['planned']! - v['downtime']!;
      final perf = IeFormulas.oeePerformancePct(v['idealCycle']!, v['total']!, operating);
      final qual = IeFormulas.oeeQualityPct(v['good']!, v['total']!);
      return [
        r('অ্যাভেইলেবিলিটি', 'Availability', avail, '%'),
        r('পারফরম্যান্স', 'Performance', perf, '%'),
        r('কোয়ালিটি', 'Quality', qual, '%'),
        r('OEE', 'OEE', IeFormulas.oeePct(avail, perf, qual), '%'),
      ];
    },
  ),
  CalcDef(
    id: 'ie-fuel', category: 'ie',
    titleBn: 'ফুয়েল ও এমিশন', titleEn: 'Fuel & Emissions',
    formulaBn: 'মোট ফুয়েল = ব্যবহার/ঘণ্টা × ঘণ্টা  •  CO₂ (kg) = ফুয়েল × ফ্যাক্টর  •  ডিজেল 2.68 kg/L, প্রাকৃতিক গ্যাস 2.04 kg/m³ (DEFRA 2024)',
    formulaEn: 'Total Fuel = Use/hr × Hours  •  CO₂ (kg) = Fuel × Factor  •  Diesel 2.68 kg/L, natural gas 2.04 kg/m³ (DEFRA 2024)',
    hasMainResult: false,
    inputs: const [
      CalcInput(key: 'use', labelBn: 'ফুয়েল ব্যবহার/ঘণ্টা (L বা m³)', labelEn: 'Fuel Use per Hour (L or m³)', defaultValue: 10),
      CalcInput(key: 'hours', labelBn: 'চলার সময়', labelEn: 'Operating Time', unit: 'h', defaultValue: 8),
      CalcInput(key: 'factor', labelBn: 'এমিশন ফ্যাক্টর (kg CO₂/ইউনিট)', labelEn: 'Emission Factor (kg CO₂/unit)', defaultValue: 2.68),
      CalcInput(key: 'price', labelBn: 'ফুয়েল দাম', labelEn: 'Fuel Price', unit: 'per unit', defaultValue: 100),
    ],
    compute: (v, _) {
      final total = IeFormulas.fuelTotalUsed(v['use']!, v['hours']!);
      return [
        r('মোট ফুয়েল', 'Total Fuel Used', total, '', 0),
        r('মোট ফুয়েল কস্ট', 'Total Fuel Cost', IeFormulas.fuelTotalCost(total, v['price']!)),
        r('CO₂ এমিশন', 'CO₂ Emissions', IeFormulas.fuelCo2Kg(total, v['factor']!), 'kg'),
        r('CO₂ এমিশন/ঘণ্টা', 'CO₂ Emissions per Hour',
            IeFormulas.fuelCo2Kg(v['use']!, v['factor']!), 'kg'),
      ];
    },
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
  CategoryDef(id: 'finishing', titleBn: 'ফিনিশিং', titleEn: 'Finishing',
      descBn: 'শ্রিংকেজ, স্টেনটার, জিএসএম ও প্যাড পিক-আপ',
      descEn: 'Shrinkage, stenter, GSM and pad pick-up', icon: 'finishing'),
  CategoryDef(id: 'printing', titleBn: 'প্রিন্টিং', titleEn: 'Printing',
      descBn: 'পেস্ট, স্ক্রিন রিপিট ও প্রিন্ট প্রডাকশন',
      descEn: 'Paste, screen repeat and print production', icon: 'printing'),
  CategoryDef(id: 'spinning-prep', titleBn: 'স্পিনিং প্রিপ', titleEn: 'Spinning Prep',
      descBn: 'ব্লোরুম, কার্ডিং, ড্র ফ্রেম ও কম্বার',
      descEn: 'Blowroom, carding, draw frame and comber', icon: 'spinning-prep'),
  CategoryDef(id: 'weaving-prep', titleBn: 'উইভিং প্রিপ', titleEn: 'Weaving Prep',
      descBn: 'ওয়ার্পিং, সাইজিং ও ওয়াইন্ডিং',
      descEn: 'Warping, sizing and winding', icon: 'weaving-prep'),
  CategoryDef(id: 'ie', titleBn: 'আই.ই.', titleEn: 'IE',
      descBn: 'SMV, লাইন ব্যালেন্স, ম্যানপাওয়ার ও OEE',
      descEn: 'SMV, line balance, manpower and OEE', icon: 'ie'),
];

CalcDef? findCalculator(String id) {
  for (final c in allCalculators) {
    if (c.id == id) return c;
  }
  return null;
}

/// Live auto-calculation: parses the raw input strings and runs
/// [def.compute], or returns null when any required input is missing or
/// invalid. The calculator page calls this on every input change so
/// results appear as the user types — it never throws and never returns
/// stale results, so a cleared or half-typed field simply clears the
/// result strip instead of crashing or showing outdated numbers.
List<CalcResult>? tryCompute(CalcDef def, Map<String, String> raw) {
  final values = <String, double>{};
  for (final input in def.inputs) {
    final parsed = double.tryParse((raw[input.key] ?? '').trim());
    if (parsed == null) return null;
    values[input.key] = parsed;
  }
  // Bug 8: physical quantities are never negative — a negative input
  // is not computable, whatever the formula would say with it. The
  // shared helper judges the sign, so the rule matches the pages.
  if (raw.values.any(isNegativeNumber)) return null;
  try {
    return def.compute(values, {});
  } catch (_) {
    return null;
  }
}

List<CalcDef> calculatorsForCategory(String categoryId) =>
    allCalculators.where((c) => c.category == categoryId).toList();

/// Shared calculator search: matches the Bangla title, English title, or
/// id (case-insensitive). Used by both the Home tab search field and the
/// Search tab so the two never drift apart. Empty query returns no
/// results (the caller shows categories / guidance instead), unless a
/// [categoryId] filter is set — then an empty query returns every
/// calculator in that category (filter-only browsing).
///
/// UX Phase 1, item 5 — the match is a KEYWORD index, not just titles:
/// formula terms (GSM, TPI, SMV, OEE), units (kg, tex, Ne, %), the
/// category name/description (spinning, weaving, …) and Bangla keywords
/// (ওজন, উৎপাদন, কাউন্ট, …) all match, because they appear in the
/// calculator's titles, formula text, input labels/units or category
/// description. A query matches when it appears anywhere in that
/// haystack.
/// Bangla proper words the app writes as transliterations (and vice
/// versa): 'উৎপাদন' never appears in a title — the app writes
/// 'প্রডাকশন' — so a query is expanded with its synonyms before
/// matching. Same for 'খরচ' (the app writes 'কস্ট').
const Map<String, List<String>> _searchSynonyms = {
  'উৎপাদন': ['প্রডাকশন', 'production'],
  'প্রডাকশন': ['উৎপাদন', 'production'],
  'খরচ': ['কস্ট', 'cost'],
  'কস্ট': ['খরচ', 'cost'],
};

List<CalcDef> searchCalculators(String query, {String? categoryId}) {
  final q = query.trim().toLowerCase();
  Iterable<CalcDef> pool = allCalculators;
  if (categoryId != null) {
    pool = pool.where((c) => c.category == categoryId);
  }
  if (q.isEmpty) {
    return categoryId == null ? <CalcDef>[] : pool.toList();
  }
  final terms = {q, ...?_searchSynonyms[q]};
  return pool
      .where((c) => terms.any(_searchHaystack(c).contains))
      .toList();
}

/// The searchable text for one calculator: titles, id, category
/// (id + Bn/En title + Bn/En description), formula text and every input
/// (key, Bn/En label, unit). Built on the fly —
/// 67 calculators is small, and the registry never changes at runtime.
String _searchHaystack(CalcDef c) {
  final cat = categories.firstWhere((k) => k.id == c.category,
      orElse: () => categories.first);
  final parts = <String>[
    c.titleBn,
    c.titleEn,
    c.id,
    c.category,
    cat.titleBn,
    cat.titleEn,
    cat.descBn,
    cat.descEn,
    c.formulaBn,
    c.formulaEn,
    for (final i in c.inputs) ...[i.key, i.labelBn, i.labelEn, i.unit],
    // Special pages have no registry inputs, so their formula text
    // carries the keywords (sp-count: Tex/Denier/Nm/Ne).
  ];
  return parts.join(' ').toLowerCase();
}

/// Popular calculators for the Home dashboard: the user's most recently
/// used calculators first (from history, most recent first, deduplicated),
/// filled up to 4 with the curated evergreen picks. Never empty — the
/// curated list guarantees a full section on a fresh install.
const List<String> _curatedPopularIds = [
  'sp-count', // Yarn Count Converter
  'wv-gsm', // GSM & Cover Factor
  'gm-consumption', // Fabric Consumption & Marker
  'co-unit', // Unit Converter
];

/// Hand-picked cross-category links for the "Related calculators"
/// section (the user named these: Yarn Count ↔ Unit Converter ↔ GSM).
/// Same-category calculators fill the rest, up to [max].
const Map<String, List<String>> relatedCrossLinks = {
  'sp-count': ['co-unit', 'wv-gsm'],
  'wv-gsm': ['sp-count', 'co-unit'],
  'co-unit': ['sp-count', 'wv-gsm'],
  'sp-sample-count': ['sp-count', 'tt-sample-gsm'],
  'tt-sample-gsm': ['sp-sample-count', 'wv-gsm'],
  // Garments costing + SMV: SMV breakdown ↔ single-op SMV ↔
  // salary-derived CM ↔ FOB; T-shirt fabric ↔ marker consumption ↔
  // fabric costing. Line efficiency / target / manpower are NOT
  // duplicated — they are reached through the same-category fill.
  'gm-smv-ops': ['ie-smv', 'gm-cm-salary', 'gm-fob'],
  'ie-smv': ['gm-smv-ops', 'gm-cm-salary'],
  'gm-cm-salary': ['gm-smv-ops', 'ie-smv', 'gm-fob'],
  'gm-fob': ['gm-cm-salary', 'gm-smv-ops', 'gm-fabric-tshirt'],
  'gm-fabric-tshirt': ['gm-consumption', 'gm-fabric-cost'],
  'gm-consumption': ['gm-fabric-tshirt', 'gm-fabric-cost'],
  'gm-fabric-cost': ['gm-fabric-tshirt', 'gm-consumption'],
};

List<CalcDef> relatedCalculators(String calcId, {int max = 4}) {
  final def = findCalculator(calcId);
  if (def == null) return [];
  final out = <CalcDef>[];
  final seen = <String>{calcId};
  void addId(String id) {
    if (out.length >= max || !seen.add(id)) return;
    final calc = findCalculator(id);
    if (calc != null) out.add(calc);
  }

  for (final id in relatedCrossLinks[calcId] ?? const []) {
    addId(id);
  }
  for (final c in calculatorsForCategory(def.category)) {
    addId(c.id);
    if (out.length >= max) break;
  }
  return out;
}

List<CalcDef> popularCalculators(List<String> historyCalcIds) {
  final seen = <String>{};
  final out = <CalcDef>[];
  void addId(String id) {
    if (seen.contains(id)) return;
    final calc = findCalculator(id);
    if (calc == null) return;
    seen.add(id);
    out.add(calc);
  }

  for (final id in historyCalcIds) {
    addId(id);
    if (out.length >= 4) return out;
  }
  for (final id in _curatedPopularIds) {
    addId(id);
    if (out.length >= 4) break;
  }
  return out;
}
