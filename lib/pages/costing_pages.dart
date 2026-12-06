import 'package:expressive_m3/expressive_m3.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../core/calculators.dart';
import '../core/costing.dart';
import '../core/feedback.dart';
import '../core/localization.dart';
import '../core/providers.dart';
import '../core/share_text.dart';
import '../widgets/widgets.dart';

/// One editable operation row on the SMV breakdown page: a name plus
/// the three time-study numbers. The controllers live on the row so a
/// row can be added or removed without disturbing the others.
class _SmvOpRow {
  _SmvOpRow({required String name, required String observed, required String rating, required String allowance})
      : name = TextEditingController(text: name),
        observed = TextEditingController(text: observed),
        rating = TextEditingController(text: rating),
        allowance = TextEditingController(text: allowance);
  final TextEditingController name;
  final TextEditingController observed;
  final TextEditingController rating;
  final TextEditingController allowance;

  void dispose() {
    name.dispose();
    observed.dispose();
    rating.dispose();
    allowance.dispose();
  }

  /// The operation this row describes, or null when a number does not
  /// parse or the engine rejects it (observed/rating ≤ 0, allowance < 0).
  SmvOperation? get operation {
    final obs = double.tryParse(observed.text.trim());
    final rate = double.tryParse(rating.text.trim());
    final allow = double.tryParse(allowance.text.trim());
    if (obs == null || rate == null || allow == null) return null;
    try {
      final op = SmvOperation(
        name: name.text.trim().isEmpty ? '—' : name.text.trim(),
        observedMin: obs,
        ratingPct: rate,
        allowancePct: allow,
      );
      // Force the SMV getters now: they throw on invalid values, and
      // this getter must return null for those rows instead.
      op.smvMin;
      return op;
    } catch (_) {
      return null;
    }
  }

  Map<String, String> toInputs(int i) => {
        'op${i}_name': name.text.trim(),
        'op${i}_observed': observed.text.trim(),
        'op${i}_rating': rating.text.trim(),
        'op${i}_allowance': allowance.text.trim(),
      };
}

/// SMV breakdown page (custom page for the `gm-smv-ops` calculator):
/// a dynamic list of sewing operations — add/remove rows, each with a
/// name, observed minutes, performance rating % and allowance % — with
/// the garment SMV total and the bottleneck operation highlighted.
///
/// Layout follows the AQL page: results first, then the input card,
/// then Save/Reset, related calculators, and the formula card last.
/// Results are derived in [build] from the controllers, so every
/// keystroke recomputes live and a decimals change reformats them.
class SmvBreakdownPage extends ConsumerStatefulWidget {
  const SmvBreakdownPage({super.key, this.initialInputs});

  /// Input values to prefill (from a tapped history entry, encoded as
  /// op{i}_name / op{i}_observed / op{i}_rating / op{i}_allowance).
  final Map<String, String>? initialInputs;

  @override
  ConsumerState<SmvBreakdownPage> createState() => _SmvBreakdownPageState();
}

class _SmvBreakdownPageState extends ConsumerState<SmvBreakdownPage> {
  late List<_SmvOpRow> _ops;

  final _formulaKey = GlobalKey<FormulaBoxState>();

  List<_SmvOpRow> _defaultOps() => [
        _SmvOpRow(name: 'Shoulder join', observed: '0.8', rating: '100', allowance: '10'),
        _SmvOpRow(name: 'Side seam', observed: '1.2', rating: '100', allowance: '10'),
        _SmvOpRow(name: 'Bottom hem', observed: '0.9', rating: '100', allowance: '10'),
      ];

