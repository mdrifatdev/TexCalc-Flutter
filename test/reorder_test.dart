// Layout reorder (v1.0.20 → v1.0.21): results card first, calculate
// card second, formula card last on ALL calculator pages; value + unit
// on one line (the screenshot regression); sticky strip only once the
// result card scrolls out of view; scroll-end clearance with the
// formula card last.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:texcalc/core/feedback.dart';
import 'package:texcalc/core/providers.dart';
import 'package:texcalc/pages/calculator_page.dart';
import 'package:texcalc/widgets/widgets.dart';

/// Pumps a calculator page like pumpCalc, but at a chosen viewport size
/// and theme/language — a tall viewport lets a whole page be asserted
/// at once (all children built, no scrolling needed).
Future<void> pumpCalcReorder(
  WidgetTester tester,
  String calcId, {
  Brightness brightness = Brightness.dark,
  String lang = 'bn',
  double textScale = 1.0,
  Size size = const Size(390, 2600),
  double bottomInset = 0,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues({'texcalc-lang': lang});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
  );
  await container.read(decimalsProvider.notifier).load(prefs);
  await container.read(localeProvider.notifier).load(prefs);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildTheme(brightness),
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
}

/// Asserts the given sections are stacked top-to-bottom in this order
/// (each section's top is below the previous section's top).
void expectStacked(
    WidgetTester tester, List<Finder> sections, String label) {
  var prevTop = -1.0;
  for (final section in sections) {
    final top = tester.getRect(section).top;
    expect(top, greaterThan(prevTop), reason: '$label: out of order');
    prevTop = top;
  }
}

/// The unit sits on the same line as the value: its vertical span is
/// inside the value's vertical span. In the broken version (the user's
/// screenshot: "109.36" on one line, "yd" on the next, both large) the
/// unit's top sat below the value's bottom.
void expectValueUnitOneLine(
    WidgetTester tester, String value, String unit) {
  final card = find.byType(ResultCard);
  final valueRect = tester.getRect(
      find.descendant(of: card, matching: find.text(value)));
  final unitRect = tester.getRect(
      find.descendant(of: card, matching: find.text(unit)));
  expect(unitRect.top, greaterThanOrEqualTo(valueRect.top - 1),
      reason: '$value $unit: unit is above the value');
  expect(unitRect.bottom, lessThanOrEqualTo(valueRect.bottom + 1),
      reason: '$value $unit: unit wrapped below the value');
  expect(unitRect.left, greaterThan(valueRect.left),
      reason: '$value $unit: unit is not to the right of the value');
}

