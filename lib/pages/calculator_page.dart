import 'dart:async';

import 'package:expressive_m3/expressive_m3.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../core/aql.dart';
import '../core/calculators.dart';
import '../core/feedback.dart';
import '../core/formulas.dart';
import '../core/localization.dart';
import '../core/providers.dart';
import '../core/share_text.dart';
import '../widgets/widgets.dart';

/// Generic calculator page: renders any [CalcDef] — inputs, formula,
/// Calculate button, result card (with copy) and history saving.
/// Special ids route to [CountConverterPage], [AqlPage] and [UnitConverterPage].
class CalculatorPage extends ConsumerStatefulWidget {
  const CalculatorPage({super.key, required this.calcId, this.initialInputs});
  final String calcId;

  /// Input values to prefill (from a tapped history entry). Null means
  /// the calculator opens with its defaults.
  final Map<String, String>? initialInputs;

  @override
  ConsumerState<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends ConsumerState<CalculatorPage> {
  final Map<String, TextEditingController> _controllers = {};
  List<CalcResult>? _results;

  /// Which invalid-input error to show, if any: 'invalidInput' (a field
  /// has text but is not a number) or 'notComputable' (every field parses
  /// but the formula cannot produce a value — e.g. divide by zero).
  /// Null while the user is still typing (missing inputs show the hint).
  String? _errorKey;
  // Live auto-calculation: every keystroke (or clear) schedules a
  // debounced recompute so results appear as the user types.
  Timer? _liveTimer;
  CalcDef? _liveDef;

  @override
  void initState() {
    super.initState();
    // Calculators whose inputs ship with defaults show their results
    // immediately — no Calculate tap needed on first open.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final def = findCalculator(widget.calcId);
      if (def != null && def.special.isEmpty) {
        _liveDef = def;
        _runLive();
      }
    });
  }

  @override
  void dispose() {
    _liveTimer?.cancel();
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerFor(CalcInput input) =>
      _controllers.putIfAbsent(input.key, () {
        // Restored history inputs win over the shipped defaults.
        final restored = widget.initialInputs?[input.key];
        final c = TextEditingController(
            text: restored ??
                (input.defaultValue == null
                    ? ''
                    : _trimNum(input.defaultValue!)));
        // A controller listener (not onChanged) also fires when the text
        // is set programmatically — Reset and the field's clear (X) button
        // — so live results stay in sync in every case.
        c.addListener(_scheduleLive);
        return c;
      });

  /// Debounced live recompute (~250 ms): typing feels instant, but a
  /// fast typist only triggers one calculation per pause.
  void _scheduleLive() {
    _liveTimer?.cancel();
    _liveTimer = Timer(const Duration(milliseconds: 250), _runLive);
  }

  /// Silent live recompute: valid inputs → fresh results; missing or
  /// invalid input → results clear (the hint shows instead). Never
  /// touches history and never shows a snackbar — that stays the
  /// Calculate button's job, so typing does not spam history.
  /// When every field has text but the values cannot be calculated
  /// (a field is not a number, or the formula fails / divides by zero),
  /// [_errorKey] is set so the page shows a clear Bangla message
  /// instead of the hint.
  void _runLive() {
    final def = _liveDef;
    if (def == null || !mounted) return;
    final raw = {
      for (final input in def.inputs) input.key: _controllerFor(input).text,
    };
    final results = tryCompute(def, raw);
    final error = _errorFor(def, raw, results);
    if (!mounted) return;
    setState(() {
      _results = error == null ? results : null;
      _errorKey = error;
    });
  }

  /// Classifies an uncomputable state. Null means "fine or still typing":
  /// missing inputs are not an error — the user is mid-typing.
  String? _errorFor(
      CalcDef def, Map<String, String> raw, List<CalcResult>? results) {
    if (raw.values.any((t) => t.trim().isEmpty)) return null;
    if (raw.values.any((t) => double.tryParse(t.trim()) == null)) {
      return 'invalidInput';
    }
    if (results == null || results.any((r) => r.value == '—')) {
      return 'notComputable';
    }
    return null;
  }

  static String _trimNum(double v) {
    final s = v.toStringAsFixed(4);
    return s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }

  void _calculate(CalcDef def, bool isBn) {
    final raw = {
      for (final input in def.inputs) input.key: _controllerFor(input).text,
    };
    final results = tryCompute(def, raw);
    final error = _errorFor(def, raw, results);
    if (results == null || error != null) {
      // Invalid values: a clear Bangla message, not the generic hint.
      // Missing values: point at the first one, as before.
      if (error != null) {
        setState(() => _errorKey = error);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr(error, isBn))),
        );
        return;
      }
      for (final input in def.inputs) {
        if (double.tryParse(_controllerFor(input).text.trim()) == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content:
                    Text('${input.label(isBn)}: ${tr('enterValue', isBn)}')),
          );
          return;
        }
      }
      return;
    }
    setState(() {
      _results = results;
      _errorKey = null;
    });
    final prefs = ref.read(sharedPrefsProvider);
    ref.read(historyProvider.notifier).add(
          HistoryEntry(
            calcId: def.id,
            title: def.title(isBn),
            summary: results
                .map((r) => '${r.label(isBn)}: ${r.value} ${r.unit}')
                .join(' • '),
            at: DateTime.now(),
            // Saved WITH the inputs so tapping the entry reopens the
            // calculator with the same values prefilled.
            inputs: raw,
          ),
          prefs,
        );
    // Peak-end feedback: confirm the calculation was saved to history.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(tr('savedToHistory', isBn))),
    );
  }

  /// Opens the system share sheet with the current calculation:
  /// calculator name, inputs, results, formula, and TexCalc as source.
  /// Plain-text share — no extra Android manifest config is needed.
  Future<void> _shareResults(CalcDef def, bool isBn) async {
    if (_results == null) return;
    final text = buildShareText(
      title: def.title(isBn),
      inputs: [
        for (final input in def.inputs)
          (
            input.label(isBn),
            '${_controllerFor(input).text.trim()}${input.unit.isNotEmpty ? ' ${input.unit}' : ''}',
          ),
      ],
      results: [
        for (final r in _results!)
          (r.label(isBn), '${r.value}${r.unit.isNotEmpty ? ' ${r.unit}' : ''}'),
      ],
      formula: def.formula(isBn),
      isBn: isBn,
    );
    await SharePlus.instance
        .share(ShareParams(text: text, subject: def.title(isBn)));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(tr('shared', isBn))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isBn = ref.watch(isBnProvider);
    final def = findCalculator(widget.calcId);
    if (def == null) {
      return Scaffold(
          appBar: AppBar(), body: Center(child: Text(tr('noResults', isBn))));
    }
    if (def.special == 'count') {
      return CountConverterPage(initialInputs: widget.initialInputs);
    }
    if (def.special == 'aql') {
      return AqlPage(initialInputs: widget.initialInputs);
    }
    if (def.special == 'unit') return const UnitConverterPage();
    // The generic page's live calculation targets this definition.
    _liveDef = def;

    final prefs = ref.read(sharedPrefsProvider);
    final isFav = ref.watch(favoritesProvider).contains(def.id);
    final cat = categories.firstWhere((k) => k.id == def.category,
        orElse: () => categories.first);
    final accent = categoryColor(
        def.category, Theme.of(context).brightness == Brightness.dark);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(def.title(isBn)),
        actions: [
          // Star: at least a 48×48 tap target, 26dp icon. BOTH states are
          // SOLID filled stars (round 3): favourited is solid cobalt,
          // unfavourited is a filled mid-tone (same language as the Home
          // tiles).
          IconButton(
            tooltip: isBn ? 'প্রিয়' : 'Favourite',
            style: IconButton.styleFrom(
                minimumSize: const Size(48, 48), padding: EdgeInsets.zero),
            icon: Icon(Icons.star,
                size: 26,
                color: isFav ? scheme.primary : scheme.onSurfaceVariant),
            onPressed: () {
              ref.read(favoritesProvider.notifier).toggle(def.id, prefs);
              showFavoriteSnackBar(context, isBn, !isFav);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              children: [
                // Premium category chip.
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(categoryIcon(def.category),
                            size: 15, color: accent),
                        const SizedBox(width: 6),
                        Text(cat.title(isBn),
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: accent)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FormulaBox(text: def.formula(isBn)),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Container(
                        width: 4,
                        height: 18,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          borderRadius: BorderRadius.circular(2),
                        )),
                    const SizedBox(width: 8),
                    Text(tr('inputs', isBn),
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 16),
                for (final input in def.inputs) ...[
                  NumField(
                      label: input.label(isBn),
                      controller: _controllerFor(input),
                      unit: input.unit),
                  const SizedBox(height: 12),
                ],
                if (_results != null) ...[
                  const SizedBox(height: 8),
                  ResultCard(
                    results: _results!,
                    isBn: isBn,
                    onCopy: (_) => ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(tr('copied', isBn)))),
                    onShare: () => _shareResults(def, isBn),
                  ),
                ] else if (_errorKey != null) ...[
                  // Clear Bangla error (e.g. divide by zero) instead of
                  // the generic hint — every field has text, but the
                  // values cannot be calculated.
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.error_outline,
                          size: 18, color: scheme.error),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          tr(_errorKey!, isBn),
                          style: TextStyle(
                              color: scheme.error, fontSize: 13, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  // Guidance state: results appear here live once every
                  // input has a valid value.
                  const SizedBox(height: 8),
                  Text(
                    tr('liveHint', isBn),
                    style: TextStyle(
                        color: Theme.of(context).hintColor, fontSize: 13),
                  ),
                ],
                // Report a wrong formula/result: opens the mail app with
                // this calculator's name and inputs prefilled.
                const SizedBox(height: 16),
                ReportErrorButton(
                  calculatorName: def.title(isBn),
                  isBn: isBn,
                  details: [
                    for (final input in def.inputs)
                      '${input.label(isBn)}: ${_controllerFor(input).text.trim()}${input.unit.isNotEmpty ? ' ${input.unit}' : ''}',
                  ].join(', '),
                ),
              ],
            ),
          ),
          // Thumb-zone action bar: Calculate pinned at the bottom, full
          // width (mobile-app-ui-design skill). Flat vermilion fill comes
          // from the ElevatedButton theme — no gradient.
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: BoxDecoration(
              color: scheme.surface,
              border: Border(top: BorderSide(color: scheme.outlineVariant)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: PressableScale(
                      child: ElevatedButton(
                        onPressed: () => _calculate(def, isBn),
                        child: Text(tr('calculate', isBn)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _results = null;
                        for (final input in def.inputs) {
                          _controllerFor(input).text =
                              input.defaultValue == null
                                  ? ''
                                  : _trimNum(input.defaultValue!);
                        }
                      });
                      // Resetting the texts fires the live listeners, but
                      // recompute immediately so defaults show at once.
                      _runLive();
                    },
                    child: Text(tr('reset', isBn)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Count Converter (bidirectional Ne / Tex / Denier / Nm) ────────────────
class CountConverterPage extends ConsumerStatefulWidget {
  const CountConverterPage({super.key, this.initialInputs});

  /// Input values to prefill (from a tapped history entry).
  final Map<String, String>? initialInputs;
  @override
  ConsumerState<CountConverterPage> createState() => _CountConverterPageState();
}

class _CountConverterPageState extends ConsumerState<CountConverterPage> {
  final _ne = TextEditingController(text: '30');
  final _tex = TextEditingController();
  final _denier = TextEditingController();
  final _nm = TextEditingController();
  bool _updating = false;

  @override
  void initState() {
    super.initState();
    // Restored history inputs win over the default (Ne 30).
    final restored = widget.initialInputs;
    String from = 'Ne';
    if (restored != null) {
      if (restored['Ne'] != null) {
        _ne.text = restored['Ne']!;
        from = 'Ne';
      } else if (restored['Tex'] != null) {
        _tex.text = restored['Tex']!;
        from = 'Tex';
      } else if (restored['Denier'] != null) {
        _denier.text = restored['Denier']!;
        from = 'Denier';
      } else if (restored['Nm'] != null) {
        _nm.text = restored['Nm']!;
        from = 'Nm';
      }
    }
    _updateFrom(from);
  }

  @override
  void dispose() {
    _ne.dispose();
    _tex.dispose();
    _denier.dispose();
    _nm.dispose();
    super.dispose();
  }

  static String _fmt(double v) {
    final s = v.toStringAsFixed(2);
    return s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }

  void _updateFrom(String from) {
    if (_updating) return;
    _updating = true;
    final src = switch (from) {
      'Ne' => _ne,
      'Tex' => _tex,
      'Denier' => _denier,
      _ => _nm,
    };
    final value = double.tryParse(src.text.trim());
    if (value != null && value > 0) {
      final all = SpinningFormulas.convertCount(value, from);
      // Setting controller.text does NOT fire onChanged, so no loop.
      if (from != 'Ne') _ne.text = _fmt(all['Ne']!);
      if (from != 'Tex') _tex.text = _fmt(all['Tex']!);
      if (from != 'Denier') _denier.text = _fmt(all['Denier']!);
      if (from != 'Nm') _nm.text = _fmt(all['Nm']!);
    }
    _updating = false;
  }

  void _saveHistory() {
    final prefs = ref.read(sharedPrefsProvider);
    final isBn = ref.read(isBnProvider);
    ref.read(historyProvider.notifier).add(
          HistoryEntry(
            calcId: 'sp-count',
            title: isBn ? 'কাউন্ট কনভার্সন' : 'Count Conversion',
            summary:
                'Ne ${_ne.text} • Tex ${_tex.text} • Denier ${_denier.text} • Nm ${_nm.text}',
            at: DateTime.now(),
            inputs: {
              'Ne': _ne.text,
              'Tex': _tex.text,
              'Denier': _denier.text,
              'Nm': _nm.text,
            },
          ),
          prefs,
        );
  }

  /// "Ne 30 • Tex 19.68 • Denier 177.17 • Nm 50.79" — for copy/share.
  String get _allCounts =>
      'Ne ${_ne.text} • Tex ${_tex.text} • Denier ${_denier.text} • Nm ${_nm.text}';

  @override
  Widget build(BuildContext context) {
    final isBn = ref.watch(isBnProvider);
    return Scaffold(
      appBar:
          AppBar(title: Text(isBn ? 'কাউন্ট কনভার্সন' : 'Count Conversion')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          const FormulaBox(
              text:
                  'Tex = 590.5 / Ne  •  Denier = 5315 / Ne  •  Nm = Ne × 1.693'),
          const SizedBox(height: 12),
          Text(tr('bidirectionalHint', isBn),
              style: TextStyle(color: Theme.of(context).hintColor)),
          const SizedBox(height: 16),
          NumField(
              label: 'Ne',
              controller: _ne,
              onChanged: (_) => _updateFrom('Ne')),
          const SizedBox(height: 10),
          NumField(
              label: 'Tex',
              controller: _tex,
              onChanged: (_) => _updateFrom('Tex')),
          const SizedBox(height: 10),
          NumField(
              label: 'Denier',
              controller: _denier,
              onChanged: (_) => _updateFrom('Denier')),
          const SizedBox(height: 10),
          NumField(
              label: 'Nm',
              controller: _nm,
              onChanged: (_) => _updateFrom('Nm')),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              _saveHistory();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(tr('savedToHistory', isBn))),
              );
            },
            child: Text(isBn ? 'সংরক্ষণ করুন' : 'Save to History'),
          ),
          const SizedBox(height: 12),
          // Copy + Share the four converted values (same pair as the
          // generic result card).
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: _allCounts));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(tr('copied', isBn))),
                    );
                  },
                  icon: const Icon(Icons.copy, size: 18),
                  label: Text(tr('copy', isBn)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final text = buildShareText(
                      title: isBn ? 'কাউন্ট কনভার্সন' : 'Count Conversion',
                      inputs: const [],
                      results: [
                        ('Ne', _ne.text),
                        ('Tex', _tex.text),
                        ('Denier', _denier.text),
                        ('Nm', _nm.text),
                      ],
                      formula:
                          'Tex = 590.5 / Ne  •  Denier = 5315 / Ne  •  Nm = Ne × 1.693',
                      isBn: isBn,
                    );
                    await SharePlus.instance.share(ShareParams(
                        text: text,
                        subject:
                            isBn ? 'কাউন্ট কনভার্সন' : 'Count Conversion'));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(tr('shared', isBn))),
                    );
                  },
                  icon: const Icon(Icons.share, size: 18),
                  label: Text(tr('share', isBn)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            isBn
                ? 'টিপস: Ne ফিল্ডে 30 লিখলে Tex ≈ 19.68, Denier ≈ 177.17, Nm ≈ 50.79 হবে।'
                : 'Tip: Ne 30 gives Tex ≈ 19.68, Denier ≈ 177.17, Nm ≈ 50.79.',
            style: TextStyle(color: Theme.of(context).hintColor, fontSize: 13),
          ),
          const SizedBox(height: 16),
          ReportErrorButton(
            calculatorName: isBn ? 'কাউন্ট কনভার্সন' : 'Count Conversion',
            isBn: isBn,
            details: _allCounts,
          ),
        ],
      ),
    );
  }
}

