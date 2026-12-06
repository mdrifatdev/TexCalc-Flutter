import 'dart:async';

import 'package:expressive_m3/expressive_m3.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../core/aql.dart';
import '../core/calculators.dart';
import '../core/feedback.dart';
import '../core/formulas.dart';
import '../core/localization.dart';
import '../core/providers.dart';
import '../core/share_text.dart';
import '../core/validation.dart';
import '../pages/costing_pages.dart';
import '../widgets/widgets.dart';

/// Stable dedupe key for an input set (sorted "key=value" pairs), so
/// the debounced auto-save can tell whether these inputs were already
/// saved to history.
String _inputsKey(Map<String, String> raw) {
  final keys = raw.keys.toList()..sort();
  return keys.map((k) => '$k=${raw[k]}').join('&');
}

/// True when the soft keyboard is open on a SHORT viewport (landscape
/// phones, ~360dp tall): the pinned bar (~78dp) plus the sticky strip
/// (52dp) together exceed the keyboard-shrunk body (~104dp), so the
/// body Column overflows and the list gets no room at all. In that
/// case the strip hides and the pinned bar compacts. Portrait keeps
/// the v1.0.21 behaviour — the strip stays visible with the keyboard
/// open, because there is room for it.
bool _compactKeyboardChrome(BuildContext context) =>
    MediaQuery.viewInsetsOf(context).bottom > 0 &&
    MediaQuery.sizeOf(context).height < 500;