  @override
  void initState() {
    super.initState();
    _ops = _defaultOps();
    // Restored history inputs win over the defaults.
    final restored = widget.initialInputs;
    if (restored != null && restored.keys.any((k) => k.startsWith('op0_'))) {
      final rows = <_SmvOpRow>[];
      for (var i = 0; restored.containsKey('op${i}_name'); i++) {
        rows.add(_SmvOpRow(
          name: restored['op${i}_name'] ?? '',
          observed: restored['op${i}_observed'] ?? '',
          rating: restored['op${i}_rating'] ?? '',
          allowance: restored['op${i}_allowance'] ?? '',
        ));
      }
      if (rows.isNotEmpty) {
        for (final row in _ops) {
          row.dispose();
        }
        _ops = rows;
      }
    }
  }

  @override
  void dispose() {
    for (final row in _ops) {
      row.dispose();
    }
    super.dispose();
  }

  void _showFormula() {
    _formulaKey.currentState?.expand();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _formulaKey.currentContext;
      if (ctx != null && mounted) {
        Scrollable.ensureVisible(ctx,
            duration: const Duration(milliseconds: 300), alignment: 0.0);
      }
    });
  }

  /// The valid operations right now, in row order.
  List<SmvOperation> get _validOps =>
      [for (final row in _ops) row.operation].whereType<SmvOperation>().toList();

  bool get _hasInvalidRow => _ops.any((row) => row.operation == null);

  void _share(bool isBn, List<SmvOperation> ops, double total, SmvOperation? bottleneck) {
    final def = findCalculator('gm-smv-ops')!;
    final text = buildShareText(
      title: def.title(isBn),
      inputs: [
        for (final op in ops)
          (op.name,
              '${formatDecimal(op.observedMin)} min • ${formatDecimal(op.ratingPct)}% • ${formatDecimal(op.allowancePct)}%'),
      ],
      results: [
        (isBn ? 'পোশাকের SMV' : 'Garment SMV', '${formatDecimal(total)} min'),
        if (bottleneck != null)
          (isBn ? 'বোতলনেক অপারেশন' : 'Bottleneck Operation',
              '${bottleneck.name} (${formatDecimal(bottleneck.smvMin)} min)'),
      ],
      formula: def.formula(isBn),
      isBn: isBn,
    );
    SharePlus.instance
        .share(ShareParams(text: text, subject: def.title(isBn)))
        .then((_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('shared', isBn))),
        );
      }
    });
  }

  void _saveHistory(bool isBn, List<SmvOperation> ops, double total, SmvOperation? bottleneck) {
    final def = findCalculator('gm-smv-ops')!;
    final prefs = ref.read(sharedPrefsProvider);
    final inputs = <String, String>{};
    for (var i = 0; i < _ops.length; i++) {
      inputs.addAll(_ops[i].toInputs(i));
    }
    ref.read(historyProvider.notifier).add(
          HistoryEntry(
            calcId: 'gm-smv-ops',
            title: def.title(isBn),
            summary:
                '${isBn ? 'পোশাকের SMV' : 'Garment SMV'} ${formatDecimal(total)} min • ${ops.length} ${isBn ? 'অপারেশন' : 'ops'}${bottleneck == null ? '' : ' • ${isBn ? 'বোতলনেক' : 'Bottleneck'}: ${bottleneck.name}'}',
            at: DateTime.now(),
            inputs: inputs,
          ),
          prefs,
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(tr('savedToHistory', isBn))),
    );
  }

  void _reset() {
    for (final row in _ops) {
      row.dispose();
    }
    setState(() => _ops = _defaultOps());
  }

  @override
  Widget build(BuildContext context) {
    final isBn = ref.watch(isBnProvider);
    final prefs = ref.read(sharedPrefsProvider);
    final decimals = ref.watch(decimalsProvider);
    setResultDecimals(decimals);
    final isFav = ref.watch(favoritesProvider).contains('gm-smv-ops');
    final def = findCalculator('gm-smv-ops')!;
    final ops = _validOps;
    final total = ops.isEmpty ? null : garmentSmv(ops);
    final bottleneck = ops.isEmpty ? null : bottleneckOperation(ops);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 4,
        title: Text(def.title(isBn)),
        actions: [
          FavoriteStarButton(
            isFavorite: isFav,
            isBn: isBn,
            onPressed: () {
              ref.read(favoritesProvider.notifier).toggle('gm-smv-ops', prefs);
              showFavoriteSnackBar(context, isBn, !isFav);
            },
          ),
          CalculatorMenu(
            isBn: isBn,
            shareEnabled: total != null,
            onShare: () {
              if (total != null) _share(isBn, ops, total, bottleneck);
            },
            onShowFormula: _showFormula,
            onReportError: () => openFeedback(
              context,
              isBn: isBn,
              calculatorName: def.title(isBn),
              details: ops
                  .map((op) =>
                      '${op.name}: ${op.observedMin} min, ${op.ratingPct}%, ${op.allowancePct}%')
                  .join(' • '),
            ),
            decimals: decimals,
            onDecimalsSelected: (d) async {
              setResultDecimals(d);
              await ref
                  .read(decimalsProvider.notifier)
                  .set(d, ref.read(sharedPrefsProvider));
            },
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
            responsiveHPad(context), 12, responsiveHPad(context), 24),
        children: [
          // (1) Results FIRST: garment SMV, bottleneck, per-op SMVs.
          if (total != null) ...[
            ResultCard(
              isBn: isBn,
              onCopy: (_) => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(tr('copied', isBn)))),
              onShare: () => _share(isBn, ops, total, bottleneck),
              results: [
                r('পোশাকের SMV', 'Garment SMV', total, 'min'),
                if (bottleneck != null)
                  rt('বোতলনেক অপারেশন', 'Bottleneck Operation',
                      '${bottleneck.name} — ${formatDecimal(bottleneck.smvMin)} min'),
                for (final op in ops)
                  r(op.name, op.name, op.smvMin, 'min'),
              ],
            ),
            const SizedBox(height: 8),
            if (bottleneck != null)
              Text(
                isBn
                    ? '⚠️ ${bottleneck.name} সবচেয়ে ধীর অপারেশন — এটিই লাইনের গতি ঠিক করে।'
                    : '⚠️ ${bottleneck.name} is the slowest operation — it sets the pace of the line.',
                style: const TextStyle(fontSize: 13, height: 1.4),
              ),
            const SizedBox(height: 16),
          ] else ...[
            Text(
              isBn
                  ? 'অন্তত একটি অপারেশন যোগ করুন — নাম, পর্যবেক্ষিত সময়, রেটিং ও ভাতা দিন।'
                  : 'Add at least one operation — name, observed time, rating and allowance.',
              style: const TextStyle(fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: 16),
          ],
          if (_hasInvalidRow) ...[
            Text(
              isBn
                  ? 'অসম্পূর্ণ বা ভুল সারি মোটে ধরা হয়নি।'
                  : 'Incomplete or invalid rows are excluded from the total.',
              style: TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: Theme.of(context).colorScheme.error),
            ),
            const SizedBox(height: 16),
          ],
          // (2) Operation rows.
          CalculateCard(
            title: isBn ? 'অপারেশনসমূহ' : 'Operations',
            children: [
              for (var i = 0; i < _ops.length; i++) ...[
                _OperationRowCard(
                  row: _ops[i],
                  index: i,
                  isBn: isBn,
                  canRemove: _ops.length > 1,
                  onChanged: () => setState(() {}),
                  onRemove: () {
                    setState(() {
                      _ops[i].dispose();
                      _ops.removeAt(i);
                    });
                  },
                ),
                if (i < _ops.length - 1) const SizedBox(height: 12),
              ],
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => setState(() => _ops.add(_SmvOpRow(
                    name: '', observed: '', rating: '100', allowance: '10'))),
                icon: const Icon(Icons.add, size: 18),
                label: Text(isBn ? 'অপারেশন যোগ করুন' : 'Add operation'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: PressableScale(
                  child: FilledButton.tonalIcon(
                      onPressed: total == null
                          ? null
                          : () => _saveHistory(isBn, ops, total, bottleneck),
                      icon: const Icon(Icons.history, size: 18),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 16),
                      ),
                      label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(tr('saveToHistory', isBn)))),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: _reset,
                child: Text(tr('reset', isBn)),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // (3) Related calculators + the Cost Sheet page.
          RelatedCalculators(
            currentId: 'gm-smv-ops',
            isBn: isBn,
            onTap: (id) => context.push('/calc/$id'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => context.push('/cost-sheet'),
            icon: const Icon(Icons.receipt_long, size: 18),
            label: Text(isBn ? 'FOB কস্ট শিট খুলুন' : 'Open FOB Cost Sheet'),
          ),
          const SizedBox(height: 24),
          // (4) Formula LAST.
          FormulaBox(
            key: _formulaKey,
            lines: def.formulaLines(isBn),
            note: def.formulaNote(isBn).isEmpty ? null : def.formulaNote(isBn),
            isBn: isBn,
          ),
          const SizedBox(height: 16),
          ReportErrorButton(
            calculatorName: def.title(isBn),
            isBn: isBn,
            details: ops
                .map((op) =>
                    '${op.name}: ${op.observedMin} min, ${op.ratingPct}%, ${op.allowancePct}%')
                .join(' • '),
          ),
        ],
      ),
    );
  }
}