// ─── AQL Sampling (ISO 2859-1) ──────────────────────────────────────────────
class AqlPage extends ConsumerStatefulWidget {
  const AqlPage({super.key, this.initialInputs});

  /// Input values to prefill (from a tapped history entry).
  final Map<String, String>? initialInputs;
  @override
  ConsumerState<AqlPage> createState() => _AqlPageState();
}

class _AqlPageState extends ConsumerState<AqlPage> {
  final _lot = TextEditingController(text: '1000');
  final _defects = TextEditingController(text: '0');
  String _aql = '2.5';
  String _level = 'G2';
  AqlResult? _result;

  /// The lot field has text but is not a number — show the Bangla
  /// invalid-input message under it instead of silently clearing.
  bool _lotInvalid = false;

  @override
  void initState() {
    super.initState();
    // Restored history inputs win over the defaults.
    final restored = widget.initialInputs;
    if (restored != null) {
      if (restored['lot'] != null) _lot.text = restored['lot']!;
      if (restored['defects'] != null) _defects.text = restored['defects']!;
      if (restored['aql'] != null &&
          ['1.0', '1.5', '2.5', '4.0'].contains(restored['aql'])) {
        _aql = restored['aql']!;
      }
      if (restored['level'] != null &&
          ['G1', 'G2', 'G3'].contains(restored['level'])) {
        _level = restored['level']!;
      }
    }
    // Defaults (lot 1000, AQL 2.5, G2) show their result immediately —
    // live, like the generic page.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _recompute();
    });
  }

  @override
  void dispose() {
    _lot.dispose();
    _defects.dispose();
    super.dispose();
  }

  /// Silent live recompute: no history, no snackbar — typing or changing
  /// a dropdown updates the sample/accept/reject numbers on the spot.
  /// An unparseable lot size clears the result and flags the Bangla
  /// invalid-input message instead of crashing.
  void _recompute() {
    final lot = int.tryParse(_lot.text.trim());
    setState(() {
      _lotInvalid = _lot.text.trim().isNotEmpty && lot == null;
      _result = lot == null ? null : getAqlResult(lot, _aql, _level);
    });
  }

  void _calculate(bool isBn) {
    _recompute();
    if (_result != null) {
      final prefs = ref.read(sharedPrefsProvider);
      ref.read(historyProvider.notifier).add(
            HistoryEntry(
              calcId: 'tt-aql',
              title: isBn ? 'AQL স্যাম্পলিং' : 'AQL Sampling',
              summary:
                  'Lot ${_lot.text.trim()} • AQL $_aql • Sample ${_result!.sample} • Ac ${_result!.accept} / Re ${_result!.reject}',
              at: DateTime.now(),
              inputs: {
                'lot': _lot.text.trim(),
                'defects': _defects.text.trim(),
                'aql': _aql,
                'level': _level,
              },
            ),
            prefs,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBn = ref.watch(isBnProvider);
    final found = int.tryParse(_defects.text.trim()) ?? 0;
    final passed = _result != null && found <= _result!.accept;
    return Scaffold(
      appBar: AppBar(title: Text(isBn ? 'AQL স্যাম্পলিং' : 'AQL Sampling')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          const FormulaBox(
              text: 'ISO 2859-1 — General Inspection Level II (G2) default'),
          const SizedBox(height: 16),
          NumField(
              label: tr('lotSize', isBn),
              controller: _lot,
              onChanged: (_) => _recompute()),
          if (_lotInvalid) ...[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.error_outline,
                    size: 18, color: Theme.of(context).colorScheme.error),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tr('invalidInput', isBn),
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 13,
                        height: 1.4),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _aql,
            decoration: InputDecoration(labelText: tr('aqlLevel', isBn)),
            items: ['1.0', '1.5', '2.5', '4.0']
                .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                .toList(),
            onChanged: (v) {
              _aql = v!;
              _recompute();
            },
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _level,
            decoration: InputDecoration(labelText: tr('inspectionLevel', isBn)),
            items: ['G1', 'G2', 'G3']
                .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                .toList(),
            onChanged: (v) {
              _level = v!;
              _recompute();
            },
          ),
          const SizedBox(height: 10),
          NumField(label: tr('defectsFound', isBn), controller: _defects),
          const SizedBox(height: 16),
          ElevatedButton(
              onPressed: () => _calculate(isBn),
              child: Text(tr('calculate', isBn))),
          const SizedBox(height: 16),
          if (_result != null)
            ResultCard(
              isBn: isBn,
              onCopy: (_) => ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(tr('copied', isBn)))),
              onShare: () {
                final r = _result!;
                final text = buildShareText(
                  title: isBn ? 'AQL স্যাম্পলিং' : 'AQL Sampling',
                  inputs: [
                    (tr('lotSize', isBn), _lot.text.trim()),
                    (tr('aqlLevel', isBn), _aql),
                    (tr('inspectionLevel', isBn), _level),
                    (tr('defectsFound', isBn), _defects.text.trim()),
                  ],
                  results: [
                    (tr('sampleSize', isBn), '${r.sample}'),
                    ('Accept (Ac)', '${r.accept}'),
                    ('Reject (Re)', '${r.reject}'),
                    (
                      tr('verdict', isBn),
                      found <= r.accept ? tr('pass', isBn) : tr('fail', isBn)
                    ),
                  ],
                  formula:
                      'ISO 2859-1 — General Inspection Level II (G2) default',
                  isBn: isBn,
                );
                SharePlus.instance
                    .share(ShareParams(
                        text: text,
                        subject: isBn ? 'AQL স্যাম্পলিং' : 'AQL Sampling'))
                    .then((_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(tr('shared', isBn))),
                    );
                  }
                });
              },
              results: [
                rt(tr('lotRange', isBn), tr('lotRange', isBn), _result!.range),
                CalcResult(
                    labelBn: 'স্যাম্পল সাইজ',
                    labelEn: 'Sample Size',
                    value: '${_result!.sample}'),
                CalcResult(
                    labelBn: 'Accept (Ac)',
                    labelEn: 'Accept (Ac)',
                    value: '${_result!.accept}'),
                CalcResult(
                    labelBn: 'Reject (Re)',
                    labelEn: 'Reject (Re)',
                    value: '${_result!.reject}'),
                rt(
                    tr('verdict', isBn),
                    tr('verdict', isBn),
                    found <= _result!.accept
                        ? tr('pass', isBn)
                        : tr('fail', isBn)),
              ],
            ),
          if (_result != null) ...[
            const SizedBox(height: 8),
            Text(
              passed
                  ? (isBn
                      ? '✅ পাওয়া ডিফেক্ট ($found) Accept সংখ্যার মধ্যে আছে — লট পাস।'
                      : '✅ Defects found ($found) are within Accept — lot passes.')
                  : (isBn
                      ? '❌ পাওয়া ডিফেক্ট ($found) Accept সংখ্যা ছাড়িয়ে গেছে — লট ফেল।'
                      : '❌ Defects found ($found) exceed Accept — lot fails.'),
            ),
          ],
          const SizedBox(height: 16),
          ReportErrorButton(
            calculatorName: isBn ? 'AQL স্যাম্পলিং' : 'AQL Sampling',
            isBn: isBn,
            details:
                'Lot ${_lot.text.trim()} • AQL $_aql • Level $_level • Defects ${_defects.text.trim()}',
          ),
        ],
      ),
    );
  }
}

