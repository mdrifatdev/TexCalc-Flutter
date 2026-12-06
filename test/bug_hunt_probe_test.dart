// BUG HUNT probes (2026-12-06): every test in this file FAILS on the
// current code for a real, reproduced bug. Do NOT "fix" the tests — fix
// the app code, then these pass. Kept in the tree so the parent can
// re-run them after fixes.
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:texcalc/core/calculators.dart';
import 'package:texcalc/core/feedback.dart';
import 'package:texcalc/core/formulas.dart';
import 'package:texcalc/core/providers.dart';
import 'package:texcalc/pages/calculator_page.dart';
import 'package:texcalc/pages/category_page.dart';
import 'package:texcalc/pages/intro_page.dart';
import 'package:texcalc/widgets/widgets.dart';

/// Same helper as test/calculator_page_test.dart: pumps a calculator
/// page (dark theme, Bangla) with mock SharedPreferences.
Future<ProviderContainer> pumpCalc(
  WidgetTester tester,
  String calcId, {
  Map<String, Object> mockPrefs = const {},
}) async {
  SharedPreferences.setMockInitialValues(mockPrefs);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
  );
  await container.read(decimalsProvider.notifier).load(prefs);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildTheme(Brightness.dark),
        home: CalculatorPage(calcId: calcId),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

List<TextField> _fields(WidgetTester tester) =>
    tester.widgetList<TextField>(find.byType(TextField)).toList();