/// One operation row: name field, observed / rating / allowance
/// fields stacked (full-width, like every other calculator page —
/// three-across would overflow at 320dp), and a delete button.
class _OperationRowCard extends StatelessWidget {
  const _OperationRowCard({
    required this.row,
    required this.index,
    required this.isBn,
    required this.canRemove,
    required this.onChanged,
    required this.onRemove,
  });
  final _SmvOpRow row;
  final int index;
  final bool isBn;
  final bool canRemove;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isBn ? 'অপারেশন ${index + 1}' : 'Operation ${index + 1}',
                  style:
                      const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
              if (canRemove)
                IconButton(
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline, size: 20),
                  tooltip: isBn ? 'বাদ দিন' : 'Remove',
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          TextField(
            controller: row.name,
            onChanged: (_) => onChanged(),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              labelText: isBn ? 'অপারেশনের নাম' : 'Operation name',
              labelStyle: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface),
            ),
          ),
          const SizedBox(height: 10),
          NumField(
            label: isBn ? 'পর্যবেক্ষিত সময়' : 'Observed Time',
            controller: row.observed,
            unit: 'min',
            onChanged: (_) => onChanged(),
          ),
          const SizedBox(height: 10),
          NumField(
            label: isBn ? 'পারফরম্যান্স রেটিং' : 'Performance Rating',
            controller: row.rating,
            unit: '%',
            onChanged: (_) => onChanged(),
          ),
          const SizedBox(height: 10),
          NumField(
            label: isBn ? 'ভাতা' : 'Allowance',
            controller: row.allowance,
            unit: '%',
            onChanged: (_) => onChanged(),
          ),
        ],
      ),
    );
  }
}