/// Generic calculator page: renders any [CalcDef] — inputs, formula,
/// Calculate button, result card (with copy) and history saving.
/// Special ids route to [CountConverterPage], [AqlPage],
/// [UnitConverterPage] and [SmvBreakdownPage].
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

  /// Which invalid-input error to show, if any: 'fieldError' (a field
  /// fails its per-type rule — see [_fieldError] for the specific
  /// reason) or 'notComputable' (every field parses but the formula
  /// cannot produce a value — e.g. divide by zero).
  /// Null while the user is still typing (missing inputs show the hint).
  String? _errorKey;

  /// The SPECIFIC first field error (UX Phase 1, item 2): the reason
  /// and the field kind, so the page can show the exact message under
  /// the field AND in place of the result card — never only the
  /// generic "সঠিক সংখ্যা লিখুন".
  ({InvalidReason reason, FieldKind kind})? _fieldError;

  /// Inline save confirmation (UX Phase 1, item 3): after a manual
  /// save the Save button itself briefly reads "✓ Saved" instead of
  /// only flashing a snackbar.
  bool _justSaved = false;
  Timer? _savedTimer;
  // Live auto-calculation: every keystroke (or clear) schedules a
  // debounced recompute so results appear as the user types.
  Timer? _liveTimer;
  CalcDef? _liveDef;
  // Debounced auto-save to history: 1 s after valid results stabilise,
  // the entry is saved once — but only if the user edited something
  // since opening the page and the inputs differ from the last saved
  // entry, so opening a calculator never saves by itself and typing
  // 30 → 300 does not flood history.
  Timer? _autoSaveTimer;
  String? _lastSavedInputsKey;
  bool _userEdited = false;

  /// True while Reset is restoring the defaults, so the controller
  /// listeners (which fire on programmatic text changes) do not mark
  /// the page edited and arm the debounced auto-save (bug 5).
  bool _resetting = false;

  /// The formula card, so the ⋮ menu ("সূত্র দেখুন") can expand it and
  /// scroll it into view.
  final _formulaKey = GlobalKey<FormulaBoxState>();

  /// Drives the sticky strip (v1.0.21): with the result card at the top
  /// of the page, a permanently visible strip would duplicate it — so
  /// the strip shows only once the result card has scrolled out of view.
  final _scrollController = ScrollController();

  /// The result card, so the strip can tell when it has scrolled away.
  final _resultCardKey = GlobalKey();

  /// Whether the sticky strip is currently shown.
  bool _stripVisible = false;

  /// The result card's bottom edge in ListView coordinates, last seen
  /// while the card was still in the tree. The ListView disposes the
  /// card once it scrolls far out of view, so the strip check cannot
  /// always measure the card live — it falls back to this position.
  double? _cardBottomInList;

  /// Schedules one post-frame strip check (coalesced: a drag fires many
  /// scroll notifications, but only one check per frame is needed).
  bool _stripCheckScheduled = false;
  void _scheduleStripCheck() {
    if (_stripCheckScheduled) return;
    _stripCheckScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _stripCheckScheduled = false;
      _updateStripVisibility();
    });
  }

  /// Shows the strip once the result card has scrolled fully past the
  /// AppBar, hides it again once the card is back on screen. The "hide"
  /// line sits 52px (the strip's own height) below the "show" line, so
  /// the strip appearing — which shifts the list down by 52px — can
  /// never flip-flop the toggle on its own shift.
  ///
  /// The check must run AFTER the frame: the scroll listener fires
  /// before the new scroll position is laid out, so measuring the card
  /// there reads its pre-scroll position and the strip never appears.
  void _updateStripVisibility() {
    final def = _liveDef;
    if (!mounted) return;
    var visible = false;
    if (def != null &&
        def.showStickyStrip &&
        _results != null &&
        _results!.isNotEmpty) {
      final appBarBottom =
          MediaQuery.of(context).padding.top + kToolbarHeight;
      // The list starts below the AppBar — and below the strip while
      // it is shown (the strip pushes the list down by its own height).
      final listTop = appBarBottom + (_stripVisible ? 52 : 0);
      final offset =
          _scrollController.hasClients ? _scrollController.offset : 0.0;
      final box =
          _resultCardKey.currentContext?.findRenderObject() as RenderBox?;
      double? bottom;
      if (box != null && box.hasSize) {
        bottom = box.localToGlobal(Offset.zero).dy + box.size.height;
        // Remember the card's position in list coordinates for when
        // it scrolls out of the tree (see _cardBottomInList).
        _cardBottomInList = bottom - listTop + offset;
      } else if (_cardBottomInList != null) {
        // The card is scrolled out of the tree — derive its global
        // bottom from its last known list position and the offset.
        // (Before the first layout there is no known position, so the
        // strip stays hidden instead of flashing on at scroll 0.)
        bottom = listTop + (_cardBottomInList! - offset);
      }
      if (bottom != null) {
        if (_stripVisible) {
          visible = bottom <= appBarBottom + 52;
        } else {
          visible = bottom < appBarBottom;
        }
      }
    }
    if (visible != _stripVisible) setState(() => _stripVisible = visible);
  }

  /// Expands the formula card and scrolls it into view (⋮ menu item).
  ///
  /// The card is last in a lazy ListView: on a tall page it may not be
  /// built yet, so its GlobalKey has no state and a plain expand was a
  /// silent no-op (the v1.0.32 result-card caption pushed it below the
  /// fold on sp-strength). Scroll to the end first so it builds, then
  /// expand and bring it into view.
  void _showFormula() {
    if (_formulaKey.currentState == null && _scrollController.hasClients) {
      // Scroll first; expand + reveal once the scroll finishes and the
      // card has been built (chained, so no BuildContext is ever held
      // across an async gap — see _expandAndReveal).
      _scrollController
          .animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          )
          .then((_) {
        if (mounted) _expandAndReveal();
      });
      return;
    }
    _expandAndReveal();
  }

  /// Expands the formula card and brings it into view. Split out of
  /// _showFormula so the BuildContext is used synchronously (no await
  /// before it in this scope).
  void _expandAndReveal() {
    _formulaKey.currentState?.expand();
    final ctx = _formulaKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx,
          duration: const Duration(milliseconds: 300), alignment: 0.0);
    }
  }

  @override
  void initState() {
    super.initState();
    // The listener only schedules the check — measuring the card has
    // to wait for the frame, when the new scroll position is laid out.
    _scrollController.addListener(_scheduleStripCheck);
    // Calculators whose inputs ship with defaults show their results
    // immediately — no Calculate tap needed on first open.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final def = findCalculator(widget.calcId);
      if (def != null && def.special.isEmpty) {
        _liveDef = def;
        _runLive();
      }
      _updateStripVisibility();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _liveTimer?.cancel();
    _autoSaveTimer?.cancel();
    _savedTimer?.cancel();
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
    // A controller listener firing means the user typed, cleared, reset
    // or example-filled a field — the page is now "edited", which is
    // what gates the debounced auto-save (defaults alone never save).
    // Except during Reset: restoring defaults is not a user edit, so
    // the listener must not arm the auto-save (bug 5).
    if (!_resetting) _userEdited = true;
    _liveTimer?.cancel();
    _liveTimer = Timer(const Duration(milliseconds: 250), _runLive);
  }

  /// Silent live recompute: valid inputs → fresh results; missing or
  /// invalid input → results clear (the hint shows instead). Never
  /// touches history and never shows a snackbar — that stays the
  /// Calculate button's job, so typing does not spam history.
  /// When every field has text but the values cannot be calculated,
  /// [_errorKey] is set so the page shows a clear message instead of
  /// the hint — and [_fieldError] carries the SPECIFIC reason, so an
  /// invalid input NEVER leaves a stale/previous result on screen
  /// (UX Phase 1, item 1): the result area shows the validation
  /// message instead.
  void _runLive() {
    final def = _liveDef;
    if (def == null || !mounted) return;
    setResultDecimals(ref.read(decimalsProvider));
    final raw = {
      for (final input in def.inputs) input.key: _controllerFor(input).text,
    };
    final results = tryCompute(def, raw);
    final fieldError = _firstFieldError(def, raw);
    final error =
        fieldError != null ? 'fieldError' : _errorFor(def, raw, results);
    if (!mounted) return;
    setState(() {
      _results = error == null ? results : null;
      _errorKey = error;
      _fieldError = fieldError;
    });
    _scheduleAutoSave();
  }

  /// The first input that fails its per-type rule, or null when every
  /// filled field is valid. Empty fields are "still typing", not errors.
  ({InvalidReason reason, FieldKind kind})? _firstFieldError(
      CalcDef def, Map<String, String> raw) {
    for (final input in def.inputs) {
      final kind = fieldKindFor(
          key: input.key, unit: input.unit, labelEn: input.labelEn);
      final reason = validateField(raw[input.key] ?? '', kind);
      if (reason != null) return (reason: reason, kind: kind);
    }
    return null;
  }

  /// The SPECIFIC inline error text for one input, or null when the
  /// field is empty (typing) or valid.
  String? _fieldErrorText(CalcInput input, bool isBn) {
    final kind = fieldKindFor(
        key: input.key, unit: input.unit, labelEn: input.labelEn);
    final reason = validateField(_controllerFor(input).text, kind);
    return reason == null ? null : fieldErrorMessage(reason, kind, isBn);
  }

  /// Briefly shows the inline "Saved" state on the Save button
  /// (UX Phase 1, item 3) instead of only a snackbar.
  void _flashSaved() {
    _savedTimer?.cancel();
    setState(() => _justSaved = true);
    _savedTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _justSaved = false);
    });
  }

  /// 1 s after valid results stabilise, save them to history once —
  /// silently (no snackbar on every keystroke pause) and only when the
  /// inputs differ from the last saved entry.
  void _scheduleAutoSave() {
    _autoSaveTimer?.cancel();
    final def = _liveDef;
    if (!_userEdited ||
        def == null ||
        _results == null ||
        _errorKey != null) {
      return;
    }
    _autoSaveTimer = Timer(const Duration(seconds: 1), () {
      if (!mounted) return;
      final raw = {
        for (final input in def.inputs)
          input.key: _controllerFor(input).text,
      };
      if (_inputsKey(raw) == _lastSavedInputsKey) return;
      _saveToHistory(def, ref.read(isBnProvider));
    });
  }

  /// Saves the current valid result to history. The manual save button
  /// and the debounced auto-save share this; the auto-save is silent
  /// by design, and the manual button confirms inline ("Saved" on the
  /// button itself — UX Phase 1, item 3) instead of a snackbar.
  /// Records the saved inputs so the auto-save dedupes.
  void _saveToHistory(CalcDef def, bool isBn) {
    if (_results == null) return;
    final prefs = ref.read(sharedPrefsProvider);
    final raw = {
      for (final input in def.inputs) input.key: _controllerFor(input).text,
    };
    ref.read(historyProvider.notifier).add(
          HistoryEntry(
            calcId: def.id,
            title: def.title(isBn),
            summary: _results!
                .map((r) => '${r.label(isBn)}: ${r.displayValue(isBn)} ${r.unit}')
                .join(' • '),
            at: DateTime.now(),
            // Saved WITH the inputs so tapping the entry reopens the
            // calculator with the same values prefilled.
            inputs: raw,
          ),
          prefs,
        );
    _lastSavedInputsKey = _inputsKey(raw);
  }

  /// Classifies an uncomputable state. Null means "fine or still typing":
  /// missing inputs are not an error — the user is mid-typing.
  /// A field failing its per-type rule (wrong type, negative, zero,
  /// fraction where a whole number is needed, over 100%) is 'fieldError'
  /// — the specific message comes from [_fieldError], never the generic
  /// "সঠিক সংখ্যা লিখুন".
  String? _errorFor(
      CalcDef def, Map<String, String> raw, List<CalcResult>? results) {
    if (raw.values.any((t) => t.trim().isEmpty)) return null;
    if (_firstFieldError(def, raw) != null) {
      return 'fieldError';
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
    setResultDecimals(ref.read(decimalsProvider));
    final results = tryCompute(def, raw);
    final fieldError = _firstFieldError(def, raw);
    final error =
        fieldError != null ? 'fieldError' : _errorFor(def, raw, results);
    if (results == null || error != null) {
      // Invalid values: the SPECIFIC message (e.g. "Must be between
      // 0 and 100%"), not the generic hint. Missing values: point at
      // the first one, as before.
      if (error != null) {
        setState(() {
          _errorKey = error;
          _fieldError = fieldError;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(fieldError != null
                  ? fieldErrorMessage(
                      fieldError.reason, fieldError.kind, isBn)
                  : tr(error, isBn))),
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
      _fieldError = null;
    });
    // Results are live, so this button's real job is saving to history
    // — confirmed inline on the button ("Saved"), not a snackbar.
    _saveToHistory(def, isBn);
    _flashSaved();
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
          (r.label(isBn), '${r.displayValue(isBn)}${r.unit.isNotEmpty ? ' ${r.unit}' : ''}'),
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
    if (def.special == 'smv-ops') {
      return SmvBreakdownPage(initialInputs: widget.initialInputs);
    }
    if (def.special == 'unit') return const UnitConverterPage();
    // The generic page's live calculation targets this definition.
    _liveDef = def;

    final prefs = ref.read(sharedPrefsProvider);
    final isFav = ref.watch(favoritesProvider).contains(def.id);
    final decimals = ref.watch(decimalsProvider);
    setResultDecimals(decimals);
    // A decimals change reformats the live results on the spot.
    ref.listen<int>(decimalsProvider, (prev, next) {
      if (prev == next) return;
      setResultDecimals(next);
      _scheduleLive();
    });
    final cat = categories.firstWhere((k) => k.id == def.category,
        orElse: () => categories.first);
    final accent = categoryColor(
        def.category, Theme.of(context).brightness == Brightness.dark);
    final scheme = Theme.of(context).colorScheme;
    // Sticky strip: only calculators with ONE headline result AND 3+
    // inputs get it (CalcDef.showStickyStrip) — short pages show the
    // result card right below the inputs, so the strip only duplicated
    // the same number. The first result is the main one; the rest stay
    // in the card below. v1.0.21: the strip shows only once the result
    // card has scrolled out of view (_stripVisible) — with the result
    // card at the top of the page, a permanent strip would duplicate it.
    final mainResult =
        def.showStickyStrip && _results != null && _results!.isNotEmpty
            ? _results!.first
            : null;
    // Re-evaluate the strip after this frame: results, scroll position
    // or keyboard state may have changed what is on screen.
    if (def.showStickyStrip) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _updateStripVisibility());
    }
    // The report link and the ⋮ menu share these prefilled details.
    final reportDetails = [
      for (final input in def.inputs)
        '${input.label(isBn)}: ${_controllerFor(input).text.trim()}${input.unit.isNotEmpty ? ' ${input.unit}' : ''}',
    ].join(', ');

    return Scaffold(
      appBar: AppBar(
        // The title sits close to the back arrow (was a wide gap).
        titleSpacing: 4,
        title: Text(def.title(isBn)),
        actions: [
          // Favourite star (round 4): the shared FavoriteStarButton —
          // outline when unfavourited, filled cobalt when favourited.
          // It sits directly in the AppBar, not hidden in a menu.
          FavoriteStarButton(
            isFavorite: isFav,
            isBn: isBn,
            onPressed: () {
              ref.read(favoritesProvider.notifier).toggle(def.id, prefs);
              showFavoriteSnackBar(context, isBn, !isFav);
            },
          ),
          // Round 5: one clear ⋮ menu — Share, Show formula, Report a
          // wrong formula, then the decimal places setting.
          CalculatorMenu(
            isBn: isBn,
            shareEnabled: _results != null,
            onShare: () => _shareResults(def, isBn),
            onShowFormula: _showFormula,
            onReportError: () => openFeedback(
              context,
              isBn: isBn,
              calculatorName: def.title(isBn),
              details: reportDetails,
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
      body: Column(
        children: [
          // v1.0.21: the strip shows only once the result card has
          // scrolled out of view — at scroll position 0 it would
          // duplicate the result card that now sits at the top.
          // Landscape + keyboard: the strip hides (see
          // _compactKeyboardChrome) — there is no room for it.
          if (def.showStickyStrip &&
              _stripVisible &&
              !_compactKeyboardChrome(context))
            StickyResultStrip(
              label: mainResult?.label(isBn) ?? tr('result', isBn),
              value: mainResult?.displayValue(isBn) ?? '—',
              unit: mainResult?.unit ?? '',
            ),
          Expanded(
            child: ListView(
              controller: _scrollController,
              // 32dp of air at the scroll end so the last card sits
              // fully above the pinned bar (round 5).
              // Wide screens: the content caps at ~640dp and centres
              // (responsiveHPad) instead of stretching full-width.
              padding: EdgeInsets.fromLTRB(
                  responsiveHPad(context), 12, responsiveHPad(context), 32),
              children: [
                // (1) Results FIRST — the result card is the first
                // thing on the page (v1.0.21 reorder). While no result
                // exists yet, the error or the live hint takes its place.
                if (_results != null) ...[
                  ResultCard(
                    key: _resultCardKey,
                    results: _results!,
                    isBn: isBn,
                    onCopy: (_) => ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(tr('copied', isBn)))),
                    onShare: () => _shareResults(def, isBn),
                  ),
                ] else if (_errorKey != null) ...[
                  // Clear error instead of the generic hint — every
                  // field has text, but the values cannot be calculated.
                  // A field-level failure shows its SPECIFIC message
                  // here too (the same text sits under the field), so
                  // the result area never shows a stale result.
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.error_outline,
                          size: 18, color: scheme.error),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _fieldError != null
                              ? fieldErrorMessage(_fieldError!.reason,
                                  _fieldError!.kind, isBn)
                              : tr(_errorKey!, isBn),
                          style: TextStyle(
                              color: scheme.error, fontSize: 13, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  // Guidance state: results appear here live once every
                  // input has a valid value.
                  Text(
                    tr('liveHint', isBn),
                    style: TextStyle(
                        color: Theme.of(context).hintColor, fontSize: 13),
                  ),
                ],
                const SizedBox(height: 16),
                // (2) Calculate card — the inputs, grouped in one card
                // with the category chip in its header.
                CalculateCard(
                  title: tr('calculate', isBn),
                  trailing: Container(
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
                  children: [
                    for (var i = 0; i < def.inputs.length; i++) ...[
                      NumField(
                          label: def.inputs[i].label(isBn),
                          controller: _controllerFor(def.inputs[i]),
                          unit: def.inputs[i].unit,
                          // UX Phase 1, item 2: the SPECIFIC inline
                          // error under the field (e.g. "Must be
                          // between 0 and 100%"), never only the
                          // generic "সঠিক সংখ্যা লিখুন".
                          errorText:
                              _fieldErrorText(def.inputs[i], isBn)),
                      if (i < def.inputs.length - 1)
                        const SizedBox(height: 12),
                    ],
                  ],
                ),
                const SizedBox(height: 24),
                // (3) Related calculators.
                RelatedCalculators(
                  currentId: def.id,
                  isBn: isBn,
                  onTap: (id) => context.push('/calc/$id'),
                ),
                const SizedBox(height: 24),
                // (4) Formula LAST — collapsible, default collapsed —
                // with the report link directly under it.
                FormulaBox(
                  key: _formulaKey,
                  lines: def.formulaLines(isBn),
                  notes: def.formulaNotes(isBn),
                  note: def.formulaNote(isBn).isEmpty
                      ? null
                      : def.formulaNote(isBn),
                  isBn: isBn,
                ),
                const SizedBox(height: 16),
                ReportErrorButton(
                  calculatorName: def.title(isBn),
                  isBn: isBn,
                  details: reportDetails,
                ),
              ],
            ),
          ),
          // Thumb-zone action bar: pinned at the bottom, full width
          // (mobile-app-ui-design skill). UX Phase 1, item 3: the manual
          // save is the PRIMARY action — a filled button labelled
          // "Save Result" (short Bn "সংরক্ষণ করুন": the long
          // "ইতিহাসে সংরক্ষণ করুন" scaled to ~7px at 360dp). After a
          // save the button itself briefly reads "Saved" (inline
          // confirmation) instead of only a snackbar. Reset stays a
          // small OUTLINED button on the right — visually separate from
          // Save, never primary. Landscape + keyboard: the bar compacts
          // (6dp padding) so the input list keeps some room (see
          // _compactKeyboardChrome).
          Container(
            padding: _compactKeyboardChrome(context)
                ? const EdgeInsets.fromLTRB(16, 6, 16, 6)
                : const EdgeInsets.fromLTRB(16, 12, 16, 16),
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
                      child: FilledButton.icon(
                        onPressed: () => _calculate(def, isBn),
                        icon: Icon(
                            _justSaved ? Icons.check : Icons.history,
                            size: 18),
                        // Narrower horizontal padding than the theme's
                        // 24dp: at 2.0x the Bangla label is ~640dp wide
                        // intrinsically and the button's inner Row
                        // overflowed by 2–2.5px on 320/360dp phones
                        // even with the FittedBox — the 24dp slack
                        // absorbs that rounding without changing the
                        // button's look at 1.0x.
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 16),
                        ),
                        label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(tr(
                                _justSaved ? 'savedResult' : 'saveResult',
                                isBn))),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: () {
                      // Reset restores the defaults — not a calculation —
                      // so it must not mark the page edited or trigger
                      // the debounced auto-save (bug 5): suppress the
                      // listener's edited-mark, cancel any pending save,
                      // and clear the edited flag before recomputing.
                      _resetting = true;
                      _autoSaveTimer?.cancel();
                      _userEdited = false;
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
                      _resetting = false;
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

  /// Which field the user last typed in — the other three are computed
  /// from it (light-blue tint + the "গণনা করা" legend below).
  String _source = 'Ne';
  bool _updating = false;

  /// Invalid-value error under the fields: 'invalidInput' (not a
  /// number) or 'nonPositive' (0 or negative). Null while the user is
  /// mid-typing ('-', '.', '-.') or the field is empty.
  String? _errorKey;

  /// The SPECIFIC reason for [_errorKey] (UX Phase 1, item 2), so the
  /// message under the fields is exact — "Enter numbers only" /
  /// "Zero is not allowed" — instead of the generic text.
  InvalidReason? _fieldReason;

  // Debounced auto-save to history (same pattern as the generic page):
  // 1 s after valid values stabilise, save once, deduped by input set.
  Timer? _autoSaveTimer;
  String? _lastSavedInputsKey;
  bool _userEdited = false;

  /// Inline save confirmation (UX Phase 1, item 3): the Save button
  /// itself briefly reads "Saved" after a manual save.
  bool _justSaved = false;
  Timer? _savedTimer;

  /// Briefly shows the inline "Saved" state on the Save button.
  void _flashSaved() {
    _savedTimer?.cancel();
    setState(() => _justSaved = true);
    _savedTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _justSaved = false);
    });
  }

  /// The formula card, so the ⋮ menu ("সূত্র দেখুন") can expand it and
  /// scroll it into view.
  final _formulaKey = GlobalKey<FormulaBoxState>();
  /// Scroll controller for this page's ListView — _showFormula
  /// scrolls to the end so the lazy-built formula card exists
  /// before expanding it.
  final _scrollController = ScrollController();

  /// Expands the formula card and scrolls it into view (⋮ menu item).
  ///
  /// The card is last in a lazy ListView: on a tall page it may not be
  /// built yet, so its GlobalKey has no state and a plain expand was a
  /// silent no-op (the v1.0.32 result-card caption pushed it below the
  /// fold on sp-strength). Scroll to the end first so it builds, then
  /// expand and bring it into view.
  void _showFormula() {
    if (_formulaKey.currentState == null && _scrollController.hasClients) {
      // Scroll first; expand + reveal once the scroll finishes and the
      // card has been built (chained, so no BuildContext is ever held
      // across an async gap — see _expandAndReveal).
      _scrollController
          .animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          )
          .then((_) {
        if (mounted) _expandAndReveal();
      });
      return;
    }
    _expandAndReveal();
  }

  /// Expands the formula card and brings it into view. Split out of
  /// _showFormula so the BuildContext is used synchronously (no await
  /// before it in this scope).
  void _expandAndReveal() {
    _formulaKey.currentState?.expand();
    final ctx = _formulaKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx,
          duration: const Duration(milliseconds: 300), alignment: 0.0);
    }
  }

  /// Shares the four converted values (used by the ⋮ menu and by the
  /// Copy/Share row below the fields). Bug 6: nothing to share while
  /// the fields are empty — the callers disable the buttons, and this
  /// guard stops a stray call from sharing blanks.
  Future<void> _shareAll() async {
    if (!_hasResult) return;
    final isBn = ref.read(isBnProvider);
    final text = buildShareText(
      title: isBn ? 'কাউন্ট কনভার্সন' : 'Count Conversion',
      inputs: const [],
      results: [
        ('Ne', _ne.text),
        ('Tex', _tex.text),
        ('Denier', _denier.text),
        ('Nm', _nm.text),
      ],
      formula: 'Tex = 590.5 / Ne  •  Denier = 5315 / Ne  •  Nm = Ne × 1.693',
      isBn: isBn,
    );
    await SharePlus.instance.share(ShareParams(
        text: text, subject: isBn ? 'কাউন্ট কনভার্সন' : 'Count Conversion'));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(tr('shared', isBn))),
    );
  }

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
    _source = from;
    _updateFrom(from, notify: false);
  }

  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    _savedTimer?.cancel();
    _ne.dispose();
    _tex.dispose();
    _denier.dispose();
    _nm.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// A field was typed in: it becomes the source, the other three are
  /// computed from it (and get the light-blue tint).
  void _onFieldChanged(String field) {
    _userEdited = true;
    setState(() => _source = field);
    _updateFrom(field);
  }

  void _clearOthers(String from) {
    if (from != 'Ne') _ne.clear();
    if (from != 'Tex') _tex.clear();
    if (from != 'Denier') _denier.clear();
    if (from != 'Nm') _nm.clear();
  }

  void _updateFrom(String from, {bool notify = true}) {
    if (_updating) return;
    _updating = true;
    setResultDecimals(ref.read(decimalsProvider));
    final src = switch (from) {
      'Ne' => _ne,
      'Tex' => _tex,
      'Denier' => _denier,
      _ => _nm,
    };
    final text = src.text.trim();
    // Mid-typing states ('-', '.', '-.') are not errors — wait for
    // more input before judging the value.
    const typing = {'-', '.', '-.'};
    final value = double.tryParse(text);
    String? error;
    if (text.isEmpty) {
      // Clearing the source clears the computed fields too, or they
      // would show stale values from the previous input.
      _clearOthers(from);
    } else if (typing.contains(text)) {
      // Still typing — no error, but the other fields must not keep
      // values computed from the deleted input (bug 13): clear them,
      // or a half-typed '-' shows the old conversion as if valid.
      _clearOthers(from);
    } else if (value == null) {
      error = 'invalidInput';
      _fieldReason = InvalidReason.notANumber;
      _clearOthers(from);
    } else if (value <= 0) {
      // 0 or negative: a clear message, never a crash.
      error = 'nonPositive';
      _fieldReason =
          value == 0 ? InvalidReason.zero : InvalidReason.negative;
      _clearOthers(from);
    } else {
      final all = SpinningFormulas.convertCount(value, from);
      // Setting controller.text does NOT fire onChanged, so no loop.
      if (from != 'Ne') _ne.text = formatDecimal(all['Ne']!);
      if (from != 'Tex') _tex.text = formatDecimal(all['Tex']!);
      if (from != 'Denier') _denier.text = formatDecimal(all['Denier']!);
      if (from != 'Nm') _nm.text = formatDecimal(all['Nm']!);
    }
    _updating = false;
    if (error == null) _fieldReason = null;
    if (error != _errorKey) {
      _errorKey = error;
      // initState computes synchronously before the first build, so it
      // must not call setState there.
      if (notify && mounted) setState(() {});
    }
    if (error == null && value != null && value > 0) _scheduleAutoSave();
  }

  void _scheduleAutoSave() {
    _autoSaveTimer?.cancel();
    if (!_userEdited || _errorKey != null || _ne.text.isEmpty) return;
    _autoSaveTimer = Timer(const Duration(seconds: 1), () {
      if (!mounted) return;
      final inputs = {
        'Ne': _ne.text,
        'Tex': _tex.text,
        'Denier': _denier.text,
        'Nm': _nm.text,
      };
      if (_inputsKey(inputs) == _lastSavedInputsKey) return;
      _saveHistory();
    });
  }

  void _saveHistory() {
    final prefs = ref.read(sharedPrefsProvider);
    final isBn = ref.read(isBnProvider);
    final inputs = {
      'Ne': _ne.text,
      'Tex': _tex.text,
      'Denier': _denier.text,
      'Nm': _nm.text,
    };
    ref.read(historyProvider.notifier).add(
          HistoryEntry(
            calcId: 'sp-count',
            title: isBn ? 'কাউন্ট কনভার্সন' : 'Count Conversion',
            summary:
                'Ne ${_ne.text} • Tex ${_tex.text} • Denier ${_denier.text} • Nm ${_nm.text}',
            at: DateTime.now(),
            inputs: inputs,
          ),
          prefs,
        );
    _lastSavedInputsKey = _inputsKey(inputs);
  }

  /// Clears ALL inputs at once (the user asked for a Reset that empties
  /// the fields, not one that restores the Ne 30 default).
  void _reset() {
    _userEdited = true;
    setState(() {
      _source = 'Ne';
      _errorKey = null;
      _fieldReason = null;
      _ne.clear();
      _tex.clear();
      _denier.clear();
      _nm.clear();
    });
  }

  void _copyField(TextEditingController c) {
    final isBn = ref.read(isBnProvider);
    Clipboard.setData(ClipboardData(text: c.text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(tr('copied', isBn))),
    );
  }

  Widget _countField(
      String key, TextEditingController controller, String label, bool isBn) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: NumField(
        label: label,
        controller: controller,
        // Every field except the one being typed is a computed value:
        // light-blue tint + the legend above the fields says so.
        isComputed: _source != key,
        isBn: isBn,
        onCopy: () => _copyField(controller),
        onChanged: (_) => _onFieldChanged(key),
      ),
    );
  }

  /// "Ne 30 • Tex 19.68 • Denier 177.17 • Nm 50.79" — for copy/share.
  String get _allCounts =>
      'Ne ${_ne.text} • Tex ${_tex.text} • Denier ${_denier.text} • Nm ${_nm.text}';

  /// True only when all four fields hold a valid converted value — the
  /// only state in which Copy/Share mean anything (bug 6: with empty
  /// fields Share must be disabled, not share blanks).
  bool get _hasResult =>
      _errorKey == null &&
      _ne.text.isNotEmpty &&
      _tex.text.isNotEmpty &&
      _denier.text.isNotEmpty &&
      _nm.text.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final isBn = ref.watch(isBnProvider);
    final decimals = ref.watch(decimalsProvider);
    setResultDecimals(decimals);
    // A decimals change reformats the converted values on the spot.
    ref.listen<int>(decimalsProvider, (prev, next) {
      if (prev == next) return;
      setResultDecimals(next);
      _updateFrom(_source);
    });
    final prefs = ref.read(sharedPrefsProvider);
    final isFav = ref.watch(favoritesProvider).contains('sp-count');
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        // The title sits close to the back arrow (was a wide gap).
        titleSpacing: 4,
        title: Text(isBn ? 'কাউন্ট কনভার্সন' : 'Count Conversion'),
        actions: [
          // Favourite star, directly visible top-right (not in a menu).
          FavoriteStarButton(
            isFavorite: isFav,
            isBn: isBn,
            onPressed: () {
              ref.read(favoritesProvider.notifier).toggle('sp-count', prefs);
              showFavoriteSnackBar(context, isBn, !isFav);
            },
          ),
          // Round 5: one clear ⋮ menu — Share, Show formula, Report a
          // wrong formula, then the decimal places setting.
          // Bug 6: Share is disabled while there is no result to share
          // (the generic/AQL/unit pages already gate it this way).
          CalculatorMenu(
            isBn: isBn,
            shareEnabled: _hasResult,
            onShare: _shareAll,
            onShowFormula: _showFormula,
            onReportError: () => openFeedback(
              context,
              isBn: isBn,
              calculatorName: isBn ? 'কাউন্ট কনভার্সন' : 'Count Conversion',
              details: _allCounts,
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
        controller: _scrollController,
        // Wide screens: the content caps at ~640dp and centres
        // (responsiveHPad) instead of stretching full-width.
        padding: EdgeInsets.fromLTRB(
            responsiveHPad(context), 12, responsiveHPad(context), 24),
        children: [
          // (1) The four fields ARE the result here (bidirectional):
          // the calculated values live in the tinted fields, so the
          // Calculate card — hint, legend and fields — goes first.
          CalculateCard(
            title: tr('calculate', isBn),
            children: [
              Text(tr('bidirectionalHint', isBn),
                  style: TextStyle(color: Theme.of(context).hintColor)),
              const SizedBox(height: 16),
              // Legend for the computed-field tint.
              Row(
                children: [
                  Icon(Icons.info_outline, size: 14, color: scheme.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      tr('calculatedHint', isBn),
                      style:
                          TextStyle(fontSize: 12.5, color: scheme.primary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _countField(
                  'Ne', _ne, isBn ? 'Ne (ইংরেজি কাউন্ট)' : 'Ne (English count)', isBn),
              _countField('Tex', _tex, isBn ? 'Tex (টেক্স)' : 'Tex', isBn),
              _countField(
                  'Denier', _denier, isBn ? 'Denier (ডেনিয়ার)' : 'Denier', isBn),
              _countField(
                  'Nm', _nm, isBn ? 'Nm (মেট্রিক কাউন্ট)' : 'Nm (Metric count)', isBn),
            ],
          ),
          if (_errorKey != null) ...[
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.error_outline, size: 18, color: scheme.error),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    // UX Phase 1, item 2: the SPECIFIC message (e.g.
                    // "Zero is not allowed"), not the generic text.
                    _fieldReason != null
                        ? fieldErrorMessage(_fieldReason!,
                            FieldKind.positiveNumber, isBn)
                        : tr(_errorKey!, isBn),
                    style: TextStyle(
                        color: scheme.error, fontSize: 13, height: 1.4),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          // UX Phase 1, item 3: same bar as the generic page — a filled
          // "Save Result" is the primary action, Reset small on the
          // right; the button itself briefly reads "Saved" after a save.
          Row(
            children: [
              Expanded(
                child: PressableScale(
                  child: FilledButton.icon(
                    onPressed: () {
                      _saveHistory();
                      _flashSaved();
                    },
                    icon: Icon(
                        _justSaved ? Icons.check : Icons.history, size: 18),
                    // Narrower horizontal padding than the theme's 24dp:
                    // at 2.0x the Bangla label is ~640dp wide and the
                    // button's inner Row overflowed by 2px on 320dp
                    // phones even with the FittedBox.
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 16),
                    ),
                    label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(tr(
                            _justSaved ? 'savedResult' : 'saveResult',
                            isBn))),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: _reset,
                child: Text(tr('reset', isBn)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Copy + Share the four converted values (same pair as the
          // generic result card). Bug 6: both are disabled while there
          // is no result — empty fields must not copy/share blanks.
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _hasResult
                      ? () {
                          Clipboard.setData(ClipboardData(text: _allCounts));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(tr('copied', isBn))),
                          );
                        }
                      : null,
                  icon: const Icon(Icons.copy, size: 18),
                  label: Text(tr('copy', isBn)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _hasResult ? _shareAll : null,
                  icon: const Icon(Icons.share, size: 18),
                  label: Text(tr('share', isBn)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // "উদাহরণ" button: fills Ne with 30 so the conversion runs at
          // once — the old small grey tip text was easy to miss.
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () {
                _userEdited = true;
                setState(() => _source = 'Ne');
                _ne.text = '30';
                _updateFrom('Ne');
              },
              icon: const Icon(Icons.lightbulb_outline, size: 18),
              label: Text(isBn ? 'উদাহরণ: Ne = 30' : 'Example: Ne = 30'),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isBn
                ? 'টিপস: Ne ফিল্ডে 30 লিখলে Tex ≈ 19.68, Denier ≈ 177.17, Nm ≈ 50.79 হবে।'
                : 'Tip: Ne 30 gives Tex ≈ 19.68, Denier ≈ 177.17, Nm ≈ 50.79.',
            style: TextStyle(color: Theme.of(context).hintColor, fontSize: 13),
          ),
          const SizedBox(height: 24),
          // (3) Related calculators.
          RelatedCalculators(
            currentId: 'sp-count',
            isBn: isBn,
            onTap: (id) => context.push('/calc/$id'),
          ),
          const SizedBox(height: 24),
          // (4) Formula LAST — collapsible, default collapsed.
          FormulaBox(
            key: _formulaKey,
            lines: const [
              'Tex = 590.5 / Ne',
              'Denier = 5315 / Ne',
              'Nm = Ne × 1.693',
            ],
            notes: [
              isBn
                  ? 'Tex: ১০০০ মিটার সুতার ওজন (গ্রামে) — সরাসরি পদ্ধতি, সংখ্যা বড় মানে মোটা সুতা'
                  : 'Tex: weight in grams of 1000 m of yarn — direct system, bigger number means coarser yarn',
              isBn
                  ? 'Denier: ৯০০০ মিটার সুতার ওজন (গ্রামে) — সরাসরি পদ্ধতি'
                  : 'Denier: weight in grams of 9000 m of yarn — direct system',
              isBn
                  ? 'Nm (মেট্রিক কাউন্ট): ১ গ্রাম সুতার দৈর্ঘ্য (মিটার) — পরোক্ষ পদ্ধতি, সংখ্যা বড় মানে চিকন সুতা'
                  : 'Nm (metric count): metres of yarn per gram — indirect system, bigger number means finer yarn',
            ],
            note: isBn
                ? 'Ne (ইংরেজি কাউন্ট): ১ পাউন্ড (৪৫৩.৬ গ্রাম) সুতায় ৮৪০ গজের হাংক কয়টি — পরোক্ষ পদ্ধতি, সংখ্যা বড় মানে চিকন সুতা।'
                : 'Ne (English count): how many 840-yard hanks weigh one pound (453.6 g) — indirect system, bigger number means finer yarn.',
            isBn: isBn,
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

  /// The SPECIFIC reason the lot is invalid (UX Phase 1, item 2):
  /// not a number, negative, or a fraction — so the message under the
  /// field is exact, never the generic "সঠিক সংখ্যা লিখুন".
  InvalidReason? _lotReason;

  /// The lot parses but is below 2 — ISO 2859-1 has no sampling plan
  /// for a lot of 1 (bug 12). UX Phase 1, item 1: the stale result is
  /// CLEARED and the lot-too-small message takes the result card's
  /// place instead — an invalid input never shows a previous result.
  bool _lotTooSmall = false;

  /// Parsed "Defects Found" — null when empty or invalid. Bug 1: the
  /// old `int.tryParse(...) ?? 0` turned garbage ('abc' / '-3' / '1.5')
  /// into 0 defects and showed a false Pass.
  int? _defectsParsed;

  /// The defects field has text but is not a non-negative integer —
  /// show the invalid-defects message under it, show NO verdict, and
  /// never save the value to history.
  bool _defectsInvalid = false;

  // Debounced auto-save to history (same pattern as the generic page):
  // 1 s after valid values stabilise, save once, deduped by input set.
  Timer? _autoSaveTimer;
  String? _lastSavedInputsKey;
  bool _userEdited = false;

  /// Inline save confirmation (UX Phase 1, item 3): the Save button
  /// itself briefly reads "Saved" after a manual save.
  bool _justSaved = false;
  Timer? _savedTimer;

  /// Briefly shows the inline "Saved" state on the Save button.
  void _flashSaved() {
    _savedTimer?.cancel();
    setState(() => _justSaved = true);
    _savedTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _justSaved = false);
    });
  }

  /// The formula card, so the ⋮ menu ("সূত্র দেখুন") can expand it and
  /// scroll it into view.
  final _formulaKey = GlobalKey<FormulaBoxState>();
  /// Scroll controller for this page's ListView — _showFormula
  /// scrolls to the end so the lazy-built formula card exists
  /// before expanding it.
  final _scrollController = ScrollController();

  /// Expands the formula card and scrolls it into view (⋮ menu item).
  ///
  /// The card is last in a lazy ListView: on a tall page it may not be
  /// built yet, so its GlobalKey has no state and a plain expand was a
  /// silent no-op (the v1.0.32 result-card caption pushed it below the
  /// fold on sp-strength). Scroll to the end first so it builds, then
  /// expand and bring it into view.
  void _showFormula() {
    if (_formulaKey.currentState == null && _scrollController.hasClients) {
      // Scroll first; expand + reveal once the scroll finishes and the
      // card has been built (chained, so no BuildContext is ever held
      // across an async gap — see _expandAndReveal).
      _scrollController
          .animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          )
          .then((_) {
        if (mounted) _expandAndReveal();
      });
      return;
    }
    _expandAndReveal();
  }

  /// Expands the formula card and brings it into view. Split out of
  /// _showFormula so the BuildContext is used synchronously (no await
  /// before it in this scope).
  void _expandAndReveal() {
    _formulaKey.currentState?.expand();
    final ctx = _formulaKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx,
          duration: const Duration(milliseconds: 300), alignment: 0.0);
    }
  }

  /// Shares the AQL result (used by the ⋮ menu and the result card).
  void _shareAql(bool isBn) {
    final r = _result;
    final found = _defectsParsed;
    // No valid defects value, no verdict to share (bug 1).
    if (r == null || found == null) return;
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
      formula: 'ISO 2859-1 — General Inspection Level II (G2) default',
      isBn: isBn,
    );
    SharePlus.instance
        .share(ShareParams(
            text: text, subject: isBn ? 'AQL স্যাম্পলিং' : 'AQL Sampling'))
        .then((_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('shared', isBn))),
        );
      }
    });
  }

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
    _autoSaveTimer?.cancel();
    _savedTimer?.cancel();
    _lot.dispose();
    _defects.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Silent live recompute: no history, no snackbar — typing or changing
  /// a dropdown updates the sample/accept/reject numbers on the spot.
  /// An unparseable lot size clears the result and flags the specific
  /// invalid-input message instead of crashing. A "Defects Found" value
  /// that is not a non-negative integer (bug 1) flags the defects error
  /// and clears the parsed value, so no verdict is shown for it — the
  /// shared parseNonNegativeInt helper judges it, with the same
  /// semantics as the step-1 fix. A lot below 2 (bug 12) CLEARS the
  /// result (UX Phase 1, item 1): the previous sample must never stay
  /// on screen as if it still applied — the lot-too-small message
  /// takes the card's place.
  void _recompute() {
    final lotText = _lot.text.trim();
    final lot = int.tryParse(lotText);
    final defects = parseNonNegativeInt(_defects.text.trim());
    // The SPECIFIC lot error: not a number, negative, or a fraction.
    InvalidReason? lotReason;
    if (lotText.isNotEmpty && lot == null) {
      final asDouble = double.tryParse(lotText);
      lotReason = asDouble == null
          ? InvalidReason.notANumber
          : (asDouble < 0
              ? InvalidReason.negative
              : InvalidReason.notAnInteger);
    }
    setState(() {
      _lotInvalid = lotText.isNotEmpty && lot == null;
      _lotReason = lotReason;
      _lotTooSmall = lot != null && lot < 2;
      _defectsInvalid =
          _defects.text.trim().isNotEmpty && defects == null;
      _defectsParsed = defects;
      if (lot == null || lot < 2) {
        _result = null;
      } else {
        _result = getAqlResult(lot, _aql, _level);
      }
    });
    _scheduleAutoSave();
  }

  void _scheduleAutoSave() {
    _autoSaveTimer?.cancel();
    // Bug 1: never auto-save an invalid defects value.
    // Bug 12: never auto-save while the lot is below 2.
    if (!_userEdited ||
        _result == null ||
        _defectsInvalid ||
        _lotTooSmall) {
      return;
    }
    _autoSaveTimer = Timer(const Duration(seconds: 1), () {
      if (!mounted) return;
      final inputs = {
        'lot': _lot.text.trim(),
        'defects': _defects.text.trim(),
        'aql': _aql,
        'level': _level,
      };
      if (_inputsKey(inputs) == _lastSavedInputsKey) return;
      _saveHistory(ref.read(isBnProvider));
    });
  }

  void _saveHistory(bool isBn) {
    // Bug 1: never save an entry whose defects value is invalid.
    // Bug 12: never save an entry whose lot is below 2.
    if (_result == null || _defectsInvalid || _lotTooSmall) return;
    final prefs = ref.read(sharedPrefsProvider);
    final inputs = {
      'lot': _lot.text.trim(),
      'defects': _defects.text.trim(),
      'aql': _aql,
      'level': _level,
    };
    ref.read(historyProvider.notifier).add(
          HistoryEntry(
            calcId: 'tt-aql',
            title: isBn ? 'AQL স্যাম্পলিং' : 'AQL Sampling',
            summary:
                'Lot ${_lot.text.trim()} • AQL $_aql • Sample ${_result!.sample} • Ac ${_result!.accept} / Re ${_result!.reject}',
            at: DateTime.now(),
            inputs: inputs,
          ),
          prefs,
        );
    _lastSavedInputsKey = _inputsKey(inputs);
  }

  /// Restores the defaults (lot 1000, AQL 2.5, G2) and recomputes.
  /// Reset is not a calculation (bug 5): it must not mark the page
  /// edited or trigger the debounced auto-save of the defaults.
  void _reset() {
    _autoSaveTimer?.cancel();
    _userEdited = false;
    setState(() {
      _lot.text = '1000';
      _defects.text = '0';
      _aql = '2.5';
      _level = 'G2';
    });
    _recompute();
  }

  void _calculate(bool isBn) {
    _recompute();
    // Bug 12: a lot below 2 has no sampling plan — say so instead of
    // saving anything (there is no result any more — the stale card
    // is gone, UX Phase 1 item 1).
    if (_lotTooSmall) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('lotTooSmall', isBn))),
      );
      return;
    }
    if (_lotInvalid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(fieldErrorMessage(_lotReason ?? InvalidReason.notANumber,
                FieldKind.positiveInteger, isBn))),
      );
      return;
    }
    if (_defectsInvalid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('invalidDefects', isBn))),
      );
      return;
    }
    if (_result != null) {
      _saveHistory(isBn);
      _flashSaved();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBn = ref.watch(isBnProvider);
    final prefs = ref.read(sharedPrefsProvider);
    final isFav = ref.watch(favoritesProvider).contains('tt-aql');
    // Bug 1: the verdict only exists for a valid non-negative integer
    // defects value — garbage input shows no verdict at all.
    final found = _defectsParsed;
    final passed = _result != null && found != null && found <= _result!.accept;
    return Scaffold(
      appBar: AppBar(
        // The title sits close to the back arrow (was a wide gap).
        titleSpacing: 4,
        title: Text(isBn ? 'AQL স্যাম্পলিং' : 'AQL Sampling'),
        actions: [
          // Favourite star, directly visible top-right (not in a menu).
          FavoriteStarButton(
            isFavorite: isFav,
            isBn: isBn,
            onPressed: () {
              ref.read(favoritesProvider.notifier).toggle('tt-aql', prefs);
              showFavoriteSnackBar(context, isBn, !isFav);
            },
          ),
          // Round 5: one clear ⋮ menu — Share, Show formula, Report a
          // wrong formula. No decimals section: AQL results are
          // integers, so the setting does not apply here.
          CalculatorMenu(
            isBn: isBn,
            shareEnabled: _result != null && _defectsParsed != null,
            onShare: () => _shareAql(isBn),
            onShowFormula: _showFormula,
            onReportError: () => openFeedback(
              context,
              isBn: isBn,
              calculatorName: isBn ? 'AQL স্যাম্পলিং' : 'AQL Sampling',
              details:
                  'Lot ${_lot.text.trim()} • AQL $_aql • Level $_level • Defects ${_defects.text.trim()}',
            ),
          ),
        ],
      ),
      body: ListView(
        controller: _scrollController,
        // Wide screens: the content caps at ~640dp and centres
        // (responsiveHPad) instead of stretching full-width.
        padding: EdgeInsets.fromLTRB(
            responsiveHPad(context), 12, responsiveHPad(context), 24),
        children: [
          // (1) Results FIRST.
          if (_result != null) ...[
            ResultCard(
              isBn: isBn,
              onCopy: (_) => ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(tr('copied', isBn)))),
              onShare: () => _shareAql(isBn),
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
                // Bug 1: no verdict row while the defects value is
                // invalid — a false Pass must never appear.
                if (found != null)
                  rt(
                      tr('verdict', isBn),
                      tr('verdict', isBn),
                      found <= _result!.accept
                          ? tr('pass', isBn)
                          : tr('fail', isBn)),
              ],
            ),
            // Bug 1: the Pass/Fail sentence only exists with a valid
            // defects value.
            if (found != null) ...[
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
              const SizedBox(height: 16),
            ] else
              const SizedBox(height: 16),
          ] else if (_lotTooSmall || _lotInvalid) ...[
            // UX Phase 1, item 1: no result exists for this lot, so the
            // validation message sits WHERE the card would be — the
            // previous sample is gone, never shown as if still valid.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.error_outline,
                    size: 18, color: Theme.of(context).colorScheme.error),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _lotTooSmall
                        ? tr('lotTooSmall', isBn)
                        : fieldErrorMessage(
                            _lotReason ?? InvalidReason.notANumber,
                            FieldKind.positiveInteger,
                            isBn),
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 13,
                        height: 1.4),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          // (2) Calculate card.
          CalculateCard(
            title: tr('calculate', isBn),
            children: [
              NumField(
                  label: tr('lotSize', isBn),
                  controller: _lot,
                  // Round 5 unit rule: the unit lives inside the field
                  // (suffix), the label is the plain name.
                  unit: 'pcs',
                  onChanged: (_) {
                    _userEdited = true;
                    _recompute();
                  }),
              if (_lotInvalid || _lotTooSmall) ...[
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.error_outline,
                        size: 18,
                        color: Theme.of(context).colorScheme.error),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _lotTooSmall
                            ? tr('lotTooSmall', isBn)
                            : fieldErrorMessage(
                                _lotReason ?? InvalidReason.notANumber,
                                FieldKind.positiveInteger,
                                isBn),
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
                // A fresh key on reset so the dropdown actually shows the
                // restored value (initialValue is ignored after first build).
                key: ValueKey('aql-$_aql'),
                initialValue: _aql,
                decoration: InputDecoration(labelText: tr('aqlLevel', isBn)),
                items: ['1.0', '1.5', '2.5', '4.0']
                    .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                    .toList(),
                onChanged: (v) {
                  _aql = v!;
                  _userEdited = true;
                  _recompute();
                },
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                key: ValueKey('level-$_level'),
                initialValue: _level,
                decoration:
                    InputDecoration(labelText: tr('inspectionLevel', isBn)),
                items: ['G1', 'G2', 'G3']
                    .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                    .toList(),
                onChanged: (v) {
                  _level = v!;
                  _userEdited = true;
                  _recompute();
                },
              ),
              const SizedBox(height: 10),
              NumField(
                label: tr('defectsFound', isBn),
                controller: _defects,
                onChanged: (_) {
                  // The verdict line below reads this field, so the page
                  // must rebuild as the user types — and _recompute
                  // refreshes the defects validation (bug 1) too.
                  _userEdited = true;
                  _recompute();
                },
              ),
              if (_defectsInvalid) ...[
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.error_outline,
                        size: 18,
                        color: Theme.of(context).colorScheme.error),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tr('invalidDefects', isBn),
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontSize: 13,
                            height: 1.4),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          // UX Phase 1, item 3: same bar as the generic page — a filled
          // "Save Result" is the primary action, Reset small on the
          // right; the button itself briefly reads "Saved" after a save.
          Row(
            children: [
              Expanded(
                child: PressableScale(
                  child: FilledButton.icon(
                      onPressed: () => _calculate(isBn),
                      icon: Icon(_justSaved ? Icons.check : Icons.history,
                          size: 18),
                      // Narrower horizontal padding than the theme's
                      // 24dp: at 2.0x the Bangla label is ~640dp wide
                      // and the button's inner Row overflowed by 2px on
                      // 320dp phones even with the FittedBox.
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 16),
                      ),
                      label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(tr(
                              _justSaved ? 'savedResult' : 'saveResult',
                              isBn)))),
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
          // (3) Related calculators.
          RelatedCalculators(
            currentId: 'tt-aql',
            isBn: isBn,
            onTap: (id) => context.push('/calc/$id'),
          ),
          const SizedBox(height: 24),
          // (4) Formula LAST — collapsible, default collapsed.
          FormulaBox(
            key: _formulaKey,
            lines: const [
              'ISO 2859-1 — General Inspection Level II (G2) default'
            ],
            isBn: isBn,
          ),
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
    // Every direction has its reverse (round 5: the swap button needs
    // oz→g too — it was missing, so g→oz could not be swapped).
    'weight': ['kg→lb', 'lb→kg', 'g→oz', 'oz→g'],
    'temperature': ['°C→°F', '°F→°C'],
  };

  /// The formula card, so the ⋮ menu ("সূত্র দেখুন") can expand it and
  /// scroll it into view.
  final _formulaKey = GlobalKey<FormulaBoxState>();
  /// Scroll controller for this page's ListView — _showFormula
  /// scrolls to the end so the lazy-built formula card exists
  /// before expanding it.
  final _scrollController = ScrollController();

  /// Expands the formula card and scrolls it into view (⋮ menu item).
  ///
  /// The card is last in a lazy ListView: on a tall page it may not be
  /// built yet, so its GlobalKey has no state and a plain expand was a
  /// silent no-op (the v1.0.32 result-card caption pushed it below the
  /// fold on sp-strength). Scroll to the end first so it builds, then
  /// expand and bring it into view.
  void _showFormula() {
    if (_formulaKey.currentState == null && _scrollController.hasClients) {
      // Scroll first; expand + reveal once the scroll finishes and the
      // card has been built (chained, so no BuildContext is ever held
      // across an async gap — see _expandAndReveal).
      _scrollController
          .animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          )
          .then((_) {
        if (mounted) _expandAndReveal();
      });
      return;
    }
    _expandAndReveal();
  }

  /// Expands the formula card and brings it into view. Split out of
  /// _showFormula so the BuildContext is used synchronously (no await
  /// before it in this scope).
  void _expandAndReveal() {
    _formulaKey.currentState?.expand();
    final ctx = _formulaKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx,
          duration: const Duration(milliseconds: 300), alignment: 0.0);
    }
  }

  /// Swaps From ↔ To (m→yd becomes yd→m): the entered value stays,
  /// the live result recomputes immediately.
  void _swapDirection() {
    final parts = _dir.split('→');
    if (parts.length != 2) return;
    setState(() => _dir = '${parts[1]}→${parts[0]}');
  }

  /// Shares the conversion (used by the ⋮ menu and the result card).
  Future<void> _shareUnit(double out, bool isBn) async {
    final text = buildShareText(
      title: isBn ? 'ইউনিট কনভার্টার' : 'Unit Converter',
      inputs: [
        (tr('fromValue', isBn), '${_value.text.trim()} ${_dir.split('→').first}'),
      ],
      results: [
        (isBn ? 'ফলাফল' : 'Result',
            '${formatDecimal(out)} ${_dir.split('→').last}'),
      ],
      formula: _dir,
      isBn: isBn,
    );
    await SharePlus.instance.share(ShareParams(
        text: text, subject: isBn ? 'ইউনিট কনভার্টার' : 'Unit Converter'));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(tr('shared', isBn))),
    );
  }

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
      case 'oz→g':
        return UnitConverters.ounceToGram(v);
      case '°C→°F':
        return UnitConverters.celsiusToFahrenheit(v);
      case '°F→°C':
        return UnitConverters.fahrenheitToCelsius(v);
      default:
        return v;
    }
  }

  /// Restores the defaults (100, length, m→yd).
  void _reset() {
    setState(() {
      _value.text = '100';
      _type = 'length';
      _dir = 'm→yd';
    });
  }

  @override
  void dispose() {
    _value.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isBn = ref.watch(isBnProvider);
    final decimals = ref.watch(decimalsProvider);
    setResultDecimals(decimals);
    // A decimals change reformats the converted value on the spot.
    ref.listen<int>(decimalsProvider, (prev, next) {
      if (prev == next) return;
      setResultDecimals(next);
      setState(() {});
    });
    final prefs = ref.read(sharedPrefsProvider);
    final isFav = ref.watch(favoritesProvider).contains('co-unit');
    final scheme = Theme.of(context).colorScheme;
    final v = double.tryParse(_value.text.trim());
    // Bug 9 + UX Phase 1, item 2: a negative (or zero) length or
    // weight is physically meaningless — show no result and the
    // SPECIFIC message in place of the card instead of converting it.
    // A non-number is an error in every mode (previously it silently
    // showed nothing). Temperature is the only converter where
    // negatives and zero are valid. The shared helper judges it, so
    // the rule matches the generic pages.
    final InvalidReason? valueReason;
    if (_value.text.trim().isEmpty) {
      valueReason = null;
    } else if (v == null) {
      valueReason = InvalidReason.notANumber;
    } else if (_type == 'temperature') {
      valueReason = null;
    } else {
      valueReason =
          validateField(_value.text.trim(), FieldKind.positiveNumber);
    }
    final out = (v == null || valueReason != null) ? null : _convert(v);
    return Scaffold(
      appBar: AppBar(
        // The title sits close to the back arrow (was a wide gap).
        titleSpacing: 4,
        title: Text(isBn ? 'ইউনিট কনভার্টার' : 'Unit Converter'),
        actions: [
          // Favourite star, directly visible top-right (not in a menu).
          FavoriteStarButton(
            isFavorite: isFav,
            isBn: isBn,
            onPressed: () {
              ref.read(favoritesProvider.notifier).toggle('co-unit', prefs);
              showFavoriteSnackBar(context, isBn, !isFav);
            },
          ),
          // Round 5: one clear ⋮ menu — Share, Show formula, Report a
          // wrong formula, then the decimal places setting.
          CalculatorMenu(
            isBn: isBn,
            shareEnabled: out != null,
            onShare: () => _shareUnit(out!, isBn),
            onShowFormula: _showFormula,
            onReportError: () => openFeedback(
              context,
              isBn: isBn,
              calculatorName: isBn ? 'ইউনিট কনভার্টার' : 'Unit Converter',
              details: '${_value.text.trim()} $_dir',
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
      body: Column(
        children: [
          // Round 5: NO sticky strip here — the result card sits at the
          // top of the list, so the strip would only duplicate the same
          // number.
          Expanded(
            child: ListView(
              controller: _scrollController,
              // 32dp of air at the scroll end, like the generic page.
              // Wide screens: the content caps at ~640dp and centres
              // (responsiveHPad) instead of stretching full-width.
              padding: EdgeInsets.fromLTRB(
                  responsiveHPad(context), 12, responsiveHPad(context), 32),
              children: [
              // (1) Results FIRST.
              if (out != null) ...[
                ResultCard(
                  isBn: isBn,
                  onCopy: (_) => ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(tr('copied', isBn)))),
                  onShare: () => _shareUnit(out, isBn),
                  results: [
                    CalcResult(
                        labelBn: 'ফলাফল',
                        labelEn: 'Result',
                        value: formatDecimal(out),
                        // Round 5: the big number carries its unit —
                        // "109.36 yd", not a bare number.
                        unit: _dir.split('→').last)
                  ],
                ),
                const SizedBox(height: 16),
              ] else if (valueReason != null) ...[
                // UX Phase 1, item 1: the validation message sits
                // where the result card would be — never a stale
                // conversion from the previous value.
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.error_outline,
                        size: 18, color: scheme.error),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        fieldErrorMessage(valueReason,
                            FieldKind.positiveNumber, isBn),
                        style: TextStyle(
                            color: scheme.error, fontSize: 13, height: 1.4),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
              // (2) Calculate card.
              CalculateCard(
                title: tr('calculate', isBn),
                children: [
                  DropdownButtonFormField<String>(
                    // A fresh key so Reset (and a type change) actually shows
                    // the restored value — initialValue is ignored after the
                    // first build without one.
                    key: ValueKey('type-$_type'),
                    initialValue: _type,
                    // The card is 32dp narrower than the page, so at 2.0x
                    // the widest item ('তাপমাত্রা', 289px) overflowed the
                    // button's row by 27px — expand to fill the width.
                    isExpanded: true,
                    decoration:
                        InputDecoration(labelText: tr('unitType', isBn)),
                    items: [
                      DropdownMenuItem(
                          value: 'length',
                          child: Text(isBn ? 'দৈর্ঘ্য' : 'Length')),
                      DropdownMenuItem(
                          value: 'weight',
                          child: Text(isBn ? 'ওজন' : 'Weight')),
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
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          key: ValueKey('dir-$_dir'),
                          initialValue: _dir,
                          // Same as the type dropdown above: at 2.0x the
                          // longest direction label overflows the button
                          // row — expand to fill the width instead.
                          isExpanded: true,
                          items: _dirs[_type]!
                              .map((d) =>
                                  DropdownMenuItem(value: d, child: Text(d)))
                              .toList(),
                          onChanged: (nv) => setState(() => _dir = nv!),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Swap From ↔ To in one tap (m→yd becomes yd→m): the
                      // value stays, the result recomputes immediately.
                      IconButton(
                        tooltip: tr('swap', isBn),
                        style: IconButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          backgroundColor:
                              scheme.primary.withValues(alpha: 0.12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: Icon(Icons.swap_horiz,
                            size: 26, color: scheme.primary),
                        onPressed: _swapDirection,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  NumField(
                      label: tr('fromValue', isBn),
                      controller: _value,
                      // Round 5 unit rule: the From unit lives inside the
                      // field (suffix), e.g. "100 m".
                      unit: _dir.split('→').first,
                      onChanged: (_) => setState(() {})),
                ],
              ),
              const SizedBox(height: 24),
              // (3) Related calculators.
              RelatedCalculators(
                currentId: 'co-unit',
                isBn: isBn,
                onTap: (id) => context.push('/calc/$id'),
              ),
              const SizedBox(height: 24),
              // (4) Formula LAST — collapsible, default collapsed. The
              // conversion factors live here, one per line.
              FormulaBox(
                key: _formulaKey,
                lines: const [
                  '1 m = 1.0936 yd',
                  '1 yd = 0.9144 m',
                  '1 cm = 0.3937 in',
                  '1 in = 2.54 cm',
                  '1 kg = 2.2046 lb',
                  '1 lb = 0.4536 kg',
                  '1 g = 0.0353 oz',
                  '°F = °C × 9/5 + 32',
                ],
                isBn: isBn,
              ),
              const SizedBox(height: 16),
              ReportErrorButton(
                calculatorName: isBn ? 'ইউনিট কনভার্টার' : 'Unit Converter',
                isBn: isBn,
                details: '${_value.text.trim()} $_dir',
              ),
              ],
            ),
          ),
          // Round 5: the SAME pinned bottom bar as every other
          // calculator screen (same height, style, position) — the
          // old Reset sat alone and tiny inside the list. No history
          // on the unit converter, so the bar holds Reset only.
          // Landscape + keyboard: the bar compacts (6dp padding) so
          // the input list keeps some room (see
          // _compactKeyboardChrome).
          Container(
            padding: _compactKeyboardChrome(context)
                ? const EdgeInsets.fromLTRB(16, 6, 16, 6)
                : const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: BoxDecoration(
              color: scheme.surface,
              border: Border(top: BorderSide(color: scheme.outlineVariant)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _reset,
                      child: Text(tr('reset', isBn)),
                    ),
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