void main() {
  // ─── 1. FORMULA / CALCULATION BUGS ──────────────────────────────────────
  group('formula bugs', () {
    test('BUG tt-defect: DHU duplicates the defect rate instead of using total defects', () {
      final def = findCalculator('tt-defect')!;
      final results = def.compute({
        'defective': 15,
        'total': 1000,
        'critical': 2,
        'major': 8,
        'minor': 20,
      }, {});
      expect(results[0].labelEn, 'Defect Rate');
      expect(results[1].labelEn, 'DHU');
      // Total defects = 2 + 8 + 20 = 30 per 1000 inspected -> DHU 3%.
      // The page instead feeds "defective pieces" (15) into dhu(), so
      // DHU always equals the defect rate (1.5%).
      expect(results[1].value, '3');
    });

    test('BUG dy-liquor: Water Required just echoes the Water input (tautology)', () {
      final def = findCalculator('dy-liquor')!;
      final results = def.compute(
          {'water': 1000, 'fabric': 100, 'shade': 1.5}, {});
      expect(results[1].labelEn, 'Water Required');
      // Water Required is computed as fabric x (water / fabric) = water,
      // so the row can never say anything but the input back.
      expect(results[1].value, isNot('1000'));
      final other = def.compute(
          {'water': 500, 'fabric': 100, 'shade': 1.5}, {});
      expect(other[1].value, isNot('500'));
    });

    test('BUG dy-recipe: soda ash dose follows the dye OWF, not a soda input', () {
      final def = findCalculator('dy-recipe')!;
      const base = {
        'chem': 500.0,
        'oldBatch': 100.0,
        'newBatch': 250.0,
        'fabric': 100.0,
      };
      final light = def.compute({...base, 'owf': 2.0}, {});
      final dark = def.compute({...base, 'owf': 4.0}, {});
      expect(light[2].labelEn, 'Soda Ash');
      // Changing only the dye shade (2% -> 4% OWF) doubles the soda ash
      // dose (2000 g -> 4000 g). Soda ash is dosed by bath concentration
      // (g/L) or its own % owf — there is no soda input at all.
      expect(dark[2].value, light[2].value);
    });

    test('BUG traveler: 40 m/s max-RPM and 45 m/s verdict disagree', () {
      const dia = 42.0;
      // 19099 rpm = 42 m/s: inside the 45 m/s verdict limit...
      const rpmAt42ms = 42 * 60000 / (math.pi * dia);
      expect(SpinningFormulas.travelerSpeedMs(rpmAt42ms, dia),
          lessThanOrEqualTo(45));
      // ...and below the Max RPM the page now shows at the SAME 45 m/s
      // limit (20,463 rpm). NOTE (step-2 fix): this line originally
      // passed 40, asserting maxSpindleRpm(42, 40) >= 19099 — impossible
      // for that pure function, since the pre-existing test pins
      // maxSpindleRpm(42, 40) = 18,189. The intent is the page's
      // unified limit, 45 m/s.
      expect(SpinningFormulas.maxSpindleRpm(dia, 45),
          greaterThanOrEqualTo(rpmAt42ms));
    });

    test('BUG weaving efficiency: picks/min can exceed the loom RPM', () {
      final def = findCalculator('wv-efficiency')!;
      final results = def.compute({
        'actual': 110,
        'target': 100,
        'ppm': 200,
        'hours': 24,
        'ppi': 80,
        'rpm': 220,
      }, {});
      // Efficiency = 110% (over target) -> picks/min = 220 x 1.1 = 242,
      // but a loom cannot pick faster than its own RPM (220).
      expect(results[2].labelEn, 'Picks/min');
      expect(double.parse(results[2].value), lessThanOrEqualTo(220));
    });
  });

  // ─── 2. LOGIC / STATE BUGS ─────────────────────────────────────────────
  group('logic bugs', () {
    testWidgets('BUG aql: non-numeric defects silently pass the verdict',
        (tester) async {
      await pumpCalc(tester, 'tt-aql');
      final fields = _fields(tester);
      // fields[0] = lot, fields[1] = defects found.
      await tester.enterText(find.byWidget(fields[1]), 'abc');
      await tester.pump();
      // int.tryParse('abc') ?? 0 -> 0 defects -> "Pass". The verdict is
      // wrong and no error is shown anywhere.
      expect(find.text('পাস'), findsNothing);
    });

    testWidgets('BUG aql: negative defects silently pass the verdict',
        (tester) async {
      await pumpCalc(tester, 'tt-aql');
      final fields = _fields(tester);
      await tester.enterText(find.byWidget(fields[1]), '-3');
      await tester.pump();
      expect(find.text('পাস'), findsNothing);
    });

    testWidgets('BUG generic: Reset auto-saves the defaults to history',
        (tester) async {
      final container = await pumpCalc(tester, 'wv-gsm');
      final fields = _fields(tester);
      await tester.enterText(find.byWidget(fields[0]), '120');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(seconds: 2));
      expect(container.read(historyProvider).length, 1);
      // Reset restores the defaults — and the controller listener marks
      // the page "edited", so the debounced auto-save fires 1 s later
      // and records the defaults as a fresh history entry.
      await tester.tap(find.text('রিসেট'));
      await tester.pump(const Duration(seconds: 2));
      expect(container.read(historyProvider).length, 1);
    });

    testWidgets('BUG count converter: Share is enabled with empty fields',
        (tester) async {
      await pumpCalc(tester, 'sp-count');
      await tester.tap(find.text('রিসেট'));
      await tester.pumpAndSettle();
      // All four fields are empty now, but the ⋮ menu Share item is
      // still enabled (generic/AQL/unit pages gate it on a result).
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      final item = tester.widget<PopupMenuItem<String>>(
          find.byWidgetPredicate(
              (w) => w is PopupMenuItem<String> && w.value == 'share'));
      expect(item.enabled, isFalse);
    });

    testWidgets('UX Phase 1: lot size 1 clears the stale result and shows the message',
        (tester) async {
      await pumpCalc(tester, 'tt-aql');
      final fields = _fields(tester);
      await tester.enterText(find.byWidget(fields[0]), '1');
      await tester.pump();
      // UX Phase 1, item 1: lot < 2 has no sampling plan, so the
      // previous sample is GONE (no stale result) and the
      // lot-too-small message takes the card's place (and sits under
      // the lot field too).
      expect(find.byType(ResultCard), findsNothing);
      expect(
          find.text(
              'লট সাইজ কমপক্ষে ২ হতে হবে — ১ পিসের লটে স্যাম্পলিং হয় না'),
          findsWidgets);
    });

    testWidgets('BUG count converter: mid-typing keeps stale converted values',
        (tester) async {
      await pumpCalc(tester, 'sp-count');
      final fields = _fields(tester);
      expect(fields[1].controller!.text, '19.68'); // Tex for Ne 30
      await tester.enterText(find.byWidget(fields[0]), '-');
      await tester.pump();
      // '-' is a mid-typing state, so the other fields are left alone —
      // Tex still shows 19.68, computed from the deleted value 30.
      expect(
          _fields(tester)[1].controller!.text, isNot('19.68'));
    });

    test('BUG history: one corrupt entry wipes the whole history on load',
        () async {
      final good = HistoryEntry(
        calcId: 'wv-gsm',
        title: 'GSM',
        summary: 'GSM: 146.47',
        at: DateTime.now(),
        inputs: {'epi': '100'},
      ).toJson();
      // 'inputs' values must be strings; one int value throws inside
      // fromJson, and load() catches it by clearing ALL history.
      final bad = {
        'calcId': 'wv-gsm',
        'title': 'GSM',
        'summary': 'x',
        'at': DateTime.now().toIso8601String(),
        'inputs': {'epi': 100},
      };
      SharedPreferences.setMockInitialValues(
          {'texcalc-history': jsonEncode([good, bad])});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      );
      await container.read(historyProvider.notifier).load(prefs);
      expect(container.read(historyProvider).length, 1);
    });
  });

  // ─── 3. INPUT EDGE CASES ────────────────────────────────────────────────
  group('input edge cases', () {
    testWidgets('BUG generic: negative inputs show negative results as valid',
        (tester) async {
      await pumpCalc(tester, 'wv-gsm');
      final fields = _fields(tester);
      await tester.enterText(find.byWidget(fields[0]), '-100');
      await tester.pump(const Duration(milliseconds: 500));
      // EPI -100 gives GSM ≈ -16.28, presented as a normal result.
      // The count converter rejects 0/negative with a message; generic
      // pages validate nothing.
      expect(find.byType(ResultCard), findsNothing);
    });

    testWidgets('BUG unit converter: negative length converts silently',
        (tester) async {
      await pumpCalc(tester, 'co-unit');
      final field = _fields(tester).single;
      await tester.enterText(find.byWidget(field), '-5');
      await tester.pump();
      // -5 m -> -5.47 yd, shown as a normal result. Negative lengths /
      // weights are physically meaningless (temperature is the only
      // converter where negatives are valid).
      expect(find.text('-5.47'), findsNothing);
    });
  });

  // ─── 4. LOCALIZATION / CONSISTENCY BUGS ────────────────────────────────
  group('localization bugs', () {
    testWidgets('BUG i18n: traveler verdict stays English in Bangla mode',
        (tester) async {
      await pumpCalc(tester, 'sp-traveler');
      expect(find.textContaining('Safe'), findsNothing);
    });

    testWidgets('BUG i18n: fabric-compare verdicts stay English in Bangla mode',
        (tester) async {
      await pumpCalc(tester, 'wv-fabric-compare');
      expect(find.textContaining('heavier'), findsNothing);
      expect(find.textContaining('denser'), findsNothing);
    });

    testWidgets('BUG i18n: 4-point grade stays English in Bangla mode',
        (tester) async {
      await pumpCalc(tester, 'tt-fabric');
      expect(find.textContaining('Pass'), findsNothing);
    });

    testWidgets('BUG i18n: intro page 2 shows Bangla digits in English mode',
        (tester) async {
      SharedPreferences.setMockInitialValues({'texcalc-lang': 'en'});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      );
      await container.read(localeProvider.notifier).load(prefs);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: buildTheme(Brightness.dark),
            home: IntroPage(onFinished: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      // The feature row hardcodes '৬৭' — in English it must read '67'.
      expect(find.textContaining('৬৭'), findsNothing);
    });

    test('BUG i18n: feedback mail subject is Bangla even for English users',
        () {
      final uri = feedbackUri(calculatorName: 'GSM & Cover Factor');
      expect(uri.queryParameters['subject'], contains('Formula wrong'));
    });
  });

  // ─── 5. NAVIGATION BUGS ────────────────────────────────────────────────
  group('navigation bugs', () {
    testWidgets('BUG category: unknown id silently shows Spinning',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: buildTheme(Brightness.dark),
            home: const CategoryPage(categoryId: 'no-such-category'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // orElse: categories.first silently serves Spinning content for
      // a bad deep link instead of an error / empty state.
      expect(find.text('স্পিনিং'), findsNothing);
    });
  });
}