// ─── FOB Cost Sheet ─────────────────────────────────────────────────────────

/// FOB Cost Sheet page: the six cost lines of a garment cost sheet
/// (fabric, trims, CM, washing, testing, overhead) plus profit % and
/// commission %, with FOB per piece and per dozen.
///
/// This is the editable line-item companion to the `gm-fob`
/// calculator (same inputs, same sequential profit-then-commission
/// convention). Saving to history uses calcId `gm-fob` with the same
/// input keys, so tapping the history entry reopens the FOB
/// calculator with these exact values.
class CostSheetPage extends ConsumerStatefulWidget {
  const CostSheetPage({super.key, this.initialInputs});

  /// Input values to prefill (from a tapped history entry, or from the
  /// FOB calculator's inputs — same keys).
  final Map<String, String>? initialInputs;

  @override
  ConsumerState<CostSheetPage> createState() => _CostSheetPageState();
}

class _CostSheetPageState extends ConsumerState<CostSheetPage> {
  late final TextEditingController _fabric;
  late final TextEditingController _trims;
  late final TextEditingController _cm;
  late final TextEditingController _washing;
  late final TextEditingController _testing;
  late final TextEditingController _overhead;
  late final TextEditingController _profit;
  late final TextEditingController _commission;

  final _formulaKey = GlobalKey<FormulaBoxState>();

