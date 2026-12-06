// Screenshot-feedback round v1.0.30 (user's 2026-12-06 10:08 +06 feedback
// on the Weaving "Efficiency & Production" page, defaults Actual 90,
// Target 100, PPM 200, Hours 24, PPI 80, Loom RPM 220):
// (6) formula card shows both derivations with ÷100, (1) Share/Copy at
// the right edge of the result header + the % unit baseline-aligned,
// (2) Save is Expanded again + Reset small, (3) input fields have a
// visible fill/border against the card, (4) every wv-efficiency input
// carries a unit, (5) the last field + report link clear the pinned bar.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:texcalc/core/calculators.dart';
import 'package:texcalc/core/providers.dart';
import 'package:texcalc/pages/calculator_page.dart';
import 'package:texcalc/widgets/widgets.dart';

import 'calculator_page_test.dart';

/// Same helper as test/calculator_page_test.dart's pumpCalc, but with the
/// LIGHT theme — pumpCalc always uses dark.
Future<ProviderContainer> pumpCalcLight(
  WidgetTester tester,
  String calcId, {
  double textScale = 1.0,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
  );
  await container.read(decimalsProvider.notifier).load(prefs);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildTheme(Brightness.light),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: CalculatorPage(calcId: calcId),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

/// The button (FilledButton / OutlinedButton) that renders a label:
/// the nearest ButtonStyleButton ancestor of the label text.
Finder buttonFor(String label) => find.ancestor(
      of: find.text(label),
      matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
    );

/// Global Y of a Text's alphabetic baseline (transform-aware, so it
/// stays correct inside the result card's FittedBox at any text scale).
double baselineY(WidgetTester tester, Finder finder) {
  final para = tester.renderObject<RenderParagraph>(finder);
  return para
      .localToGlobal(Offset(
          0, para.computeDistanceToActualBaseline(TextBaseline.alphabetic)))
      .dy;
}

void main() {
  group('formula card (item 6): both derivations with ÷100', () {
    test('wv-efficiency formula shows Picks/min and ÷100, Bn + En', () {
      final def = findCalculator('wv-efficiency')!;
      for (final isBn in [true, false]) {
        final formula = def.formula(isBn);
        expect(formula, contains('Loom Eff% = Actual / Target × 100'));
        expect(formula, contains('Picks/min'));
        expect(formula, contains('Picks/min = Loom RPM × Eff% ÷ 100'));
        expect(formula, contains('(≤ Loom RPM)'));
        expect(
            formula,
            contains(
                'Production (m/day) = (PPM × 60 × Hrs × Eff% ÷ 100) / PPI × 0.0254'));
        // The old text had no ÷100 anywhere — plugging Eff% = 90
        // literally gave 8,229.6 instead of 82.3.
        expect(formula, isNot(contains('Eff%) / PPI')));
      }
      // '•'-separated lines, one per derivation.
      expect(def.formulaLines(true).length, 3);
      expect(def.formulaLines(false).length, 3);
      // The note spells out the trap the old card set.
      expect(def.formulaNote(true), contains('৮,২২৯.৬'));
      expect(def.formulaNote(false), contains('8,229.6'));
    });

    test('registry compute at defaults: 90% / 198 picks/min / 82.3 m/day',
        () {
      final def = findCalculator('wv-efficiency')!;
      final results = def.compute({
        'actual': 90,
        'target': 100,
        'ppm': 200,
        'hours': 24,
        'ppi': 80,
        'rpm': 220,
      }, {});
      // Eff = 90/100×100 = 90%.
      expect(results[0].labelEn, 'Loom Efficiency (%)');
      expect(results[0].value, '90');
      expect(results[0].unit, '%');
      // Production = (200×60×24×0.90)/80×0.0254 = 82.296 → 82.3.
      expect(results[1].labelEn, 'Production (m/day)');
      expect(results[1].value, '82.3');
      expect(results[1].unit, 'm');
      // Picks/min = 220 × 0.90 = 198 (capped at the loom RPM).
      expect(results[2].labelEn, 'Picks/min');
      expect(results[2].value, '198');
    });
  });

  group('result header (item 1)', () {
    testWidgets('Share/Copy sit at the right edge of the result card',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await pumpCalc(tester, 'wv-efficiency');
      final cardRect = tester.getRect(find.byType(ResultCard));
      final copyRect = tester.getRect(find.ancestor(
        of: find.byIcon(Icons.copy),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      ));
      // The header has 18dp right padding: the Copy button's right
      // edge must land on it (pre-fix it stopped ~60dp short — the
      // Flexible title sized to its own width instead of pushing the
      // buttons right).
      expect(copyRect.right, closeTo(cardRect.right - 18, 1.0));
      final shareRect = tester.getRect(find.ancestor(
        of: find.byIcon(Icons.share),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      ));
      expect(shareRect.right, lessThan(copyRect.left));
      expect(shareRect.left, greaterThan(cardRect.center.dx));
      expect(tester.takeException(), isNull);
    });

    testWidgets('90 % unit is baseline-aligned with the big number',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await pumpCalc(tester, 'wv-efficiency');
      final card = find.byType(ResultCard);
      final valueY = baselineY(tester,
          find.descendant(of: card, matching: find.text('90')));
      final unitY = baselineY(
          tester,
          find.descendant(of: card, matching: find.text('%')).first);
      expect((valueY - unitY).abs(), lessThan(1.0));
    });

    testWidgets('90 % unit stays baseline-aligned at 2.0x text scale',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await pumpCalc(tester, 'wv-efficiency', textScale: 2.0);
      final card = find.byType(ResultCard);
      final valueY = baselineY(tester,
          find.descendant(of: card, matching: find.text('90')));
      final unitY = baselineY(
          tester,
          find.descendant(of: card, matching: find.text('%')).first);
      expect((valueY - unitY).abs(), lessThan(1.0));
      expect(tester.takeException(), isNull);
    });
  });

  group('bottom bar (item 2): Expanded Save + small Reset', () {
    testWidgets('generic page: Save is Expanded, Reset is not',
        (tester) async {
      await pumpCalc(tester, 'wv-efficiency');
      final saveBtn = buttonFor('ইতিহাসে সংরক্ষণ করুন');
      expect(find.ancestor(of: saveBtn, matching: find.byType(Expanded)),
          findsOneWidget);
      final resetBtn = buttonFor('রিসেট');
      expect(find.ancestor(of: resetBtn, matching: find.byType(Expanded)),
          findsNothing);
      // The primary action dominates the bar; Reset stays small.
      expect(tester.getRect(saveBtn).width,
          greaterThan(tester.getRect(resetBtn).width));
      expect(tester.getRect(saveBtn).width, greaterThan(180));
      expect(tester.takeException(), isNull);
    });

    testWidgets('count converter: Save is Expanded, Reset is not',
        (tester) async {
      await pumpCalc(tester, 'sp-count');
      final saveBtn = buttonFor('ইতিহাসে সংরক্ষণ করুন');
      expect(find.ancestor(of: saveBtn, matching: find.byType(Expanded)),
          findsOneWidget);
      expect(
          find.ancestor(
              of: buttonFor('রিসেট'), matching: find.byType(Expanded)),
          findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('AQL page: Save is Expanded, Reset is not',
        (tester) async {
      await pumpCalc(tester, 'tt-aql');
      // The AQL save row lives inside the ListView, below the fold at
      // 800x600 — scroll it into view first, or the row is not built
      // at all (ListView builds lazily).
      await tester.dragUntilVisible(
        find.text('ইতিহাসে সংরক্ষণ করুন'),
        find.byType(ListView),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      final saveBtn = buttonFor('ইতিহাসে সংরক্ষণ করুন');
      expect(find.ancestor(of: saveBtn, matching: find.byType(Expanded)),
          findsOneWidget);
      expect(
          find.ancestor(
              of: buttonFor('রিসেট'), matching: find.byType(Expanded)),
          findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Save bar holds at 2.0x on a 320dp phone (no overflow)',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await pumpCalc(tester, 'wv-efficiency', textScale: 2.0);
      expect(find.text('ইতিহাসে সংরক্ষণ করুন'), findsOneWidget);
      expect(find.text('রিসেট'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('field contrast (item 3): fill + border vs the card', () {
    test('theme: field fill differs from the card; border is visible', () {
      for (final brightness in [Brightness.light, Brightness.dark]) {
        final theme = buildTheme(brightness);
        final deco = theme.inputDecorationTheme;
        final cardColor = theme.cardColor;
        // Fill is never the card surface (the old light fill was
        // plain white = the card — white-on-white).
        expect(deco.fillColor, isNot(cardColor));
        final border = deco.enabledBorder as OutlineInputBorder;
        expect(border.borderSide.color, isNot(deco.fillColor));
        expect(border.borderSide.color, isNot(cardColor));
        // Floating labels are full-contrast onSurface, never faded.
        expect(deco.labelStyle!.color, theme.colorScheme.onSurface);
        expect(deco.floatingLabelStyle!.color, theme.colorScheme.onSurface);
      }
    });

    testWidgets('rendered field uses the distinct fill + border',
        (tester) async {
      await pumpCalc(tester, 'wv-efficiency');
      final theme = buildTheme(Brightness.dark);
      final decorator = tester.widget<InputDecorator>(
          find.byType(InputDecorator).first);
      expect(decorator.decoration.fillColor,
          theme.inputDecorationTheme.fillColor);
      expect(decorator.decoration.fillColor, isNot(theme.cardColor));
      final border =
          decorator.decoration.enabledBorder as OutlineInputBorder;
      expect(border.borderSide.color,
          isNot(theme.inputDecorationTheme.fillColor));
    });

    testWidgets('rendered field uses the distinct fill in light mode too',
        (tester) async {
      await pumpCalcLight(tester, 'wv-efficiency');
      final theme = buildTheme(Brightness.light);
      final decorator = tester.widget<InputDecorator>(
          find.byType(InputDecorator).first);
      expect(decorator.decoration.fillColor,
          theme.inputDecorationTheme.fillColor);
      expect(decorator.decoration.fillColor, isNot(theme.cardColor));
    });
  });

  group('input units (item 4): every wv-efficiency input has its unit', () {
    test('registry: actual/target m/day, hours h; rpm unit is its label',
        () {
      final def = findCalculator('wv-efficiency')!;
      final units = {for (final i in def.inputs) i.key: i.unit};
      expect(units, {
        'actual': 'm/day',
        'target': 'm/day',
        'ppm': 'picks/min',
        'hours': 'h',
        'ppi': '/inch',
        'rpm': '',
      });
      // Loom RPM is the one exception: its unit already lives in the
      // label ("Loom RPM"), so a "RPM" suffix would just repeat it.
      expect(def.inputs.firstWhere((i) => i.key == 'rpm').labelEn,
          contains('RPM'));
    });

    testWidgets('fields show the units as suffixes, in input order',
        (tester) async {
      await pumpCalc(tester, 'wv-efficiency');
      final fields =
          tester.widgetList<TextField>(find.byType(TextField)).toList();
      expect(fields.map((f) => f.decoration?.suffixText).toList(),
          ['m/day', 'm/day', 'picks/min', 'h', '/inch', null]);
    });
  });

  group('scroll end (item 5): last elements clear the pinned bar', () {
    testWidgets('Loom RPM field + report link clear the bar, 360/320dp, '
        'light + dark', (tester) async {
      for (final size in [const Size(360, 640), const Size(320, 640)]) {
        for (final brightness in [Brightness.light, Brightness.dark]) {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          if (brightness == Brightness.light) {
            await pumpCalcLight(tester, 'wv-efficiency');
          } else {
            await pumpCalc(tester, 'wv-efficiency');
          }
          final saveTop =
              tester.getRect(find.text('ইতিহাসে সংরক্ষণ করুন')).top;
          // Last input field (the one the user saw half-cut).
          await tester.dragUntilVisible(
            find.text('লুম RPM'),
            find.byType(ListView),
            const Offset(0, -400),
          );
          await tester.pumpAndSettle();
          expect(tester.getRect(find.text('লুম RPM')).bottom,
              lessThan(saveTop),
              reason: '$size $brightness: Loom RPM field');
          // Very last element: the report link under the formula card.
          await tester.dragUntilVisible(
            find.text('ফর্মুলা ভুল? জানান'),
            find.byType(ListView),
            const Offset(0, -400),
          );
          await tester.pumpAndSettle();
          expect(tester.getRect(find.text('ফর্মুলা ভুল? জানান')).bottom,
              lessThan(saveTop),
              reason: '$size $brightness: report link');
          expect(tester.takeException(), isNull);
        }
      }
    });
  });
}
