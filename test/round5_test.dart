// Design-feedback round 5 (v1.0.19 → v1.0.20): opaque sticky strip +
// input-count gating, unit in the result card, scroll-end clearance,
// one unit rule everywhere, unit converter pinned bar + swap button,
// ⋮ menu contents, Bangla audit. (The small secondary save button
// round 5 introduced was reverted in v1.0.30 — screenshot feedback:
// Save is Expanded again, the primary action.)
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:texcalc/core/calculators.dart';
import 'package:texcalc/core/formulas.dart';
import 'package:texcalc/core/providers.dart';
import 'package:texcalc/pages/calculator_page.dart';
import 'package:texcalc/pages/category_page.dart';
import 'package:texcalc/pages/home_page.dart';
import 'package:texcalc/widgets/widgets.dart';

import 'calculator_page_test.dart';

/// Pumps the Home tab the way the app shows it (Bangla by default),
/// at a phone size with an optional text scale.
Future<void> pumpHomeBn(
  WidgetTester tester, {
  double textScale = 1.0,
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  // The one-time offline snackbar is suppressed: at 2.0x text scale it
  // grows tall enough to cover the ListView's centre, so drag-based
  // scrolling cannot hit the list. In real use it shows once, on the
  // very first launch.
  SharedPreferences.setMockInitialValues({'texcalc-offline-seen': true});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
  );
  await container.read(favoritesProvider.notifier).load(prefs);
  await container.read(historyProvider.notifier).load(prefs);
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, __) => const HomePage()),
      GoRoute(
        path: '/category/:id',
        builder: (_, s) => CategoryPage(categoryId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/calc/:id',
        builder: (_, s) => CalculatorPage(calcId: s.pathParameters['id']!),
      ),
    ],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        theme: buildTheme(Brightness.dark),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('sticky strip: opaque + gated by input count', () {
    testWidgets('strip background is fully opaque (no see-through)',
        (tester) async {
      await pumpCalc(tester, 'wv-gsm');
      // v1.0.21: the strip is hidden at scroll 0 — scroll down until
      // the result card leaves the view, then it appears.
      expect(find.byType(StickyResultStrip), findsNothing);
      await tester.drag(find.byType(ListView), const Offset(0, -900));
      await tester.pumpAndSettle();
      final strip = find.byType(StickyResultStrip);
      expect(strip, findsOneWidget);
      // The strip's own Container paints a solid primaryContainer —
      // scrolled content must never show through it.
      final container = tester.widget<Container>(
        find.descendant(of: strip, matching: find.byType(Container)).first,
      );
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.color!.a, 1.0);
      expect(decoration.color,
          buildTheme(Brightness.dark).colorScheme.primaryContainer);
      // And the formula card below it is never clipped by the strip.
      final header = tester.getRect(find.text('সূত্র'));
      expect(header.top, greaterThanOrEqualTo(tester.getRect(strip).bottom));
    });

    test('strip gating: 19 keepers, Roll Length keeps it, short pages lose it',
        () {
      final keepers =
          allCalculators.where((d) => d.showStickyStrip).toList();
      expect(keepers.length, 19);
      expect(keepers.map((d) => d.id),
          containsAll(['wv-roll', 'wv-gsm', 'sp-production']));
      // Short calculators (1–2 inputs) lose the strip even though they
      // have a single main result.
      for (final id in ['sp-traveler', 'sp-doubling', 'tt-sample-gsm', 'pr-repeat']) {
        expect(findCalculator(id)!.showStickyStrip, isFalse, reason: id);
      }
      // Multi-result calculators never had it.
      expect(findCalculator('sp-twist')!.showStickyStrip, isFalse);
    });

    testWidgets('Roll Length keeps the strip; 2-input pages do not',
        (tester) async {
      await pumpCalc(tester, 'wv-roll');
      // v1.0.21: the strip is hidden at scroll 0 — scroll down so the
      // result card leaves the view, then it appears.
      expect(find.byType(StickyResultStrip), findsNothing);
      await tester.drag(find.byType(ListView), const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(find.byType(StickyResultStrip), findsOneWidget);
      await pumpCalc(tester, 'sp-doubling');
      expect(find.byType(StickyResultStrip), findsNothing);
      await pumpCalc(tester, 'tt-sample-gsm');
      expect(find.byType(StickyResultStrip), findsNothing);
    });
  });

  group('unit rule: label is the name, unit is the field suffix', () {
    test('no input label carries a unit in parentheses', () {
      // Every parenthesised unit that used to live in a label.
      final unitParens = RegExp(
          r'\((%|Ne|RPM|cm|cm²|g/L|g/m|g/ml|g/m²|grains/yd|lbs|mm|m²|inch|kg|yards|g|picks|picks/inch|picks/min|pcs|per unit|per inch|per kg|m|m/min|minutes|min|min/pc|litres|ends/inch|stitches/inch|cords/cm|ইঞ্চি|কেজি|গজ|গ্রাম|পিকস|পিকস/ইঞ্চি|পিকস/মিনিট|পিস|প্রতি ইউনিট|প্রতি ইঞ্চি|প্রতি কেজি|মিটার|মিটার/মিনিট|মিনিট|মিনিট/পিস|লিটার|এন্ডস/ইঞ্চি|স্টিচ/ইঞ্চি|কর্ড/cm)\)');
      var withUnit = 0;
      for (final def in allCalculators) {
        for (final input in def.inputs) {
          expect(input.labelBn, isNot(matches(unitParens)),
              reason: '${def.id}.${input.key} Bn: ${input.labelBn}');
          expect(input.labelEn, isNot(matches(unitParens)),
              reason: '${def.id}.${input.key} En: ${input.labelEn}');
          if (input.unit.isNotEmpty) withUnit++;
        }
      }
      // 220 of 317 inputs now carry a unit suffix (was 208 of 305;
      // v1.0.30 added m/day to Actual/Target Production and h to
      // Hours/day on wv-efficiency — screenshot feedback, item 4;
      // the garments costing round added 12 more: SMV/min + Eff%/OH%
      // on gm-cm-salary, Profit%/Commission% on gm-fob, and cm/cm/cm/
      // cm/g/m²/per kg/% on gm-fabric-tshirt).
      expect(withUnit, 220);
    });

    test('Roll Length follows the rule; notes stay in the label', () {
      final roll = findCalculator('wv-roll')!;
      final weight = roll.inputs.firstWhere((i) => i.key == 'weight');
      expect(weight.labelBn, 'রোল ওজন');
      expect(weight.labelEn, 'Roll Weight');
      expect(weight.unit, 'kg');
      final gsm = roll.inputs.firstWhere((i) => i.key == 'gsm');
      expect(gsm.labelBn, 'GSM');
      expect(gsm.unit, 'g/m²');
      final width = roll.inputs.firstWhere((i) => i.key == 'width');
      expect(width.labelBn, 'প্রস্থ');
      expect(width.unit, 'm');
      // Notes are NOT units: they stay in the label.
      final twist = findCalculator('sp-twist')!;
      final tpi = twist.inputs.firstWhere((i) => i.key == 'tpi');
      expect(tpi.labelBn, contains('(TF বের করতে)'));
      expect(tpi.unit, '/inch');
    });

    test('ounceToGram is the exact reverse of gramToOunce', () {
      expect(UnitConverters.ounceToGram(1), closeTo(28.3495, 0.0001));
      expect(UnitConverters.ounceToGram(100), closeTo(2834.95, 0.01));
      expect(UnitConverters.gramToOunce(UnitConverters.ounceToGram(7)),
          closeTo(7, 0.0001));
    });
  });

  group('scroll-end clearance above the pinned bar', () {
    testWidgets('Roll Length: last item clears the bar at 48dp inset',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await pumpCalc(tester, 'wv-roll', bottomInset: 48);
      await tester.dragUntilVisible(
        find.text('সম্পর্কিত ক্যালকুলেটর'),
        find.byType(ListView),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      // The pinned bar's top is the save button's top minus its 12dp
      // bar padding; the last list item must end above it.
      final saveTop =
          tester.getRect(find.text('সংরক্ষণ করুন')).top;
      final relatedBottom =
          tester.getRect(find.text('সম্পর্কিত ক্যালকুলেটর')).bottom;
      expect(relatedBottom, lessThan(saveTop));
      // The ListView itself ends where the bar begins — content can
      // never slide behind the bar.
      final listBottom = tester.getRect(find.byType(ListView)).bottom;
      expect(listBottom, lessThanOrEqualTo(saveTop));
      expect(tester.takeException(), isNull);
    });
  });

  group('unit converter: pinned bar + swap', () {
    testWidgets('Reset lives in the pinned bar, visible without scrolling',
        (tester) async {
      await pumpCalc(tester, 'co-unit');
      // The bar is a sibling below the ListView, so Reset is on
      // screen from the first frame — no scrolling needed.
      expect(find.text('রিসেট'), findsOneWidget);
      final resetTop = tester.getRect(find.text('রিসেট')).top;
      final listBottom = tester.getRect(find.byType(ListView)).bottom;
      expect(resetTop, greaterThanOrEqualTo(listBottom));
      // The formula card is fully readable now that the strip is gone —
      // it sits last (v1.0.21 reorder), so scroll it into view first.
      expect(find.byType(StickyResultStrip), findsNothing);
      await tester.dragUntilVisible(
        find.text('সূত্র'),
        find.byType(ListView),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      final header = tester.getRect(find.text('সূত্র'));
      expect(header.top, greaterThan(0));
      await tester.tap(find.text('রিসেট'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField).first).controller!.text,
        '100',
      );
    });

    testWidgets('Value field shows the From unit as a suffix',
        (tester) async {
      await pumpCalc(tester, 'co-unit');
      final field =
          tester.widget<TextField>(find.byType(TextField).first);
      expect(field.decoration?.suffixText, 'm');
      // The big result number carries its unit too (value + unit are
      // separate Texts on one line — see expectResultValue).
      expectResultValue(tester, '109.36', 'yd');
    });

    testWidgets('swap turns m→yd into yd→m, value preserved',
        (tester) async {
      await pumpCalc(tester, 'co-unit');
      expectResultValue(tester, '109.36', 'yd');
      await tester.tap(find.byIcon(Icons.swap_horiz));
      await tester.pumpAndSettle();
      // Direction flipped, value kept, result recomputed live.
      expect(find.text('yd→m'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField).first).controller!.text,
        '100',
      );
      expect(
        tester.widget<TextField>(find.byType(TextField).first)
            .decoration?.suffixText,
        'yd',
      );
      expectResultValue(tester, '91.44', 'm');
      // Swap back: the original conversion returns.
      await tester.tap(find.byIcon(Icons.swap_horiz));
      await tester.pumpAndSettle();
      expect(find.text('m→yd'), findsOneWidget);
      expectResultValue(tester, '109.36', 'yd');
    });

    testWidgets('swap works on g→oz too (oz→g added)', (tester) async {
      await pumpCalc(tester, 'co-unit');
      // Switch to weight, then pick g→oz in the direction dropdown.
      await tester.tap(find.byType(DropdownButtonFormField<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('ওজন').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<String>).at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.text('g→oz').last);
      await tester.pumpAndSettle();
      expectResultValue(tester, '3.53', 'oz');
      await tester.tap(find.byIcon(Icons.swap_horiz));
      await tester.pumpAndSettle();
      expect(find.text('oz→g'), findsOneWidget);
      expectResultValue(tester, '2834.95', 'g');
    });
  });

  group('⋮ menu contents', () {
    testWidgets('generic page menu: share, formula, report, decimals',
        (tester) async {
      await pumpCalc(tester, 'sp-strength');
      await tester.tap(find.byTooltip('মেনু'));
      await tester.pumpAndSettle();
      expect(find.text('শেয়ার করুন'), findsOneWidget);
      expect(find.text('সূত্র দেখুন'), findsOneWidget);
      expect(find.text('ফর্মুলা ভুল? জানান'), findsOneWidget);
      expect(find.text('দশমিক স্থান'), findsOneWidget);
      expect(find.text('2 দশমিক ঘর'), findsOneWidget);
      expect(find.text('3 দশমিক ঘর'), findsOneWidget);
      expect(find.text('4 দশমিক ঘর'), findsOneWidget);
      // "Show formula" expands the card and scrolls it into view.
      await tester.tap(find.text('সূত্র দেখুন'));
      await tester.pumpAndSettle();
      expect(find.text('RKM = Strength × Ne × 0.0064'), findsOneWidget);
    });

    testWidgets('AQL menu has no decimals section (integer results)',
        (tester) async {
      await pumpCalc(tester, 'tt-aql');
      await tester.tap(find.byTooltip('মেনু'));
      await tester.pumpAndSettle();
      expect(find.text('শেয়ার করুন'), findsOneWidget);
      expect(find.text('সূত্র দেখুন'), findsOneWidget);
      expect(find.text('ফর্মুলা ভুল? জানান'), findsOneWidget);
      expect(find.text('দশমিক স্থান'), findsNothing);
    });
  });

  group('Bangla audit: no overflow at 1.0x and 2.0x', () {
    testWidgets('home in Bangla at 2.0x', (tester) async {
      await pumpHomeBn(tester, textScale: 2.0);
      expect(tester.takeException(), isNull);
      // Scroll to the end: the category grid must survive too.
      await tester.dragUntilVisible(
        find.text('আই.ই.'),
        find.byType(ListView).first,
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('home ⋮ menu opens at 2.0x without overflow', (tester) async {
      await pumpHomeBn(tester, textScale: 2.0);
      await tester.tap(find.byTooltip('মেনু'));
      await tester.pumpAndSettle();
      expect(find.text('ফিডব্যাক দিন'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('calculator pages in Bangla at 1.0x and 2.0x',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final id in ['sp-count', 'wv-gsm', 'wv-roll', 'co-unit', 'tt-aql']) {
        await pumpCalc(tester, id, textScale: 1.0);
        expect(tester.takeException(), isNull, reason: '$id @1.0x');
        await pumpCalc(tester, id, textScale: 2.0);
        expect(tester.takeException(), isNull, reason: '$id @2.0x');
      }
    });

    testWidgets('unit suffixes do not clip at 2.0x (g/m² and friends)',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      // Roll Length shows kg, g/m² and m suffixes side by side.
      await pumpCalc(tester, 'wv-roll', textScale: 2.0);
      expect(tester.takeException(), isNull);
      // At 2.0x the result card is tall, so the input fields start
      // below the fold (v1.0.21 reorder) — scroll them into view
      // before reading their suffixes.
      await tester.dragUntilVisible(
        find.text('রোল ওজন'),
        find.byType(ListView),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final fields = tester.widgetList<TextField>(find.byType(TextField));
      expect(fields.map((f) => f.decoration?.suffixText).toList(),
          ['kg', 'g/m²', 'm']);
    });
  });
}
