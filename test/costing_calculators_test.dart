// Garments Costing + SMV round: the four new garments calculators
// (gm-smv-ops, gm-cm-salary, gm-fob, gm-fabric-tshirt) and the two
// custom pages (SMV breakdown, FOB Cost Sheet).
//
// The pure engine is covered by costing_test.dart; these tests cover
// the registry entries — their compute paths, the half-chest doubling
// on gm-fabric-tshirt, the sequential profit-then-commission on
// gm-fob, the overheadPct path on gm-cm-salary — plus the cross-links
// and the two custom pages (pump + Save to History).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:texcalc/core/calculators.dart';
import 'package:texcalc/core/costing.dart';
import 'package:texcalc/core/providers.dart';
import 'package:texcalc/pages/costing_pages.dart';

/// Pumps a custom costing page the way the app shows it, with mock
/// SharedPreferences. Returns the container so tests can read
/// providers (history) directly.
Future<ProviderContainer> pumpCostingPage(
  WidgetTester tester,
  Widget page,
) async {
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
        home: page,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  group('registry: the 4 new calculators', () {
    test('all 4 ids exist, in garments, with Bn/En titles and formulas',
        () {
      for (final id in [
        'gm-smv-ops',
        'gm-cm-salary',
        'gm-fob',
        'gm-fabric-tshirt',
      ]) {
        final c = findCalculator(id);
        expect(c, isNotNull, reason: id);
        expect(c!.category, 'garments', reason: id);
        expect(c.titleBn, isNotEmpty, reason: id);
        expect(c.titleEn, isNotEmpty, reason: id);
        expect(c.formulaBn, isNotEmpty, reason: id);
        expect(c.formulaEn, isNotEmpty, reason: id);
      }
      expect(allCalculators.length, 67);
      expect(calculatorsForCategory('garments').length, 11);
    });

    test('gm-smv-ops is a special page (dynamic rows need it)', () {
      final c = findCalculator('gm-smv-ops')!;
      expect(c.special, 'smv-ops');
      expect(c.inputs, isEmpty);
      // A generic page cannot render it, so compute is a no-op.
      expect(c.compute({}, {}), isEmpty);
    });

    test('keyword search picks the new calculators up', () {
      expect(searchCalculators('SMV').map((c) => c.id),
          contains('gm-smv-ops'));
      expect(searchCalculators('সিএম').map((c) => c.id),
          contains('gm-cm-salary'));
      expect(
          searchCalculators('CM').map((c) => c.id), contains('gm-cm-salary'));
      expect(searchCalculators('FOB').map((c) => c.id), contains('gm-fob'));
      expect(
          searchCalculators('এফওবি').map((c) => c.id), contains('gm-fob'));
      final khoroch = searchCalculators('খরচ').map((c) => c.id).toSet();
      expect(khoroch, containsAll(['gm-fob', 'gm-fabric-tshirt']));
    });
  });

  group('gm-cm-salary: salary-derived, efficiency-adjusted CM', () {
    // Salary 12,480 / (26 days x 480 min) = exactly 1.00 per minute.
    Map<String, double> inputs({double overhead = 0}) => {
          'smv': 13,
          'salary': 12480,
          'days': 26,
          'minutes': 480,
          'eff': 65,
          'overhead': overhead,
        };

    test('cost per minute 1.00, CM 13 / 0.65 = 20.00, dozen 240', () {
      final results = tryCompute(findCalculator('gm-cm-salary')!, {
        for (final e in inputs().entries) e.key: e.value.toString(),
      });
      expect(results, isNotNull);
      expect(results!.map((r) => r.labelEn),
          ['Cost per Minute', 'CM per Piece', 'CM per Dozen']);
      expect(results[0].value, '1');
      expect(results[1].value, '20');
      expect(results[2].value, '240');
    });

    test('overheadPct path: +10% overhead turns CM 20 into 22', () {
      final results = tryCompute(findCalculator('gm-cm-salary')!, {
        for (final e in inputs(overhead: 10).entries)
          e.key: e.value.toString(),
      });
      expect(results, isNotNull);
      expect(results![1].value, '22');
      expect(results[2].value, '264');
    });

    test('matches the engine directly', () {
      final cpm = labourCostPerMinute(
          monthlySalaryPerOperator: 12480,
          workingDaysPerMonth: 26,
          workingMinutesPerDay: 480);
      expect(cpm, 1.0);
      expect(cmPerPiece(smvMin: 13, costPerMinute: cpm, efficiencyPct: 65),
          20.0);
      expect(
          cmPerPiece(
              smvMin: 13,
              costPerMinute: cpm,
              efficiencyPct: 65,
              overheadPct: 10),
          22.0);
    });

    test('efficiency above 100% is not computable (engine throws)', () {
      final results = tryCompute(findCalculator('gm-cm-salary')!, {
        for (final e in inputs().entries) e.key: e.value.toString(),
        'eff': '120',
      });
      expect(results, isNull);
    });
  });

  group('gm-fob: sequential profit-then-commission', () {
    // Total 150 (100+20+10+5+5+10); profit 10% -> 165; commission 10%
    // on the profit-included total -> 181.50; dozen 2178.
    Map<String, String> inputs() => {
          'fabric': '100',
          'trims': '20',
          'cm': '10',
          'washing': '5',
          'testing': '5',
          'overhead': '10',
          'profit': '10',
          'commission': '10',
        };

    test('total 150, FOB/piece 181.5, FOB/dozen 2178', () {
      final results =
          tryCompute(findCalculator('gm-fob')!, inputs());
      expect(results, isNotNull);
      expect(results!.map((r) => r.labelEn),
          ['Total Cost', 'FOB per Piece', 'FOB per Dozen']);
      expect(results[0].value, '150');
      expect(results[1].value, '181.5');
      expect(results[2].value, '2178');
    });

    test('NOT the final-price convention: 150 / (1 - .1 - .1) = 187.5', () {
      const fob = FobInput(
        fabricCost: 100,
        trimsCost: 20,
        cmCost: 10,
        washingCost: 5,
        testingCost: 5,
        overheadCost: 10,
        profitPct: 10,
        commissionPct: 10,
      );
      expect(fob.totalCost, 150);
      // Sequential: 150 x 1.10 x 1.10 = 181.50.
      expect(fob.fobPerPiece, closeTo(181.5, 1e-9));
      // The other convention would give 187.50 — must not match.
      expect(fob.fobPerPiece, isNot(closeTo(187.5, 1e-9)));
      expect(fobPerDozen(fob.fobPerPiece), closeTo(2178, 1e-9));
    });
  });

  group('gm-fabric-tshirt: half chest doubled internally', () {
    // Body 70 + sleeve 20 = 90 marker; half chest 50 -> full 100;
    // width 100; wastage 0: consumption 90 x 100 / 10,000 = 0.90 m;
    // weight 0.90 x 1.00 x 200 / 1000 = 0.18 kg; cost 0.18 x 500 = 90.
    Map<String, String> inputs({String halfChest = '50'}) => {
          'body': '70',
          'sleeve': '20',
          'halfChest': halfChest,
          'width': '100',
          'gsm': '200',
          'price': '500',
          'wastage': '0',
        };

    test('half chest 50 gives consumption 0.9 m, weight 0.18 kg, cost 90',
        () {
      final results =
          tryCompute(findCalculator('gm-fabric-tshirt')!, inputs());
      expect(results, isNotNull);
      expect(results!.map((r) => r.labelEn),
          ['Consumption', 'Weight', 'Fabric Cost']);
      expect(results[0].value, '0.9');
      expect(results[1].value, '0.18');
      expect(results[2].value, '90');
    });

    test('halving the half chest halves the answer (doubling is real)',
        () {
      final full = tryCompute(
          findCalculator('gm-fabric-tshirt')!, inputs(halfChest: '50'));
      final half = tryCompute(
          findCalculator('gm-fabric-tshirt')!, inputs(halfChest: '25'));
      expect(full, isNotNull);
      expect(half, isNotNull);
      expect(double.parse(half![0].value),
          closeTo(double.parse(full![0].value) / 2, 1e-9));
      expect(double.parse(half[2].value),
          closeTo(double.parse(full[2].value) / 2, 1e-9));
    });

    test('matches the engine called with the FULL chest width', () {
      final def = findCalculator('gm-fabric-tshirt')!;
      final viaCalc = def.compute({
        'body': 70,
        'sleeve': 20,
        'halfChest': 50,
        'width': 100,
        'gsm': 200,
        'price': 500,
        'wastage': 0,
      }, {});
      final viaEngine = fabricConsumption(
        bodyLengthCm: 70,
        sleeveLengthCm: 20,
        chestWidthCm: 100, // full chest = half chest 50 x 2
        fabricWidthCm: 100,
        gsm: 200,
        pricePerKg: 500,
        wastagePct: 0,
      );
      expect(double.parse(viaCalc[0].value), closeTo(viaEngine.consumptionM, 0.01));
      expect(double.parse(viaCalc[1].value), closeTo(viaEngine.weightKg, 0.01));
      expect(double.parse(viaCalc[2].value), closeTo(viaEngine.cost, 0.01));
    });

    test('defaults compute (live-calculation contract)', () {
      final def = findCalculator('gm-fabric-tshirt')!;
      final results = tryCompute(def, {
        for (final i in def.inputs) i.key: (i.defaultValue ?? 1).toString(),
      });
      expect(results, isNotNull);
      expect(results!.any((r) => r.value == '—'), isFalse);
      // Defaults: body 70, sleeve 20, half chest 55 (full 110),
      // width 150, GSM 180, price 350, wastage 10%.
      expect(results[0].value, '0.73');
      expect(results[2].value, '68.61');
    });
  });

  group('defaults compute (live-calculation contract)', () {
    test('gm-cm-salary and gm-fob show results from their defaults', () {
      for (final id in ['gm-cm-salary', 'gm-fob']) {
        final def = findCalculator(id)!;
        final results = tryCompute(def, {
          for (final i in def.inputs) i.key: (i.defaultValue ?? 1).toString(),
        });
        expect(results, isNotNull, reason: '$id: no results');
        expect(results!.any((r) => r.value == '—'), isFalse,
            reason: '$id: a result is —');
      }
    });
  });

  group('related cross-links', () {
    test('every cross-link target resolves to a real calculator', () {
      for (final entry in relatedCrossLinks.entries) {
        expect(findCalculator(entry.key), isNotNull, reason: entry.key);
        for (final target in entry.value) {
          expect(findCalculator(target), isNotNull,
              reason: '${entry.key} -> $target');
        }
      }
    });

    test('costing cross-links point where the brief says', () {
      expect(relatedCrossLinks['gm-smv-ops'],
          containsAll(['ie-smv', 'gm-cm-salary', 'gm-fob']));
      expect(relatedCrossLinks['ie-smv'],
          containsAll(['gm-smv-ops', 'gm-cm-salary']));
      expect(relatedCrossLinks['gm-cm-salary'],
          containsAll(['gm-smv-ops', 'ie-smv', 'gm-fob']));
      expect(relatedCrossLinks['gm-fob'],
          containsAll(['gm-cm-salary', 'gm-smv-ops', 'gm-fabric-tshirt']));
      expect(relatedCrossLinks['gm-fabric-tshirt'],
          containsAll(['gm-consumption', 'gm-fabric-cost']));
    });

    test('relatedCalculators() serves the new pages', () {
      expect(relatedCalculators('gm-smv-ops').map((c) => c.id),
          containsAll(['ie-smv', 'gm-cm-salary', 'gm-fob']));
      expect(relatedCalculators('gm-fabric-tshirt').map((c) => c.id),
          containsAll(['gm-consumption', 'gm-fabric-cost']));
    });
  });

  group('custom pages (widget)', () {
    testWidgets('SMV breakdown page shows total 3.19 and bottleneck',
        (tester) async {
      await pumpCostingPage(tester, const SmvBreakdownPage());
      // Defaults: 0.8/100/10 -> 0.88, 1.2/100/10 -> 1.32,
      // 0.9/100/10 -> 0.99; total 3.19, bottleneck Side seam.
      expect(find.text('3.19'), findsOneWidget);
      expect(find.textContaining('Side seam'), findsWidgets);
      expect(find.textContaining('বোতলনেক'), findsWidgets);
    });

    testWidgets('SMV breakdown Save writes a gm-smv-ops history entry',
        (tester) async {
      final container =
          await pumpCostingPage(tester, const SmvBreakdownPage());
      await tester.dragUntilVisible(
        find.byIcon(Icons.history),
        find.byType(ListView),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.history));
      await tester.pumpAndSettle();
      final history = container.read(historyProvider);
      expect(history.length, 1);
      expect(history.first.calcId, 'gm-smv-ops');
      expect(history.first.inputs['op1_name'], 'Side seam');
    });

    testWidgets('Cost Sheet page shows total 282 and FOB 325.71',
        (tester) async {
      await pumpCostingPage(tester, const CostSheetPage());
      // Defaults: total 200+30+22+15+5+10 = 282; FOB 282 x 1.10 x
      // 1.05 = 325.71; dozen 3908.52.
      expect(find.text('282'), findsOneWidget);
      expect(find.text('325.71'), findsOneWidget);
      expect(find.text('3908.52'), findsOneWidget);
    });

    testWidgets('Cost Sheet Save writes a gm-fob history entry',
        (tester) async {
      final container = await pumpCostingPage(tester, const CostSheetPage());
      await tester.dragUntilVisible(
        find.byIcon(Icons.history),
        find.byType(ListView),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.history));
      await tester.pumpAndSettle();
      final history = container.read(historyProvider);
      expect(history.length, 1);
      expect(history.first.calcId, 'gm-fob');
      expect(history.first.inputs['fabric'], '200');
      expect(history.first.inputs['profit'], '10');
    });
  });
}
