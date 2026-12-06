// Calculator-page round (v1.0.19): formula card, computed fields,
// blue save button + auto-save, decimals, example button, related
// calculators, report label, 0/negative errors, sticky result strip.
//
// Covers the user's Bangla feedback on the Yarn Count Converter page
// (2026-12-05) and the sticky-strip follow-up.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:texcalc/core/calculators.dart';
import 'package:texcalc/core/providers.dart';
import 'package:texcalc/pages/calculator_page.dart';
import 'package:texcalc/widgets/widgets.dart';

/// Pumps a calculator page the way the app shows it (dark theme, Bangla),
/// with mock SharedPreferences. Returns the container so tests can read
/// providers (history, decimals) directly.
Future<ProviderContainer> pumpCalc(
  WidgetTester tester,
  String calcId, {
  Map<String, Object> mockPrefs = const {},
  double textScale = 1.0,
  double bottomInset = 0,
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
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            viewInsets: EdgeInsets.only(bottom: bottomInset),
          ),
          child: child!,
        ),
        home: CalculatorPage(calcId: calcId),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

/// The result card shows the value and its unit as two separate Texts
/// on one line (v1.0.21: the old combined '109.36 yd' Text wrapped the
/// unit onto a second line). Assert both, scoped to the ResultCard.
void expectResultValue(WidgetTester tester, String value, String unit) {
  final card = find.byType(ResultCard);
  expect(find.descendant(of: card, matching: find.text(value)),
      findsOneWidget);
  expect(find.descendant(of: card, matching: find.text(unit)),
      findsOneWidget);
}

/// The four input fields on the count-converter page, in order
/// Ne, Tex, Denier, Nm.
List<TextField> countFields(WidgetTester tester) =>
    tester.widgetList<TextField>(find.byType(TextField)).toList();

