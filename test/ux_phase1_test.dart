// UX Phase 1 (v1.0.32) tests: AQL stale-result fix, field-level
// validation, Save Result + inline confirmation, result-card hierarchy
// + label-unit cleanup, search keywords + recent searches.
//
// Every behaviour change in the review gets a test here. The AQL
// lot-size-1 probe lives in bug_hunt_probe_test.dart (updated for the
// new rule: no stale card, message in the card's place).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:texcalc/core/calculators.dart';
import 'package:texcalc/core/localization.dart';
import 'package:texcalc/core/providers.dart';
import 'package:texcalc/core/validation.dart';
import 'package:texcalc/pages/calculator_page.dart';
import 'package:texcalc/pages/home_page.dart';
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

/// Same helper as test/home_dashboard_test.dart, but returns the
/// container and also loads recent searches.
Future<ProviderContainer> pumpHome(
  WidgetTester tester, {
  Map<String, Object> mockPrefs = const {},
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues(mockPrefs);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
  );
  await container.read(favoritesProvider.notifier).load(prefs);
  await container.read(historyProvider.notifier).load(prefs);
  await container.read(recentSearchesProvider.notifier).load(prefs);
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, __) => const HomePage()),
      GoRoute(
        path: '/category/:id',
        builder: (_, s) => Scaffold(
          body: Center(child: Text('cat:${s.pathParameters['id']}')),
        ),
      ),
      GoRoute(
        path: '/calc/:id',
        builder: (_, s) =>
            Scaffold(body: Text('calc:${s.pathParameters['id']}')),
      ),
      GoRoute(
        path: '/knowledge',
        builder: (_, __) =>
            const Scaffold(body: Text('knowledge')),
      ),
    ],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        theme: buildTheme(Brightness.dark),
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  // ─── ITEM 2: FIELD-LEVEL VALIDATION ───────────────────────────────────
  group('validateField per input type', () {
    test('percentage: 0-100, with the specific 0-100 message', () {
      expect(validateField('101', FieldKind.percentage),
          InvalidReason.aboveMax);
      expect(validateField('150', FieldKind.percentage),
          InvalidReason.aboveMax);
      expect(validateField('100', FieldKind.percentage), isNull);
      expect(validateField('0', FieldKind.percentage), isNull);
      expect(validateField('-1', FieldKind.percentage),
          InvalidReason.negative);
      expect(validateField('abc', FieldKind.percentage),
          InvalidReason.notANumber);
      expect(
          fieldErrorMessage(InvalidReason.aboveMax, FieldKind.percentage, false),
          'Must be between 0 and 100%');
      expect(
          fieldErrorMessage(InvalidReason.negative, FieldKind.percentage, true),
          '০ থেকে ১০০-এর মধ্যে হতে হবে');
    });

    test('positive integer (count / lot size / quantity)', () {
      const kind = FieldKind.positiveInteger;
      expect(validateField('30', kind), isNull);
      expect(validateField('30.5', kind), InvalidReason.notAnInteger);
      expect(validateField('0', kind), InvalidReason.zero);
      expect(validateField('-3', kind), InvalidReason.negative);
      expect(validateField('abc', kind), InvalidReason.notANumber);
      expect(validateField('', kind), isNull); // still typing
      expect(fieldErrorMessage(InvalidReason.notAnInteger, kind, false),
          'Enter a whole number — no decimals');
      expect(fieldErrorMessage(InvalidReason.notAnInteger, kind, true),
          'পূর্ণ সংখ্যা লিখুন — দশমিক নয়');
    });

    test('positive number (GSM / weight / length): zero is an error', () {
      const kind = FieldKind.positiveNumber;
      expect(validateField('180', kind), isNull);
      expect(validateField('0.28', kind), isNull);
      expect(validateField('0', kind), InvalidReason.zero);
      expect(validateField('-5', kind), InvalidReason.negative);
      expect(fieldErrorMessage(InvalidReason.zero, kind, false),
          'Zero is not allowed — enter a positive number');
      expect(fieldErrorMessage(InvalidReason.zero, kind, true),
          '০ দেওয়া যাবে না — ধনাত্মক সংখ্যা দিন');
      expect(fieldErrorMessage(InvalidReason.notANumber, kind, false),
          'Enter numbers only — no letters or symbols');
    });

    test('non-negative integer (defects found): 0 is fine', () {
      const kind = FieldKind.nonNegativeInteger;
      expect(validateField('0', kind), isNull);
      expect(validateField('15', kind), isNull);
      expect(validateField('-1', kind), InvalidReason.negative);
      expect(validateField('1.5', kind), InvalidReason.notAnInteger);
    });

    test('fieldKindFor classifies registry inputs', () {
      expect(
          fieldKindFor(key: 'eff', unit: '%', labelEn: 'Efficiency'),
          FieldKind.percentage);
      expect(
          fieldKindFor(key: 'waste', unit: '%', labelEn: 'Waste'),
          FieldKind.percentage);
      expect(
          fieldKindFor(key: 'count', unit: 'Ne', labelEn: 'Count'),
          FieldKind.positiveInteger);
      expect(
          fieldKindFor(key: 'ne', unit: 'Ne', labelEn: 'Count'),
          FieldKind.positiveInteger);
      expect(
          fieldKindFor(key: 'defects', unit: '', labelEn: 'Defects Found'),
          FieldKind.nonNegativeInteger);
      expect(
          fieldKindFor(key: 'gsm', unit: 'g/m²', labelEn: 'GSM'),
          FieldKind.positiveNumber);
      expect(
          fieldKindFor(key: 'weight', unit: 'kg', labelEn: 'Weight'),
          FieldKind.positiveNumber);
      // A performance rating above 100 is legitimate (SMV ships with
      // a 110 default) — it must NOT be capped at 100.
      expect(
          fieldKindFor(
              key: 'rating', unit: '%', labelEn: 'Performance Rating'),
          FieldKind.positiveNumber);
      expect(validateField('110', FieldKind.positiveNumber), isNull);
      // Downtime 0 means "no stoppage" — legitimate.
      expect(
          fieldKindFor(key: 'downtime', unit: 'min', labelEn: 'Downtime'),
          FieldKind.nonNegativeNumber);
      expect(validateField('0', FieldKind.nonNegativeNumber), isNull);
    });

    test('registry invariant: no shipped default violates its own rule',
        () {
      for (final def in allCalculators) {
        for (final input in def.inputs) {
          final d = input.defaultValue;
          if (d == null) continue;
          final kind = fieldKindFor(
              key: input.key, unit: input.unit, labelEn: input.labelEn);
          expect(validateField(d.toString(), kind), isNull,
              reason: '${def.id}.${input.key} default $d kind $kind');
        }
      }
    });
  });

  // ─── ITEM 1: NO STALE RESULTS ─────────────────────────────────────────
  group('invalid input never shows a stale result', () {
    testWidgets('generic: efficiency 150 clears the card + specific error',
        (tester) async {
      await pumpCalc(tester, 'sp-production');
      // A valid result is on screen first (this is the "stale" one).
      expect(find.byType(ResultCard), findsOneWidget);
      final fields = _fields(tester);
      // inputs: speed, tf, count, eff, hours, hank — eff is [3].
      await tester.enterText(find.byWidget(fields[3]), '150');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(find.byType(ResultCard), findsNothing);
      // Specific message, under the field AND in place of the card.
      expect(find.text('০ থেকে ১০০-এর মধ্যে হতে হবে'), findsWidgets);
      expect(find.text('সঠিক সংখ্যা লিখুন — ইনপুটে শুধু সংখ্যা দিন'),
          findsNothing);
    });

    testWidgets('generic: fractional count is an inline integer error',
        (tester) async {
      await pumpCalc(tester, 'sp-twist');
      expect(find.byType(ResultCard), findsOneWidget);
      final fields = _fields(tester);
      // inputs: tf, ne, tpi — ne is [1].
      await tester.enterText(find.byWidget(fields[1]), '30.5');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(find.byType(ResultCard), findsNothing);
      expect(find.text('পূর্ণ সংখ্যা লিখুন — দশমিক নয়'), findsWidgets);
    });

    testWidgets('generic: zero weight is an inline error, no stale card',
        (tester) async {
      await pumpCalc(tester, 'sp-roving');
      expect(find.byType(ResultCard), findsOneWidget);
      final fields = _fields(tester);
      // inputs: weight, length, yarnLen, count — weight is [0].
      await tester.enterText(find.byWidget(fields[0]), '0');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(find.byType(ResultCard), findsNothing);
      expect(find.text('০ দেওয়া যাবে না — ধনাত্মক সংখ্যা দিন'),
          findsWidgets);
    });

    testWidgets('AQL: non-numeric lot shows the specific error, no card',
        (tester) async {
      await pumpCalc(tester, 'tt-aql');
      expect(find.byType(ResultCard), findsOneWidget);
      final fields = _fields(tester);
      // '--' passes the field's [0-9.-] filter but is not a number.
      await tester.enterText(find.byWidget(fields[0]), '--');
      await tester.pump();
      expect(find.byType(ResultCard), findsNothing);
      expect(find.text('শুধু সংখ্যা লিখুন — অক্ষর বা চিহ্ন নয়'),
          findsWidgets);
    });

    testWidgets('AQL: fractional lot is an integer error, no card',
        (tester) async {
      await pumpCalc(tester, 'tt-aql');
      final fields = _fields(tester);
      await tester.enterText(find.byWidget(fields[0]), '1.5');
      await tester.pump();
      expect(find.byType(ResultCard), findsNothing);
      expect(find.text('পূর্ণ সংখ্যা লিখুন — দশমিক নয়'), findsWidgets);
    });

    testWidgets(
        'AQL: invalid defects shows no verdict but the (current) sample stays',
        (tester) async {
      await pumpCalc(tester, 'tt-aql');
      final fields = _fields(tester);
      await tester.enterText(find.byWidget(fields[1]), '-3');
      await tester.pump();
      // The sample size does not depend on defects, so it is current,
      // not stale — the card stays, but no Pass/Fail verdict appears.
      expect(find.byType(ResultCard), findsOneWidget);
      expect(find.text('পাস'), findsNothing);
      expect(find.text('ফেল'), findsNothing);
      expect(find.text('ডিফেক্ট সংখ্যা ০ বা তার বেশি পূর্ণ সংখ্যা হতে হবে'),
          findsOneWidget);
    });

    testWidgets('count converter: zero shows the specific error',
        (tester) async {
      await pumpCalc(tester, 'sp-count');
      final fields = _fields(tester);
      await tester.enterText(find.byWidget(fields[0]), '0');
      await tester.pump();
      expect(find.text('০ দেওয়া যাবে না — ধনাত্মক সংখ্যা দিন'),
          findsOneWidget);
    });

    testWidgets('unit converter: zero length shows the error, no card',
        (tester) async {
      await pumpCalc(tester, 'co-unit');
      expect(find.byType(ResultCard), findsOneWidget);
      final fields = _fields(tester);
      await tester.enterText(find.byWidget(fields[0]), '0');
      await tester.pump();
      expect(find.byType(ResultCard), findsNothing);
      expect(find.text('০ দেওয়া যাবে না — ধনাত্মক সংখ্যা দিন'),
          findsOneWidget);
    });

    testWidgets('unit converter: negative length shows the error, no card',
        (tester) async {
      await pumpCalc(tester, 'co-unit');
      final fields = _fields(tester);
      await tester.enterText(find.byWidget(fields[0]), '-5');
      await tester.pump();
      expect(find.byType(ResultCard), findsNothing);
      expect(
          find.text('ঋণাত্মক মান দেওয়া যাবে না'), findsOneWidget);
    });
  });

  // ─── ITEM 3: SAVE RESULT + INLINE CONFIRMATION ────────────────────────
  group('Save Result button', () {
    testWidgets('renamed to short "সংরক্ষণ করুন", saves + inline Saved',
        (tester) async {
      final container = await pumpCalc(tester, 'sp-strength');
      expect(find.text('সংরক্ষণ করুন'), findsOneWidget);
      expect(find.text('ইতিহাসে সংরক্ষণ করুন'), findsNothing);
      expect(container.read(historyProvider), isEmpty);
      await tester.tap(find.text('সংরক্ষণ করুন'));
      await tester.pump();
      // Inline confirmation ON the button — no snackbar needed.
      expect(find.text('সংরক্ষিত হয়েছে'), findsOneWidget);
      expect(container.read(historyProvider).length, 1);
      // ...and it reverts to Save Result after ~2 s.
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('সংরক্ষণ করুন'), findsOneWidget);
      expect(find.text('সংরক্ষিত হয়েছে'), findsNothing);
    });

    testWidgets('Save is a filled primary button, Reset is outlined',
        (tester) async {
      await pumpCalc(tester, 'sp-strength');
      final save = find.ancestor(
        of: find.text('সংরক্ষণ করুন'),
        matching: find.byWidgetPredicate((w) => w is FilledButton),
      );
      expect(save, findsOneWidget);
      final reset = find.ancestor(
        of: find.text('রিসেট'),
        matching: find.byWidgetPredicate((w) => w is OutlinedButton),
      );
      expect(reset, findsOneWidget);
    });

    test('localization: Save Result is short in both languages', () {
      expect(tr('saveResult', true), 'সংরক্ষণ করুন');
      expect(tr('saveResult', false), 'Save Result');
      expect(tr('savedResult', true), 'সংরক্ষিত হয়েছে');
      expect(tr('savedResult', false), 'Saved');
    });
  });

  // ─── ITEM 4: RESULT CARD + LABEL CLEANUP ──────────────────────────────
  group('result card hierarchy and label cleanup', () {
    testWidgets('caption "বর্তমান ইনপুট অনুযায়ী" sits under the result',
        (tester) async {
      await pumpCalc(tester, 'wv-gsm');
      expect(find.text('বর্তমান ইনপুট অনুযায়ী'), findsOneWidget);
      expect(tr('basedOnInputs', false), 'Based on current inputs');
    });

    testWidgets('Copy + Share icons have tooltips', (tester) async {
      await pumpCalc(tester, 'wv-gsm');
      expect(find.byTooltip('কপি'), findsOneWidget);
      expect(find.byTooltip('শেয়ার'), findsOneWidget);
    });

    testWidgets('menu "Show formula" works even when the card starts '
        'below the fold', (tester) async {
      // Regression: the v1.0.32 result-card caption pushed the formula
      // card out of the lazy ListView's built range on sp-strength, so
      // the old expand-then-scroll was a silent no-op (round5 menu
      // test failed). _showFormula now scrolls to the end first.
      await pumpCalc(tester, 'sp-strength');
      await tester.tap(find.byTooltip('মেনু'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('সূত্র দেখুন'));
      await tester.pumpAndSettle();
      expect(find.text('RKM = Strength × Ne × 0.0064'), findsOneWidget);
    });

    test('no result label repeats its own unit in parentheses', () {
      final paren = RegExp(r'^.* \(([^()]*)\)$');
      // Deliberate exception: the Bangla paren of this one carries a
      // qualifier, not just the unit — 'সুতা/পিস (ওয়েস্টসহ, মিটার)'
      // would lose 'ওয়েস্টসহ' if stripped (see the label audit).
      const allowlisted = {'Thread per Piece with Waste (m)'};
      for (final def in allCalculators) {
        if (def.inputs.any((i) => i.defaultValue == null)) continue;
        final raw = {
          for (final i in def.inputs) i.key: i.defaultValue.toString()
        };
        final results = tryCompute(def, raw);
        if (results == null) continue;
        for (final r in results) {
          if (allowlisted.contains(r.labelEn)) continue;
          final m = paren.firstMatch(r.labelEn);
          if (m != null) {
            expect(m.group(1), isNot(r.unit),
                reason: '${def.id}: "${r.labelEn}" unit "${r.unit}"');
          }
        }
      }
    });

    test('true duplications are gone, real qualifiers are kept', () {
      // Stripped (unit now shows next to the value): Blend Ratio was
      // 'Blend Ratio (%)' with unit '%'.
      final quality = findCalculator('sp-quality')!;
      final q = quality.compute({
        'feed': 1,
        'delivery': 8,
        'fiberA': 60,
        'total': 100,
        'input': 100,
        'output': 92,
      }, {});
      expect(q.map((r) => r.labelEn), contains('Blend Ratio'));
      expect(q.firstWhere((r) => r.labelEn == 'Blend Ratio').unit, '%');
      expect(q.map((r) => r.labelEn), contains('Waste'));
      // Kept: Count (Ne) vs (Tex) vs (Denier) vs (Nm) differ ONLY by
      // the parenthetical — it is the qualifier, not a duplication.
      final dia = findCalculator('sp-yarn-dia')!;
      final d = dia.compute({'ne': 30, 'dia': 0.166}, {});
      expect(d.map((r) => r.labelEn), contains('Count (Ne)'));
      final doubling = findCalculator('sp-doubling')!;
      final dd = doubling.compute({'ne1': 30, 'ne2': 30}, {});
      expect(dd.map((r) => r.labelEn), contains('Resultant Count (Ne)'));
      expect(dd.map((r) => r.labelEn), contains('Resultant Count (Tex)'));
      // Kept: Max RPM's parenthetical states the speed limit.
      final traveler = findCalculator('sp-traveler')!;
      final t = traveler.compute({'rpm': 18000, 'ringDia': 42}, {});
      expect(t.map((r) => r.labelEn).any((l) => l.startsWith('Max RPM (at ')),
          isTrue);
      // Stripped pair: both traveler speeds are now 'Traveler Speed',
      // told apart by the unit next to the value.
      final speeds =
          t.where((r) => r.labelEn == 'Traveler Speed').toList();
      expect(speeds.map((r) => r.unit).toSet(), {'m/min', 'm/s'});
      // Moved: Loop Density's unit lives in the unit slot now.
      final gsm = findCalculator('kn-gsm')!;
      final g = gsm.compute(
          {'wpi': 22, 'cpi': 28, 'sl': 0.28, 'tex': 20}, {});
      final loop = g.firstWhere((r) => r.labelEn == 'Loop Density');
      expect(loop.unit, '/cm²');
    });
  });

  // ─── ITEM 5: SEARCH KEYWORDS + RECENT SEARCHES ────────────────────────
  group('search keywords', () {
    test('formula terms match: GSM, TPI, SMV, OEE', () {
      expect(searchCalculators('GSM').map((c) => c.id),
          containsAll(['wv-gsm', 'kn-gsm']));
      expect(searchCalculators('TPI').map((c) => c.id),
          contains('sp-twist'));
      expect(searchCalculators('SMV').map((c) => c.id),
          contains('ie-smv'));
      expect(searchCalculators('OEE').map((c) => c.id),
          contains('ie-oee'));
    });

    test('units match: tex finds the count converter', () {
      expect(searchCalculators('tex').map((c) => c.id),
          contains('sp-count'));
      expect(searchCalculators('kg').length, greaterThan(10));
      expect(searchCalculators('%').length, greaterThan(10));
    });

    test('Bangla keywords match: ওজন, উৎপাদন, কাউন্ট', () {
      expect(searchCalculators('ওজন').map((c) => c.id),
          contains('sp-roving'));
      expect(searchCalculators('উৎপাদন').map((c) => c.id),
          contains('sp-production'));
      expect(searchCalculators('কাউন্ট').map((c) => c.id),
          contains('sp-count'));
    });

    test('category names match, without leaking across categories', () {
      // 11 spinning + 4 spinning-prep (its category id contains
      // 'spinning' — a substring search is supposed to include it).
      expect(searchCalculators('spinning').length, 15);
      expect(searchCalculators('spinning').map((c) => c.id),
          contains('sp-count'));
      expect(searchCalculators('gsm', categoryId: 'spinning'), isEmpty);
    });
  });

  group('recent searches (local only)', () {
    test('persist, most-recent-first, deduped; blanks ignored', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      );
      final notifier = container.read(recentSearchesProvider.notifier);
      await notifier.add('GSM', prefs);
      await notifier.add('ওজন', prefs);
      await notifier.add('GSM', prefs);
      expect(container.read(recentSearchesProvider), ['GSM', 'ওজন']);
      // Reload from the same prefs: the list persisted.
      final container2 = ProviderContainer(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      );
      await container2.read(recentSearchesProvider.notifier).load(prefs);
      expect(container2.read(recentSearchesProvider), ['GSM', 'ওজন']);
      await notifier.add(' ', prefs);
      await notifier.add('a', prefs);
      expect(container.read(recentSearchesProvider), ['GSM', 'ওজন']);
    });

    testWidgets('Search tab shows recent searches as chips',
        (tester) async {
      await pumpHome(tester,
          mockPrefs: {
            'texcalc-recent-searches': ['GSM']
          });
      await tester.tap(find.text('খুঁজুন'));
      await tester.pumpAndSettle();
      expect(find.text('সাম্প্রতিক খোঁজ'), findsOneWidget);
      expect(find.text('GSM'), findsOneWidget);
      // Tapping the chip runs that search again.
      await tester.tap(find.text('GSM'));
      await tester.pumpAndSettle();
      expect(find.text('জিএসএম ও কভার ফ্যাক্টর'), findsWidgets);
    });

    testWidgets('submitting a search records it, then the chip appears',
        (tester) async {
      final container = await pumpHome(tester);
      await tester.tap(find.text('খুঁজুন'));
      await tester.pumpAndSettle();
      await tester.enterText(
          find.byKey(const ValueKey('searchTabField')), 'tex');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(container.read(recentSearchesProvider), contains('tex'));
      // Clear the field: the recent chip is now offered.
      await tester.tap(find.byTooltip('মুছুন'));
      await tester.pumpAndSettle();
      expect(find.text('tex'), findsOneWidget);
    });

    testWidgets('search results show category + short description',
        (tester) async {
      await pumpHome(tester);
      await tester.enterText(
          find.byKey(const ValueKey('homeSearchField')), 'gsm');
      await tester.pumpAndSettle();
      // e.g. "উইভিং • জিএসএম, রিড, ওজন, এফিশিয়েন্সি ও প্রডাকশন".
      expect(find.textContaining('উইভিং •'), findsWidgets);
    });
  });
}