// ─── Unit Converter ─────────────────────────────────────────────────────────
class UnitConverterPage extends ConsumerStatefulWidget {
  const UnitConverterPage({super.key});
  @override
  ConsumerState<UnitConverterPage> createState() => _UnitConverterPageState();
}

class _UnitConverterPageState extends ConsumerState<UnitConverterPage> {
  final _value = TextEditingController(text: '100');
  String _type = 'length';
  String _dir = 'm→yd';

  static const Map<String, List<String>> _dirs = {
    'length': ['m→yd', 'yd→m', 'cm→in', 'in→cm'],
    'weight': ['kg→lb', 'lb→kg', 'g→oz'],
    'temperature': ['°C→°F', '°F→°C'],
  };

  double _convert(double v) {
    switch (_dir) {
      case 'm→yd':
        return UnitConverters.metersToYards(v);
      case 'yd→m':
        return UnitConverters.yardsToMeters(v);
      case 'cm→in':
        return UnitConverters.cmToInch(v);
      case 'in→cm':
        return UnitConverters.inchToCm(v);
      case 'kg→lb':
        return UnitConverters.kgToLb(v);
      case 'lb→kg':
        return UnitConverters.lbToKg(v);
      case 'g→oz':
        return UnitConverters.gramToOunce(v);
      case '°C→°F':
        return UnitConverters.celsiusToFahrenheit(v);
      case '°F→°C':
        return UnitConverters.fahrenheitToCelsius(v);
      default:
        return v;
    }
  }

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isBn = ref.watch(isBnProvider);
    final v = double.tryParse(_value.text.trim());
    final out = v == null ? null : _convert(v);
    return Scaffold(
      appBar: AppBar(title: Text(isBn ? 'ইউনিট কনভার্টার' : 'Unit Converter')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          // The formula was missing on this page — every calculator page
          // shows one, so the conversion factors live here.
          const FormulaBox(
              text:
                  '1 m = 1.0936 yd  •  1 yd = 0.9144 m  •  1 cm = 0.3937 in  •  1 in = 2.54 cm  •  1 kg = 2.2046 lb  •  1 lb = 0.4536 kg  •  1 g = 0.0353 oz  •  °F = °C × 9/5 + 32'),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _type,
            decoration: InputDecoration(labelText: tr('unitType', isBn)),
            items: [
              DropdownMenuItem(
                  value: 'length', child: Text(isBn ? 'দৈর্ঘ্য' : 'Length')),
              DropdownMenuItem(
                  value: 'weight', child: Text(isBn ? 'ওজন' : 'Weight')),
              DropdownMenuItem(
                  value: 'temperature',
                  child: Text(isBn ? 'তাপমাত্রা' : 'Temperature')),
            ],
            onChanged: (nv) => setState(() {
              _type = nv!;
              _dir = _dirs[_type]!.first;
            }),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _dir,
            items: _dirs[_type]!
                .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                .toList(),
            onChanged: (nv) => setState(() => _dir = nv!),
          ),
          const SizedBox(height: 10),
          NumField(
              label: tr('fromValue', isBn),
              controller: _value,
              onChanged: (_) => setState(() {})),
          const SizedBox(height: 16),
          if (out != null)
            ResultCard(
              isBn: isBn,
              onCopy: (_) => ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(tr('copied', isBn)))),
              onShare: () {
                final text = buildShareText(
                  title: isBn ? 'ইউনিট কনভার্টার' : 'Unit Converter',
                  inputs: [
                    (
                      tr('fromValue', isBn),
                      '${_value.text.trim()} ${_dir.split('→').first}'
                    ),
                  ],
                  results: [
                    (
                      isBn ? 'ফলাফল' : 'Result',
                      '${out.toStringAsFixed(2)} ${_dir.split('→').last}'
                    ),
                  ],
                  formula: _dir,
                  isBn: isBn,
                );
                SharePlus.instance
                    .share(ShareParams(
                        text: text,
                        subject: isBn ? 'ইউনিট কনভার্টার' : 'Unit Converter'))
                    .then((_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(tr('shared', isBn))),
                    );
                  }
                });
              },
              results: [
                CalcResult(
                    labelBn: 'ফলাফল',
                    labelEn: 'Result',
                    value: out.toStringAsFixed(2))
              ],
            ),
          const SizedBox(height: 16),
          ReportErrorButton(
            calculatorName: isBn ? 'ইউনিট কনভার্টার' : 'Unit Converter',
            isBn: isBn,
            details: '${_value.text.trim()} $_dir',
          ),
        ],
      ),
    );
  }
}