  @override
  void initState() {
    super.initState();
    final restored = widget.initialInputs;
    String v(String key, String fallback) => restored?[key] ?? fallback;
    _fabric = TextEditingController(text: v('fabric', '200'));
    _trims = TextEditingController(text: v('trims', '30'));
    _cm = TextEditingController(text: v('cm', '22'));
    _washing = TextEditingController(text: v('washing', '15'));
    _testing = TextEditingController(text: v('testing', '5'));
    _overhead = TextEditingController(text: v('overhead', '10'));
    _profit = TextEditingController(text: v('profit', '10'));
    _commission = TextEditingController(text: v('commission', '5'));
  }

  @override
  void dispose() {
    _fabric.dispose();
    _trims.dispose();
    _cm.dispose();
    _washing.dispose();
    _testing.dispose();
    _overhead.dispose();
    _profit.dispose();
    _commission.dispose();
    super.dispose();
  }

  void _showFormula() {
    _formulaKey.currentState?.expand();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _formulaKey.currentContext;
      if (ctx != null && mounted) {
        Scrollable.ensureVisible(ctx,
            duration: const Duration(milliseconds: 300), alignment: 0.0);
      }
    });
  }

  /// The FOB input from the fields, or null when a field does not
  /// parse (or a cost is negative — the engine throws, like the
  /// generic page's tryCompute returning null).
  FobInput? get _fobInput {
    final values = <double?>[
      double.tryParse(_fabric.text.trim()),
      double.tryParse(_trims.text.trim()),
      double.tryParse(_cm.text.trim()),
      double.tryParse(_washing.text.trim()),
      double.tryParse(_testing.text.trim()),
      double.tryParse(_overhead.text.trim()),
      double.tryParse(_profit.text.trim()),
      double.tryParse(_commission.text.trim()),
    ];
    if (values.any((v) => v == null)) return null;
    try {
      final fob = FobInput(
        fabricCost: values[0]!,
        trimsCost: values[1]!,
        cmCost: values[2]!,
        washingCost: values[3]!,
        testingCost: values[4]!,
        overheadCost: values[5]!,
        profitPct: values[6]!,
        commissionPct: values[7]!,
      );
      // Force the validation getters now, so a negative cost or
      // percentage clears the result instead of crashing the build.
      fob.totalCost;
      fob.fobPerPiece;
      return fob;
    } catch (_) {
      return null;
    }
  }

  Map<String, String> get _inputs => {
        'fabric': _fabric.text.trim(),
        'trims': _trims.text.trim(),
        'cm': _cm.text.trim(),
        'washing': _washing.text.trim(),
        'testing': _testing.text.trim(),
        'overhead': _overhead.text.trim(),
        'profit': _profit.text.trim(),
        'commission': _commission.text.trim(),
      };

  void _share(bool isBn, FobInput fob) {
    final def = findCalculator('gm-fob')!;
    final text = buildShareText(
      title: isBn ? 'FOB কস্ট শিট' : 'FOB Cost Sheet',
      inputs: [
        (isBn ? 'ফ্যাব্রিক খরচ' : 'Fabric Cost', _fabric.text.trim()),
        (isBn ? 'ট্রিমস খরচ' : 'Trims Cost', _trims.text.trim()),
        (isBn ? 'CM খরচ' : 'CM Cost', _cm.text.trim()),
        (isBn ? 'ওয়াশিং খরচ' : 'Washing Cost', _washing.text.trim()),
        (isBn ? 'টেস্টিং খরচ' : 'Testing Cost', _testing.text.trim()),
        (isBn ? 'ওভারহেড খরচ' : 'Overhead Cost', _overhead.text.trim()),
        (isBn ? 'লাভ' : 'Profit', '${_profit.text.trim()}%'),
        (isBn ? 'কমিশন' : 'Commission', '${_commission.text.trim()}%'),
      ],
      results: [
        (isBn ? 'মোট খরচ' : 'Total Cost', formatDecimal(fob.totalCost)),
        (isBn ? 'FOB প্রতি পিস' : 'FOB per Piece',
            formatDecimal(fob.fobPerPiece)),
        (isBn ? 'FOB প্রতি ডজন' : 'FOB per Dozen',
            formatDecimal(fobPerDozen(fob.fobPerPiece))),
      ],
      formula: def.formula(isBn),
      isBn: isBn,
    );
    SharePlus.instance
        .share(ShareParams(
            text: text,
            subject: isBn ? 'FOB কস্ট শিট' : 'FOB Cost Sheet'))
        .then((_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('shared', isBn))),
        );
      }
    });
  }

  void _saveHistory(bool isBn, FobInput fob) {
    final def = findCalculator('gm-fob')!;
    final prefs = ref.read(sharedPrefsProvider);
    ref.read(historyProvider.notifier).add(
          HistoryEntry(
            calcId: 'gm-fob',
            title: def.title(isBn),
            summary:
                'FOB ${formatDecimal(fob.fobPerPiece)}/pc • ${isBn ? 'মোট' : 'Total'} ${formatDecimal(fob.totalCost)} • ${isBn ? 'লাভ' : 'Profit'} ${_profit.text.trim()}% • ${isBn ? 'কমিশন' : 'Commission'} ${_commission.text.trim()}%',
            at: DateTime.now(),
            inputs: _inputs,
          ),
          prefs,
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(tr('savedToHistory', isBn))),
    );
  }

  void _reset() {
    setState(() {
      _fabric.text = '200';
      _trims.text = '30';
      _cm.text = '22';
      _washing.text = '15';
      _testing.text = '5';
      _overhead.text = '10';
      _profit.text = '10';
      _commission.text = '5';
    });
  }

  @override
  Widget build(BuildContext context) {
    final isBn = ref.watch(isBnProvider);
    final prefs = ref.read(sharedPrefsProvider);
    final decimals = ref.watch(decimalsProvider);
    setResultDecimals(decimals);
    final isFav = ref.watch(favoritesProvider).contains('gm-fob');
    final def = findCalculator('gm-fob')!;
    final fob = _fobInput;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 4,
        title: Text(isBn ? 'FOB কস্ট শিট' : 'FOB Cost Sheet'),
        actions: [
          FavoriteStarButton(
            isFavorite: isFav,
            isBn: isBn,
            onPressed: () {
              ref.read(favoritesProvider.notifier).toggle('gm-fob', prefs);
              showFavoriteSnackBar(context, isBn, !isFav);
            },
          ),
          CalculatorMenu(
            isBn: isBn,
            shareEnabled: fob != null,
            onShare: () {
              if (fob != null) _share(isBn, fob);
            },
            onShowFormula: _showFormula,
            onReportError: () => openFeedback(
              context,
              isBn: isBn,
              calculatorName: isBn ? 'FOB কস্ট শিট' : 'FOB Cost Sheet',
              details: _inputs.entries
                  .map((e) => '${e.key}: ${e.value}')
                  .join(', '),
            ),
            decimals: decimals,
            onDecimalsSelected: (d) async {
              setResultDecimals(d);
              await ref
                  .read(decimalsProvider.notifier)
                  .set(d, ref.read(sharedPrefsProvider));
            },
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
            responsiveHPad(context), 12, responsiveHPad(context), 24),
        children: [
          // (1) Results FIRST.
          if (fob != null) ...[
            ResultCard(
              isBn: isBn,
              onCopy: (_) => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(tr('copied', isBn)))),
              onShare: () => _share(isBn, fob),
              results: [
                r('মোট খরচ', 'Total Cost', fob.totalCost),
                r('FOB প্রতি পিস', 'FOB per Piece', fob.fobPerPiece),
                r('FOB প্রতি ডজন', 'FOB per Dozen',
                    fobPerDozen(fob.fobPerPiece)),
              ],
            ),
            const SizedBox(height: 16),
          ] else ...[
            Text(
              isBn
                  ? 'সব খরচের ঘরে সংখ্যা দিন — ফলাফল এখানে দেখাবে।'
                  : 'Enter a number in every cost field — the result shows here.',
              style: const TextStyle(fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: 16),
          ],
          // (2) Cost lines.
          CalculateCard(
            title: isBn ? 'খরচের লাইন' : 'Cost Lines',
            children: [
              NumField(
                  label: isBn ? 'ফ্যাব্রিক খরচ' : 'Fabric Cost',
                  controller: _fabric,
                  onChanged: (_) => setState(() {})),
              const SizedBox(height: 10),
              NumField(
                  label: isBn ? 'ট্রিমস খরচ' : 'Trims Cost',
                  controller: _trims,
                  onChanged: (_) => setState(() {})),
              const SizedBox(height: 10),
              NumField(
                  label: isBn ? 'CM খরচ' : 'CM Cost',
                  controller: _cm,
                  onChanged: (_) => setState(() {})),
              const SizedBox(height: 10),
              NumField(
                  label: isBn ? 'ওয়াশিং খরচ' : 'Washing Cost',
                  controller: _washing,
                  onChanged: (_) => setState(() {})),
              const SizedBox(height: 10),
              NumField(
                  label: isBn ? 'টেস্টিং খরচ' : 'Testing Cost',
                  controller: _testing,
                  onChanged: (_) => setState(() {})),
              const SizedBox(height: 10),
              NumField(
                  label: isBn ? 'ওভারহেড খরচ' : 'Overhead Cost',
                  controller: _overhead,
                  onChanged: (_) => setState(() {})),
              const SizedBox(height: 10),
              NumField(
                  label: isBn ? 'লাভ' : 'Profit',
                  controller: _profit,
                  unit: '%',
                  onChanged: (_) => setState(() {})),
              const SizedBox(height: 10),
              NumField(
                  label: isBn ? 'কমিশন' : 'Commission',
                  controller: _commission,
                  unit: '%',
                  onChanged: (_) => setState(() {})),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: PressableScale(
                  child: FilledButton.tonalIcon(
                      onPressed:
                          fob == null ? null : () => _saveHistory(isBn, fob),
                      icon: const Icon(Icons.history, size: 18),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 16),
                      ),
                      label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(tr('saveToHistory', isBn)))),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: _reset,
                child: Text(tr('reset', isBn)),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // (3) Related calculators + the SMV breakdown page.
          RelatedCalculators(
            currentId: 'gm-fob',
            isBn: isBn,
            onTap: (id) => context.push('/calc/$id'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => context.push('/smv-ops'),
            icon: const Icon(Icons.list_alt, size: 18),
            label: Text(
                isBn ? 'SMV ব্রেকডাউন খুলুন' : 'Open SMV Breakdown'),
          ),
          const SizedBox(height: 24),
          // (4) Formula LAST.
          FormulaBox(
            key: _formulaKey,
            lines: def.formulaLines(isBn),
            note: def.formulaNote(isBn).isEmpty ? null : def.formulaNote(isBn),
            isBn: isBn,
          ),
          const SizedBox(height: 16),
          ReportErrorButton(
            calculatorName: isBn ? 'FOB কস্ট শিট' : 'FOB Cost Sheet',
            isBn: isBn,
            details: _inputs.entries
                .map((e) => '${e.key}: ${e.value}')
                .join(', '),
          ),
        ],
      ),
    );
  }
}