void main() {
  group('new order: results first, calculate second, formula last', () {
    testWidgets('generic page: result, calculate, related, formula, report',
        (tester) async {
      await pumpCalcReorder(tester, 'wv-gsm');
      expectStacked(tester, [
        find.byType(ResultCard),
        find.byType(CalculateCard),
        find.byType(RelatedCalculators),
        find.byType(FormulaBox),
        find.byType(ReportErrorButton),
      ], 'wv-gsm');
    });

    testWidgets('count converter: calculate (fields are the result), '
        'related, formula, report', (tester) async {
      await pumpCalcReorder(tester, 'sp-count');
      // No separate ResultCard here — the four count fields ARE the
      // result, so the calculate card is first.
      expect(find.byType(ResultCard), findsNothing);
      expectStacked(tester, [
        find.byType(CalculateCard),
        find.byType(RelatedCalculators),
        find.byType(FormulaBox),
        find.byType(ReportErrorButton),
      ], 'sp-count');
    });

    testWidgets('AQL page: result, calculate, related, formula, report',
        (tester) async {
      await pumpCalcReorder(tester, 'tt-aql');
      expectStacked(tester, [
        find.byType(ResultCard),
        find.byType(CalculateCard),
        find.byType(RelatedCalculators),
        find.byType(FormulaBox),
        find.byType(ReportErrorButton),
      ], 'tt-aql');
    });

    testWidgets('unit converter: result, calculate, related, formula, report',
        (tester) async {
      await pumpCalcReorder(tester, 'co-unit');
      expectStacked(tester, [
        find.byType(ResultCard),
        find.byType(CalculateCard),
        find.byType(RelatedCalculators),
        find.byType(FormulaBox),
        find.byType(ReportErrorButton),
      ], 'co-unit');
    });

    testWidgets('unit converter in English (the screenshot case)',
        (tester) async {
      await pumpCalcReorder(tester, 'co-unit', lang: 'en');
      expectStacked(tester, [
        find.byType(ResultCard),
        find.byType(CalculateCard),
        find.byType(RelatedCalculators),
        find.byType(FormulaBox),
        find.byType(ReportErrorButton),
      ], 'co-unit en');
      // English labels, same order. ('Result' is both the card header
      // and the result label, so it is not unique — check the others.)
      expect(find.text('Calculate'), findsOneWidget);
      expect(find.text('Formula'), findsOneWidget);
    });
  });

  group('value + unit on one line (screenshot regression)', () {
    testWidgets('100 m → 109.36 yd: one line at 360dp, both themes, 2.0x',
        (tester) async {
      for (final brightness in [Brightness.dark, Brightness.light]) {
        await pumpCalcReorder(tester, 'co-unit',
            brightness: brightness,
            textScale: 2.0,
            size: const Size(360, 800));
        expect(tester.takeException(), isNull,
            reason: 'co-unit $brightness @2.0x');
        expectValueUnitOneLine(tester, '109.36', 'yd');
      }
    });

    testWidgets('GSM 146.47 g/m²: one line at 360dp, both themes, 2.0x',
        (tester) async {
      for (final brightness in [Brightness.dark, Brightness.light]) {
        await pumpCalcReorder(tester, 'wv-gsm',
            brightness: brightness,
            textScale: 2.0,
            size: const Size(360, 800));
        expect(tester.takeException(), isNull,
            reason: 'wv-gsm $brightness @2.0x');
        expectValueUnitOneLine(tester, '146.47', 'g/m²');
      }
    });

    testWidgets('value + unit stay on one line at 1.0x too',
        (tester) async {
      await pumpCalcReorder(tester, 'co-unit', size: const Size(360, 800));
      expectValueUnitOneLine(tester, '109.36', 'yd');
    });
  });

  group('sticky strip follows the result card, not the scroll top', () {
    testWidgets('hidden at scroll 0, shown after scrolling, hidden again '
        'when scrolled back', (tester) async {
      await pumpCalcReorder(tester, 'wv-gsm', size: const Size(390, 844));
      // At scroll 0 the strip would duplicate the result card.
      expect(find.byType(StickyResultStrip), findsNothing);
      await tester.drag(find.byType(ListView), const Offset(0, -900));
      await tester.pumpAndSettle();
      // The result card has scrolled out of view — the strip takes over.
      expect(find.byType(StickyResultStrip), findsOneWidget);
      expect(find.descendant(
              of: find.byType(StickyResultStrip),
              matching: find.text('146.47')),
          findsOneWidget);
      // Scroll back to the top: the card is back, the strip goes away.
      await tester.drag(find.byType(ListView), const Offset(0, 900));
      await tester.pumpAndSettle();
      expect(find.byType(StickyResultStrip), findsNothing);
    });

    testWidgets('strip never appears on pages without one (unit converter)',
        (tester) async {
      await pumpCalcReorder(tester, 'co-unit', size: const Size(390, 844));
      await tester.drag(find.byType(ListView), const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(find.byType(StickyResultStrip), findsNothing);
    });
  });

  group('scroll-end clearance with the formula card last', () {
    testWidgets('generic page: report link clears the bar at 48dp inset',
        (tester) async {
      await pumpCalcReorder(tester, 'wv-gsm',
          size: const Size(360, 640), bottomInset: 48);
      await tester.dragUntilVisible(
        find.text('ফর্মুলা ভুল? জানান'),
        find.byType(ListView),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      // Make sure we are at the absolute bottom.
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();
      final reportBottom =
          tester.getRect(find.text('ফর্মুলা ভুল? জানান')).bottom;
      final resetTop = tester.getRect(find.text('রিসেট')).top;
      expect(reportBottom, lessThan(resetTop),
          reason: 'formula card must clear the pinned bar');
      expect(tester.takeException(), isNull);
    });

    testWidgets('unit converter: report link clears the bar at 48dp inset',
        (tester) async {
      await pumpCalcReorder(tester, 'co-unit',
          size: const Size(360, 640), bottomInset: 48);
      await tester.dragUntilVisible(
        find.text('ফর্মুলা ভুল? জানান'),
        find.byType(ListView),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();
      final reportBottom =
          tester.getRect(find.text('ফর্মুলা ভুল? জানান')).bottom;
      final resetTop = tester.getRect(find.text('রিসেট')).top;
      expect(reportBottom, lessThan(resetTop),
          reason: 'formula card must clear the pinned bar');
      expect(tester.takeException(), isNull);
    });
  });
}