void main() {
  group('formula card: one line per formula, collapsible', () {
    testWidgets('generic page shows each formula on its own line',
        (tester) async {
      await pumpCalc(tester, 'sp-strength');
      // The formula card is last now (v1.0.21 reorder) — scroll it
      // into view before asserting or tapping its header, and let the
      // scroll settle before tapping (a fling can move the target).
      await tester.dragUntilVisible(
        find.text('সূত্র'),
        find.byType(ListView),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      // Default: collapsed — the formulas are hidden, the header is not.
      expect(find.text('সূত্র'), findsOneWidget);
      expect(find.text('RKM = Strength × Ne × 0.0064'), findsNothing);
      // Tap the header to expand.
      await tester.tap(find.text('সূত্র'));
      await tester.pumpAndSettle();
      // Each formula is its own Text widget — never joined mid-line.
      expect(find.text('RKM = Strength × Ne × 0.0064'), findsOneWidget);
      expect(find.text('CSP = Count × Strength'), findsOneWidget);
      // The plain explanation for a new student is shown with it.
      expect(find.textContaining('সুতার শক্তি'), findsOneWidget);
      // Tap again to collapse.
      await tester.tap(find.text('সূত্র'));
      await tester.pumpAndSettle();
      expect(find.text('RKM = Strength × Ne × 0.0064'), findsNothing);
    });

    testWidgets('count converter formulas are one per line with notes',
        (tester) async {
      await pumpCalc(tester, 'sp-count');
      await tester.dragUntilVisible(
        find.text('সূত্র'),
        find.byType(ListView),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      expect(find.text('সূত্র'), findsOneWidget);
      expect(find.text('Tex = 590.5 / Ne'), findsNothing);
      await tester.tap(find.text('সূত্র'));
      await tester.pumpAndSettle();
      expect(find.text('Tex = 590.5 / Ne'), findsOneWidget);
      expect(find.text('Denier = 5315 / Ne'), findsOneWidget);
      expect(find.text('Nm = Ne × 1.693'), findsOneWidget);
      // The Ne explanation paragraph is there for new students.
      expect(find.textContaining('হাংক কয়টি'), findsOneWidget);
    });

    testWidgets('unit converter lists all 8 conversion lines',
        (tester) async {
      await pumpCalc(tester, 'co-unit');
      await tester.dragUntilVisible(
        find.text('সূত্র'),
        find.byType(ListView),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('সূত্র'));
      await tester.pumpAndSettle();
      expect(find.text('1 m = 1.0936 yd'), findsOneWidget);
      expect(find.text('°F = °C × 9/5 + 32'), findsOneWidget);
    });
  });

  group('count converter: computed fields, values, errors', () {
    testWidgets('Ne = 30 gives the user-verified values', (tester) async {
      await pumpCalc(tester, 'sp-count');
      final fields = countFields(tester);
      expect(fields[0].controller!.text, '30');
      expect(fields[1].controller!.text, '19.68');
      expect(fields[2].controller!.text, '177.17');
      expect(fields[3].controller!.text, '50.79');
    });

    testWidgets('computed fields are tinted, the typed field is not',
        (tester) async {
      await pumpCalc(tester, 'sp-count');
      final fields = countFields(tester);
      final tint =
          buildTheme(Brightness.dark).colorScheme.primary.withValues(alpha: 0.10);
      // Ne is the typed source — no computed tint.
      expect(fields[0].decoration!.fillColor, isNull);
      // Tex, Denier, Nm are computed — light blue tint + a legend line.
      for (final f in fields.sublist(1)) {
        expect(f.decoration!.fillColor, tint);
      }
      expect(
        find.text('নীল ফিল্ডগুলো স্বয়ংক্রিয়ভাবে গণনা করা'),
        findsOneWidget,
      );
    });

    testWidgets('copy icon on each result field copies its value',
        (tester) async {
      await pumpCalc(tester, 'sp-count');
      expect(find.byTooltip('কপি'), findsNWidgets(4));
      await tester.tap(find.byTooltip('কপি').at(1));
      await tester.pumpAndSettle();
      expect(find.text('কপি হয়েছে!'), findsOneWidget);
    });

    testWidgets('example button fills Ne = 30', (tester) async {
      await pumpCalc(tester, 'sp-count');
      final fields = countFields(tester);
      await tester.enterText(find.byType(TextField).first, '20');
      await tester.pumpAndSettle();
      // 590.5 / 20 = 29.525, which the double rounds to 29.52.
      expect(fields[1].controller!.text, '29.52');
      await tester.dragUntilVisible(
        find.text('উদাহরণ: Ne = 30'),
        find.byType(ListView),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('উদাহরণ: Ne = 30'));
      await tester.pumpAndSettle();
      expect(fields[0].controller!.text, '30');
      expect(fields[1].controller!.text, '19.68');
    });

    testWidgets('0 and negative show a clear Bangla error, no crash',
        (tester) async {
      await pumpCalc(tester, 'sp-count');
      final fields = countFields(tester);
      await tester.enterText(find.byType(TextField).first, '0');
      await tester.pumpAndSettle();
      // Specific zero message now (under the field + in the error row),
      // not the old combined "০ বা ঋণাত্মক" text.
      expect(
        find.text('০ দেওয়া যাবে না — ধনাত্মক সংখ্যা দিন'),
        findsWidgets,
      );
      // Stale values are cleared, not left behind.
      expect(fields[1].controller!.text, isEmpty);
      await tester.enterText(find.byType(TextField).first, '-5');
      await tester.pumpAndSettle();
      expect(
        find.text('ঋণাত্মক মান দেওয়া যাবে না'),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);
      // A half-typed '1.2.3' is a different, clear message.
      await tester.enterText(find.byType(TextField).first, '1.2.3');
      await tester.pumpAndSettle();
      expect(find.text('শুধু সংখ্যা লিখুন — অক্ষর বা চিহ্ন নয়'),
          findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('reset clears every field at once', (tester) async {
      await pumpCalc(tester, 'sp-count');
      final fields = countFields(tester);
      await tester.tap(find.text('রিসেট'));
      await tester.pumpAndSettle();
      for (final f in fields) {
        expect(f.controller!.text, isEmpty);
      }
    });

    testWidgets('star is directly visible in the AppBar', (tester) async {
      await pumpCalc(tester, 'sp-count');
      expect(find.byType(FavoriteStarButton), findsOneWidget);
      await tester.tap(find.byType(FavoriteStarButton));
      await tester.pumpAndSettle();
      expect(find.text('প্রিয়তে যোগ হয়েছে'), findsOneWidget);
    });
  });

  group('save button + auto-save', () {
    // v1.0.30 (screenshot feedback, item 2): the manual save is the
    // PRIMARY action again — an Expanded button filling the bar, not
    // the small secondary button round 5 shrank it to. (The silent
    // auto-save still covers history; the manual button is the visible
    // primary action.) FilledButton.icon builds a
    // _FilledButtonWithIcon subtype, so byType(FilledButton)
    // (exact-type match) cannot find it — match with `is` instead.
    testWidgets('Expanded "সংরক্ষণ করুন" button saves to history',
        (tester) async {
      final container = await pumpCalc(tester, 'sp-strength');
      expect(container.read(historyProvider), isEmpty);
      final button = find.ancestor(
        of: find.text('সংরক্ষণ করুন'),
        matching: find.byWidgetPredicate((w) => w is FilledButton),
      );
      expect(button, findsOneWidget);
      // Expanded again: it fills the bar (800px test surface), far
      // wider than the small Reset button beside it.
      expect(find.ancestor(of: button, matching: find.byType(Expanded)),
          findsOneWidget);
      expect(tester.getSize(button).width, greaterThan(400));
      expect(tester.getSize(button).width,
          greaterThan(tester.getSize(find.ancestor(
            of: find.text('রিসেট'),
            matching: find.byWidgetPredicate((w) => w is OutlinedButton),
          )).width));
      expect(find.descendant(of: button, matching: find.byIcon(Icons.history)),
          findsOneWidget);
      await tester.tap(find.text('সংরক্ষণ করুন'));
      await tester.pumpAndSettle();
      // UX Phase 1: the confirmation is inline on the button now (its
      // label flips to "Saved"), not a snackbar.
      expect(find.text('সংরক্ষিত হয়েছে'), findsOneWidget);
      expect(container.read(historyProvider), hasLength(1));
      // The inline state reverts after ~2 s.
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('সংরক্ষণ করুন'), findsOneWidget);
    });

    testWidgets('auto-save fires once per input set, then dedupes',
        (tester) async {
      final container = await pumpCalc(tester, 'sp-strength');
      expect(container.read(historyProvider), isEmpty);
      // Opening the page alone never saves — only edits do.
      await tester.pump(const Duration(seconds: 2));
      expect(container.read(historyProvider), isEmpty);
      // Type a new strength: live result, then the debounced save.
      // pumpAndSettle alone stops once frames settle, so the 1 s
      // auto-save timer needs explicit time pumps to fire.
      await tester.enterText(find.byType(TextField).first, '100');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(container.read(historyProvider), hasLength(1));
      // Waiting longer adds nothing — same inputs, no new entry.
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(container.read(historyProvider), hasLength(1));
      // A different input set saves again.
      await tester.enterText(find.byType(TextField).first, '110');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(container.read(historyProvider), hasLength(2));
    });

    testWidgets('reset restores defaults on the generic page',
        (tester) async {
      await pumpCalc(tester, 'sp-strength');
      await tester.enterText(find.byType(TextField).first, '100');
      await tester.pumpAndSettle();
      expect(find.text('19.2'), findsWidgets);
      await tester.tap(find.text('রিসেট'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField).first).controller!.text,
        '120',
      );
    });
  });

  group('decimal places setting', () {
    test('formatDecimal follows 2 / 3 / 4 places', () {
      setResultDecimals(2);
      expect(formatDecimal(19.6833), '19.68');
      expect(formatDecimal(146.4753), '146.48');
      expect(formatDecimal(3600), '3600');
      setResultDecimals(3);
      expect(formatDecimal(19.6833), '19.683');
      expect(formatDecimal(23.04447), '23.044');
      setResultDecimals(4);
      expect(formatDecimal(19.6833), '19.6833');
      expect(formatDecimal(23.04447), '23.0445');
      // Clamped to 2–4; a stray 0 or 9 cannot break formatting.
      setResultDecimals(0);
      expect(resultDecimals, 2);
      setResultDecimals(9);
      expect(resultDecimals, 4);
      setResultDecimals(2);
    });

    testWidgets('3 decimals reformats the RKM result on the page',
        (tester) async {
      await pumpCalc(tester, 'sp-strength', mockPrefs: {'texcalc-decimals': 3});
      expect(find.text('23.044'), findsWidgets);
    });

    testWidgets('the ⋮ menu changes decimals and persists them',
        (tester) async {
      final container = await pumpCalc(tester, 'sp-strength');
      expect(find.text('23.04'), findsWidgets);
      // Round 5: the ⋮ menu is one clear menu now (tooltip 'মেনু'),
      // with the decimals section inside it.
      await tester.tap(find.byTooltip('মেনু'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('3 দশমিক ঘর'));
      await tester.pumpAndSettle();
      expect(find.text('23.044'), findsWidgets);
      final prefs = container.read(sharedPrefsProvider);
      expect(prefs.getInt('texcalc-decimals'), 3);
    });

    testWidgets('Ne = 30 Tex is 19.683 at 3 decimals', (tester) async {
      await pumpCalc(tester, 'sp-count', mockPrefs: {'texcalc-decimals': 3});
      final fields = countFields(tester);
      expect(fields[1].controller!.text, '19.683');
      expect(fields[2].controller!.text, '177.167');
      expect(fields[3].controller!.text, '50.79');
    });
  });

  group('sticky result strip', () {
    testWidgets('single-result page shows the strip at 52px',
        (tester) async {
      await pumpCalc(tester, 'wv-gsm');
      // v1.0.21: the strip is hidden at scroll 0 — it would duplicate
      // the result card that sits at the top. Scroll down until the
      // card leaves the view, then the strip appears.
      expect(find.byType(StickyResultStrip), findsNothing);
      await tester.drag(find.byType(ListView), const Offset(0, -900));
      await tester.pumpAndSettle();
      final strip = find.byType(StickyResultStrip);
      expect(strip, findsOneWidget);
      expect(tester.getSize(strip).height, 52);
      expect(find.descendant(of: strip, matching: find.text('জিএসএম')),
          findsOneWidget);
      // 6 x 23.25 x 1.05 = 146.475, which the double rounds to 146.47.
      expect(find.descendant(of: strip, matching: find.text('146.47')),
          findsOneWidget);
      // The number fades on change, not jumps.
      expect(
        find.descendant(of: strip, matching: find.byType(AnimatedSwitcher)),
        findsOneWidget,
      );
    });

    testWidgets('clearing the inputs hides the strip (no result to mirror)',
        (tester) async {
      await pumpCalc(tester, 'wv-gsm');
      // Scroll just far enough for the result card to leave the view
      // (the card's bottom is ~293px, so 300px of scroll hides it) —
      // a full scroll to the bottom would dispose the input fields.
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(find.byType(StickyResultStrip), findsOneWidget);
      // Clear the first input: no result exists any more, so the
      // result card — and the strip that mirrors it — disappear.
      await tester.enterText(find.byType(TextField).first, '');
      await tester.pumpAndSettle();
      expect(find.byType(StickyResultStrip), findsNothing);
    });

    testWidgets('strip stays visible with the keyboard open',
        (tester) async {
      await pumpCalc(tester, 'wv-gsm', bottomInset: 300);
      // Scroll down so the strip appears (hidden at scroll 0).
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(find.byType(StickyResultStrip), findsOneWidget);
      // The strip sits above the scrollable list, so the keyboard
      // opening never covers it.
      expect(tester.takeException(), isNull);
    });

    testWidgets('multi-result calculators get no strip', (tester) async {
      await pumpCalc(tester, 'sp-count');
      expect(find.byType(StickyResultStrip), findsNothing);
      await pumpCalc(tester, 'sp-twist');
      expect(find.byType(StickyResultStrip), findsNothing);
    });

    // Round 5: the unit converter has NO strip — its result card sits
    // right below the inputs, so the strip only duplicated the number.
    testWidgets('unit converter has no strip (result card is the result)',
        (tester) async {
      await pumpCalc(tester, 'co-unit');
      expect(find.byType(StickyResultStrip), findsNothing);
      // The card itself carries the value WITH its unit now — as two
      // Texts on one line (see expectResultValue).
      expectResultValue(tester, '109.36', 'yd');
    });
  });

  group('related calculators', () {
    test('cross-links come first, then same category, max 4', () {
      final spCount = relatedCalculators('sp-count').map((d) => d.id).toList();
      expect(spCount.length, 4);
      expect(spCount.sublist(0, 2), ['co-unit', 'wv-gsm']);
      expect(spCount, isNot(contains('sp-count')));
      final unit = relatedCalculators('co-unit').map((d) => d.id).toList();
      expect(unit, ['sp-count', 'wv-gsm']);
      final gsm = relatedCalculators('wv-gsm').map((d) => d.id).toList();
      expect(gsm.first, 'sp-count');
    });

    testWidgets('section renders below the result', (tester) async {
      await pumpCalc(tester, 'sp-strength');
      await tester.dragUntilVisible(
        find.text('সম্পর্কিত ক্যালকুলেটর'),
        find.byType(ListView),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      expect(find.text('সম্পর্কিত ক্যালকুলেটর'), findsOneWidget);
      expect(find.text('টুইস্ট (TPI & TF)'), findsOneWidget);
    });

    testWidgets('tapping a related calculator navigates to it',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      );
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, __) => const Scaffold(
              body: Center(child: Text('home')),
            ),
          ),
          GoRoute(
            path: '/calc/:id',
            builder: (_, s) =>
                CalculatorPage(calcId: s.pathParameters['id']!),
          ),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            theme: buildTheme(Brightness.dark),
            routerConfig: router,
          ),
        ),
      );
      router.go('/calc/sp-strength');
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        find.text('টুইস্ট (TPI & TF)'),
        find.byType(ListView),
        const Offset(0, -400),
      );
      // Let the scroll settle: dragUntilVisible can leave a fling
      // running and the tap would miss the moving target.
      await tester.pumpAndSettle();
      await tester.tap(find.text('টুইস্ট (TPI & TF)'));
      await tester.pumpAndSettle();
      // The twist page's own TPI input proves we arrived there (the
      // TF label also appears as a result label, so it is not unique).
      expect(find.text('TPI (TF বের করতে)'), findsOneWidget);
    });
  });

  group('AQL and unit converter pages', () {
    testWidgets('AQL has a star, save + reset, and related section',
        (tester) async {
      await pumpCalc(tester, 'tt-aql');
      expect(find.byType(FavoriteStarButton), findsOneWidget);
      // The save row sits below the result + calculate cards now
      // (v1.0.21 reorder) — scroll it into view first.
      await tester.dragUntilVisible(
        find.text('সংরক্ষণ করুন'),
        find.byType(ListView),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      expect(find.text('সংরক্ষণ করুন'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, '2000');
      await tester.pumpAndSettle();
      await tester.tap(find.text('রিসেট'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField).first).controller!.text,
        '1000',
      );
      await tester.dragUntilVisible(
        find.text('ফর্মুলা ভুল? জানান'),
        find.byType(ListView),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      expect(find.text('ফর্মুলা ভুল? জানান'), findsOneWidget);
    });

    testWidgets('unit converter has a star and a reset', (tester) async {
      await pumpCalc(tester, 'co-unit');
      expect(find.byType(FavoriteStarButton), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, '50');
      await tester.pumpAndSettle();
      await tester.tap(find.text('রিসেট'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField).first).controller!.text,
        '100',
      );
      await tester.dragUntilVisible(
        find.text('ফর্মুলা ভুল? জানান'),
        find.byType(ListView),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      expect(find.text('ফর্মুলা ভুল? জানান'), findsOneWidget);
    });
  });

  group('report link label', () {
    testWidgets('every calculator page says "ফর্মুলা ভুল? জানান"',
        (tester) async {
      await pumpCalc(tester, 'sp-strength');
      await tester.dragUntilVisible(
        find.text('ফর্মুলা ভুল? জানান'),
        find.byType(ListView),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      expect(find.text('ফর্মুলা ভুল? জানান'), findsOneWidget);
      expect(find.text('ভুল রিপোর্ট করুন'), findsNothing);
    });
  });

  group('large fonts', () {
    testWidgets('calculator page survives 1.3x and 2.0x text scaling',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await pumpCalc(tester, 'sp-count', textScale: 1.3);
      expect(tester.takeException(), isNull);
      await pumpCalc(tester, 'wv-gsm', textScale: 2.0);
      expect(tester.takeException(), isNull);
      await pumpCalc(tester, 'sp-strength', textScale: 2.0);
      expect(tester.takeException(), isNull);
    });
  });
}
